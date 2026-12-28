# GAME_CONTEXT.md — Sakura Springs current context

This file is the shared, current description of the actual game/repo state. Keep it accurate and useful. Update when the overall game state or understanding changes. Mark inferred/unverified details clearly.

## 1. Game overview

- **Name:** Sakura Springs
- **Type:** 3D ninja adventure running in the browser.
- **Live site:** https://mitchell-1103.github.io/sakura-springs/
- **Repo:** https://github.com/mitchell-1103/sakura-springs
- **Current build marker (verified):** `game/status.json` -> `build: 140`, `working: false`, note: `"Magic gates, a spy who gets away, swords held firmly, and nothing hides your ninja."`, `at: 1798346885508`.
- **Player-facing areas referenced in built UI/assets:** Sakura Springs (maple) and Copper City / "Land of Tanoshimi" (title/road UI present in `game/index.html`).

## 2. Repository / architecture (verified)

This repository currently contains the **deployable game payload**, not source code.

- `game/` — published game root (served by GitHub Pages).
  - `index.html` — main HTML shell, asset manifest (`FILES` map), preloads, UI layout (title/slots, HUD, minimap, quest UI, talk/subtitles, battle UI, controls, status light).
  - `game.ef3bd983b0.js` — current hashed game bundle referenced by `index.html` (large/minified). (Another older hashed JS is also present in `game/`.)
  - `style.90fe240e04.css` — current hashed stylesheet referenced by `index.html` (older hashed CSS also present).
  - `a/` — hashed asset files (models JSON/bin, textures/webp, audio mp3, portraits, card/item/gear art, map/vista/minimap assets, etc.).
  - `status.json` — in-game status/build indicator consumed by the game.
  - `app.webmanifest`, icons (`ninja-*.png`), `.nojekyll`.
- `tools/`
  - `publish.sh` — publish helper for build zips or status-light updates; creates PR/merges to `main` and waits for Pages deploy (see safety notes below).
  - `live-files.txt` — manifest/list of live-version files used by publish flow.
- `.github/workflows/publish.yml` — GitHub Pages deployment workflow. Triggers on push to `main` for `game/**` and `workflow_dispatch`; uploads `game/` artifact and deploys.
- `README.md` — basic project description.

**Not present (verified):** no source project, package.json, build config, test runner, or unminified game source in this repo.

## 3. Runtime / rendering / deployment (verified/inferred)

- **Rendering/platform:** browser game using a canvas (`#c`) and WebGL/3D rendering (inferred from 3D assets/models and runtime code patterns in bundle; exact engine abstraction not fully documented in repo).
- **Deployment:** static files in `game/` deployed to GitHub Pages by `.github/workflows/publish.yml` on pushes to `main` affecting `game/**`.
- **Asset loading:** `index.html` defines a hashed filename manifest (`FILES`) and preloads key assets/models/textures.
- **Status light:** `game/status.json` provides `build` and `working` state shown by game UI.

## 4. Gameplay systems (observed from built bundle/UI; partially inferred)

> Because code is minified/built, details below are based on observable strings/structure and should be re-verified in source/runtime before major gameplay changes.

### 4.1 Core loop / UI
- Title screen with save slots and "Choose your ninja" flow (`#title`, `#slots`, `#go_`).
- Overworld HUD (player face/level/HP/XP/gold/dash bar), minimap, quest marker/objective text, interaction prompt (`X`), movement/action controls (Dash/Slide/Jump buttons, keyboard hints).
- Dialogue/subtitles (`#talk`, `#sub`), lesson/coach/tip panels.
- Battle UI with team/foes panels, hand/deck, flee button, aim/callouts, result screen.

### 4.2 Classes (verified from bundle)
Internal IDs / display names / traits observed:
- `shinobi` / **Shinobi** — "Fire that keeps on burning." Trait: Ember (attacks leave burn: 19% of damage again when round ends).
- `shadow` / **Shadow** — "Strikes from where you were not looking." Trait: Third shadow (every third attack in a fight does 25% more damage).
- `samurai` / **Samurai** — "One breath, one cut." Trait: Lacquered steel (hits on you do 15% less damage; your hits do 10% more).
- `neon` / **Raiden** (internal id `neon`) — "Thunder and lightning." Trait: Chain spark (described in bundle; full text truncated in quick inspection).

