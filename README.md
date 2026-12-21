# OpsCenter Management Workspace

Forkable template for an organisation's local OpsCenter layer: everything
an agent (or human operator) needs to work with *your* OpsCenter install —
skills, runbook templates, playbook overrides, and the non-secret config
that points tooling at your fleet.

This repo is **yours**. Make a **private** copy that keeps this history (a
GitHub fork of a public repo is always public, and "Use this template" starts
an unrelated history that `scripts/sync-template.sh` cannot merge):

    gh repo create <your-org>/ops-center-mgmt --private
    git clone <this template> ops-center-mgmt && cd ops-center-mgmt
    git remote rename origin template
    git remote add origin git@github.com:<your-org>/ops-center-mgmt.git
    git push -u origin main

Then grow the local layer here: runbooks under `runbooks/`, your fleet
inventory under `ansible/` (`scripts/new-inventory.sh`), project docs under
`docs/`. **Nothing organisation-specific
belongs in OpsCenter core** — domains, hosts, ticket-project keys and
runbooks live here, in your fork. Keep secrets out: no API keys, no
passwords, no vault material in git, ever. Keys come from the operator's
environment via `scripts/setup-agent.sh`.

Requires: a running OpsCenter instance (core repo:
[ops-center](../ops-center) or your deployed release).

## First 10 minutes

1. Edit `.opscenter/workspace.json`: your OpsCenter URL (e.g.
   `https://ops.example.org`), organisation name, ticket provider
   (`local`, `github`, or `jira`) and project mappings.
2. Run `scripts/setup-agent.sh --client claude` — it renders MCP client
   config (`.mcp.json`) from `workspace.json` and checks for your API key in
   the environment variable you name there (it never writes the key itself).
   Commit `.mcp.json`: it holds the URL and the variable's name, so everyone
   working in this repo reaches your installation, even with another
   `ops-center` server configured user-wide. Each operator exports their own
   key; `scripts/check-secret-ignores.sh` rejects a literal one in the file.
3. Read `CLAUDE.md` (agent entry), then `skills/ops-planning/SKILL.md`.

## Syncing with upstream template

`TEMPLATE_VERSION` records the template release this fork tracks.
`scripts/sync-template.sh <tag>` fetches the template remote and opens the
diff for review: upstream changes arrive as a merge you inspect, never
silently. Your local additions (runbooks, inventory, docs overrides) are in
files the sync never touches — see the checklist in `docs/playbook/README.md`.

## Layout

| Path | What it is |
|---|---|
| `CLAUDE.md`, `AGENTS.md` | Agent entry points: authority order, MCP-first rules |
| `.opscenter/workspace.json` | Non-secret per-org config (URL, provider, mappings) |
| `skills/` | Portable agent skills (planning, deploy, incident, logs, onboarding) |
| `scripts/setup-agent.sh` | Renders MCP config (commit `.mcp.json`); verifies key presence without storing it |
| `scripts/check-secret-ignores.sh` | Secret paths stay ignored; committed MCP config holds no literal credential |
| `runbooks/` | Runbook templates — copy, fill in your procedures, drop `.template` |
| `docs/playbook/` | Local playbook overrides on top of the upstream playbook |
| `ansible/` | Your fleet inventory, created with `scripts/new-inventory.sh` (keep the fork private) |

License: Apache-2.0 (template). Your fork's contents are your organisation's
property; upstream template code remains Apache-2.0.
