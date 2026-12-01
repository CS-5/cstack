---
name: stack-rebase
description: Rebase a stack of dependent branches onto a moved base branch in one pass, then verify every layer. Use when asked to "restack", "rebase the stack", "update the stack onto main", or when the base branch moved under a chain of branches.
---

# Stack rebase

A stack is a chain of branches where each builds on the one below. Rebase the whole chain onto the base branch; never merge the base branch into any layer.

1. **Map the stack.** Find the base branch (the one `AGENTS.md` names for integration, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`, or without `gh` `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), else ask the user) and the layers, bottom to top. With the `gh stack` extension, `gh stack view` lists them; otherwise follow PR bases (`gh pr list --json headRefName,baseRefName`); without `gh`, read the chain from `git log --oneline --decorate --graph --branches`, or ask. Confirm every layer is committed and clean.
2. **Rebase in one pass.** `git fetch`, check out the top branch, then:

   ```bash
   git rebase --update-refs origin/<base>
   ```

   `--update-refs` moves every lower layer's branch along with the top, so each conflict is resolved once. A `gh stack`-tracked stack can use `gh stack rebase` instead.
3. **Resolve conflicts carefully.**
   - **Modify/delete:** when the base deleted a file a layer modified, `git add -A` brings the file back. Decide whether the change still belongs elsewhere, then `git rm` the file.
   - **Ordered artifacts** (migration numbers or timestamps, changelog entries): renumber the layer's entries after the base's newest.
   - **Replayed resolutions:** with rerere on, inspect what a replayed resolution did instead of trusting a clean rebase.
4. **Verify each layer.** For every branch bottom to top, check that it holds only its own commits (`git log --oneline <below>..<branch>`) and run the project's gate (`mise run verify`, or the documented equivalent) on at least the top branch. A layer that no longer has commits of its own has landed in the base: drop it from the stack and retarget the layer above.
5. **Push only when asked**, with `git push --force-with-lease` per branch (or `gh stack push`). Report the new tip of each layer, conflicts resolved, and anything dropped.
