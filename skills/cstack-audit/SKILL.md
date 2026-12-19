---
name: cstack-audit
description: Audit an existing repository against cstack standards—checking tooling, strict linting, release-age gates, agent hooks, architectural boundaries, and pruning low-signal tests using Break It to Prove It.
---

# cstack-audit

Compare an existing repository against current `cstack` standards and produce a concrete, prioritized drift report (and optionally apply approved fixes).

## Locating `cstack`

The canonical standards and templates are `docs/` and `configs/` in a local checkout of `CS-5/cstack` (beside `skills/`). If there is no local checkout, read them read-only from `CS-5/cstack` via `gh api` without cloning.

## Inventory the Repo's Tools

Before the checklist, identify the repo's archetype (`web-spa`, `web-static`, `ts-service`, `go-app`, or hybrid monorepo) and inventory what it already uses: package manager, linter, formatter, type checker, git-hook runner, task runner, and agent harnesses.

For each tool, offer **keep** or **replace** (the `cstack` default) with a one-line trade-off, and let the user choose. Example: "Keep npm: no migration, but slower installs. Replace with Bun: faster installs and a native release-age gate, but a lockfile migration."

- **Kept tools:** audit the goal, not the tool, and port `cstack`'s rules into that tool's config where an equivalent exists. Example: with eslint kept, apply the `typescript-eslint` strict configs and eslint equivalents of the oxlint rules. Say plainly when a rule has no equivalent.
- **Replaced tools:** audit against the `cstack` default and the matching config template.

## Audit Checklist

Load only the relevant `cstack` docs/configs and inspect these areas. Each item is a goal; the `cstack` tool is the default, and equivalents are fine. Task names are not drift.

1. **Tooling & Supply Chain (`docs/standards/tooling.md`)**
   - Pinned toolchain with a committed lockfile (cstack default: `mise.toml` + `mise.lock`, `idiomatic_version_file_enable_tools = []`).
   - Dependency release-age gate with no unapproved exemptions (cstack default: 7d in mise + `bunfig.toml`/`pnpm-workspace.yaml`).
   - A fast changed-files check and a full gate before handoff, with any names (cstack default: `check` and `verify`; see the task contract in `tooling.md`).
   - One definition of the check steps that hooks and tasks share, and a run that surfaces every issue (cstack default: `hk.pkl` with `fail_fast = false` and explicit `effect` fields on custom steps).

2. **Linting, Formatting & Type Safety (`docs/standards/linting.md`)**
   - Strict TypeScript (cstack default: `tsconfig.base.json` flags intact; `tsrs`, or the documented Astro TS 6 carve-out).
   - Lint warnings fail, and unused disable directives are reported (cstack default: hybrid Oxlint with `@cloudflare/oxlint-config` + `@interfere/landmines` + vendored `anti-slop` gap rules with `UPSTREAM.md`, `--deny-warnings --report-unused-disable-directives`, `@oxlint/plugins` matching `oxlint`).
   - Go (cstack default: `golangci-lint` v2 owning `gofumpt` + `goimports`, `max-same-issues: 0`, `max-issues-per-linter: 0`, strict `nolintlint`, `depguard` modern stdlib rules).
   - Unjustified lint disables, bare type assertions without `// SAFETY:`, or dead code (cstack default: `knip`).

3. **Cloudflare & Architecture (`docs/standards/cloudflare.md`, `docs/principles.md`)**
   - `cf` CLI + `cloudflare.config.ts` (flag legacy Wrangler configs if migration makes sense).
   - Clear module boundaries (routes/tools thin, logic in services, client isolated from server/DB).
   - Comment discipline: flag narration comments, stale censuses, and meta-commentary.

4. **Testing Charter & "Break It to Prove It" (`docs/standards/testing.md`)**
   - Audit existing test files for banned patterns: DOM/UI interaction tests, snapshots, mock-mirroring tests, type/routing tautologies, or glue tests.
   - Apply **Break It to Prove It**: *"If I invert the core condition or delete the security check, does this test fail?"*
   - Actively recommend **deleting** low-signal or redundant tests, and flag genuine untested high-value zones (auth, permissions, tricky pure logic).

5. **Agent Ergonomics (`docs/standards/agents.md`, `docs/standards/skills.md`)**
   - For web projects, follow the documented path from a fresh worktree to a useful screen. Check that restarts preserve local edits and any fixture reset targets only that worktree. Check the lazy mise pin if the project offers Agent Browser. Browser automation and UI diff artifacts are optional.
   - Single-source `AGENTS.md` with `CLAUDE.md` containing only `@AGENTS.md` (no duplicate instructions).
   - Agent hook files for the harnesses the repo actually uses (cstack default: `.claude/settings.json` with a `Stop` hook and `.codex/hooks.json`; deny rules and guard hooks are the owner's choice, so note them without expecting them).
   - If the repo uses `apm.yml`, confirm `apm.lock.yaml` is committed and archetype-recommended skills from `docs/standards/skills.md` are considered.

## Output Format

Start with a keep/replace table:

| Tool | Repo uses | Choice (keep/replace) | Trade-off |
| --- | --- | --- | --- |

Then report findings grouped by severity:
- **High-value fixes** (missing gates, broken boundaries, security/supply-chain gaps, bloated low-signal tests to delete)
- **Moderate drift** (a missing goal from the checklist, outdated vendored `anti-slop` rules)
- **Acceptable intentional deviations** (note why they should stay)

Ask before making sweeping refactors or deleting tests unless the user explicitly asked you to apply fixes immediately.
