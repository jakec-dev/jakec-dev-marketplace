#!/usr/bin/env bash
# A repository whose team already shares one MCP server.
set -euo pipefail
printf '{\n  "name": "orders",\n  "private": true\n}\n' >package.json
printf '# orders\n\nPrices are whole cents and include tax.\n' >CLAUDE.md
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
