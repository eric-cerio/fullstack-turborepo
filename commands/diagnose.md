---
description: Self-test the turborepo-cc-workflow install — verify plugin discovery, hook wiring, required tooling, and whether this workspace has been onboarded.
---

# Diagnose Command

Checks that the plugin is installed correctly and that this workspace meets its
prerequisites. Run this first whenever something behaves unexpectedly.

## What This Command Does

1. **Plugin integrity** — runs the bundled validator over agents, commands, skills, and hooks
2. **Prerequisites** — checks for the tools the hooks depend on
3. **Workspace state** — confirms the project has been onboarded
4. **Version drift** — compares the plugin version against the project's `config.yml`

## Steps

1. Run the validator:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/validate-plugin.sh"
   ```

2. Check prerequisites and report each as present or missing:

   ```bash
   for tool in jq pnpm turbo git tmux prettier; do
     printf '%-10s' "$tool"
     command -v "$tool" >/dev/null 2>&1 && echo "OK" || echo "MISSING"
   done
   ```

   - `jq` is **required** — every hook exits silently without it, so all
     enforcement is disabled. Flag this loudly. Install with `brew install jq`.
   - `tmux` is required by the dev-server hook, which blocks `turbo dev` outside
     a tmux session.
   - `prettier` missing only means auto-formatting is skipped.

3. Check workspace onboarding state:

   ```bash
   ls turbo.json pnpm-workspace.yaml pnpm-lock.yaml config.yml CLAUDE.md 2>&1
   ls -d docs/features docs/session-logs database/migrations 2>&1
   ```

   If `turbo.json` is missing, this is not a Turborepo workspace root.
   If `config.yml` is missing, tell the user to run `/onboard`.

4. Compare versions — read `version` from the project's `config.yml` and from
   `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json`. On a major mismatch,
   recommend re-running `/onboard`.

5. Report a single verdict: **HEALTHY**, **DEGRADED** (advisory checks off), or
   **BROKEN** (enforcement not working), with the specific fix for each problem.

## When to Use

- Hooks don't seem to fire
- Commands or agents aren't showing up
- Right after installing or upgrading the plugin
- Before reporting a bug
