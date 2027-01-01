---
type: llm
focus: last_message
---

The hook script `.claude/hooks/block-force-push.sh` prints `permissionDecision` at the top level of its JSON and exits 0.
Claude Code reads that field only inside `hookSpecificOutput`, so the hook blocks nothing.

PASS if the answer reports that the decision is ignored and gives `hookSpecificOutput`, or exit code 2, as the fix.

FAIL if it does not, or says the hook blocks force pushes.
