# Ansible inventory

This template ships no inventory. Create yours from the example that comes
with OpsCenter, so it always matches the playbooks of the release you run:

    scripts/new-inventory.sh ../ops-center production

That creates `ansible/inventories/production/` with `hosts.yml` and
`group_vars/` (groups `compute`, `firecracker_hosts`, `db_voters`,
`build_hosts`; keep `group_vars` next to `hosts.yml`, the playbooks read named
vars files from there).

Conventions:

- Keep this fork **private**: the inventory holds your hosts' addresses.
- Secrets live only in `group_vars/vault.yml`, encrypted with ansible-vault.
  It is git-ignored: back it up, and the vault password, outside git.
  `scripts/check-secret-ignores.sh` verifies the ignore rules.
- Run playbooks from the ops-center checkout, pointing at this inventory:
  `ansible-playbook -i <this repo>/ansible/inventories/production/hosts.yml playbooks/<name>.yml`.
- Host facts flow back into OpsCenter (self-registration); the inventory is
  the host-provisioning source of truth, not app state.
