#!/usr/bin/env bash
# Ready a new git worktree: copy the gitignored files listed in .worktreeinclude
# from the main worktree, trust mise here once, and install dependencies.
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

if [ -f .worktreeinclude ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  # git has no "ignored AND matches this file" query, so list what the allowlist
  # matches, drop its `!` exclusions, and keep only what .gitignore also ignores.
  grep '^!' .worktreeinclude | sed 's/^!//' >"$tmp/excludes" || true
  grep -v -e '^!' -e '^#' -e '^$' .worktreeinclude >"$tmp/includes" || true
  (
    cd "$main"
    git ls-files -o -i --exclude-from="$tmp/includes" |
      { git check-ignore --stdin || true; } |
      { if [ -s "$tmp/excludes" ]; then
          git ls-files -o -i --exclude-from="$tmp/excludes" | sort >"$tmp/skip"
          sort | comm -23 - "$tmp/skip"
        else cat; fi; }
  ) | while IFS= read -r f; do
    [ -f "$main/$f" ] && [ ! -e "$root/$f" ] || continue
    mkdir -p "$root/$(dirname "$f")"
    cp -p "$main/$f" "$root/$f"
  done
fi

mise install --locked
# Replace with the project's frozen install.
mise exec -- bun install --frozen-lockfile
