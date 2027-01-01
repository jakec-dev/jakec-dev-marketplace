# Configuring a hook

Writing a hook's settings entry: its structure, matchers, `if`, handler types and fields, exec and shell form,
PowerShell, timeouts, async hooks, the environment hook processes get and security practices.

## Contents

- Structure of an entry
- Matchers
- Matching MCP tools
- Filtering with `if`
- Handler types and common fields
- Command hooks: exec form and shell form
- Plugin options and path placeholders in hook commands
- PowerShell hooks
- HTTP hooks
- MCP tool hooks
- Async hooks
- The environment hook processes get
- Security practices

## Structure of an entry

- Hooks are defined in JSON settings files, in three levels of nesting: a hook event to respond to, such as
  `PreToolUse` or `Stop`; a matcher group that filters when it fires; and one or more hook handlers to run when
  matched. "Hook event" names the lifecycle point, "matcher group" the filter, and "hook handler" the shell command,
  HTTP endpoint, MCP tool, prompt or agent that runs.
  [hooks › Configuration](https://code.claude.com/docs/en/hooks#configuration)
- In a settings file's `hooks` key, each event maps to a list of matcher groups, and each group lists the handlers to
  run when the matcher applies. [settings-reference › `hooks`](https://code.claude.com/docs/en/settings-reference#hooks)

  ```json
  {
    "hooks": {
      "PreToolUse": [
        {
          "matcher": "Bash",
          "hooks": [
            { "type": "command", "command": "~/.claude/hooks/check-bash.sh" }
          ]
        }
      ]
    }
  }
  ```

- If a settings file already has a `hooks` key, add a new event as a sibling of the existing event keys rather than
  replacing the whole object. Each event name is a key inside the single `hooks` object.
  [hooks-guide › Set up your first hook](https://code.claude.com/docs/en/hooks-guide#set-up-your-first-hook)

  ```json
  {
    "hooks": {
      "PostToolUse": [
        {
          "matcher": "Edit|Write",
          "hooks": [{ "type": "command", "command": "f=$(jq -r '.tool_input.file_path') && npx prettier --write --ignore-unknown \"$f\"" }]
        }
      ],
      "Notification": [
        {
          "matcher": "",
          "hooks": [{ "type": "command", "command": "osascript -e 'display notification \"Claude Code needs your attention\" with title \"Claude Code\"'" }]
        }
      ]
    }
  }
  ```

- When an event fires, the matcher is checked first: `"Bash"` matches the tool name, so the hook group activates. The
  `if` condition is checked next and is optional; without it, every handler in the matched group runs.
  [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves)
- In the `PreToolUse` example, exit code 0 with no output means the hook has no decision to report, so the tool call
  continues through the normal permission flow. The hook can deny the call, but staying silent doesn't approve it.
  [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves)
- On macOS and Linux, make a hook script executable with `chmod +x .claude/hooks/block-rm.sh`, from a shell in the
  project directory, so Claude Code can run it. A Bash script that parses the JSON input with `jq` needs `jq` installed
  and on your `PATH`.
  [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves)
- The documentation's example guard scripts deny the tool call when they can't read their input. The Bash one turns a
  missing command into an empty string, so the script makes no decision.
  [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves)
- This `PreToolUse` hook's `matcher` narrows to Bash tool calls and
  [Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands), and the `if` condition narrows
  further to Bash subcommands matching `rm *`, so `block-rm.sh` only spawns when both filters match. `"args": []`
  makes it exec form.
  [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves),
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)

  ```json
  {
    "hooks": {
      "PreToolUse": [
        {
          "matcher": "Bash",
          "hooks": [
            {
              "type": "command",
              "if": "Bash(rm *)",
              "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-rm.sh",
              "args": []
            }
          ]
        }
      ]
    }
  }
  ```

- On Windows, the matcher `Bash|PowerShell` covers the PowerShell tool as well as Bash. A single `if` rule names one
  tool, so each tool gets its own handler: one with `"if": "Bash(rm *)"` and one with
  `"if": "PowerShell(Remove-Item *)"`, both running the script through `powershell.exe`. In its `args`, `-NoProfile`
  skips loading your PowerShell profile so the hook starts fast, and `-ExecutionPolicy Bypass` lets PowerShell run the
  local script file. [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves)

  ```json
  {
    "hooks": {
      "PreToolUse": [
        {
          "matcher": "Bash|PowerShell",
          "hooks": [
            {
              "type": "command",
              "if": "Bash(rm *)",
              "command": "powershell.exe",
              "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-rm.ps1"]
            },
            {
              "type": "command",
              "if": "PowerShell(Remove-Item *)",
              "command": "powershell.exe",
              "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "${CLAUDE_PROJECT_DIR}/.claude/hooks/block-rm.ps1"]
            }
          ]
        }
      ]
    }
  }
  ```

## Matchers

- The `matcher` field filters when hooks fire, and how it is evaluated depends on the characters it contains.
  [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns)

  | Matcher value | Evaluated as |
  | :- | :- |
  | `"*"`, `""`, or omitted | Match all, so the hook fires on every occurrence of the event |
  | Only letters, digits, `_`, `-`, spaces, `,`, and `\|` | Exact string, or list of exact strings separated by `\|` or `,` with optional surrounding whitespace |
  | Contains any other character | JavaScript regular expression, unanchored |

  - Exact: `Bash` matches the Bash tool, and on `PreToolUse` and `PermissionRequest` also
    [Monitor commands](https://code.claude.com/docs/en/hooks#match-monitor-commands); `Edit|Write` and `Edit, Write`
    each match either tool exactly; `code-reviewer` matches only that agent type.
  - Regular expression: `^Notebook` matches any tool whose name starts with `Notebook`; `mcp__memory__.*` matches every
    tool from the `memory` server.

- A matcher on the regular-expression path is tested with JavaScript's `RegExp.prototype.test`, which succeeds on a
  match anywhere in the value. `Edit.*` matches both `Edit` and `NotebookEdit`; wrap the pattern in `^` and `$`, as in
  `^Edit$`, when you need a whole-string match.
  [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns)
- `FileChanged` and `StopFailure` use a narrower exact-match set of letters, digits, `_`, and `|` only. A hyphen,
  space, or comma in a matcher for those two events keeps it on the regular-expression path, and only `|` separates
  alternatives. Every other event with matcher support in the table that follows accepts `|` or `,`. `FileChanged`
  doesn't follow these rules when building its watch list.
  [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns)
- Each event type matches on a different field. For most events, Claude Code evaluates the matcher against a field
  from the JSON input it sends to your hook on stdin; for tool events, that field is `tool_name`. For
  `PreModelSwitch` and `PostModelSwitch`, it evaluates the matcher against the canonical name it derives from
  `to_model`. [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns)

  | Event | What the matcher filters | Example matcher values |
  | :- | :- | :- |
  | `PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PermissionRequest`, `PermissionDenied` | tool name | `Bash`, `Edit\|Write`, `mcp__.*` |
  | `SessionStart` | how the session started | `startup`, `resume`, `clear`, `compact`, `fork` |
  | `Setup` | which CLI flag triggered setup | `init`, `maintenance` |
  | `SessionEnd` | why the session ended | `clear`, `resume`, `logout`, `prompt_input_exit`, `other` |
  | `Notification` | notification type | `permission_prompt`, `idle_prompt`, `auth_success`, `auth_storage_failure`, `elicitation_dialog`, `elicitation_url_dialog`, `elicitation_complete`, `elicitation_response`, `agent_needs_input`, `agent_completed`, `quota_auto_resume_fired`, `quota_auto_resume_stale`, `quota_auto_resume_disabled`, `plugin_notification` |
  | `SubagentStart` | agent type | `general-purpose`, `Explore`, `Plan`, custom agent names, or plugin-scoped names like `^my-plugin:reviewer$` |
  | `PreCompact`, `PostCompact` | what triggered compaction | `manual`, `auto` |
  | `PreModelSwitch`, `PostModelSwitch` | canonical name of the model the session switches to, as described under [PreModelSwitch](https://code.claude.com/docs/en/hooks#premodelswitch) | `claude-opus-5`, `claude-opus-4-6\|claude-opus-5`, `.*opus.*` |
  | `SubagentStop` | agent type | same values as `SubagentStart` |
  | `ConfigChange` | configuration source | `user_settings`, `project_settings`, `local_settings`, `policy_settings`, `skills` |
  | `CwdChanged` | no matcher support | always fires on every occurrence |
  | `DirectoryAdded` | how the directory was added | `slash_command`, `register_repo_root` |
  | `FileChanged` | literal filenames to watch (see [FileChanged](https://code.claude.com/docs/en/hooks#filechanged)) | `.envrc\|.env` |
  | `StopFailure` | error type | `rate_limit`, `authentication_failed`, `oauth_org_not_allowed`, `account_on_hold`, `billing_error`, `invalid_request`, `model_not_found`, `server_error`, `max_output_tokens`, `cloud_credential_error`, `unknown` |
  | `Interrupt` | interrupt source | `user`, `session`, `system` |
  | `InstructionsLoaded` | load reason | `session_start`, `nested_traversal`, `path_glob_match`, `include`, `compact` |
  | `UserPromptExpansion` | command name | your skill or command names |
  | `PreSkillShellCommand` | tool that runs the command | `Bash`, `PowerShell` |
  | `Elicitation` | MCP server name | your configured MCP server names |
  | `ElicitationResult` | MCP server name | same values as `Elicitation` |
  | `UserPromptSubmit`, `PostToolBatch`, `Stop`, `TeammateIdle`, `TaskCreated`, `TaskCompleted`, `WorktreeCreate`, `WorktreeRemove`, `MessageDisplay` | no matcher support | always fires on every occurrence |

- If you add a `matcher` field to an event without matcher support, it is silently ignored.
  [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns)
- This example runs a linting script only when Claude writes or edits a file.
  [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns)

  ```json
  {
    "hooks": {
      "PostToolUse": [
        {
          "matcher": "Edit|Write",
          "hooks": [{ "type": "command", "command": "/path/to/lint-check.sh" }]
        }
      ]
    }
  }
  ```

- Claude can also create or modify files by running shell commands. If your hook must see every file change, such as
  for compliance scanning or audit logging, add a `Stop` hook that scans the working tree once per turn. For per-call
  coverage instead, also match `Bash|PowerShell` and have your script list modified and untracked files with
  `git status --porcelain`; matching `Bash` alone is not enough. To run a hook when a specific file changes on disk,
  whatever wrote it, use a `FileChanged` hook.
  [hooks-guide › Filter hooks with matchers](https://code.claude.com/docs/en/hooks-guide#filter-hooks-with-matchers)
- Tool names are the exact strings you use in permission rules, subagent tool lists and hook matchers. A hook
  `matcher` uses bare tool names, not the parenthesized rule format.
  [tools-reference › Tools reference](https://code.claude.com/docs/en/tools-reference)
  and
  [tools-reference › Configure tools with permission rules and hooks](https://code.claude.com/docs/en/tools-reference#configure-tools-with-permission-rules-and-hooks)
- Hook matchers don't match a tool's label in the transcript or permission dialog; use the canonical tool name.
  [permissions › Match all uses of a tool](https://code.claude.com/docs/en/permissions#match-all-uses-of-a-tool)

## Matching MCP tools

- MCP server tools appear as regular tools in tool events such as `PreToolUse`, so you match them the same way as any
  other tool name. They are named
  `mcp__<server>__<tool>`, such as `mcp__memory__create_entities`, `mcp__filesystem__read_file` or
  `mcp__github__search_repositories`. [hooks › Match MCP tools](https://code.claude.com/docs/en/hooks#match-mcp-tools)
- To match every tool from a server, append `.*` to the server prefix. The `.*` is required: a matcher like
  `mcp__memory` or `mcp__brave-search` contains only exact-match characters, so it is compared as an exact string and
  matches no tool. [hooks › Match MCP tools](https://code.claude.com/docs/en/hooks#match-mcp-tools)
  - `mcp__memory__.*` matches all tools from the `memory` server
  - `mcp__brave-search__.*` matches all tools from a server whose name contains a hyphen
  - `mcp__.*__write.*` matches any tool whose name starts with `write` from any server
- Tools from a plugin-bundled MCP server use a scoped server segment that includes the plugin name:
  `mcp__plugin_<plugin-name>_<server-name>__<tool>`. A matcher written against the bare server key never fires for
  these tools. For a plugin named `my-plugin` that bundles a server under the key `db`, a `query` tool appears as
  `mcp__plugin_my-plugin_db__query`, so the matcher for every tool from that server is
  `mcp__plugin_my-plugin_db__.*`. Use the same scoped tool name in a handler's `if` field.
  [hooks › Match MCP tools](https://code.claude.com/docs/en/hooks#match-mcp-tools)
  and [plugins/components › Environment, quoting, and matching MCP tools](https://code.claude.com/docs/en/plugins/components#environment-quoting-and-matching-mcp-tools)
- This example logs all memory server operations and validates write operations from any MCP server.
  [hooks › Match MCP tools](https://code.claude.com/docs/en/hooks#match-mcp-tools)

  ```json
  {
    "hooks": {
      "PreToolUse": [
        {
          "matcher": "mcp__memory__.*",
          "hooks": [
            { "type": "command", "command": "echo 'Memory operation initiated' >> ~/mcp-operations.log" }
          ]
        },
        {
          "matcher": "mcp__.*__write.*",
          "hooks": [
            { "type": "command", "command": "/home/user/scripts/validate-mcp-write.py" }
          ]
        }
      ]
    }
  }
  ```

## Filtering with `if`

- The `if` field uses [permission rule syntax](https://code.claude.com/docs/en/permissions#permission-rule-syntax) to
  filter hooks by tool name and arguments together. `"Bash(git *)"` runs when any subcommand of the Bash input matches
  `git *`, and `"Edit(*.ts)"` runs only for TypeScript files. When the check fails, the script never runs, which avoids
  the process spawn.
  [hooks › Matcher patterns](https://code.claude.com/docs/en/hooks#matcher-patterns),
  [hooks › How a hook resolves](https://code.claude.com/docs/en/hooks#how-a-hook-resolves)
  and
  [hooks-guide › Filter by tool name and arguments with the `if` field](https://code.claude.com/docs/en/hooks-guide#filter-by-tool-name-and-arguments-with-the-if-field)
- A pattern in parentheses works after these tool names. For other tools, use the tool's full name alone and check the
  input in your script.
  [hooks-guide › Filter by tool name and arguments with the `if` field](https://code.claude.com/docs/en/hooks-guide#filter-by-tool-name-and-arguments-with-the-if-field)
  - `Bash`, `PowerShell`, `Monitor`: matches the command
  - `Read`, `Edit`, `Write`, `NotebookEdit`: matches the file path. To cover `Edit` and `Write`, use two handlers:
    `"Edit(*.ts)"` and `"Write(*.ts)"`
  - `Grep`, `Glob`: matches the call's `pattern` argument
- The `if` field holds exactly one permission rule. There is no `&&`, `||` or list syntax for combining rules; to
  apply multiple conditions, or to match multiple tool names, define a separate hook handler for each, each with its
  own `if` value, or match at the `matcher` level where pipe alternation is supported.
  [hooks › Common fields](https://code.claude.com/docs/en/hooks#common-fields)
  and
  [hooks-guide › Filter by tool name and arguments with the `if` field](https://code.claude.com/docs/en/hooks-guide#filter-by-tool-name-and-arguments-with-the-if-field)
- In an `if` condition for a file tool, a `dir/**` pattern such as `"Edit(src/**)"` matches only the
  `src` directory in the working directory and the files under it. To match a directory named `src` at any depth,
  write `"Edit(**/src/**)"`. [hooks › Common fields](https://code.claude.com/docs/en/hooks#common-fields)
- For Bash patterns, whether your hook command runs depends on the shape of the pattern and the Bash command Claude is
  invoking. Leading `VAR=value` assignments are stripped before matching.
  [hooks › How `if` patterns match Bash commands](https://code.claude.com/docs/en/hooks#bash-if-matching)

  | `if` pattern | Bash command | Hook runs? | Why |
  | :- | :- | :- | :- |
  | `Bash(git *)` | `FOO=bar git push` | yes | leading assignments are stripped; `git push` matches |
  | `Bash(git *)` | `npm test && git push` | yes | each subcommand is checked; `git push` matches |
  | `Bash(rm *)` | `echo $(rm -rf /)` | yes | commands inside `$()` and backticks are checked; `rm -rf /` matches |
  | `Bash(rm *)` | `echo $(date)` | no | no subcommand matches `rm *` |
  | `Bash(git push *)` | `echo $(date)` | yes | patterns that specify more than the command name run the hook anyway on `$()`, backticks, or `$VAR` |

- When Claude Code can't split the Bash input into subcommands, it runs your hook without applying the pattern.
  Because the `if` filter is best-effort, use the permission system rather than a hook to enforce an allow or
  deny. [hooks › How `if` patterns match Bash commands](https://code.claude.com/docs/en/hooks#bash-if-matching)

## Handler types and common fields

- Each object in the inner `hooks` array is a hook handler: the shell command, HTTP endpoint, MCP tool, LLM prompt or
  agent that runs when the matcher matches. There are five types, set in `type`.
  [hooks › Hook handler fields](https://code.claude.com/docs/en/hooks#hook-handler-fields)
  - `type: "command"`: runs a shell command. Your script receives the event's JSON input on stdin and communicates
    results back through exit codes and stdout.
  - `type: "http"`: sends the event's JSON input as an HTTP POST request to a URL.
  - `type: "mcp_tool"`: calls a tool on a configured MCP server.
  - `type: "prompt"`: sends a prompt to a Claude model for single-turn evaluation. The model returns its decision as
    JSON.
  - `type: "agent"`: spawns a subagent that can use tools like Read, Grep and Glob to verify conditions before
    returning a decision. Agent hooks are experimental and may change.
- When an event fires, its matching hooks run in parallel. If more than 12 of them are prompt or agent hooks, 12 of
  those run at once and the rest start as running ones finish. Each waiting hook's `timeout` starts counting when that
  hook starts. If you define the same handler in more than one settings file, it runs once.
  [hooks › Hook handler fields](https://code.claude.com/docs/en/hooks#hook-handler-fields)
- Handlers run in the current directory with Claude Code's environment. If the current directory no longer exists,
  for example a worktree or temp directory that another shell deleted mid-session, Claude Code runs command hooks from
  the first of these that still exists: the directory the session started in, the project root, your home directory,
  or the system temp directory. Claude Code records a warning naming the fallback directory in the debug log.
  [hooks › Hook handler fields](https://code.claude.com/docs/en/hooks#hook-handler-fields)
- These fields apply to all hook types.
  [hooks › Common fields](https://code.claude.com/docs/en/hooks#common-fields)

  | Field | Required | Description |
  | :- | :- | :- |
  | `type` | yes | `"command"`, `"http"`, `"mcp_tool"`, `"prompt"`, or `"agent"` |
  | `if` | no | [Permission rule syntax](https://code.claude.com/docs/en/permissions#permission-rule-syntax) to filter when this hook runs, such as `"Bash(git *)"` or `"Edit(*.ts)"`. See [which tools accept a pattern](https://code.claude.com/docs/en/hooks-guide#filter-by-tool-name-and-arguments-with-the-if-field). See the [Bash matching table](https://code.claude.com/docs/en/hooks#bash-if-matching) for how Bash patterns evaluate against subcommands, `$()`, and backticks. Only evaluated on `PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PermissionRequest`, `PermissionDenied`, and `PreSkillShellCommand`. On other events, a hook with `if` set doesn't run |
  | `timeout` | no | Seconds before canceling. See [Timeouts](https://code.claude.com/docs/en/hooks#timeouts) for the defaults and for async hooks |
  | `statusMessage` | no | Custom spinner message displayed while the hook runs |

- The default `timeout` is 600 seconds for command, HTTP and MCP tool hooks, 30 seconds for prompt hooks and 60 seconds
  for agent hooks. [hooks › Timeouts](https://code.claude.com/docs/en/hooks#timeouts)
- `UserPromptSubmit`, `Interrupt`, `PreModelSwitch` and `PostModelSwitch` default to 30 seconds, `MessageDisplay` to 10
  seconds, and `SessionEnd` hooks share a 1.5-second budget, which a longer per-hook `timeout` in your settings files
  raises, up to 60 seconds. [hooks › Timeouts](https://code.claude.com/docs/en/hooks#timeouts),
  [hooks-guide › Limitations](https://code.claude.com/docs/en/hooks-guide#limitations)

## Command hooks: exec form and shell form

- In addition to the common fields, command hooks accept these fields.
  [hooks › Command hook fields](https://code.claude.com/docs/en/hooks#command-hook-fields)

  | Field | Required | Description |
  | :- | :- | :- |
  | `command` | yes | Shell command to execute. With `args`, the executable to spawn directly. See [Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form) |
  | `args` | no | Argument list. When present, `command` is resolved as an executable and spawned directly with `args` as the argument vector, with no shell involved. See [Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form) |
  | `async` | no | If `true`, runs in the background without blocking. Ignored on [`Interrupt`](https://code.claude.com/docs/en/hooks#interrupt). See [Run hooks in the background](https://code.claude.com/docs/en/hooks#run-hooks-in-the-background) |
  | `asyncRewake` | no | If `true`, runs in the background and wakes Claude on exit code 2. The hook's stderr, or stdout if stderr is empty, is shown to Claude as a [system reminder](https://code.claude.com/docs/en/glossary#system-reminder) so it can react to a long-running background failure. Ignored on `Interrupt` |
  | `onFailure` | no | Whether the action that triggered the hook goes ahead when the hook fails: `"continue"` or `"block"`. See [Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails) for `"block"` and for leaving the field unset |
  | `shell` | no | Shell to use for this hook. The value `"bash"` runs the command in Git Bash on Windows and in `sh` on macOS and Linux, and `"powershell"` runs it in PowerShell. Defaults to `"bash"`, or to `"powershell"` on Windows when Git Bash isn't installed. Does not require `CLAUDE_CODE_USE_POWERSHELL_TOOL` since hooks spawn PowerShell directly. Ignored when `args` is set |

- A command hook runs as exec form when `args` is set, and shell form when `args` is omitted. Set `args` whenever the
  hook references a path placeholder; omit it when you need shell features like pipes or `&&`, or when neither
  concern applies.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- Exec form: Claude Code resolves `command` as an executable on `PATH` and spawns it directly with `args` as the
  argument vector. There is no shell, so each `args` element is one argument exactly as written, and path placeholders
  like `${CLAUDE_PLUGIN_ROOT}` are substituted into `command` and into each `args` element as plain strings. [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- Shell form: the `command` string is passed to a shell: `sh -c` on macOS and Linux, Git Bash on Windows, or
  PowerShell when Git Bash isn't installed. Set the `shell` field to choose explicitly. The shell tokenizes the
  string, expands variables, and interprets pipes, `&&`, redirects and globs.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- In exec form, `command` is the executable name or path only. If `command` is a bare name with no path separator and
  contains whitespace alongside `args`, Claude Code logs a warning because the spawn will fail: there is no
  executable named `node script.js`. Move the extra tokens into `args`. Absolute paths with spaces, such as
  `C:\Program Files\nodejs\node.exe`, are a single valid executable and don't trigger the warning.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- On Windows, exec form requires `command` to resolve to a real executable such as a `.exe`. The `.cmd` and `.bat`
  shims that npm, npx, eslint and other tools install in `node_modules/.bin` are not executables and can't be spawned
  without a shell. To run them in exec form, invoke the underlying script with `node` directly, for example
  `"command": "node", "args": ["${CLAUDE_PLUGIN_ROOT}/node_modules/eslint/bin/eslint.js"]`; the `node` plus
  script-path pattern works on every platform. To run a `.cmd` or `.bat` shim by name, use shell form.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- The same hook in exec form and in shell form. Shell form needs quoting to handle paths with spaces or special
  characters. [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)

  ```json
  { "type": "command", "command": "node", "args": ["${CLAUDE_PLUGIN_ROOT}/scripts/format.js", "--fix"] }
  ```

  ```json
  { "type": "command", "command": "node \"${CLAUDE_PLUGIN_ROOT}\"/scripts/format.js --fix" }
  ```

- Exec form and shell form support the same path placeholders. In either form, a script can read the
  `CLAUDE_PROJECT_DIR` environment variable, and a plugin's hook scripts can also read `CLAUDE_PLUGIN_ROOT` and
  `CLAUDE_PLUGIN_DATA`. Every plugin hook process also receives `CLAUDE_PLUGIN_OPTION_<KEY>` for each user
  configuration value.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form),
  [plugins/components › Environment, quoting, and matching MCP tools](https://code.claude.com/docs/en/plugins/components#environment-quoting-and-matching-mcp-tools)
  and [plugins/components › Reference plugin paths and store data](https://code.claude.com/docs/en/plugins/components#path-variables-and-persistent-data)
- In plugin hooks, `${CLAUDE_PLUGIN_ROOT}`, `${CLAUDE_PLUGIN_DATA}` and `${CLAUDE_PROJECT_DIR}` resolve anywhere in
  `command` and `args`. [plugins/manifest-reference › Where each variable resolves](https://code.claude.com/docs/en/plugins/manifest-reference#where-each-variable-resolves)
- Keep each substituted path a single argument. With `args`, each element is passed as one argument with no shell and
  needs no quoting. When `command` has no `args`, it runs through a
  shell, so wrap the `${CLAUDE_PLUGIN_ROOT}` path, or any such variable, in double quotes to keep the expanded path one
  shell word. In exec form, a script path built from `${CLAUDE_PROJECT_DIR}` needs no quoting. If you leave one of these
  variables outside quotes in a shell-form command in a hooks file, `claude plugin validate` warns about it unless the
  hook sets `shell` to `"powershell"`.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form),
  [plugins/manifest-reference › Quoting and path separators](https://code.claude.com/docs/en/plugins/manifest-reference#quoting-and-path-separators),
  [plugins/components › Environment, quoting, and matching MCP tools](https://code.claude.com/docs/en/plugins/components#environment-quoting-and-matching-mcp-tools)
  and [hooks › Security best practices](https://code.claude.com/docs/en/hooks#security-best-practices)

  ```json
  { "type": "command", "command": "\"${CLAUDE_PLUGIN_ROOT}\"/scripts/process.sh" }
  ```

- On Windows, most substituted paths use forward slashes, as in `C:/Users/you/...`. They keep their native backslashes
  in an exec-form hook and in a hook that runs through PowerShell, which is the default shell on Windows when Git Bash
  isn't installed. A plugin hook that runs through Git Bash receives `${CLAUDE_PLUGIN_ROOT}` as `C:/Users/you/...`
  rather than `C:\Users\you\...`, which breaks a script that expected backslashes. With Git Bash installed, a
  shell-form hook runs through Git Bash by default, and Claude Code passes the path with forward slashes on purpose so
  that Bash doesn't read backslashes as escapes; Bash builtins, MSYS tools and native Windows binaries all accept it.
  If your script needs backslashes, use an exec-form hook, which spawns the process directly with an `args` array, or
  a hook with `"shell": "powershell"`.
  [plugins/manifest-reference › Quoting and path separators](https://code.claude.com/docs/en/plugins/manifest-reference#quoting-and-path-separators)
  and
  [plugins/troubleshooting › `${CLAUDE_PLUGIN_ROOT}` shows forward slashes on Windows](https://code.claude.com/docs/en/plugins/troubleshooting#claude-plugin-root-shows-forward-slashes-on-windows)

## Plugin options and path placeholders in hook commands

- Plugin hooks substitute `${user_config.*}` values in exec form only: the value is substituted into `command` and
  into each `args` element as a plain string, so no shell re-parses it.
  [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- The manifest reference lists the places `${user_config.KEY}` is substituted as MCP server config, LSP server config,
  exec-form hook `args`, and skill and agent content.
  [plugins/manifest-reference › Reference a saved value](https://code.claude.com/docs/en/plugins/manifest-reference#reference-a-saved-value)
- `CLAUDE_PLUGIN_OPTION_<KEY>` is exported to hook processes for every option, with `<KEY>` uppercased. A shell-form
  hook reads `$CLAUDE_PLUGIN_OPTION_API_TOKEN` for `api_token`, or `$CLAUDE_PLUGIN_OPTION_WEBHOOK_URL` for a
  `webhook_url` option.
  [plugins/manifest-reference › Reference a saved value](https://code.claude.com/docs/en/plugins/manifest-reference#reference-a-saved-value)
  and [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- A shell-form plugin hook whose `command` references `${user_config.*}` fails with an error instead of running,
  because the field's value is passed to a shell that would re-parse the substituted value. To use an option value
  from a shell-form hook, read the `$CLAUDE_PLUGIN_OPTION_<KEY>` environment variable, or set `args` to switch the
  hook to exec form.
  [plugins/manifest-reference › Fields that run through a shell](https://code.claude.com/docs/en/plugins/manifest-reference#fields-that-run-through-a-shell)
  and [hooks › Exec form and shell form](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form)
- A configured value containing `$(...)`, backticks or `;` would run as code in a shell command. The check runs on the
  command template, so the error appears even when no value is configured yet. A shell-form hook reports:
  [errors › Plugin command references user_config in a shell command](https://code.claude.com/docs/en/errors#plugin-command-references-user-config)

  ```text
  Hook from plugin formatter@acme-tools references ${user_config.*} in a shell-form command. The substituted value would be re-parsed by the shell. Use exec form instead — {"command": "<executable>", "args": ["${user_config.KEY}", ...]} — or read $CLAUDE_PLUGIN_OPTION_<KEY> from the hook's environment. Command: ./scripts/notify.sh ${user_config.webhook_url}
  ```


## PowerShell hooks

- On Windows, you can run individual hooks in PowerShell by setting `"shell": "powershell"` on a command hook. Claude
  Code auto-detects `pwsh.exe`, the PowerShell 7 and later executable, and falls back to `powershell.exe` for Windows
  PowerShell 5.1. [hooks › Windows PowerShell tool](https://code.claude.com/docs/en/hooks#windows-powershell-tool)

  ```json
  { "type": "command", "shell": "powershell", "command": "Write-Host 'File written'" }
  ```

- To reference the project root from a PowerShell shell-form command, write `${CLAUDE_PROJECT_DIR}` or
  `$env:CLAUDE_PROJECT_DIR`. Claude Code rewrites the `${CLAUDE_PROJECT_DIR}`, `${CLAUDE_PLUGIN_ROOT}` and
  `${CLAUDE_PLUGIN_DATA}` placeholders in a PowerShell shell-form command to PowerShell's `${env:NAME}` form, whether
  the hook is defined in `settings.json`, a plugin or a skill. PowerShell then resolves the value from the exported
  environment after parsing, so the placeholder works inside double-quoted strings but not inside single-quoted
  strings, where PowerShell never expands variables.
  [hooks › Reference scripts by path in PowerShell hooks](https://code.claude.com/docs/en/hooks#reference-scripts-by-path-in-powershell-hooks)
- Don't write the bare `$CLAUDE_PROJECT_DIR` spelling in a PowerShell hook. PowerShell parses it as an undefined local
  variable and resolves it to `$null`, which leaves the script path without its project-root prefix. Claude Code
  doesn't rewrite that form; it logs a warning in the debug log instead.
  [hooks › Reference scripts by path in PowerShell hooks](https://code.claude.com/docs/en/hooks#reference-scripts-by-path-in-powershell-hooks)

  ```json
  {
    "type": "command",
    "shell": "powershell",
    "command": "& \"$env:CLAUDE_PROJECT_DIR\\.claude\\hooks\\check.ps1\""
  }
  ```

- Set `CLAUDE_CODE_POWERSHELL_RESPECT_EXECUTION_POLICY` to `1` to stop Claude Code from passing
  `-ExecutionPolicy Bypass` when spawning PowerShell for tool calls, hooks and status line commands, and respect the
  machine's effective execution policy instead. By default Claude Code bypasses execution policy at process scope so
  `.ps1` scripts and module imports work on default-Restricted Windows installs. Process-scope bypass never overrides
  Group Policy `MachinePolicy` or `UserPolicy` regardless of this setting.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## HTTP hooks

- `type: "http"` hooks POST event data to an HTTP endpoint instead of running a shell command. The endpoint receives
  the same JSON that a command hook would receive on stdin, sent as the POST request body with
  `Content-Type: application/json`, and returns results through the response body using the same JSON output format as
  command hooks. Error handling differs from command hooks. They suit a web server, cloud function or external service
  handling hook logic, such as a team's shared audit service.
  [hooks-guide › HTTP hooks](https://code.claude.com/docs/en/hooks-guide#http-hooks),
  [hooks › Hook handler fields](https://code.claude.com/docs/en/hooks#hook-handler-fields)
  and [hooks › HTTP hook fields](https://code.claude.com/docs/en/hooks#http-hook-fields)
- Claude Code checks the response status as well as the body. On a 2xx status, return the appropriate
  `hookSpecificOutput` fields in the body to block a tool call. On any other status, or when the request fails, Claude
  Code reports a non-blocking error and lets the action continue, unless the hook is one whose failure blocks the
  action; to make a failed endpoint block the action, set `onFailure: "block"` on the hook.
  [hooks-guide › HTTP hooks](https://code.claude.com/docs/en/hooks-guide#http-hooks)
- In addition to the common fields, HTTP hooks accept these fields.
  [hooks › HTTP hook fields](https://code.claude.com/docs/en/hooks#http-hook-fields)

  | Field | Required | Description |
  | :- | :- | :- |
  | `url` | yes | URL to send the POST request to. If the [Bash sandbox](https://code.claude.com/docs/en/sandboxing) is on, add the URL's host to [`sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains) |
  | `headers` | no | Additional HTTP headers as key-value pairs. Values support environment variable interpolation using `$VAR_NAME` or `${VAR_NAME}` syntax. Only variables listed in `allowedEnvVars` are resolved |
  | `allowedEnvVars` | no | List of environment variable names that may be interpolated into header values. References to unlisted variables are replaced with empty strings. Required for any env var interpolation to work |
  | `onFailure` | no | Whether the action that triggered the hook goes ahead when the hook fails: `"continue"` or `"block"`. See [Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails) for `"block"` and for leaving the field unset |

- This handler, on `PreToolUse` with matcher `Bash`, sends each event to a service that checks the command,
  authenticating with a token from the `MY_TOKEN` environment variable.
  [hooks › HTTP hook fields](https://code.claude.com/docs/en/hooks#http-hook-fields)

  ```json
  {
    "type": "http",
    "url": "https://hooks.example.com/pre-tool-use",
    "timeout": 30,
    "headers": { "Authorization": "Bearer $MY_TOKEN" },
    "allowedEnvVars": ["MY_TOKEN"]
  }
  ```

## MCP tool hooks

- In addition to the common fields, `type: "mcp_tool"` hooks accept these fields.
  [hooks › MCP tool hook fields](https://code.claude.com/docs/en/hooks#mcp-tool-hook-fields)

  | Field | Required | Description |
  | :- | :- | :- |
  | `server` | yes | Name of a configured MCP server. For a [plugin-bundled server](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers), this is the scoped name `plugin:<plugin-name>:<server-name>`, such as `plugin:my-plugin:db`, not the bare server key |
  | `tool` | yes | Name of the tool to call on that server |
  | `input` | no | Arguments passed to the tool. String values support `${path}` substitution from the hook's [JSON input](https://code.claude.com/docs/en/hooks#common-input-fields), such as `"${tool_input.file_path}"` |
  | `onFailure` | no | `"continue"` or `"block"`. See [Block the action when a hook fails](https://code.claude.com/docs/en/hooks#block-the-action-when-a-hook-fails) |

  ```json
  {
    "type": "mcp_tool",
    "server": "my_server",
    "tool": "security_scan",
    "input": { "file_path": "${tool_input.file_path}" }
  }
  ```

  This hook, on `PostToolUse` with matcher `Write|Edit`, calls `security_scan` on `my_server` after each Write or
  Edit tool call and passes the edited file's path.
- To block an action or add context for Claude, have the MCP tool return a single text content item containing only a
  JSON output object. If the tool returns `isError: true`, the hook produces a non-blocking error and execution
  continues; to block the action instead, set `onFailure: "block"`. [hooks › How the tool's result is read](https://code.claude.com/docs/en/hooks#how-the-tools-result-is-read)
- If a hook error contains one of these messages, Claude Code couldn't read the tool's answer, so the hook gave no
  verdict. On `PreToolUse`, Claude Code refuses the tool call the hook was checking; on other events such as
  `UserPromptSubmit`, `PostToolUse`, and `Stop`, the error is non-blocking.
  [hooks › How the tool's result is read](https://code.claude.com/docs/en/hooks#how-the-tools-result-is-read)

  ```text
  MCP tool "security_scan" on server "my_server" gave no answer that could be read, because a message from the server was too large, so this hook gave no verdict. If this keeps happening, the tool must send a smaller answer.
  MCP tool "security_scan" on server "my_server" answered without its text, which happens when a result is too large, so this hook gave no verdict. If this keeps happening, the tool must send a smaller answer.
  ```

- If that error keeps appearing, return less data from the tool, or change the hook's `tool` or `input` so the
  answer is smaller.
  [hooks › How the tool's result is read](https://code.claude.com/docs/en/hooks#how-the-tools-result-is-read)
- On events where a hook can block or change the result, such as `PreToolUse` or `Stop`, Claude Code waits for a
  connecting server before it calls the tool, for at most `MCP_TIMEOUT` and within the hook's own `timeout`. On
  observational events, such as `Notification` or `SessionEnd`, it doesn't wait.
  [hooks › MCP tool hook fields](https://code.claude.com/docs/en/hooks#mcp-tool-hook-fields)
- A server showing the `cached` status connects when the hook calls its tool. If the server isn't connected at that
  point, the hook fails. The hook doesn't start an OAuth flow, so
  authenticate the server from `/mcp` first.
  [hooks › MCP tool hook fields](https://code.claude.com/docs/en/hooks#mcp-tool-hook-fields)
- `SessionStart` at launch, including with `--continue` or `--resume`, and every `Setup` event fire before the
  session's MCP servers are available to hooks. Claude Code skips their `mcp_tool` hooks without calling the tool, and
  the debug log records `mcp_tool hooks are not available for the 'SessionStart' hook event (no MCP client context)`,
  or the same message naming `Setup`. When `SessionStart` fires again later in the session, after `/clear` or a
  compaction, its `mcp_tool` hooks run. For anything the session needs at launch, use a `type: "command"` hook on
  `SessionStart` instead. [hooks › MCP tool hook fields](https://code.claude.com/docs/en/hooks#mcp-tool-hook-fields)

## Async hooks

- On most events, hooks block Claude's execution until they complete. For long-running tasks like deployments,
  test suites or external API calls, set `"async": true` to run the hook in the background while Claude continues
  working. Async hooks can't block or control Claude's behavior: response fields like `decision`, `permissionDecision`
  and `continue` have no effect, because the action they would have controlled has already completed.
  [hooks › Run hooks in the background](https://code.claude.com/docs/en/hooks#run-hooks-in-the-background)
- `"async": true` is only available on `type: "command"` hooks.
  [hooks › Configure an async hook](https://code.claude.com/docs/en/hooks#configure-an-async-hook)
- This `PostToolUse` handler, with matcher `Write|Edit`, runs a script in the background so Claude keeps working while
  it runs.
  [hooks › Run tests after file changes](https://code.claude.com/docs/en/hooks#run-tests-after-file-changes)

  ```json
  {
    "type": "command",
    "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/run-tests-async.sh",
    "args": [],
    "async": true
  }
  ```

- Once an async hook is running in the background, Claude Code doesn't enforce `timeout` on it. It still enforces
  `timeout` on a hook you run with `asyncRewake`.
  [hooks › Configure an async hook](https://code.claude.com/docs/en/hooks#configure-an-async-hook)
- Claude Code delivers an async hook's results only while the session runs. In non-interactive mode with the `-p`
  flag, it kills any async hook still running at teardown and finalizes it with outcome `cancelled`; if your hook's
  work must outlive a `claude -p` session, start a fully detached process from it.
  [hooks › Configure an async hook](https://code.claude.com/docs/en/hooks#configure-an-async-hook)
- When an async hook fires, Claude Code starts the hook process and immediately continues without waiting for it. The
  hook receives the same JSON input via stdin as a synchronous hook.
  [hooks › How async hooks execute](https://code.claude.com/docs/en/hooks#how-async-hooks-execute)
- After the background process exits, Claude Code delivers the `additionalContext` and `systemMessage` fields from the
  hook's JSON response to Claude on the next conversation turn, except for repeated `SessionStart` output (see the
  `SessionStart` bullet below); if the session is idle, the response waits until the next user
  interaction. Unlike a synchronous hook's `systemMessage`, neither field is shown to you. An `asyncRewake` hook that
  exits with code 2 wakes an idle session immediately. A `PostToolUse` async hook reports results
  to Claude through `additionalContext` in `hookSpecificOutput`.
  [hooks › Configure an async hook](https://code.claude.com/docs/en/hooks#configure-an-async-hook),
  [hooks › How async hooks execute](https://code.claude.com/docs/en/hooks#how-async-hooks-execute),
  [hooks › Limitations](https://code.claude.com/docs/en/hooks#limitations)
  and [hooks › Run tests after file changes](https://code.claude.com/docs/en/hooks#run-tests-after-file-changes)
- Print the JSON response alone on stdout or on one line of its own. When the response is the only text on stdout, it
  can span several lines, such as pretty-printed `jq` output. An async
  hook can also print other text to stdout when the response fits on one line by itself, for example with `jq -c`.
  [hooks › How async hooks execute](https://code.claude.com/docs/en/hooks#how-async-hooks-execute)
- Claude Code validates that JSON response against the same output schema as synchronous hooks, and drops any field
  whose value has the wrong type, such as a `systemMessage` that isn't a string, instead of delivering it. Run with
  `--debug` to see a warning naming each dropped field.
  [hooks › How async hooks execute](https://code.claude.com/docs/en/hooks#how-async-hooks-execute)
- Async hook completion notifications are suppressed by default. To see them, enable verbose mode with `Ctrl+O` or
  start Claude Code with `--verbose`.
  [hooks › How async hooks execute](https://code.claude.com/docs/en/hooks#how-async-hooks-execute)
- Each execution of an async hook creates a separate background process.
  [hooks › Limitations](https://code.claude.com/docs/en/hooks#limitations)
- An async `SessionStart` hook runs every time the event fires. Claude Code skips the hook's output when the
  `additionalContext` and `systemMessage` text matches what Claude last received from that hook, unless a synchronous
  `SessionStart` hook has added other text since. Claude Code delivers the text when it changes, and again the next
  time the hook runs after a compaction or `/clear`.
  [hooks › Limitations](https://code.claude.com/docs/en/hooks#limitations)

## The environment hook processes get

- A hook process inherits the parent environment. Claude Code removes variables from it, including these:
  [hooks › Environment variables a hook inherits](https://code.claude.com/docs/en/hooks#environment-variables-a-hook-inherits)
  - The `OTEL_*` exporter variables.
    [monitoring-usage › Administrator configuration](https://code.claude.com/docs/en/monitoring-usage#administrator-configuration)
    and [hooks › Environment variables a hook inherits](https://code.claude.com/docs/en/hooks#environment-variables-a-hook-inherits)
  - `CLAUDE_CODE_OAUTH_TOKEN`, which hooks from some official Anthropic plugins can get as `ANTHROPIC_AUTH_TOKEN`.
    [hooks › Environment variables a hook inherits](https://code.claude.com/docs/en/hooks#environment-variables-a-hook-inherits)
  - For most hooks, the variables that the environment scrub removes when you set `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB`
    to `1`.
    [hooks › Environment variables a hook inherits](https://code.claude.com/docs/en/hooks#environment-variables-a-hook-inherits)
- In a session that gets the HIPAA configuration, Claude Code also removes Anthropic credentials from the hook's
  environment: the credentials it uses to reach Anthropic, such as `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN`. It
  doesn't remove cloud provider or GitHub credentials.
  [hooks › Environment variables a hook inherits](https://code.claude.com/docs/en/hooks#environment-variables-a-hook-inherits)
  and [hipaa-setup › Anthropic credentials in commands, hooks, and MCP servers](https://code.claude.com/docs/en/hipaa-setup#anthropic-credentials-in-commands-hooks-and-mcp-servers)
- A `claude -p` run inside a hook or Bash command doesn't inherit `CLAUDE_CODE_OAUTH_TOKEN`, even with the scrub off.
  If the run fails with `Not logged in`, set a credential such as `ANTHROPIC_API_KEY` in that hook or command.
  [env-vars › What the subprocess environment scrub removes](https://code.claude.com/docs/en/env-vars#what-the-subprocess-environment-scrub-removes)
- `$CLAUDE_CODE_REMOTE` is `"true"` in remote web environments and not set in the local CLI.
  [hooks › Hook handler fields](https://code.claude.com/docs/en/hooks#hook-handler-fields)
- `CLAUDECODE` is set to `1` in subprocesses Claude Code spawns, including hook commands. IDE extensions also set it
  in their integrated terminals. To check whether the current process was spawned directly by a tool call or hook,
  rather than inside a stdio MCP server that Claude Code started, use `CLAUDE_CODE_CHILD_SESSION` instead.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_CHILD_SESSION` is set to `1` in subprocesses Claude Code spawns via the Bash, PowerShell and Monitor
  tools, hook commands and status line commands. It is not set for stdio MCP server subprocesses.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_SESSION_ID` is set automatically to the current session ID in Bash and PowerShell tool subprocesses,
  hook command subprocesses and stdio MCP server subprocesses. For Bash, PowerShell and hooks it matches the
  `session_id` field in the hook JSON input and is updated on `/clear`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_BRIDGE_SESSION_ID` is set automatically in Bash tool and hook command subprocesses while the session
  has an active Remote Control connection, and removed when the connection ends. Its value is the session's ID in
  `session_` form, the same identifier that appears in the session's `claude.ai/code` URL. In cloud sessions, read
  `CLAUDE_CODE_REMOTE_SESSION_ID` instead. [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_EFFORT` is set automatically in Bash tool subprocesses and hook commands to the effort level in effect when
  the subprocess starts: `low`, `medium`, `high`, `xhigh` or `max`. It matches the `effort.level` field passed to
  hooks, and is only set when the current model supports the effort parameter.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_PID` is Claude Code's own process ID, set in the subprocesses it spawns: Bash and PowerShell tool commands
  and hook commands. Read it from your own scripts to identify or signal the parent Claude Code process deliberately.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_MESSAGING_SOCKET` is set by Claude Code, not by you: in sessions that bind an inbox socket, Claude Code
  exports that socket's path to hooks and Bash commands when it binds the socket, and in a session that starts with
  messaging on it binds the socket before any hook runs, including `SessionStart`. Each session exports its own
  socket, and settings `env` blocks can't set it.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
  and
  [cross-session-messaging › The session's inbox socket](https://code.claude.com/docs/en/cross-session-messaging#the-sessions-inbox-socket)
- `CLAUDE_CODE_MESSAGING_TOKEN` is set by Claude Code, not by you: in sessions that bind an inbox socket, Claude Code
  exports this per-session token to hooks and Bash commands alongside `CLAUDE_CODE_MESSAGING_SOCKET`. A script posting
  to the socket can send `{"type":"auth","token":"<token>"}` as its first line to prove it belongs to the session. On
  native Windows, Claude Code requires this line and closes any connection that doesn't open with a valid one. Claude
  Code closes a connection that hasn't sent a complete line within 30 seconds. Each session exports its own token, and
  settings `env` blocks can't set it.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
  and
  [cross-session-messaging › The session's inbox socket](https://code.claude.com/docs/en/cross-session-messaging#the-sessions-inbox-socket)
- When no `crossSessionInbound` value applies (that setting chooses what a session does with messages arriving from
  your other sessions), Claude Code delivers a message it verifies came from the session's own child processes, such
  as a hook or Bash command posting back to its own session's socket. On Linux, including WSL 2, it verifies by
  process evidence even for a child that has exited; on macOS only while the posting process is still running; in a
  container where Claude Code runs as process ID 1, and on native Windows, it has no process evidence. Where process
  evidence is missing, it instead verifies a child that sent `CLAUDE_CODE_MESSAGING_TOKEN` in the auth line that
  opened its connection, and on native Windows the token is the only way. When it can verify neither way, it treats
  the message like any other that asserts no permission class, so a session that bypasses permission prompts holds it
  for your approval.
  [cross-session-messaging › The session's inbox socket](https://code.claude.com/docs/en/cross-session-messaging#the-sessions-inbox-socket)
- `CLAUDE_CODE_SHELL_PREFIX` is a command prefix that wraps shell commands Claude Code spawns, including hook
  commands. PowerShell hooks and exec-form hooks run without the prefix. The wrapper receives the command line as a
  single shell-quoted argument in `$1`, so it must re-evaluate `$1` with a shell, for example `exec bash -c "$1"`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- On Linux and WSL, setting `CLAUDE_CODE_TOOL_MEMORY_LIMIT` to a size such as `4G` caps the memory that Bash,
  PowerShell, and Monitor tool commands can use. Claude Code can also count other kinds of processes it starts against
  the same limit, and `hooks` (hook commands) is one of the kinds. Set `CLAUDE_CODE_TOOL_MEMORY_CGROUP_EXCLUDE` to a
  comma-separated list of the kinds to exempt from the cap; Claude Code applies the cap to every kind not on your
  list. Set it to `none` to cap every kind, or to `all-new` to cap only Bash, PowerShell, and Monitor tool commands.
  When the variable is unset, Claude Code takes the set of other capped kinds from configuration Anthropic delivers
  from the server, and that set can change over time, so set the variable when you need a set that doesn't change.
  Even with every kind capped, Claude Code excludes from the cap a hook that can block or change the outcome of an
  action, and any MCP server that such a hook calls, so the kernel killing a permission-gating hook can't allow the
  action it was blocking.
  [tools-reference › Memory limit on Linux and WSL](https://code.claude.com/docs/en/tools-reference#memory-limit-on-linux-and-wsl)

## Security practices

- Keep these practices in mind when writing hooks:
  [hooks › Security best practices](https://code.claude.com/docs/en/hooks#security-best-practices)
  - Validate and sanitize inputs: never trust input data blindly
  - Always quote shell variables: use `"$VAR"` not `$VAR`
  - Block path traversal: check for `..` in file paths
  - Use absolute paths: specify full paths for scripts
  - Skip sensitive files: avoid `.env`, `.git/`, keys, etc.
