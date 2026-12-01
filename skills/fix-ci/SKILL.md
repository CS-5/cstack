---
name: fix-ci
description: Diagnose and fix failing CI on a pull request or branch. Use when asked to "fix CI", "fix the failing checks", or given a red PR number or branch.
---

# Fix CI

Input: a PR number or branch (default: the current branch's PR).

1. **Find failures.** Read the failing logs from whatever CI the repo uses; for GitHub Actions, `gh pr checks <pr>` (or `gh run list --branch <branch> --limit 5`), then `gh run view <run-id> --log-failed` for each failing job. Read the actual error, not just the job name.
2. **Reproduce locally** with the project's gate: `mise run verify`, or the closest documented command for the failing job. If it passes locally, look for environment differences (versions, env vars, ordering, flaky test) before assuming CI is wrong.
3. **Fix the root cause.** Never loosen the check: no skipped tests, weakened assertions, raised thresholds, lint disables, or `|| true`. A flaky test is a bug to fix or report.
4. Re-run the gate until clean (`mise run fix` first if the project has it).
5. Commit the fix on the branch. Push only if the user asked; otherwise report the commit and stop.
6. Report the cause, the fix, and the proof run. If the failure is infra (outage, secrets, runner), say so rather than patching code.
