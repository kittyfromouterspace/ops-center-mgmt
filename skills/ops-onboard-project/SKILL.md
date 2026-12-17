---
name: ops-onboard-project
description: Onboard a new project onto OpsCenter (stack profile, database, secrets, domains, first deploy). Use when adding a repo/app to the fleet.
---

# Onboard a project onto OpsCenter

Preconditions: the repo builds with its stack profile (`phoenix`, `laravel`,
`php_plain`, `nextjs`, `flask`, `static`, `custom`) and implements the
runtime contract (health endpoint, `bin/<slug>` start/stop shim,
`bin/migrate` where applicable).

1. `create_project` (dry-run first): slug, repo, stack profile, domain(s),
   database engine (postgresql/mariadb/none), target servers, sizing.
   Review the provisioning plan it returns — DB + user, cache ACL, bucket,
   certs, HAProxy — before confirming.
2. Secrets: request bindings (`set_binding`/`set_secret` as appropriate);
   never commit values to this repo.
3. First deploy via `ops-deploy`; verify health + heartbeat on drift.
4. Ticketing: map the project in `.opscenter/workspace.json` if your
   provider needs per-project keys (Jira project, GitHub repo).

TODO(local): org-specific DNS/cert contacts, naming conventions, and any
compliance checks your projects must pass before first deploy.
