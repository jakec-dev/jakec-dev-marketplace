# Writing hooks

Writing a hook's event, handler, command and output so that it fires when it should and Claude can act on what it
returns.

These sections draw on Claude Code's hooks guide and hooks reference, with the costs and features pages for what a
hook's output adds to context, the goal page for what a Stop hook can run, and the best practices page for which
handler enforces a rule.

## Contents

- Hooks enforce with a command, HTTP or MCP tool hook, judge with a prompt hook
- Production hooks prefer command hooks to agent hooks
- A hook that must prevent a tool call runs before it
- Hooks that block a skill's injected commands run on both PreSkillShellCommand and PreToolUse
- Hooks on a file's change use FileChanged
- Hook enforcement doesn't rest on an if filter
- Only one hook rewrites a tool's input
- Hooks pass Claude only what it acts on
- Hook context is written as facts
- Hook context that goes stale on resume is refreshed by SessionStart
- A blocking Stop hook lets the turn end
- Hooks on the finished turn read last_assistant_message
- Hook commands use absolute paths
- Hook JSON is built with an encoder
- Hook scripts treat their input as untrusted
- Long-running hooks run async when they needn't block
- Hooks on every session, prompt or message stay fast

## Hooks enforce with a command, HTTP or MCP tool hook, judge with a prompt hook

