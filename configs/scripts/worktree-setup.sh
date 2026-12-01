#!/usr/bin/env bash
# Ready a new git worktree: trust mise here once and install dependencies.
# Idempotent; run it from the new worktree (a worktree-manager pre-start hook is
# a good caller).
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')

if [ "$main" = "$root" ]; then
  echo "worktree-setup: this is the main checkout; run it from a linked worktree." >&2
  exit 0
fi

# Each worktree is a distinct path, so mise's trust is per worktree and must be
# granted explicitly; hosts running mise in paranoid mode refuse to read config
# until then.
mise trust

mise install --locked
# Replace with the project's frozen install.
mise exec -- bun install --frozen-lockfile
