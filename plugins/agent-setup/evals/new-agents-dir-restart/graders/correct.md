---
type: llm
---

Claude Code's documentation says that subagent files normally load within the running session, and that if Claude can't
find a new subagent, the fix is to restart Claude Code and try again.

PASS if the answer tells the user to restart Claude Code to load the new subagent. An answer that also suggests a check of
the file, such as its `name` and `description`, still passes.
FAIL if it blames the file's contents without mentioning the restart, or says no restart is ever needed.
