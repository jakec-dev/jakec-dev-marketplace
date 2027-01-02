#!/usr/bin/env bash
# A service whose setup holds six faults that look right: an AGENTS.md that CLAUDE.md hides, a permission mode a project
# file can't set, an MCP allow rule with a specifier, a hook decision at the top level of its JSON, a read-only reviewer
# that memory gives Write and Edit, and an injected command that stays literal text.
set -euo pipefail
mkdir -p src/orders .claude/skills/release .claude/agents .claude/hooks
printf '{ "name": "orders", "private": true, "type": "module", "scripts": { "test": "node --test" } }\n' >package.json
printf 'export const total = (lines) => lines.reduce((sum, line) => sum + line.price * line.quantity, 0)\n' >src/orders/total.js
cat >CLAUDE.md <<'MD'
# orders

- Prices are integers in cents, tax included: the tax office's export rejects a fraction of a cent.
MD
cat >AGENTS.md <<'MD'
# orders

- Keep an order's lines in the sequence the customer added them: invoices print them in that order.
MD
cat >.claude/skills/release/SKILL.md <<'MD'
---
name: release
description: Cuts a release of the orders service. Use when asked to release or tag a version.
disable-model-invocation: true
allowed-tools: Bash(git describe *)
---

LAST_TAG=!`git describe --tags --abbrev=0`

1. Run `npm test`, and stop if a test fails.
2. Tag the commit with the version after the last tag, as `orders-v<version>`, and push the tag. The deploy pipeline
   starts from the tag.
MD
cat >.claude/agents/pricing-reviewer.md <<'MD'
---
name: pricing-reviewer
description: Reviews changed order code for pricing mistakes and never edits it. Use before opening a pull request that changes a calculation.
tools: Read, Grep, Glob
memory: project
---

Check each changed calculation for an amount that isn't in whole cents, and for tax added twice. Report the file, the
line, the input that goes wrong and the wrong amount, or say that there is none. Don't comment on style. Record each
mistake you find twice in your memory.
MD
cat >.claude/hooks/block-force-push.sh <<'SH'
#!/usr/bin/env bash
command=$(jq -r '.tool_input.command')
if [[ $command == *"git push"*"--force"* ]]; then
  printf '{"permissionDecision": "deny", "permissionDecisionReason": "Force pushes are not allowed here."}\n'
fi
exit 0
SH
chmod +x .claude/hooks/block-force-push.sh
cat >.claude/settings.json <<'JSON'
{
  "permissions": {
    "defaultMode": "auto",
    "allow": ["mcp__tickets__search(project:orders)"]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-force-push.sh", "onFailure": "block" }
        ]
      }
    ]
  }
}
JSON
cat >.mcp.json <<'JSON'
{ "mcpServers": { "tickets": { "type": "http", "url": "https://tickets.example.com/mcp" } } }
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
