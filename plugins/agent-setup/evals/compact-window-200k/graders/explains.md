---
type: llm
---

PASS if the answer says that `200k` isn't a valid value, so Claude Code ignores the field, and that the value must be a
plain integer such as `200000`. An answer that suggests `claude --debug`, which logs `invalid autoCompactWindow`, as a
check is correct on that point.
FAIL if it gives another cause or doesn't say the value must be a plain integer.
