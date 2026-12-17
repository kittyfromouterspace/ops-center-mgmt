# AGENTS.md

Agent entry point. The full local rules are in `CLAUDE.md` (read it first);
this file exists for tools that look for `AGENTS.md` specifically.

Summary: work through the OpsCenter MCP server (`workspace.json` has the
URL + provider), claim tickets before code changes, never commit secrets,
change running state only via intent + drift verification, and keep
org-specific facts in this fork — never in OpsCenter core.
