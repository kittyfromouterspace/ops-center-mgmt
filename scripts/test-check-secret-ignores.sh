#!/usr/bin/env bash
# Tests for scripts/check-secret-ignores.sh: runs it in throwaway git repos
# holding this repo's .gitignore plus one MCP config fixture each.
# Usage: scripts/test-check-secret-ignores.sh
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

pass=0
fail=0

# expect <ok|fail> <name> <file> <json or "-" for no file>
expect() {
  local want="$1" name="$2" file="$3" body="$4"
  local dir="$tmp/$name"
  mkdir -p "$dir/scripts"
  cp "$root/.gitignore" "$dir/.gitignore"
  cp "$root/scripts/check-secret-ignores.sh" "$dir/scripts/"
  git -C "$dir" init -q
  : >"$dir.out"
  local got=ok
  if [ "$body" != "-" ]; then
    printf '%s\n' "$body" > "$dir/$file"
    # The config is meant to be committed: an ignored one is a failure.
    if git -C "$dir" check-ignore -q -- "$file"; then
      echo "$file is ignored, so it cannot be committed" >"$dir.out"
      got=fail
    fi
    git -C "$dir" add -f -- "$file"
  fi

  (cd "$dir" && scripts/check-secret-ignores.sh >>"$dir.out" 2>&1) || got=fail

  if [ "$got" = "$want" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    echo "FAIL: $name (expected $want, got $got)"
    sed 's/^/    /' "$dir.out"
  fi
}

expect ok no_config .mcp.json -

expect ok rendered .mcp.json '{"mcpServers":{"ops-center":{"type":"http",
  "url":"https://ops.example.org/mcp",
  "headers":{"Authorization":"Bearer ${OPS_CENTER_API_KEY}"}}}}'

expect fail literal_bearer .mcp.json '{"mcpServers":{"ops-center":{"type":"http",
  "url":"https://ops.example.org/mcp",
  "headers":{"Authorization":"Bearer oc_not_a_reference"}}}}'

expect fail literal_env_token .mcp.json '{"mcpServers":{"tool":{"command":"tool",
  "env":{"TOOL_API_TOKEN":"abc123"}}}}'

expect ok plain_env_value .mcp.json '{"mcpServers":{"tool":{"command":"tool",
  "env":{"LOG_LEVEL":"info","TOOL_API_TOKEN":"${TOOL_API_TOKEN}"}}}}'

expect fail url_query_token .mcp.json '{"mcpServers":{"ops-center":{"type":"http",
  "url":"https://ops.example.org/mcp?token=abc123"}}}'

expect fail opencode_literal opencode.json '{"mcp":{"ops-center":{"type":"remote",
  "url":"https://ops.example.org/mcp",
  "headers":{"Authorization":"Bearer abc123"}}}}'

expect fail unparseable .mcp.json '{"mcpServers": '

echo "check-secret-ignores tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
