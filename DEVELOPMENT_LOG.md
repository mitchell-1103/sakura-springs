# DEVELOPMENT_LOG.md — Sakura Springs development history

Chronological record of meaningful development changes. **Never erase previous entries.** Append new entries as work is completed.

---

## 2026-12-28 — OpenCode (agent: opencode) — Establish multi-agent handoff/workflow system

### Task description
Inspected the existing Sakura Springs repository and created the shared multi-agent development/handoff documentation system (OpenCode + Claude Code) without modifying game code or deployment workflows.

### Files changed
- `AI_WORKFLOW.md` (new) — shared permanent workflow/rules source of truth.
- `AGENTS.md` (new) — OpenCode startup + workflow instructions pointing to shared rules.
- `CLAUDE.md` (new) — Claude Code startup + workflow instructions; preserves note that no prior CLAUDE.md existed.
- `GAME_CONTEXT.md` (new) — current repo/game context based on verified inspection.
- `DEVELOPMENT_LOG.md` (new) — chronological development log (this file).
- `HANDOFF_TO_CLAUDE.md` (new) — latest handoff/status/next steps.

### Features implemented
- Shared permanent AI workflow/rules document (`AI_WORKFLOW.md`).
- Agent-specific instruction entry points (`AGENTS.md`, `CLAUDE.md`) both requiring shared-rule/handoff reads.
- Initial game context, dev log, and handoff documents grounded in actual repo inspection.
- Explicit Git/branch safety rules for alternating agents (separate branches, no main commits, no force-push, PR-based merge).

### Bugs discovered
- **Veil Step class/mechanic discrepancy (recorded, not fixed):** built card text in `game/game.ef3bd983b0.js` states "The next enemy attack does 40% less damage to you" for Veil Step (Shadow). User-provided permanent rule states intended mechanic is 50% chance to dodge next incoming attack (and must not use Samurai-style shield mechanics). Not runtime-verified; source of truth for fix not present in repo.

### Bugs fixed
- None (documentation/process-only task; no game code changed).

### Tests performed / results
- Repository inspection (pass): verified structure, README, `game/`, `tools/`, `.github/workflows/`, git status/log/branches/remotes.
- Content inspection (pass): read `README.md`, `game/index.html`, `game/status.json`, `tools/publish.sh`, `tools/live-files.txt`, `.github/workflows/publish.yml`; sampled built JS strings for classes/cards/assets.
- GitHub metadata check (pass): `gh pr list --state merged --limit 5` confirmed recent merged PRs #40-#44 to `main`.
- Local runtime/gameplay tests: **not run** (no code changes; no local test/build harness in repo).
- Deployment workflow test: **not run** (workflow unchanged).

### Performance results
- None (no performance-related code changes; no measurements taken).

### Remaining issues / follow-up
- Veil Step discrepancy needs design confirmation + source-level fix in authoritative codebase.
- Repo contains built artifacts only; future code fixes require source location/strategy.
- `tools/publish.sh` defaults to `claude/project-thread-qet1r7` and force-push/merge behavior; avoid for normal multi-agent dev flow.

### Git commit / PR reference
- Branch: `opencode/handoff-setup` (pushed to origin)
- Commit: `80e18f2` — "Add shared AI workflow and handoff system"
- PR: #45 — "Add shared AI workflow and handoff system" (open, ready for review/merge into `main`) 
