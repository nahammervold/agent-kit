---
name: address-review
description: >-
  Triage and resolve code review findings (from an agent review or human PR
  comments) with regression tests and verification. Use when the user asks to
  address review feedback, fix review issues, or resolve PR comments.
---

# Address Review Findings

Systematically triage, fix, and verify findings from an agent review (`pr-review` / `code-reviewer`) or human PR comments.

## Steps

1. **Gather & triage findings**:
   - List all findings grouped by severity (`Blocker`, `High`, `Suggestion`, `Nit`). For human PR feedback, pull top-level comments via `gh pr view --comments` and inline review comments via `gh api --paginate repos/{owner}/{repo}/pulls/<pr>/comments` (or ask if offline).
   - Verify each finding against the actual code—push back clearly with evidence if a finding is a false positive or out of scope rather than blindly applying it.
   - Fix **Blocker** and **High** items first; apply **Suggestion** and **Nit** items when they clearly simplify or improve the code (ask the user if a suggestion expands scope).
2. **Fix with regression tests (TDD)**:
   - For bugs, edge cases, security issues, or race conditions, check existing test files first and prefer extending them over creating new files.
   - Add the regression test at the lowest test-pyramid tier that reproduces the bug (**Unit** > **Integration** > **E2E**) to keep CI fast, confirm it fails, then apply the minimal fix.
   - Prefer reducing code complexity over piling on workarounds.
3. **Re-verify**:
   - Run the full relevant test suite and linters/type-checkers, reporting the exact commands and pass/fail results.
   - Inspect `git diff` to confirm the fixes didn't introduce new issues or regressions.
   - If significant logic changed, run a focused re-check with `code-reviewer` (or `pr-review`) on the updated diff to confirm all Blockers and Highs are resolved.
4. **Summarize**:
   - Provide a concise disposition list showing each finding as **Fixed** (with `file:line` and test added), **Deferred** (with reason), or **Declined** (with rationale).
