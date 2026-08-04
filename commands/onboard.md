---
description: Set up turborepo-cc-workflow in this workspace — validate the Turborepo/pnpm setup, scaffold CLAUDE.md and governance config, and create the required directories.
---

# Onboard Command

Prepares a Turborepo workspace to use this workflow. Run it once, right after
installing the plugin.

## What This Command Does

1. **Validate the workspace** — confirms `turbo.json` exists and pnpm is the package manager
2. **Scaffold `CLAUDE.md`** — copies the template if the project has none
3. **Scaffold governance config** — writes `config.yml` and `config/overrides.yml`
4. **Create required directories** — `docs/features/`, `docs/session-logs/`, `database/migrations/`
5. **Report next steps** — what to customize before starting work

Nothing is ever overwritten. Existing files are reported as skipped.

## Steps

1. Run the scaffolder from the workspace root:

   ```bash
   bash "${CLAUDE_PLUGIN_ROOT}/scripts/init-workspace.sh"
   ```

   To preview without writing anything, add `--dry-run`.

2. Read the resulting `config.yml` and reconcile it with the actual workspace:
   - Replace the `apps:` list with the real directory names under `apps/`
   - Adjust `roles:` to the project's actual role set
   - Adjust `thresholds:` (coverage, file size) to what the project can hold today

3. If `CLAUDE.md` already existed, do **not** overwrite it. Compare it against
   `${CLAUDE_PLUGIN_ROOT}/templates/CLAUDE.md` and report which governance
   sections are missing, then offer to merge them in.

4. Confirm the stack in `config.yml` matches reality — check `package.json`
   files for the actual Next.js, NestJS, and Expo versions, and correct any drift.

5. Summarize what was created, what was skipped, and what the user still needs
   to edit by hand.

## When to Use

- Immediately after `/plugin install turborepo-cc-workflow`
- After upgrading the plugin across a major version
- When `config.yml` has drifted from the workspace layout

## Notes

- Requires a Turborepo workspace root (`turbo.json` present). The command fails
  fast otherwise rather than scattering files into an unrelated repository.
- The governance rules the agents enforce live in `${CLAUDE_PLUGIN_ROOT}/rules/`.
  They are read from the plugin — they are not copied into the project.
