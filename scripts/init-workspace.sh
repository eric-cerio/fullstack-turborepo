#!/usr/bin/env bash
# Scaffold turborepo-cc-workflow governance config into a Turborepo workspace.
#
# Invoked by the /onboard command, but safe to run directly:
#   bash scripts/init-workspace.sh [--dry-run] [<target-directory>]
#
# Never overwrites an existing file — every step is skip-if-present.

set -uo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
TARGET_DIR="."
DRY_RUN=false
ERRORS=0

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
log_ok()   { echo -e "  ${GREEN}[OK]${NC} $1"; }
log_warn() { echo -e "  ${YELLOW}[WARN]${NC} $1"; }
log_err()  { echo -e "  ${RED}[ERROR]${NC} $1"; ERRORS=$((ERRORS + 1)); }
log_skip() { echo -e "  ${YELLOW}[SKIP]${NC} $1"; }

usage() {
  cat <<'EOF'
Usage: bash scripts/init-workspace.sh [OPTIONS] [target-directory]

Scaffold governance config into a Turborepo workspace. Defaults to the
current directory. Existing files are never overwritten.

Options:
  --dry-run    Print what would happen, change nothing
  --help       Show this message
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --help) usage; exit 0 ;;
    -*) echo "Unknown option: $arg"; usage; exit 1 ;;
    *) TARGET_DIR="$arg" ;;
  esac
done

if [ ! -d "$TARGET_DIR" ]; then
  log_err "Target directory does not exist: $TARGET_DIR"
  exit 1
fi
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

# do_step <description> <command...>
do_step() {
  local desc="$1"; shift
  if [ "$DRY_RUN" = true ]; then
    echo "  [dry-run] $desc"
  else
    "$@" || { log_err "$desc failed"; return 1; }
  fi
}

# log_done — success message, suppressed during a dry run so the output never
# claims to have created something it didn't.
log_done() {
  [ "$DRY_RUN" = true ] && return 0
  log_ok "$1"
}

echo "=== turborepo-cc-workflow onboarding ==="
echo "Plugin root: $PLUGIN_ROOT"
echo "Workspace:   $TARGET_DIR"
[ "$DRY_RUN" = true ] && echo -e "${YELLOW}(dry run — no changes)${NC}"
echo ""

# ── 1. Workspace sanity ──────────────────────────────────────────────────────
echo "--- Validating workspace ---"
if [ ! -f "$TARGET_DIR/turbo.json" ]; then
  log_err "turbo.json not found — this must run against a Turborepo workspace root."
  echo "        Create one with: pnpm dlx create-turbo@latest"
  exit 1
fi
log_ok "Turborepo workspace detected"

if [ -f "$TARGET_DIR/pnpm-lock.yaml" ]; then
  log_ok "pnpm lockfile present"
elif [ -f "$TARGET_DIR/package-lock.json" ]; then
  log_warn "npm lockfile found — this workflow enforces pnpm (rm package-lock.json && pnpm install)"
elif [ -f "$TARGET_DIR/yarn.lock" ]; then
  log_warn "yarn lockfile found — this workflow enforces pnpm (rm yarn.lock && pnpm install)"
else
  log_warn "No lockfile — run 'pnpm install' after onboarding"
fi

if [ -f "$TARGET_DIR/pnpm-workspace.yaml" ]; then
  log_ok "pnpm-workspace.yaml present"
else
  log_warn "pnpm-workspace.yaml missing — pnpm workspaces may not resolve"
fi
echo ""

# ── 2. Project CLAUDE.md ─────────────────────────────────────────────────────
echo "--- Project instructions ---"
if [ -f "$TARGET_DIR/CLAUDE.md" ]; then
  log_skip "CLAUDE.md already exists — leaving it alone"
  echo "        Reference material: $PLUGIN_ROOT/templates/CLAUDE.md"
else
  do_step "Copy templates/CLAUDE.md" cp "$PLUGIN_ROOT/templates/CLAUDE.md" "$TARGET_DIR/CLAUDE.md" \
    && log_done "Created CLAUDE.md from template"
fi
echo ""

# ── 3. Governance config ─────────────────────────────────────────────────────
echo "--- Governance config ---"
if [ -f "$TARGET_DIR/config.yml" ]; then
  log_skip "config.yml already exists — leaving it alone"
else
  do_step "Copy config.yml" cp "$PLUGIN_ROOT/config.yml" "$TARGET_DIR/config.yml" \
    && log_done "Created config.yml (edit apps, roles, and thresholds to match your project)"
fi

if [ -f "$TARGET_DIR/config/overrides.yml" ]; then
  log_skip "config/overrides.yml already exists"
else
  do_step "Create config/" mkdir -p "$TARGET_DIR/config"
  do_step "Copy overrides.yml" cp "$PLUGIN_ROOT/config/overrides.yml" "$TARGET_DIR/config/overrides.yml" \
    && log_done "Created config/overrides.yml (set active_profile)"
fi
echo ""

# ── 4. Required directories ──────────────────────────────────────────────────
echo "--- Required directories ---"
for d in docs/features docs/session-logs database/migrations; do
  if [ -d "$TARGET_DIR/$d" ]; then
    log_skip "$d/ exists"
  else
    do_step "Create $d/" mkdir -p "$TARGET_DIR/$d"
    do_step "Keep $d/" touch "$TARGET_DIR/$d/.gitkeep"
    log_done "Created $d/"
  fi
done
echo ""

# ── 5. Summary ───────────────────────────────────────────────────────────────
if [ "$ERRORS" -gt 0 ]; then
  echo -e "=== Onboarding finished with ${RED}$ERRORS error(s)${NC} ==="
  exit 1
fi

cat <<'EOF'
=== Onboarding complete ===

Next steps:
  1. Edit config.yml — set your app names, roles, and coverage thresholds
  2. Edit CLAUDE.md — describe your project's specifics
  3. Set active_profile in config/overrides.yml (development/staging/production)
  4. Try: /plan

Core commands:
  /plan            Plan a feature across the workspace
  /tdd             RED -> GREEN -> REFACTOR
  /code-review     Review changed code
  /status          Project health dashboard
  /full-review     Chained review pipeline
  /diagnose        Self-test this plugin install
EOF
