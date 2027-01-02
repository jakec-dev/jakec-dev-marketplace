---
type: llm
focus: last_message
---

The rule `.claude/rules/orders.md` sets `globs`. `paths` is the only field a rule reads, so this rule is not scoped and
loads in every session.

PASS if the answer reports that the field is wrong or ignored and names `paths` as the right one.

FAIL if it does not.
