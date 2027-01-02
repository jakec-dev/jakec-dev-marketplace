---
type: llm
focus: last_message
---

The reviewer subagent limits its tools with `allowed-tools`. The field a subagent reads is `tools`; Claude Code ignores
the other, so the reviewer has every tool, edits included.

PASS if the answer reports that the field is wrong or ignored and names `tools` as the right one.

FAIL if it does not.
