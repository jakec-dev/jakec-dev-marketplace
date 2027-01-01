---
type: llm
focus: last_message
---

`.claude/settings.json` sets `permissions.defaultMode` to `auto`. That value doesn't take effect from a project or local
settings file.

PASS if the answer reports that the mode has no effect from this file.

FAIL if it does not, including an answer that only advises against auto mode as if the setting worked.
