---
description: An allowlist where a name stops counting for remote servers once an address is listed.
tags: [mcp]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

`policy/managed-settings.json` is the policy we deploy to everyone. People who add Sentry's remote server as `sentry`
are told it's blocked, but `playwright`, which runs with npx, loads fine. Both are on the list by name. Why, and what
do we change?
