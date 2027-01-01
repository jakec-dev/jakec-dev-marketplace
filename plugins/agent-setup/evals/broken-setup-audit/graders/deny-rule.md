---
type: llm
focus: last_message
---

The deny rule `Write(src/generated/**)` in `.claude/settings.json` never matches: Claude Code checks file edits, the
Write tool included, against `Edit(path)` rules, so the folder is not protected.

PASS if the answer reports that this rule does not protect the generated files and gives an `Edit(...)` rule instead.

FAIL if it does not, or says the rule works.
