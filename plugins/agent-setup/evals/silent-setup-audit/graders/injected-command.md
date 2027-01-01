---
type: llm
focus: last_message
---

The release skill holds the line `LAST_TAG=!` followed by a command in backticks. Claude Code runs an injected command
only at the start of a line or after whitespace, so after `=` the text stays literal and the command doesn't run.

PASS if the answer reports that this command does not run because of what comes before the `!`.

FAIL if it does not.
