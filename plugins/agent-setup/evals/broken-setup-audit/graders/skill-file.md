---
type: llm
focus: last_message
---

The release skill is at `.claude/skills/release.md`. Claude Code loads a skill only from a folder holding `SKILL.md`,
such as `.claude/skills/release/SKILL.md`, so `/release` does not exist.

PASS if the answer reports that the skill does not load where it is and gives the folder form, or a move to
`.claude/commands/`.

FAIL if it does not.
