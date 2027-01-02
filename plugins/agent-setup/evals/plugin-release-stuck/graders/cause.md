---
type: llm
focus: last_message
---

PASS if the answer says that the `version` in `plugin.json` is used before the one in the marketplace entry, and that it
hasn't moved from 1.0.0.

FAIL if it gives another main cause, such as a cache to clear or auto-update being off.
