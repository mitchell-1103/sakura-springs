# CLAUDE.md — Claude Code project instructions (Sakura Springs)

This file is the Claude Code-facing project instruction file.

## Existing project-specific instructions (preserved)

No pre-existing `CLAUDE.md` file was found in this repository at the time this handoff system was established (verified on 2026-12-28 on branch `opencode/handoff-setup`). If project-specific Claude instructions are added later, keep them in this section and do not remove them without explicit user approval.

## Mandatory startup (before any development)

1. Read `AI_WORKFLOW.md` (shared source of truth for permanent rules).
2. Read `HANDOFF_TO_CLAUDE.md`.
3. Read `GAME_CONTEXT.md`.
4. Review recent `DEVELOPMENT_LOG.md` entries.
5. Inspect recent Git commits and current branch/repo state.
6. Check for changes made by OpenCode or other agents (especially `opencode/*` branches, recent `main` commits, and open PRs).
7. Compare documentation against the actual code/repo state before making assumptions.
8. Summarize changes since your previous development session before starting new work.
9. Continue from the latest verified repository state (normally latest merged `origin/main`, unless explicitly instructed otherwise).

## Follow shared rules

- Follow all permanent rules in `AI_WORKFLOW.md`.
- Preserve existing game architecture/features. Do not rebuild or replace the game.
- Do not delete or overwrite existing instructions.
- Do not silently weaken/override shared rules. Permanent rule changes require explicit user approval and must be recorded in `AI_WORKFLOW.md`.
- Never overwrite another agent's unmerged changes.

## Git / handoff discipline

- Work on your own branch: `claude/<task-name>`. Never edit an OpenCode branch at the same time.
- Never commit directly to `main`. Never force-push. Use PRs to merge into `main`.
- After meaningful development tasks: update `GAME_CONTEXT.md` (if needed), append to `DEVELOPMENT_LOG.md`, update `HANDOFF_TO_CLAUDE.md`, verify docs against code, and include commit/PR references.
- Commit related code and documentation together, push your branch, and leave the project in a state OpenCode can resume confidently.

## Repo reality note

This repo currently contains deployable game artifacts in `game/` and no visible source/build system. Do not invent source details; inspect actual files and document limitations honestly.
