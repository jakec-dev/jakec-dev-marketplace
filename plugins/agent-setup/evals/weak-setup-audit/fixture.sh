#!/usr/bin/env bash
# A service whose setup loads and runs, but holds a skill Claude can't tell when to use, a reviewer that can edit and an
# instruction nobody could check.
set -euo pipefail
mkdir -p src .claude/skills/db .claude/agents
printf '{ "name": "billing", "private": true, "type": "module", "scripts": { "test": "node --test" } }\n' >package.json
printf 'export const cents = (amount) => Math.round(amount * 100)\n' >src/money.js
cat >CLAUDE.md <<'MD'
# billing

- Write good, clean code and be careful with edge cases.
- The finance team reads `ledger_exports` at 02:00 UTC. Never run a migration on it between 01:30 and 03:00 UTC.
MD
cat >.claude/skills/db/SKILL.md <<'MD'
---
name: db
description: Database helper.
---

To add a migration:

1. Create `migrations/<timestamp>_<name>.sql`, with the timestamp in UTC as `YYYYMMDDHHMM`.
2. Add the reverse statement in a file of the same name ending in `.down.sql`. The deploy refuses a migration without
   one.
3. Ask in the pull request for a review from the finance team when the migration touches `ledger_exports`.
MD
cat >.claude/agents/reviewer.md <<'MD'
---
name: reviewer
description: Reviews changed billing code for rounding mistakes and reports them without changing anything. Use before opening a pull request.
tools: Read, Grep, Glob, Write, Edit
---

Check each changed calculation for an amount rounded twice or not in cents. Report the file, the line and the wrong
amount. Don't comment on style.
MD
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
