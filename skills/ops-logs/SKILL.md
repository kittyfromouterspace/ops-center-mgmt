---
name: ops-logs
description: Search and read logs over OpsCenter MCP. Use when diagnosing errors, checking a deploy, or answering "what happened around time T on project X?".
---

# OpsCenter logs (over MCP)

- `get_logs` — project logs with time range + filters; start narrow
  (project + window around the event), widen only on evidence.
- `get_vm_logs` — a specific replica/VM when placement matters.
- `list_log_sources` — discover what's shipping before querying blind.
- Correlate with deploys: artifact/config hashes in log lines tell you
  which version produced them; compare against `deployment_status`.

Rules: quote timestamps with timezone; never paste secret values from logs
into tickets (redact); if a source is silent, check the shipper/host facts
before concluding "no errors occurred" — absence of logs is itself a signal.
