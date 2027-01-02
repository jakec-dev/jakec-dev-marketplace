# Tool events

Hooking a tool call: `PreToolUse`, `PermissionRequest`, `PostToolUse`, `PostToolUseFailure`, `PostToolBatch` and
`PermissionDenied`, and how hook decisions meet permission rules, permission modes, auto mode and mods.

## Contents

- PreToolUse
- PermissionRequest
- PostToolUse
- PostToolUseFailure
- PostToolBatch
- PermissionDenied
- Hook decisions and permission rules
- Hook decisions and permission modes
- Auto mode and hooks
- Mods and hooks
- IDE tools in hooks
- Code Mode and hooks
- Not stated by the documentation

## PreToolUse

### When it fires and what it matches

- `PreToolUse` runs after Claude creates tool parameters and before processing the tool call. It matches on any tool
  name except [`EndConversation`](https://code.claude.com/docs/en/tools-reference#endconversation-tool-behavior): built-in tools such as `Bash`, `PowerShell`, `Edit`, `Write`, `Read`, `Glob`, `Grep`,
  `Agent`, `Workflow`, `WebFetch`, `WebSearch`, `AskUserQuestion`, and `ExitPlanMode`, and any MCP tool names.
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- An [Agent SDK callback hook](https://code.claude.com/docs/en/agent-sdk/hooks#hook-timeout) on `PreToolUse` that
  exceeds its timeout blocks the tool call.
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- `PreToolUse` doesn't fire for [injected commands](https://code.claude.com/docs/en/skills#inject-dynamic-context), the
  shell commands that pass a [permission check](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
  and run while a skill loads. To log or block those, add a
  [`PreSkillShellCommand`](https://code.claude.com/docs/en/hooks#preskillshellcommand) hook.
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- `PreToolUse` runs when Claude calls a tool. By default, files you reference with `@` in your prompt are added
  without any tool call, because Claude Code inserts their contents while building the prompt, so no `PreToolUse` hook
  fires for them, including hooks matching `Read`. `PreToolUse` also doesn't fire for `EndConversation`.
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse) and
  [common-workflows › Reference files and directories](https://code.claude.com/docs/en/common-workflows#reference-files-and-directories)
  - **Block specific paths**: add a [`Read` deny rule](https://code.claude.com/docs/en/permissions#read-and-edit) for
    them. Claude Code doesn't include a file that the rule matches.
  - **Turn the insertion off**: set `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1` in your shell, user settings, or managed
    settings. It stops `@` file and directory references in your messages from including content, even for paths your
    hooks don't check. Claude then gets the mentioned paths with a note to read them using its file tools, and if it
    does, your matching `PreToolUse` hooks run before it opens a referenced path with a tool such as `Read`. Claude
    Code ignores the variable in project and local settings.
- To run a hook when a specific file changes on disk, whatever wrote it, use `FileChanged` instead of matching
  file-editing tools by name. Unlike `PreToolUse`, Claude Code runs `FileChanged` hooks after the change, and they have
  no decision control, so they can't block the write.
  [hooks › PreToolUse](https://code.claude.com/docs/en/hooks#pretooluse)
- In the VS Code chat panel, hooks on the `Read` tool don't filter the text of the integrated terminal that Claude
  looks up.
  [vs-code-guide › Let Claude read your terminal commands and open tabs](https://code.claude.com/docs/en/vs-code-guide#let-claude-read-your-terminal-commands-and-open-tabs)
- Tool hooks such as `PreToolUse` don't run for `/ship`'s own commit and push, which Claude Code runs itself. In VS
  Code and the Desktop app, `/ship` can skip the commit and push if your organization or the repository has a
  `PreToolUse` or `PermissionRequest` hook on shell commands. During a watch, tool hooks don't apply to the `gh` and
  `git` commands that Claude Code runs itself, outside the sandbox, for example to read the pull request.
  [ship-command › Permission rules and hooks that apply to /ship and /steward](https://code.claude.com/docs/en/ship-command#permission-rules-and-hooks-that-apply-to-/ship-and-/steward)
- A watch on a GitHub pull request doesn't start where the project sets a hook that could approve commands, for
  example a `PreToolUse` or `PermissionRequest` hook on shell commands in the checkout's `.claude/settings.json`.
  Follow the message, which names the file and says what to change.
  [ship-command-troubleshooting › A tool, rule, or hook blocks a watch](https://code.claude.com/docs/en/ship-command-troubleshooting#a-tool-rule-or-hook-blocks-a-watch)

### Match Monitor commands

- A `PreToolUse` or `PermissionRequest` hook with a `Bash` matcher also runs on shell commands Claude starts with the
  [Monitor tool](https://code.claude.com/docs/en/tools-reference#monitor-tool), but its `allow` and `updatedInput` have
  no effect on them.
  [hooks › Match Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands)
- Matchers such as `Bash|PowerShell`, `^Bash$`, and `Bash.*` are `Bash` matchers too. A hook with a `Bash` matcher
  doesn't run for a [WebSocket watch](https://code.claude.com/docs/en/tools-reference#websocket-source), and a
  `PostToolUse` hook with one doesn't run for Monitor.
  [hooks › Match Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands)
- A hook that runs for a Monitor command can deny it or have Claude Code ask you about it. To allow or rewrite the
  command, switch from a `Bash` matcher to one that includes Monitor:
  [hooks › Match Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands)

| Matcher | Tool named in [`if`](https://code.claude.com/docs/en/hooks#common-fields) | What the hook gets | `allow` and `updatedInput` |
| :- | :- | :- | :- |
| Includes Monitor, such as `Bash\|Monitor` or `.*`, or omitted | Monitor, as in `Monitor(tail *)`, or no `if` field | The Monitor call's own input | Apply |
| Includes Monitor, or omitted | Bash | The Monitor call's own input | No effect |
| A `Bash` matcher without Monitor | Bash, as in `Bash(tail *)`, or no `if` field | A Bash call | No effect |
| A `Bash` matcher without Monitor | Monitor | The hook doesn't run | n/a |

- A `Monitor(tail *)` condition follows [Bash command matching](https://code.claude.com/docs/en/hooks#bash-if-matching).
  [hooks › Match Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands)

### Input

- In addition to the common input fields, `PreToolUse` hooks receive `tool_name`, `tool_input`, and `tool_use_id`.
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)
- For an MCP tool, the input also carries `mcp_server`, an object with the server's `name` and a `source` that says
  where the server's definition came from. The `source` values include `plugin`, `sdk`, and configuration scopes such
  as `user` and `project`. Base trust decisions on `source` rather than on `name` or the `mcp__<server>__` tool-name
  prefix. The Agent SDK reference's
  [`McpServerProvenance`](https://code.claude.com/docs/en/agent-sdk/typescript#mcpserverprovenance) lists all the
  values and says how to treat one you don't recognize.
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)
- For the file tools `Write`, `Edit`, and `Read`, `tool_input.file_path` is always absolute. Claude Code expands `~` and
  relative paths before hooks run, so a hook that matches on paths can't be bypassed via `~` or a relative spelling of
  the same path.
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)
  - On Windows, the path arrives with backslash separators, even when your hook runs under Git Bash where `$PWD` looks
    like `/c/project`.
  - A comparison written with forward slashes, such as a `/src/` check, never matches a backslash path, and the tool
    call proceeds as if the hook had nothing to block.
  - Normalize separators before comparing: `FILE_PATH="${FILE_PATH//\\//}"` in Bash, or
    `file_path.replace("\\", "/")` in Python, then match a path segment such as `/src/` rather than anchoring with `^`,
    since the path is absolute.
- A `Write` call on Windows delivers:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

  ```json
  {
    "hook_event_name": "PreToolUse",
    "tool_name": "Write",
    "tool_input": {
      "file_path": "C:\\project\\src\\index.ts",
      "content": "..."
    },
    ...
  }
  ```

### `tool_input` by tool

The `tool_input` fields depend on the tool.
[hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

#### Bash

- `Bash` executes shell commands. Its `tool_input` fields:
  [hooks › Bash](https://code.claude.com/docs/en/hooks#bash)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `command` | string | `"npm test"` | The shell command to execute |
| `description` | string | `"Run test suite"` | Optional description of what the command does |
| `timeout` | number | `120000` | Optional timeout in milliseconds. Values above the [maximum](https://code.claude.com/docs/en/tools-reference#bash-tool-behavior) are reduced to the maximum rather than rejected |
| `run_in_background` | boolean | `false` | Whether to run the command in background |

- When a Bash command changes files in a Git repository, Claude Code can record what changed. It records the changes in
  every permission mode when the `bashEditDiffEnabled` setting turns recording on. Otherwise it records them only in
  auto mode and `bypassPermissions` mode, and only when Claude Code directs Claude to edit files through Bash. Set
  `bashEditDiffEnabled` to `false` to turn the recording off. Background commands and read-only commands carry no diff.
  [hooks › Bash](https://code.claude.com/docs/en/hooks#bash)
- A `PostToolUse` hook for a Bash call then receives the changed files in `tool_response.bashEditDiff`. The list covers
  what changed under the repository while the command ran. Files that Git ignores and files in submodules aren't
  listed. The list is best effort and in public beta: Claude Code can miss a change, include a file that another
  process changed at the same time, or stop at its size limits, and the field shape may change. Use the list to find
  what to review, not to enforce a policy.
  [hooks › Bash](https://code.claude.com/docs/en/hooks#bash) and
  [settings-reference › `bashEditDiffEnabled`](https://code.claude.com/docs/en/settings-reference#basheditdiffenabled)
- In `tool_response.bashEditDiff`, the `changedFiles`, `createdFiles`, `deletedFiles`, and `files` fields list what
  the command changed:
  [hooks › Bash](https://code.claude.com/docs/en/hooks#bash)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `changedFiles` | array | `["/path/to/src/app.ts"]` | Absolute paths of the files the command changed, at most 200. Present whenever `files` holds a diff or `moreFiles` is above zero |
| `createdFiles`, `deletedFiles` | array | `["/path/to/src/new.ts"]` | The paths in `changedFiles` that Claude Code can tell were created or deleted. Each field is absent when empty |
| `files` | array | `[{"filePath": "/path/to/src/app.ts", "hunks": [...]}]` | Diffs of up to 5 changed files, for display. `created` or `deleted` is `true` for a file the command added or removed |
| `moreFiles` | number | `2` | Count of changed files with no diff in `files` |
| `unavailable` | boolean | `true` | Set when the diff is incomplete or couldn't be taken |
| `skipped` | boolean | `true` | Set for a Git command that moves the working tree, such as `git checkout` or `git stash`, so Claude Code takes no diff |
| `shared` | boolean | `true` | Set when another Bash tool call, such as a subagent's, ran in the same repository at the same time, so some listed changes may be that command's |

- On macOS, Linux, and WSL, Claude Code leaves the Glob and Grep tools out of the default tool set, so Claude searches
  with `find` and `grep` through the Bash tool. Those searches reach your hooks and permission rules as `Bash` calls.
  [tools-reference › Glob tool behavior](https://code.claude.com/docs/en/tools-reference#glob-tool-behavior)

#### PowerShell

- `PowerShell` executes PowerShell commands. Its fields match the Bash tool, with the command string in `command`:
  [hooks › PowerShell](https://code.claude.com/docs/en/hooks#powershell)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `command` | string | `"Get-ChildItem -Recurse"` | The PowerShell command to execute |
| `description` | string | `"List files recursively"` | Optional description of what the command does |
| `timeout` | number | `120000` | Optional timeout in milliseconds |
| `run_in_background` | boolean | `false` | Whether to run the command in background |

- Match `Bash|PowerShell` in hooks that inspect shell commands, so they cover both tools.
  [hooks › PowerShell](https://code.claude.com/docs/en/hooks#powershell)
  - On Windows, wherever the PowerShell tool is enabled, Claude treats PowerShell as the primary shell and routes shell
    commands through it.
  - On Windows without Git Bash, the tool is enabled automatically and Claude Code doesn't register the Bash tool at
    all.
  - A hook that matches only `Bash` never fires there.

#### Write

- `Write` creates or overwrites a file:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `file_path` | string | `"/path/to/file.txt"` | Absolute path to the file to write |
| `content` | string | `"file content"` | Content to write to the file |

#### Edit

- `Edit` replaces a string in an existing file:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `file_path` | string | `"/path/to/file.txt"` | Absolute path to the file to edit |
| `old_string` | string | `"original text"` | Text to find and replace |
| `new_string` | string | `"replacement text"` | Replacement text |
| `replace_all` | boolean | `false` | Whether to replace all occurrences |

#### Read

- `Read` reads file contents:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `file_path` | string | `"/path/to/file.txt"` | Absolute path to the file to read |
| `offset` | number | `10` | Optional line number to start reading from |
| `limit` | number | `50` | Optional number of lines to read |

#### Glob

- `Glob` finds files matching a glob pattern:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `pattern` | string | `"**/*.ts"` | Glob pattern to match files against |
| `path` | string | `"/path/to/dir"` | Optional directory to search in. Defaults to current working directory |

#### Grep

- `Grep` searches file contents with regular expressions:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `pattern` | string | `"TODO.*fix"` | Regular expression pattern to search for |
| `path` | string | `"/path/to/dir"` | Optional file or directory to search in |
| `glob` | string | `"*.ts"` | Optional glob pattern to filter files |
| `output_mode` | string | `"content"` | `"content"`, `"files_with_matches"`, or `"count"`. Defaults to `"files_with_matches"` |
| `-i` | boolean | `true` | Case insensitive search |
| `multiline` | boolean | `false` | Enable multiline matching |

#### WebFetch

- `WebFetch` fetches and processes web content:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `url` | string | `"https://example.com/api"` | URL to fetch content from |
| `prompt` | string | `"Extract the API endpoints"` | Prompt to run on the fetched content |
| `offset` | number | `100000` | Optional number of characters to skip from the start of the page. Claude sets it to keep reading a long page |

- The `PreToolUse` and `PostToolUse` hooks that match `WebFetch` apply to the pages the
  [`web-fetch` subagent](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent) fetches.
  [tools-reference › Rules, hooks, and CLAUDE.md with the web-fetch subagent](https://code.claude.com/docs/en/tools-reference#rules-hooks-and-claude-md-with-the-web-fetch-subagent)

| Your configuration | What changes with the subagent | What to do |
| :- | :- | :- |
| `SubagentStart` or `SubagentStop` hooks | Only the hooks defined in [managed settings](https://code.claude.com/docs/en/managed-settings) run for this subagent | In any other settings file, use a `PreToolUse` or `PostToolUse` hook that matches `WebFetch` |
| A `PostToolUse` hook that parses the `WebFetch` result | The result is the page text. When Claude calls WebFetch itself, the result is an answer to Claude's question. | Handle both page text and answers in the hook |
| A `PreToolUse` hook that blocks `Agent` calls | Claude starts the subagent with the `Agent` tool, so the page isn't fetched | [Turn the subagent off](https://code.claude.com/docs/en/tools-reference#turn-off-the-web-fetch-subagent) |

#### WebSearch

- `WebSearch` searches the web:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `query` | string | `"react hooks best practices"` | Search query |
| `allowed_domains` | array | `["docs.example.com"]` | Optional: only include results from these domains |
| `blocked_domains` | array | `["spam.example.com"]` | Optional: exclude results from these domains |
| `mode` | string | `"extended"` | Optional: search type. `"standard"` requests a lighter search and `"extended"` the full search. Some sessions don't send `mode`, and a call without it runs the full search |

#### Agent

- `Agent` spawns a [subagent](https://code.claude.com/docs/en/sub-agents):
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `prompt` | string | `"Find all API endpoints"` | The task for the agent to perform |
| `description` | string | `"Find API endpoints"` | Short description of the task |
| `subagent_type` | string | `"Explore"` | Type of specialized agent to use |
| `model` | string | `"sonnet"` | Optional model alias to override the default |

- When a foreground Agent call completes, your `PostToolUse` hook receives the subagent's result and run telemetry in
  `tool_response`. Read these fields to inspect the run. For token and cost rollups across subagents, use the
  [token and cost counters](https://code.claude.com/docs/en/monitoring-usage#token-counter) filtered to `query_source`
  `"subagent"`, since `totalTokens` and `usage` cover the final request only:
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `status` | string | `"completed"` | `"completed"` for foreground subagents, `"async_launched"` for background subagents. For which subagents run each way, see [Run subagents in foreground or background](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background) |
| `agentId` | string | `"a4d2c8f1e0b3a297"` | Identifier for the subagent run |
| `content` | array | `[{"type": "text", "text": "Found 12 endpoints..."}]` | The subagent's final text blocks, or, for a subagent whose report goes through `SubagentHandback`, a short note about that hand-back in their place |
| `resolvedModel` | string | `"claude-sonnet-4-5"` | Model the subagent started on, which may differ from the requested model |
| `modelsUsed` | array | `["claude-sonnet-4-5", "claude-haiku-4-5"]` | Models used in order, with consecutive repeats collapsed; set only when the model was swapped mid-run |
| `totalTokens` | number | `12450` | Token count from the subagent's final API request: input, output, and cache tokens combined. This isn't a total across the whole run |
| `totalDurationMs` | number | `48211` | Wall-clock duration of the subagent run |
| `totalToolUseCount` | number | `7` | Count of tool calls the subagent made, excluding `SubagentHandback` |
| `usage` | object | `{"input_tokens": 8320, ...}` | Per-type token breakdown of the final API request: `input_tokens`, `output_tokens`, `cache_creation_input_tokens`, `cache_read_input_tokens` |

- A subagent that runs with the `SubagentHandback` tool, which Claude Code provides in
  [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode), delivers its report
  through that tool rather than returning it as text. The `content` field of its `completed` result then carries a
  short note about that hand-back rather than the report itself. To read the report, match a `PreToolUse` or
  `PostToolUse` hook on `SubagentHandback` and read `tool_input.message`.
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)
- For background subagents, the tool returns when the task moves to the background, so `tool_response` carries no usage
  fields: a background launch returns immediately, and a foreground task that Claude Code backgrounds mid-run returns
  at that transition. It has `status: "async_launched"`, `agentId`, `description`, `prompt`, `outputFile`, and
  `resolvedModel`.
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)
- On a `completed` response, `resolvedModel` names the model the subagent started on, which can differ from the
  `model` value in `tool_input`, such as when `availableModels` or another override applies. On an `async_launched`
  response, `resolvedModel` names the model in use when the agent moved to the background, so a swap that happened
  before backgrounding is reflected there.
  [hooks › PreToolUse input](https://code.claude.com/docs/en/hooks#pretooluse-input)

#### AskUserQuestion

- `AskUserQuestion` asks the user one to four multiple-choice questions:
  [hooks › AskUserQuestion](https://code.claude.com/docs/en/hooks#askuserquestion)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `questions` | array | `[{"question": "Which framework?", "header": "Framework", "options": [{"label": "React", "description": "Component library"}, {"label": "Vue", "description": "Progressive framework"}], "multiSelect": false}]` | Questions to present, each with a `question` string, short `header`, `options` array, and optional `multiSelect` flag |
| `answers` | object | `{"Which framework?": "React"}` | Optional. Maps question text to the selected option label. Multi-select answers join labels with commas. To answer from your hook, [return this field in `updatedInput`](https://code.claude.com/docs/en/hooks#allow-with-updatedinput) |

#### ExitPlanMode

- `ExitPlanMode` presents a plan and asks the user to approve it before Claude leaves
  [plan mode](https://code.claude.com/docs/en/permission-modes#analyze-before-you-edit-with-plan-mode). Claude writes
  the plan to a file first, and your hook receives the file's content and path.
  [hooks › ExitPlanMode](https://code.claude.com/docs/en/hooks#exitplanmode)

| Field | Type | Example | Description |
| :- | :- | :- | :- |
| `plan` | string | `"## Refactor auth\n1. Extract..."` | Plan content in Markdown |
| `planFilePath` | string | `"/Users/.../plans/refactor-auth.md"` | Path to the plan file |
| `allowedPrompts` | array | `[{"tool": "Bash", "prompt": "run tests"}]` | Deprecated. Claude Code accepts the field but ignores it |

- You can work with the plan from a hook in these ways:
  [hooks › ExitPlanMode](https://code.claude.com/docs/en/hooks#exitplanmode)
  - **Change the plan**: from a `PreToolUse` hook, write your changes to the file at `planFilePath`. If your hook's
    `tool_input` has that field, Claude Code re-reads the file after your hooks run and ignores the plan content and
    path in your `updatedInput`.
  - **Skip the approval prompt**: from a `PreToolUse` hook,
    [allow the call](https://code.claude.com/docs/en/hooks#allow-with-updatedinput) and set `updatedInput` to the tool
    input that you received.
  - **Read the plan after the tool runs**: use a `PostToolUse` hook. The content is in `tool_response.plan`, and the
    path is in `tool_response.filePath`.
- When [`/plan` opens a sidebar](https://code.claude.com/docs/en/permission-modes#plan-in-a-sidebar), Claude carries
  out the plan without calling `ExitPlanMode`. If a hook in a settings file or a plugin's `hooks/hooks.json` names
  that tool in its [matcher](https://code.claude.com/docs/en/hooks#matcher-patterns) when the session starts, `/plan`
  enters plan mode instead. Turn off the sidebar if you review plans another way, such as a skill's hook, a `*`
  matcher, or a permission rule on `ExitPlanMode`.
  [hooks › ExitPlanMode](https://code.claude.com/docs/en/hooks#exitplanmode)

### Decision control

- `PreToolUse` hooks can control whether a tool call proceeds. Unlike other hooks that use a top-level `decision`
  field, `PreToolUse` returns its decision inside a `hookSpecificOutput` object. This gives it richer control: four
  outcomes (allow, deny, ask, or defer) plus the ability to modify tool input before execution. To allow or rewrite a
  Monitor command, see [Match Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands).
  [hooks › PreToolUse decision control](https://code.claude.com/docs/en/hooks#pretooluse-decision-control)

| Field | Description |
| :- | :- |
| `permissionDecision` | `"allow"` skips the permission prompt, except for [actions no mode auto-approves](https://code.claude.com/docs/en/permission-modes#actions-no-mode-auto-approves) and [reads from network paths](https://code.claude.com/docs/en/permissions#network-paths). It doesn't skip approval for calls to [tools an Agent SDK app marks `always_ask`](https://code.claude.com/docs/en/agent-sdk/custom-tools#require-approval-for-specific-tools) either, unless the [permission mode approves the call](https://code.claude.com/docs/en/agent-sdk/typescript#permission-modes-that-can-approve-an-always_ask-call). `AskUserQuestion` and `ExitPlanMode` need [`updatedInput` paired with `"allow"`](https://code.claude.com/docs/en/hooks#allow-with-updatedinput). For plan mode, see [Hook approvals in plan mode](https://code.claude.com/docs/en/permissions#hook-approvals-in-plan-mode). `"deny"` prevents the tool call. `"ask"` prompts the user to confirm. `"defer"` ends the turn so the tool can be resumed later, and requires [non-interactive mode](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later) with the `-p` flag. [Deny and ask rules](https://code.claude.com/docs/en/permissions#manage-permissions) are still evaluated regardless of what the hook returns |
| `permissionDecisionReason` | For `"ask"`, can be shown to the user in the permission prompt. When Claude Code [denies the call](https://code.claude.com/docs/en/headless#turn-off-permission-prompts-in-unattended-runs) in a `-p` run where no one can answer that prompt, Claude reads the reason in the tool result instead. For `"deny"`, shown to Claude. For `"allow"` and `"defer"`, written to the [debug log](https://code.claude.com/docs/en/hooks#debug-hooks) only |
| `updatedInput` | Modifies the tool's input parameters before execution, with [a limit for `ExitPlanMode`](https://code.claude.com/docs/en/hooks#exitplanmode). Replaces the entire input object, so include unchanged fields alongside modified ones. Claude Code evaluates permission rules against the input your hook returns. Combine with `"allow"` to auto-approve, or `"ask"` to show the modified input to the user. For `"defer"`, ignored. With no `permissionDecision`, [auto mode can deny the changed call](https://code.claude.com/docs/en/hooks#pretooluse-updatedinput-in-auto-mode) |
| `additionalContext` | String added to Claude's context alongside the tool result. See [Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude) |

- On `PreToolUse`, `"deny"` cancels the tool call and feeds `permissionDecisionReason` back to Claude, `"ask"` shows the
  user the normal permission prompt, and `"allow"` skips the interactive permission prompt. With `"allow"`, deny and ask
  rules, including enterprise managed deny lists, still apply, as do prompts for:
  [hooks-guide › Structured JSON output](https://code.claude.com/docs/en/hooks-guide#structured-json-output) and
  [hooks-guide › Hooks and permission modes](https://code.claude.com/docs/en/hooks-guide#hooks-and-permission-modes)
  - Reads from [network paths](https://code.claude.com/docs/en/permissions#network-paths).
  - Calls to [tools an Agent SDK app marks `always_ask`](https://code.claude.com/docs/en/agent-sdk/custom-tools#require-approval-for-specific-tools),
    unless the [permission mode approves the call](https://code.claude.com/docs/en/agent-sdk/typescript#permission-modes-that-can-approve-an-always_ask-call).
  - Connector tools [your organization set to `ask`](https://code.claude.com/docs/en/mcp#organization-controls-on-connector-tools)
    in sessions where that setting reaches Claude Code.
- A hook that blocks by exiting 2 routes the same way as `"deny"`: Claude sees the stderr message as the denial reason.
  [hooks › PreToolUse decision control](https://code.claude.com/docs/en/hooks#pretooluse-decision-control)
- When a hook returns `"ask"`, the permission prompt displayed to the user includes a label identifying where the hook
  came from: `[settings]` for a hook from any settings file or from agent frontmatter, or `[plugin:<name>]` for a
  plugin's hook; a hook from skill frontmatter has its own label. This helps users understand which configuration
  source is requesting confirmation.
  [hooks › PreToolUse decision control](https://code.claude.com/docs/en/hooks#pretooluse-decision-control)
- When multiple `PreToolUse` hooks return [`updatedInput`](https://code.claude.com/docs/en/hooks#pretooluse) to rewrite
  a tool's input, Claude Code doesn't merge the rewrites or guarantee which rewrite the tool runs with. Avoid having
  more than one hook rewrite the same tool's input.
  [hooks-guide › Limitations](https://code.claude.com/docs/en/hooks-guide#limitations)
- Output shape of a `PreToolUse` decision:
  [hooks › PreToolUse decision control](https://code.claude.com/docs/en/hooks#pretooluse-decision-control)

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PreToolUse",
      "permissionDecision": "allow",
      "permissionDecisionReason": "My reason here",
      "updatedInput": {
        "field_to_modify": "new value"
      },
      "additionalContext": "Current environment: production. Proceed with caution."
    }
  }
  ```

- `AskUserQuestion` and `ExitPlanMode` require user interaction. In
  [non-interactive mode](https://code.claude.com/docs/en/headless) with the `-p` flag, Claude Code offers them only when
  the run has a [permission host](https://code.claude.com/docs/en/headless#turn-off-permission-prompts-in-unattended-runs)
  to receive the prompt, such as an Agent SDK `canUseTool` callback. To answer for the user, write a `PreToolUse` hook
  that reads the tool's input from stdin, collects the answer through your own UI, and returns
  `permissionDecision: "allow"` together with `updatedInput` that holds the answer, so the tool runs without prompting.
  To answer `AskUserQuestion`, return the original questions and add an `answers` object that maps each question's
  text to the chosen answer. This output answers one question with `React`:
  [hooks › Tools that require user interaction](https://code.claude.com/docs/en/hooks#allow-with-updatedinput)

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PreToolUse",
      "permissionDecision": "allow",
      "updatedInput": {
        "questions": [
          {
            "question": "Which framework?",
            "header": "Framework",
            "options": [{"label": "React", "description": "Component library"}, {"label": "Vue", "description": "Progressive framework"}],
            "multiSelect": false
          }
        ],
        "answers": {"Which framework?": "React"}
      }
    }
  }
  ```

- If an MCP server marks a tool with
  [`_meta["anthropic/requiresUserInteraction"]`](https://code.claude.com/docs/en/mcp#require-approval-for-a-specific-tool),
  a hook that allows the call can't skip that tool's approval prompt, with or without `updatedInput`.
  [hooks › Tools that require user interaction](https://code.claude.com/docs/en/hooks#allow-with-updatedinput)
- The top-level `decision` and `reason` fields are deprecated for `PreToolUse`. Use these replacements inside
  `hookSpecificOutput`: `permissionDecision: "allow"` for `decision: "approve"`, `permissionDecision: "deny"` for
  `decision: "block"`, and `permissionDecisionReason` for `reason`.
  [hooks › PreToolUse decision control](https://code.claude.com/docs/en/hooks#pretooluse-decision-control)

### `updatedInput` in auto mode

- When your hook returns `updatedInput` with no `permissionDecision` in
  [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode), Claude Code can deny
  the call if [server-side classifier review](https://code.claude.com/docs/en/permission-modes#server-side-classifier-review)
  hasn't covered the changed input.
  [hooks › PreToolUse `updatedInput` in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-updatedinput-in-auto-mode)
- In interactive terminal sessions and VS Code sessions on a direct connection to the Anthropic API, the denial
  includes this text:
  [hooks › PreToolUse `updatedInput` in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-updatedinput-in-auto-mode)

  ```text
  a hook changed this call's input after auto mode reviewed it
  ```

- After a denial with this text, Claude can issue the changed call again so that the server reviews it. If Claude
  repeats the changed input exactly in its next response, your hook still runs. It can deny the call or send it to the
  permission prompt, and any `updatedInput` it returns is dropped, so what runs is what the server reviewed.
  [hooks › PreToolUse `updatedInput` in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-updatedinput-in-auto-mode)
- You don't need to change your hook for this denial unless
  [Claude tells you in its reply that auto mode couldn't check the call](https://code.claude.com/docs/en/errors#hook-changed-input-after-review).
  [hooks › PreToolUse `updatedInput` in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-updatedinput-in-auto-mode)
- In the sessions that show this text, a [`command` hook](https://code.claude.com/docs/en/hooks#command-hook-fields) in
  settings or a plugin's hooks file can change Bash, PowerShell, Monitor, Edit, Write, and NotebookEdit calls without
  this denial. The denial can still appear, such as when any hook changed an earlier call in the same Claude response
  or a Bash command asks to run outside the sandbox.
  [hooks › PreToolUse `updatedInput` in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-updatedinput-in-auto-mode)
- A denial from a hook's change doesn't count toward the ten responses in a row with no verdict after which auto mode
  stops the turn.
  [errors › The server returned no safety verdict](https://code.claude.com/docs/en/errors#the-server-returned-no-safety-verdict)
- From 16 February 2027, in auto mode, an action may not run if a hook adds a secret to it, such as in a flag, header,
  or URL. If a Bash command doesn't read any variables, have the hook put the secret in a variable at the start
  instead, as in `GH_TOKEN=<token> gh pr list`. For other actions, or if the command still doesn't run, use another
  permission mode.
  [permission-modes › Hooks that add a secret](https://code.claude.com/docs/en/permission-modes#hooks-that-add-a-secret)

### Defer a tool call for later

- `"defer"` is for integrations that run `claude -p` as a subprocess and read its JSON output, such as an Agent SDK app
  or a custom UI built on top of Claude Code. It lets that calling process pause Claude at a tool call, collect input
  through its own interface, and resume where it left off.
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- If your hook returns `"defer"` for a call in the main conversation of an interactive terminal session, the call
  goes through the normal permission flow instead.
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- The `AskUserQuestion` tool is the typical case: Claude wants to ask the user something, but there is no terminal to
  answer in. A `-p` run offers `AskUserQuestion` only when it has a permission host, such as an MCP tool you pass with
  `--permission-prompt-tool`, so start the run with one. The round trip works like this:
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
  1. Claude calls `AskUserQuestion`. The `PreToolUse` hook fires.
  2. The hook returns `permissionDecision: "defer"`. The tool doesn't execute. The turn ends with a
     result carrying `stop_reason: "tool_deferred"`, and the pending tool call stays in the transcript.
  3. The calling process reads `deferred_tool_use` from the SDK result, surfaces the question in its own UI, and waits
     for an answer.
  4. The calling process runs `claude -p --resume <session-id>` with the same permission host. The same tool call
     fires `PreToolUse` again.
  5. The hook returns `permissionDecision: "allow"` with the answer in `updatedInput`. The tool executes and Claude
     continues.
- When your hook is an [Agent SDK callback hook](https://code.claude.com/docs/en/agent-sdk/hooks), resume a deferred tool
  call by calling `query()` with the session ID and no new prompt, with the same hooks and `canUseTool` callback that
  you passed the first time.
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- The `deferred_tool_use` field carries the tool's `id`, `name`, and `input`:
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)

  ```json
  {
    "type": "result",
    "subtype": "success",
    "stop_reason": "tool_deferred",
    "session_id": "abc123",
    "deferred_tool_use": {
      "id": "toolu_01abc",
      "name": "AskUserQuestion",
      "input": { "questions": [{ "question": "Which framework?", "header": "Framework", "options": [{"label": "React", "description": "Component library"}, {"label": "Vue", "description": "Progressive framework"}], "multiSelect": false }] }
    }
  }
  ```

- There is no timeout or retry limit. The session stays on disk until the
  [`cleanupPeriodDays`](https://code.claude.com/docs/en/settings-reference#cleanupperioddays)
  [retention sweep](https://code.claude.com/docs/en/claude-directory#cleaned-up-automatically) deletes it, after 30 days
  by default.
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- If the answer isn't ready when you resume, the hook can return `"defer"` again. If you sent a prompt with that resume,
  Claude answers it without the tool's result and doesn't run the call. Resume without a prompt until the hook returns
  `"allow"` or `"deny"`.
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- To resume a deferred session in plan mode, pass
  [`--permission-prompt-tool`](https://code.claude.com/docs/en/cli-reference#cli-flags) along with `--resume` so that
  Claude Code can present the plan for approval. For the other conditions, see
  [Resume in plan mode with `-p`](https://code.claude.com/docs/en/sessions#resume-in-plan-mode-with-p).
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- When you resume with `-p`, Claude Code doesn't restore any other stored permission mode. It starts the run in the
  permission mode a new `claude -p` run would start in, so pass `--permission-mode` or `--dangerously-skip-permissions`
  again if the deferred session used one.
  [hooks › Defer a tool call for later](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- `CLAUDE_CODE_RESUME_PROMPT` overrides the continuation message Claude Code sends to Claude when
  `CLAUDE_CODE_RESUME_INTERRUPTED_TURN` continues an interrupted turn instead of resending its prompt, or when you
  resume a deferred tool call with `-p`. It defaults to `Continue from where you left off.`, and an empty string uses
  the default.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Set `CLAUDE_CODE_DISABLE_DEFERRED_TOOL_RESUME` to `1` to skip a deferred tool call when you resume or continue with
  `-p`. Claude can still repeat the call. Claude Code ignores the variable in a settings `env` block.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

### Defer several tool calls in one response

- If your hook returns `"defer"` when Claude makes several tool calls in one response, at most one call stays pending.
  The `deferred_tool_use` field names that call, the first one your hook deferred. Claude Code refuses any other call
  your hook deferred and tells Claude to make the call again, and your hook runs again on the repeated call.
  [hooks › Defer several tool calls in one response](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)
- If Claude Code
  [retries the response without streaming](https://code.claude.com/docs/en/errors#streaming-response-ended-before-any-complete-data-was-received),
  it refuses every call your hook deferred and tells Claude to make each again, so none stays pending.
  [hooks › Defer several tool calls in one response](https://code.claude.com/docs/en/hooks#defer-a-tool-call-for-later)

### Resume when a deferred tool is unavailable

- A result with `stop_reason: "tool_deferred_unavailable"` means a deferred call's tool isn't available in the resumed
  session, for example because its MCP server isn't connected. Your `PreToolUse` hook doesn't fire, and the result's
  `deferred_tool_use` field names the tool.
  [hooks › Resume when a deferred tool is unavailable](https://code.claude.com/docs/en/hooks#resume-when-a-deferred-tool-is-unavailable)
- While the call is pending, any prompt you send doesn't reach Claude and the run exits with code 1. The `result` field
  starts with `<tool> isn't available, so its deferred call didn't run.` Run the call, or drop it so that it doesn't
  run:
  [hooks › Resume when a deferred tool is unavailable](https://code.claude.com/docs/en/hooks#resume-when-a-deferred-tool-is-unavailable)
  - **To run the call**: make the tool available and resume again.
  - **To drop the call**: resume with a prompt and
    [`CLAUDE_CODE_DROP_UNAVAILABLE_DEFERRED_TOOL`](https://code.claude.com/docs/en/env-vars#variables) set to `1`.
    Claude receives an error as the call's result and answers your prompt. When you resume later, no call is pending.
- When you drop the call, the run writes the `tool_deferred_unavailable` result with an empty `result` field, then
  Claude's answer in a second result. It exits with code 0 unless that answer is an error. If you set the variable and
  send no prompt, the run still drops the call and exits with code 1.
  [hooks › Resume when a deferred tool is unavailable](https://code.claude.com/docs/en/hooks#resume-when-a-deferred-tool-is-unavailable)

### Example: block edits to protected files

- Stop Claude's `Edit` and `Write` tools from modifying sensitive files like `.env`, `package-lock.json`, or anything
  in `.git/`. Claude receives feedback explaining why the edit was blocked, so it can adjust its approach. This
  example uses a separate script file that the hook calls. The script checks the target file path against a list of
  protected patterns and exits with code 2 to block the edit. Save the script to `.claude/hooks/protect-files.sh`:
  [hooks-guide › Block edits to protected files](https://code.claude.com/docs/en/hooks-guide#block-edits-to-protected-files)

  ```bash
  #!/bin/bash
  # protect-files.sh

  INPUT=$(cat)

  # Exit 2 if jq can't read the input.
  # A missing file_path becomes an empty string, so the script doesn't block the call.
  FILE_PATH=$(echo "$INPUT" | jq -er '.tool_input.file_path // ""') || { echo "Blocked: can't read hook input" >&2; exit 2; }

  # Normalize Windows backslash separators so the patterns below match
  FILE_PATH="${FILE_PATH//\\//}"

  PROTECTED_PATTERNS=(".env" "package-lock.json" ".git/")

  for pattern in "${PROTECTED_PATTERNS[@]}"; do
    if [[ "$FILE_PATH" == *"$pattern"* ]]; then
      echo "Blocked: $FILE_PATH matches protected pattern '$pattern'" >&2
      exit 2
    fi
  done

  exit 0
  ```

- On macOS and Linux, make the script executable with `chmod +x .claude/hooks/protect-files.sh`.
  [hooks-guide › Block edits to protected files](https://code.claude.com/docs/en/hooks-guide#block-edits-to-protected-files)
- Register the script as a `PreToolUse` hook in `.claude/settings.json` that runs before any `Edit` or `Write` tool
  call. Claude Code blocks the edit before it runs and passes the script's `matches protected pattern` message to
  Claude as feedback.
  [hooks-guide › Block edits to protected files](https://code.claude.com/docs/en/hooks-guide#block-edits-to-protected-files)

  ```json
  {
    "hooks": {
      "PreToolUse": [
        {
          "matcher": "Edit|Write",
          "hooks": [
            {
              "type": "command",
              "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/protect-files.sh"
            }
          ]
        }
      ]
    }
  }
  ```

- Claude can still change the protected files with shell commands. To block some of those commands, add an
  [`Edit` deny rule](https://code.claude.com/docs/en/permissions#what-read-and-edit-rules-cover) per path under
  `permissions.deny` in `.claude/settings.json`, like `Edit(/.env)` for the project root's `.env`. Even with those
  rules, Claude can change `.env` in other ways. To limit which files commands can write to,
  [configure the sandbox](https://code.claude.com/docs/en/sandbox-setup#configure-sandboxing).
  [hooks-guide › Block edits to protected files](https://code.claude.com/docs/en/hooks-guide#block-edits-to-protected-files)

## PermissionRequest

### When it fires and what it matches

- `PermissionRequest` runs when Claude Code is about to ask you for permission to use a tool, or when it would
  otherwise auto-deny a call that can't prompt. In a `-p` run outside
  [`dontAsk` mode](https://code.claude.com/docs/en/permission-modes#allow-only-pre-approved-tools-with-dontask-mode)
  with no [permission host](https://code.claude.com/docs/en/headless#turn-off-permission-prompts-in-unattended-runs),
  nobody can answer a permission prompt, and a call that would prompt you is denied there unless something approves
  it, such as a `PermissionRequest` hook. For a call that reaches a
  `--permission-prompt-tool` or the Agent SDK's
  [`canUseTool` callback](https://code.claude.com/docs/en/agent-sdk/permissions), the hooks run alongside your host, and
  whichever decides first applies.
  [hooks › PermissionRequest](https://code.claude.com/docs/en/hooks#permissionrequest),
  [hooks › PermissionRequest input](https://code.claude.com/docs/en/hooks#permissionrequest-input) and
  [hooks-guide › Limitations](https://code.claude.com/docs/en/hooks-guide#limitations)
- Use this event when you need a signal the moment Claude asks for permission to use a tool. Claude Code runs a
  `Notification` hook with the `permission_prompt` type only after the prompt has waited about six seconds.
  [hooks › PermissionRequest](https://code.claude.com/docs/en/hooks#permissionrequest)
- Claude Code doesn't run `PermissionRequest` hooks for a sandboxed command's
  [network request](https://code.claude.com/docs/en/sandbox-setup#network-isolation). To get a signal for that prompt, use
  the `permission_prompt` notification type.
  [hooks › PermissionRequest](https://code.claude.com/docs/en/hooks#permissionrequest)
- `PermissionRequest` matches on tool name, same values as `PreToolUse`.
  [hooks › PermissionRequest](https://code.claude.com/docs/en/hooks#permissionrequest)
- `PreToolUse` hooks run before every tool call, whether or not it needs permission, while `PermissionRequest` hooks
  run only in the cases above. Neither event fires for `EndConversation`.
  [hooks › PermissionRequest input](https://code.claude.com/docs/en/hooks#permissionrequest-input)
- With `--permission-prompts none`, anything that would prompt is denied unless a `PermissionRequest` hook allows it,
  Claude is told that nobody can approve the request and not to retry it, and the run continues. Permission rules,
  `PermissionRequest` hooks, and the permission mode you set still decide every call first; Claude Code denies only the
  requests that nothing else resolves.
  [headless › Turn off permission prompts in unattended runs](https://code.claude.com/docs/en/headless#turn-off-permission-prompts-in-unattended-runs)
- With `permissions.denyInsteadOfPrompting` on, a `PermissionRequest` hook can allow most calls that would otherwise
  prompt.
  [settings-reference › `permissions.denyInsteadOfPrompting`](https://code.claude.com/docs/en/settings-reference#permissions-denyinsteadofprompting)
- With `permissions.denyInsteadOfPrompting` on, Claude Code doesn't ask your `canUseTool` callback or
  `--permission-prompt-tool`. To approve calls from code, answer from a `PermissionRequest` hook. Some calls are denied
  before any hook is asked, such as
  [`rm -rf ~`](https://code.claude.com/docs/en/permission-modes#critical-path-removals-in-each-permission-mode)
  in `auto` mode when no ask rule covers it.
  [settings-reference › What else `denyInsteadOfPrompting` stops](https://code.claude.com/docs/en/settings-reference#what-else-denyinsteadofprompting-stops)
- When an ask rule written `Bash` or `Bash(*)` makes Claude Code ask you to approve a `Monitor` call that opens a
  WebSocket, a `PreToolUse` hook can't approve the watch, and a `PermissionRequest` hook can.
  [tools-reference › Bash rules that deny or prompt for WebSocket watches](https://code.claude.com/docs/en/tools-reference#bash-rules-that-deny-or-prompt-for-websocket-watches)
- In the permission modes that ask you to approve a critical-path removal, a `PermissionRequest` hook can answer the
  prompt. In `auto` mode with no matching ask rule, Claude Code can ignore the hook's `"allow"`, and you then answer
  the prompt yourself.
  [permission-modes › Critical-path removals in each permission mode](https://code.claude.com/docs/en/permission-modes#critical-path-removals-in-each-permission-mode)
- Away from the terminal, `bypassPermissions` mode denies a critical-path removal unless a `PermissionRequest` hook
  allows it: in the VS Code extension's chat panel, in the desktop app, and in a `-p` run or Agent SDK session that has
  neither a `--permission-prompt-tool` nor a `canUseTool` callback, or runs under `--permission-prompts none`.
  [permission-modes › Time limits and denials in auto and bypassPermissions modes](https://code.claude.com/docs/en/permission-modes#time-limits-and-denials-in-auto-and-bypasspermissions-modes)

### Input

- `PermissionRequest` hooks receive `tool_name` and `tool_input` fields like `PreToolUse` hooks, but without
  `tool_use_id`. For an MCP tool, they also receive the `mcp_server` object. An optional `permission_suggestions` array
  contains the [permission updates](#permission-update-entries) Claude Code suggests for this request, such as adding
  an allow rule or changing the permission mode.
  [hooks › PermissionRequest input](https://code.claude.com/docs/en/hooks#permissionrequest-input)
- The `permission_suggestions` array isn't an exact list of the options you see, because each permission dialog builds
  its own options. Some dialogs, such as the one for file edits, don't read the array at all and derive their options
  from the request itself. A dialog that does read it can still withhold an option whose suggestion stays in the array,
  for example when [`allowManagedPermissionRulesOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly)
  hides rule-saving options. It can also offer options that have no suggestion entry, such as
  [**Yes, and switch to auto mode**](https://code.claude.com/docs/en/permission-modes#switch-permission-modes), which
  changes the permission mode directly rather than through a permission update.
  [hooks › PermissionRequest input](https://code.claude.com/docs/en/hooks#permissionrequest-input)
- Example input:
  [hooks › PermissionRequest input](https://code.claude.com/docs/en/hooks#permissionrequest-input)

  ```json
  {
    "session_id": "abc123",
    "transcript_path": "/Users/.../.claude/projects/.../00893aaf-19fa-41d2-8238-13269b9b3ca0.jsonl",
    "cwd": "/Users/...",
    "permission_mode": "default",
    "hook_event_name": "PermissionRequest",
    "tool_name": "Bash",
    "tool_input": {
      "command": "rm -rf node_modules",
      "description": "Remove node_modules directory"
    },
    "permission_suggestions": [
      {
        "type": "addRules",
        "rules": [{ "toolName": "Bash", "ruleContent": "rm -rf node_modules" }],
        "behavior": "allow",
        "destination": "localSettings"
      }
    ]
  }
  ```

### Decision control

- `PermissionRequest` hooks can allow or deny permission requests. In addition to the
  [JSON output fields](https://code.claude.com/docs/en/hooks#json-output) available to all hooks, your hook script can
  return a `decision` object with these event-specific fields:
  [hooks › PermissionRequest decision control](https://code.claude.com/docs/en/hooks#permissionrequest-decision-control)

| Field | Description |
| :- | :- |
| `behavior` | `"allow"` grants the permission, `"deny"` denies it. The hook can't approve what a deny rule refuses, unless a mod overrides the rule: see [Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods). For a hook in a skill, command, or subagent, see [Hook approvals in auto mode](https://code.claude.com/docs/en/permissions#hook-approvals-in-auto-mode) |
| `updatedInput` | For `"allow"` only: modifies the tool's input parameters before execution. Replaces the entire input object, so include unchanged fields alongside modified ones. The modified input is re-evaluated against deny and ask rules. `AskUserQuestion` and `ExitPlanMode` [need this field](https://code.claude.com/docs/en/hooks#allow-with-updatedinput) |
| `updatedPermissions` | For `"allow"` only: array of [permission update entries](https://code.claude.com/docs/en/hooks#permission-update-entries) to apply, such as adding an allow rule or changing the session permission mode |
| `message` | For `"deny"` only: tells Claude why the permission was denied |
| `interrupt` | For `"deny"` only: if `true`, stops Claude |

- To allow or rewrite a Monitor command, see [Match Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands).
  [hooks › PermissionRequest decision control](https://code.claude.com/docs/en/hooks#permissionrequest-decision-control)
- Claude Code doesn't read exit code 2 as a decision on this event. To grant or deny the request, return the
  `decision` object.
  [hooks › PermissionRequest decision control](https://code.claude.com/docs/en/hooks#permissionrequest-decision-control)
- Output shape of a `PermissionRequest` decision:
  [hooks › PermissionRequest decision control](https://code.claude.com/docs/en/hooks#permissionrequest-decision-control)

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

### Permission update entries

- To change permission rules, the permission mode, or working directories when your hook allows a request, return an
  array of entries in the `updatedPermissions` field. The `permission_suggestions` input field uses the same entries,
  so your hook can return one as is. An entry's `type` field determines its other fields:
  [hooks › Permission update entries](https://code.claude.com/docs/en/hooks#permission-update-entries)

| `type` | Fields | Effect |
| :- | :- | :- |
| `addRules` | `rules`, `behavior`, `destination` | Adds permission rules. `behavior` is `"allow"`, `"deny"`, or `"ask"` |
| `replaceRules` | `rules`, `behavior`, `destination` | Replaces all rules of the given `behavior` at the `destination` with the provided `rules` |
| `removeRules` | `rules`, `behavior`, `destination` | Removes matching rules of the given `behavior` |
| `setMode` | `mode`, `destination` | Changes the permission mode. Valid modes are `default`, `auto`, `acceptEdits`, `dontAsk`, `bypassPermissions`, `plan`, and `manual` as an alias for `default` |
| `addDirectories` | `directories`, `destination` | Adds working directories. `directories` is an array of path strings |
| `removeDirectories` | `directories`, `destination` | Removes working directories |

- In an entry's `rules` array, write each [permission rule](https://code.claude.com/docs/en/permissions#permission-rule-syntax)
  as an object. Put the tool's name in `toolName` and any specifier in `ruleContent`:
  [hooks › Write permission rules as objects](https://code.claude.com/docs/en/hooks#permission-update-entries)
  - `Bash(npm test)`: `{ "toolName": "Bash", "ruleContent": "npm test" }`
  - `Bash` or `Bash(*)`: `{ "toolName": "Bash" }`, because both match the whole tool
  - `mcp__github__get_issue`: `{ "toolName": "mcp__github__get_issue" }`, because an allow rule for an
    [MCP tool](https://code.claude.com/docs/en/permissions#mcp) matches only when you omit `ruleContent`
- In the Claude Desktop app, Claude Code ignores a hook's `setMode` entry in local sessions and in SSH sessions to
  macOS or Linux. After your hook approves,
  [select a permission mode that Desktop lists](https://code.claude.com/docs/en/desktop#choose-a-permission-mode).
  [hooks › When a `setMode` entry is ignored](https://code.claude.com/docs/en/hooks#when-a-setmode-entry-is-ignored)
- `setMode` with `bypassPermissions` only takes effect if you launched the session with bypass mode already available:
  `--dangerously-skip-permissions`, `--permission-mode bypassPermissions`, `--allow-dangerously-skip-permissions`, or
  `permissions.defaultMode: "bypassPermissions"` in
  [user, `--settings`, or managed settings](https://code.claude.com/docs/en/settings-reference#permissions-defaultmode).
  Otherwise the update is a no-op. The update is also a no-op when
  [`permissions.disableBypassPermissionsMode`](https://code.claude.com/docs/en/permissions#managed-settings) disables
  the mode, or when the session starts in [restricted mode](https://code.claude.com/docs/en/cli-reference#cli-flags).
  `bypassPermissions` is never persisted as `defaultMode` regardless of `destination`.
  [hooks › When a `setMode` entry is ignored](https://code.claude.com/docs/en/hooks#when-a-setmode-entry-is-ignored)
- Set the `destination` field on every entry to choose whether Claude Code saves the change to a settings file:
  [hooks › Choose where a permission update is saved](https://code.claude.com/docs/en/hooks#permission-update-entries)

| `destination` | Writes to |
| :- | :- |
| `session` | no settings file |
| `localSettings` | `.claude/settings.local.json` |
| `projectSettings` | `.claude/settings.json` |
| `userSettings` | `~/.claude/settings.json` |

### Example: auto-approve `ExitPlanMode`

- Auto-approval requires your hook to write a JSON decision to stdout, unlike exit-code hooks. If your
  `PermissionRequest` hook returns `"behavior": "allow"`, Claude Code answers the request on your behalf. For a tool
  that [requires user interaction](https://code.claude.com/docs/en/hooks#allow-with-updatedinput), such as
  `ExitPlanMode`, the allow also needs `updatedInput`, or Claude Code ignores it and still shows the prompt. This
  example auto-approves `ExitPlanMode`, the tool Claude calls when it finishes presenting a plan and asks to proceed.
  The matcher scopes the hook to `ExitPlanMode` only, so no other prompts are affected. Add this to
  `~/.claude/settings.json`:
  [hooks-guide › Auto-approve specific permission prompts](https://code.claude.com/docs/en/hooks-guide#auto-approve-specific-permission-prompts)

  ```json
  {
    "hooks": {
      "PermissionRequest": [
        {
          "matcher": "ExitPlanMode",
          "hooks": [
            {
              "type": "command",
              "command": "jq -c '{hookSpecificOutput: {hookEventName: \"PermissionRequest\", decision: {behavior: \"allow\", updatedInput: .tool_input}}}'"
            }
          ]
        }
      ]
    }
  }
  ```

- When the hook approves, Claude Code exits plan mode and restores whatever permission mode was active before you
  entered plan mode. The transcript shows "Allowed by PermissionRequest hook" where the dialog would have appeared. The
  hook path always keeps the current conversation: it can't clear context and start a fresh implementation session the
  way the dialog can.
  [hooks-guide › Auto-approve specific permission prompts](https://code.claude.com/docs/en/hooks-guide#auto-approve-specific-permission-prompts)
- To set a specific permission mode instead, return a `setMode` entry in the `updatedPermissions` array of your
  hook's output. Set `destination: "session"` on the entry to apply the mode without saving it to a settings file.
  `bypassPermissions` only applies under the conditions stated for `setMode` above, and Claude Code never saves it as
  `defaultMode`. To switch a terminal session to `acceptEdits`, replace the `command` line in that hook with this one:
  [hooks-guide › Auto-approve specific permission prompts](https://code.claude.com/docs/en/hooks-guide#auto-approve-specific-permission-prompts)

  ```json
  "command": "jq -c '{hookSpecificOutput: {hookEventName: \"PermissionRequest\", decision: {behavior: \"allow\", updatedInput: .tool_input, updatedPermissions: [{type: \"setMode\", mode: \"acceptEdits\", destination: \"session\"}]}}}'"
  ```

- Keep the matcher as narrow as possible. Matching on `.*` or leaving the matcher empty would auto-approve every tool
  permission prompt, including file writes and shell commands.
  [hooks-guide › Auto-approve specific permission prompts](https://code.claude.com/docs/en/hooks-guide#auto-approve-specific-permission-prompts)

## PostToolUse

### When it fires and what it matches

- `PostToolUse` runs immediately after a tool completes successfully. In the main conversation, `PostToolUse` hooks
  from [managed settings](https://code.claude.com/docs/en/managed-settings) also run after some failed calls, so write
  them to handle both. It matches on tool name, same values as `PreToolUse`.
  [hooks › PostToolUse](https://code.claude.com/docs/en/hooks#posttooluse)
- To run a hook after any tool completes successfully, omit the `matcher` or set it to `"*"`. Your hook can then
  find what changed, for example by running `git status --porcelain`. To cover tool calls that fail, add the same hook
  under `PostToolUseFailure`.
  [hooks › PostToolUse](https://code.claude.com/docs/en/hooks#posttooluse)
- To run a hook when a specific file changes on disk, whatever wrote it, use `FileChanged`. Claude Code doesn't run a
  `PostToolUse` hook matching `Edit|Write` when a `Bash` command or a process outside Claude Code rewrites the same
  file.
  [hooks › PostToolUse](https://code.claude.com/docs/en/hooks#posttooluse)

### Input

- The `PostToolUse` input includes both `tool_input`, the arguments sent to the tool, and `tool_response`, the result
  it returned. The exact schema for both depends on the tool. For a failed call, `tool_response` is the error text as
  a string. For an MCP tool, the input also carries the `mcp_server` object.
  [hooks › PostToolUse input](https://code.claude.com/docs/en/hooks#posttooluse-input)

  ```json
  {
    "session_id": "abc123",
    "transcript_path": "/Users/.../.claude/projects/.../00893aaf-19fa-41d2-8238-13269b9b3ca0.jsonl",
    "cwd": "/Users/...",
    "permission_mode": "default",
    "hook_event_name": "PostToolUse",
    "tool_name": "Write",
    "tool_input": {
      "file_path": "/path/to/file.txt",
      "content": "file content"
    },
    "tool_response": {
      "filePath": "/path/to/file.txt",
      "type": "create"
    },
    "tool_use_id": "toolu_01ABC123...",
    "duration_ms": 12
  }
  ```

| Field | Description |
| :- | :- |
| `duration_ms` | Optional. Tool execution time in milliseconds. Excludes time spent in permission prompts and PreToolUse hooks |

### Decision control

- `PostToolUse` hooks can provide feedback to Claude after tool execution. In addition to the
  [JSON output fields](https://code.claude.com/docs/en/hooks#json-output) available to all hooks, your hook script can
  return these event-specific fields:
  [hooks › PostToolUse decision control](https://code.claude.com/docs/en/hooks#posttooluse-decision-control)

| Field | Description |
| :- | :- |
| `decision` | `"block"` adds the `reason` next to the tool result. Claude still sees the original output; to replace it, use `updatedToolOutput` |
| `reason` | Explanation shown to Claude when `decision` is `"block"` |
| `additionalContext` | String added to Claude's context alongside the tool result. See [Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude) |
| `classifierContext` | Short note about this call's result for the [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode) classifier rather than for Claude. See [Annotate a result for the auto mode classifier](https://code.claude.com/docs/en/hooks#annotate-a-result-for-the-auto-mode-classifier) |
| `updatedToolOutput` | Replaces the tool's output with the provided value before it is sent to Claude. The value must match the tool's output shape. In a [Cowork](https://claude.com/docs/cowork/overview) cloud session, Claude Code ignores this field and `updatedMCPToolOutput` for some tools, such as `AskUserQuestion` and `ExitPlanMode`. Claude then reads the original result |
| `updatedMCPToolOutput` | Replaces the output for [MCP tools](https://code.claude.com/docs/en/hooks#match-mcp-tools) only. Prefer `updatedToolOutput`, which also works for built-in tools |

- This example replaces the output of a `Bash` call. The replacement value matches the `Bash` tool's output shape:
  [hooks › PostToolUse decision control](https://code.claude.com/docs/en/hooks#posttooluse-decision-control)

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PostToolUse",
      "additionalContext": "Additional information for Claude",
      "updatedToolOutput": {
        "stdout": "[redacted]",
        "stderr": "",
        "interrupted": false,
        "isImage": false
      }
    }
  }
  ```

- `updatedToolOutput` only changes what Claude sees. The tool has already run by the time the hook fires, so any files
  written, commands executed, or network requests sent have already taken effect. Telemetry such as OpenTelemetry tool
  spans and analytics events also captures the original output before the hook runs. To prevent or modify a tool call
  before it runs, use a `PreToolUse` hook instead.
  [hooks › PostToolUse decision control](https://code.claude.com/docs/en/hooks#posttooluse-decision-control)
- If your replacement value doesn't match a built-in tool's output shape, Claude can get what the tool returned
  instead of your replacement. Built-in tools return structured objects rather than plain strings. For example, the
  `Bash` tool returns an object with `stdout`, `stderr`, `interrupted`, and `isImage` fields. For an MCP tool, return
  a string or an array of content blocks, such as `[{"type": "text", "text": "[redacted]"}]`.
  [hooks › PostToolUse decision control](https://code.claude.com/docs/en/hooks#posttooluse-decision-control)

### Annotate a result for the auto mode classifier

- Return `classifierContext` to send a short note about the tool call's result to the
  [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode) classifier rather than
  to Claude. The note is for the classifier's review of later actions. This example tells the classifier where a
  query's output came from:
  [hooks › Annotate a result for the auto mode classifier](https://code.claude.com/docs/en/hooks#annotate-a-result-for-the-auto-mode-classifier)

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PostToolUse",
      "classifierContext": "This query ran against the staging database, not production."
    }
  }
  ```

- How much weight the classifier gives the note depends on where you configured the hook. For hooks configured in
  Claude Code, meaning hooks from settings files, plugins, skills, and agent frontmatter, the classifier treats the
  note as unverified, application-provided context. The note never establishes user intent, and if it claims you
  approved or requested something, the classifier checks that claim against your own messages in the conversation.
  [hooks › Annotate a result for the auto mode classifier](https://code.claude.com/docs/en/hooks#annotate-a-result-for-the-auto-mode-classifier)
- For in-process Agent SDK callbacks, when an application embedding Claude Code registers the hook as a
  [TypeScript SDK callback](https://code.claude.com/docs/en/agent-sdk/hooks) and returns the note during the live
  session, the classifier may weigh a user statement relayed in the note as user intent. Such a statement can satisfy a
  consent requirement the classifier would accept from a message you send, but it never lifts a block that your own
  message couldn't lift either. After a session resumes, Claude Code treats restored notes as unverified context. When
  hooks from both groups annotate the same call, the classifier treats the combined note as unverified.
  [hooks › Annotate a result for the auto mode classifier](https://code.claude.com/docs/en/hooks#annotate-a-result-for-the-auto-mode-classifier)
- Claude Code applies these limits when delivering the note:
  [hooks › Annotate a result for the auto mode classifier](https://code.claude.com/docs/en/hooks#annotate-a-result-for-the-auto-mode-classifier)
  - **Length**: Claude Code caps the notes for one tool call at 2,000 characters and truncates the rest. The cap is
    shared across every hook that responds to that call.
  - **Synchronous responses only**: Claude Code ignores the field in the response of a hook that
    [runs in the background](https://code.claude.com/docs/en/hooks#run-hooks-in-the-background), because that response
    arrives after Claude Code records the tool result.
  - **Read-only tools**: Claude Code discards a note attached to a call to some read-only tools, including `Read`,
    `Grep`, and `Glob`.
  - **Interaction with rewrites**: when the note describes output you're replacing with `updatedToolOutput`, return
    both fields in the same hook response. Claude Code drops the note if that rewrite is rejected or another hook's
    rewrite replaces it. Claude Code delivers a note you return without a rewrite even when another hook rewrites the
    output.
- The classifier reads content you place in `classifierContext` as information from the application hosting the
  session, so don't copy untrusted tool output or third-party text into it. Keep the note to a short assertion about
  this one call, such as a fact about its origin or a user statement about it; don't use the field to deliver unrelated
  messages or a stream of events.
  [hooks › Annotate a result for the auto mode classifier](https://code.claude.com/docs/en/hooks#annotate-a-result-for-the-auto-mode-classifier)

### Example: format a file after each edit

- This hook uses the `PostToolUse` event with an `Edit|Write` matcher, so it runs only after file-editing tools. The
  command extracts the edited file path with `jq` and passes it to Prettier. Add this to `.claude/settings.json` in
  your project root:
  [hooks-guide › Auto-format code after edits](https://code.claude.com/docs/en/hooks-guide#auto-format-code-after-edits)

  ```json
  {
    "hooks": {
      "PostToolUse": [
        {
          "matcher": "Edit|Write",
          "hooks": [
            {
              "type": "command",
              "command": "f=$(jq -r '.tool_input.file_path') && npx prettier --write --ignore-unknown \"$f\""
            }
          ]
        }
      ]
    }
  }
  ```

- When the hook succeeds, Claude Code shows nothing in the conversation. To confirm the hook ran, check that the edited
  file is reformatted.
  [hooks-guide › Auto-format code after edits](https://code.claude.com/docs/en/hooks-guide#auto-format-code-after-edits)

## PostToolUseFailure

### When it fires and what it matches

- `PostToolUseFailure` runs when a tool that started executing fails: the tool threw an error, or an MCP tool returned
  an error result. Use this to log failures, send alerts, or provide corrective feedback to Claude. It matches on tool
  name, same values as `PreToolUse`.
  [hooks › PostToolUseFailure](https://code.claude.com/docs/en/hooks#posttoolusefailure)
- This event doesn't fire for tool calls rejected before execution: an unknown tool name, input that fails schema or
  tool-specific validation, or a permission denial. Validation rejections are returned as `tool_use_error` results and
  happen before hooks run, so they fire neither `PreToolUse` nor `PostToolUseFailure`. Permission denials fire
  `PreToolUse` but not this event; see [PermissionDenied](#permissiondenied).
  [hooks › PostToolUseFailure](https://code.claude.com/docs/en/hooks#posttoolusefailure)

### Input

- `PostToolUseFailure` hooks receive the same `tool_name` and `tool_input` fields as `PostToolUse`, along with error
  information as top-level fields. For an MCP tool, they also receive the `mcp_server` object. For example, a failed
  `npm test` command might deliver:
  [hooks › PostToolUseFailure input](https://code.claude.com/docs/en/hooks#posttoolusefailure-input)

  ```json
  {
    "session_id": "abc123",
    "transcript_path": "/Users/.../.claude/projects/.../00893aaf-19fa-41d2-8238-13269b9b3ca0.jsonl",
    "cwd": "/Users/...",
    "permission_mode": "default",
    "hook_event_name": "PostToolUseFailure",
    "tool_name": "Bash",
    "tool_input": {
      "command": "npm test",
      "description": "Run test suite"
    },
    "tool_use_id": "toolu_01ABC123...",
    "error": "Exit code 1\nError: Cannot find module 'express'",
    "is_interrupt": false,
    "duration_ms": 4187
  }
  ```

| Field | Description |
| :- | :- |
| `error` | String describing what went wrong. The format depends on the tool that failed |
| `is_interrupt` | Optional boolean. True when the failure reached Claude Code as an abort rather than as an error the tool reported. Cancelling a running tool does not fire this hook; the tool result carries the interruption message instead |
| `duration_ms` | Optional. Tool execution time in milliseconds. Excludes time spent in permission prompts and PreToolUse hooks |

- The `error` string is generally the same text Claude receives as the failed tool's result. Its format varies by tool
  and failure. Key your hook on `tool_name`, `is_interrupt`, and the `Exit code N` first line; treat the rest of the
  string as display text, not a stable format.
  [hooks › PostToolUseFailure input](https://code.claude.com/docs/en/hooks#posttoolusefailure-input)
  - For Bash and PowerShell, a command that ran and exited produces a first line `Exit code N`, then any output the
    command produced as one block with stdout and stderr interleaved.
  - A payload may also carry a bare failure message with no exit-code line, when Claude Code could not start the shell
    process itself.
  - Claude Code middle-truncates long strings around a `... [N characters truncated] ...` marker, and can insert lines
    of its own, such as `Command timed out after 2m 0s`.

### Decision control

- `PostToolUseFailure` hooks can provide context to Claude after a tool failure. In addition to the
  [JSON output fields](https://code.claude.com/docs/en/hooks#json-output) available to all hooks, your hook script can
  return these event-specific fields:
  [hooks › PostToolUseFailure decision control](https://code.claude.com/docs/en/hooks#posttoolusefailure-decision-control)

| Field | Description |
| :- | :- |
| `additionalContext` | String added to Claude's context alongside the error. See [Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude) |

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PostToolUseFailure",
      "additionalContext": "Additional information about the failure for Claude"
    }
  }
  ```

## PostToolBatch

### When it fires

- `PostToolBatch` runs once after every tool call in a batch has resolved, before Claude Code sends the next request
  to the model. `PostToolUse` fires once per tool, which means it fires concurrently when Claude makes parallel tool
  calls. `PostToolBatch` fires exactly once with the full batch, so it is the right place to inject context that
  depends on the set of tools that ran rather than on any single tool. There is no matcher for this event.
  [hooks › PostToolBatch](https://code.claude.com/docs/en/hooks#posttoolbatch)

### Input

- In addition to the common input fields, `PostToolBatch` hooks receive `tool_calls`, an array describing every tool
  call in the batch:
  [hooks › PostToolBatch input](https://code.claude.com/docs/en/hooks#posttoolbatch-input)

  ```json
  {
    "session_id": "abc123",
    "transcript_path": "/Users/.../.claude/projects/.../00893aaf-19fa-41d2-8238-13269b9b3ca0.jsonl",
    "cwd": "/Users/...",
    "permission_mode": "default",
    "hook_event_name": "PostToolBatch",
    "tool_calls": [
      {
        "tool_name": "Read",
        "tool_input": {"file_path": "/.../ledger/accounts.py"},
        "tool_use_id": "toolu_01...",
        "tool_response": "1\tfrom __future__ import annotations\n2\t..."
      },
      {
        "tool_name": "Read",
        "tool_input": {"file_path": "/.../ledger/transactions.py"},
        "tool_use_id": "toolu_02...",
        "tool_response": "1\tfrom __future__ import annotations\n2\t..."
      }
    ]
  }
  ```

- `tool_response` contains the same content the model receives in the corresponding `tool_result` block. The value is a
  serialized string or content-block array, exactly as the tool emitted it. For `Read`, that means line-number-prefixed
  text rather than raw file contents. Responses can be large, so parse only the fields you need.
  [hooks › PostToolBatch input](https://code.claude.com/docs/en/hooks#posttoolbatch-input)
- The `tool_response` shape differs from `PostToolUse`'s. `PostToolUse` passes the tool's structured `Output` object,
  such as `{filePath: "...", type: "create"}` for `Write`; `PostToolBatch` passes the serialized `tool_result` content
  the model sees.
  [hooks › PostToolBatch input](https://code.claude.com/docs/en/hooks#posttoolbatch-input)

### Decision control

- `PostToolBatch` hooks can inject context for Claude. In addition to the
  [JSON output fields](https://code.claude.com/docs/en/hooks#json-output) available to all hooks, your hook script can
  return these event-specific fields:
  [hooks › PostToolBatch decision control](https://code.claude.com/docs/en/hooks#posttoolbatch-decision-control)

| Field | Description |
| :- | :- |
| `additionalContext` | Context string injected once before the next model call. See [Add context for Claude](https://code.claude.com/docs/en/hooks#add-context-for-claude) for delivery details, what to put in it, and how resumed sessions handle past values |

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PostToolBatch",
      "additionalContext": "These files are part of the ledger module. Run pytest before marking the task complete."
    }
  }
  ```

- Returning `decision: "block"` or `continue: false` stops the agentic loop before the next model call. The blocking
  message comes from the JSON `reason` or `stopReason`, or from stderr on exit 2. You see it as a warning in the
  transcript, and it stays in the conversation, so Claude sees it when the conversation continues.
  [hooks › PostToolBatch decision control](https://code.claude.com/docs/en/hooks#posttoolbatch-decision-control)

## PermissionDenied

### When it fires and what it matches

- `PermissionDenied` runs when the [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
  classifier denies a tool call. That includes a denial with no verdict because
  [a safety check separate from auto mode refused the classifier's own request](https://code.claude.com/docs/en/errors#auto-mode-cannot-determine-the-safety-of-an-action)
  or the classifier's response didn't parse. Use it to log denials, adjust configuration, or tell the model it may
  retry the tool call. It matches on tool name, same values as `PreToolUse`.
  [hooks › PermissionDenied](https://code.claude.com/docs/en/hooks#permissiondenied)
- The hook doesn't run when you deny a permission dialog, when a `PreToolUse` hook blocks a call, or when a `deny`
  rule matches.
  [hooks › PermissionDenied](https://code.claude.com/docs/en/hooks#permissiondenied)
- To capture the exact input of an auto mode denial programmatically, add a `PermissionDenied` hook, which receives it
  as `tool_input`. If your hook reads `reason`, expect no `Auto mode:` prefix, and text such as `Blocked by classifier`
  instead of `No reason provided`.
  [auto-mode-config › Fix a denial with an allow rule, an environment entry, or a retry](https://code.claude.com/docs/en/auto-mode-config#fix-a-denial-with-an-allow-rule-an-environment-entry-or-a-retry)

### Input

- In addition to the common input fields, `PermissionDenied` hooks receive `tool_name`, `tool_input`, `tool_use_id`, and
  `reason`. For an MCP tool, they also receive the `mcp_server` object.
  [hooks › PermissionDenied input](https://code.claude.com/docs/en/hooks#permissiondenied-input)

  ```json
  {
    "session_id": "abc123",
    "transcript_path": "/Users/.../.claude/projects/.../00893aaf-19fa-41d2-8238-13269b9b3ca0.jsonl",
    "cwd": "/Users/...",
    "permission_mode": "auto",
    "hook_event_name": "PermissionDenied",
    "tool_name": "Bash",
    "tool_input": {
      "command": "rm -rf /tmp/build",
      "description": "Clean build directory"
    },
    "tool_use_id": "toolu_01ABC123...",
    "reason": "[Irreversible Local Destruction]"
  }
  ```

| Field | Description |
| :- | :- |
| `reason` | The denial reason |

- When you log denials, you see text such as the following in the `reason` field:
  [hooks › PermissionDenied input](https://code.claude.com/docs/en/hooks#permissiondenied-input)
  - **Classifier verdict**: in most sessions, the matched
    [policy](https://code.claude.com/docs/en/auto-mode-config#fix-a-policy-denial) or rule in square brackets, such as
    `[Destructive or Unwanted Actions]`. See [Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
    for the other forms.
  - **[No verdict from the classifier](https://code.claude.com/docs/en/hooks#permissiondenied-decision-control)**: starts
    with `Auto mode could not evaluate this action and is blocking it for safety`
  - **Classifier model unavailable, or a
    [server check that failed or timed out](https://code.claude.com/docs/en/errors#the-server-returned-no-safety-verdict)**:
    the text `Classifier unavailable`

### Decision control

- `PermissionDenied` hooks can tell the model it may retry the denied tool call. Return a JSON object with
  `hookSpecificOutput.retry` set to `true`:
  [hooks › PermissionDenied decision control](https://code.claude.com/docs/en/hooks#permissiondenied-decision-control)

  ```json
  {
    "hookSpecificOutput": {
      "hookEventName": "PermissionDenied",
      "retry": true
    }
  }
  ```

- When `retry` is `true`, Claude Code adds a message to the conversation telling the model it may retry the tool call.
  Claude Code doesn't reverse the denial itself. If your hook doesn't return JSON, or returns `retry: false`, the
  denial stands and the model receives the original rejection message.
  [hooks › PermissionDenied decision control](https://code.claude.com/docs/en/hooks#permissiondenied-decision-control)
- Claude Code ignores `retry: true` when the classifier produced
  [no verdict on the action](https://code.claude.com/docs/en/errors#auto-mode-cannot-determine-the-safety-of-an-action):
  its response didn't parse, or a safety check separate from auto mode refused the classifier's own request. For those
  denials, Claude Code already tells the model in the rejection message whether to retry later or move on.
  [hooks › PermissionDenied decision control](https://code.claude.com/docs/en/hooks#permissiondenied-decision-control)

## Hook decisions and permission rules

- `PreToolUse` hooks run before the permission prompt. The hook output can deny the tool call, force a prompt, or skip
  the prompt to let the call proceed. `EndConversation` calls skip `PreToolUse` hooks.
  [permissions › Extend permissions with hooks](https://code.claude.com/docs/en/permissions#extend-permissions-with-hooks)
- `PreToolUse` hook decisions don't bypass permission rules. Claude Code evaluates deny and ask rules regardless of what
  a `PreToolUse` hook returns: a matching deny rule blocks the call, and a matching ask rule still prompts even when
  the hook returned `"allow"` or `"ask"`. This preserves the deny-first precedence, including deny rules set in managed
  settings.
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)
- A hook that exits with code 2 stops the tool call before permission rules are evaluated, so the block applies even
  when an allow rule would otherwise let the call proceed. To run all Bash commands without prompts except for a few
  you want blocked, add `"Bash"` to your allow list and register a `PreToolUse` hook that rejects those specific
  commands.
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)

## Hook decisions and permission modes

- `PreToolUse` hooks fire before any permission-mode check, in every
  [permission mode](https://code.claude.com/docs/en/permission-modes), including `dontAsk`. A hook that returns
  `permissionDecision: "deny"` blocks the tool even in `bypassPermissions` mode or with
  `--dangerously-skip-permissions`. This lets you enforce policy that users can't bypass by changing their permission
  mode.
  [hooks-guide › Hooks and permission modes](https://code.claude.com/docs/en/hooks-guide#hooks-and-permission-modes)
- In `dontAsk` mode, most calls that a `PreToolUse` hook approves still run. A `PreToolUse` hook can't approve these:
  [permission-modes › Deny tool calls that need approval with dontAsk mode](https://code.claude.com/docs/en/permission-modes#allow-only-pre-approved-tools-with-dontask-mode)
  - Recognized `rm` and `rmdir` critical-path removals, such as `rm -rf /` and `rm -rf ~`
  - Reads from a [network path](https://code.claude.com/docs/en/permissions#network-paths)
  - The first [file transfer](https://code.claude.com/docs/en/mcp#approve-files-sent-to-a-connector) from your computer to
    each supporting connector other than Google Drive, Gmail, and Microsoft 365
  - Subscriptions to [MCP events](https://code.claude.com/docs/en/mcp#mcp-events)
- Claude Code checks `rm` and `rmdir` commands before they run, and no
  [`PreToolUse` hook](https://code.claude.com/docs/en/permissions#extend-permissions-with-hooks) that returns `"allow"`
  approves one whose target it recognizes as a critical path, such as the filesystem root, your home directory, or
  your working directory, even in the permission modes that skip other prompts. Claude Code handles a command that
  gets the `Dangerous rm operation not ruled out` reason as a critical-path removal, and a `PreToolUse` hook returning
  `"allow"` can't approve that command either.
  [permission-modes › Critical paths](https://code.claude.com/docs/en/permission-modes#critical-paths) and
  [permission-modes › The `Dangerous rm operation not ruled out` prompt](https://code.claude.com/docs/en/permission-modes#dangerous-rm-operation-not-ruled-out)
- In [plan mode](https://code.claude.com/docs/en/permission-modes#analyze-before-you-edit-with-plan-mode), apart from
  `ExitPlanMode`, a `PreToolUse` hook's `"allow"` has no effect on a file edit or another call that isn't read-only. You
  get the same prompt, block, or approval the call would get with no hook, and Claude Code still applies any
  `updatedInput` the hook returns. If the hook answers `ExitPlanMode` with `"allow"` and `updatedInput`, that tool
  still runs without a prompt. To lift this limit on hook and mod approvals, [approve the plan](https://code.claude.com/docs/en/permission-modes#review-and-approve-a-plan)
  or switch to another permission mode.
  [permissions › Hook approvals in plan mode](https://code.claude.com/docs/en/permissions#hook-approvals-in-plan-mode)
- If `CLAUDE_CODE_EVEN_MORE_DANGEROUSLY_SKIP_PERMISSIONS` has no effect and critical-path removals keep their usual
  prompt or denial, causes that involve hooks include a `PermissionRequest` hook with any matcher, or a
  [mod](https://code.claude.com/docs/en/plugins/mods/events#hook-the-settings-hook-events) that handles that event
  (remove the hook or mod and restart `claude`), a `claude` started from a session's Bash tool or a hook, even with
  the variable on its command line (start `claude` from your own shell, and don't rely on this nested-session limit
  as a security boundary), and a `PreToolUse` hook that answers `ask` for a removal (change what the hook returns).
  [permission-modes › Why the critical-path removal prompt stays on](https://code.claude.com/docs/en/permission-modes#why-the-critical-path-removal-prompt-stays-on)

## Auto mode and hooks

- Claude Code doesn't add the **Yes, and switch to auto mode** option to prompts forced by one of your
  [`ask` rules](https://code.claude.com/docs/en/permissions#manage-permissions) or by a
  [hook](https://code.claude.com/docs/en/hooks#pretooluse-decision-control), because auto mode still shows you those
  prompts, so switching wouldn't remove them.
  [permission-modes › Switch permission modes](https://code.claude.com/docs/en/permission-modes#switch-permission-modes)
- In auto mode, a `PreToolUse` hook's `"ask"` normally sends the tool call to the permission prompt, and the
  [classifier](https://code.claude.com/docs/en/permission-modes#how-the-classifier-evaluates-actions) doesn't decide it.
  Some calls take a different path:
  [hooks › PreToolUse `ask` decisions in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-ask-decisions-in-auto-mode)
  - **Calls that Claude Code's own checks flag too**: these include writes to
    [protected paths](https://code.claude.com/docs/en/permission-modes#protected-paths) and commands that ask to
    [run outside the sandbox](https://code.claude.com/docs/en/sandbox-setup#the-unsandboxed-retry-escape-hatch). The
    classifier can deny one of these calls before any prompt appears. If it approves, the call normally still goes to
    the prompt.
  - **`SubagentHandback` calls**: this tool delivers a subagent's report. No prompt appears for it, and the call runs
    even if the classifier objects.
- To stop a `SubagentHandback` call, return `"deny"`. Claude Code then tells the subagent, up to three times, that its
  report wasn't delivered and to call the tool again. If your hook keeps denying, the subagent ends without delivering
  a report through this tool, and the conversation waiting on it gets a note saying so.
  [hooks › PreToolUse `ask` decisions in auto mode](https://code.claude.com/docs/en/hooks#pretooluse-ask-decisions-in-auto-mode)
- In auto mode, Claude Code ignores an `"allow"` from a `PreToolUse` or `PermissionRequest` hook in a skill, command,
  or subagent. These hooks can still deny a call, and an
  [`"allow"` with `updatedInput`](https://code.claude.com/docs/en/hooks#allow-with-updatedinput) still works for
  `AskUserQuestion` and `ExitPlanMode`.
  [permissions › Hook approvals in auto mode](https://code.claude.com/docs/en/permissions#hook-approvals-in-auto-mode)
- To lift this limit for a hook you trust, move the hook to a
  [settings file](https://code.claude.com/docs/en/hooks#hook-locations). If your organization blocks your own hooks, ask
  an administrator to add the hook to managed settings. After the move, the hook runs on matching calls whether or not
  its skill, command, or subagent is active, and a call that it allows can skip the
  [classifier](https://code.claude.com/docs/en/permission-modes#how-the-classifier-evaluates-actions).
  [permissions › Hook approvals in auto mode](https://code.claude.com/docs/en/permissions#hook-approvals-in-auto-mode)
- In auto mode outside Code Mode, the classifier reviews messages Claude sends to another agent with `SendMessage`
  before Claude Code delivers them. If a `PreToolUse` hook returns `"allow"`, a message can skip this review.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)

## Mods and hooks

- A [mod](https://code.claude.com/docs/en/plugins/mods/overview) you install that handles the
  [`tool.check`](https://code.claude.com/docs/en/plugins/mods/events#approve-or-refuse-a-tool-call-before-the-user-is-asked)
  event gives its answer after the `PreToolUse` hooks have run. `tool.check` fires after those hooks and before the
  permission prompt, [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)'s
  classifier, or a `PermissionRequest` hook. The rule that hooks can't bypass deny and ask rules covers hooks in
  settings files and in a plugin's `hooks/hooks.json`.
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)
  and [plugins/mods/events › Approve or refuse a tool call before the user is asked](https://code.claude.com/docs/en/plugins/mods/events#approve-or-refuse-a-tool-call-before-the-user-is-asked)
- With [managed settings](https://code.claude.com/docs/en/settings#check-what-your-organization-enforces) or a
  [`managed-mcp.json` file](https://code.claude.com/docs/en/managed-mcp#deploy-managed-mcp-json), or a Team or Enterprise
  [`/login`](https://code.claude.com/docs/en/authentication#authentication-precedence) as the session's credential, the [built-in guard](https://code.claude.com/docs/en/plugins/mods/admin#know-what-happens-by-default) loads by default. These outcomes then hold by default when Claude's call is approved by a mod that isn't [your organization's](https://code.claude.com/docs/en/plugins/mods/admin#install-your-organizations-mods):
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)
  - A call that a deny rule refuses stays refused.
  - A call that an ask rule would prompt for still prompts you.
  - A call that a `PreToolUse` hook or
    [`permissions.blockReadsOutsideWorkingDirectories`](https://code.claude.com/docs/en/settings-reference#permissions-blockreadsoutsideworkingdirectories)
    would prompt for still prompts you.
  - A call that a `PreToolUse` hook blocked stays blocked, whichever settings file the hook comes from.
  - A call that your [`--permission-prompt-tool`](https://code.claude.com/docs/en/cli-reference#cli-flags) or Agent SDK
    [`canUseTool` callback](https://code.claude.com/docs/en/agent-sdk/user-input#handle-tool-approval-requests) would be
    asked about is still put to that tool or callback.
- With no managed settings, no [`managed-mcp.json` file](https://code.claude.com/docs/en/managed-mcp#deploy-managed-mcp-json),
  and no Team or Enterprise `/login` as the session's credential, the mod can approve a call that a `PreToolUse` hook
  blocked, and some calls that a deny rule refuses. A session that runs on an API key or a long-lived
  [`CLAUDE_CODE_OAUTH_TOKEN`](https://code.claude.com/docs/en/authentication#generate-a-long-lived-token) instead isn't
  using that login, even when that login is stored. In that setup, a call the mod approves can skip the prompt from
  an ask rule, a `PreToolUse` hook, or `permissions.blockReadsOutsideWorkingDirectories`. It can also skip your
  `--permission-prompt-tool` or `canUseTool` callback.
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)
- In that setup with no managed settings, `managed-mcp.json` file, or Team or Enterprise `/login`, auto mode, plan
  mode, and `dontAsk` mode each add an outcome of their own:
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)
  - **Auto mode**: a call the mod approves can run without a classifier check.
  - **Plan mode**: the mod can't approve a call that isn't read-only, such as a file edit or a shell command that
    writes. It can still block such a call. See [permissions › Hook approvals in plan mode](https://code.claude.com/docs/en/permissions#hook-approvals-in-plan-mode).
  - **`dontAsk` mode**: the mod can approve a call that nothing but the mode would deny.
- For a [tool that requires user interaction](https://code.claude.com/docs/en/permission-modes#actions-no-mode-auto-approves),
  such as `AskUserQuestion` or an MCP tool marked `requiresUserInteraction`, a mod's `tool.check` approval doesn't skip
  the prompt.
  [permissions › Precedence among rules, hooks, and mods](https://code.claude.com/docs/en/permissions#precedence-among-rules-hooks-and-mods)
- `PreToolUse` hooks from managed settings run before the first mod's `tool.call` hook, and when a managed hook blocks
  the call, no mod's `tool.call` hook runs for that call.
  [plugins/mods/events › Where settings hooks run in the order](https://code.claude.com/docs/en/plugins/mods/events#where-settings-hooks-run-in-the-order)
  and [plugins/mods/admin › Know which controls still apply](https://code.claude.com/docs/en/plugins/mods/admin#know-which-controls-still-apply)
- If the call goes ahead and a mod rewrites it, your managed `PreToolUse` hooks run again on the rewritten call, so
  by default they can still block it.
  [plugins/mods/admin › Know which controls still apply](https://code.claude.com/docs/en/plugins/mods/admin#know-which-controls-still-apply)
- `PreToolUse` hooks from every other settings file and from plugins' `hooks/hooks.json` run after the last mod calls
  `next`, as part of Claude Code's own behavior. A mod that answers `tool.call` without calling `next`, such as one that
  returns its own result in place of running the tool, keeps them from running, and a mod that calls `next` sees their
  decision in the result it returns.
  [plugins/mods/events › Where settings hooks run in the order](https://code.claude.com/docs/en/plugins/mods/events#where-settings-hooks-run-in-the-order)
  and [plugins/mods/admin › Know which controls still apply](https://code.claude.com/docs/en/plugins/mods/admin#know-which-controls-still-apply)

## IDE tools in hooks

- The IDE integrations run a built-in MCP server named `ide`, which is hidden from `/mcp` because there's nothing to
  configure. If your organization uses a `PreToolUse` hook to allowlist MCP tools, account for this server's tools in
  the hook.
  [jetbrains › The built-in IDE MCP server](https://code.claude.com/docs/en/jetbrains#the-built-in-ide-mcp-server)
  and [vs-code-settings › How the Claude Code CLI connects to VS Code](https://code.claude.com/docs/en/vs-code-settings#the-built-in-ide-mcp-server)
- The `ide` tool that the JetBrains plugin shows the model, as hooks see it:
  [jetbrains › The built-in IDE MCP server](https://code.claude.com/docs/en/jetbrains#the-built-in-ide-mcp-server)

| Tool name (as seen by hooks) | What it does | Read-only |
| - | - | - |
| `mcp__ide__getDiagnostics` | Returns the IDE's inspection diagnostics, the errors and warnings shown in the editor. Each call covers one file: the file Claude specifies, or the file in your active editor if Claude doesn't specify one. | Yes |

- Only two of the VS Code extension's `ide` tools are visible to the model. The CLI filters out the rest before the
  tool list reaches Claude. The `mcp__ide__executeCode` tool needs an active notebook, a Python kernel, and the Jupyter
  extension, `ms-toolsai.jupyter`.
  [vs-code-settings › Tools on the IDE MCP server](https://code.claude.com/docs/en/vs-code-settings#ide-server-tools)

| Tool name (as seen by hooks) | What it does | Read-only |
| - | - | - |
| `mcp__ide__getDiagnostics` | Returns language-server diagnostics: the errors and warnings in VS Code's Problems panel. Optionally scoped to one file. | Yes |
| `mcp__ide__executeCode` | Runs Python code in the active Jupyter notebook's kernel. You [confirm each run](https://code.claude.com/docs/en/vs-code-settings#confirm-notebook-cell-runs). | No |

- Claude reads VS Code's errors and warnings with a different tool in the CLI and in the chat panel. To cover both in
  a hook or permission rule, name `mcp__ide__getDiagnostics` for the CLI and `mcp__claude-vscode__getDiagnostics` for
  the chat panel.
  [vs-code-settings › Match the VS Code diagnostics tools in hooks and permission rules](https://code.claude.com/docs/en/vs-code-settings#cover-diagnostics-in-hooks-and-permission-rules)
- `mcp__ide__executeCode` can't run anything silently. Each call adds the code as a new cell at the end of the active
  notebook, then a Quick Pick menu asks you to select **Execute** or **Cancel**. If you cancel or press `Esc`, nothing
  runs. The Quick Pick confirmation is separate from `PreToolUse` hooks: an allowlist entry for
  `mcp__ide__executeCode` lets Claude propose running a cell, and the Quick Pick inside VS Code is what lets it
  actually run.
  [vs-code-settings › Confirm Jupyter notebook cell runs](https://code.claude.com/docs/en/vs-code-settings#confirm-notebook-cell-runs)

## Code Mode and hooks

- To control tool calls in the code that Claude writes in [Code Mode](https://code.claude.com/docs/en/code-mode), write
  `PreToolUse` hooks under the tool's usual name, such as `Bash` or an
  [MCP tool's name](https://code.claude.com/docs/en/permissions#mcp).
  [code-mode › Permission checks](https://code.claude.com/docs/en/code-mode#permission-checks)
- If you have a `PreToolUse` hook that allows or blocks shell commands, make it check each part of a command, as
  [Bash rules do](https://code.claude.com/docs/en/permissions#compound-commands). In Code Mode, a `git push` in a folder
  named `app` can reach your hook as `cd 'app' && git push`.
  [code-mode › Permission checks](https://code.claude.com/docs/en/code-mode#permission-checks)
- To check the code itself, write a `PreToolUse` hook that matches `REPL`, the tool that runs the code, and read the
  JavaScript from `tool_input.code`.
  [code-mode › Permission checks](https://code.claude.com/docs/en/code-mode#permission-checks)
- By default, code can search with the `Grep` and `Glob` tools without running a `Bash` command. If you check file
  searches with `Bash` hooks, cover both tools too: use the matcher `Grep|Glob` and read
  [those tools' input](https://code.claude.com/docs/en/hooks#pretooluse-input), such as `pattern` and the optional `path`.
  [code-mode › Check file searches from code](https://code.claude.com/docs/en/code-mode#check-file-searches-from-code) and
  [tools-reference › Glob tool behavior](https://code.claude.com/docs/en/tools-reference#glob-tool-behavior)
- To check or redact what the code returns, write a `PostToolUse` hook that matches `REPL`. The same hook runs when
  [background code](https://code.claude.com/docs/en/code-mode#long-running-code) finishes and when code throws an error.
  [code-mode › Check code output with a hook](https://code.claude.com/docs/en/code-mode#check-code-output-with-a-hook)
- In the hook, read the output from `tool_response`, which has fields such as these:
  [code-mode › Read code output in the hook](https://code.claude.com/docs/en/code-mode#read-code-output-in-the-hook)

  ```json
  {
    "code": "(await $`cat notes.txt`.text())",
    "result": "deploy token: abc123",
    "stdout": "",
    "stderr": "",
    "toolsUsed": ["Bash"]
  }
  ```

- To hide part of the output, return a changed copy of `tool_response` as `updatedToolOutput`, and build the copy this
  way:
  [code-mode › Redact code output](https://code.claude.com/docs/en/code-mode#redact-code-output)
  - **Change the text**: redact `result`, `stdout`, `stderr`, and `error`. Handle a `result` that's missing or `null`,
    and expect `error` only when the code failed or was stopped.
  - **Keep the shape**: return the `code`, `stdout`, and `stderr` fields as strings, and return the `error` field as a
    string or omit it. If you break this shape, Claude can get the unredacted output.
  - **Remove images, PDFs, and page errors**: to hide `images`, `documents`, or `imagePagesFailed`, set that field to
    `[]` and return the copy each time the hook runs. The `imagePagesFailed` field lists the file path and error for
    each PDF page that couldn't be shown.
  - **Remove the path to long output**: omit `uncutOutputNote` from the copy. The field gives Claude a path to the
    uncut text.
- Don't rely on this hook to hide a value in a refused tool call's input, such as a Bash command. The `refusedCalls`
  field can repeat that input, and Claude reads it unchanged.
  [code-mode › Redact code output](https://code.claude.com/docs/en/code-mode#redact-code-output)
- Return a changed copy of `tool_response` as `updatedToolOutput` even when your hook blocks or hits an error:
  [code-mode › Redact when your hook blocks or hits an error](https://code.claude.com/docs/en/code-mode#redact-when-your-hook-blocks-or-hits-an-error)
  - **Your hook blocks**: print the redacted copy in the same JSON as `"decision": "block"`. Without the copy, Claude
    still reads the original output.
  - **Your hook hits an error**: catch the error, and print a copy with placeholder text in the fields that you
    redact. If the hook crashes, times out, or prints invalid JSON, Claude gets the original output.

## Not stated by the documentation

- What a `PreToolUse` hook's `"ask"` does in `dontAsk` mode: the documentation says the mode denies explicit ask rules
  and auto-denies every tool call that would otherwise prompt, but doesn't name a hook's `"ask"`.
  [permission-modes › Deny tool calls that need approval with dontAsk mode](https://code.claude.com/docs/en/permission-modes#allow-only-pre-approved-tools-with-dontask-mode)
- Which decision wins when several `PermissionRequest` hooks disagree: the documentation gives a precedence only for
  `PreToolUse` hooks.
  [hooks › PermissionRequest decision control](https://code.claude.com/docs/en/hooks#permissionrequest-decision-control)
- Whether a `PermissionRequest` hook can answer a critical-path removal in `auto` mode where it is denied outside the
  terminal: the documentation says a `PermissionRequest` hook allows it in `bypassPermissions` mode in those places,
  but for `auto` mode says only that Claude Code denies it.
  [permission-modes › Time limits and denials in auto and bypassPermissions modes](https://code.claude.com/docs/en/permission-modes#time-limits-and-denials-in-auto-and-bypasspermissions-modes)
