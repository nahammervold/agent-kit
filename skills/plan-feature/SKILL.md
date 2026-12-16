---
name: plan-feature
description: >-
  Explore the codebase and produce a concise, TDD-ready implementation plan
  before writing code. Use when the user asks to plan a feature, bug fix,
  refactor, or design change.
---

# Plan Feature

Create a clear, minimal, TDD-ready implementation plan before making any code edits.

## Steps

1. **Gather ticket context & do not assume**: If a ticket/issue ID or URL is referenced and a ticketing MCP server is available, fetch the ticket description, acceptance criteria, comments, and linked issues first (and pass that context along if delegating to `planner`). Then actively look for ambiguous requirements, edge cases, UX/API contracts, error behavior, or scope boundaries—ask focused, concrete clarifying questions rather than making silent assumptions.
2. **Explore the codebase**: Inspect relevant modules, existing conventions, existing test files/suites, and recent patterns. For large or unfamiliar codebases, you may delegate read-only exploration to the `planner` subagent if available.
3. **Evaluate existing design & prefer minimal code**: Assess whether the existing design pattern still fits the new requirement or has become a liability (e.g., growing conditionals, tight coupling, leaky abstractions, or unnecessary over-abstraction that should be collapsed). Prefer extending existing abstractions and standard library features when they fit cleanly; if refactoring the existing pattern is warranted, surface it in **Decisions & Trade-offs** with a `(Recommended)` option (refactor now vs. incremental change + follow-up). Call out any code that can be deleted or simplified.
4. **Assess risks, onboarding & docs early**: Identify edge cases, concurrency/race conditions, security implications, performance hot spots, and upgrade/downgrade or migration safety (rolling `N`/`N-1` compatibility, backward-compatible schemas/configs). If creating a new project or adding any new tool, runtime, or dependency, include creating or updating the project's idempotent setup/install script (`scripts/setup.sh` or `scripts/install.sh`). If user-facing behavior, setup, config, or public APIs change, include the necessary documentation updates (`README.md`, API docs, config/env examples).
5. **Keep tasks small & reviewable**: Estimate the total code diff size (**excluding comments and documentation**). If the code change will exceed a few hundred lines (~300–400 lines of code), split it into **multiple small, independently reviewable tasks/PRs** (sequential or stacked), where each task leaves the codebase working and passes CI on its own, rather than one large PR. Surface the task/PR sequence in the Decision Brief and confirm which task to tackle first.
6. **Structure the plan for fast, complete TDD**: Break work into small, ordered vertical slices where each slice lists:
   - **Test strategy by tier** (preferring to **extend existing test files** before adding new ones, to keep CI/CD fast):
     - **Unit tests** *(complete coverage)*: All logic branches, edge cases, and failure paths.
     - **Integration tests** *(only what's needed)*: Real boundary/contract/DB/concurrency interactions that unit tests cannot prove.
     - **E2E tests** *(minimal)*: Only essential end-to-end user journeys—never duplicate unit/integration permutations here.
   - **Files to change** and the minimal implementation needed to pass
   - **Verification command** (exact test/linter command to run)

## Output Format

**Assume the user will not read a long plan.** Never tell the user to read a separate plan file to find decisions. Lead your response directly in chat with a tight, scannable prompt containing everything they need to approve or redirect:

- **TL;DR (2–3 sentences)**: What will change, what's out of scope, and the overall approach.
- **Decisions & Trade-offs**: Only the meaningful choices, each with a clear `(Recommended)` option.
- **Risks & Compatibility**: Security, concurrency, performance, or upgrade/downgrade callouts (or explicitly `None`).
- **Clarifying Questions**: Numbered, concrete questions with recommended defaults for any ambiguity—never guess silently.
- **Test Plan Summary**: Quick count/scope across **Unit**, **Integration**, and **E2E** (noting existing test files being extended).

Keep the detailed **Ordered TDD Steps** (test cases → files → verification command) concise underneath as reference for implementation. At the end, **ask the user if they want the plan saved to a `.md` file** (suggesting a default path such as `.agent-plans/<feature-slug>.md` or a scratch/gitignored location, especially useful when splitting into multiple tasks/PRs—never write a plan `.md` file into the repo without confirmation). Wait for user confirmation before starting implementation unless the user explicitly asked to proceed immediately.
