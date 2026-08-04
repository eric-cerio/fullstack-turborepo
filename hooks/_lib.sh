#!/usr/bin/env bash
# Shared helpers for turborepo-cc-workflow hook scripts.
#
# Every hook script sources this, then reads its payload with `hook_read`.
#
# Exit-code contract (Claude Code):
#   0  — allow / advisory. stderr is surfaced to the user, tool call proceeds.
#   2  — BLOCK. stderr is fed back to Claude as the reason.
#   *  — non-blocking error, stderr shown to the user.
#
# Use `hook_block` to deny a tool call and `hook_warn` for advisories.

set -uo pipefail

HOOK_INPUT=""

# Slurp stdin. If jq is unavailable there is nothing useful we can do with the
# payload, so bail out silently rather than emitting noise on every tool call.
hook_read() {
  if ! command -v jq >/dev/null 2>&1; then
    exit 0
  fi
  HOOK_INPUT="$(cat)"
}

# hook_field <jq-path> — read a field from the payload, empty string if absent.
hook_field() {
  printf '%s' "$HOOK_INPUT" | jq -r "$1 // \"\"" 2>/dev/null || printf ''
}

hook_warn() { echo "[turborepo-cc-workflow] $1" >&2; }

# hook_block <reason...> — deny the tool call. Every argument becomes a line.
hook_block() {
  for line in "$@"; do
    echo "[turborepo-cc-workflow] $line" >&2
  done
  exit 2
}

# hook_find_up <start-dir> <relative-path> — walk up looking for a file,
# echoing the directory that contains it. Resolves to an absolute path first:
# `dirname` on a relative path bottoms out at "." and loops forever otherwise.
hook_find_up() {
  local dir target prev
  dir="$(cd "${1:-$PWD}" 2>/dev/null && pwd)" || return 1
  target="$2"
  while [ -n "$dir" ]; do
    if [ -e "$dir/$target" ]; then
      echo "$dir"
      return 0
    fi
    prev="$dir"
    dir="$(dirname "$dir")"
    # Stop at the filesystem root, or if dirname stops making progress.
    [ "$dir" = "$prev" ] && break
  done
  return 1
}

# Resolve a prettier binary from PATH, the package dir, or the workspace root.
hook_prettier_bin() {
  if command -v prettier >/dev/null 2>&1; then
    echo "prettier"
    return 0
  fi
  local dir
  if dir="$(hook_find_up "${1:-$PWD}" "node_modules/.bin/prettier")"; then
    echo "$dir/node_modules/.bin/prettier"
    return 0
  fi
  return 1
}

# True when the current directory is inside a git work tree.
hook_in_git_repo() {
  git rev-parse --git-dir >/dev/null 2>&1
}
