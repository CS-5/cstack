---
name: ship
description: Finish the current branch end to end: simplify, fix, verify, commit, rebase onto the base branch, push, and open the PR. Use when asked to "ship", "ship it", "finish this branch", or "push and open a PR".
disable-model-invocation: true
---

# Ship

Invoking this skill is the user's explicit request to push and open a PR. Nothing else pushes.
Any failing gate stops the run with a report of the failure; fix its cause or hand it back, never route around it.

1. **Base branch.** The one `AGENTS.md` names for integration, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name` (or `git symbolic-ref refs/remotes/origin/HEAD`). If the branch sits in a stack (`gh stack view`), its base is the parent branch.
2. Run the `simplify` skill on the branch's diff against the base, if available.
3. `mise run fix`, then `mise run verify`. Both must exit clean. Without those tasks, run the project's documented fix and verify commands.
4. Commit what remains. Follow the project's commit conventions; add issue-closing trailers only if the project uses them.
5. `git fetch origin`, then rebase onto `origin/<base>` (never merge the base in). Re-run step 3 if the rebase brought in changes.
6. Push and open the PR against the base, with title and body from a `pr` skill if one exists. In a stack, target the parent and join the stack.

Done when the PR exists and its URL is reported.
