---
name: address-review
description: Work through the review threads on a GitHub pull request, from Copilot or a human reviewer: triage, fix, reply, resolve. Use when asked to address, handle, or respond to PR review comments or review feedback on a PR.
---

# Address review

The review's threads are a work queue: every unresolved thread ends with a fix, a reasoned decline, or a question for the user, and the user sees the whole ledger before anything is posted to GitHub.

## 1. Fetch the threads

```sh
read owner repo < <(gh repo view --json owner,name -q '.owner.login + " " + .name')
gh api graphql -F n=<pr> -f o="$owner" -f r="$repo" -f query='query($n:Int!,$o:String!,$r:String!){repository(owner:$o,name:$r){pullRequest(number:$n){reviewThreads(first:100){pageInfo{hasNextPage endCursor} nodes{id isResolved isOutdated path line startLine comments(first:50){nodes{author{login} body}}}}}}}' \
  -q '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved | not)'
```

Page with `after: endCursor` while `hasNextPage`. Review summary bodies hold findings too: `gh pr view <pr> --json reviews`.

## 2. Triage

For each thread decide **fix**, **decline**, or **ask**, judged against the project's `AGENTS.md`, coding standards, architecture docs, and the originating issue or design notes. A reviewer's suggestion is a claim to verify, not an order:

- Confirm the finding against the current code; `isOutdated` threads often no longer apply.
- A finding that contradicts a recorded decision, or one of its rejected alternatives, is a decline citing that decision.
- A finding that would change product behavior is an **ask**.

Show the user the triage table (thread, path:line, verdict, one-line reason) before fixing, batching every **ask** into one question round.

## 3. Fix

- Fix each finding in the PR whose diff introduced the line. In a stack, that may be a lower branch; restack the branches above it.
- One commit per finding, or per cluster sharing one root cause.
- When a fix changes behavior, add or update the test that pins it (`test-audit` governs the test).
- Run `mise run fix` then `mise run verify` before handing back (or the project's documented gate).

## 4. Reply and resolve, on the user's go-ahead

Pushing and posting need the user's approval of the ledger. Then:

- Reply to every addressed thread: `Fixed in <short sha>.` or `Not changing: <reason>.`
- Resolve fixed threads and declined bot threads. Leave a human reviewer's declined thread open for them to close.

```sh
gh api graphql -f id=<PRRT_…> -f b='<reply>' -f query='mutation($id:ID!,$b:String!){addPullRequestReviewThreadReply(input:{pullRequestReviewThreadId:$id,body:$b}){comment{url}}}'
gh api graphql -f id=<PRRT_…> -f query='mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}'
```

## 5. Report

The final ledger: thread, verdict, commit, reply posted, resolved.
