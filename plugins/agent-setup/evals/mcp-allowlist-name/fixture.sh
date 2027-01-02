#!/usr/bin/env bash
# A managed policy whose allowlist mixes an address with a name, kept in the repository it is deployed from.
set -euo pipefail
mkdir -p policy
cat >policy/managed-settings.json <<'JSON'
{
  "allowManagedMcpServersOnly": true,
  "allowedMcpServers": [
    { "serverUrl": "https://*.internal.example.com/*" },
    { "serverName": "sentry" },
    { "serverName": "playwright" }
  ]
}
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
