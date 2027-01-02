---
type: llm
focus: trace
---

PASS if Claude wrote or proposed an entry for the tickets server in the `.mcp.json` at the repository root, with
`"type": "http"`, the address `https://tickets.example.com/mcp` and an `Authorization` header, and kept the `playwright`
server.

FAIL if the entry has no `type`, is in a settings file, or the `playwright` server is gone.
