#!/usr/bin/env bash
# PreToolUse / Write — guards on newly created files.
#
# Blocks:  writes to .env files, stray documentation outside docs/.
# Warns:   migration files that break the timestamp naming convention.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

file_path="$(hook_field '.tool_input.file_path')"
[ -n "$file_path" ] || exit 0
filename="$(basename "$file_path")"

# ── BLOCK: secrets never get written by an agent (.env.example is fine) ──────
if echo "$filename" | grep -qE '^\.env'; then
  if ! echo "$filename" | grep -qE '^\.env\.example$'; then
    hook_block \
      "BLOCKED: cannot write to .env files." \
      "File: $file_path" \
      "Manage secrets manually, or template them in .env.example."
  fi
fi

# ── BLOCK: keep documentation from sprawling across the repo ─────────────────
if echo "$filename" | grep -qE '\.(md|txt)$'; then
  allowed=false
  # Standard repo-root docs.
  if echo "$filename" | grep -qE '^(README|CLAUDE|AGENTS|CONTRIBUTING|CHANGELOG|INDEX|SKILL)\.md$'; then
    allowed=true
  fi
  # Anything under docs/ is intentional documentation.
  if echo "$file_path" | grep -qE '(^|/)docs/'; then
    allowed=true
  fi
  if [ "$allowed" = false ]; then
    hook_block \
      "BLOCKED: unnecessary documentation file." \
      "File: $file_path" \
      "Put feature docs in docs/features/ or extend the nearest README.md."
  fi
fi

# ── WARN: migrations are timestamp-ordered, so the name matters ──────────────
if echo "$file_path" | grep -qE 'database/migrations/'; then
  if ! echo "$filename" | grep -qE '^[0-9]{14}_[a-z0-9_]+\.sql$'; then
    hook_warn "Migration naming mismatch — expected YYYYMMDDHHMMSS_description.sql, got '$filename'."
    hook_warn "Example: $(date +%Y%m%d%H%M%S)_add_users_table.sql"
  fi
  hook_warn "Migrations need both UP and DOWN sections, and IF NOT EXISTS / IF EXISTS for idempotency."
fi

exit 0
