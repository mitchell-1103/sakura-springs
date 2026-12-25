// node tools/build.mjs game site : turns the game's source folder into the site that GitHub Pages serves. No dependencies.
// Browsers may keep a Pages file for 10 minutes, so every file is addressed by its content hash (?v=...). A browser then
// never mixes files of two versions, and files that did not change stay cached. index.html also checks version.json when
// it opens, and reloads once if the browser kept an old copy.
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';

const [src, out] = process.argv.slice(2);
if (!src || !out) throw new Error('usage: node tools/build.mjs <game folder> <output folder>');
const read = f => fs.readFileSync(path.join(src, f), 'utf8');
const has = f => fs.existsSync(path.join(src, f));
const list = d => has(d) ? fs.readdirSync(path.join(src, d)).sort().map(n => `${d}/${n}`) : [];
const hash = parts => { const h = createHash('sha256'); for (const p of parts) h.update(p); return h.digest('hex').slice(0, 10); };
const swap = (text, find, to, what) => { if (!text.includes(find)) throw new Error(`${what}: expected to find ${find}`); return text.replaceAll(find, () => to); };

// Assets and libraries: one hash per file.
const version = {};
for (const f of [...list('a'), ...list('lib')]) version[f] = hash([fs.readFileSync(path.join(src, f))]);

// Scripts import each other in circles, so they share one hash. It covers the asset hashes that are written into them.
const scripts = list('js').filter(f => f.endsWith('.js'));
const code = hash([JSON.stringify(version), ...scripts.map(read)]);
for (const f of scripts) version[f] = code;
if (has('style.css')) version['style.css'] = hash([read('style.css')]);

const js = {};
for (const f of scripts) {
  js[f] = read(f).replace(/(\bfrom\s*|\bimport\s*\(\s*|\bimport\s+)(['"])(\.{1,2}\/[^'"]+)\2/g, (all, lead, q, to) => {
    const target = path.posix.join('js', to);
    if (!version[target]) throw new Error(`${f} imports ${to}, which is not in the game folder`);
    return `${lead}${q}${to}?v=${version[target]}${q}`;
  });
}
if (js['js/assets.js']) {
  let s = js['js/assets.js'];
  const kinds = [...new Set(list('a').map(f => path.posix.extname(f)))];
  for (const ext of kinds) s = swap(s, '`../a/${name}' + ext + '`', '`../a/${name}' + ext + '?v=${ASSET_VERSION[name + "' + ext + '"]}`', 'js/assets.js');
  const table = Object.fromEntries(list('a').map(f => [f.slice(2), version[f]]));
  js['js/assets.js'] = `const ASSET_VERSION = ${JSON.stringify(table)};\n${s}`;
}

let html = read('index.html').replace(/\b(href|src)="([^":?#]+)"/g, (all, attr, to) => {
  if (!version[to]) throw new Error(`index.html points to ${to}, which is not in the game folder`);
  return `${attr}="${to}?v=${version[to]}"`;
});

const status = JSON.parse(fs.readFileSync(new URL('../status.json', import.meta.url), 'utf8'));
const site = { build: hash([html, JSON.stringify(version)]), at: status.at };
const head = `<script>window.SITE=${JSON.stringify(site)};fetch('version.json',{cache:'no-store'}).then(r=>r.json()).then(v=>{` +
  `if(v.build!==SITE.build&&sessionStorage.getItem('fresh')!==v.build){sessionStorage.setItem('fresh',v.build);location.reload()}}).catch(()=>{})</script>`;
html = swap(html, '<meta charset="utf-8">', `<meta charset="utf-8">\n${head}`, 'index.html');

fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
for (const d of ['a', 'lib', 'js']) if (has(d)) fs.cpSync(path.join(src, d), path.join(out, d), { recursive: true });
if (has('style.css')) fs.copyFileSync(path.join(src, 'style.css'), path.join(out, 'style.css'));
for (const f of scripts) fs.writeFileSync(path.join(out, f), js[f]);
fs.writeFileSync(path.join(out, 'index.html'), html);
fs.writeFileSync(path.join(out, 'version.json'), JSON.stringify({ ...site, working: !!status.working }));
console.log(`build ${site.build}, ${Object.keys(version).length + 1} files`);
