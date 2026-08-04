#!/usr/bin/env bash
# PostToolUse / Edit — formatting and follow-up advisories after a file changes.
#
# Runs Prettier on JS/TS, then dispatches path-specific reminders (config
# invalidation, migration safety, cache invalidation, WS naming, auth roles).
#
# The TypeScript check is opt-in: a full `tsc --noEmit` on a large monorepo can
# take tens of seconds, and this hook runs on every single edit. Enable it with
# TURBO_CC_TSC_ON_EDIT=1 if your workspace is small enough to absorb the cost.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

file_path="$(hook_field '.tool_input.file_path')"
new_string="$(hook_field '.tool_input.new_string')"
[ -n "$file_path" ] || exit 0
[ -f "$file_path" ] || exit 0

# ── Format JS/TS ─────────────────────────────────────────────────────────────
if echo "$file_path" | grep -qE '\.(ts|tsx|js|jsx)$'; then
  if prettier_bin="$(hook_prettier_bin "$(dirname "$file_path")")"; then
    "$prettier_bin" --write "$file_path" >/dev/null 2>&1 || true
  fi

  # console.log has no place in committed code — NestJS has a Logger.
  if grep -n 'console\.log' "$file_path" >/dev/null 2>&1; then
    hook_warn "console.log found in $file_path:"
    grep -n 'console\.log' "$file_path" 2>/dev/null | head -5 >&2
    hook_warn "Use the NestJS Logger (server) or a scoped logger (client) instead."
  fi
fi

# ── Optional TypeScript check ────────────────────────────────────────────────
if [ "${TURBO_CC_TSC_ON_EDIT:-0}" = "1" ] && echo "$file_path" | grep -qE '\.(ts|tsx)$'; then
  if project_root="$(hook_find_up "$(dirname "$file_path")" "tsconfig.json")"; then
    (cd "$project_root" && npx --no-install tsc --noEmit --pretty false 2>&1 \
      | grep -F "$(basename "$file_path")" | head -10 >&2) || true
  fi
fi

# ── Path-specific advisories ─────────────────────────────────────────────────
case "$file_path" in
  *eslint.config*)
    hook_warn "ESLint config changed — run 'turbo lint' and re-check eslint-plugin-boundaries rules."
    ;;
esac

if echo "$file_path" | grep -qE '(turbo\.json|tsconfig\.base\.json)$'; then
  hook_warn "Turbo config changed: $file_path"
  hook_warn "If caching misbehaves: turbo daemon clean && rm -rf .turbo"
  hook_warn "Verify workspace packages with: turbo ls"
fi

if echo "$file_path" | grep -qE 'database/migrations/'; then
  hook_warn "Migration file edited: $file_path"
  hook_warn "NEVER edit a migration that has already been applied — add a new one instead."
fi

if echo "$file_path" | grep -qE '\.service\.(ts|js)$'; then
  if echo "$new_string" | grep -qE '\b(save|update|delete|remove|insert|create)\b'; then
    hook_warn "Data mutation in $file_path — remember to invalidate the matching Redis keys."
    hook_warn "Pattern: await this.redisService.del('resource:\${id}')"
  fi
fi

if echo "$file_path" | grep -qE 'gateway'; then
  hook_warn "WebSocket gateway changed: $file_path"
  hook_warn "Event names follow domain:action (attendance:update, poll:vote, qa:new)."
  hook_warn "Confirm the JWT is verified on the connection handshake."
fi

if echo "$file_path" | grep -qE '(middleware|auth|guard|jwt)'; then
  hook_warn "Auth-related file changed: $file_path"
  hook_warn "Verify role checks read the JWT claim (e.g. payload.role) through the shared guard."
  hook_warn "Test all six roles: super_admin, admin, editor, moderator, support_staff, viewer."
fi

exit 0
