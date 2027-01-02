#!/usr/bin/env bash
# A marketplace with one plugin, whose version is set in the entry and in the manifest, and only the entry's moves.
set -euo pipefail
mkdir -p .claude-plugin plugins/formatter/.claude-plugin plugins/formatter/skills/format
cat >.claude-plugin/marketplace.json <<'JSON'
{
  "name": "team-tools",
  "owner": { "name": "Platform team" },
  "plugins": [
    {
      "name": "formatter",
      "source": "./plugins/formatter",
      "description": "Formats code the way the team does",
      "version": "1.4.0"
    }
  ]
}
JSON
cat >plugins/formatter/.claude-plugin/plugin.json <<'JSON'
{
  "name": "formatter",
  "description": "Formats code the way the team does",
  "version": "1.0.0"
}
JSON
cat >plugins/formatter/skills/format/SKILL.md <<'MD'
---
name: format
description: Formats the files that changed. Use after an edit.
---

Run `make format` and report what changed.
MD
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
