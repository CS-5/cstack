---
name: status-brief
description: Give a short status of in-flight work and the next decision it needs. Use when asked "where are we", "what's next", "what's left", "open questions", "status", or to pick up work from another session or thread.
---

# Status brief

Read state; change nothing.

1. **Gather facts** before summarizing; never reconstruct state from memory alone.
   - The conversation or thread being asked about: what was asked, decided, done, and left open. Read it in full when it belongs to another session.
   - Git, for each branch or worktree involved: commits ahead of the base branch (`git log --oneline <base>..<branch>`; base is the branch `AGENTS.md` names for integration, else `git symbolic-ref --short refs/remotes/origin/HEAD`, else ask the user), uncommitted changes, and whether it is pushed (`git status -sb`).
   - Pull requests, when the repo uses them: `gh pr view <branch> --json number,state,isDraft,reviewDecision,statusCheckRollup,url`.
   - The project's issue tracker, when the work is tracked there.
2. **Reconcile.** Compare what was planned against what exists. Flag planned items with no trace in code, commits or the tracker, and decisions that were asked but never answered.
3. **Report**, in order:
   - Status in two or three sentences: what is done, where it lives, and what is pushed.
   - The one or two decisions that block progress, each with a recommendation. Queue the rest and raise them after those are answered.
   - Work that can proceed without input, if any.

Link branches, PRs and files by full path or URL. Skip history the user already knows.
