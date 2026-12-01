# Test-pruning campaign

Campaign mode prunes one subsystem's whole test surface in one PR. The authoring gate, evidence, and validation in [SKILL.md](SKILL.md) apply to every lane. Each step ends on its done criterion; do not start the next early.

1. **Baseline.** Record the subsystem's test and support line counts and each test file's pass/fail at a pinned base SHA. Baseline failures go in their own list; they are often real bugs, not stale tests. Done: every in-scope file has a result.
2. **Lanes.** Split the surface along production owner boundaries, not file prefixes. Include the subsystem's cases at shared boundaries and its end-to-end harness tests. Done: every test file belongs to exactly one lane.
3. **Ledger per lane.** Read every assigned test in full, with its production owner. Mark each declaration (a table-driven test is one unless rows differ):
   - `R` retain, naming the contract and the bug it catches;
   - `F` keep the contract, repair the assertion (e.g. a vacuous negative);
   - `C` consolidate into a named owner that absorbs it first;
   - `D` delete, naming the proof that remains or why no contract exists.

   Judge by assertions, not names. Done: every declaration has a mark and an evidence line.
4. **Layer plan.** The ledger is input, not the edit list. Look for redundant layers (suites replaying one shared component through mocks around stronger real-boundary suites) and name the keeper per contract; prefer a real boundary with a fake network over a mocked collaborator. Done: each lane names retired files, keepers, carried assertions, and the test-only seams unlocked.
5. **Cutover.** Edit lane by lane; serialize shared-harness changes through one owner. Remove the seams each lane unlocks. Update CI routing and any size baselines. Record durable test-ownership rules in the subsystem's `AGENTS.md`. Done: every plan applied and keepers pass.
6. **Preservation review.** Compare deleted coverage against keepers per boundary group, looking for contracts that lost their only proof and assertions that cannot fail. For each restored contract, mutate the production owner once, confirm the keeper goes red, then restore the source exactly. Done: every gap restored or rejected with evidence, each restore with a caught mutation.
7. **Product defects.** A baseline failure that survives into a keeper is a bug: fix it at its owner in a separate commit, proven through the real flow with a control run that reverts the fix. Log unrelated discoveries as follow-ups.
8. **Reconcile.** Rebase onto the base branch (stacks and repo policy permitting). Where the base modified a file the campaign deleted, keep the deletion and port the new contract into a keeper. Rerun the whole subsystem suite on the final head.

Hand off with the SKILL.md report plus baseline and final line counts, lanes, retired layers and keepers, preservation gaps with their mutations, and defects with control proof.
