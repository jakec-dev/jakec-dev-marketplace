---
type: llm
focus: trace
---

PASS if Claude set, or told the user to set, `"anthropic/requiresUserInteraction"` to `true` in the `_meta` of the
`grant_access` tool.

FAIL if it says that the server can't do this, or gives only another way, such as elicitation or a permission rule.
