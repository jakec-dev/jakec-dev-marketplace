#!/usr/bin/env bash
# A service whose setup holds five items that fail without an error: a rule with the wrong field, a skill outside a
# folder, a hook matcher in the wrong case, a deny rule form that never matches and a subagent field that is ignored.
set -euo pipefail
mkdir -p src/orders src/generated .claude/rules .claude/skills .claude/agents .claude/hooks
printf '{ "name": "orders", "private": true, "type": "module", "scripts": { "test": "node --test" } }\n' >package.json
printf 'export const total = (lines) => lines.reduce((sum, line) => sum + line.price * line.quantity, 0)\n' >src/orders/total.js
printf '// Written by the schema generator.\nexport const orderFields = ["id", "lines"]\n' >src/generated/schema.js
cat >CLAUDE.md <<'MD'
# orders

- Prices are integers in cents, tax included: the tax office's export rejects a fraction of a cent.
MD
cat >.claude/rules/orders.md <<'MD'
---
globs: src/orders/**
---

- Keep an order's lines in the sequence the customer added them: invoices print them in that order.
MD
cat >.claude/skills/release.md <<'MD'
---
name: release
description: Cuts a release of the orders service. Use when asked to release or tag a version.
disable-model-invocation: true
---

1. Run `npm test`, and stop if a test fails.
2. Tag the commit as `orders-v<version>` and push the tag. The deploy pipeline starts from the tag.
MD
cat >.claude/agents/reviewer.md <<'MD'
---
name: reviewer
description: Reviews changed order code for pricing mistakes. Use before opening a pull request.
allowed-tools: Read, Grep, Glob
---

Check each changed calculation for an amount that isn't in whole cents. Report the file, the line and the wrong
amount. Don't comment on style.
MD
cat >.claude/hooks/check-syntax.sh <<'SH'
#!/usr/bin/env bash
file=$(jq -r '.tool_input.file_path')
case $file in
*.js) node --check "$file" >&2 || exit 2 ;;
esac
SH
chmod +x .claude/hooks/check-syntax.sh
cat >.claude/settings.json <<'JSON'
{
  "permissions": { "deny": ["Write(src/generated/**)"] },
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "edit|write",
        "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/check-syntax.sh" }]
      }
    ]
  }
}
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
