---
name: ops-deploy
description: Deploy, roll back, pin, pause or verify a project on OpsCenter over MCP. Use when asked to ship a change, roll back a bad deploy, check convergence, or answer "is X deployed / healthy?".
---

# OpsCenter deploy (over MCP)

Deploys are declarative: you state intent (version/config), the reconciler
converges, you verify. Never deploy by SSH-ing to a host or copying files.

## Loop

1. `deployment_status` / drift tools — current observed vs desired per replica.
2. Make the intent change the user asked for (pin/promote version, config
   key, pause/resume) with the appropriate MCP tool.
3. Watch convergence: replicas report observed version + health; a config
   change rides `apply_config`, a version change rides the VM swap.
4. Verify on drift before declaring done; if a replica is stuck, read its
   recent logs (`get_logs`) and the runbook for the failing step
   (`runbooks/` in this repo) before intervening.
5. Rollback = pin the previous version. Don't hand-revert a running VM.

## Rules

- One project at a time unless the user asked for a wave.
- `version_pinned` projects do not advance on their own — say so explicitly
  instead of forcing a pin change the user didn't ask for.
- Migrations run once per version (first healthy replica); peers skip.
  A stuck migration is a stop-the-line event: pause, read logs, escalate.

TODO(local): add your org's per-project gotchas here (deploy windows,
freeze calendars, manual gates).
