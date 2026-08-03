#!/usr/bin/env bash
# PreToolUse / Edit — advisories before a file is modified.
#
# Warns: edits to shared packages (they ripple to every app), and raw SQL
#        appearing in a controller instead of the service layer.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

file_path="$(hook_field '.tool_input.file_path')"
new_string="$(hook_field '.tool_input.new_string')"
[ -n "$file_path" ] || exit 0

if echo "$file_path" | grep -qE 'packages/shared/'; then
  hook_warn "CAUTION: editing shared package code — $file_path"
  hook_warn "Changes here affect every app (landing-page, cms, mobile, api)."
  hook_warn "Run 'turbo test --filter=...[HEAD~1]' once you're done."
fi

if echo "$file_path" | grep -qE '\.controller\.(ts|js)$'; then
  if echo "$new_string" | grep -qE '\b(query|execute|SELECT|INSERT INTO|UPDATE .* SET|DELETE FROM)\b'; then
    hook_warn "SQL detected in a controller — $file_path"
    hook_warn "Database access belongs in the service layer, not the controller."
    hook_warn "Move the query into the matching .service.ts."
  fi
fi

exit 0
