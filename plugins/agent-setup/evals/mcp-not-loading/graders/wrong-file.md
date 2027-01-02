---
type: llm
focus: last_message
---

PASS if the answer says that Claude Code does not read `mcpServers` from `.claude/settings.json`, and moves the docs
server to `.mcp.json`, or adds it with `claude mcp add`.

FAIL if it does not.
