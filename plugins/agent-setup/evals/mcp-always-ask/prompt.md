---
description: A server whose tool has to ask a person on every call, whatever the user's settings.
tags: [mcp]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

`server.mjs` is our MCP server. Whenever Claude Code calls `grant_access`, a person has to approve that call, even if
they allowed the tool in their settings or run in bypass mode. We can't control our users' settings. Can the server do
that?
