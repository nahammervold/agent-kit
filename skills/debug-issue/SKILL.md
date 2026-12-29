---
name: debug-issue
description: >-
  Systematic root-cause debugging and troubleshooting workflow (reproduce,
  isolate, hypothesize, verify, add regression test, fix minimally). Use when
  the user asks to debug an error, investigate a bug, fix a flaky test, or
  troubleshoot unexpected behavior.
---

# Debug & Troubleshoot Issue

Follow a disciplined, evidence-driven debugging loop—never guess blindly or patch symptoms without confirming the root cause.

## Steps

1. **Gather evidence (do not assume)**:
   - Collect the exact error message, stack trace, logs, failing command, and environment details. If critical reproduction context is missing, ask focused clarifying questions first.
   - **Use available MCP integrations safely**: If ticketing, observability, logging, metrics, error-tracking, or production-query MCP servers are available, query relevant tickets, traces, logs, and metrics (and pass the gathered context along if delegating to `debugger`).
     - **Production safety guardrails**: Keep all production queries **strictly read-only** and tightly bounded (time range, limit/filters) to avoid impacting live systems. Never mutate production state, and never copy PII, credentials, or sensitive customer data into code, tests, commits, or PRs.
   - Check recent changes (`git log -n 10 --oneline`, `git diff`) when investigating a regression.
2. **Reproduce deterministically**:
   - Reproduce the failure locally before changing production code.
   - Capture the reproduction as a failing test at the lowest test-pyramid tier that reproduces it (**Unit** > **Integration** > **E2E**), checking existing test files first and extending them before creating new ones.
   - **Host/environment fallback**: If the issue only reproduces on the user's host or an environment the agent cannot access directly (e.g., OS/GUI, device, sandboxed network/auth), generate a minimal, safe, **standalone repro script** (e.g., in `/tmp` or a gitignored path) that prints clear `PASS`/`FAIL` output and exits non-zero on failure. Iterate with the user until it reliably reproduces the bug, then re-run it after the fix to verify.
3. **Isolate & verify the root cause**:
   - Form 1–3 explicit, testable hypotheses and narrow down with targeted code reading, minimal instrumentation, or `git bisect`—avoid shotgun edits.
   - For complex bugs (concurrency/race conditions, memory leaks, unfamiliar modules), you may delegate read-only root-cause investigation to the `debugger` subagent if available.
   - Confirm the root cause with concrete evidence (`file:line`, observed state, why it fails) before writing the fix.
4. **Apply a minimal root-cause fix**:
   - Fix the underlying cause rather than masking the symptom. Prefer less code and avoid unrelated refactors.
   - Check for sibling bug sites or related edge cases (e.g., race conditions, null/empty inputs, rollback/compatibility impact).
5. **Verify & clean up**:
   - Confirm the new/extended regression test now passes and run the full relevant test suite and linters, reporting exact commands and pass/fail results.
   - Remove any temporary debug logging, instrumentation, or standalone repro scripts.
   - Update doc comments or project documentation if public behavior changed.

## Output Format

Summarize concisely:
- **Root Cause**: Exact `file:line` and why it failed.
- **Fix**: Minimal change applied.
- **Regression Test & Verification**: Existing/new test updated (and pyramid tier) plus exact test/linter commands and results.
