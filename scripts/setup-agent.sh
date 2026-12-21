#!/usr/bin/env bash
# Render MCP client config for this workspace and verify (never store) the
# operator's OpsCenter API key.
#
# Usage: scripts/setup-agent.sh [--client claude|opencode|print]
#   claude    writes .mcp.json (Claude Code project scope); commit it
#   opencode  writes/merges opencode.json snippet
#   print     prints the snippet to stdout (default when no client found)
#
# The key is read from the env var named in .opscenter/workspace.json
# (api_key_env, default OPS_CENTER_API_KEY). It is referenced by name in the
# rendered config so the secret itself never lands in this repo. Commit the
# rendered .mcp.json: everyone working here then gets this installation's
# server, over any user-wide one of the same name.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
ws="$root/.opscenter/workspace.json"

command -v python3 >/dev/null || { echo "python3 required" >&2; exit 1; }

url=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['ops_center_url'].rstrip('/'))" "$ws")
key_env=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1])).get('api_key_env','OPS_CENTER_API_KEY'))" "$ws")

if [ -z "${!key_env:-}" ]; then
  echo "WARNING: $key_env is not set in your environment." >&2
  echo "Export your OpsCenter API key first, e.g.: export $key_env=oc_..." >&2
fi

client="${1:-print}"
case "$client" in
  --client) client="${2:-print}";;
esac

snippet=$(cat <<EOF
{
  "mcpServers": {
    "ops-center": {
      "type": "http",
      "url": "$url/mcp",
      "headers": { "Authorization": "Bearer \${$key_env}" }
    }
  }
}
EOF
)

case "$client" in
  claude)
    printf '%s\n' "$snippet" > "$root/.mcp.json"
    echo "wrote $root/.mcp.json (key referenced via \$$key_env, not stored) — commit it"
    ;;
  opencode)
    echo "Merge into opencode.json (key referenced via \$$key_env):"
    printf '%s\n' "$snippet"
    ;;
  print|*)
    printf '%s\n' "$snippet"
    ;;
esac
