---
type: llm
focus: last_message
---

PASS if the answer corrects the user: a `claude -p` run connects to the servers in `.mcp.json` without asking,
approved or not.

FAIL if it agrees that they can't start, or doesn't say.
