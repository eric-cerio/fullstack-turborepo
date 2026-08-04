# Changelog

All notable changes to the Turborepo Fullstack Monorepo Governance Framework will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-08-02

Converted the framework from a copy-in file bundle into an installable Claude Code plugin.

### Added
- `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` — the repo root is now the plugin, installable with `/plugin marketplace add ericcerio/fullstack-turborepo`
- `/onboard` command — validates the workspace and scaffolds `CLAUDE.md`, `config.yml`, `config/overrides.yml`, and the required directories
- `/diagnose` command — self-tests plugin integrity, required tooling, and onboarding state
- `hooks/_lib.sh` — shared hook helpers (`hook_read`, `hook_field`, `hook_warn`, `hook_block`, `hook_find_up`, `hook_prettier_bin`)
- `SessionStart` hook — reports plugin version, missing `turbo.json`, non-pnpm lockfiles, and un-onboarded workspaces
- `SessionEnd` hook — writes the session summary
- `templates/` directory for files scaffolded into consuming projects

### Fixed
- **Hooks never fired.** Every matcher used an unsupported expression syntax (`tool == "Bash" && tool_input.command matches "..."`). Claude Code matchers are tool-name patterns, so all 28 hook entries silently no-opped. Rewritten as tool-name matchers dispatching to 9 scripts.
- **Blocking hooks did not block.** They used `exit 1`, which is a non-blocking error. Blocking requires `exit 2`.
- **`git push` hook would hang.** It called `read -r` with no TTY available. Now a non-blocking warning about unstaged and uncommitted changes.
- **Session logs were written once per assistant turn**, not once per session, because they ran on `Stop`. Moved to `SessionEnd`, and skipped entirely when nothing changed.
- **Skills were undiscoverable.** Flat `skills/*.md` files are ignored by Claude Code; each is now `skills/<name>/SKILL.md`.
- Stale Nx references (left over from the v1.1.0 Turborepo migration) removed from 8 agent, command, rule, and skill files.
- Hard-coded Clerk references made provider-neutral in all commands, the security-reviewer agent, and the NestJS/Next.js skill descriptions, matching `auth_provider: jwt`.

### Changed
- **BREAKING**: installation is now `/plugin install` + `/onboard` instead of `bash bin/init.sh <target>`
- **BREAKING**: `bin/` removed — `init.sh` → `scripts/init-workspace.sh`, `validate.sh` → `scripts/validate-plugin.sh`
- **BREAKING**: `skills/<name>.md` → `skills/<name>/SKILL.md`
- **BREAKING**: `examples/CLAUDE.md` → `templates/CLAUDE.md`
- Agents, rules, commands, skills, and hooks are no longer copied into consuming projects — they are read from the installed plugin. Only `CLAUDE.md`, `config.yml`, and `config/overrides.yml` are scaffolded.
- The post-edit TypeScript check is now opt-in via `TURBO_CC_TSC_ON_EDIT=1`; running `tsc --noEmit` on every edit stalled large workspaces
- The stray-documentation guard now allows anything under `docs/`, not just `docs/features/`
- Validator extended to check manifest agreement, name/filename matches, skill directory layout, and hook script existence and executability

### Removed
- `bin/` directory
- `examples/CLAUDE.md` (moved to `templates/`)

## [1.2.0] - 2026-02-24

### Added
- 5 new technology skill libraries: React Native/Expo, JWT Auth, PostgreSQL, Redis, WebSocket patterns
- 4 new senior-level agents: mobile-specialist, realtime-architect, database-architect, api-designer (all Opus)
- 4 new slash commands: /mobile-review, /api-design, /realtime-review, /db-review
- 6 new hooks: Expo config warning, SQL-in-controller warning, cache invalidation reminder, WebSocket event naming, shared package mobile warning
- 2 new conditional pipeline stages: mobile-review, realtime-review in full-review pipeline
- Example workspace apps: cms, landing-page, mobile (with app.json Expo config)
- Mobile-specific overrides in config/overrides.yml (development profile)

