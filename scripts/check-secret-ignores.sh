#!/usr/bin/env bash
# Asserts that secret-bearing paths are ignored by git at any depth, so a
# fork cannot commit its vault, vault password, keys or env files by accident.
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
  ".mcp.json"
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

if [ "$fail" -ne 0 ]; then
  echo "secret-ignore check FAILED"
  exit 1
fi
echo "secret-ignore check OK (${#must_ignore[@]} secret paths ignored, ${#must_track[@]} examples trackable)"
