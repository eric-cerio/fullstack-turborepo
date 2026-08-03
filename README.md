# Turborepo Fullstack Monorepo — Claude Code Governance Framework

A production-ready governance framework for managing fullstack Turborepo monorepos with AI-assisted development. This toolkit provides rules, agents, hooks, skills, and slash commands that integrate with [Claude Code](https://claude.ai/claude-code) to enforce architectural standards, automate quality checks, and streamline team workflows.

## What This Is

This is **not** an application — it's a **Claude Code plugin** you install into your Turborepo monorepo to get:

- **16 specialized AI agents** for planning, reviewing, testing, mobile, real-time, and database architecture
- **19 slash commands** for common workflows (`/plan`, `/tdd`, `/code-review`, `/mobile-review`, `/db-review`, etc.)
- **10 enforcement hooks** covering package-manager policy, secret protection, formatting, and session auditing
- **12 technology skill guides** covering NestJS, Next.js, React Native, JWT, PostgreSQL, Redis, WebSocket, and more
- **10 governance rules** for code style, security, testing, and architecture
- **Configurable thresholds** with environment-based overrides
- **Agent chaining pipelines** for comprehensive review workflows

## Target Stack

| Layer | Technology |
|-------|-----------|
| Monorepo | Turborepo + pnpm workspaces |
| Frontend | Next.js 15 + shadcn/ui + Tailwind CSS (Landing Page + CMS) |
| Mobile | React Native (Expo) for iOS/Android |
| Backend | NestJS 11 REST API + WebSocket Gateway |
| Auth | JWT (provider-agnostic, 6 roles, access + refresh tokens) |
| Database | PostgreSQL + TypeORM + timestamp-named migrations |
| Cache | Redis (cache-aside, sessions, pub/sub) |
| Real-Time | WebSockets (Socket.io + Redis adapter) |
| Testing | Jest + Playwright |
| Linting | ESLint 9 flat config + Prettier |

## Quick Start

### 1. Prerequisites

- [Claude Code CLI](https://claude.ai/claude-code) installed and authenticated
- An existing Turborepo monorepo (or create one with `npx create-turbo`)
- pnpm installed (`npm install -g pnpm`)
- `jq` — **required**; every hook exits silently without it (`brew install jq`)
- `tmux` — required by the dev-server hook (`brew install tmux`)

### 2. Install the Plugin

From Claude Code, inside your Turborepo monorepo:

```
/plugin marketplace add ericcerio/fullstack-turborepo
/plugin install turborepo-cc-workflow
```

To develop against a local checkout instead:

```
/plugin marketplace add /path/to/fullstack-turborepo
/plugin install turborepo-cc-workflow
```

### 3. Onboard the Workspace

```
/onboard
```

This validates the workspace and scaffolds what the plugin needs:

- Confirms `turbo.json` exists and pnpm is the package manager
- Creates `CLAUDE.md` from the bundled template (never overwrites an existing one)
- Creates `config.yml` and `config/overrides.yml`
- Creates `docs/features/`, `docs/session-logs/`, `database/migrations/`

Agents, rules, commands, skills, and hooks all live inside the plugin — they are
**not** copied into your repository.

### 4. Configure

```bash
# App names, roles, and quality thresholds
edit config.yml

# Environment profile (development/staging/production)
edit config/overrides.yml

# Project-specific instructions
edit CLAUDE.md
```

### 5. Verify

```
/diagnose
```

Checks plugin integrity, required tooling, and workspace onboarding state.

### 6. Start Using It

Open Claude Code in your monorepo and use the slash commands:

```
/plan          — Plan a new feature with workspace-aware dependency analysis
/tdd           — Start test-driven development on a specific package
/code-review   — Review code for boundary violations, auth gaps, and style
/status        — Project health dashboard
/full-review   — Comprehensive code + security + coverage review
```

## Project Structure

```
├── .claude-plugin/   # Plugin manifests
│   ├── plugin.json           # Plugin identity + version
│   └── marketplace.json      # Lets the repo be added as a marketplace
│
├── agents/           # 16 AI agent prompt templates
│   ├── planner.md            # Feature planning (Opus)
│   ├── architect.md          # System design (Opus)
│   ├── tdd-guide.md          # TDD enforcement (Sonnet)
│   ├── code-reviewer.md      # Code review (Sonnet)
│   ├── security-reviewer.md  # Security analysis (Sonnet)
│   ├── build-error-resolver.md  # Build fixes (Haiku)
│   ├── e2e-runner.md         # E2E testing (Sonnet)
│   ├── dependency-analyzer.md   # Dep graph (Opus)
│   ├── migration-reviewer.md # SQL migrations (Sonnet)
│   ├── feature-documenter.md # Documentation (Opus)
│   ├── status-reporter.md    # Health dashboard (Sonnet)
│   ├── full-reviewer.md      # Chained pipeline (Opus)
│   ├── mobile-specialist.md  # React Native/Expo expert (Opus)
│   ├── realtime-architect.md # WebSocket + Redis expert (Opus)
│   ├── database-architect.md # PostgreSQL + Redis expert (Opus)
│   └── api-designer.md       # REST API design expert (Opus)
│
├── rules/            # 10 governance rule files
│   ├── coding-style.md       # Code quality standards
│   ├── git-workflow.md       # Conventional commits, PR process
│   ├── boundaries.md         # Module boundary enforcement
│   ├── testing.md            # 80% coverage, TDD mandatory
│   ├── performance.md        # Model selection, caching
│   ├── patterns.md           # API response, DTO, pagination
│   ├── security.md           # Auth guards, secrets, CORS
│   ├── documentation.md      # Feature doc requirements
│   ├── agents.md             # Agent orchestration workflow
│   └── hooks.md              # Hook types and descriptions
│
├── commands/         # 19 slash command definitions
│   ├── onboard.md            # /onboard
│   ├── diagnose.md           # /diagnose
│   ├── plan.md               # /plan
│   ├── tdd.md                # /tdd
│   ├── code-review.md        # /code-review
│   ├── build-fix.md          # /build-fix
│   ├── e2e.md                # /e2e
│   ├── test-coverage.md      # /test-coverage
│   ├── refactor-clean.md     # /refactor-clean
│   ├── dep-graph.md          # /dep-graph
│   ├── migrate.md            # /migrate
│   ├── document-feature.md   # /document-feature
│   ├── update-docs.md        # /update-docs
│   ├── status.md             # /status
│   ├── full-review.md        # /full-review
│   ├── mobile-review.md      # /mobile-review
│   ├── api-design.md         # /api-design
│   ├── realtime-review.md    # /realtime-review
│   └── db-review.md          # /db-review
│
├── skills/           # 12 technology pattern libraries
│   ├── turborepo-patterns/SKILL.md
│   ├── nextjs-patterns/SKILL.md
│   ├── nestjs-patterns/SKILL.md
│   ├── clerk-auth-patterns/SKILL.md
│   ├── shadcn-tailwind-patterns/SKILL.md
│   ├── sql-migration-patterns/SKILL.md
│   ├── coding-standards/SKILL.md
│   ├── react-native-expo-patterns/SKILL.md
│   ├── jwt-auth-patterns/SKILL.md
│   ├── postgresql-patterns/SKILL.md
│   ├── redis-patterns/SKILL.md
│   └── websocket-patterns/SKILL.md
│
├── hooks/            # Claude Code hooks
│   ├── hooks.json            # Event wiring
│   ├── _lib.sh               # Shared helpers
│   ├── session-start.sh      # SessionStart: version + workspace check
│   ├── pre-bash.sh           # PreToolUse/Bash: pnpm, dev-server, SQL guards
│   ├── pre-write.sh          # PreToolUse/Write: .env + stray-doc guards
│   ├── pre-edit.sh           # PreToolUse/Edit: shared-package, SQL-in-controller
│   ├── post-edit.sh          # PostToolUse/Edit: format + advisories
│   ├── post-write.sh         # PostToolUse/Write: format + feature INDEX
│   ├── post-bash.sh          # PostToolUse/Bash: PR review link
│   ├── stop-audit.sh         # Stop: console.log, .env, config drift
│   └── session-end-log.sh    # SessionEnd: session summary
│
├── scripts/          # Maintenance scripts
│   ├── init-workspace.sh     # Backs /onboard
│   └── validate-plugin.sh    # Backs /diagnose
│
├── templates/        # Scaffolded into consuming projects
│   └── CLAUDE.md             # Project instructions template
│
├── config.yml        # Framework configuration (stack, thresholds)
├── config/           # Extended configuration
│   └── overrides.yml         # Environment-based rule overrides
│
├── pipelines/        # Agent chaining definitions
│   └── full-review.yml       # Code + security + coverage pipeline
│
├── examples/         # Reference files
│   └── minimal-workspace/    # Skeleton Turborepo workspace structure
│
├── docs/
│   └── session-logs/         # Auto-generated session summaries
│
├── CHANGELOG.md      # Version history
├── .gitignore        # Git ignore rules
├── CLAUDE.md         # Claude Code project instructions
└── README.md         # This file
```

## Feature Development Workflow

The framework enforces a structured workflow for every feature:

```
/plan → /tdd → implement → /code-review → /document-feature → commit
```

| Step | Command | What Happens |
|------|---------|-------------|
| 1 | `/plan` | Planner agent analyzes the workspace, identifies affected packages, and creates a step-by-step plan |
| 2 | `/tdd` | TDD guide generates failing tests first (RED), then you implement (GREEN), then refactor (IMPROVE) |
| 3 | implement | Write code following the plan — hooks auto-format, type-check, and warn in real-time |
| 4 | `/code-review` | Reviewer checks module boundaries, auth guards, test coverage, and coding standards |
| 5 | `/document-feature` | Documenter creates living docs in `docs/features/` (INDEX.md auto-generated) |
| 6 | commit | Conventional commit format: `feat(admin): add user management dashboard` |

## Slash Commands Reference

| Command | Description | Agent Model |
|---------|-------------|------------|
| `/plan` | Workspace-aware implementation planning | Opus |
| `/tdd` | Test-driven development per package | Sonnet |
| `/code-review` | Monorepo code review with auth checks | Sonnet |
| `/build-fix` | Fix Turborepo build errors | Haiku |
| `/e2e` | Generate/run Playwright E2E tests | Sonnet |
| `/test-coverage` | Coverage analysis per workspace package | Sonnet |
| `/refactor-clean` | Dead code removal across monorepo | Sonnet |
| `/dep-graph` | Analyze workspace dependency graph | Opus |
| `/migrate` | Create/review SQL migrations | Sonnet |
| `/document-feature` | Create feature documentation | Opus |
| `/update-docs` | Sync all documentation | Sonnet |
| `/status` | Project health dashboard | Sonnet |
| `/full-review` | Chained code + security + coverage review | Opus |
| `/mobile-review` | React Native/Expo code review | Opus |
| `/api-design` | REST API endpoint design and review | Opus |
| `/realtime-review` | WebSocket + Redis real-time review | Opus |
| `/db-review` | Database schema, query, and migration review | Opus |

## Hooks System

Hooks run automatically during Claude Code sessions to enforce standards:

### PreToolUse (Before Actions)

| Hook | Behavior |
|------|----------|
| Dev server outside tmux | **BLOCKED** — suggests `brew install tmux` if missing |
| npm/yarn/bun install | **BLOCKED** — shows pnpm equivalent command |
| Editing `packages/shared/` | **WARNING** — changes affect all apps (web AND mobile) |
| Editing Expo config (`app.json`/`eas.json`) | **WARNING** — verify bundle ID, version, permissions |
| SQL queries in controllers | **WARNING** — must go through service layer |
| Writing `.env` files | **BLOCKED** — use `.env.example` templates |
| Destructive SQL (DROP, TRUNCATE) | **BLOCKED** — run manually if intentional |
| Migration naming | **WARNING** — shows correct example with timestamp |
| `git push` | **WARNING** — flags unstaged or uncommitted changes |
| Random `.md` creation | **BLOCKED** — use `docs/features/` or standard docs |

### PostToolUse (After Actions)

| Hook | Behavior |
|------|----------|
| Edit `.ts/.tsx/.js/.jsx` | Auto-format with Prettier |
| Edit `.ts/.tsx` | TypeScript type-checking — **opt-in**, set `TURBO_CC_TSC_ON_EDIT=1` |
| Edit source files | Warn about `console.log` |
| Edit ESLint config | Remind to lint all packages |
| Edit Turbo config | Warn about cache invalidation |
| Edit migration files | Warn about editing applied migrations |
| Edit auth files | Remind to test all 6 roles |
| Edit data mutation services | Remind about Redis cache invalidation |
| Edit WebSocket gateway files | Remind about event naming conventions + JWT auth |
| Create feature doc | Auto-regenerate `docs/features/INDEX.md` |

### Stop (After Each Turn)

| Hook | Behavior |
|------|----------|
| Turn ends | Audit for `console.log` in modified files |
| Turn ends | Scan for `.env` file modifications |
| Turn ends | Warn when Turbo config changed without a rebuild |
| Turn ends | Remind to document features if new files created |

### SessionEnd (Session Close)

| Hook | Behavior |
|------|----------|
| Session ends | Save one session summary to `docs/session-logs/` |

Session logging runs on `SessionEnd`, not `Stop` — `Stop` fires after every
assistant turn and would otherwise write a log file per exchange.

### SessionStart (Session Open)

| Hook | Behavior |
|------|----------|
| Session starts | Report plugin version, missing `turbo.json`, non-pnpm lockfiles, and un-onboarded workspaces |

## Configuration

### `config.yml`

Central configuration for stack, thresholds, and conventions:

```yaml
version: "2.0.0"
stack:
  auth_provider: jwt
  frontend: nextjs-15
  backend: nestjs-11
  mobile: react-native-expo
  database: postgresql
  cache: redis
  realtime: websockets
thresholds:
  test_coverage: 80
  max_file_lines: 800
```

### `config/overrides.yml`

Environment-based rule relaxation:

| Profile | Coverage | TDD | Console.log | Feature Docs |
| ------- | -------- | --- | ----------- | ----------- |
| `development` | 60% | Optional | Allowed | Optional |
| `staging` | 70% | Required | Blocked | Required |
| `production` | 80% | Required | Blocked | Required |

Set the active profile in `config/overrides.yml` under `active_profile`.

## Validation

Run `/diagnose` from Claude Code, or invoke the validator directly:

```bash
bash scripts/validate-plugin.sh
```

This checks:

- `plugin.json` / `marketplace.json` parse, required fields, and name agreement
- Agent YAML frontmatter (required fields, name/filename match, valid model)
- Command definitions (frontmatter, description)
- Skills are `skills/<name>/SKILL.md` directories with matching frontmatter
- `hooks.json` syntax, plus every referenced script existing and executable
- Bash syntax on every bundled script
- Config files and the `templates/CLAUDE.md` scaffold

## Versioning

This framework follows [Semantic Versioning](https://semver.org/). See [CHANGELOG.md](CHANGELOG.md) for version history.

Current version is defined in `config.yml` under the `version` field.

## Customization

### Adapting to Your Stack

Fork the plugin repository and edit the bundled files — they are not copied into
consuming projects, so changes propagate to every workspace on the next install.

1. **Different auth provider?** — Edit [skills/jwt-auth-patterns/SKILL.md](skills/jwt-auth-patterns/SKILL.md) and [rules/security.md](rules/security.md)
2. **Different frontend?** — Edit [skills/nextjs-patterns/SKILL.md](skills/nextjs-patterns/SKILL.md) and update app structure in [templates/CLAUDE.md](templates/CLAUDE.md)
3. **Different backend?** — Edit [skills/nestjs-patterns/SKILL.md](skills/nestjs-patterns/SKILL.md) and update patterns in [rules/patterns.md](rules/patterns.md)
4. **Different DB?** — Edit [skills/postgresql-patterns/SKILL.md](skills/postgresql-patterns/SKILL.md) and [skills/sql-migration-patterns/SKILL.md](skills/sql-migration-patterns/SKILL.md)
5. **No mobile?** — Remove [skills/react-native-expo-patterns/](skills/react-native-expo-patterns/) and [agents/mobile-specialist.md](agents/mobile-specialist.md)
6. **No real-time?** — Remove [skills/websocket-patterns/](skills/websocket-patterns/) and [agents/realtime-architect.md](agents/realtime-architect.md)

### Adding Custom Hooks

`matcher` is a **tool-name pattern** (`Bash`, `Edit`, `Edit|Write`), not an
expression. Conditions on the file path or command belong inside the script,
which receives the hook payload as JSON on stdin.

Add the wiring in [hooks/hooks.json](hooks/hooks.json):

```json
{
  "matcher": "Edit",
  "hooks": [{
    "type": "command",
    "command": "${CLAUDE_PLUGIN_ROOT}/hooks/my-check.sh",
    "timeout": 10,
    "statusMessage": "Running my check..."
  }]
}
```

Then write `hooks/my-check.sh`:

```bash
#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

file_path="$(hook_field '.tool_input.file_path')"
case "$file_path" in
  *your-pattern*)
    hook_warn "Your advisory message"      # exit 0, tool proceeds
    # hook_block "Reason the call is denied"   # exit 2, tool is blocked
    ;;
esac
exit 0
```

Exit codes matter: **0** allows the call (stderr is shown to the user), **2**
blocks it and feeds stderr back to Claude as the reason. Any other code is a
non-blocking error. Make the script executable (`chmod +x`).

### Adding Custom Agents

Create a new `.md` file in [agents/](agents/) with YAML frontmatter:

```markdown
---
name: my-agent
description: When to use this agent
tools: [Read, Grep, Glob, Bash]
model: sonnet
---

# Agent prompt instructions here...
```

### Example Workspace

See [examples/minimal-workspace/](examples/minimal-workspace/) for a skeleton Turborepo workspace showing the expected directory structure with `package.json` files per package, `turbo.json` pipeline config, and workspace dependencies.

## Key Rules Summary

| Rule | Requirement |
|------|------------|
| Module boundaries | Apps cannot import from other apps; use `packages/shared` |
| Auth guards | Every NestJS endpoint needs `JwtAuthGuard` + `RolesGuard` (6 roles) |
| Package manager | pnpm only (enforced by hooks) |
| Test coverage | 80% minimum per workspace package (configurable) |
| TDD | Mandatory for new features (configurable per environment) |
| File size | < 800 lines per file, < 50 lines per function |
| Types | No `any` — use proper TypeScript types |
| Logging | No `console.log` — use NestJS Logger |
| Commits | Conventional format: `type(scope): description` |
| Documentation | Feature docs mandatory after implementation |

## License

MIT
