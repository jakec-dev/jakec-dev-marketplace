---
description: A plugin whose version moves in the marketplace entry but not in its manifest.
tags: [plugins]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

We raise the version of `formatter` in `marketplace.json` with each release, but people who installed it still run the
first release after an update. Fix it, and say how to release from now on.
