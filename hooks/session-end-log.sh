#!/usr/bin/env bash
# SessionEnd — write one summary per session to docs/session-logs/.
#
# This deliberately runs on SessionEnd rather than Stop: Stop fires after every
# assistant turn, which would litter the directory with a file per exchange.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

hook_in_git_repo || exit 0

modified_list="$(git diff --name-only HEAD 2>/dev/null || true)"
untracked_list="$(git ls-files --others --exclude-standard 2>/dev/null || true)"

# Nothing changed — don't create an empty log.
if [ -z "$modified_list" ] && [ -z "$untracked_list" ]; then
  exit 0
fi

mkdir -p docs/session-logs
timestamp="$(date +%Y%m%d_%H%M%S)"
log_file="docs/session-logs/session_${timestamp}.md"

modified_count="$(printf '%s' "$modified_list" | grep -c . || true)"
untracked_count="$(printf '%s' "$untracked_list" | grep -c . || true)"
branch="$(git branch --show-current 2>/dev/null || echo 'unknown')"
reason="$(hook_field '.reason')"

{
  echo "# Session Summary — $(date '+%Y-%m-%d %H:%M')"
  echo ""
  echo "**Branch:** $branch"
  echo "**Files modified:** $modified_count"
  echo "**New files:** $untracked_count"
  [ -n "$reason" ] && echo "**Ended by:** $reason"
  echo ""
  echo "## Modified Files"
  echo ""
  if [ -n "$modified_list" ]; then
    printf '%s\n' "$modified_list" | sed 's/^/- /'
  else
    echo "_None_"
  fi
  echo ""
  echo "## Untracked Files"
  echo ""
  if [ -n "$untracked_list" ]; then
    printf '%s\n' "$untracked_list" | sed 's/^/- /'
  else
    echo "_None_"
  fi
} > "$log_file"

hook_warn "Session summary saved to $log_file"
exit 0
