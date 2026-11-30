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
| `mise run check` | `hk check` over changed files (same steps as pre-commit and the agent stop hook) |
| `mise run check:all` | The same checks over all files (CI) |
| `mise run fix` / `fix:all` | Auto-format and auto-fix lint over changed files / all files |
| `mise run verify` | Pre-handoff gate: checks over the change since the base branch, plus changed packages' tests |
| `mise run typecheck` | Typecheck all project references |
| `mise run lint` | Type-aware lint (warnings fail) |
| `mise run fmt` / `fmt:check` | Format or verify formatting |
| `mise run test` | Run high-signal tests |
| `mise run dev` | Start local development server |
| `mise run build` | Production build |

## Done Means

1. `mise run verify` passes (run `mise run fix` first). Agent turn-end hooks run `hk agent stop-hook` on changed files; hosts without repo hooks run `fix` and `verify` themselves. Fix root causes; never loosen a rule or skip a hook.
2. UI changes have been inspected in the running app at desktop and mobile (390px) widths, in light and dark modes.
3. Relevant docs (`docs/design.md`, `DESIGN.md`, `CODING_STANDARDS.md`) still match the code.

## Never

- Push, deploy, run remote DB migrations, set secrets, or run commands against live Cloudflare or production infrastructure.
- Hand-edit generated files (migrations, generated route trees, `.cloudflare/types/`, lockfiles); update them only through their generator or package manager.
- Add a dependency without asking, or bypass the 7-day release-age gate without explicit approval.
- Write bloated DOM/UI tests, snapshot tests, or mock-mirroring tests (see `CODING_STANDARDS.md`).

## Git

- Rebase feature branches onto the base branch before merging; merge with `--no-ff`. Never merge the base branch into a feature branch.

## `CLAUDE.md`

`CLAUDE.md` contains only `@AGENTS.md` to reference this file. Always edit `AGENTS.md`.
