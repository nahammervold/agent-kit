---
name: ship-pr
description: >-
  Mark a PR ready for review, assign reviewers, monitor checks/approvals, and
  safely merge once approved via GitHub CLI (`gh`). Use when the user asks to
  mark a PR ready, assign reviewers, check PR status, or merge an approved PR.
---

# Ship Pull Request

Guide a pull request from manual review through reviewer assignment, approval verification, and safe merge.

## Supported Actions

Run whichever stage the user requests (or check current PR state via `gh pr view --json state,isDraft,reviewDecision,mergeable,mergeStateStatus,statusCheckRollup,reviewRequests,url` first):

### 1. Mark Ready & Assign Reviewers
- If the PR is still a draft and the user is ready for review, mark it ready:
  `gh pr ready <pr>`
- Assign reviewers when requested:
  `gh pr edit <pr> --add-reviewer <user-or-team>`
- Report the updated PR URL, draft status, and assigned reviewers.

### 2. Pre-Merge Readiness Gate
Before merging, verify **all** of the following via `gh pr view` / `gh pr checks`:
- PR is **not** a draft.
- Required CI/status checks are **passing** (no failing or pending required checks).
- Review decision is `APPROVED`—or empty/unset when the repository does not require reviews and `mergeStateStatus` is `CLEAN` (block on `CHANGES_REQUESTED` or `REVIEW_REQUIRED`). Note: `reviewDecision` does not expose unresolved inline review threads—check via GitHub GraphQL or ask the user to confirm threads are resolved if needed.
- Branch has no merge conflicts (`mergeable: MERGEABLE`) and is not blocked by branch protections (`mergeStateStatus` is `CLEAN` or equivalent).

If any gate fails, stop and report exactly what is blocking the merge.

### 3. Confirm & Merge
- **Always ask the user to confirm before executing the merge**, recommending **Rebase and merge + delete branch** as the default option:
  - `(Recommended) Rebase and merge + delete branch` (`gh pr merge <pr> --rebase --delete-branch`)
  - `Squash and merge + delete branch` (`gh pr merge <pr> --squash --delete-branch`)
  - `Merge commit + delete branch` (`gh pr merge <pr> --merge --delete-branch`)
- After merging, verify the PR state is `MERGED`, switch back to the default branch (`git checkout main` or `master`), pull the latest changes (`git pull`), and prune stale local/remote refs if needed.
- If a ticket is linked and a ticketing MCP server is available, offer to transition/update the ticket (never mutate external tickets without user confirmation).
- Never bypass branch protections (`--admin`) unless explicitly instructed by the user.
