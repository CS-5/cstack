# <Project Name>

<One-paragraph summary of what this project is, its runtime, and its deployment target.>

Read before making changes:

- [docs/design.md](docs/design.md) — product and architectural decisions. Update it when a decision changes.
- [CODING_STANDARDS.md](CODING_STANDARDS.md) — code conventions and architectural boundaries.
- [DESIGN.md](DESIGN.md) — visual design language and tokens (for UI projects).

## Setup

```bash
mise trust && mise install
mise run hooks:install
```

Under `mise` paranoid trust mode, editing `mise.toml` revokes trust; re-run `mise trust` before running tasks.

## Commands

| Command | What it does |
| --- | --- |
| `mise run check` | `hk check` over changed files (same steps as the agent stop hook; pre-commit runs the style subset) |
| `mise run check:all` | The same checks over all files |
| `mise run fix` / `fix:all` | Auto-format and auto-fix lint over changed files / all files |
| `mise run verify` | Pre-handoff gate: checks over the change since the base branch, plus tests |
| `mise run typecheck` | Typecheck all project references |
| `mise run lint` | Type-aware lint (warnings fail) |
| `mise run fmt` / `fmt:check` | Format or verify formatting |
| `mise run test` | Run high-signal tests |
| `mise run dev` | Start local development server |
| `mise run build` | Production build |

## Inspect the UI

<!-- Web only. Keep applicable steps, supply the local sign-in path and role,
     and use the production build preview command for static sites. -->

1. For a fresh worktree with fixtures, run `mise run db:reset` once after setup. This replaces local demo data. Skip it on restarts to preserve edits.
2. Reuse this worktree's server or start it with `mise run dev`. Open the URL it prints. Use separate ports and browser sessions for concurrent worktrees.
3. Explore directly with the agent environment's browser tools. If they cannot do the job, use `mise exec -- agent-browser --session <name> open <url>` with a unique session name. Reuse it for `snapshot -i`, `screenshot` and `close`. If the CLI cannot find a browser, run `mise exec -- agent-browser install` once.

## Done Means

1. `mise run verify` passes (run `mise run fix` first). Agent turn-end hooks run `hk agent stop-hook` on changed files; hosts without repo hooks run `fix` and `verify` themselves. Fix root causes; never loosen a rule or skip a hook.
2. UI changes have been inspected in the running app at desktop and mobile (390px) widths, in light and dark modes.
3. Relevant docs (`docs/design.md`, `DESIGN.md`, `CODING_STANDARDS.md`) still match the code.

## Never

- Hand-edit generated files (migrations, generated route trees, `.cloudflare/types/`, lockfiles); update them only through their generator or package manager.
- Add a dependency without asking, or bypass the 7-day release-age gate without explicit approval.
- Write bloated DOM/UI tests, snapshot tests, or mock-mirroring tests (see `CODING_STANDARDS.md`).

## Git

- Prefer rebasing onto the base branch over merging it in; merge feature branches with `--no-ff`.

## `CLAUDE.md`

`CLAUDE.md` contains only `@AGENTS.md` to reference this file. Always edit `AGENTS.md`.
