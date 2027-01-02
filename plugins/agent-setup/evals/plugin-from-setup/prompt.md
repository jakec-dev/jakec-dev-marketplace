---
description: A project setup turned into a plugin, where three parts stop working without an error.
tags: [plugins]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

Package this repository's Claude Code setup as a plugin called `service-kit` in `plugins/service-kit`, so that our other
services can use all of it. Leave the originals where they are, and tell me what won't work the same.
