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

## Test Pyramid & CI Speed Strategy

Keep CI/CD pipelines as fast as possible while maintaining complete coverage:

- **Check existing tests first**: Always inspect existing test files and suites before writing new ones. Prefer extending existing test files, tables, or fixtures rather than creating new files or duplicating setup.
- **Unit tests (complete coverage)**: Put the vast majority of tests here—cover all business logic, branches, boundary/edge cases, error paths, and regressions with fast, isolated, deterministic unit tests.
- **Integration tests (only what's needed)**: Add integration tests strictly for real component boundaries (DB queries, migrations, wire/API contracts, cross-component concurrency) that unit tests cannot prove.
- **E2E tests (minimal)**: Keep E2E to the smallest set of critical end-to-end flows. Never push edge-case permutations into E2E when unit or integration tests can cover them.

## Per-Step TDD Loop

For each slice in the plan:

1. **Red — Write failing tests first**:
   - Check existing tests for the target module and extend them where appropriate before creating new test files.
   - Place each test at the lowest pyramid tier (Unit → Integration → E2E) that proves the behavior.
   - For complex test matrices or concurrency/regression scenarios, you may consult the `test-engineer` subagent if available.
   - Run the test command and **verify the new tests fail for the expected reason**.
2. **Green — Write minimal passing code**:
   - Implement the simplest, smallest change that makes the failing tests pass.
   - Match surrounding codebase conventions; avoid speculative abstractions or unrelated edits.
   - Re-run the test command and verify all tests pass.
3. **Refactor — Simplify & evaluate design while green**:
   - Remove duplication, flatten deep nesting, and reduce code where possible without changing behavior.
   - **Evaluate existing design patterns**: Check whether the existing pattern still makes sense for the new behavior or is fighting the change (e.g., growing `if`/`switch` chains, tight coupling, leaky abstractions, or premature over-abstraction that should be collapsed).
     - If a local pattern refactor (e.g., strategy, state machine, adapter, dependency injection, or removing an unnecessary layer) meaningfully simplifies the code within the current scope, perform it while green.
     - If fixing the existing pattern requires a broader structural refactor across unrelated modules, **pause and flag it to the user** with a concise recommendation (refactor now vs. follow-up PR) rather than silently expanding scope.
   - Re-run the full relevant test suite and linters/type-checkers to confirm everything stays green.

## Finishing Up

- Ensure every new or modified public/exported class, type, interface, function, and method has concise, idiomatic doc comments.
- Update relevant project documentation (`README.md`, API/architecture docs, config/env examples) if behavior, setup, configuration, or public interfaces changed.
- Review `git status` and `git diff` to ensure no debug statements, stray files, or secrets were introduced.
- Report the exact test and linter commands run and their results.
- Suggest running `pr-review` (or the `code-reviewer` subagent) next before opening a PR.
