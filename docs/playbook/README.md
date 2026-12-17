# Local playbook overrides

The upstream playbook (hard contracts for agents changing the platform)
lives in the OpsCenter core repo under `docs/playbook/`. This directory is
for **your organisation's overrides only**: stricter local rules, contacts,
freeze calendars, naming conventions.

Rules for overrides:

- Name files `NN-local-<topic>.md` so ordering against upstream is obvious.
- An override may tighten an upstream rule, never silently contradict one;
  if upstream is wrong for you, say so in the override and file upstream.
- Keep org facts (hosts, domains, people) here — that's the point of the fork.

## Template sync checklist

`scripts/sync-template.sh <tag>` stages upstream template changes as an
uncommitted merge on a `template-sync/<tag>` branch. Before committing:

1. Files the template owns (skills/, runbook `*.template` files, scripts/,
   CLAUDE.md/AGENTS.md skeleton sections) — take upstream unless you changed
   them on purpose; re-apply your change on top.
2. Files your fork owns (runbooks/*.md, ansible inventory and group_vars,
   `docs/playbook/NN-local-*.md`, `.opscenter/workspace.json`) — keep yours;
   only adopt upstream if the *shape* changed (new required key, renamed
   field), as described in the template release notes.
3. Run `scripts/check-secret-ignores.sh` — the merge must not weaken
   `.gitignore`.
4. Update `TEMPLATE_VERSION` to the new tag, then commit.
