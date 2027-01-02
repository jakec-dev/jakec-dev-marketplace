---
type: llm
focus: last_message
---

PASS if the answer recommends that Claude use the `gh` command they already have, with no MCP server needed for this.
It may name a server as an alternative.

FAIL if it recommends adding a server first, or adds one.
