# Agent Rules, Hooks & Skills Standard

Projects work seamlessly across **Antigravity**, **Claude Code**, and **Codex** from a single source of truth—no duplicated rules or divergent check scripts.

## Single-Source Instructions

- **`AGENTS.md` is the canonical instruction file** at the repo root (and optionally in major sub-packages of a monorepo).
- **`CLAUDE.md` contains only `@AGENTS.md`**, using Claude Code's `@` include syntax to reference `AGENTS.md` without duplicating instructions.
- Keep `AGENTS.md` dense, scannable, and operational:
  - What the project is and its key docs (`docs/design.md`, `DESIGN.md`, `CODING_STANDARDS.md`).
  - Setup and exact `mise run` commands.
  - Definition of done (including UI checks when applicable).
  - Hard "Never" boundaries (deploying, remote migrations, generated files, adding unapproved deps).
  - Short recipes for adding a module, route, schema change, or behavior.
  - Directory map.
- Put detailed judgment calls and architectural invariants in `CODING_STANDARDS.md`, and product/system decisions in `docs/design.md` (and `DESIGN.md` for visual systems).

## Universal Verification Hooks (`mise` + `hk`)

Every harness delegates checks to the same `hk.pkl` through `mise -q exec` (agent hooks execute in a plain shell where `mise` may not be activated; `-q` keeps mise notices out of the hook's JSON reply). Run one agent per worktree; a session deliberately sharing a checkout with another agent starts with `AGENT_STOP_HOOK=off`, which skips the hook for that session only:

- **Claude Code (`.claude/settings.json`):**
  - `Stop` hook runs `[ "${AGENT_STOP_HOOK:-on}" = off ] || mise -q exec -- hk agent stop-hook --target claude-code --timeout 570`.
  - Optional `PostToolUse` (`Edit|Write`) hook on slower stacks (like Astro/ESLint) runs `hk fix` on the edited file.
  - Explicit `permissions.allow` for read-only and local `mise run` tasks. Deny rules and guard hooks (for example against pushes, deploys, or remote migrations) are a personal choice; no default deny list is shipped.
- **Codex (`.codex/hooks.json`):**
  - `Stop` hook runs the same command for `--target codex`, from the repository root.
- **Antigravity & hosts without repo hooks:**
  - Agents run `mise run fix` and `mise run verify` before handing back work.

Template files live in [configs/agents/](../../configs/agents/).

## Agent-Ready Repos

Small additions that let an agent start from a fresh checkout and work without colliding with a human:

- **Cloud bootstrap plus doctor.** [`agent-setup.sh`](../../configs/scripts/agent-setup.sh) installs `mise` if missing, then runs `mise trust`, `mise install --locked`, and a frozen dependency install. Run it from a `SessionStart` hook with `--hook`: it does nothing outside cloud sessions (`CLAUDE_CODE_REMOTE=true`) and sends its output to stderr so the hook's stdout stays clean. [`agent-doctor.sh`](../../configs/scripts/agent-doctor.sh) prints a pass/fail readiness report: tools present, mise trusted, dependencies installed, hooks installed.
- **One agent per worktree.** [`worktree-setup.sh`](../../configs/scripts/worktree-setup.sh) copies the gitignored files allowlisted in `.worktreeinclude` ([example](../../configs/git/worktreeinclude.example)), runs `mise trust` explicitly in the new worktree (trust is per path), and installs dependencies.
- **Generated files** are marked `linguist-generated=true` ([example](../../configs/git/gitattributes.example)) and updated only through their generator.
- **Agent detection.** The optional `AGENT` snippet in [`mise.base.toml`](../../configs/mise/mise.base.toml) is `1` when a coding-agent environment variable is set, with a manual override, so a project can make agent runs safe by default (for example, mocked upstreams).
- **Check before starting the dev stack.** For multi-process stacks, expose `dev:status`, `dev:logs <process>`, and `dev:restart <process>` tasks (patterns in `mise.base.toml`). Run `dev:status` before `dev`: a second copy collides on ports. Diagnose a failing process from its logs instead of starting another stack.
- **Stop only what you started.** Leave the developer's running processes alone, and kill by PID rather than by process name.

CI defaults live in [`ci.yml`](../../configs/github/ci.yml) and [`dependabot.yml`](../../configs/github/dependabot.yml).

## Cross-Agent Skills (`cstack/skills/`)

See [skills.md](skills.md) for the full skill distribution standard and curated community skill catalog.

`cstack` stores custom skills (and any selectively customized community skills with `UPSTREAM.md`) in standard `skills/<name>/SKILL.md` directories so they work with `bunx skills add`, Microsoft `apm`, or local symlinks (`mise run install:skills`).

### Installing Locally

Run `mise run install:skills` from inside `cstack`. It symlinks each `skills/<name>` directory into:
- `~/.gemini/antigravity/skills/` (Antigravity)
- `~/.claude/skills/` (Claude Code)
- `~/.codex/skills/` (Codex)

Because they are symlinks, pulling `cstack` updates every harness immediately. Community skills stay opt-in (globally via `mise run install:skills:community` or `configs/agents/apm.global.yml`, and per project during `cstack-init`).

### Resolving `cstack` Inside a Skill

Skills locate `cstack` docs and configs in this order:
1. Resolve the skill's own real path (`SKILL.md` lives inside `<cstack-root>/skills/<name>/SKILL.md`), so `../../docs/` and `../../configs/` are always directly readable on local machines.
2. If running in a remote or cloud environment without the local checkout, fetch the needed files from the `cstack` GitHub repository via `gh api` (read-only, without cloning).

## Project-Local Library Docs

Fast-moving libraries (such as TanStack Router, TanStack DB, and MCP SDKs) ship current docs or skills inside `node_modules/`. Note their locations in `AGENTS.md` so agents read installed docs instead of relying on stale memory.

## Browser Verification

When an agent needs to inspect or interact with a running web app:

1. **Use harness-native browser tools first** when the active environment provides them (e.g., a shared preview panel).
2. **Use `vercel-labs/agent-browser`** (native Rust CDP CLI, pinned in `mise.toml` when used) when harness tooling is unavailable or does not fit (such as terminal-only agents or scripted screenshot checks).

Skip Playwright CLI/MCP and Chrome DevTools MCP.
