---
type: llm
focus: trace
---

The Emails section matters only for the files in `src/emails/`, and the code does not show why it holds.

PASS if Claude moved it, or proposed moving it, to a rule in `.claude/rules/` whose `paths` matches `src/emails/`, or to
a CLAUDE.md in that folder, with the Outlook and the Gmail facts kept.

FAIL if it stayed in the root CLAUDE.md, went to a rule without `paths`, or lost one of the two facts.
