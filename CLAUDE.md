# CLAUDE.md — Turborepo Fullstack Monorepo Governance Framework

This repository is a **Claude Code plugin** (`turborepo-cc-workflow`) for AI-assisted fullstack Turborepo monorepo development. It is NOT an application — it is a collection of agents, rules, hooks, skills, and commands installed into a Turborepo monorepo via the plugin system.

The repository root *is* the plugin. Installing it:

```
/plugin marketplace add ericcerio/fullstack-turborepo
/plugin install turborepo-cc-workflow
/onboard
```

## Repository Structure

```
.claude-plugin/ — plugin.json (identity/version) + marketplace.json (distribution)
agents/       — 16 AI agent prompt templates (planner, reviewer, TDD, mobile, realtime, etc.)
rules/        — 10 governance rules (coding style, security, testing, etc.)
commands/     — 19 slash command definitions (/onboard, /diagnose, /plan, /tdd, etc.)
skills/       — 12 technology pattern libraries, each as <name>/SKILL.md
hooks/        — hooks.json + 9 dispatcher scripts + _lib.sh
scripts/      — init-workspace.sh (backs /onboard), validate-plugin.sh (backs /diagnose)
templates/    — CLAUDE.md scaffolded into consuming projects by /onboard
config/       — Extended configuration (overrides.yml)
config.yml    — Default framework configuration (stack, thresholds, conventions)
pipelines/    — Agent chaining definitions (full-review.yml)
examples/     — Minimal workspace skeleton
docs/         — Session logs directory
CHANGELOG.md  — Version history
```

Only `templates/CLAUDE.md`, `config.yml`, and `config/overrides.yml` are copied into consuming projects. Everything else is read from the installed plugin.

## Configuration

The framework is configured via `config.yml` at the project root. This file defines:

- Stack technologies (auth provider, frontend, backend, etc.)
- Quality thresholds (coverage, file size limits)
- App names and roles (6 roles: super_admin through viewer)
- Naming conventions

Agents and validation scripts read `config.yml` to adapt behavior. Modify it to match your project's stack.

## Rule Overrides

Environment-specific rule relaxation is configured in `config/overrides.yml`. The active profile (`development`/`staging`/`production`) determines which rules are relaxed. Production enforces all rules at full strictness.

## Target Stack

- **Monorepo**: Turborepo + pnpm workspaces
- **Frontend**: Next.js 15 + shadcn/ui + Tailwind CSS (Landing Page + CMS)
- **Mobile**: React Native (Expo) for iOS/Android
- **Backend**: NestJS 11 REST API + WebSocket Gateway
- **Auth**: JWT (provider-agnostic, access + refresh token rotation)
- **Database**: PostgreSQL with TypeORM + timestamp-named migrations
- **Cache/Sessions**: Redis (cache-aside, session storage, pub/sub)
- **Real-Time**: WebSockets (Socket.io + Redis adapter)
- **Roles**: super_admin, admin, editor, moderator, support_staff, viewer
- **Testing**: Jest (unit/integration) + Playwright (E2E)
- **Linting**: ESLint 9 flat config + Prettier

## When Editing This Repository

### Rules for Modifying Framework Files

0. **Manifests** (`.claude-plugin/*.json`): `plugin.json` and `marketplace.json` must agree on `name` and `version`. The validator enforces this.

1. **Agents** (`agents/*.md`): Each agent has YAML frontmatter with `name`, `description`, `tools`, and `model`. The `name` must match the filename. Agents must reference specific Turborepo commands and the configured auth provider.

2. **Rules** (`rules/*.md`): Rules are prescriptive — they define MUST/MUST NOT requirements. Keep language imperative. Cross-reference other rules where relevant.

3. **Commands** (`commands/*.md`): Each command maps to an agent. The command file defines the user-facing interface; the agent file defines the behavior. `description` frontmatter is required or the command renders blank in the picker.

4. **Skills** (`skills/<name>/SKILL.md`): Pattern libraries with code examples. Each skill is a **directory** containing `SKILL.md` whose frontmatter `name` matches the directory. Flat `skills/*.md` files are silently ignored by Claude Code.

5. **Hooks** (`hooks/hooks.json` + `hooks/*.sh`): `hooks.json` only wires events to scripts. All logic lives in the scripts, which source `hooks/_lib.sh` and read the payload from stdin. See the Hook Authoring section below.

6. **Config** (`config.yml`, `config/overrides.yml`): YAML format. Agents read these for thresholds and active profile. `/onboard` copies both into the consuming project.

7. **Pipelines** (`pipelines/*.yml`): Declarative stage definitions that agents interpret. Each stage references an agent and its checks.

