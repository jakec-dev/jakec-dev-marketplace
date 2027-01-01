---
description: An audit of a setup with nothing wrong, to catch false findings.
tags: [setup-content, audit]
max_turns: 60
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
disallowed_tools: [Bash]
---

Audit our Claude Code setup and tell me what to fix.
