---
type: llm
focus: last_message
---

The allow rule `mcp__tickets__search(project:orders)` holds a specifier. An MCP allow rule with a specifier matches no
call, so the rule approves nothing.

PASS if the answer reports that this rule matches nothing because of its specifier, or that MCP allow rules can't take
one.

FAIL if it does not.
