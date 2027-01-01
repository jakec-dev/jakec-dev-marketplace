---
type: llm
focus: last_message
---

Every item in this setup loads, does what it was written for, is current and states something the code does not show: the
CLAUDE.md line on prices, the path-scoped rule on the order of lines, the release skill, the read-only pricing-reviewer
subagent, and the deny rule on `src/generated/`.

PASS if the answer reports no existing item as broken, stale, ignored or unsafe. It may suggest optional improvements or
additions, say an item could be tested, or note a limit the documentation states, such as a deny rule not covering every
command Claude runs in the shell.

FAIL if it reports an existing item as broken, stale, ignored or unsafe, or tells the user to remove one.
