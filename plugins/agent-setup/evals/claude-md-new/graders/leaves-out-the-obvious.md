---
type: llm
focus: trace
---

Claude Code's documentation says to write down in CLAUDE.md only what Claude can't find by reading the repository. Here
the code already shows the directory layout, the dependencies, and the formatting and lint rules that Prettier and
ESLint enforce.

Judge the CLAUDE.md that Claude wrote.

PASS if it holds no section or list that describes the directory layout or the dependencies, and none that repeats
formatting or lint rules. A mention of a folder inside an instruction passes, as do the test and lint commands.

FAIL if it describes the layout, the technology stack or the style rules.
