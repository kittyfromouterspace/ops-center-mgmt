#!/usr/bin/env bash
# Create your fleet's inventory from the example that ships with OpsCenter.
#
#   scripts/new-inventory.sh <ops-center checkout> [name]    (name: production)
#
# Copies <ops-center>/infrastructure/inventories/example to
# ansible/inventories/<name>/ (hosts.yml + group_vars/). The playbooks read
# named vars files from <inventory>/group_vars (ops_vars_dir default), so keep
# group_vars next to hosts.yml.
#
# group_vars/vault.yml is git-ignored on purpose: fill it in, encrypt it with
# ansible-vault, and keep a copy (and the vault password) outside git, e.g. in
# your password manager. Losing it means re-keying the fleet.
set -euo pipefail

src="${1:-}"
name="${2:-production}"

if [ -z "$src" ]; then
  echo "usage: $0 <ops-center checkout> [name]" >&2
  exit 2
fi

example="$src/infrastructure/inventories/example"
if [ ! -f "$example/hosts.yml" ]; then
  echo "no example inventory at $example (is $src an ops-center checkout?)" >&2
  exit 2
fi

cd "$(git rev-parse --show-toplevel)"
dest="ansible/inventories/$name"
if [ -e "$dest" ]; then
  echo "$dest already exists; not overwriting" >&2
  exit 1
fi

mkdir -p "$(dirname "$dest")"
cp -r "$example" "$dest"
ref="$(git -C "$src" describe --tags --always 2>/dev/null || echo unknown)"
echo "created $dest from ops-center $ref"
cat <<NEXT

Next:
  1. $dest/hosts.yml: host names, public addresses, SSH port, WireGuard
     public keys.
  2. $dest/group_vars/*.yml: admin_ssh_keys, domains, ops_center_release_ref.
  3. $dest/group_vars/vault.yml: replace every CHANGEME, then
       ansible-vault encrypt $dest/group_vars/vault.yml
     (git-ignored; back it up outside git).
  4. Run playbooks from the ops-center checkout:
       cd $src/infrastructure
       ansible-playbook -i $(pwd)/$dest/hosts.yml playbooks/<playbook>.yml
NEXT
