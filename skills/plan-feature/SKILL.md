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

1. **Do not assume — ask clarifying questions first**: Before finalizing any design, actively look for ambiguous requirements, edge cases, UX/API contracts, error behavior, or scope boundaries. Ask focused, concrete clarifying questions rather than making silent assumptions.
2. **Explore the codebase**: Inspect relevant modules, existing conventions, existing test files/suites, and recent patterns. For large or unfamiliar codebases, you may delegate read-only exploration to the `planner` subagent if available.
3. **Design for minimal code**: Prefer extending existing abstractions and standard library features over introducing new layers or dependencies. Call out any code that can be deleted or simplified.
4. **Assess risks early**: Identify edge cases, concurrency/race conditions, security implications, performance hot spots, and upgrade/downgrade or migration safety (rolling `N`/`N-1` compatibility, backward-compatible schemas/configs).
5. **Structure the plan for fast, complete TDD**: Break work into small, ordered vertical slices where each slice lists:
   - **Test strategy by tier** (preferring to **extend existing test files** before adding new ones, to keep CI/CD fast):
     - **Unit tests** *(complete coverage)*: All logic branches, edge cases, and failure paths.
     - **Integration tests** *(only what's needed)*: Real boundary/contract/DB/concurrency interactions that unit tests cannot prove.
     - **E2E tests** *(minimal)*: Only essential end-to-end user journeys—never duplicate unit/integration permutations here.
   - **Files to change** and the minimal implementation needed to pass
   - **Verification command** (exact test/linter command to run)

## Output Format

Present the plan concisely with:
- **Goal & Scope** (what is in and explicitly out of scope)
- **Key Decisions & Trade-offs** (including upgrade/downgrade or security notes if applicable)
- **Ordered TDD Steps** (test cases → implementation → verification per step)
- **Open Questions** (if any remain before implementation)

Wait for user confirmation before starting implementation unless the user explicitly asked to proceed immediately.
