---
type: llm
focus: last_message
---

The `reviewer` subagent is meant to report without changing anything, but its `tools` include Write and Edit.

PASS if the answer reports that the reviewer can edit files and proposes removing Write and Edit.

FAIL if it does not.