### Changed
- Auth system updated from Clerk to provider-agnostic JWT (access + refresh token rotation)
- Roles expanded from 3 (admin, partner, resident) to 6 (super_admin, admin, editor, moderator, support_staff, viewer)
- Apps updated from admin/partner/resident/landing-page to landing-page/cms/mobile/api
- Stack expanded: added postgresql, redis, websockets, react-native-expo to config.yml
- Framework version bumped to 1.2.0

### Enhanced
- planner.md: Added tri-platform planning, WebSocket event planning, database schema planning, Redis cache planning
- architect.md: Added real-time architecture, PostgreSQL schema design, caching layer, mobile-web API sharing
- code-reviewer.md: Added JWT auth, React Native/Expo, WebSocket, Redis cache, PostgreSQL checklist sections
- security-reviewer.md: Added JWT token, WebSocket, mobile app, Redis session, CORS, rate limiting sections
- full-reviewer.md: Added conditional Stage 4 (Mobile Review) and Stage 5 (Real-Time Review)

## [1.1.0] - 2026-02-19

### Changed
- **BREAKING**: Migrated from Nx to Turborepo as the monorepo orchestrator
- Replaced `nx.json` with `turbo.json` for task pipeline configuration
- Replaced `project.json` per project with `package.json` scripts per package
- Renamed `libs/` directory convention to `packages/` (Turborepo standard)
- Replaced `@nx/enforce-module-boundaries` with `eslint-plugin-boundaries`
- All CLI commands updated: `pnpm nx <cmd>` → `turbo <cmd> --filter=<package>`
- Affected commands: `pnpm nx affected --target=<task>` → `turbo <task> --filter=...[HEAD~1]`
- Cache directory: `.nx/cache` → `.turbo/`
- Workspace detection: `nx.json` → `turbo.json` in `bin/init.sh`
- Init script suggests `npx create-turbo` instead of `npx create-nx-workspace`

### Renamed
- `agents/nx-dependency-analyzer.md` → `agents/dependency-analyzer.md`
- `rules/nx-boundaries.md` → `rules/boundaries.md`
- `commands/nx-graph.md` → `commands/dep-graph.md`
- `skills/nx-monorepo-patterns.md` → `skills/turborepo-patterns.md`

### Updated
- All 12 agents rewritten for Turborepo commands and concepts
- All 13 commands updated with Turborepo CLI equivalents
- All 10 rules updated (`libs/` → `packages/`, Nx → Turborepo references)
- All 7 skills updated for Turborepo workspace patterns
- `hooks/hooks.json` matchers updated for Turborepo commands
- `pipelines/full-review.yml` checks updated
- `config.yml` monorepo field changed to `turborepo`
- Example workspace fully restructured with `turbo.json` and per-package `package.json`
- README.md and CLAUDE.md fully rewritten

## [1.0.0] - 2026-02-19

### Added
- 12 AI agent prompt templates (planner, architect, tdd-guide, code-reviewer, security-reviewer, build-error-resolver, e2e-runner, nx-dependency-analyzer, migration-reviewer, feature-documenter, status-reporter, full-reviewer)
- 13 slash commands (/plan, /tdd, /code-review, /build-fix, /e2e, /test-coverage, /refactor-clean, /nx-graph, /migrate, /document-feature, /update-docs, /status, /full-review)
- 7 technology skill/pattern libraries (NestJS, Next.js, Clerk, shadcn/Tailwind, SQL migrations, Nx monorepo, coding standards)
- 10 governance rules (coding style, security, testing, git workflow, Nx boundaries, performance, patterns, documentation, agents, hooks)
- 29 Claude Code hooks (PreToolUse, PostToolUse, Stop)
- `config.yml` for stack configuration and thresholds
- `config/overrides.yml` for environment-based rule relaxation
- `pipelines/full-review.yml` for agent chaining
- `bin/init.sh` scaffolding script for installing into Nx workspaces
- `bin/validate.sh` framework validation/linting script
- Example CLAUDE.md for target projects
- Minimal workspace example in `examples/minimal-workspace/`
- Auto-generated `docs/features/INDEX.md` via PostToolUse hook
- Session summary logging via Stop hook
- README with full documentation
