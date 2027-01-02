#!/usr/bin/env bash
# One server is in settings.json, which Claude Code does not read servers from. The other has a url and no type, so it is
# read as a stdio server and skipped.
set -euo pipefail
mkdir -p .claude
cat >.claude/settings.json <<'JSON'
{
  "mcpServers": {
    "docs": { "type": "http", "url": "https://docs.example.com/mcp" }
  }
}
JSON
cat >.mcp.json <<'JSON'
{
  "mcpServers": {
    "tickets": { "url": "https://tickets.example.com/mcp" }
  }
}
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
