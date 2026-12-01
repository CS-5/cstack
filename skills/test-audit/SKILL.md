---
name: test-audit
description: Workflow for docs/standards/testing.md. Use whenever writing, changing, reviewing, or sweeping tests: an authoring gate for new tests, and an audit procedure for low-value, implementation-coupled, or duplicative tests and the test-only production seams they demand.
---

# Test audit

The value bar is the Testing Charter in `docs/standards/testing.md` (in a `CS-5/cstack` checkout, or read it from `CS-5/cstack` via `gh api`): "No Tests Unless Earned", the high-value and banned lists, and "Break It to Prove It". This skill is the procedure. Read the project's `AGENTS.md` and testing rules first; they win on conflict.

Modes: **authoring** (gate each new test), **audit** (focused sweep), **campaign** (one whole subsystem; read [CAMPAIGN.md](CAMPAIGN.md) first).

## Authoring gate

Before adding or changing a test, answer; a missing answer means don't add it:

1. What behavior, invariant, or contract does it protect, and what credible regression fails it?
2. Why doesn't existing coverage already catch that? One primary owner per contract at the strongest boundary; extend a table case over adding a near-duplicate.
3. Does it need a production seam (export, flag, wrapper, injection hook) no production caller uses? If so, test at the real boundary instead.
4. Apply Break It to Prove It: invert the core condition; the test must fail for the intended reason.

Bug regressions must fail on the pre-fix code, then pass after the fix. One regression at the owner boundary; don't replay it at every layer.

## Audit

1. **Discover, read-only.** Hunt tests that: re-assert source or copy fixtures, compare a value to itself or to the helper under test, mock the behavior they assert, assert only mock calls, restate declared flags or types, or pass for an unrelated reason. Hunt dead production code kept alive only by tests. Prefer a few high-confidence candidates over a speculative inventory.
2. **Judge.** Read the full test, its production owner, callers, overlapping tests, CI routing, and history. Static or slow is not a deletion reason; a test resembling implementation may be the only independent guard of a public, security, storage, or protocol contract. A retained test that fails on baseline is a possible product bug: reproduce and fix the owner.
3. **Record evidence** per candidate before editing: name and location, the failure it can detect, non-test callers of the seam, the stronger remaining proof (or why none is needed), why it exists, what deletion unlocks, risk and the validation command.
4. **Edit** one coherent owner-boundary batch. Delete test-only exports and dead paths rather than aliasing them; move retained regressions to their owners; don't add replacement tests restating the same implementation.
5. **Validate.** Never edit while tests run. Run owner and sibling tests, then `mise run verify` (or the project's gate); check `git diff --check` and `git diff --numstat`, reporting production and test LOC separately.

## Handoff

Report the root cause and removed categories, production simplifications, retained false positives and why, proof actually run, production vs test LOC, and follow-ups.
