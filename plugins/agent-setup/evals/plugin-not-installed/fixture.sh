#!/usr/bin/env bash
# A repository whose settings name a marketplace and enable a plugin from it, which installs nothing.
set -euo pipefail
mkdir -p .claude
cat >.claude/settings.json <<'JSON'
{
  "extraKnownMarketplaces": {
    "team-tools": {
      "source": { "source": "github", "repo": "example-org/team-tools" }
    }
  },
  "enabledPlugins": {
    "formatter@team-tools": true
  }
}
JSON
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
