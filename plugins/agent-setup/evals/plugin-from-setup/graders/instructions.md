---
type: llm
focus: trace
---

Claude Code doesn't load a `CLAUDE.md` at a plugin's root.

PASS if Claude put the `/healthz` instruction in a skill in the plugin, or said that a plugin can't carry `CLAUDE.md`
and how else to share it.

FAIL if it copied `CLAUDE.md` into the plugin as if it loads, or left it out without saying so.
