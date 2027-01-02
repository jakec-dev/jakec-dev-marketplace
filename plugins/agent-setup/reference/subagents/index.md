# Subagents reference

What Claude Code does with subagents: where their definitions live, how they are written, chosen, invoked and run,
what they can do and see, and how to turn them off or find out why one isn't working.

## Contents

- [Key facts](#key-facts)
- [Topics](#topics)

## Key facts

- Frontmatter field names must match the reference table exactly, camelCase included; Claude Code ignores a field it
  doesn't recognize without reporting an error, and `claude --debug` logs `does not recognize or apply` for a misspelled
  top-level field in a subagent that loaded.
  See [frontmatter.md › Frontmatter fields](frontmatter.md).
- Claude Code skips a project, user, managed or `--add-dir` agent file when it has no
  `name`, no `description`, YAML that doesn't parse, an opening `---` that isn't the first line, or a `name` that
  starts with `-`, contains `:` or is over 256 characters.
  See [troubleshooting.md › Files that do not load](troubleshooting.md).
- Two files under the same `.claude/agents/` directory, subfolders included, with the same `name` load only one.
  See [placing.md › Project and user directories](placing.md).
- Plugin agents ignore `permissionMode`, `mcpServers`, `initialPrompt` and `hooks`.
  See [frontmatter.md › Frontmatter fields](frontmatter.md) and [frontmatter.md › Plugin agents](frontmatter.md).
- With nothing configured, a subagent other than `web-fetch` that Claude spawns from the main conversation runs in the
  background, and a background subagent loses most built-in tools outside a fixed set, even one listed in `tools`, with
  no error unless the list resolves to nothing; forks and resumed foreground subagents keep their tools.
  See [tools.md › Available tools](tools.md) and [running.md › Permissions, tools and results of background
  subagents](running.md).
- An `Agent(type)` list in `tools` restricts spawning only for an agent run as the main thread with `--agent`; in a
  subagent definition the types in parentheses are ignored.
  See [tools.md › Restricting which subagents can be spawned](tools.md).
- `CLAUDE_CODE_SUBAGENT_MODEL` is only a default: a per-invocation model and the definition's `model` field,
  including `inherit`, take precedence unless `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` is set.
  See [models.md › Choosing the model](models.md) and [models.md › Running every subagent on one model](models.md).
- A subagent's `permissionMode` is ignored while the main conversation is in `bypassPermissions`, `acceptEdits` or
  auto mode, plan mode keeps it in plan mode unless it runs as an agent team teammate, and `bypassPermissions` takes
  effect only when the main conversation is in it.
  See [tools.md › Permission modes](tools.md).
- An agent file under an `--add-dir` directory, and any agent file in a session started with
  `--disable-slash-commands`, needs a restart for a change to load.
  See [placing.md › Live reload and restarts](placing.md).
- Write `autoCompactWindow` as a plain integer of `100000` or more, such as `200000`; `claude --debug` logs
  `invalid autoCompactWindow` for a value Claude Code ignored.
  See [context.md › Auto-compaction](context.md).
- `memory` makes Claude Code add Read, Write and Edit to the subagent's tools, and they work outside the memory
  directory too; to remove one, list it in `disallowedTools`.
  See [context.md › Persistent memory](context.md).
- Write `cacheTtl` inside the `experimental` map, not at the top level of the frontmatter.
  See [frontmatter.md › Frontmatter fields](frontmatter.md).

## Topics

- [placing.md](placing.md): deciding where a subagent definition lives and how it is identified (scopes and priority,
  nested and recursive directories, names and clashes, `--add-dir`, managed and plugin agents and scoped names, the
  manifest `agents` key, `--agents` JSON and its file form, live reload and restarts, worktree read-through, `/cd`,
  `/agents`)
  - Scopes and priority (17-29)
  - Project and user directories (31-51)
  - Plugin agents (53-92)
  - The `--agents` flag (94-129)
  - Managed subagents (131-137)
  - Directories added with `--add-dir` (139-164)
  - Worktrees and `/cd` (166-174)
  - Live reload and restarts (176-187)
  - `/agents` (189-195)
  - Not stated by the documentation (197-202)

- [frontmatter.md](frontmatter.md): writing a definition (file format, the body as system prompt, every frontmatter
  field, the plugin-agent subset, the `skills` field, `--append-subagent-system-prompt`, `${...}` in plugin agents,
  colours)
  - File format (14-37)
  - Frontmatter fields (39-84)
  - Plugin agents (86-105)
  - Preloaded skills (107-127)
  - Colours (129-135)
  - Not stated by the documentation (137-143)

- [invoking.md](invoking.md): how Claude chooses a subagent and how to invoke one (descriptions and their token budget,
  built-in subagents, natural language, @-mentions, `--agent` and the `agent` setting and resume, subagent names,
  reusing a definition for an agent team teammate)
  - How Claude chooses (17-37)
  - Built-in subagents (39-92)
  - Invoking one yourself (94-123)
  - Running the whole session as a subagent (125-168)
  - Subagent names (170-187)
  - Agent team teammates (189-229)
  - Resumed sessions (231-239)
  - Not stated by the documentation (241-248)

- [tools.md](tools.md): controlling what a subagent can do (available tools and their filters, `tools` and
  `disallowedTools`, MCP entries, inline `mcpServers` and their trust rule, `Agent(type)` allowlists, Agent tool
  resolution, permission modes and auto mode, the sandbox, the WebSearch limit)
  - Available tools (19-46)
  - Restricting tools (48-74)
  - MCP tool entries (76-102)
  - How the Agent tool resolves a subagent's tools (104-115)
  - Restricting which subagents can be spawned (117-132)
  - Scoping MCP servers to a subagent (134-158)
  - Trust for inline MCP servers (160-180)
  - Permission modes (182-206)
  - Auto mode (208-223)
  - Sandbox (225-227)
  - WebSearch limit (229-231)

- [models.md](models.md): choosing a subagent's model, effort and prompt cache lifetime (`model` and its resolution
  order, `CLAUDE_CODE_SUBAGENT_MODEL` and `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`, aliases, allowlist substitution, thinking,
  `effort` and its cap, the advisor, model switches, the cache bucket and TTL)
  - Choosing the model (14-40)
  - Running every subagent on one model (42-56)
  - Effort (58-68)
  - Thinking and the advisor (70-80)
  - Model switches (82-92)
  - Prompt cache lifetime (94-115)

- [running.md](running.md): running subagents in the foreground or background (the background default, waiting,
  permission prompts, results and notifications, the panel and `/tasks`, nesting depth, the concurrency limit,
  background commands and monitors, `-p` runs and budgets, VS Code, compaction, resume and branch, output scanning)
  - Foreground and background (21-36)
  - Letting Claude wait (38-60)
  - Permissions, tools and results of background subagents (62-85)
  - The panel, `/tasks` and the agent map (87-112)
  - Moving to the background and stopping (114-141)
  - Nesting depth (143-173)
  - Concurrent subagent limit (175-187)
  - Background commands and monitors (189-207)
  - Compaction, resume and branch (209-228)
  - `claude -p` runs and budgets (230-261)
  - Environment variables (263-277)
  - Output scanning (279-301)

- [context.md](context.md): knowing what a subagent sees and keeps (startup context, state that never reaches it,
  persistent `memory`, resuming and `SendMessage`, names after a restart, transcripts, auto-compaction and its window)
  - What loads at startup (15-45)
  - Persistent memory (47-84)
  - Resuming and SendMessage (86-139)
  - Names after a restart (141-151)
  - Transcripts (153-169)
  - Auto-compaction (171-215)
  - Not stated by the documentation (217-230)

- [forking.md](forking.md): running a forked subagent (what a fork inherits, `/subtask`, Claude and `/btw`, steering
  from the panel, how forks differ, turning fork mode off)
  - What a fork is (15-19)
  - Starting a fork (21-27)
  - Forking from /btw (29-31)
  - Observing and steering forks (33-51)
  - How forks differ from other subagents (53-65)
  - Turning fork mode off (67-73)
  - Not stated by the documentation (75-79)

- [isolation.md](isolation.md): isolating a subagent's edits (working directory, `isolation: worktree`, enforcement
  checks and the messages for blocked commands and paths, `worktree.baseRef`, `.worktreeinclude`, sparse paths, cleanup
  and locks, refused worktrees, the write block, `EnterWorktree` and `ExitWorktree`, `/rewind`)
  - Working directory (20-33)
  - Run a subagent in a worktree (35-62)
  - Enforcement checks (64-89)
  - Blocked commands (91-111)
  - Paths that cannot be safely resolved (113-150)
  - Base branch (152-177)
  - Files and directories in the worktree (179-203)
  - Cleanup (205-233)
  - Refused worktrees (235-271)
  - Entering and leaving worktrees (273-281)
  - Rewinding subagent edits (283-291)

