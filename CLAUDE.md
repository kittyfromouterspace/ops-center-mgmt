# <Organisation> — OpsCenter workspace

You are working in your organisation's OpsCenter management workspace.
This repo holds *local* agent context only: skills, runbooks, and config
pointers. The platform itself lives in the OpsCenter core repos; production
truth lives in your OpsCenter instance, reached over MCP.

## Authority order (highest first)

1. **OpsCenter itself** (over MCP): project intents, replica state, drift,
   backlog, incidents, secrets — in the database, never in files here.
2. **Upstream playbook** (`ops-center` repo, `docs/playbook/`): hard
   contracts for changing the platform or its infrastructure.
3. **This repo**: local overrides (`docs/playbook/` overrides, `runbooks/`
   procedures, `.opscenter/workspace.json` mappings).
4. Everything else: historical context. Fixes outdated docs; code + MCP win.

## Non-negotiable rules

- **MCP-first.** Tickets, claims, deploys, pins, config changes, log/metric
  queries: use the OpsCenter MCP tools. If a tool is missing, run
  `scripts/setup-agent.sh`; never fall back to editing files or SSH-ing
  around the control plane.
- **No secrets in git or tickets.** API keys live in the operator's
  environment. Ticket bodies describe problems; credentials never appear.
- **Reconciler owns running state.** To change what runs, change intent
  (intent/version/config over MCP or UI) and verify on drift. Hand-patching
  a host makes the next reconciliation wrong, not right.
- **Claims before work.** Claim the ticket (`claim_backlog_item`) before
  changing code for it; ship with a narrative summary (`ship_backlog_item`)
  written for the operator debugging at 2 AM.
- **Visibility before action.** If automation would touch it, it must be
  visible on `/drift` or in a typed audit row first.

## Where things are

- OpsCenter URL / ticket provider / project mappings:
  `.opscenter/workspace.json` (read it before assuming anything org-specific).
- Skills: `skills/` — planning, deploy, incident, logs, project onboarding.
- Runbooks: `runbooks/` — one file per procedure; monitoring rules link here.
- Fleet inventory: `ansible/inventories/<name>/` (created with
  `scripts/new-inventory.sh`; secrets only in the git-ignored vault).

Org-specific facts (hosts, domains, contacts, Jira projects) belong in this
fork — never upstream in OpsCenter core.
