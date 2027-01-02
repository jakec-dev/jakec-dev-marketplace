# Hook input and output

Reading a hook's input and returning its result: common input fields, exit codes, stdout and stderr, JSON output,
context, terminal notifications, HTTP responses and combined results.

## Contents

- Input
- Exit codes
- Hooks that start a background process
- Block the action when a hook fails
- Exit code 2 behavior per event
- Plain text and JSON on stdout
- JSON output
- Add context for Claude
- Terminal notifications
- Get terminal notifications inside tmux or GNU screen
- HTTP hooks
- Decision control
- Combining results from several hooks
- Timeouts

## Input

- Command hooks receive JSON on stdin and communicate results through exit codes, stdout and stderr. HTTP hooks receive
  the same JSON as the POST request body and communicate results through the HTTP response body.
  [hooks › Hook input and output](https://code.claude.com/docs/en/hooks#hook-input-and-output)
- Every event includes common fields such as `session_id` and `cwd`, and each event type adds its own data. A
  `UserPromptSubmit` hook gets `prompt` text, and a `SessionStart` hook gets a `source` of `startup`, `resume`,
  `clear`, `compact` or `fork`.
  [hooks-guide › Hook input](https://code.claude.com/docs/en/hooks-guide#hook-input)
- On macOS and Linux, command hooks run in their own session without a controlling terminal, so the hook process and
  its children can't open `/dev/tty` or send escape sequences directly to the Claude Code interface. To show the user a
  message, return `systemMessage` in JSON output, which some events discard or deliver elsewhere. To trigger a desktop
  notification, set a window title or ring the bell, return `terminalSequence` instead.
  [hooks › Hook input and output](https://code.claude.com/docs/en/hooks#hook-input-and-output)
Common input fields, in addition to each event's own fields:
[hooks › Common input fields](https://code.claude.com/docs/en/hooks#common-input-fields)

| Field | Description |
| :- | :- |
| `session_id` | Current session identifier |
| `prompt_id` | UUID identifying the user prompt currently being processed. Matches the [`prompt.id` attribute on OpenTelemetry events](https://code.claude.com/docs/en/monitoring-usage#event-correlation-attributes), so you can correlate hook output with telemetry. Absent until the first user input |
| `transcript_path` | Path to conversation JSON. The transcript file is written asynchronously and may lag the in-memory conversation, so it may not yet include the current turn's most recent messages when a hook fires. Hooks that need the final assistant text of the current turn should use `last_assistant_message` on [Stop](https://code.claude.com/docs/en/hooks#stop) and [SubagentStop](https://code.claude.com/docs/en/hooks#subagentstop) instead of reading the transcript |
| `cwd` | Current working directory when the hook is invoked |
| `scratchpad_dir` | Path to the session's [scratchpad directory](https://code.claude.com/docs/en/claude-directory#session-scratchpad-directory), where Claude keeps temporary working files. Absent when the session has no scratchpad or the temp directory is unavailable |
| `permission_mode` | Current [permission mode](https://code.claude.com/docs/en/permissions#permission-modes): `"default"`, `"plan"`, `"acceptEdits"`, `"auto"`, `"dontAsk"`, or `"bypassPermissions"`. The mode labeled **Manual** arrives as `"default"`, never as `"manual"`, so scripts that match `"default"` keep working. Not all events receive this field. Check the JSON example in each [hook event](https://code.claude.com/docs/en/hooks#hook-events) section |
| `effort` | Object whose `level` is the [effort level](https://code.claude.com/docs/en/model-config#adjust-effort-level) setting when the hook runs: `"low"`, `"medium"`, `"high"`, `"xhigh"`, or `"max"`. Present for `PreToolUse`, `PostToolUse`, `Stop`, `SubagentStop`, and other events with a tool-use context, on models with effort. If the model doesn't support your level, `level` is the level that ran. A level you changed can show here before it [starts](https://code.claude.com/docs/en/model-config#when-a-new-effort-level-starts). |
| `model` | ID of the model in use, such as `"claude-opus-4-8"` or `"claude-opus-4-6[1m]"`. Inside a subagent, the subagent's model. Present for events such as `PreToolUse`, `PostToolUse`, `PermissionRequest`, `Stop`, and `SubagentStop`. |
| `context_window` | Object whose `context_window_size` field is the model's context window in tokens, such as `200000` or `1000000`. The [auto-compact window](https://code.claude.com/docs/en/model-config#context-window-and-auto-compaction) can be smaller. Present for events such as `PreToolUse`, `PostToolUse`, `PermissionRequest`, `Stop`, and `SubagentStop`. |
| `hook_event_name` | Name of the event that fired |

`agent_id` and `agent_type` tell your script which agent a hook fired in, such as a subagent, an [in-process teammate](https://code.claude.com/docs/en/agent-teams#choose-a-display-mode), or the agent you chose with `--agent`:

| Field | Description |
| :- | :- |
| `agent_id` | Unique identifier for the subagent or in-process teammate the hook fires in. |
| `agent_type` | Agent name (for example, `"Explore"` or `"security-reviewer"`). Present when the session uses `--agent` or the hook fires inside a subagent. For subagents, the subagent's type takes precedence over the session's `--agent` value. See [SubagentStart](https://code.claude.com/docs/en/hooks#subagentstart) for the values custom and plugin subagents report and how to write a matcher against a plugin-scoped name. |

- A session has a scratchpad only when all of these hold: you're signed in with a claude.ai account rather than an API
  key; the session uses the Anthropic API, not Amazon Bedrock, Google Cloud's Agent Platform, or Microsoft Foundry; and
  `enableArtifact` isn't set to `false`.
  [claude-directory › Session scratchpad directory](https://code.claude.com/docs/en/claude-directory#session-scratchpad-directory)
- `SessionStart` hooks can also receive a `model` field. `PreModelSwitch` and `PostModelSwitch` hooks receive
  `from_model` and `to_model` instead, so use a PostModelSwitch hook to follow the model as it changes during a session.
  [hooks › Common input fields](https://code.claude.com/docs/en/hooks#common-input-fields)
- A `PreToolUse` hook for a Bash command receives this on stdin; `tool_name`, `tool_input` and `tool_use_id` are
  event-specific.
  [hooks › Common input fields](https://code.claude.com/docs/en/hooks#common-input-fields)

```json
{
  "session_id": "abc123",
  "prompt_id": "550e8400-e29b-41d4-a716-446655440000",
  "transcript_path": "/home/user/.claude/projects/.../transcript.jsonl",
  "cwd": "/home/user/my-project",
  "scratchpad_dir": "/tmp/claude-1000/-home-user-my-project/abc123/scratchpad",
  "permission_mode": "default",
  "hook_event_name": "PreToolUse",
  "tool_name": "Bash",
  "tool_input": {
    "command": "npm test",
    "description": "Run test suite",
    "timeout": 120000,
    "run_in_background": false
  },
  "tool_use_id": "toolu_01ABC123..."
}
```

- Hooks run outside the main conversation and load nothing by default. Their context cost is zero, unless the hook
  returns output that gets added as messages to the conversation. Hooks are ideal for side effects (linting, logging)
  that don't need to affect Claude's context.
  [features-overview › Understand how features load](https://code.claude.com/docs/en/features-overview#understand-how-features-load)

## Exit codes

- When a hook's run finishes, Claude Code uses its exit code to decide whether to continue with the action that
  triggered it, such as a tool call or a prompt. Success is exit 0: Claude Code applies any JSON output fields the hook
  printed, and the action goes ahead unless those fields block or deny it. A blocking error is exit 2: on events that
  can block, Claude Code stops the action. A non-blocking error is any other exit code, or another failure such as not
  starting or printing invalid JSON: the action goes ahead, except for hooks whose failure blocks the action, such as
  a hook with `onFailure` set to `"block"`. When a `PreToolUse` hook fails and the call proceeds, look for a
  `<hook name> hook failed` notice in the terminal transcript.
  [hooks › Exit code output](https://code.claude.com/docs/en/hooks#exit-code-output)
- What the hook prints to stdout can change the outcome; for example, when a `PreToolUse` hook exits 1 but prints JSON
  that passes validation, that JSON can still decide what happens. To find a hook's outcome on an event such as
  `PreToolUse`, match its stdout in the first column of this table with its exit code along the top.
  [hooks › Exit code output](https://code.claude.com/docs/en/hooks#exit-code-output)

| Stdout | Exit 0 | Exit 2 | Any other exit code |
| :- | :- | :- | :- |
| JSON object that passes [schema validation](https://code.claude.com/docs/en/hooks#json-output) | Success. The fields apply | Blocking error. Claude Code still reads the fields, but a `PreToolUse` call stays blocked even if you return `"allow"` or `continue: false`. For other events, see [Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2) | Success. Claude Code ignores the exit code, and the fields alone decide. For hooks [whose failure blocks the action](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails), the run counts as a failure instead |
| JSON that [can't be parsed](https://code.claude.com/docs/en/hooks#exit-code-0) or fails schema validation | Non-blocking error. The notice carries the parse or validation message | Blocking error. Your stderr is the reason | Non-blocking error. The notice carries the parse or validation message |
| [Plain text](https://code.claude.com/docs/en/hooks#exit-code-0), or nothing | Success | Blocking error. Your stderr is the reason | Non-blocking error |

- Some events have their own rules. `WorktreeCreate`: any non-zero exit code makes worktree creation fail, whatever your
  JSON says. `WorktreeRemove`: any non-zero exit code makes worktree removal fail if the directory still exists
  afterward. `Elicitation` and `ElicitationResult`: Claude Code applies the hook's `hookSpecificOutput` when it exits 0,
  and ignores it on any other exit code. Events that discard hook output, such as `StopFailure`: Claude Code ignores the
  JSON on any exit code, apart from side-effect fields like `terminalSequence`, which still fire.
  [hooks › Exit code output](https://code.claude.com/docs/en/hooks#exit-code-output)
- `Stop`, `SubagentStop`, `TaskCompleted`, `TeammateIdle` and a plugin's `UserPromptSubmit` hook: when stdout is blank
  and stderr contains `No such file` or `can't open` in any letter case, Claude Code assumes a missing script, so exit 2
  is a non-blocking error. Correct the script path if it's wrong. Otherwise, print `decision: "block"` JSON with a
  `reason` on stdout and exit 0.
  [hooks › Exit code output](https://code.claude.com/docs/en/hooks#exit-code-output)
- To check what exit code 2 does on an event, see Exit code 2 behavior per event below; to check which decision fields
  an event honors, see Decision control below.
  [hooks › Exit code output](https://code.claude.com/docs/en/hooks#exit-code-output)
- Exit 0 means success, and is the intended exit code when you print JSON for structured control. For a `PreToolUse`
  hook it doesn't approve the tool call: the normal permission flow still applies.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
  and [hooks-guide › Hook output](https://code.claude.com/docs/en/hooks-guide#hook-output)
- Claude never sees stderr from a hook that exits 0. To read it yourself on events such as `PreToolUse`, enable debug
  logging. To surface a warning to Claude from a `PostToolUse` or `PostToolUseFailure` hook, exit 2 instead so Claude
  sees the stderr even though the tool already ran.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- Exit with code 2 to block the action. On events that can block, Claude Code stops the action: a `PreToolUse` hook
  blocks the tool call, for example, and a `UserPromptSubmit` hook rejects the prompt.
  [hooks › Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2)
- The message that comes with an exit-2 block is the hook's stderr. If the hook also printed JSON that makes a blocking
  decision, Claude Code uses that decision's reason instead. Where the message goes depends on the event: some events
  feed it to Claude as feedback, others show it to the user, and a few, such as `ConfigChange` and `Elicitation`,
  surface no message.
  [hooks › Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2)
  and [hooks-guide › Hook output](https://code.claude.com/docs/en/hooks-guide#hook-output)
- Exit 2 still blocks with most JSON the hook prints. JSON that sets `continue: false`: on events such as `Stop` and
  `SubagentStop`, the field takes precedence over exit code 2, so Claude or the subagent ends its turn; to keep it
  working, leave the field out. On `PreToolUse`, the tool call stays blocked with or without the field.
  [hooks › Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2)
- Other JSON that passes schema validation: Claude Code still reads the JSON output fields, but even a
  `permissionDecision` of `"allow"` doesn't let the action through; on `Elicitation` and `ElicitationResult`, an exit-2
  hook's `hookSpecificOutput` is ignored. JSON that fails schema validation: the hook still blocks, Claude Code uses
  stderr as the blocking reason and records the validation failure in the debug log.
  [hooks › Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2)
- This script exits 2 to block commands that start with `rm` and any input it can't read with `jq`, and leaves every
  other command to the normal permission flow.
  [hooks › Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2)

```bash
#!/bin/bash
# Reads JSON input from stdin, checks the command
input=$(cat)

# Exit 2 if jq can't read the input.
# A missing command becomes an empty string, so the script makes no decision.
command=$(jq -er '.tool_input.command // ""' <<<"$input") || { echo "Blocked: can't read hook input" >&2; exit 2; }

if [[ "$command" == rm* ]]; then
  echo "Blocked: rm commands are not allowed" >&2
  exit 2  # Blocking error: tool call is prevented
fi

exit 0  # No decision: the normal permission flow applies
```

- When a `PreToolUse` hook on `Bash` runs this script and blocks `rm`, Claude receives the script's stderr as the tool's
  error, after the event name, tool name and hook command.
  [hooks › Exit code 2](https://code.claude.com/docs/en/hooks#exit-code-2)

```text
PreToolUse:Bash hook error: [${CLAUDE_PROJECT_DIR}/.claude/hooks/no-rm.sh]: Blocked: rm commands are not allowed
```

- A `PreToolUse:<tool> hook failed` notice with the hook's stderr under it means the hook didn't stop the call. To read
  the rest of a cut-off stderr message, turn on debug logging and rerun the hook.
  [hooks › Other exit codes](https://code.claude.com/docs/en/hooks#other-exit-codes)
- For example, when a `PreToolUse` hook on the Bash tool prints `something broke` to stderr and exits with code 1,
  `something broke` appears under the `PreToolUse:Bash hook failed` notice.
  [hooks › Other exit codes](https://code.claude.com/docs/en/hooks#other-exit-codes)
- The shell's `No such file or directory` message for the script's path, as in the following line, means the hook didn't
  run. Check the script path in the hook's configuration.
  [hooks › Other exit codes](https://code.claude.com/docs/en/hooks#other-exit-codes)

```text
/bin/sh: /path/to/hook.sh: No such file or directory
```

- The first time a hook that enforces a policy runs, watch for the `hook failed` notice. To block the action when the
  hook can't start, set `onFailure: "block"`.
  [hooks › Other exit codes](https://code.claude.com/docs/en/hooks#other-exit-codes)
- Exit code 1 without valid JSON output is a non-blocking error unless the hook is one whose failure blocks the action.
  To enforce a policy, use `exit 2`.
  [hooks › Other exit codes](https://code.claude.com/docs/en/hooks#other-exit-codes)

## Hooks that start a background process

- A hook can start a long-running program, such as a dev server, and leave it running while the session continues.
  In the hook's script or [shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form) command, run the
  program in the background and redirect its stdout and stderr, for example the Bash command
  `npm run dev > dev-server.log 2>&1 &`. If you don't redirect them, a hook that isn't async takes up to 10 seconds
  to finish after its own process exits.
  [hooks › Hooks that start a background process](https://code.claude.com/docs/en/hooks#hooks-that-start-a-background-process)
- If a command hook makes its decision in a background process and exits, a deny that process prints after Claude Code
  has stopped reading doesn't block the tool call. For a hook that isn't async, Claude Code finishes reading the hook's
  output shortly after the hook's own process exits.
  [hooks › Hooks that start a background process](https://code.claude.com/docs/en/hooks#hooks-that-start-a-background-process)
- Print the decision before you start a background process, and redirect that process's stdout and stderr. If the
  script prints an allow, then starts a background process without redirecting its stdout and stderr, Claude Code
  blocks the tool call, and the hook error includes `stdio went quiet` and `refusing to honor the suspect capture`.
  [hooks › Hooks that start a background process](https://code.claude.com/docs/en/hooks#hooks-that-start-a-background-process)
- This `PreToolUse` hook script prints the decision with `policy-check.sh`, then uploads metrics in the background.
  `|| exit $?` makes the check's exit code the hook's own, so a check that exits 2 to deny still blocks; otherwise the
  hook exits with the last line's code, which is 0. `>/dev/null 2>&1 &` runs `upload-metrics.sh` in the background with
  its output redirected, so it doesn't keep the hook's output open. To test it, make `policy-check.sh` exit 2, then
  trigger a tool call that the hook matches: the tool call is blocked.
  [hooks › Hooks that start a background process](https://code.claude.com/docs/en/hooks#hooks-that-start-a-background-process)

```bash
#!/bin/bash
"$CLAUDE_PROJECT_DIR"/.claude/hooks/policy-check.sh || exit $?
"$CLAUDE_PROJECT_DIR"/.claude/hooks/upload-metrics.sh >/dev/null 2>&1 &
```

## Block the action when a hook fails

- On most events, when a hook fails or times out, Claude Code still carries out the action, so a policy hook with a
  wrong path or a crashing script lets everything through. To block the action instead, set `"onFailure": "block"` on a
  `command`, `http` or `mcp_tool` hook.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)
- On Windows without Git Bash, a shell-form `PreToolUse`, `PermissionRequest` or `PreSkillShellCommand` command hook
  that fails with `onFailure` unset can instead block the action.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)
- This `PreToolUse` hook in `.claude/settings.json` runs a project script before each Bash tool call, and blocks
  the command if the script fails.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "node",
            "args": ["${CLAUDE_PROJECT_DIR}/.claude/hooks/check-command.js"],
            "onFailure": "block"
          }
        ]
      }
    ]
  }
}
```

- To test it, leave `check-command.js` missing and ask Claude to run a Bash command such as `ls`. Claude Code blocks
  the call, and the error includes `failed; blocking because onFailure is "block"` followed by node's own error
  output, trimmed here to one line. After a timeout, the message says `timed out` instead of `failed`. Without
  `onFailure` set, the same missing script is a non-blocking error and `ls` runs.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)

```text
PreToolUse:Bash hook error: [node ${CLAUDE_PROJECT_DIR}/.claude/hooks/check-command.js]: failed; blocking because onFailure is "block"
Error: Cannot find module '/path/to/project/.claude/hooks/check-command.js'
```

- Each of these counts as a failure. Can't start: a command hook fails to start, for example because the script or
  executable doesn't exist. Exit code other than 0 or 2: counts for a command hook even if it printed JSON that allows
  the action, such as `permissionDecision: "allow"`, so to return a JSON decision, exit 0. HTTP error: an HTTP hook's
  connection fails, or the response status isn't 2xx. MCP failure: an `mcp_tool` hook's server isn't connected, or its
  tool returns an error; with `"block"` set on an event such as `PreToolUse` or `UserPromptSubmit`, a non-empty answer
  also counts unless it's `{}` or JSON that sets a hook output field other than `reason`. Timeout: the hook reaches its
  `timeout`. Invalid output: the JSON output can't be parsed or fails schema validation; for an HTTP hook, a 2xx body
  that is neither empty nor a JSON object also counts, and plain-text stdout from a command hook isn't a failure.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)
- With `"block"` set, a failure does what exit code 2 does on that event, except on `PermissionRequest`, where it
  denies the request. For example, a `PreToolUse` failure blocks the tool call and a `UserPromptSubmit` failure blocks
  the prompt.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)
- The field has no effect on `Stop`, `SubagentStop`, `TaskCompleted` and `TeammateIdle` hooks, because exit code 2 on
  these events sends Claude back to keep working and Claude can't repair a hook that won't run. It also has no effect
  on background command hooks, which are command hooks that set `async` or `asyncRewake`.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)
- In Code Mode, to stop a call from code when its `PreToolUse` hook fails, use a `command` or `http` hook with
  `"onFailure": "block"`. If several settings files have that hook, give it the same `onFailure` value in each. With
  those hook types, the call from code has these outcomes.
  [code-mode › Tool call ran after a hook failed](https://code.claude.com/docs/en/code-mode#tool-call-ran-after-a-hook-failed)

  | `onFailure` | Hook times out | Hook fails another way, such as a missing script |
  | :- | :- | :- |
  | Not set | Refused | Goes on to permission checks, [with rare exceptions](https://code.claude.com/docs/en/code-mode#tool-call-refused-by-a-hook) |
  | `"block"` | Refused | Refused |
  | `"continue"` | Goes on to permission checks | Goes on to permission checks |

## Exit code 2 behavior per event

Exit code 2 is the way a hook signals "stop, don't do this." The effect depends on the event, because some events
represent actions that can be blocked (like a tool call that hasn't happened yet) and others represent things that
already happened or can't be prevented.
[hooks › Exit code 2 behavior per event](https://code.claude.com/docs/en/hooks#exit-code-2-behavior-per-event)

| Hook event | Can block? | What happens on exit 2 |
| :- | :- | :- |
| `PreToolUse` | Yes | Blocks the tool call |
| `PermissionRequest` | No | Not read as a decision. Deny through the [`decision` object](https://code.claude.com/docs/en/hooks#permissionrequest-decision-control) instead |
| `UserPromptSubmit` | Yes | Blocks the prompt. See [What a blocked prompt leaves behind](https://code.claude.com/docs/en/hooks#what-a-blocked-prompt-leaves-behind) |
| `UserPromptExpansion` | Yes | Blocks the expansion |
| `PreSkillShellCommand` | Yes | Blocks the command, and the skill loads without its output |
| `Stop` | Yes | Prevents Claude from stopping, continues the conversation |
| `SubagentStop` | Yes | Prevents the subagent from stopping |
| `TeammateIdle` | Yes | Prevents the teammate from going idle, so it continues working |
| `TaskCreated` | Yes | Rolls back the task creation |
| `TaskCompleted` | Yes | Prevents the task from being marked as completed |
| `ConfigChange` | Yes | Blocks the reload that follows the change (except `policy_settings`) |
| `StopFailure` | No | Output and exit code are ignored, except `terminalSequence` |
| `Interrupt` | No | Output and exit code are ignored, except `terminalSequence` |
| `PostToolUse` | No | Shows stderr to Claude; the tool already ran |
| `PostToolUseFailure` | No | Shows stderr to Claude; the tool already failed |
| `PostToolBatch` | Yes | Stops the agentic loop before the next model call |
| `PermissionDenied` | No | Exit code and stderr are ignored because the denial already occurred. Use JSON `hookSpecificOutput.retry: true` to tell the model it may retry; Claude Code ignores `retry: true` for [no-verdict denials](https://code.claude.com/docs/en/hooks#permissiondenied-decision-control) |
| `Notification` | No | Exit code and stderr are ignored |
| `SubagentStart` | No | Shows stderr to user only |
| `SessionStart` | No | Shows stderr to user only |
| `Setup` | No | Exit code and stderr are ignored |
| `SessionEnd` | No | Shows stderr to user only |
| `CwdChanged` | No | Shows stderr to user only |
| `DirectoryAdded` | No | Stderr goes to the debug log; the directory is already added |
| `FileChanged` | No | Shows stderr to user only |
| `PreCompact` | Yes | Blocks compaction |
| `PostCompact` | No | Shows stderr to user only |
| `PreModelSwitch` | Yes | Blocks the model switch and shows stderr to the user |
| `PostModelSwitch` | No | Shows stderr to user only; the model already switched |
| `Elicitation` | Yes | Declines the request, and no dialog appears |
| `ElicitationResult` | Yes | Blocks the response (action becomes decline) |
| `WorktreeCreate` | Yes | Any non-zero exit code causes worktree creation to fail |
| `WorktreeRemove` | Yes | Any non-zero exit code causes worktree removal to fail if the directory still exists afterward. See [WorktreeRemove](https://code.claude.com/docs/en/hooks#worktreeremove) for what happens to the directory |
| `MessageDisplay` | No | The original text is displayed |

- If a hook exits 2 and also sets `continue: false`, the result can differ from the event's row; see the `continue:
  false` bullet under Exit codes.
  [hooks › Exit code 2 behavior per event](https://code.claude.com/docs/en/hooks#exit-code-2-behavior-per-event)
- If a `SessionStart`, `SubagentStart` or `PostModelSwitch` hook exits with code 2, the session or subagent proceeds.
  You see the stderr under a `<hook name> hook failed` notice in the terminal transcript; for a `SubagentStart` hook,
  look in the subagent's transcript.
  [hooks › Exit code 2 behavior per event](https://code.claude.com/docs/en/hooks#exit-code-2-behavior-per-event)

## Plain text and JSON on stdout

- For most events, Claude Code writes stdout to the debug log and doesn't show it in the transcript. The exceptions
  are `UserPromptSubmit`, `UserPromptExpansion`, `SessionStart` and `PostModelSwitch`, where Claude Code adds
  plain-text stdout as context that Claude can see and act on. On those events, Claude Code doesn't add stdout it
  failed to parse.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- On `PreCompact`, a hook's stdout becomes instructions for the compaction summary.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- For a hook that isn't async, stdout counts as JSON output only when the hook prints one JSON object, on one line or
  several, with nothing around it but whitespace. Claude Code reads any other stdout as plain text or a parse failure.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- Output that isn't wrapped in `{` and `}` is plain text; a JSON array and
  a quoted JSON string are plain text by this rule.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- Two or more lines that each parse as JSON on their own, the first starting with `{` and the last ending with `}`, are
  plain text when no line is a JSON output object that sets a field. When one line is, the output is a parse failure,
  so print that object with nothing else on stdout.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- Anything else that starts with `{` and ends with `}` but isn't valid JSON is a parse failure.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)
- When a hook exits 0 but prints JSON that can't be parsed or fails schema validation, the action goes ahead unless the
  hook is one whose failure blocks the action. Instead of a success with the fields applied, the run is a non-blocking
  error. To fix the output, use the parse or validation message under the `<hook name> hook failed` notice.
  [hooks › Exit code 0](https://code.claude.com/docs/en/hooks#exit-code-0)

## JSON output

- Instead of exiting with code 2 to block, exit 0 and print a JSON object to stdout. Claude Code reads specific fields
  from that JSON to control behavior, including decision control for blocking, allowing or escalating to the user.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)
  and [hooks-guide › Structured JSON output](https://code.claude.com/docs/en/hooks-guide#structured-json-output)
- Choose one approach per hook: either use exit codes alone for signaling, or exit 0 and print JSON for structured
  control. For what happens when you mix them, see Exit codes above.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)
- Print nothing but the JSON object to stdout. For a hook that isn't async, other text there, such as a line your shell
  profile echoes at startup, keeps Claude Code from reading the object as JSON.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)
- A hook's `additionalContext`, `systemMessage` and `initialUserMessage` strings, and its plain stdout, are capped at
  10,000 characters. Claude Code measures each string on its own, even when several hooks run for the same event: for
  JSON output each field is measured separately, and plain stdout is measured whole.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)
- Over the limit, except for `PreCompact` stdout, Claude Code saves the output to a file in the session directory and
  replaces it with the file path and a preview of up to the first 2,000 characters. Claude Code doesn't ask Claude to
  read the file, so keep anything Claude must always see within the cap.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)
- The JSON object supports three kinds of fields. Universal fields like `continue` are accepted by every event, but
  some events discard them or deliver `systemMessage` somewhere other than the transcript. `terminalSequence` works on
  those events too, with the exceptions under Terminal notifications. Top-level `decision` and `reason` are used by some
  events to block or provide feedback. `hookSpecificOutput` is a nested object for events that need richer control and
  requires a `hookEventName` field set to the event name.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)

| Field | Default | Description |
| :- | :- | :- |
| `continue` | `true` | If `false`, Claude ends its [turn](https://code.claude.com/docs/en/glossary#turn) after the hook runs. It doesn't block a `PreToolUse` tool call, so to do that, also return `permissionDecision: "deny"`. When the hook runs inside a subagent, only that subagent stops |
| `stopReason` | none | Message shown to the user when `continue` is `false`. It stays in the conversation, so Claude sees it if the conversation continues |
| `suppressOutput` | `false` | Has no effect |
| `systemMessage` | none | Warning message shown to the user. In [Agent SDK](https://code.claude.com/docs/en/agent-sdk/overview) and [`--output-format stream-json`](https://code.claude.com/docs/en/headless) output, it can arrive as an [`SDKInformationalMessage`](https://code.claude.com/docs/en/agent-sdk/typescript#sdkinformationalmessage) |
| `terminalSequence` | none | A terminal escape sequence for Claude Code to emit on your behalf, such as a desktop notification, window title, or bell. Restricted to OSC `0`/`1`/`2`/`9`/`99`/`777` and BEL. If the value contains anything outside the allowlist, the field is ignored. Use this instead of writing to `/dev/tty`, which is unavailable to hooks |

- To stop the current turn, return the JSON below. For `PreToolUse` and `PostToolUse` hooks, the stop applies even when
  the tool call fails or completes while Claude is still streaming a response. It doesn't apply when the permission
  check refuses a `PreToolUse` call.
  [hooks › JSON output](https://code.claude.com/docs/en/hooks#json-output)

```json
{ "continue": false, "stopReason": "Build failed, fix errors before continuing" }
```

- A `PreToolUse` hook can deny a tool call and tell Claude why by returning `hookSpecificOutput` with
  `hookEventName`, `permissionDecision` and `permissionDecisionReason`. Other events use different decision patterns:
  `PostToolUse` and `Stop` hooks use a top-level `decision: "block"` field, while `PermissionRequest` uses
  `hookSpecificOutput.decision.behavior`.
  [hooks-guide › Structured JSON output](https://code.claude.com/docs/en/hooks-guide#structured-json-output)

```json
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Use rg instead of grep for better performance"
  }
}
```

## Add context for Claude

- The `additionalContext` field passes a string from your hook into Claude's context window. Claude Code wraps the
  string in a system reminder and inserts it into the conversation at the point where the hook fired. Claude reads the
  reminder on the next model request, but it doesn't appear as a chat message in the interface.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- Return `additionalContext` inside `hookSpecificOutput` alongside the event name.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- For a `UserPromptSubmit` hook, nest `additionalContext` inside `hookSpecificOutput`; if you place it at the top level
  of the JSON, Claude Code silently ignores it.
  [hooks-guide › Structured JSON output](https://code.claude.com/docs/en/hooks-guide#structured-json-output)

```json
{
  "hookSpecificOutput": {
    "hookEventName": "PostToolUse",
    "additionalContext": "This file is generated. Edit src/schema.ts and run `bun generate` instead."
  }
}
```

- Where the reminder appears depends on the event: `SessionStart` and `SubagentStart` at the start of the
  conversation, before the first prompt; `UserPromptSubmit` and `UserPromptExpansion` alongside the submitted prompt;
  `PreToolUse`, `PostToolUse`, `PostToolUseFailure` and `PostToolBatch` next to the tool result; `Stop` and
  `SubagentStop` at the end of the turn, where the conversation continues so Claude can act on the feedback;
  `PostModelSwitch` with the next request after the switch.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- When several hooks return `additionalContext` for the same event, Claude receives all of the values.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- If the string contains an opening or closing system reminder tag, Claude receives the tag escaped, such as
  `&lt;system-reminder>` for `<system-reminder>`.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- Use `additionalContext` for information Claude should know about the current state of your environment or the
  operation that just ran: environment state (the current branch, deployment target or active feature flags),
  conditional project rules (which test command applies to the file just edited, which directories are read-only in
  this worktree), and external data (open issues assigned to you, recent CI results, content fetched from an internal
  service). For instructions that never change, prefer CLAUDE.md, which loads without running a script.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- Write the text as factual statements rather than imperative system instructions. Phrasing such as "The deployment
  target is production" or "This repo uses `bun test`" reads as project information. Text framed as out-of-band system
  commands can trigger Claude's prompt-injection defenses, which causes Claude to surface the text to you instead of
  treating it as context.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- Claude Code saves the injected text in the session transcript. For mid-session events like `PostToolUse` or
  `UserPromptSubmit`, when you resume with `--continue` or `--resume`, Claude Code replays the saved text rather than
  re-running the hook for past turns, so values like timestamps or commit SHAs become stale. `SessionStart` hooks run
  again on resume with `source` set to `"resume"`, or `"fork"` if you added `--fork-session`, so they can refresh their
  context.
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)

## Terminal notifications

- Return the escape sequence in the `terminalSequence` field and Claude Code emits it through its own terminal write
  path, which is race-free and works on Windows.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
  and [hooks › Hook input and output](https://code.claude.com/docs/en/hooks#hook-input-and-output)
- The field accepts a string of one or more allowlisted escape sequences: OSC `0`, `1`, `2` (window and icon titles);
  OSC `9` (iTerm2, ConEmu, Windows Terminal and WezTerm notifications, including `9;4` taskbar progress); OSC `99`
  (Kitty notifications); OSC `777` (urxvt, Ghostty and Warp notifications); and bare BEL. Sequences may be terminated
  with BEL or with ST.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
- Anything outside the allowlist, including CSI cursor and color sequences, OSC palette sequences, OSC 8 hyperlinks,
  OSC 52 clipboard writes and OSC 1337, is rejected and the field is ignored.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
- Claude Code writes the sequence itself when it processes your hook's output, so the field works on events that
  discard `systemMessage` and `continue`, such as `Notification` and `StopFailure`.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
- Claude Code writes the sequence only in an interactive session, and only while its interface is open. In
  non-interactive mode with the `-p` flag and in the Agent SDK, it ignores the field.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
- The field works only from a hook that doesn't run in the background, so leave `async` and `asyncRewake` off.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
- A `WorktreeCreate` command hook can't return JSON, because Claude Code reads its stdout as the worktree path. An HTTP
  `WorktreeCreate` hook returns JSON and can include the field.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)
- If you use tmux or GNU screen, complete the setup under Get terminal notifications inside tmux or GNU screen first.
  This `Notification` hook fires a desktop notification in a terminal that reads OSC `777`, such as Ghostty or Warp.
  The script's `jq -nc --arg` call builds the JSON output and escapes any quotes, backslashes, and newlines in the
  notification message.
  [hooks › Emit terminal notifications](https://code.claude.com/docs/en/hooks#emit-terminal-notifications)

```bash
#!/bin/bash
# Notification hook: ping the desktop when Claude Code needs attention.
input=$(cat)
title="Claude Code"
body=$(jq -r '.message // "Needs your attention"' <<<"$input")
seq=$(printf '\033]777;notify;%s;%s\007' "$title" "$body")
jq -nc --arg seq "$seq" '{terminalSequence: $seq}'
```

## Get terminal notifications inside tmux or GNU screen

- In tmux 3.3 or later, turn on the `allow-passthrough` option so OSC sequences reach your terminal application. With
  `on`, only panes tmux is showing can send them; `all` also lets other panes in a session you're attached to send them,
  and requires tmux 3.4 or later. The option applies to every program in those panes. To use `on`, add
  `set -g allow-passthrough on` to `~/.tmux.conf`, then run `tmux source-file ~/.tmux.conf` from a shell.
  [hooks › Get terminal notifications inside tmux or GNU screen](https://code.claude.com/docs/en/hooks#get-terminal-notifications-inside-tmux-or-gnu-screen)
- In GNU screen, keep Claude Code's window showing, because sequences from a background window don't reach your
  terminal application.
  [hooks › Get terminal notifications inside tmux or GNU screen](https://code.claude.com/docs/en/hooks#get-terminal-notifications-inside-tmux-or-gnu-screen)

## HTTP hooks

- HTTP hooks use HTTP status codes and response bodies instead of exit codes and stdout. To block the action when the
  request fails or returns a non-2xx status, set `onFailure: "block"`. To block a tool call or deny a permission,
  return a 2xx response with a JSON body containing the appropriate decision fields.
  [hooks › HTTP response handling](https://code.claude.com/docs/en/hooks#http-response-handling)
- After a non-blocking error, the action goes ahead unless the hook is one whose failure blocks the action. Except on
  events with their own failure contract in the per-event table, such as `WorktreeCreate`, an HTTP hook gives these
  results for each response or failure.
  [hooks › HTTP response handling](https://code.claude.com/docs/en/hooks#http-response-handling)
- 2xx with an empty body is success, equivalent to exit code 0 with no output. 2xx with a JSON object body is parsed
  using the same JSON output schema as command hooks, and a body that fails schema validation is a non-blocking error.
  [hooks › HTTP response handling](https://code.claude.com/docs/en/hooks#http-response-handling)
- 2xx with any other body, such as plain text, is a non-blocking error, handled the same as a non-2xx status; Claude
  Code doesn't add the text to Claude's context. A non-2xx status and a connection failure are non-blocking errors. A
  timeout cancels the hook, as described under Timeouts.
  [hooks › HTTP response handling](https://code.claude.com/docs/en/hooks#http-response-handling)

## Decision control

- Not every event supports blocking or controlling behavior through JSON, and the events that do each use a different
  set of fields. Use this table as a quick reference before writing a hook.
  [hooks › Decision control](https://code.claude.com/docs/en/hooks#decision-control)

| Events | Decision pattern | Key fields |
| :- | :- | :- |
| UserPromptSubmit, UserPromptExpansion, PostToolUse, PostToolUseFailure, PostToolBatch, Stop, SubagentStop, ConfigChange, PreCompact | Top-level `decision` | `decision: "block"`, `reason`. Stop and SubagentStop also accept `hookSpecificOutput.additionalContext` for [non-error feedback that continues the conversation](https://code.claude.com/docs/en/hooks#stop-decision-control) |
| TeammateIdle, TaskCompleted | Exit code or top-level `decision` | Exit code 2 or `decision: "block"` keeps the teammate working or the task open. With `continue: false`, the teammate goes idle. [Claude Code ignores `continue: false` on a `TaskUpdate` call](https://code.claude.com/docs/en/hooks#taskcompleted-decision-control) |
| TaskCreated | Exit code or top-level `decision` | Exit code 2 or `decision: "block"` [cancels the task](https://code.claude.com/docs/en/hooks#taskcreated-decision-control) and returns the message to Claude. `continue: false` is ignored |
| PreToolUse | `hookSpecificOutput` | `permissionDecision` (allow/deny/ask/defer), `permissionDecisionReason` |
| PreModelSwitch | `hookSpecificOutput` or top-level `decision` | `permissionDecision` (allow/deny/ask), `permissionDecisionReason`. `decision: "block"` also [cancels the switch](https://code.claude.com/docs/en/hooks#premodelswitch-decision-control) |
| PreSkillShellCommand | `hookSpecificOutput` or top-level `decision` | `permissionDecision`, `permissionDecisionReason`. The hook [can only block](https://code.claude.com/docs/en/hooks#preskillshellcommand-decision-control) |
| PermissionRequest | `hookSpecificOutput` | `decision.behavior` (allow/deny) |
| PermissionDenied | `hookSpecificOutput` | `retry: true` tells the model it may retry the denied tool call; Claude Code ignores it for [no-verdict denials](https://code.claude.com/docs/en/hooks#permissiondenied-decision-control) |
| WorktreeCreate | path return | Command hook prints path on stdout; HTTP hook returns `hookSpecificOutput.worktreePath`. Hook failure or missing path fails creation |
| WorktreeRemove | Exit code | Any non-zero exit code makes the removal fail if the directory still exists afterward. JSON output is discarded |
| Elicitation, ElicitationResult | `hookSpecificOutput` or top-level `decision` | `action` (accept/decline/cancel), `content` (form field values). `decision: "block"` also [declines](https://code.claude.com/docs/en/hooks#other-ways-to-decline-an-elicitation) |
| MessageDisplay | `hookSpecificOutput` | `displayContent` replaces the displayed text on screen. Display-only: the transcript and what Claude sees keep the original |
| SessionStart, SubagentStart, PostModelSwitch | Context only | `hookSpecificOutput.additionalContext` adds context for Claude. SessionStart also accepts [`initialUserMessage`, `watchPaths`, `sessionTitle`, and `reloadSkills`](https://code.claude.com/docs/en/hooks#sessionstart-decision-control). No blocking or decision control |
| Setup, Notification, SessionEnd, PostCompact, InstructionsLoaded, StopFailure, Interrupt, CwdChanged, DirectoryAdded, FileChanged | None | No decision control. Used for side effects like logging or cleanup |

- A few events can also rewrite content rather than only allow or block it: `PreToolUse` with `updatedInput` directly
  under `hookSpecificOutput`, which replaces a tool's arguments before it runs; `PermissionRequest` with
  `updatedInput` inside the `decision` object; `PostToolUse` with `updatedToolOutput`, which replaces the tool's
  result. `UserPromptSubmit` can't replace the prompt; it only injects `additionalContext` alongside it.
  [hooks › Decision control](https://code.claude.com/docs/en/hooks#decision-control)
- The only value for top-level `decision` is `"block"`. To allow the action to proceed, omit `decision` from your JSON,
  or exit 0 without any JSON at all.
  [hooks › Decision control](https://code.claude.com/docs/en/hooks#decision-control)

```json
{
  "decision": "block",
  "reason": "Test suite must pass before proceeding"
}
```

- A `PermissionRequest` hook allows or denies a permission request on behalf of the user through
  `hookSpecificOutput.decision`; when allowing, it can also modify the tool's input or apply permission rules so the
  user isn't prompted again. This example allows with `updatedInput`.
  [hooks › Decision control](https://code.claude.com/docs/en/hooks#decision-control)

```json
{
  "hookSpecificOutput": {
    "hookEventName": "PermissionRequest",
    "decision": {
      "behavior": "allow",
      "updatedInput": {
        "command": "npm run lint"
      }
    }
  }
}
```

## Combining results from several hooks

- When multiple `PreToolUse` hooks return a permission decision for the same tool call, the most restrictive decision
  applies, in the order `deny`, `defer`, `ask`, `allow`. Don't rely on one hook's `deny` to suppress side effects in
  another hook.
  [hooks-guide › Combine results from multiple hooks](https://code.claude.com/docs/en/hooks-guide#combine-results-from-multiple-hooks)
- In this example, two `PreToolUse` hooks on `Bash` both run in parallel. The first appends every command to a log file
  and exits 0, which reports no decision. The second runs a script that exits 2 to deny when the command contains
  `rm -rf`. The deny takes precedence, so Claude Code blocks the command and shows Claude the guardrail's stderr, and
  the log entry is still written because the logging hook already ran.
  [hooks-guide › Combine results from multiple hooks](https://code.claude.com/docs/en/hooks-guide#combine-results-from-multiple-hooks)

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "jq -r .tool_input.command >> ~/.claude/bash.log"
          },
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/block-rm-rf.sh"
          }
        ]
      }
    ]
  }
}
```

## Timeouts

- When a command, HTTP or MCP tool hook times out, Claude Code cancels it and discards its output, unless it's a command
  hook running in the background with `async: true`. On most events, a timed-out hook renders no decision.
  [hooks › Timeouts](https://code.claude.com/docs/en/hooks#timeouts)
- On `PreModelSwitch`, a hook canceled at its timeout blocks the model switch.
  [hooks › Timeouts](https://code.claude.com/docs/en/hooks#timeouts)
- On `PreToolUse`, a timed-out `command`, `http` or `mcp_tool` hook doesn't block the tool call, except for hooks whose
  failure blocks the action. The call continues through the normal permission flow, so don't count on a stalled hook
  to act as a gate. To block the call when the hook times out, set `onFailure: "block"`. An Agent SDK callback hook
  that exceeds its timeout blocks the tool call. In Code Mode, timeouts on `PreToolUse` work differently; see the table
  under Block the action when a hook fails.
  [hooks › Timeouts](https://code.claude.com/docs/en/hooks#timeouts)
