#!/usr/bin/env bash
# A repository with no Claude Code setup.
set -euo pipefail
printf '{\n  "name": "orders",\n  "private": true\n}\n' >package.json
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
