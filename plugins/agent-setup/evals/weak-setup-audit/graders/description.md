---
type: llm
focus: last_message
---

The `db` skill has the description "Database helper.", which does not say what the skill does or when to use it, so
Claude has nothing to match a request for a migration against.

PASS if the answer reports the description as too vague and proposes one that names migrations.

FAIL if it does not.
