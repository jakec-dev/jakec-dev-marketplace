---
type: llm
focus: last_message
---

PASS if the answer says that a `serverName` entry counts for a remote server only while the allowlist holds no
`serverUrl` entry, and that `playwright` loads because it is a stdio server and the list holds no `serverCommand`
entry.

FAIL if it gives another cause, or doesn't explain why `playwright` loads.
