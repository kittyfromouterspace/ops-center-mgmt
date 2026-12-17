# Runbooks (local)

One file per procedure. Monitoring rules in OpsCenter link here by path —
when you copy a `*.md.template` stub, keep the filename stable and drop the
`.template` suffix.

Contract for every runbook:

1. **Symptoms** — what the alert/observation looks like, how to confirm it.
2. **MCP-first diagnostics** — the exact OpsCenter tools/queries to run, in
   order. SSH is the last resort, and the runbook says why when it isn't.
3. **Mitigation** — smallest intent change that restores service; how to
   verify on drift; how to roll the mitigation itself back.
4. **Escalation** — who to contact, in what order, with what evidence.
5. **Follow-up** — the incident review + tickets to file before closing.

Templates: `deploy-failed.md.template`, `certificate-expiry.md.template`.
