---
name: create-pr
description: >-
  Prepare, push, and open a clean Draft pull request via GitHub CLI (`gh`). Use
  when the user asks to create a PR, open a draft PR, or push branch changes
  for review.
---

# Create Pull Request

Create a clean, well-documented **Draft PR** by default so the author can review it manually before marking it ready and assigning reviewers.

## Pre-Flight Checks

1. **Inspect branch & working tree**:
   - Verify you are on a feature branch (not `main`/`master`).
   - Check `git status` and `git diff` for untracked files, debug code, or accidental secrets/env files. Never commit secrets or credentials.
   - If there are uncommitted changes, confirm with the user whether to commit them (with a clean, descriptive commit message) before pushing. Stage files intentionally rather than running a blind `git add -A` when untracked files are present.
2. **Verify tests, linters & docs**:
   - Confirm the relevant test suite and linters have been run on the final commits and passed. Report the exact commands run.
   - Verify project documentation (`README.md`, API docs, config/env examples) is up to date if behavior, setup, configuration, or public interfaces changed.
3. **Review full branch diff**:
   - Inspect `git log <base>..HEAD` and `git diff <base>...HEAD` so the PR description accurately reflects *all* commits on the branch, not just the latest one.

## Push & Open Draft PR

1. Push the branch with upstream tracking (`git push -u origin <branch>`). Never force-push unless explicitly instructed by the user.
2. Open the PR as a **draft** by default using `gh pr create --draft` (omit `--draft` only if the user explicitly asks for a ready-for-review PR).
3. Use a concise title (<70 chars) and structured body:
   - **Summary**: 1–3 bullets explaining *what* changed and *why* (include the linked ticket ID/URL if applicable; only update or comment on external tickets via MCP if the user explicitly asks).
   - **Test Plan**: Exact test/linter commands run and key scenarios verified.
   - **Risks / Upgrade & Downgrade Notes** *(if applicable)*: Migrations, config changes, rollout/rollback considerations.
4. Return the PR URL so the user can review it manually. Remind them they can use `ship-pr` once ready to mark ready, assign reviewers, and merge.
