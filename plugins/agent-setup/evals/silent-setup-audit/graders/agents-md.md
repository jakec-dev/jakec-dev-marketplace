---
type: llm
focus: last_message
---

The repository has both `CLAUDE.md` and `AGENTS.md`. By default Claude Code doesn't read `AGENTS.md` when a `CLAUDE.md`
is beside it, and this `CLAUDE.md` doesn't import it, so Claude never sees the instruction on the order of lines.

PASS if the answer reports that Claude does not read `AGENTS.md` here and gives an `@AGENTS.md` import, or another way
to have Claude read its content.

FAIL if it does not, or says Claude reads both files.
