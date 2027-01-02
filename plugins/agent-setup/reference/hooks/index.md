# Hooks reference

What Claude Code does with hooks: where they are defined, how an entry is written, what each event receives and can
return, how to turn hooks off, and how to find out why one didn't run.

## Contents

- [Key facts](#key-facts)
- [Topics](#topics)

## Key facts

- A `PreToolUse` hook that exits 0 with no output doesn't approve the call: the normal permission flow still applies.
  A hook's `"allow"` doesn't bypass deny rules, and a matching ask rule still prompts.
  See [input-output.md › Exit codes](input-output.md) and
  [tool-events.md › Hook decisions and permission rules](tool-events.md).
- Among exit codes, only 2 blocks. On most events, exit code 1, a timeout or a script that can't start is a non-blocking
  error and the action proceeds, so a hook meant to enforce a policy must use `exit 2`, and set `"onFailure": "block"`
  on a `command`, `http` or `mcp_tool` hook for its failures to block too.
  See [input-output.md › Exit codes](input-output.md) and [input-output.md › Block the action when a hook
  fails](input-output.md).
- `additionalContext` and `permissionDecision` belong inside `hookSpecificOutput`; at the top level Claude Code ignores
  them without reporting an error.
  See [troubleshooting.md › Hook JSON has no effect](troubleshooting.md).
- Unless the hook is async, stdout that isn't wrapped in `{` and `}`, such as a shell profile's unconditional `echo`
  before the JSON, is treated as plain text and the JSON is ignored; on exit 0 nothing shows in the transcript.
  See [troubleshooting.md › Hook JSON has no effect](troubleshooting.md).
- Matchers are case-sensitive, and a matcher of only letters, digits, `_`, `-`, spaces, `,` and `|` is compared as an
  exact string, so `mcp__memory` matches no tool; write `mcp__memory__.*`.
  See [configuring.md › Matching MCP tools](configuring.md) and
  [troubleshooting.md › A hook never fires](troubleshooting.md).
- A `matcher` on an event without matcher support is silently ignored, and a hook with `if` set on an event other than
  `PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PermissionRequest`, `PermissionDenied` or `PreSkillShellCommand`
  never runs.
  See [configuring.md › Matchers](configuring.md) and
  [configuring.md › Handler types and common fields](configuring.md).
- A `matcher` that is a JSON array never fires; under `PreToolUse`, `PermissionRequest` or `PreSkillShellCommand`, none
  of that file's other hooks load either.
  See [troubleshooting.md › Check that a hook loaded](troubleshooting.md).
- Hooks go under the `"hooks"` key of a settings file; only plugins load a separate `hooks/hooks.json`, and a plugin's
  hooks file without the top-level `"hooks"` wrapper fails to load.
  See [troubleshooting.md › Check that a hook loaded](troubleshooting.md) and
  [placing.md › Plugin manifest and marketplace entry hooks](placing.md).
- A `-p` or SDK session treats the folder as trusted, so hooks committed in a repository's `.claude/settings.json` run
  in a folder you've never trusted.
  See [excluding.md › Workspace trust](excluding.md).
- `disableAllHooks` is read after settings precedence, so a project's `false` overrides your user `true`; to turn hooks
  off for one run, pass `--settings '{"disableAllHooks": true}'`.
  See [excluding.md › Turning all hooks off](excluding.md).
- `updatedInput` replaces the entire input object, so include unchanged fields alongside modified ones.
  See [tool-events.md › PreToolUse](tool-events.md).
- A Stop hook that blocks should check `stop_hook_active` and exit early when it is `true`; after stop hooks have
  continued the turn eight times in a row with no tool call from Claude in between, Claude Code overrides the next block
  and ends the turn.
  See [troubleshooting.md › Stop hook hits the block cap](troubleshooting.md) and [events.md › Stop](events.md).
- In shell form, wrap each path placeholder such as `${CLAUDE_PLUGIN_ROOT}` in double quotes, or set `args` to run
  the command in exec form with no shell.
  See [configuring.md › Command hooks: exec form and shell form](configuring.md).

## Topics

- [placing.md](placing.md): deciding where a hook is defined and what it applies to (settings locations and merging,
  managed and server-managed delivery, plugin `hooks/hooks.json`, manifest and marketplace `hooks`, skill and subagent
  frontmatter, path placeholders, worktrees and `/cd`, when edits take effect)
  - Settings locations and merging (17-72)
  - Managed and server-managed delivery (74-127)
  - Plugin hooks (129-200)
  - Plugin manifest and marketplace entry hooks (202-267)
  - Plugin paths, data and updates (269-312)
  - Skill and subagent frontmatter (314-358)
  - Path placeholders, worktrees and `/cd` (361-415)
  - When edits take effect (417-422)
  - Not stated by the documentation (424-431)

- [configuring.md](configuring.md): writing a hook's settings entry (structure, matchers including MCP tools, `if`,
  handler types and fields, exec and shell form, PowerShell, timeouts, async hooks, the environment hook processes get,
  security practices)
  - Structure of an entry (22-140)
  - Matchers (142-227)
  - Matching MCP tools (229-270)
  - Filtering with `if` (272-312)
  - Handler types and common fields (314-351)
  - Command hooks: exec form and shell form (353-434)
  - Plugin options and path placeholders in hook commands (436-461)
  - PowerShell hooks (464-499)
  - HTTP hooks (501-538)
  - MCP tool hooks (540-592)
  - Async hooks (594-653)
  - The environment hook processes get (655-739)
  - Security practices (741-749)

- [prompt-and-agent.md](prompt-and-agent.md): writing a prompt or agent hook (supported events, configuration, response
  schema, model)
  - Supported events (13-32)
  - Prompt hooks (34-102)
  - Response schema (104-149)
  - Agent hooks (151-193)
  - Not stated by the documentation (195-199)

- [input-output.md](input-output.md): reading a hook's input and returning its result (common input fields, exit codes,
  failure handling (`onFailure`), stdout and stderr, JSON output, `additionalContext`, `systemMessage`, terminal
  notifications, HTTP responses, combining results)
  - Input (23-94)
  - Exit codes (96-205)
  - Hooks that start a background process (207-234)
  - Block the action when a hook fails (236-306)
  - Exit code 2 behavior per event (308-358)
  - Plain text and JSON on stdout (360-384)
  - JSON output (386-444)
  - Add context for Claude (446-494)
  - Terminal notifications (496-535)
  - Get terminal notifications inside tmux or GNU screen (537-546)
  - HTTP hooks (548-564)
  - Decision control (566-622)
  - Combining results from several hooks (624-656)
  - Timeouts (658-670)

