# AGENTS.md — OpenCode project instructions (Sakura Springs)

This file is the OpenCode-facing project instruction file. It must stay consistent with `AI_WORKFLOW.md`.

## Mandatory startup (before any development)

1. Read `AI_WORKFLOW.md` before development.
2. Read `GAME_CONTEXT.md`.
3. Read `HANDOFF_TO_CLAUDE.md`.
4. Review `DEVELOPMENT_LOG.md` (recent entries).
5. Inspect the actual code/repo before making assumptions (`git status`, `git fetch`, `git log`, actual files). Do not trust docs/chat memory over the repo.
6. Check for unmerged work by other agents/branches (especially `claude/*` branches and open PRs). Never overwrite another agent's unmerged changes.

## Follow shared rules

- Follow all permanent rules in `AI_WORKFLOW.md` (source of truth for shared workflow and game standards).
- Do not silently weaken or override shared rules. If a permanent rule change is explicitly approved by the user, update `AI_WORKFLOW.md`.
- Preserve existing architecture and features. This is an existing game; do not rebuild/replace it.
- This repo currently contains deployable game artifacts in `game/` (no source/build system present). Do not invent source structure; if a code change cannot be safely made without source, document the limitation.

## Working rules

- Use your own branch: `opencode/<task-name>`. Never edit a Claude branch at the same time.
- Never commit directly to `main`. Never force-push. Use PRs to merge into `main`.
- Commit related code and documentation together.
- Inspect and reconcile overlapping changes instead of overwriting.

## Mandatory documentation / handoff updates

After every meaningful development task:

1. Update `GAME_CONTEXT.md` if overall game state changed.
2. Append a new entry to `DEVELOPMENT_LOG.md` (never erase history).
3. Update `HANDOFF_TO_CLAUDE.md` with exact status, files changed, tests, risks, and next steps.
4. Verify documentation against the actual code/repo.
5. Include commit/PR references when available.

A task is not complete until docs and handoff are current and the branch is in a resumable state.
