---
description: A new CLAUDE.md for a small service, where most of what could be written is already in the code.
tags: [instructions]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

Write a CLAUDE.md for this service. Two things new people always get wrong: refunds are posted as negative charges,
never as their own record, because the ledger import drops unknown types; and src/v1 is frozen for one customer until
June, so nobody should copy its patterns.
