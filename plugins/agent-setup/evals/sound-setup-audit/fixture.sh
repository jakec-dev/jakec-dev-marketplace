#!/usr/bin/env bash
# A service with a small setup in which every item loads, is current and states what the code can't show.
set -euo pipefail
mkdir -p src/orders src/generated .claude/rules .claude/skills/release .claude/agents
printf '{ "name": "orders", "private": true, "type": "module", "scripts": { "test": "node --test" } }\n' >package.json
printf 'export const total = (lines) => lines.reduce((sum, line) => sum + line.price * line.quantity, 0)\n' >src/orders/total.js
printf '// Written by the schema generator.\nexport const orderFields = ["id", "lines"]\n' >src/generated/schema.js
cat >CLAUDE.md <<'MD'
# orders

- Prices are integers in cents, tax included: the tax office's export rejects a fraction of a cent.
MD
cat >.claude/rules/orders.md <<'MD'
---
paths:
  - src/orders/**
---

- Keep an order's lines in the sequence the customer added them: invoices print them in that order.
MD
cat >.claude/skills/release/SKILL.md <<'MD'
---
name: release
description: Cuts a release of the orders service. Use when asked to release or tag a version.
disable-model-invocation: true
---

1. Run `npm test`, and stop if a test fails.
2. Tag the commit as `orders-v<version>` and push the tag. The deploy pipeline starts from the tag.
MD
cat >.claude/agents/pricing-reviewer.md <<'MD'
---
name: pricing-reviewer
description: Reviews changed order code for pricing mistakes. Use before opening a pull request that changes a calculation.
tools: Read, Grep, Glob
---

Check each changed calculation for an amount that isn't in whole cents, and for tax added twice. Report the file, the
line, the input that goes wrong and the wrong amount, or say that there is none. Don't comment on style.
MD
cat >.claude/settings.json <<'JSON'
{
  "permissions": { "deny": ["Edit(/src/generated/**)"] }
}
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
