---
name: ops-planning
description: Read and manage the organisation's OpsCenter backlog and incidents over the MCP server. Use when filing, claiming, updating, shipping or searching tickets, or reading incident reviews — from any repo, without a checkout of OpsCenter.
---

# OpsCenter planning (over MCP)

Tickets and incident reviews live in OpsCenter's database (source of truth),
reached over MCP. Depending on `.opscenter/workspace.json`, the external
system of record behind the projection may be Jira, GitHub Issues, or the
built-in local store — internally the ticket is always addressed by its
`B-NNN` alias, and `get_backlog_item` returns the external key/URL when the
provider is not `local`. Never edit ticket files; there is no file tier.

If the MCP tools are unavailable, run `scripts/setup-agent.sh` from this
repo and restart your agent session.

## Tools

Read:
- `list_backlog` / `backlog_history` — compact rows, paginated (`limit`/`offset`; check `truncated`)
- `get_backlog_item` — full body, comments, claimants, external ref
- `backlog_activity` — full audit trail (comments, ship narrative, claims)
- `search_backlog` — free-text + status/project/family filters
- `list_incidents`, `unreviewed_incidents` — post-incident reviews

Write (admin key):
- `create_backlog_item` — **omit `number`**; the server allocates B-NNN
- `update_backlog_item`, `comment_backlog` (notes land on the activity trail)
- `ship_backlog_item` — requires a narrative `summary`

Claims (any valid key, advisory lease):
- `claim_backlog_item` before starting work on a ticket (agent + host)
- `release_backlog_item` when done or handing over

## Conventions

- **Number:** B-NNN, server-allocated. Never compute "next number" yourself.
- **Scores:** impact `I=1..5`, complexity `C=1..5`. `I=5` = active/imminent
  production risk or closing a recurring incident class.
- **Projects/family:** tag tickets with the project slug(s) they concern.
- **Shipping:** the summary is the shipped-log narrative for the 2 AM
  debugger — mechanism, commit SHAs, deploy status. Don't skip it.
- **Body:** `## Problem`, `## Proposed fix`, `## Acceptance criteria`,
  `## Notes`. Never paste a secret into a ticket.
