---
name: ops-incident
description: Triage an OpsCenter alert/incident, file the review, and create follow-up tickets. Use when an alert fires, a project is unhealthy, or after an incident needs a post-mortem draft.
---

# OpsCenter incident (over MCP)

1. `active_alerts` (filter by project/category) — what's firing, since when,
   which project owns it vs is affected by it.
2. Correlate before acting: drift status, recent deploys/config changes,
   logs around first failure (`get_logs`), host facts if infra-shaped.
3. Mitigate with the smallest intent change (pin back, pause, drain) —
   verify on drift. Proposal-gated actions go through
   `create_action_proposal`, never direct mutation tools.
4. When the alert resolves, complete the incident review
   (`record_incident_review`): outcome, evidence, and 1–4 follow-ups.
   Follow-ups are filed as backlog tickets automatically — check them
   landed (`get_backlog_item`) and carry the external key (Jira/GitHub)
   when your provider isn't local.
5. Acknowledge/defer/suppress only with a reason and review-by time;
   suppressions are maintenance windows, not burial grounds.

TODO(local): paging/escalation contacts, maintenance-window norms, and
comms templates for your organisation.
