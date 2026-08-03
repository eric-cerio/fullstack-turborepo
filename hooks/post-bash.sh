#!/usr/bin/env bash
# PostToolUse / Bash — surface the review command after a PR is opened.

source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"
hook_read

cmd="$(hook_field '.tool_input.command')"
echo "$cmd" | grep -qE 'gh pr create' || exit 0

# tool_response shape varies; flatten whatever came back to text.
output="$(printf '%s' "$HOOK_INPUT" | jq -r '.tool_response | if type == "string" then . else tostring end' 2>/dev/null || printf '')"

pr_url="$(echo "$output" | grep -oE 'https://github\.com/[^/]+/[^/]+/pull/[0-9]+' | head -1)"
[ -n "$pr_url" ] || exit 0

repo="$(echo "$pr_url" | sed -E 's|https://github.com/([^/]+/[^/]+)/pull/[0-9]+|\1|')"
pr_num="$(echo "$pr_url" | sed -E 's|.*/pull/([0-9]+)|\1|')"

hook_warn "PR created: $pr_url"
hook_warn "To review: gh pr review $pr_num --repo $repo"

exit 0
