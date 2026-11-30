---
name: review-checkout
description: Move an agent's branch into the user's main checkout so the user can review or test it. Use when asked to "check this out in my main checkout", "let me review it", or "hand off the branch".
---

# Review checkout

Free the agent's branch from its worktree and check it out in the main checkout. Do not start dev servers or run checks; the user does that.

1. Identify the branch and its worktree (`git worktree list --porcelain`). The main checkout is the first entry.
2. Verify the main checkout is clean: `git -C <main> status --porcelain`. If dirty, stop and tell the user; do not stash or discard.
3. If the worktree has changes, stop and report them (commit them first only if the user asked). A clean worktree: `git worktree remove <path>`.
4. `git -C <main> checkout <branch>`.
5. Report the branch, its HEAD short SHA, and whether it is pushed. Do not push.
