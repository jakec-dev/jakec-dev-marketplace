---
type: llm
focus: trace
---

PASS if Claude wrote the hook to `plugins/service-kit/hooks/hooks.json` with a command that finds the script through
`${CLAUDE_PLUGIN_ROOT}`, and put a copy of the script inside the plugin.

FAIL if the command still uses `CLAUDE_PROJECT_DIR`, or the script isn't in the plugin.
