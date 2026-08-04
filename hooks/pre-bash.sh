#!/usr/bin/env bash
# PreToolUse / Bash — guards on shell commands.
#
# Blocks:  dev servers outside tmux, non-pnpm package managers, destructive SQL.
# Warns:   git push with unstaged changes, long-running tasks outside tmux.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

cmd="$(hook_field '.tool_input.command')"
[ -n "$cmd" ] || exit 0

# ── BLOCK: dev servers need a persistent session for log access ──────────────
if echo "$cmd" | grep -qE '(pnpm( run)? dev|turbo (run )?dev)' && [ -z "${TMUX:-}" ]; then
  msg=(
    "BLOCKED: dev servers must run inside tmux so logs stay reachable."
    "Use one of these instead:"
    "  tmux new-session -d -s api 'turbo dev --filter=@my-org/api'"
    "  tmux new-session -d -s cms 'turbo dev --filter=@my-org/cms'"
    "Then attach with: tmux attach -t api"
  )
  if ! command -v tmux >/dev/null 2>&1; then
    msg+=(
      "tmux is not installed. Install it with:"
      "  brew install tmux       (macOS)"
      "  sudo apt install tmux   (Ubuntu/Debian)"
    )
  fi
  hook_block "${msg[@]}"
fi

# ── BLOCK: this monorepo is pnpm-only ────────────────────────────────────────
if echo "$cmd" | grep -qE '\b(npm|yarn|bun) (install|add|remove)\b'; then
  if echo "$cmd" | grep -qE '\b(npm|yarn|bun) install *$'; then
    equivalent="pnpm install"
  elif echo "$cmd" | grep -qE '\b(npm|yarn|bun) (install|add) '; then
    pkg="$(echo "$cmd" | sed -E 's/.*\b(npm|yarn|bun) (install|add) //')"
    equivalent="pnpm add $pkg"
  elif echo "$cmd" | grep -qE '\b(npm|yarn|bun) remove '; then
    pkg="$(echo "$cmd" | sed -E 's/.*\b(npm|yarn|bun) remove //')"
    equivalent="pnpm remove $pkg"
  else
    equivalent="pnpm add <package>"
  fi
  hook_block \
    "BLOCKED: this monorepo uses pnpm as its package manager." \
    "Equivalent: $equivalent"
fi

# ── BLOCK: destructive SQL ───────────────────────────────────────────────────
if echo "$cmd" | grep -qiE '(DROP TABLE|DROP DATABASE|TRUNCATE|DELETE FROM .+ WHERE 1|DELETE FROM [^;]+;)'; then
  hook_block \
    "BLOCKED: destructive SQL operation detected." \
    "If this is intentional, run it manually in your database client." \
    "For schema changes, add a migration under database/migrations/ instead."
fi

# ── WARN: review state before pushing ────────────────────────────────────────
if echo "$cmd" | grep -qE '\bgit push\b' && hook_in_git_repo; then
  if ! git diff --quiet 2>/dev/null; then
    hook_warn "You have unstaged changes that will NOT be included in this push."
  fi
  if ! git diff --cached --quiet 2>/dev/null; then
    hook_warn "You have staged-but-uncommitted changes that will NOT be pushed."
  fi
fi

# ── WARN: long-running tasks benefit from a persistent session ───────────────
if [ -z "${TMUX:-}" ]; then
  if echo "$cmd" | grep -qE '\bturbo (run )?(build|test|lint|e2e)(\s|$)'; then
    hook_warn "turbo tasks fan out across every package and can run long — consider tmux."
  elif echo "$cmd" | grep -qE '\bpnpm (install|add|remove|test|build|lint)\b'; then
    hook_warn "Consider running this in tmux for session persistence: tmux new -s dev"
  fi
fi

exit 0
