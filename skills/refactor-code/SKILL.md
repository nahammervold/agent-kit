---
name: refactor-code
description: >-
  Safely refactor code without changing observable behavior using baseline and
  characterization tests, before/after benchmarks, small reversible steps, and
  strict scope control. Use when the user asks to refactor, simplify, clean up,
  decompose, decouple, or modernize existing code.
---

# Refactor Code

Improve code structure, clarity, and maintainability **without changing observable behavior**. Keep refactoring strictly separate from feature work and bug fixes.

## Steps

1. **Define scope & invariants**:
   - Confirm the target files/modules, goal (e.g., remove duplication, flatten nesting, split an oversized module, decouple responsibilities, delete dead code, or migrate a pattern), and explicit non-goals.
   - Ensure you are on a feature branch (not committing directly to `main`/`master` unless explicitly requested).
   - Estimate diff size (**excluding comments and docs**). If it exceeds ~300–400 LOC, split it into small, independently reviewable sequential or stacked PRs where each leaves tests green.
   - **No bundled behavior changes**: If you spot bugs, missing features, or unrelated issues, note them as follow-ups rather than mixing them into the refactor.
2. **Lock down a safety net first**:
   - Run the relevant baseline test suite, type-checker, and linter to confirm a green starting state before touching production code.
   - If the target code lacks coverage for the paths you will change, write minimal **characterization tests** first to lock in current behavior (including edge cases and error paths)—extending existing test files at the lowest test-pyramid tier (**Unit** > **Integration** > **E2E**).
   - Re-run tests to verify the safety net passes before refactoring.
   - Capture **baseline performance benchmarks** before refactoring: run existing project benchmarks, or a minimal targeted benchmark (e.g., timing/throughput/allocations on representative inputs) for hot paths or runtime-affected code. Record the exact command and numbers (if the refactor is purely non-runtime—such as renaming, dead-code removal, or doc/type cleanup—note why benchmarking was skipped).
3. **Refactor in small, reversible steps**:
   - Make one cohesive transformation at a time (e.g., extract/inline helper, replace nested conditionals with guard clauses or clearer dispatch, consolidate duplication, remove dead code, split module boundaries).
   - Prefer less code and simpler standard-library idioms over speculative abstractions or new indirection layers.
   - Re-run targeted tests after each step. If a test fails, fix the refactor or revert immediately—do not alter assertions unless a test was coupled solely to a private internal being intentionally reshaped.
4. **Preserve contracts & verify callers**:
   - Audit all call sites when renaming, moving, or reshaping symbols so updates stay atomic and complete.
   - Preserve public APIs, CLI flags, serialized formats, config/env keys, and `N`/`N-1` compatibility unless a breaking change was explicitly approved.
5. **Verify, document & hand off**:
   - Run the full relevant test suite, type-checker, and linter, reporting exact commands and pass/fail results.
   - Re-run the exact same **after-refactor benchmark** under comparable conditions and compare against the baseline. If performance is worse (beyond normal run-to-run noise), present the before/after metrics, likely cause, and options (optimize, revert, or accept the trade-off), and **prompt the user before proceeding**. Clean up any temporary benchmark script before finishing unless the user wants it kept.
   - Ensure every modified or newly extracted public/exported class, type, interface, function, and method has concise, idiomatic doc comments; update `README.md` or architecture docs if module paths, interfaces, or contributor workflows changed.
   - Inspect `git status` and `git diff --stat` to confirm scope stayed tight and no stray files or debug code remain.
   - Suggest running `pr-review` (or the `code-reviewer` subagent) next before opening a PR.

## Output Format

Summarize concisely:
- **Goal & Scope**: What was refactored and what was explicitly left out.
- **Safety Net**: Baseline status and any characterization tests added (with pyramid tier).
- **Structural Changes**: Concise before → after summary (files/modules touched).
- **Verification**: Exact test/typecheck/lint commands run and results.
- **Performance**: Before → after benchmark command and metrics (delta vs. baseline), or why benchmarking was skipped; flag any regression and user decision.
- **Follow-ups**: Any bugs, behavior changes, or broader refactors spotted and intentionally deferred.
