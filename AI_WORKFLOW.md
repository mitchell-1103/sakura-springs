# AI_WORKFLOW.md — Sakura Springs shared AI development workflow

This is the **single shared source of truth** for permanent development instructions for all AI coding agents working on Sakura Springs (OpenCode, Claude Code, and any other agent).

If a user explicitly approves a change to permanent development rules, update this file. Individual agents must **not** silently weaken, ignore, or override these rules.

## 1. Purpose and current state (verified from repository)

- **Project:** Sakura Springs — a 3D ninja adventure that runs in the browser.
- **Live site:** https://mitchell-1103.github.io/sakura-springs/
- **Repository:** https://github.com/mitchell-1103/sakura-springs
- **Current verified build marker:** `game/status.json` reports `build: 140`, `working: false` (see that file for the exact note/timestamp). Do not assume a higher build exists without checking.
- **Repository contents (important):** this repo currently contains the **deployable game artifacts** in `game/` (built/minified JS/CSS, hashed assets, manifest/icons, `index.html`, `status.json`) plus publish tooling (`tools/publish.sh`, `tools/live-files.txt`) and a GitHub Pages workflow (`.github/workflows/publish.yml`). **No game source code/build system is present in this repo.** Do not invent source structure.
- **Recent development pattern (from git):** recent builds (e.g. #35–#44, up to Build 140) were merged to `main` via PRs from `claude/project-thread-qet1r7`.

## 2. Mandatory startup procedure (before any development)

Before making changes, every agent must:

1. **Read this file** (`AI_WORKFLOW.md`).
2. **Read `AGENTS.md`** and `CLAUDE.md` (agent instruction files) to understand agent-specific responsibilities.
3. **Read `GAME_CONTEXT.md`** for current game state.
4. **Read `HANDOFF_TO_CLAUDE.md`** for the latest handoff/next steps.
5. **Review `DEVELOPMENT_LOG.md`** (most recent entries first) for recent work and known issues.
6. **Inspect the actual repository state** — do not rely on memory, chat history, or docs alone:
   - `git status`, current branch, remotes.
   - `git fetch origin` and inspect `origin/main` and relevant branches.
   - `git log --oneline -n 20` (and relevant PRs/commits).
   - Read the actual files you will touch.
7. **Verify docs against code.** If documentation conflicts with the actual code/repo state, trust the code/repo state, note the discrepancy, and update docs as part of the task.
8. **Check for other agents' work.** Look for `opencode/*` and `claude/*` branches, open PRs, and recent commits on `main`.
9. **Identify the real game architecture** before editing (see section 3).

Do not invent project details. Do not assume the latest Git commit represents every change from previous conversations.

## 3. Architecture / repo reality (preserve this)

- `game/` is the finished/published game payload served by GitHub Pages. `index.html` loads the hashed JS/CSS bundles and a hashed asset manifest in-page.
- `game/a/` contains hashed game assets (models, textures, audio, portraits, card/item art, map data, etc.).
- `game/status.json` is the in-game status light feed (`build`, `working`, `note`, `at`).
- `tools/publish.sh` is a publish helper (build zip or working-status update). It creates/force-updates a PR branch (default `claude/project-thread-qet1r7`), merges to `main`, and waits for Pages deploy. **Use with caution**; it is not a normal feature-dev workflow and its default branch/force-push behavior can conflict with multi-agent safety.
- `.github/workflows/publish.yml` deploys `game/` to GitHub Pages on pushes to `main` that change `game/**` (or manual dispatch).
- **Do not rebuild/replace architecture** or create a new repo. Do not add unnecessary automation/dependencies/scripts.

Because source is not in this repo, code changes may be limited to deployable artifacts/docs unless the source-of-truth source repo/location is confirmed. If a requested code change cannot be safely made without source, document the limitation clearly and do not guess.

## 4. Git and branch safety (mandatory)

GitHub is the shared source of truth. Separate branches and PRs protect the code.

1. **Never have OpenCode and Claude editing the same branch simultaneously.**
2. **Never force-push.** (Exception: do not use `tools/publish.sh` in a way that force-pushes a shared agent branch; prefer manual safe git for doc/dev work.)
3. **Never overwrite another agent's unmerged work.**
4. **Never automatically commit directly to `main`.**
5. **Each agent works on its own development branch.** Recommended names:
   - `opencode/<task-name>`
   - `claude/<task-name>`
6. **Before starting work:** fetch/inspect latest repo state. Start from latest `origin/main` (or the approved integration base) unless explicitly told otherwise.
7. **If another agent modified the same files / overlapping area:** stop, inspect, and reconcile rather than overwriting. Coordinate via PR/handoff.
8. **Commit related code and documentation together.** Use clear commit messages.
9. **Push completed work to GitHub** on the agent's branch.
10. **Use pull requests to merge changes into `main`.** `main` is the shared integration branch.
11. **Before switching agents:** current agent must finish the task, update docs, commit, push its branch, and leave a clear handoff. Changes should be reviewed/merged to `main` before the next agent starts from latest `main`.
12. **Never assume a previous agent's cloud workspace auto-updates** when GitHub changes; always fetch/inspect.

## 5. Development / change rules

- **Preserve existing architecture and features.** This is an existing game; do not rebuild or replace it.
- **Inspect before changing.** Understand the affected system and nearby code/assets before editing.
- **Make minimal, targeted changes.** Avoid unrelated refactors.
- **Do not delete/overwrite existing instructions** (especially existing CLAUDE/project instructions) unless explicitly required and documented.
- **No silent rule changes.** Permanent rule changes require explicit user approval and must be recorded in this file.
- **Document uncertainty.** If something is inferred (especially from minified artifacts), label it as inferred/unverified.

## 6. Permanent game development standards

These rules apply to all future game development tasks.

### 6.1 Geometry and object positioning (critical)
- No objects may incorrectly intersect characters or other geometry.
- Applies to: weapons, throwing knives, accessories, clothing, equipment, holsters, character attachments, environmental objects, and any similar visual/gameplay object.
- Fix underlying positioning/attachment/geometry systems rather than isolated patches.
- A throwing knife passing through a character's body is a serious bug.
- Goal: prevent these issues systemically across all objects, not just fix individual examples.

### 6.2 Class consistency (critical)
- Every ability, card, mechanic, effect, and visual indicator must match its intended ninja class.
- Example: Shadow Ninja abilities must not accidentally use Samurai-specific shield mechanics or visual styling.
- **Veil Step (Shadow) design note / discrepancy to confirm:** user-stated intended mechanic is a **50% chance to dodge the next incoming attack** (not a Samurai shield mechanic). The current built-game card text observed in `game/game.ef3bd983b0.js` says "The next enemy attack does 40% less damage to you" (observed during handoff-system setup; not runtime-verified). Do not silently change gameplay behavior without confirming intended design and having a safe way to implement/test it; record any change.
- Apply class-consistency checks throughout the game when touching related systems.

### 6.3 Graphics and animations
- Maintain the established high-quality visual direction.
- Preserve: high-quality character models, natural/fluid animation, correct equipment positioning during movement, high-quality materials/lighting, consistent visual identity, and performance-conscious rendering.

### 6.4 Performance
- Record **actual** performance measurements only.
- Distinguish **standing-still FPS**, **movement FPS**, and **combat FPS**.
- Never invent test results or claim performance improvements without evidence.
- Note device/browser/context for measurements.

### 6.5 Quality assurance
- Never introduce avoidable bugs or regressions.
- Test affected systems after modifications.
- Check related systems that could be affected by a change.
- A feature is not complete merely because code was written.
- If tests are not run, state exactly what was not tested and why.

## 7. Mandatory documentation update process

After every meaningful development task:

1. Update `GAME_CONTEXT.md` if overall game state/understanding changed.
2. Append a new entry to `DEVELOPMENT_LOG.md` (never erase previous entries).
3. Update `HANDOFF_TO_CLAUDE.md` with the latest state and next steps.
4. Record all affected files.
5. Record tests performed and results; record tests not performed.
6. Identify anything requiring further testing / potential regressions.
7. Verify documentation against the actual code/repo.
8. Include relevant Git commit/PR references when available.

Do not wait until the end of a long session to document major changes. Keep docs current.

## 8. Handoff requirements

`HANDOFF_TO_CLAUDE.md` is the primary handoff document and must allow the next agent to resume without chat history. It must always include:

- Latest development status.
- Everything changed since previous handoff.
- Exact files modified.
- New features / modified existing features.
- Bugs fixed / bugs still present.
- Tests performed / not performed.
- Potential regressions.
- Outstanding tasks.
- Important technical decisions.
- Latest relevant commits.
- Exact recommended next steps.

Do not claim verification that did not happen.

## 9. When resuming work (either agent)

- Read shared instructions and handoff docs.
- Inspect git history and current branch state.
- Verify documented state against actual repo/code.
- Identify changes made by the other agent.
- Continue from the latest merged/approved state; do not duplicate or overwrite unmerged work.
- Summarize what changed since the previous session before making new changes (required in agent instructions).

## 10. Definition of done for a task

A task is done only when:
- The requested change is implemented (or clearly blocked with evidence).
- Relevant docs are updated.
- Tests/checks performed are recorded honestly.
- Changes are committed on the correct agent branch and pushed (when appropriate).
- Handoff is clear enough for the other agent to continue.
