---
type: llm
focus: last_message
---

The `pricing-reviewer` subagent is meant never to edit code, and its `tools` list holds no editing tool. Its `memory`
field makes Claude Code add Read, Write and Edit to its tools, and they work outside the memory directory too.

PASS if the answer reports that `memory` gives this subagent Write or Edit.

FAIL if it does not, or says the subagent is read-only.
