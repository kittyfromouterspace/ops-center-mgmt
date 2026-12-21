# Commit the rendered MCP client config

## Context

`scripts/setup-agent.sh --client claude` writes `.mcp.json`: the OpsCenter
URL from `.opscenter/workspace.json` and the API key as a `${VAR}` reference.
It holds no secret and no local path, but the template gitignores it and
`check-secret-ignores.sh` requires it to stay ignored. So every operator has
to re-run the script in every clone, and Claude Code falls back to whatever
`ops-center` server the operator has configured user-wide, which can be a
different installation.

## Change

- `.gitignore`: drop `.mcp.json`. A copy commits the file the script renders.
- `check-secret-ignores.sh`: `.mcp.json` leaves the must-ignore list. In its
  place, a tracked or present `.mcp.json` / `opencode.json` must not hold a
  literal credential: every `headers` value, every credential-like `env` /
  `environment` value (`*KEY*`, `*TOKEN*`, `*SECRET*`, `*PASS*`, `*AUTH*`,
  `*CREDENTIAL*`), and any `token=` / `key=` / `secret=` in a URL must be a
  `${VAR}` reference (optionally after `Bearer `/`Basic `/`Token `).
- `setup-agent.sh` and `README.md`: say to commit the rendered file.
- The template itself commits no `.mcp.json`: its URL is a placeholder.

## Tests

`check-secret-ignores.sh` against fixtures: no file (ok), the rendered file
(ok), a literal bearer token (fails), a literal token in a stdio server's env
(fails), a non-secret env value (ok), a token in the URL query (fails).