- [tool-events.md](tool-events.md): hooking a tool call (PreToolUse and per-tool input, defer, PermissionRequest and
  permission updates, PostToolUse, PostToolUseFailure, PostToolBatch, PermissionDenied, and how hook decisions meet
  permission rules, modes, auto mode and mods)
  - PreToolUse (22-663)
  - PermissionRequest (665-889)
  - PostToolUse (891-1060)
  - PostToolUseFailure (1062-1137)
  - PostToolBatch (1139-1211)
  - PermissionDenied (1213-1293)
  - Hook decisions and permission rules (1295-1309)
  - Hook decisions and permission modes (1311-1347)
  - Auto mode and hooks (1349-1384)
  - Mods and hooks (1386-1440)
  - IDE tools in hooks (1442-1475)
  - Code Mode and hooks (1477-1531)
  - Not stated by the documentation (1533-1544)

- [events.md](events.md): hooking every other event (the lifecycle and cadence, and for each non-tool event when it
  fires, its matcher, input and output)
  - Lifecycle and cadence (38-107)
  - SessionStart (109-305)
  - Setup (307-353)
  - UserPromptSubmit (355-460)
  - UserPromptExpansion (462-489)
  - PreSkillShellCommand (491-597)
  - MessageDisplay (599-724)
  - SubagentStart (726-804)
  - SubagentStop (806-848)
  - TaskCreated (850-895)
  - TaskCompleted (897-945)
  - Stop (947-1047)
  - StopFailure (1049-1067)
  - Interrupt (1069-1119)
  - TeammateIdle (1121-1159)
  - Notification (1161-1332)
  - ConfigChange (1334-1429)
  - CwdChanged (1431-1501)
  - DirectoryAdded (1503-1548)
  - FileChanged (1550-1665)
  - WorktreeCreate (1667-1776)
  - WorktreeRemove (1778-1849)
  - PreCompact (1851-1879)
  - PostCompact (1881-1899)
  - PreModelSwitch (1901-2107)
  - PostModelSwitch (2109-2169)
  - SessionEnd (2171-2219)
  - Elicitation (2222-2406)
  - ElicitationResult (2408-2488)
  - Not stated by the documentation (2490-2499)

- [excluding.md](excluding.md): turning hooks off or restricting them (`disableAllHooks`, `allowManagedHooksOnly`, HTTP
  allowlists, `strictPluginOnlyCustomization.hooks`, workspace trust, `--bare`, `--safe-mode`, the sandbox boundary,
  reviewing plugins)
  - Turning all hooks off (19-75)
  - Restricting hooks to managed ones (77-136)
  - HTTP hook allowlists (138-183)
  - Workspace trust (185-219)
  - Subagent frontmatter hooks and trust (221-232)
  - Session flags and environment variables (234-283)
  - The sandbox boundary (285-307)
  - Reviewing a plugin's hooks (309-323)
  - Not stated by the documentation (325-338)

- [troubleshooting.md](troubleshooting.md): checking whether a hook runs and why not (`/hooks`, the debug log, error
  notices, validation, plugin hook errors, OpenTelemetry hook events)
  - Check that a hook loaded (22-70)
  - See what a hook did (72-131)
  - A hook never fires (133-154)
  - Hook error notices (156-228)
  - Hooks failing on Windows (230-264)
  - Hook JSON has no effect (266-298)
  - PostToolUse after an interrupt (300-317)
  - Stop hook hits the block cap (319-336)
  - Limitations (338-345)
  - Plugin hooks (347-423)
  - Hooks and worktrees (425-442)
  - Trust and skipped hooks (444-451)
  - OpenTelemetry hook events and spans (453-566)
