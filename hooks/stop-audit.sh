#!/usr/bin/env bash
# Stop — audit the working tree once Claude finishes a turn.
#
# Checks for console.log left behind, .env files in the diff, Turbo config
# changes that need a rebuild, and new feature code with no matching doc.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

hook_in_git_repo || exit 0

modified="$(git diff --name-only HEAD 2>/dev/null || true)"
[ -n "$modified" ] || exit 0

# ── console.log in modified source ───────────────────────────────────────────
has_console=false
while IFS= read -r file; do
  [ -n "$file" ] || continue
  echo "$file" | grep -qE '\.(ts|tsx|js|jsx)$' || continue
  [ -f "$file" ] || continue
  if grep -q 'console\.log' "$file" 2>/dev/null; then
    hook_warn "console.log found in $file"
    has_console=true
  fi
done <<< "$modified"

if [ "$has_console" = true ]; then
  hook_warn "Remove console.log before committing — use the NestJS Logger server-side."
fi

# ── .env files must never reach a commit ─────────────────────────────────────
if echo "$modified" | grep -qE '(^|/)\.env(\.local|\.production)?$'; then
  hook_warn "DANGER: a .env file is modified in this working tree."
  echo "$modified" | grep -E '(^|/)\.env(\.local|\.production)?$' >&2
  hook_warn "Do NOT commit .env files — verify your .gitignore."
fi

# ── Turbo config drift ───────────────────────────────────────────────────────
if echo "$modified" | grep -qE '(turbo\.json|tsconfig\.base\.json)$'; then
  hook_warn "Turbo config changed — run 'turbo build --filter=...[HEAD~1]' before pushing."
fi

# ── Feature code without feature docs ────────────────────────────────────────
new_files="$(echo "$modified" | grep -E '^apps/.+\.(ts|tsx)$' || true)"
if [ -n "$new_files" ]; then
  new_count="$(echo "$new_files" | wc -l | tr -d ' ')"
  doc_count=0
  if [ -d "docs/features" ]; then
    doc_count="$(find docs/features -maxdepth 1 -name '*.md' ! -name 'INDEX.md' | wc -l | tr -d ' ')"
  fi
  if [ "$new_count" -gt 3 ] && [ "$doc_count" -eq 0 ]; then
    hook_warn "$new_count app source files changed but docs/features/ is empty."
    hook_warn "Run /document-feature to capture this feature for future sessions."
  fi
fi

exit 0