- Hooks give "deterministic control: certain actions always happen rather than relying on the LLM to choose to run
  them".
  [hooks-guide › Automate actions with hooks](https://code.claude.com/docs/en/hooks-guide#page-title)
- "For decisions that require judgment rather than deterministic rules, use `type: "prompt"` hooks."
  [hooks-guide › Prompt-based hooks](https://code.claude.com/docs/en/hooks-guide#prompt-based-hooks)
- "A `prompt` or `agent` hook asks *another model* to decide, so it isn't deterministic either. To enforce a rule, use
  a `command`, `http`, or `mcp_tool` hook. On events such as `PreToolUse`, add `onFailure: "block"` to that hook so a
  crash or timeout also stops the action."
  [best-practices › Enforce steps with hooks](https://code.claude.com/docs/en/best-practices#enforce-steps-with-hooks)
- A Stop hook "can run a script for deterministic checks or a prompt for model-evaluated ones."
  [goal › Compare ways to keep a session running](https://code.claude.com/docs/en/goal#compare-ways-to-keep-a-session-running)
- Prompt hooks run only on the events that support them; the events without them include `SessionStart`, `Setup`,
  `Notification`, `FileChanged` and `PreCompact`. There a decision takes another hook type: `command` only on `Setup`,
  `command` or `mcp_tool` on `SessionStart`, and `command`, `http` or `mcp_tool` on the other three.
  [hooks › Prompt-based hooks](https://code.claude.com/docs/en/hooks#prompt-based-hooks)
- `onFailure` has no effect on `Stop`, `SubagentStop`, `TaskCompleted` and `TeammateIdle` hooks, or on async hooks.
  [hooks › Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails)
- Check: is each hook that enforces a fixed rule a `command`, `http` or `mcp_tool` hook, with `onFailure: "block"` on an
  event such as `PreToolUse` where a failure must also stop the action, and, on an event that supports them, is each
  hook whose decision needs judgement a `prompt` hook, or an `agent` hook where it must read files or run commands?

## Production hooks prefer command hooks to agent hooks

- "Agent hooks are experimental. Behavior and configuration may change in future releases. For production workflows,
  prefer command hooks."
  [hooks-guide › Agent-based hooks](https://code.claude.com/docs/en/hooks-guide#agent-based-hooks)
- Check: does each production workflow use a command hook rather than an agent hook, unless the agent hook is there on
  purpose?

## A hook that must prevent a tool call runs before it

- `updatedToolOutput` in a `PostToolUse` hook "only changes what Claude sees. The tool has already run by the time the
  hook fires, so any files written, commands executed, or network requests sent have already taken effect." "To
  prevent or modify a tool call before it runs, use a PreToolUse hook instead."
  [hooks › PostToolUse decision control](https://code.claude.com/docs/en/hooks#posttooluse-decision-control)
- "By default, files you reference with `@` in your prompt are added without any tool call. Claude Code inserts their
  contents while building the prompt, so no PreToolUse hook fires for them, including hooks matching `Read`." To
  block specific paths, "add a `Read` deny rule for them". To turn the insertion off, "set
  `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1` in your shell, user settings, or managed settings. Claude then gets the
  mentioned paths with a note to read them using its file tools. If it does, your matching PreToolUse hooks run."
  Claude Code ignores the variable in project and local settings.
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- Check: does each hook meant to stop or change a tool call run on `PreToolUse`, not `PostToolUse` or `FileChanged`,
  with a `Read` deny rule for paths that must not reach Claude through an `@` reference, or, where a hook must check
  them, `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1` set outside project and local settings, so that a read Claude makes of
  those paths reaches the hooks?

## Hooks that block a skill's injected commands run on both PreSkillShellCommand and PreToolUse

- `PreToolUse` "doesn't fire for injected commands, the shell commands that pass a permission check and run while a
  skill loads. To log or block those, add a PreSkillShellCommand hook."
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- "In auto mode, a command that would otherwise need approval doesn't run while the skill loads. Claude can run it
  afterward as a tool call, which fires `PreToolUse` and not this event, so keep your script on both events."
  [hooks › Commands that reach a PreSkillShellCommand hook](https://code.claude.com/docs/en/hooks#commands-that-reach-a-preskillshellcommand-hook)
- A skill's injected commands run without the hooks in its own frontmatter on its first load in a session and on loads
  inside a subagent, and a `prompt` or `agent` hook on `PreSkillShellCommand` can't run and blocks each command it
  matches. Define the hook in a settings file or a plugin, as a `command`, `http` or `mcp_tool` hook.
  [hooks › PreSkillShellCommand](https://code.claude.com/docs/en/hooks#preskillshellcommand)
- Check: is each script that must block a command a skill injects configured on both `PreSkillShellCommand` and
  `PreToolUse`, in a settings file or a plugin rather than the skill's frontmatter?

## Hooks on a file's change use FileChanged

- "To run a hook when a specific file changes on disk, whatever wrote it, use FileChanged instead of matching
  file-editing tools by name. Unlike PreToolUse, Claude Code runs FileChanged hooks after the change, and they have no
  decision control, so they can't block the write."
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- Check: does each hook that must run when a specific file changes on disk, whatever wrote it, use `FileChanged`
  rather than a matcher on file-editing tools, and is none of them relied on to block the write?

## Hook enforcement doesn't rest on an if filter

- "When Claude Code can't split the Bash input into subcommands, it runs your hook without applying the pattern.
  Because the `if` filter is best-effort, use the permission system rather than a hook to enforce an allow or deny."
  [hooks › How `if` patterns match Bash commands](https://code.claude.com/docs/en/hooks#bash-if-matching)
- Check: does every allow or deny that must hold sit in a permission rule rather than in a hook selected by `if`?

## Only one hook rewrites a tool's input

- "When multiple `PreToolUse` hooks return `updatedInput` to rewrite a tool's input, Claude Code doesn't merge the
  rewrites or guarantee which rewrite the tool runs with. Avoid having more than one hook rewrite the same tool's
  input."
  [hooks-guide › Limitations](https://code.claude.com/docs/en/hooks-guide#limitations)
- Check: does at most one hook return `updatedInput` for any one tool?

## Hooks pass Claude only what it acts on

- "Custom hooks can preprocess data before Claude sees it. Instead of Claude reading a 10,000-line log file to find
  errors, a hook can grep for `ERROR` and return only matching lines, reducing context from tens of thousands of
  tokens to hundreds." The page's example is a `PreToolUse` hook on `Bash` that rewrites a test command to keep only
  the last 100 lines of its output; it shows the filtering only, and its `~` path is the page's own:
  [costs › Offload processing to hooks and skills](https://code.claude.com/docs/en/costs#offload-processing-to-hooks-and-skills)

  ```json
  {
    "hooks": {
      "PreToolUse": [
        {
          "matcher": "Bash",
          "hooks": [{ "type": "command", "command": "~/.claude/hooks/filter-test-output.sh" }]
        }
      ]
    }
  }
  ```

  ```bash
  #!/bin/bash
  input=$(cat)
  cmd=$(echo "$input" | jq -r '.tool_input.command')

  # If running tests, keep only the last 100 lines
  pattern='^(npm test|pytest|go test)( [^;&|<>`$#\\[:cntrl:]]*)?$'
  if [[ "$cmd" =~ $pattern ]]; then
    filtered_cmd="$cmd 2>&1 | tail -n 100"
    echo "$input" | jq --arg filtered "$filtered_cmd" \
      '{hookSpecificOutput: {hookEventName: "PreToolUse", updatedInput: (.tool_input + {command: $filtered})}}'
  else
    echo "{}"
  fi
  ```
- "Hooks are ideal for side effects (linting, logging) that don't need to affect Claude's context."
  [features-overview › Understand how features load](https://code.claude.com/docs/en/features-overview#understand-how-features-load)
- Check: does each hook that puts text in front of Claude, through its own output or by rewriting a command, cut it to
  what Claude acts on?

## Hook context is written as facts

- "Write the text as factual statements rather than imperative system instructions. Phrasing such as "The deployment
  target is production" or "This repo uses `bun test`" reads as project information. Text framed as out-of-band system
  commands can trigger Claude's prompt-injection defenses, which causes Claude to surface the text to you instead of
  treating it as context."
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- Check: is all context a hook injects phrased as statements such as "This repo uses `bun test`", with nothing framed
  as system commands?

## Hook context that goes stale on resume is refreshed by SessionStart

- "For mid-session events like `PostToolUse` or `UserPromptSubmit`, when you resume with `--continue` or `--resume`,
  Claude Code replays the saved text rather than re-running the hook for past turns, so values like timestamps or
  commit SHAs become stale. `SessionStart` hooks run again on resume with `source` set to `"resume"`, or `"fork"` if
  you added `--fork-session`, so they can refresh their context."
  [hooks › Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude)
- Check: is each value Claude would read as current after `--continue` or `--resume`, such as a timestamp or commit
  SHA, injected by a `SessionStart` hook rather than a mid-session hook?

## A blocking Stop hook lets the turn end

- "The `stop_hook_active` field is `true` when Claude Code is already continuing as a result of a stop hook. Check
  this value or process the transcript to avoid blocking on a condition that will never resolve."
  [hooks › Stop input](https://code.claude.com/docs/en/hooks#stop-input)
- Evidence: eval case stop-until-tests-pass
- Check: does every command Stop hook that can block exit early when `stop_hook_active` is `true`, or process the
  transcript to tell a condition that will never resolve?

## Hooks on the finished turn read last_assistant_message

- For hooks that act on the just-completed turn, "such as read-aloud or notification hooks", use
  `last_assistant_message`, which "contains the text content of Claude's final response", rather than reading
  `transcript_path`.
  [hooks › Stop input](https://code.claude.com/docs/en/hooks#stop-input)
  The transcript file "is written asynchronously and may lag the in-memory conversation, so it may not yet include the
  current turn's most recent messages when a hook fires."
  [hooks › Common input fields](https://code.claude.com/docs/en/hooks#common-input-fields)
- Check: does no hook that acts on the just-finished turn read `transcript_path` for Claude's final message?

## Hook commands use absolute paths

- If a hook fails with "command not found", "use absolute paths or `${CLAUDE_PROJECT_DIR}` to reference scripts. To
  avoid shell quoting entirely, add `"args": []` to switch to exec form, which spawns the script directly without a
  shell".
  [hooks-guide › Hook error in output](https://code.claude.com/docs/en/hooks-guide#hook-error-in-output)
- "Prefer exec form for any hook that references a path placeholder. In shell form, wrap each placeholder in double
  quotes."
  [hooks › Reference scripts by path](https://code.claude.com/docs/en/hooks#reference-scripts-by-path)
- "Use absolute paths: specify full paths for scripts. In exec form, use `${CLAUDE_PROJECT_DIR}` and the path needs no
  quoting. In shell form, wrap it in double quotes."
  [hooks › Security best practices](https://code.claude.com/docs/en/hooks#security-best-practices)
- `${CLAUDE_PROJECT_DIR}` is the directory the session started in, and `${CLAUDE_PLUGIN_ROOT}` the plugin's
  installation directory "for scripts bundled with a plugin".
  [hooks › Reference scripts by path](https://code.claude.com/docs/en/hooks#reference-scripts-by-path)
- Check: does each hook `command` reach its script by an absolute path, `${CLAUDE_PROJECT_DIR}` or, in a plugin,
  `${CLAUDE_PLUGIN_ROOT}`, in exec form or double-quoted in shell form?

## Hook JSON is built with an encoder

- When a hook's stdout looked like a JSON object but wasn't valid JSON, "build the payload with a JSON encoder such as
  `jq` instead of string concatenation, so quotes and backslashes inside values are escaped."
  [hooks-guide › Hook error in output](https://code.claude.com/docs/en/hooks-guide#hook-error-in-output)
- Check: does each hook build its JSON output with an encoder such as `jq`, not string concatenation?

## Hook scripts treat their input as untrusted

- "Command hooks execute shell commands with your full user permissions. They can modify, delete, or access any files
  your user account can access."
  [hooks › Disclaimer](https://code.claude.com/docs/en/hooks#disclaimer)
- The documented practices: validate and sanitise inputs ("never trust input data blindly"), always quote shell
  variables (`"$VAR"` not `$VAR`), block path traversal by checking for `..` in file paths, and skip sensitive files
  such as `.env`, `.git/` and keys.
  [hooks › Security best practices](https://code.claude.com/docs/en/hooks#security-best-practices)
- Check: does each hook script validate its input, quote shell variables, reject `..` in file paths and skip
  sensitive files?

## Long-running hooks run async when they needn't block

- "On most events, hooks block Claude's execution until they complete. For long-running tasks like deployments, test
  suites, or external API calls, set `"async": true` to run the hook in the background while Claude continues
  working. Async hooks can't block or control Claude's behavior: response fields like `decision`,
  `permissionDecision`, and `continue` have no effect, because the action they would have controlled has already
  completed."
  [hooks › Run hooks in the background](https://code.claude.com/docs/en/hooks#run-hooks-in-the-background)
- "This field is only available on `type: "command"` hooks."
  [hooks › Configure an async hook](https://code.claude.com/docs/en/hooks#configure-an-async-hook)
- "After the background process exits, Claude Code delivers the `additionalContext` and `systemMessage` fields from the
  hook's JSON response to Claude on the next conversation turn, except for repeated `SessionStart` output."
  [hooks › How async hooks execute](https://code.claude.com/docs/en/hooks#how-async-hooks-execute)
  For an async `SessionStart` hook, Claude Code "skips the hook's output when the `additionalContext` and
  `systemMessage` text matches what Claude last received from that hook, unless a synchronous `SessionStart` hook has
  added other text since. Claude Code delivers the text when it changes, and again the next time the hook runs after a
  compaction or `/clear`."
  [hooks › Limitations](https://code.claude.com/docs/en/hooks#limitations)
- Check: does each command hook that runs a long task, such as a test suite, and needn't block or decide, set
  `"async": true`, and does no hook that must block, and no hook of another type, set it?

## Hooks on every session, prompt or message stay fast

- "After you start a terminal session or run `/clear` in one, Claude Code sends your prompt once the synchronous
  SessionStart hooks finish, so Claude has their context."
  [hooks › SessionStart](https://code.claude.com/docs/en/hooks#sessionstart)
- Because a `UserPromptSubmit` hook "runs before every prompt and blocks model processing until it completes, a stuck
  hook stalls the session."
  [hooks › UserPromptSubmit](https://code.claude.com/docs/en/hooks#userpromptsubmit)
- For `MessageDisplay`: "In the terminal, Claude Code waits for your hook to return before it displays each batch, so
  keep the hook fast."
  [hooks › MessageDisplay](https://code.claude.com/docs/en/hooks#messagedisplay)
- Check: does each synchronous `SessionStart`, `UserPromptSubmit` and `MessageDisplay` hook do only quick work?
