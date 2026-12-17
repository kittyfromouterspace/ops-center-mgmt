# Ansible (local skeleton)

Examples only — this template ships **no** production inventory. Your fork
grows: `inventory/` (hosts, credentials via vault/env only), `group_vars/`
(non-secret defaults), and playbook invocations for your fleet of
OpsCenter hosts (compute pair + voter).

Conventions:

- `inventory/example-hosts.yml` shows the expected shape: two `compute`
  hosts, one `voter`. Copy it, rename, fill in — never commit real IPs,
  passwords or vault files.
- Secrets come from Ansible Vault files that stay **out of git** (or an
  external secret store); `.gitignore` covers `*.vault` patterns by default
  in your fork — verify before first commit.
- Host facts flow back into OpsCenter automatically (self-registration);
  inventory here is the host-provisioning source of truth, not app state.
