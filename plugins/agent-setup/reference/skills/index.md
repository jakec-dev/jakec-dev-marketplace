# Skills reference

What Claude Code does with skills and custom commands: where they live, how they are written, invoked and loaded,
and how to turn them off or find out why one isn't working.

## Contents

- [Key facts](#key-facts)
- [Topics](#topics)

## Key facts

- A skill is a folder holding `SKILL.md`; a skill file at `.claude/skills/name.md` doesn't appear in `/skills`.
  See [troubleshooting.md › Check that the skill loaded](troubleshooting.md).
- Claude Code ignores a frontmatter field it doesn't recognise, without an error; names must match exactly.
  See [frontmatter.md › Format and parsing](frontmatter.md).
- Frontmatter is read only when `---` is the file's first line; YAML that doesn't parse loads the skill with no fields.
  See [frontmatter.md › Format and parsing](frontmatter.md).
- By default the combined `description` and `when_to_use` text of each skill is cut at 1,536 characters in the
  listing; put the key use first.
  See [loading.md › The listing's budget](loading.md).
- By default the listing gets 1% of the context window; over it, the least-used skills lose their descriptions and
  keep only their names, so Claude is less likely to choose them.
  See [loading.md › The listing's budget](loading.md).
- `disable-model-invocation: true` keeps the description out of context and stops Claude invoking the skill on its own;
  it also stops the skill being preloaded into a subagent or run when a session-scoped scheduled task fires with it as
  the prompt.
  See [invoking.md › Who can invoke](invoking.md) and [frontmatter.md › Fields](frontmatter.md).
- With `user-invocable: false` you can't run the skill with `/name`, but Claude can still invoke it.
  See [invoking.md › Who can invoke](invoking.md).
- A `/name` after plain text, as a separate word with no punctuation attached, doesn't run the skill: Claude can run
  it while responding, and judges from your wording whether you asked it to.
  See [invoking.md › Where the name goes](invoking.md).
- Claude is told to run a `verify` or `simplify` skill before each commit, except for docs or tests, when at session
  start the skill, or a `.claude/commands/` file of that name, loads from the enterprise, personal or project location,
  Claude can invoke it, and `includeGitInstructions` is on. Plugin, bundled and claude.ai skills don't count.
  See [invoking.md › Checks before each commit](invoking.md).
- `allowed-tools` restricts nothing; it pre-approves tools, and in the main conversation the grant clears at your next
  message after the invoking turn.
  See [permissions.md › Pre-approving tools with `allowed-tools`](permissions.md).
- A skill's `model` sets the turn's model when you run the skill with `/name`; when Claude runs it, the session keeps
  its model. With `context: fork`, it is the forked subagent's model.
  See [frontmatter.md › Fields](frontmatter.md).
- An indexed placeholder such as `$2` with no argument stays in the content unchanged and doesn't count as receiving
  one, so if no other placeholder receives an argument, `ARGUMENTS: <value>` is appended. Write `\$1.00` for a literal
  dollar amount.
  See [writing.md › Arguments](writing.md) and [writing.md › Escaping and literal text](writing.md).
- In a plugin skill, `${CLAUDE_PLUGIN_ROOT}` and `${CLAUDE_PLUGIN_DATA}` aren't in the environment of commands Claude
  runs through the Bash tool; write the `${...}` reference in the skill's content, where Claude Code substitutes it.
  See [writing.md › Plugin skills](writing.md).
- An invoked skill's content stays in context but Claude Code doesn't re-read the file on later turns, so write
  guidance that applies throughout a task as standing instructions.
  See [loading.md › Invoked skill content](loading.md).
- Auto-compaction keeps the first 5,000 tokens of each skill's latest invocation, 25,000 in all, filled from the most
  recently invoked; older skills can drop out. Put the most important instructions near the top.
  See [loading.md › After compaction](loading.md).
- A `.claude/skills/` below the start directory loads when Claude reads or edits a file there, or on `/add-dir`, and
  stays for the rest of the session. While the sandbox is on, and until you restart after turning it off, a file there
  doesn't load it.
  See [loading.md › Skills found during a session](loading.md).
- Outside bare mode, an edit to a skill on disk applies in the current session; if a new skill doesn't appear, run
  `/reload-skills`. A skill from a directory added with `--add-dir` is watched too, but that directory's commands and
  agents aren't.
  See [loading.md › Changes on disk](loading.md).
- Inline `` !`command` `` runs only at the start of a line or after whitespace; after any other character, as in
  `` KEY=!`cmd` ``, it stays literal text and the command doesn't run.
  See [dynamic-context.md › Syntax](dynamic-context.md).
- A failed `` !`command` `` aborts the whole invocation. With the default `bash` shell, any non-zero exit fails,
  except exit 1 from `grep`, `rg`, `egrep`, `fgrep`, `find`, `diff`, `test`, `[`, `git diff` and `git grep`; exit 2
  or higher always fails. Append `|| true` to any other command you expect to exit non-zero.
  See [dynamic-context.md › Failures](dynamic-context.md).
- Injected commands never prompt: outside auto mode, any check result other than allow aborts the invocation, so
  pre-approve an unmatched command with `allowed-tools`.
  See [dynamic-context.md › Permission checks](dynamic-context.md).
- A `context: fork` skill's subagent doesn't see the conversation, so its content must be a task that stands alone.
  See [forking.md › What `context: fork` does](forking.md).
- A `context: fork` skill runs in the background unless it sets `background: false`, or runs in the VS Code chat panel,
  with `-p` or with the SDK, with `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1`, while an earlier run of it is going, or when
  a session-scoped scheduled task fires with it as the prompt. An agent in a dynamic workflow that invokes one waits for
  its result.
  See [forking.md › Background or foreground](forking.md).
- A backgrounded fork runs with the narrower tool set that applies to background subagents, because the exemption
  for forks of the conversation doesn't cover it; `background: false` keeps the full tool set.
  See [forking.md › Tools in a background fork](forking.md).
- `paths` patterns are relative to the session's primary working directory, so a skill doesn't activate for files
  outside it, such as a sibling worktree: start or `/cd` there, or after `/add-dir` have Claude `cd` there too. For a
  subagent's work, or outside a Git repository, they are relative to Claude's current directory.
  See [frontmatter.md › Fields](frontmatter.md) and [troubleshooting.md › Skill not triggering](troubleshooting.md).
- Skills stack at the start of a message only at the terminal prompt, the first and up to five more; through `claude -p`
  or the Agent SDK, only the first loads and the rest of the line becomes its arguments.
  See [invoking.md › Where the name goes](invoking.md).
- Same name: enterprise beats personal beats project; your skill replaces a bundled command, but not its aliases,
  and not a command whose name is reserved, such as `ship`, `ship-local` or `steward` where `/ship` is available.
  See [placing.md › Skills that share a name](placing.md).

## Topics

- [placing.md](placing.md): deciding where a skill or command file goes and what it is called (locations, nested and
  monorepo directories, worktrees, symlinks, reserved names, refused characters in names, name clashes, the
  added-directory prefix, command names, plugin skill layout, recorded `/run` and `/verify` recipes)
  - Locations (23-87)
  - Command files (89-107)
  - Monorepos, nested directories and worktrees (109-133)
  - Reserved names (135-177)
  - Refused characters in names (179-221)
  - Skills that share a name (223-239)
  - Run a same-named skill from an added directory (241-249)
  - Synced skills that share a name (251-265)
  - Command names (267-303)
  - Skills from MCP servers (305-320)
  - Plugin skill layout (322-372)
  - Recorded run and verify recipes (374-401)
  - Not stated by the documentation (403-410)

- [frontmatter.md](frontmatter.md): writing a skill's frontmatter (every field, parsing, booleans, the spec subset for
  claude.ai and the API, `model` and `effort` interactions including the forked subagent's model, frontmatter `hooks`)
  - Format and parsing (16-46)
  - Fields (48-88)
  - Model (90-118)
  - Effort (120-137)
  - Hooks (139-214)
  - Outside Claude Code (216-248)
  - Not stated by the documentation (250-264)

- [writing.md](writing.md): writing a skill's body (content types, conciseness, supporting files, string substitutions,
  arguments, escaping, bundled scripts, plugin skill variables and `user_config`, `ultrathink`, clarifying questions in
  auto mode)
  - Content types (20-57)
  - Conciseness (59-66)
  - Supporting files (68-92)
  - String substitutions (94-128)
  - Arguments (130-173)
  - Escaping and literal text (175-188)
  - Bundled scripts (190-205)
  - Plugin skills (207-226)
  - Deeper reasoning (228-239)
  - Clarifying questions in auto mode (241-245)
  - Not stated by the documentation (247-266)

- [dynamic-context.md](dynamic-context.md): injecting shell output into a skill (`` !`cmd` `` and ```` ```! ```` blocks,
  the `shell` field, how commands run, failures, permission checks, `disableSkillShellExecution`)
  - Syntax (16-51)
  - How commands run (53-119)
  - Failures (121-168)
  - Permission checks (170-202)
  - Turning it off (204-221)
  - Not stated by the documentation (223-239)

- [invoking.md](invoking.md): controlling and making invocation (who can invoke, where the name goes, stacking, the
  Skill tool, scheduled tasks and `/loop`, monitors started by a skill, the commit-time `verify` and `simplify`
  instruction and the git-instruction switches, the bundled `/claude-api` subcommands, `-p`, GitHub Actions)
  - Who can invoke (18-55)
  - Where the name goes (57-96)
  - Which session a typed skill reaches (98-107)
  - Scheduled runs with /loop (109-121)
  - Monitors started by a skill (123-128)
  - Checks before each commit (130-148)
  - Bundled `/claude-api` skill (150-172)
  - Non-interactive runs (174-226)
  - Not stated by the documentation (228-237)

- [permissions.md](permissions.md): tools during a skill and permission rules on skills (`allowed-tools`,
  `disallowed-tools`, workspace trust, `allowManagedPermissionRulesOnly`, pre-approval lost under the
  `strictPluginOnlyCustomization` hooks lock, `Skill(...)` rules, `UserPromptExpansion` and `PreToolUse`)
  - Pre-approving tools with `allowed-tools` (18-44)
  - Removing tools with `disallowed-tools` (46-53)
  - Workspace trust (55-61)
  - When only managed permission rules apply (63-111)
  - When managed settings lock hooks to plugins (113-123)
  - Allowing and denying skills with `Skill(...)` rules (125-164)
  - Approvals and rules for MCP skills (166-200)
  - Hooks on skill invocation (202-223)
  - Not stated by the documentation (225-232)

- [forking.md](forking.md): running a skill in a subagent (`context: fork`, `agent`, `background`, tools, checkpoints,
  the output stream)
  - What `context: fork` does (15-29)
  - Choosing the agent type (31-67)
  - Background or foreground (69-87)
  - Tools in a background fork (89-94)
  - Checkpoints and `/rewind` (96-105)
  - In the output stream (107-131)

- [loading.md](loading.md): knowing when skill content enters and stays in context (the listing and its budget, the
  content lifecycle, compaction, live change detection, `/reload-skills`, `reloadSkills`, prompt caching, teammates)
  - The skill listing (18-39)
  - The listing's budget (41-88)
  - Skills found during a session (90-101)
  - Invoked skill content (103-126)
  - After compaction (128-140)
  - Resumed sessions (142-147)
  - Changes on disk (149-191)
  - In subagents and agent teams (193-213)
  - Not stated by the documentation (215-228)

- [sharing.md](sharing.md): getting skills to more people or sessions (committing, managed deployment, plugins,
  `--add-dir`, skills synced from claude.ai)
  - Scopes for sharing (16-22)
  - Added directories (24-63)
  - Directories listed in settings (65-76)
  - Skills synced from claude.ai (78-151)
  - What a synced skill can do (153-171)
  - Skills from MCP servers (173-207)
  - Not stated by the documentation (209-216)

- [excluding.md](excluding.md): stopping skills from loading or being seen (`skillOverrides`, `disableBundledSkills`,
  `CLAUDE_CODE_DISABLE_POLICY_SKILLS`, `strictPluginOnlyCustomization`, skills-directory plugins blocked by managed
  settings, `syncClaudeAiSkills`, MCP skills, `/ship` and `/steward`, removal, `--bare`, `--safe-mode`,
  `--disable-slash-commands`)
  - `skillOverrides` (22-82)
  - Bundled skills (84-130)
  - `/ship` and `/steward` (132-150)
  - Managed policy skills (152-156)
  - `strictPluginOnlyCustomization` (158-186)
  - Skills from MCP servers (188-235)
  - `syncClaudeAiSkills` (237-261)
  - Removing a skill (263-286)
  - Skills-directory plugins (288-334)
  - Session flags (336-354)
  - Not stated by the documentation (356-380)

- [troubleshooting.md](troubleshooting.md): checking whether a skill loads, triggers and works, and why not
  (troubleshooting sections, evals and skill-creator, `/skills`, `/skill-doctor`, validation, error messages,
  OpenTelemetry)
  - Check that the skill loaded (20-116)
  - Validate skill files (118-170)
  - Skill not triggering (172-210)
  - Skills from MCP servers (212-275)
  - Skill triggers too often (277-282)
  - Claude stops following a skill (284-298)
  - Measure a skill with evals (300-404)
  - Find unused skills (406-431)
  - Audit skills for outdated instructions (433-441)
  - Personal skills disappeared (443-459)
  - Track skills with OpenTelemetry (461-505)
  - Not stated by the documentation (507-518)
