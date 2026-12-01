# cstack

> [!NOTE]
> `cstack` is a work in progress and not final. Standards, configs, and skills here are actively evolving and subject to change.

## Approach

Rather than maintaining boilerplate templates that quickly rot, `cstack` documents what I build with and why, paired with canonical configs and agent skills so AI tools can spin up or audit projects cleanly. I prefer native binaries (`mise`, `hk`, `oxlint`, `oxfmt`, `tsrs`, `bun`, `golangci-lint`), strict type safety, and a 7-day dependency age gate so feedback stays fast and rules are enforced mechanically. Most web projects are React SPAs (Vite, TanStack, Tailwind, Hono) or static Astro sites deployed on Cloudflare using its native primitives, with Go or Bun for CLIs and hosted services. Code should stay well organized without needless abstraction, comments should explain why instead of restating code, and tests should earn their place by guarding tricky logic or security boundaries rather than chasing coverage.

## Architecture (3 Layers)

1. **Specs & Decisions (`docs/`):** Modular documents recording *what* is chosen, *why*, *how it is enforced*, and *when to break the rule*. Agents load only the standards and archetype that apply.
2. **Canonical Config Primitives (`configs/`):** Ready-to-copy executable truth (`oxlint.config.ts`, `tsconfig.base.json`, `.golangci.yml`, `mise.base.toml`, `hk.base.pkl`, agent hook templates, vendored `anti-slop` gap rules, a git workflow config, and agent bootstrap scripts).
3. **Cross-Agent Skills (`skills/`):** Standard `SKILL.md` workflows usable across Antigravity, Claude Code, and Codex with no custom CLI or npm package.

## Quick Start: Ask Your Agent

Nothing to install or clone. Paste one of these into any coding agent:

- **New project** (applies `cstack`'s defaults):
  > Set up this folder as a new project with cstack (https://github.com/CS-5/cstack). Read `skills/cstack-init/SKILL.md` from that repo and follow it, fetching the docs and configs it references from the same repo.
- **Existing repo** (adopts what is already there):
  > Audit this repo against cstack (https://github.com/CS-5/cstack). Read `skills/cstack-audit/SKILL.md` from that repo and follow it. Ask me what to keep or replace before changing anything.
- **Git settings** (machine-wide):
  > Show me the settings in `configs/git/gitconfig` from https://github.com/CS-5/cstack, then add the ones I approve to my `~/.gitconfig`.

## Quick Index

### Core & Standards
- [docs/principles.md](docs/principles.md): Core philosophy, code style, comment discipline, git workflow, and dependency policy.
- [docs/standards/tooling.md](docs/standards/tooling.md): `mise`, `hk`, Bun (default) vs. pnpm, Vite, `tsrs`, `knip`, and the 7-day release age gate.
- [docs/standards/linting.md](docs/standards/linting.md): Strict TypeScript, Oxlint hybrid stack, Oxfmt, and `golangci-lint` v2.
- [docs/standards/cloudflare.md](docs/standards/cloudflare.md): `cf` CLI, `cloudflare.config.ts`, first-party bindings, Workers Static Assets, and free-tier discipline.
- [docs/standards/testing.md](docs/standards/testing.md): The Testing Charter: high-signal tests only, mechanical anti-bloat rules, and *Break It to Prove It*.
- [docs/standards/agents.md](docs/standards/agents.md): Single-source `AGENTS.md`, `@AGENTS.md` `CLAUDE.md` shim, `hk` stop hooks, safety deny lists, and skill installation.
- [docs/standards/skills.md](docs/standards/skills.md): Custom, vendored, and community skill catalog (global and per-archetype) with installer-agnostic setup.

### Archetypes
- [docs/archetypes/web-spa.md](docs/archetypes/web-spa.md): Vite + React 19 (Compiler) + Tailwind v4 + shadcn/Base UI + TanStack + Hono + Cloudflare Workers + Valibot + Drizzle.
- [docs/archetypes/web-static.md](docs/archetypes/web-static.md): Static Astro + Tailwind v4 on Cloudflare (with TS 6 + ESLint/Prettier carve-out).
- [docs/archetypes/ts-service.md](docs/archetypes/ts-service.md): Bun CLI or Docker/self-hosted Hono + Drizzle (SQLite/PostgreSQL).
- [docs/archetypes/go-app.md](docs/archetypes/go-app.md): Go stdlib-first CLIs and services with Zap, Goose, `go-sqlbuilder`, and `golangci-lint` v2.

### Skills
- [skills/cstack-init/SKILL.md](skills/cstack-init/SKILL.md): Interview and scaffold a new project from `cstack`.
- [skills/cstack-audit/SKILL.md](skills/cstack-audit/SKILL.md): Audit an existing repo for drift and low-signal tests.
- [skills/cstack-refresh/SKILL.md](skills/cstack-refresh/SKILL.md): Check upstream tooling/rules and propose updates to `cstack`.
- [skills/cstack-retro/SKILL.md](skills/cstack-retro/SKILL.md): Harvest real-world lessons from a project back into `cstack`.

Optional personal workflow skills (install any one with `bunx skills add CS-5/cstack -g --skill <name>`):

- [skills/test-audit/SKILL.md](skills/test-audit/SKILL.md): Authoring gate and audit workflow for the Testing Charter.
- [skills/deslop/SKILL.md](skills/deslop/SKILL.md): Strip AI slop from the branch's diff against the base branch.
- [skills/land-cleanup/SKILL.md](skills/land-cleanup/SKILL.md): Remove merged branches and clean worktrees after landing.
- [skills/stack-rebase/SKILL.md](skills/stack-rebase/SKILL.md): Rebase a stack of dependent branches onto a moved base branch and verify each layer.
- [skills/status-brief/SKILL.md](skills/status-brief/SKILL.md): Summarize in-flight work and surface the next blocking decision.
- [skills/review-checkout/SKILL.md](skills/review-checkout/SKILL.md): Move an agent's branch into the main checkout for review.
- [skills/fix-ci/SKILL.md](skills/fix-ci/SKILL.md): Diagnose and fix failing CI on a PR or branch.

## Installing Skills

Pick whichever workflow fits how you use `cstack`:

- **Quick global install (no clone required):**
  ```bash
  bunx skills add CS-5/cstack -g
  ```
- **Local clone or fork (copies into Antigravity, Claude Code, and Codex; skips skills that already exist there, and re-copy after pulling to update):**
  ```bash
  mise run install:skills
  ```
- **Optional global community skills** (see [docs/standards/skills.md](docs/standards/skills.md) for the curated catalog and APM manifests):
  ```bash
  mise run install:skills:community
  ```

With the skills installed, invoke `cstack-init` in a new empty folder or `cstack-audit` in an existing repo.
