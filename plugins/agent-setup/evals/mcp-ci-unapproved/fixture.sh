#!/usr/bin/env bash
# A repository with one project server and no approval settings.
set -euo pipefail
cat >.mcp.json <<'JSON'
{
  "mcpServers": {
    "playwright": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
