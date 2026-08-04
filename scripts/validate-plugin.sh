#!/usr/bin/env bash
# Validate the turborepo-cc-workflow plugin for structural correctness.
#
#   bash scripts/validate-plugin.sh
#
# Exits non-zero with the error count so CI can gate on it.

set -uo pipefail

ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
ERRORS=0
WARNINGS=0

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
log_ok()   { echo -e "  ${GREEN}[OK]${NC} $1"; }
log_err()  { echo -e "  ${RED}[ERROR]${NC} $1"; ERRORS=$((ERRORS + 1)); }
log_warn() { echo -e "  ${YELLOW}[WARN]${NC} $1"; WARNINGS=$((WARNINGS + 1)); }

have_jq=false
command -v jq >/dev/null 2>&1 && have_jq=true

echo "=== turborepo-cc-workflow validator ==="
echo "Root: $ROOT"
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# 1. Plugin manifests
# ─────────────────────────────────────────────────────────────────────────────
echo "--- Plugin manifests ---"
plugin_json="$ROOT/.claude-plugin/plugin.json"
market_json="$ROOT/.claude-plugin/marketplace.json"

if [ ! -f "$plugin_json" ]; then
  log_err ".claude-plugin/plugin.json missing — Claude Code will not load this as a plugin"
elif [ "$have_jq" = true ]; then
  if jq empty "$plugin_json" 2>/dev/null; then
    log_ok "plugin.json is valid JSON"
    for field in name version description; do
      value="$(jq -r ".$field // empty" "$plugin_json")"
      [ -n "$value" ] || log_err "plugin.json missing required field '$field'"
    done
    echo "  Plugin: $(jq -r '.name // "?"' "$plugin_json") v$(jq -r '.version // "?"' "$plugin_json")"
  else
    log_err "plugin.json is not valid JSON"
  fi
else
  log_warn "jq not installed — skipping manifest field checks"
fi

if [ ! -f "$market_json" ]; then
  log_warn "marketplace.json missing — the repo cannot be added as a marketplace"
elif [ "$have_jq" = true ]; then
  if jq empty "$market_json" 2>/dev/null; then
    log_ok "marketplace.json is valid JSON"
    m_name="$(jq -r '.plugins[0].name // empty' "$market_json")"
    p_name="$(jq -r '.name // empty' "$plugin_json" 2>/dev/null || echo '')"
    if [ -n "$m_name" ] && [ -n "$p_name" ] && [ "$m_name" != "$p_name" ]; then
      log_err "marketplace.json plugin name '$m_name' != plugin.json name '$p_name'"
    fi
    m_ver="$(jq -r '.plugins[0].version // empty' "$market_json")"
    p_ver="$(jq -r '.version // empty' "$plugin_json" 2>/dev/null || echo '')"
    if [ -n "$m_ver" ] && [ -n "$p_ver" ] && [ "$m_ver" != "$p_ver" ]; then
      log_warn "marketplace.json version '$m_ver' != plugin.json version '$p_ver'"
    fi
  else
    log_err "marketplace.json is not valid JSON"
  fi
fi
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# 2. Agents
# ─────────────────────────────────────────────────────────────────────────────
echo "--- Agents ---"
agent_count=0
for agent in "$ROOT"/agents/*.md; do
  [ -f "$agent" ] || continue
  name="$(basename "$agent" .md)"
  agent_count=$((agent_count + 1))

  if [ "$(head -1 "$agent")" != "---" ]; then
    log_err "agents/$name: missing YAML frontmatter"
    continue
  fi
  frontmatter="$(sed -n '2,/^---$/p' "$agent" | grep -v '^---$')"

  for field in name description tools model; do
    echo "$frontmatter" | grep -q "^${field}:" \
      || log_err "agents/$name: missing frontmatter field '$field'"
  done

  declared="$(echo "$frontmatter" | grep '^name:' | sed 's/name: *//' | tr -d '[:space:]')"
  if [ -n "$declared" ] && [ "$declared" != "$name" ]; then
    log_err "agents/$name: frontmatter name '$declared' does not match filename"
  fi

  model="$(echo "$frontmatter" | grep '^model:' | sed 's/model: *//' | tr -d '[:space:]')"
  case "$model" in
    opus|sonnet|haiku|inherit|'') ;;
    *) log_warn "agents/$name: unusual model '$model'" ;;
  esac
