# Guidance

What makes a Claude tool good: when to make one, which kind, how to write it and how to prove it works. Read the key
principles for every task, then the sections your task needs. Each section ends with a `Check:` line that the writer
follows and the auditor applies.

## Contents

- [Key principles](#key-principles)
- [Topics](#topics)

## Key principles

- Make a tool only for a trigger that has happened, such as Claude getting a convention wrong twice.
  See [discover.md › Add a tool when a trigger appears](discover.md).
- Write down only what Claude can't find by reading the repository, or would otherwise rediscover every session.
  See [discover.md › What the codebase already says](discover.md).
- In a repository that relies on `AGENTS.md`, never add a lone `CLAUDE.md` or `CLAUDE.local.md`: Claude then stops
  reading `AGENTS.md`. See [choose.md › The instruction file the repository already uses](choose.md).
- What must happen every time, with no exceptions, is a hook, or a deny rule or managed setting to stop an action;
  an instruction is a request, not a guarantee, and a preference stays one.
  See [choose.md › Must happen every time: a hook](choose.md) and
  [choose.md › A preference stays an instruction, not a hook](choose.md).
- Delegate to a subagent for isolation, parallel work, a fresh reviewer or fewer tools, not for a better answer, which
  by default the same or a smaller model on the same task won't give; work that needs the conversation stays in it,
  or runs as a fork.
  See [choose.md › Side work that returns a summary: a subagent](choose.md) and
  [choose.md › A task that needs the conversation so far: a fork, not a context: fork skill](choose.md).
- Load an instruction only where it is needed: every session, some paths, or on demand.
  See [choose.md › One part of the codebase: a path-scoped rule or a nested CLAUDE.md](choose.md).
- Write instructions concrete enough that someone could tell whether they were followed.
  See [write.md › Concrete enough to verify](write.md).
- Every tool adds to Claude's context; prefer the tool that loads only when needed.
  See [compose.md › The whole setup has a context budget](compose.md).
- A hook is done when it is seen to load and to act on a task that should trigger it; a skill when its output is
  compared with a fresh run without it. See [verify.md › A hook is seen to load and to act](verify.md) and
  [verify.md › A skill is compared with a fresh run without it](verify.md).
- An audit deletes instructions the current model no longer needs.
  See [maintain.md › Prune, and revisit after model releases](maintain.md).

## Topics

- [discover.md](discover.md): deciding what in a repository or a way of working deserves a Claude tool, and what does
  not
  - Add a tool when a trigger appears
  - Signs that something belongs in CLAUDE.md
  - What the codebase already says
  - Update what exists before adding
  - A skill closes a gap seen without it
  - A worker you keep spawning becomes a custom subagent

- [choose.md](choose.md): picking the kind of Claude tool that fits a goal
  - The instruction file the repository already uses
  - Must happen every time: a hook
  - Never-rules are deny rules or hooks, not auto mode
  - A standing checkpoint before an action: an ask rule
  - A preference stays an instruction, not a hook
  - A rule on a command's text: keep it, and add a PreToolUse hook
  - Every session needs it: CLAUDE.md
  - Context that never changes: CLAUDE.md, not a hook
  - One part of the codebase: a path-scoped rule or a nested CLAUDE.md
  - Needed sometimes, or a procedure: a skill
  - Context Claude would otherwise explore for: a skill
  - A skill with side effects is user-only
  - Background knowledge is a skill only Claude invokes
  - About the response, not the project: an output style
  - Side work that returns a summary: a subagent
  - Back-and-forth or shared context: the main conversation
  - A task that needs the conversation so far: a fork, not a context: fork skill
  - Workers that coordinate among themselves: an agent team
  - Many subagents, or cross-checked findings: a dynamic workflow
  - An external system: a CLI or MCP, with a skill for using it
  - The same setup in another repository: a plugin
  - Instructions shipped in a plugin are skills
  - A skill published with both a plugin and an MCP server goes in one of them

- [write.md](write.md): writing the content of CLAUDE.md files, AGENTS.md files and rules so that Claude follows it
  - Concrete enough to verify
  - Short files
  - Headings and bullets
  - No contradictions
  - Plain wording, not emphasis

- [write-skills.md](write-skills.md): writing a skill's description, body and bundled files so that Claude finds the
  skill and follows it
  - Skill descriptions say what and when
  - Skill descriptions use the words a user would say
  - Skill descriptions are in the third person
  - Skill bodies hold only what Claude lacks
  - Skill steps match how fragile the task is
  - Skill files link one level deep from SKILL.md
  - Long skill files open with a contents list
  - Skill workflows are ordered steps, with a checklist when complex
  - Forked skills hold an explicit task
  - Skill examples show input and output
  - Skill output templates match how strict the format is
  - Skill scripts handle their own errors
  - Bundled scripts have advantages over generated code
  - Skill instructions say whether Claude runs a script or reads it
  - Skills list the packages they need

- [write-subagents.md](write-subagents.md): writing a subagent's description, prompt, tools, model, memory and isolation
  so that Claude delegates to it and it does the job
  - Subagents do one task
  - Subagent descriptions say when to delegate, and single one out
  - Subagent prompts give the steps, the checks and the shape of the report
  - Subagents return a short summary
  - Subagents that review against a spec skip style
  - Subagent tools are only those the task needs
  - Subagents that shouldn't delegate leave Agent out of tools
  - A subagent's partial tool limits: the prompt states them, a hook backs them
  - An MCP server only one subagent needs is defined in its mcpServers
  - omitClaudeMd only for subagents that take everything they need from the delegation prompt
  - Subagents doing simple work set `model: haiku`
  - Subagent memory defaults to project scope
  - Subagents with memory say what to record
  - Subagents that edit files in parallel run in worktrees

- [write-hooks.md](write-hooks.md): writing a hook's event, handler, command and output so that it fires when it should
  and Claude can act on what it returns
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

- [write-settings.md](write-settings.md): writing settings: choosing the permission mode, permission rules, the sandbox
  and other isolation, and what to enforce through managed settings
  - The permission mode matches the goal
  - bypassPermissions runs only inside a container, a VM or the sandbox runtime
  - Isolation matches what the run is exposed to
  - A container or sandbox runtime keeps secrets out and writes narrow
  - A Bash sandbox that must hold runs in strict mode and doesn't fall back
  - A Bash sandbox keeps its exceptions narrow
  - Routine auto mode blocks are taught to the classifier, not approved each time
  - Shell allow rules for auto mode leave risky arguments to the classifier
  - Frequent read-only prompts in Manual mode go on an allowlist
  - A permission rule lives in the scope of the people it applies to
  - Sensitive repositories have project-specific permission settings
  - Organisation policy uses the managed control that covers it
  - Managed policy that must hold comes from an OS-protected source
  - Required isolation is enforced, not only committed
  - HIPAA-ready organisations using Claude Code (local mode) start managed settings from the recommended sample

- [compose.md](compose.md): making several tools work together within Claude's context
  - Each tool does what it is best at
  - Instructions at several levels add up
  - The whole setup has a context budget
  - Skill descriptions do not overlap

- [verify.md](verify.md): proving that a tool works before calling it done
  - It loaded
  - Work the tool does has a check
  - A hook is seen to load and to act
  - A skill is checked for triggering and for output, separately
  - A skill is compared with a fresh run without it
  - Watch which bundled files Claude opens
  - A skill is tested on every model it will run on
  - Skills that change many files validate a plan first
  - A skill's validation script names the problem
  - A skill's steps loop until validation passes
  - A skill is tried on real tasks and by its users
  - A plugin subagent's delegation is measured with claude plugin eval

- [maintain.md](maintain.md): keeping existing tools useful, and finding the ones to cut
  - Read the symptoms
  - Prune, and revisit after model releases
  - Cut hooks and deny rules that guard preferences
  - Turn off MCP servers you don't use
  - Use the built-in audits
  - Capture a gap while it is fresh
  - Cut skills that are never invoked
  - Review allowed-tools before running a repository's skills
