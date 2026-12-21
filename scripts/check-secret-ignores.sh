#!/usr/bin/env bash
# Asserts that secret-bearing paths are ignored by git at any depth, so a
# fork cannot commit its vault, vault password, keys or env files by accident,
# and that the committed MCP client config holds no literal credential.
# Tests: scripts/test-check-secret-ignores.sh
# Run locally or in CI: scripts/check-secret-ignores.sh
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

must_ignore=(
  "ansible/inventories/production/group_vars/vault.yml"
  "ansible/group_vars/vault.yml"
  "ansible/group_vars/vault_prod.yml"
  "ansible/inventory/group_vars/vault.yml"
  "ansible/inventory/host_vars/host1/vault.yml"
  "ansible/.vault-password"
  "ansible/vault-password.txt"
  "ansible/inventory/production-password.txt"
  "secrets/app.vault"
  "keys/id_ed25519"
  "keys/deploy.pem"
  "keys/server.key"
  "wireguard/wg0.conf"
  ".env"
  ".env.production"
  "scripts/.env"
)

must_track=(
  ".env.example"
  "ansible/inventories/production/hosts.yml"
  "ansible/inventories/production/group_vars/all.yml"
  "ansible/inventories/production/group_vars/compute.yml"
)

fail=0
for p in "${must_ignore[@]}"; do
  if ! git check-ignore -q --no-index -- "$p"; then
    echo "NOT IGNORED (must be): $p"
    fail=1
  fi
done
for p in "${must_track[@]}"; do
  if git check-ignore -q --no-index -- "$p"; then
    echo "IGNORED (must be trackable): $p"
    fail=1
  fi
done

# MCP client config is committed (scripts/setup-agent.sh renders it), so it
# must reference credentials by environment variable, never hold one: every
# header value, every credential-like env value, and any token in a URL query
# must be a ${VAR} reference (optionally after "Bearer ", "Basic ", "Token ").
for cfg in .mcp.json opencode.json; do
  [ -f "$cfg" ] || continue
  if ! command -v python3 >/dev/null; then
    echo "python3 is required to check $cfg"
    fail=1
    continue
  fi
  if ! python3 -I - "$cfg" <<'PY'
import json, re, sys

path = sys.argv[1]
try:
    with open(path) as f:
        doc = json.load(f)
except (OSError, ValueError) as e:
    print(f"{path}: cannot be read as JSON ({e})")
    sys.exit(1)

ref = re.compile(r"^((Bearer|Basic|Token)\s+)?\$\{[A-Za-z_][A-Za-z0-9_]*\}$")
secretish = re.compile(r"KEY|TOKEN|SECRET|PASS|AUTH|CREDENTIAL", re.I)
in_url = re.compile(r"[?&](token|key|secret|password|access_token|api_key)=(?!\$\{)", re.I)
bad = []

def walk(node, where):
    if isinstance(node, dict):
        for k, v in node.items():
            here = f"{where}.{k}"
            if k == "headers" and isinstance(v, dict):
                for h, val in v.items():
                    if not (isinstance(val, str) and ref.match(val)):
                        bad.append(f"{here}.{h}")
            elif k in ("env", "environment") and isinstance(v, dict):
                for e, val in v.items():
                    if secretish.search(e) and not (isinstance(val, str) and ref.match(val)):
                        bad.append(f"{here}.{e}")
            elif k == "url" and isinstance(v, str) and in_url.search(v):
                bad.append(here)
            else:
                walk(v, here)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            walk(v, f"{where}[{i}]")

walk(doc, path)
for b in bad:
    print(f"LITERAL CREDENTIAL (use a ${{VAR}} reference): {b}")
sys.exit(1 if bad else 0)
PY
  then
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  echo "secret-ignore check FAILED"
  exit 1
fi
echo "secret-ignore check OK (${#must_ignore[@]} secret paths ignored, ${#must_track[@]} examples trackable)"
