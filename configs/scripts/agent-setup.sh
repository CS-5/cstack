#!/usr/bin/env bash
# Bootstrap a fresh checkout or cloud sandbox: mise, trusted config, locked
# tools, frozen dependencies. Safe to rerun. Wire it to a SessionStart hook with
# `bash scripts/agent-setup.sh --hook`.
set -euo pipefail

hook=false
case "${1:-}" in
  --hook) hook=true ;;
  "") ;;
  *) echo "Usage: bash scripts/agent-setup.sh [--hook]" >&2; exit 1 ;;
esac

# Hooks run in every session; only cloud sandboxes need a bootstrap.
if $hook && [ "${CLAUDE_CODE_REMOTE:-}" != true ]; then
  exit 0
fi
# A SessionStart hook's stdout is read as context, so route all output to stderr.
if $hook; then
  exec 1>&2
fi

cd "$(git rev-parse --show-toplevel)"
export MISE_CHECK_NEW_VERSIONS=false

mise_bin=$(command -v mise || true)
if [ -z "$mise_bin" ]; then
  mise_bin="$HOME/.local/bin/mise"
  [ -x "$mise_bin" ] || curl --fail --silent --show-error --location --retry 3 https://mise.run | sh
fi
mise_dir=$(dirname "$mise_bin")
export PATH="$mise_dir:$PATH"

mise trust
mise install --locked
# Replace with the project's frozen install (bun install --frozen-lockfile,
# pnpm install --frozen-lockfile, go mod download, ...).
mise exec -- bun install --frozen-lockfile

mise exec -- bash scripts/agent-doctor.sh
