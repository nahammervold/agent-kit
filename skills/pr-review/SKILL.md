---
name: pr-review
description: >-
  Structured pull request review checklist. Use when the user asks to review
  a PR, diff, or branch changes before merging.
---

# Pull Request Review

Perform a thorough, high-signal review of the current branch or diff.

## Steps

1. **Gather context**: Inspect the diff against the target branch (`git diff main...HEAD` or the requested range) and list changed files.
2. **Check correctness & edge cases**: Look for logic bugs, unhandled error paths, race conditions, null/empty inputs, and off-by-one errors.
3. **Check security & data safety**: Flag hardcoded secrets, injection risks, missing auth/permission checks, or unsafe deserialization.
4. **Check maintainability & tests**: Verify new behavior has appropriate test coverage and changes follow the repository's existing conventions.
5. **Report findings concisely**: Group issues by severity (`Blocker`, `Suggestion`, `Nit`), include exact file paths and line numbers, and propose concrete fixes.
