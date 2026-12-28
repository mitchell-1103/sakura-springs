# HANDOFF_TO_CLAUDE.md — Sakura Springs

Primary handoff document for alternating agents. Update after every meaningful development task. Do not claim verification that did not happen.

## 1. Latest development status

- **Date/time (this handoff):** 2026-12-28
- **Agent:** OpenCode
- **Branch:** `opencode/handoff-setup`
- **Task:** Establish permanent multi-agent workflow/handoff system (documentation/process only).
- **Status:** Documentation created, committed, and pushed on `opencode/handoff-setup`; PR #45 opened for merge into `main`. No game code/assets/workflows changed.
- **Repo state baseline inspected:** `origin/main` / local `main` at `a00d385` (Build 140, PR #44).

## 2. Everything changed since previous handoff

This is the first formal handoff document in the repository (no prior `HANDOFF_TO_CLAUDE.md` existed).

Changes made in this task:
- Added shared AI workflow source-of-truth (`AI_WORKFLOW.md`).
- Added OpenCode instruction file (`AGENTS.md`) pointing to shared workflow and handoff docs.
- Added Claude instruction file (`CLAUDE.md`) with mandatory startup/handoff rules; explicitly notes no prior CLAUDE.md existed (preservation requirement satisfied by not overwriting nonexistent prior instructions).
- Added current game/repo context (`GAME_CONTEXT.md`) based on actual inspection.
- Added chronological development log (`DEVELOPMENT_LOG.md`).
- Added this handoff file.

## 3. Exact files modified

**New files:**
- `AI_WORKFLOW.md`
- `AGENTS.md`
- `CLAUDE.md`
- `GAME_CONTEXT.md`
- `DEVELOPMENT_LOG.md`
- `HANDOFF_TO_CLAUDE.md`

**Modified existing files:** none.

**Deleted files:** none.

## 4. New features

- No game features added (process/documentation task only).
- New process "feature": shared cross-agent instruction + handoff system.

## 5. Modified existing features

- None.

## 6. Bugs fixed

- None.

## 7. Bugs still present / important discrepancies

- **Veil Step mechanic/design discrepancy (not fixed, needs confirmation):**
  - Observed in built bundle `game/game.ef3bd983b0.js`: Veil Step (Shadow, cost 2) text is `"Hits one enemy. The next enemy attack does 40% less damage to you."`
  - User-stated intended mechanic (permanent rule): **50% chance to dodge the next incoming attack**; must not use Samurai-style shield mechanics/visuals.
  - Not runtime-verified. No source code in repo; fix location/source must be confirmed before implementation.
- **Repo limitation:** this repository contains deployable built artifacts only (`game/`), no source/build pipeline. Gameplay code fixes may be unsafe/impossible here without source.

## 8. Tests performed

- `git status --short --branch` (pass) — confirmed clean worktree on `opencode/handoff-setup` before edits.
- `git log --oneline -10` (pass) — inspected recent history.
- File/repo inspection (pass) — read `README.md`, `game/index.html`, `game/status.json`, `tools/publish.sh`, `tools/live-files.txt`, `.github/workflows/publish.yml`; listed `game/` and `game/a/` structure.
- Built-bundle string inspection via Python (pass for observation only) — confirmed class/card names/descriptions present, including Veil Step text; confirmed map/card/asset indicators.
- `gh pr list --state merged --limit 5` (pass) — confirmed recent merged PRs #40-#44 from `claude/project-thread-qet1r7`.
- Documentation cross-check (manual pass) — ensured AGENTS/CLAUDE both point to `AI_WORKFLOW.md` and required handoff files; no contradictory branch rules intentionally added.

## 9. Tests not performed

- No in-browser runtime test (game not launched).
- No gameplay/combat verification.
- No mobile/desktop performance measurement.
- No GitHub Actions/deploy validation.
- No automated lint/tests (none exist in repo).

## 10. Potential regressions

- **Low runtime regression risk:** no game/runtime/deploy files changed.
- **Process risk:** docs could drift if agents do not update them after future tasks.
- **Tooling risk:** `tools/publish.sh` defaults to `claude/project-thread-qet1r7` and uses force-push/PR-merge behavior; misuse could conflict with branch-safety rules.

## 11. Outstanding tasks

- Commit these documentation files on `opencode/handoff-setup` and push branch.
- Open PR to merge docs into `main` (recommended before next agent starts feature work).
- For any future gameplay bug fix (including Veil Step): locate authoritative source repo/build pipeline; confirm intended behavior; implement and test safely.
- Consider adding a brief note in docs when source-of-truth location is confirmed.

## 12. Important technical decisions

- `AI_WORKFLOW.md` is the shared permanent rules source; `AGENTS.md` and `CLAUDE.md` must point to it.
- GitHub is source of truth; agents use separate `opencode/*` / `claude/*` branches and PRs into `main`.
- No force-push, no direct commits to `main`, no simultaneous edits on same branch.
- This setup task intentionally did not modify `game/` assets/code or `.github/workflows/`.

## 13. Latest relevant commits

- `a00d385` (`origin/main`, `main`) — "Build 140: Improvements to the valley, Copper City, fights and how ninjas hold their weapons (#44)" (merged PR from `claude/project-thread-qet1r7`).
- Previous relevant commits: `3b239a2` (#43), `5a96a4e` (#42), `e06e15c` (#41), `909cb8b` (#40).
- **This task commit:** on `opencode/handoff-setup` ("Add shared AI workflow and handoff system"; see `git log --oneline -1`).

## 14. Exact recommended next steps

1. **Review this handoff/docs** (`AI_WORKFLOW.md`, `AGENTS.md`, `CLAUDE.md`, `GAME_CONTEXT.md`, `DEVELOPMENT_LOG.md`, `HANDOFF_TO_CLAUDE.md`).
3. Branch pushed to origin: `opencode/handoff-setup`.
4. PR #45 is open for review/merge into `main` (do not push directly to `main`).
5. **Before next development task (Claude or OpenCode):** fetch `origin`, check out latest `main` (after merge), create a new agent branch (`claude/<task>` or `opencode/<task>`), read the handoff docs, inspect git history, and verify docs against actual code.
6. **For Veil Step fix specifically:** first confirm authoritative source/build location and intended mechanic (50% dodge vs current 40% damage reduction), then implement in source, test in combat, and document results.

## 15. Notes for Claude

- No prior `CLAUDE.md` existed; this one was created fresh. Preserve its contents and add project-specific instructions only when real/verified.
- Do not trust this handoff blindly; verify against actual repo state and git history.
- The game code is minified/built in `game/`; be cautious about claiming code-level behavior without runtime/source verification.
- `tools/publish.sh` is not the normal branch workflow for docs/dev; it defaults to Claude publish branch and force-push/merge behavior. Use normal git/PR flow for agent work. 
