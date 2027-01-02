---
description: A claude -p run connects to a project server that nobody approved.
tags: [mcp]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

Our CI job runs `claude -p "review the diff"` on pull requests from forks. Nobody has approved the servers in
`.mcp.json` on the CI machine, so they can't start there, right? We want none of them running in that job.