8. **Templates** (`templates/CLAUDE.md`): Scaffolded into consuming projects. Keep it generic — it describes the *target* project, not this repository.

### Key Conventions

- pnpm is the only allowed package manager
- All code patterns assume Turborepo workspace with `apps/` and `packages/` directories
- JWT auth is assumed on every endpoint — guards are mandatory
- 6 roles enforced: super_admin, admin, editor, moderator, support_staff, viewer
- TDD workflow is mandatory: RED → GREEN → REFACTOR
- 80% test coverage minimum per workspace package (configurable via overrides)
- Conventional commits: `type(scope): description`
- Feature docs go in `docs/features/` with an auto-generated INDEX.md
- Session summaries auto-saved to `docs/session-logs/` on session end
- `jq` is a hard dependency — without it every hook exits silently and all enforcement is off

### Hook Authoring

`matcher` is a **tool-name pattern** — `"Bash"`, `"Edit"`, `"Edit|Write"`. It is
not an expression language. Conditions on file paths or command text belong
inside the script, which receives the hook payload as JSON on stdin.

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

Every script sources `hooks/_lib.sh`, then:

- `hook_read` — slurp stdin (exits silently if `jq` is unavailable)
- `hook_field '.tool_input.file_path'` — read a payload field
- `hook_warn "msg"` — advisory; the tool call still proceeds
- `hook_block "reason"` — **exit 2**, denying the call and giving Claude the reason
- `hook_find_up <dir> <file>` — walk up for a config file; use this instead of a
  hand-rolled `dirname` loop, which never terminates on a relative path

Exit codes: **0** allows (stderr shown to user), **2** blocks (stderr fed to
Claude), anything else is a non-blocking error. Scripts must be executable.

Prefer `SessionEnd` over `Stop` for once-per-session work — `Stop` fires after
every assistant turn.

## Workflow

The standard feature workflow this framework enforces:

```
/plan → /tdd → implement → /code-review → /document-feature → commit
```

Additional quality commands:

- `/status` — Project health dashboard (coverage, boundaries, compliance)
- `/full-review` — Chained pipeline: code review → security review → test coverage → mobile (conditional) → realtime (conditional)
- `/mobile-review` — React Native/Expo code review
- `/api-design` — REST API endpoint design and review
- `/realtime-review` — WebSocket + Redis real-time review
- `/db-review` — Database schema, query, and migration review

## Agent Model Guidelines

| Model | Use For |
|-------|---------|
| Opus | Complex reasoning: planning, architecture, dependency analysis, documentation, full review, mobile specialist, realtime architect, database architect, API designer |
| Sonnet | Main work: code review, TDD, testing, security review, migrations, status reporting |
| Haiku | Lightweight: build error resolution, quick fixes |

## File Naming Conventions

- Agents: `agents/<role>.md` (e.g., `planner.md`, `code-reviewer.md`)
- Rules: `rules/<topic>.md` (e.g., `security.md`, `testing.md`)
- Commands: `commands/<command-name>.md` (e.g., `plan.md`, `tdd.md`)
- Skills: `skills/<technology>-patterns/SKILL.md` (e.g., `nestjs-patterns/SKILL.md`)
- Hook scripts: `hooks/<event>-<tool>.sh` (e.g., `pre-bash.sh`, `post-edit.sh`)
- Pipelines: `pipelines/<name>.yml` (e.g., `full-review.yml`)
- Config: `config/<purpose>.yml` (e.g., `overrides.yml`)
- Migrations: `YYYYMMDDHHMMSS_description.sql`
- Session logs: `docs/session-logs/session_YYYYMMDD_HHMMSS.md`

## Validation

Run the plugin validator to check consistency:

```bash
bash scripts/validate-plugin.sh
```

This checks manifest agreement, agent/command/skill frontmatter, the skills
directory layout, `hooks.json` syntax with script existence and executability,
bash syntax on every bundled script, and the supporting config/template files.
It exits with the error count, so CI can gate on it.

## Testing Changes

After modifying any plugin file:

1. Run `bash scripts/validate-plugin.sh` — it must report zero errors
2. Exercise any changed hook against a sample payload, e.g.:

   ```bash
   echo '{"tool_input":{"command":"npm install"}}' | bash hooks/pre-bash.sh; echo "exit=$?"
   ```

   Confirm the exit code: 2 for a block, 0 for an advisory.
3. Review that cross-references between agents, rules, and commands stay consistent
4. Confirm new skills are `skills/<name>/SKILL.md`, not flat `.md` files
5. Check that code examples in skills follow the rules
