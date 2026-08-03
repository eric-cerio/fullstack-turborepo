#!/usr/bin/env bash
# SessionStart — announce the plugin and flag workspace setup problems early.
#
# Emits a single additionalContext line so Claude knows the workflow is active
# and whether the project is actually a pnpm Turborepo workspace.

set -uo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-}"
NOTES=()

VERSION="unknown"
if [ -n "$PLUGIN_ROOT" ] && [ -f "$PLUGIN_ROOT/.claude-plugin/plugin.json" ]; then
  if command -v jq >/dev/null 2>&1; then
    VERSION="$(jq -r '.version // "unknown"' "$PLUGIN_ROOT/.claude-plugin/plugin.json" 2>/dev/null || echo unknown)"
  fi
fi
NOTES+=("turborepo-cc-workflow ${VERSION} active")

# Is this actually a Turborepo workspace?
if [ ! -f "turbo.json" ]; then
  NOTES+=("no turbo.json in cwd — this workflow targets Turborepo workspace roots; run /onboard")
else
  if [ -f "package-lock.json" ] || [ -f "yarn.lock" ]; then
    NOTES+=("non-pnpm lockfile detected — this workflow enforces pnpm")
  elif [ ! -f "pnpm-lock.yaml" ]; then
    NOTES+=("no pnpm-lock.yaml — run 'pnpm install'")
  fi
fi

# Has the project been onboarded?
if [ ! -f "config.yml" ] && [ -f "turbo.json" ]; then
  NOTES+=("no project config.yml — run /onboard to scaffold governance config")
fi

if [ ${#NOTES[@]} -gt 0 ]; then
  # ${arr[*]} joins on the first character of IFS only, so build the
  # "; " separator explicitly.
  msg=""
  for note in "${NOTES[@]}"; do
    [ -n "$msg" ] && msg+="; "
    msg+="$note"
  done
  # Escape for JSON embedding.
  msg="${msg//\\/\\\\}"
  msg="${msg//\"/\\\"}"
  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$msg"
fi

exit 0
