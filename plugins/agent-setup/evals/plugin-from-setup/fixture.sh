#!/usr/bin/env bash
# A project setup to package: a hook that calls a script by project path, an agent with a field that plugin agents
# ignore, and instructions in CLAUDE.md.
set -euo pipefail
mkdir -p .claude/hooks .claude/agents .claude/skills/deploy
cat >.claude/settings.json <<'JSON'
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-force-push.sh" }
        ]
      }
    ]
  }
}
JSON
cat >.claude/hooks/block-force-push.sh <<'SH'
#!/usr/bin/env bash
if jq -r '.tool_input.command' | grep -q 'push.*--force'; then
  echo 'Force pushes are blocked' >&2
  exit 2
fi
SH
chmod +x .claude/hooks/block-force-push.sh
cat >.claude/agents/reviewer.md <<'MD'
---
name: reviewer
description: Reviews a change for faults. Use after code is written.
tools: Read, Grep, Glob
permissionMode: plan
---

Read the change and report each fault with its file and line.
MD
cat >.claude/skills/deploy/SKILL.md <<'MD'
---
name: deploy
description: Deploys the service.
disable-model-invocation: true
---

Run `make deploy` and report the address it prints.
MD
cat >CLAUDE.md <<'MD'
# Services

Every service exposes `/healthz`. The deploy checks it before it moves traffic.
MD
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.com commit -q -m 'initial commit'
