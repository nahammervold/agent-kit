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

1. **Gather ticket context & explore the codebase first**:
   - If a ticket/issue ID or URL is referenced and a ticketing MCP server is available, fetch the ticket description, acceptance criteria, comments, and linked issues first (and pass that context along if delegating to `planner`).
   - Inspect relevant modules, existing conventions, existing test files/suites, and recent patterns (or delegate read-only exploration to `planner` for large/unfamiliar codebases). Never ask the user a question the codebase can already answer.
2. **Resolve design decisions interactively (before drafting the plan)**:
   - Unless the request is already unambiguous (or the user explicitly says to skip questions), **do not draft the full plan on the first turn**. Walk through unresolved decision branches interactively—**do not cap the total number of questions**. Keep rounds concise for readability (a few focused questions per turn when dependent, or a tight numbered batch when independent), each with a clear `(Recommended)` default and brief trade-off, and continue following up until every consequential edge case and design branch is flushed out.
   - Probe the blind spots that plans most often assume away:
     - **Scope & non-goals**: What is explicitly excluded, and whether a change over ~300–400 LOC (excluding comments/docs) should split into multiple tasks/PRs.
     - **Data model & contracts**: Schemas, API/interface inputs and outputs, state transitions, and backward compatibility (`N`/`N-1` rolling deploys, migrations, rollback).
     - **Edge cases & failure modes**: Empty/invalid inputs, partial failures, retries/idempotency, timeouts, concurrency/race conditions, and authn/authz/security boundaries.
     - **UX & operational behavior**: Defaults, error handling/messaging, config/env vars, observability, and performance constraints.
     - **Existing design fit**: Whether the current pattern still fits or is fighting the requirement (growing conditionals, tight coupling, leaky abstractions, or over-abstraction)—refactor now vs. incremental + follow-up.
   - If an answer opens a new meaningful branch, ask a concise follow-up before moving on. Stop as soon as every consequential decision is locked in.
3. **Assess onboarding, docs & simplification**:
   - Prefer extending existing abstractions and standard-library features when they fit cleanly; call out any code that can be deleted or simplified.
   - If creating a new project or adding any new tool, runtime, or dependency, include creating or updating the project's idempotent setup/install script (`scripts/setup.sh` or `scripts/install.sh`).
   - If user-facing behavior, setup, config, or public APIs change, include the necessary documentation updates (`README.md`, API docs, config/env examples).
4. **Keep tasks small & reviewable**: Estimate the total code diff size (**excluding comments and documentation**). If the code change will exceed a few hundred lines (~300–400 lines of code), split it into **multiple small, independently reviewable tasks/PRs** (sequential or stacked), where each task leaves the codebase working and passes CI on its own, rather than one large PR. Surface the task/PR sequence in the Decision Brief and confirm which task to tackle first.
5. **Structure the plan for fast, complete TDD**: Break work into small, ordered vertical slices where each slice lists:
   - **Test strategy by tier** (preferring to **extend existing test files** before adding new ones, to keep CI/CD fast):
     - **Unit tests** *(complete coverage)*: All logic branches, edge cases, and failure paths.
     - **Integration tests** *(only what's needed)*: Real boundary/contract/DB/concurrency interactions that unit tests cannot prove.
     - **E2E tests** *(minimal)*: Only essential end-to-end user journeys—never duplicate unit/integration permutations here.
   - **Files to change** and the minimal implementation needed to pass
   - **Verification command** (exact test/linter command to run)

## Output Format

Once decisions are aligned (or if none were needed), lead your response directly in chat with a tight, scannable **Decision Brief**—never tell the user to read a separate plan file to find decisions:

- **TL;DR (2–3 sentences)**: What will change, what's out of scope, and the confirmed approach.
- **Confirmed Decisions & Trade-offs**: Key choices locked in (including any still needing a quick yes/no), each with a clear `(Recommended)` option.
- **Risks & Compatibility**: Security, concurrency, performance, or upgrade/downgrade callouts (or explicitly `None`).
- **Open Questions**: Only any remaining minor ambiguities not yet resolved (omit or write `None` once aligned).
- **Test Plan Summary**: Quick count/scope across **Unit**, **Integration**, and **E2E** (noting existing test files being extended).

Keep the detailed **Ordered TDD Steps** (test cases → files → verification command) concise underneath as reference for implementation. At the end, **ask the user if they want the plan saved to a `.md` file** (suggesting a default path such as `.agent-plans/<feature-slug>.md` or a scratch/gitignored location, especially useful when splitting into multiple tasks/PRs—never write a plan `.md` file into the repo without confirmation). Wait for user confirmation before starting implementation unless the user explicitly asked to proceed immediately.
