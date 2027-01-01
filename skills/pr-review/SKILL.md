---
name: pr-review
description: >-
  Multi-pass pull request and diff review checklist covering security,
  concurrency, memory, performance, simplification, design patterns,
  readability, maintainability, and test coverage. Use when the user asks to
  review a PR, diff, or branch changes before merging.
---

# Pull Request Review

Perform a structured, **3-pass** review of the current branch or diff, followed by a concise synthesis. Running focused passes prevents attention dilution so subtle security, concurrency, and performance bugs aren't missed.

## Preparation

1. Inspect the full diff against the default/target branch **including any uncommitted or untracked changes** (e.g., `git diff main...HEAD` for committed branch changes, plus `git status --short`, `git diff`, `git diff --cached`, and new untracked files if the working tree isn't clean) and list all changed files.
2. Read surrounding context for non-trivial changes—don't review hunks in isolation when invariants live elsewhere in the file or module.
3. Skip checks that clearly do not apply to the diff (e.g., memory/concurrency passes on pure documentation or static config changes).
4. **Execution strategy**: For small or medium diffs, run Passes 1–3 sequentially inline. For large or high-risk diffs (many files, critical security, concurrency, or migration changes), if subagent delegation is available, you may run Passes 1–3 in parallel using separate read-only subagents so each pass gets a fresh context window without anchoring bias, then merge the results in the Final Synthesis.

---

## Pass 1: Correctness, Security, Concurrency & Memory

Focus strictly on things that can break production or expose data:

- **Correctness & Edge Cases**: Logic errors, off-by-one bugs, null/empty/zero inputs, error handling, silent failures, and partial-failure/retry idempotency.
- **Security & Vulnerabilities**: Injection (SQL, command, template, XSS), broken authn/authz, insecure deserialization, SSRF, path traversal, hardcoded secrets, or PII leaked into logs/errors.
- **Race Conditions & Concurrency**: Shared mutable state without synchronization, TOCTOU bugs, lock ordering/deadlocks, async/await pitfalls, non-atomic read-modify-write sequences.
- **Memory & Resource Management** *(when applicable)*: Leaks (unclosed files, connections, streams, listeners, goroutines/tasks), unbounded caches/queues, large retained closures or buffers, excessive allocations on hot paths.
- **Contracts & Compatibility**: Breaking changes to public APIs, schemas, serialization formats, or config defaults.
- **Upgrade & Downgrade Safety** *(when applicable)*: Rolling-deploy coexistence (`N` and `N-1` running simultaneously), expand-and-contract DB/state migrations, backward-compatible deserialization of newly written data/caches/queues on rollback, config/env-var deprecations, and breaking dependency upgrades.

## Pass 2: Performance & Operational Safety

Focus on runtime efficiency and production behavior:

- **Algorithmic & Data Access**: $O(n^2)$ loops over growing inputs, N+1 queries, missing pagination/limits, redundant work inside loops, blocking I/O on async/event loops.
- **Caching & Allocation**: Unnecessary copies, repeated parsing/regex compilation, missing memoization where clearly warranted.
- **Operational Resilience**: Missing timeouts, unbounded retries, poor error context, missing observability (logs/metrics) on critical failure paths, unsafe rollouts/rollbacks.

## Pass 3: Simplification, Design, Readability & Test Coverage

Focus on long-term code health—prefer **less code** over clever code:

- **Reduce Code & Complexity**: Flag dead code, duplicated logic, overly deep nesting, redundant wrappers, and verbose implementations that can be replaced with simpler standard-library or existing helpers.
- **Design Patterns (Pragmatic Only)**: Suggest a pattern (e.g., strategy, state machine, adapter, dependency injection, builder) *only* when it meaningfully reduces branching, coupling, or duplication—never for its own sake.
- **Readability & Maintainability**: Unclear naming, confusing control flow, magic numbers, hidden side effects, or changes that diverge from repository conventions.
- **Setup, Onboarding & Documentation**: If the PR bootstraps a new project or adds new tools, runtimes, or dependencies, verify the project's idempotent setup/install script checks for them and either installs them or prints clear install instructions. If user-facing behavior, config, setup, or public APIs changed, verify the relevant project docs (`README.md`, API docs, config examples) were updated to match, and flag missing or stale doc comments on public/exported classes, types, interfaces, functions, and methods.
- **Test Coverage**: Verify new logic, edge cases, failure paths, and concurrency/regression scenarios have focused, deterministic tests (not brittle mocks of implementation details).

---

## Final Synthesis & Output Format

Before writing the final response:
1. **Deduplicate** overlapping findings across passes.
2. **Verify** every cited file path, line number, and claim against the actual code.
3. **Prune noise**: Drop speculative or purely stylistic nitpicks unless they genuinely hurt readability.

Present findings grouped by severity:
- **Blocker** — Must fix before merge (bugs, vulnerabilities, race conditions, data loss, leaks, breaking contracts).
- **High** — Strong recommendation (significant performance issues, missing critical tests, major maintainability/design risks).
- **Suggestion** — Concrete simplification, design pattern improvement, or code-reduction opportunity.
- **Nit** — Minor readability or polish item (keep minimal).

For each finding, include:
- Exact `file:line` reference
- What is wrong and why it matters
- A concrete, minimal fix (preferring fewer lines of code when possible)

End with a brief **Summary** (overall verdict + top 1–3 takeaways).
