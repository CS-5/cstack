---
name: land-cleanup
description: Clean up local branches and worktrees after a branch or stack has merged. Use when asked to "clean up after merge", "land cleanup", "prune merged branches", or remove merged worktrees.
---

# Land cleanup

Run after a branch or stack merges. Nothing is removed before the user has seen the list.

1. `git fetch --prune`, then note the base branch: the one `AGENTS.md` names for integration, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`, or without `gh` `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), else ask the user.
2. **Inventory.** Build the removal list:
   - Merged branches: `gh pr list --state merged --json headRefName -q '.[].headRefName'` intersected with local branches, plus local branches whose upstream is gone (`git branch -vv`, `: gone]`). Without `gh`, use `git branch --merged <base>`; squash-merged branches won't show there, so ask before deleting those.
   - Worktrees (`git worktree list --porcelain`) checked out on those branches. Mark each clean or dirty (`git -C <path> status --porcelain`).
   - Never include the base branch, the current branch, or the main checkout's branch.
3. **Show the plan**: branches to delete, clean worktrees to remove, and anything skipped with the reason.
4. **Skip and ask** about anything unmerged, dirty, or with unpushed commits (`git log @{u}..` or no upstream). Never delete that work on your own.
5. On approval: `git worktree remove <path>` for clean worktrees, then `git branch -D <branch>` for the listed branches (`-D` is needed because squash merges leave them looking unmerged; the merged check is the proof).
6. If the user named a branch, check it out in the main checkout and fast-forward it (`git pull --ff-only`). Otherwise leave HEAD alone.
7. Report what was removed and what was left, with why.
