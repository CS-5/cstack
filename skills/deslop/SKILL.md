---
name: deslop
description: Remove AI code slop from the current branch's diff against the base branch. Use when asked to "deslop", clean up AI-generated code, or strip needless comments and defensive code from a branch.
---

# Deslop

Diff the branch against its base branch (the one `AGENTS.md` names for integration, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`, or without `gh` `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), else ask the user) and remove AI slop introduced on this branch. Touch only lines the branch added.

Slop includes:

- Comments a human wouldn't add, or that are inconsistent with the rest of the file, including narration of the change itself.
- Defensive checks or try/catch blocks abnormal for that area, especially on trusted or already-validated paths.
- Casts to `any` (or equivalent) used to get around type errors; fix the type instead.
- Any other style inconsistent with the surrounding file.

Run `mise run fix` afterward (or the project's formatter). Report in 1-3 sentences what you changed.