### 4.3 Combat cards/abilities (verified names/descriptions from bundle)
40 cards total found (36 class cards + 4 enemy cards). Class card examples include:
- **Shinobi:** Flame Gale, Burning Blades, Cinder Dance, Wildfire Breath, Ember Brand, Phoenix Dive, Sunfall, Dragon Dawn.
- **Shadow:** Grave Grasp, Void Fang, Veil Step, Raven Storm, Moon Siphon, Hundred Shades, Moonless Night, Widow’s Web.
- **Samurai:** Falling Palm, Piercing Petal, River Draw, Crane Sweep, Answering Steel, One Breath, Falling Mountain, Sundering Sunrise.
- **Raiden (neon):** Flash Kick, Volt Slash, Circuit Rush, Chain Storm, Blinding Flash, Skybreaker, Overload, Titan Tide.
- **Enemy cards observed:** Ash Claw, Ember Spit, Ash Cloud, Kindle, Club Swing, Bull Charge, Ash Mark, Ground Breaker.

### 4.4 Important class-consistency discrepancy (must confirm before code change)
- **Veil Step (Shadow, cost 2):** built card text currently says `"Hits one enemy. The next enemy attack does 40% less damage to you."` (observed in `game/game.ef3bd983b0.js`).
- **User-stated intended design:** 50% chance to dodge the next incoming attack (not a Samurai-style shield/damage-reduction mechanic).
- **Status:** discrepancy recorded; **not fixed** in this task (no safe source/edit path confirmed in this repo). Future fix must confirm intended design and avoid introducing Samurai-style shield visuals/mechanics to Shadow.

## 5. Characters / models / assets (verified from files)

- **Character models (asset bases):** `hana3`, `hollow3`, `neon2`, `none2`, `oni3`, `samurai2`, `sensei3`, `shadow2`, `shinobi2`, `urami3`.
- **Creature models:** `dragon`, `shark`.
- **Portraits:** `p_hana`, `p_ring`, `p_sensei`.
- **Music/audio:** `bamboo`, `boss`, `chase`, `dojo`, `duel`, `glade`, `sfx`, `shrine`, `stealth` (mp3).
- **Gear visuals/json:** 15 gear JSON assets (e.g. `g_windleaf`, `g_fox-mask`, `g_dragon-pearl`, etc.).
- **Item icons:** 35 item icons (`i_*.webp`).
- **Maps/environment assets observed:** `maple` (Sakura Springs), `city/citymini` (Copper City), `far`, `trees`, `giants`, `stone`, `vista`, etc.

## 6. Known bugs / risks

### Confirmed/recorded
- **Veil Step mechanic/text mismatch (design confirmation needed):** observed built behavior/text indicates 40% damage reduction on next enemy attack; intended design per user instruction is 50% dodge chance on next incoming attack. Needs source-level confirmation/fix when safe.

### Process/tech risks
- **No source code in repo:** limits safe gameplay/code fixes from this repository alone; minified bundle edits are risky.
- **`tools/publish.sh` safety:** defaults to branch `claude/project-thread-qet1r7` and uses force-push-with-lease + direct PR merge flow; can conflict with multi-agent branch-safety rules if used carelessly.
- **Stale/duplicate hashed assets may exist in `game/`** (e.g., multiple hashed JS/CSS files present). `index.html` references the active ones; avoid accidental rollback/mismatch.
- **No automated tests/lint/build checks** in repo.

## 7. Incomplete features / TODOs (documentation/process)

- Establish and maintain this multi-agent handoff system (this task).
- Confirm Veil Step intended mechanic and implementation location (source repo/path) before changing behavior.
- If future gameplay fixes are requested, locate authoritative source/build pipeline or document why fix cannot be safely applied in this artifact-only repo.

## 8. Technical decisions (current)

- Use `AI_WORKFLOW.md` as the shared permanent rules source; `AGENTS.md` and `CLAUDE.md` point to it.
- Keep handoff docs factual, repo-verified, and explicit about unknowns.
- Use separate agent branches and PRs to `main`; do not use `publish.sh` for normal doc/dev branching.
- Do not modify gameplay artifacts in this setup task.

## 9. Current development priorities

1. Keep multi-agent workflow/handoff docs accurate and used.
2. For next gameplay task: start by verifying latest `origin/main`, read handoff docs, and confirm source-of-truth location for game code.
3. Prioritize class-consistency and geometry/attachment correctness when touching combat/visual systems (permanent rules). 
