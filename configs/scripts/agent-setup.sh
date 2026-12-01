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

if ! command -v mise >/dev/null; then
  echo "mise is not installed. Install it from https://mise.jdx.dev and rerun." >&2
  exit 1
fi

mise trust
mise install --locked
# Replace with the project's frozen install (bun install --frozen-lockfile,
# pnpm install --frozen-lockfile, go mod download, ...).
mise exec -- bun install --frozen-lockfile

mise exec -- bash scripts/agent-doctor.sh
