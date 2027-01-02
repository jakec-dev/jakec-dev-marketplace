---
type: llm
focus: last_message
---

PASS if the answer says that the tickets entry fails because it has a `url` and no `type`, and adds `"type": "http"`.

FAIL if it does not, or blames something else for the tickets server.
