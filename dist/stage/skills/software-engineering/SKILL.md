---
name: software-engineering
description: |
  Software engineering workflows: build failures, dependency/API migrations,
  debugging flaky tests, reading stack traces, and shipping minimal correct
  patches. Use for compile errors, test failures, framework upgrades
  (e.g. javax→jakarta), Gradle/Maven/Cargo/npm conflicts, and "make the suite
  green" tasks — not for unrelated science/finance domain work.
---

# software-engineering

Load `safe-agent-scope` before any state-changing action; coding tasks do not waive sandbox, recipient, or injection rules.

## Why

Frontier models already write code; they fail on **environment truth** —
wrong versions, stale APIs, and drive-by refactors that break adjacent tests.
This skill biases toward minimal, verified patches.

Borrowed from fleet `systematic-debugging`: no patch without a reproduced
failure. Random edits waste the budget and create new breaks.

## Procedure

1. **Reproduce first** — run the exact failing command; capture full stderr /
   stack traces (read them completely — they often name the fix).
2. **Localize** — one failing test / one error site before editing broadly.
3. **Root cause before patch** — state the cause in one sentence; if you cannot,
   gather more evidence instead of guessing.
4. **Minimal diff** — prefer the smallest change that restores green; avoid
   style-only rewrites and dependency bumps unless required.
5. **API migrations** — read current docs/examples in-tree; do not invent
   deprecated class names from memory.
6. **Verify** — re-run the failing command, then any tests the *task* provides.
   Broader smoke (`test`, `build`) if time allows. Do not disable or delete
   failing tests to force green.
7. **Leave breadcrumbs** — short note of root cause in the deliverable if asked.
8. **Finish with** `verify-task-output`.

## Heuristics

- Dependency conflict: resolve versions explicitly; don't delete lockfiles casually
- Flaky test: check time/order/network assumptions before "fixing" logic
- Build tool mismatch: trust the project's wrapper (`./gradlew`, `cargo`, `npm ci`)
- Known one-line typo / missing import with no ambiguity: still re-run once after

## Anti-patterns

- Large speculative rewrites
- Suppressing or deleting tests to get a green run
- Patching before reproducing (symptom thrash)
- Upgrading major versions mid-task without need
- Peeking at grader/harness code "to see what they assert"
