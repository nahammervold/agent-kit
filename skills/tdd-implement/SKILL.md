---
name: tdd-implement
description: >-
  Implement an approved plan or task using strict Red-Green-Refactor TDD. Use
  when the user asks to implement a feature or fix using TDD or execute an
  implementation plan.
---

# TDD Implementation

Execute the plan in small, disciplined **Red → Green → Refactor** cycles. Never skip running tests between steps.

## Preparation

1. Review the approved plan (or clarify the target behavior and acceptance criteria if no plan exists).
2. Identify the repository's exact test and linter commands and run the relevant baseline tests to confirm a clean starting state.
3. Ensure you are on an appropriate feature branch (not committing directly to `main`/`master` unless explicitly requested).

## Per-Step TDD Loop

For each slice in the plan:

1. **Red — Write failing tests first**:
   - Add focused, deterministic tests covering the new behavior, boundary/edge cases, and expected failure paths.
   - For complex test matrices or concurrency/regression scenarios, you may consult the `test-engineer` subagent if available.
   - Run the test command and **verify the new tests fail for the expected reason**.
2. **Green — Write minimal passing code**:
   - Implement the simplest, smallest change that makes the failing tests pass.
   - Match surrounding codebase conventions; avoid speculative abstractions or unrelated edits.
   - Re-run the test command and verify all tests pass.
3. **Refactor — Simplify while green**:
   - Remove duplication, flatten deep nesting, and reduce code where possible without changing behavior.
   - Re-run the full relevant test suite and linters/type-checkers to confirm everything stays green.

## Finishing Up

- Review `git status` and `git diff` to ensure no debug statements, stray files, or secrets were introduced.
- Report the exact test and linter commands run and their results.
- Suggest running `pr-review` (or the `code-reviewer` subagent) next before opening a PR.