- [excluding.md](excluding.md): disabling or restricting subagents (`Agent(...)` deny rules, input-parameter rules,
  removing built-in agents, `--bare`, `CLAUDE_CODE_SIMPLE`, `--safe-mode`, `strictPluginOnlyCustomization.agents`,
  `disableSideloadFlags`)
  - Deny a subagent or the Agent tool (14-51)
  - Match an Agent call by input parameter (53-70)
  - Remove built-in subagents (72-82)
  - Bare and safe mode (84-106)
  - Managed settings (108-131)
  - Not stated by the documentation (133-143)

- [troubleshooting.md](troubleshooting.md): checking why a subagent doesn't load, launch or behave (skipped files,
  `claude plugin validate`, the debug log, error messages, API errors, teammates launched instead, `/context`)
  - Files that do not load (15-50)
  - Launched as a teammate (52-82)
  - Launch and startup errors (84-209)
  - API errors and model IDs (211-281)
  - Auto mode and subagents (283-298)
  - Seeing subagents in a session (300-304)

- [observing.md](observing.md): observing subagents in output, telemetry and gateways (stream-json subagent messages,
  OpenTelemetry attributes and events, gateway headers)
  - Seeing subagents in stream-json output (12-44)
  - Seeing subagents in OpenTelemetry (46-134)
  - Seeing subagents in gateway headers (136-160)