done
echo "  Agents: $agent_count"
[ "$agent_count" -eq 0 ] && log_err "no agents found"
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# 3. Commands
# ─────────────────────────────────────────────────────────────────────────────
echo "--- Commands ---"
cmd_count=0
for cmd in "$ROOT"/commands/*.md; do
  [ -f "$cmd" ] || continue
  name="$(basename "$cmd" .md)"
  cmd_count=$((cmd_count + 1))

  if [ "$(head -1 "$cmd")" != "---" ]; then
    log_err "commands/$name: missing YAML frontmatter"
    continue
  fi
  frontmatter="$(sed -n '2,/^---$/p' "$cmd" | grep -v '^---$')"
  echo "$frontmatter" | grep -q "^description:" \
    || log_err "commands/$name: missing 'description' — it will render blank in the picker"
done
echo "  Commands: $cmd_count"
[ "$cmd_count" -eq 0 ] && log_err "no commands found"
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# 4. Skills — must be <name>/SKILL.md directories
# ─────────────────────────────────────────────────────────────────────────────
echo "--- Skills ---"
skill_count=0
for skill_dir in "$ROOT"/skills/*/; do
  [ -d "$skill_dir" ] || continue
  name="$(basename "$skill_dir")"
  skill_count=$((skill_count + 1))

  if [ ! -f "$skill_dir/SKILL.md" ]; then
    log_err "skills/$name: no SKILL.md — this skill will not be discovered"
    continue
  fi
  if [ "$(head -1 "$skill_dir/SKILL.md")" != "---" ]; then
    log_err "skills/$name: SKILL.md missing YAML frontmatter"
    continue
  fi
  frontmatter="$(sed -n '2,/^---$/p' "$skill_dir/SKILL.md" | grep -v '^---$')"
  for field in name description; do
    echo "$frontmatter" | grep -q "^${field}:" \
      || log_err "skills/$name: SKILL.md missing frontmatter field '$field'"
  done
  declared="$(echo "$frontmatter" | grep '^name:' | sed 's/name: *//' | tr -d '[:space:]')"
  if [ -n "$declared" ] && [ "$declared" != "$name" ]; then
    log_err "skills/$name: frontmatter name '$declared' does not match directory"
  fi
done

# Flat .md files in skills/ are the pre-2.0 layout and are silently ignored.
for stray in "$ROOT"/skills/*.md; do
  [ -f "$stray" ] || continue
  log_err "skills/$(basename "$stray"): flat .md files are not discovered — move to skills/<name>/SKILL.md"
done
echo "  Skills: $skill_count"
[ "$skill_count" -eq 0 ] && log_err "no skills found"
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# 5. Hooks
# ─────────────────────────────────────────────────────────────────────────────
echo "--- Hooks ---"
hooks_file="$ROOT/hooks/hooks.json"
if [ ! -f "$hooks_file" ]; then
  log_err "hooks/hooks.json not found"
elif [ "$have_jq" = false ]; then
  log_warn "jq not installed — skipping hook validation"
else
  if ! jq empty "$hooks_file" 2>/dev/null; then
    log_err "hooks.json is not valid JSON"
  else
    log_ok "hooks.json is valid JSON"

    while read -r event; do
      count="$(jq -r ".hooks.\"$event\" | length" "$hooks_file")"
      echo "  $event: $count matcher group(s)"
    done < <(jq -r '.hooks | keys[]' "$hooks_file")

    # Every referenced script must exist and be executable.
    while read -r command_path; do
      [ -n "$command_path" ] || continue
      resolved="${command_path//\$\{CLAUDE_PLUGIN_ROOT\}/$ROOT}"
      script="${resolved%% *}"
      if [ ! -f "$script" ]; then
        log_err "hook script missing: $command_path"
      elif [ ! -x "$script" ]; then
        log_err "hook script not executable: $command_path"
      fi
    done < <(jq -r '.hooks | to_entries[] | .value[] | .hooks[] | select(.type == "command") | .command' "$hooks_file")

    # Legacy expression matchers never matched anything.
    if jq -r '.hooks | to_entries[] | .value[] | .matcher // ""' "$hooks_file" | grep -q 'tool =='; then
      log_err "hooks.json uses legacy expression matchers (tool == ...) — matchers must be tool-name patterns"
    fi
  fi
fi

# Shell syntax check on every bundled script.
for script in "$ROOT"/hooks/*.sh "$ROOT"/scripts/*.sh; do
  [ -f "$script" ] || continue
  bash -n "$script" 2>/dev/null || log_err "$(basename "$script"): bash syntax error"
done
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S error "$ROOT"/hooks/*.sh "$ROOT"/scripts/*.sh >/dev/null 2>&1 \
    || log_warn "shellcheck reported errors — run: shellcheck hooks/*.sh scripts/*.sh"
fi
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# 6. Rules, config, templates
# ─────────────────────────────────────────────────────────────────────────────
echo "--- Supporting files ---"
rule_count="$(find "$ROOT/rules" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')"
echo "  Rules: $rule_count"
[ "$rule_count" -eq 0 ] && log_warn "no rule files in rules/"

if [ -f "$ROOT/config.yml" ]; then
  log_ok "config.yml present"
  grep -q '^version:' "$ROOT/config.yml" || log_warn "config.yml has no 'version' field"
else
  log_warn "config.yml not found"
fi

[ -f "$ROOT/config/overrides.yml" ] && log_ok "config/overrides.yml present" \
  || log_warn "config/overrides.yml not found"
[ -f "$ROOT/templates/CLAUDE.md" ] && log_ok "templates/CLAUDE.md present" \
  || log_err "templates/CLAUDE.md missing — /onboard cannot scaffold project instructions"
echo ""

# ─────────────────────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────────────────────
echo "=== Validation complete ==="
echo -e "  Errors:   ${RED}$ERRORS${NC}"
echo -e "  Warnings: ${YELLOW}$WARNINGS${NC}"
if [ "$ERRORS" -eq 0 ]; then
  echo -e "  ${GREEN}STATUS: PASS${NC}"
else
  echo -e "  ${RED}STATUS: FAIL${NC}"
fi
exit "$ERRORS"
