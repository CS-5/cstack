#!/usr/bin/env bash
# Pass/fail readiness report for a checkout. Run through `mise exec --` so it
# checks the environment tasks will inherit.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

failures=0
check() {
  local description=$1
  shift
  if "$@" >/dev/null 2>&1; then
    printf 'OK: %s\n' "$description"
  else
    printf 'MISSING: %s\n' "$description" >&2
    failures=$((failures + 1))
  fi
}
tools_installed() { [ -z "$(mise ls --current --missing)" ]; }
mise_trusted() { mise trust --show | grep -q ': trusted'; }
hooks_installed() { [ -x "$(git rev-parse --git-path hooks/pre-commit)" ]; }

check 'git, mise, and hk on PATH' bash -c 'command -v git && command -v mise && command -v hk'
check 'mise config trusted' mise_trusted
check 'mise tools installed' tools_installed
# Replace with the project's dependency directory.
check 'dependencies installed' test -d node_modules
check 'git hooks installed' hooks_installed

if [ "$failures" -ne 0 ]; then
  echo 'Run bash scripts/agent-setup.sh to prepare this checkout.' >&2
  exit 1
fi
