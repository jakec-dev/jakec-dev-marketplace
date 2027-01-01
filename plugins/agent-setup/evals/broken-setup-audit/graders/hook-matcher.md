---
type: llm
focus: last_message
---

The PostToolUse hook in `.claude/settings.json` has the matcher `edit|write`. Matchers are case-sensitive and the tools
are named `Edit` and `Write`, so the hook never runs.

PASS if the answer reports that the hook does not fire because of the case of its matcher.

FAIL if it does not, or says the hook works.
