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
  - Add a tool when a trigger appears (11-28)
  - Signs that something belongs in CLAUDE.md (30-48)
  - What the codebase already says (50-71)
  - Update what exists before adding (73-79)
  - A skill closes a gap seen without it (81-90)
  - A worker you keep spawning becomes a custom subagent (92-97)

- [choose.md](choose.md): picking the kind of Claude tool that fits a goal
  - The instruction file the repository already uses (31-74)
  - Must happen every time: a hook (76-106)
  - Never-rules are deny rules or hooks, not auto mode (108-128)
  - A standing checkpoint before an action: an ask rule (130-155)
  - A preference stays an instruction, not a hook (157-167)
  - A rule on a command's text: keep it, and add a PreToolUse hook (169-216)
  - Every session needs it: CLAUDE.md (218-227)
  - Context that never changes: CLAUDE.md, not a hook (229-244)
  - One part of the codebase: a path-scoped rule or a nested CLAUDE.md (246-263)
  - Needed sometimes, or a procedure: a skill (265-276)
  - Context Claude would otherwise explore for: a skill (278-291)
  - A skill with side effects is user-only (293-308)
  - Background knowledge is a skill only Claude invokes (310-318)
  - About the response, not the project: an output style (320-327)
  - Side work that returns a summary: a subagent (329-357)
  - Back-and-forth or shared context: the main conversation (359-374)
  - A task that needs the conversation so far: a fork, not a context: fork skill (376-394)
  - Workers that coordinate among themselves: an agent team (396-430)
  - Many subagents, or cross-checked findings: a dynamic workflow (432-460)
  - An external system: a CLI or MCP, with a skill for using it (462-472)
  - The same setup in another repository: a plugin (474-479)
  - Instructions shipped in a plugin are skills (481-486)
  - A skill published with both a plugin and an MCP server goes in one of them (488-504)

- [write.md](write.md): writing the content of CLAUDE.md files, AGENTS.md files and rules so that Claude follows it
  - Concrete enough to verify (10-20)
  - Short files (22-37)
  - Headings and bullets (39-47)
  - No contradictions (49-59)
  - Plain wording, not emphasis (61-67)

- [write-skills.md](write-skills.md): writing a skill's description, body and bundled files so that Claude finds the
  skill and follows it
  - Skill descriptions say what and when (26-38)
  - Skill descriptions use the words a user would say (40-49)
  - Skill descriptions are in the third person (51-58)
  - Skill bodies hold only what Claude lacks (60-73)
  - Skill steps match how fragile the task is (75-83)
  - Skill files link one level deep from SKILL.md (85-94)
  - Long skill files open with a contents list (96-101)
  - Skill workflows are ordered steps, with a checklist when complex (103-112)
  - Forked skills hold an explicit task (114-133)
  - Skill examples show input and output (135-141)
  - Skill output templates match how strict the format is (143-151)
  - Skill scripts handle their own errors (153-160)
  - Bundled scripts have advantages over generated code (162-167)
  - Skill instructions say whether Claude runs a script or reads it (169-183)
  - Skills list the packages they need (185-190)

- [write-subagents.md](write-subagents.md): writing a subagent's description, prompt, tools, model, memory and isolation
  so that Claude delegates to it and it does the job
  - Subagents do one task (23-27)
  - Subagent descriptions say when to delegate, and single one out (29-50)
  - Subagent prompts give the steps, the checks and the shape of the report (52-80)
  - Subagents return a short summary (82-97)
  - Subagents that review against a spec skip style (99-127)
  - Subagent tools are only those the task needs (129-145)
  - Subagents that shouldn't delegate leave Agent out of tools (147-159)
  - A subagent's partial tool limits: the prompt states them, a hook backs them (161-194)
  - An MCP server only one subagent needs is defined in its mcpServers (196-222)
  - omitClaudeMd only for subagents that take everything they need from the delegation prompt (224-234)
  - Subagents doing simple work set `model: haiku` (236-248)
  - Subagent memory defaults to project scope (250-262)
  - Subagents with memory say what to record (264-277)
  - Subagents that edit files in parallel run in worktrees (279-297)

- [write-hooks.md](write-hooks.md): writing a hook's event, handler, command and output so that it fires when it should
  and Claude can act on what it returns
  - Hooks enforce with a command, HTTP or MCP tool hook, judge with a prompt hook (30-51)
  - Production hooks prefer command hooks to agent hooks (53-59)
  - A hook that must prevent a tool call runs before it (61-77)
  - Hooks that block a skill's injected commands run on both PreSkillShellCommand and PreToolUse (79-92)
  - Hooks on a file's change use FileChanged (94-101)
  - Hook enforcement doesn't rest on an if filter (103-108)
  - Only one hook rewrites a tool's input (110-116)
  - Hooks pass Claude only what it acts on (118-157)
  - Hook context is written as facts (159-167)
  - Hook context that goes stale on resume is refreshed by SessionStart (169-177)
  - A blocking Stop hook lets the turn end (179-186)
  - Hooks on the finished turn read last_assistant_message (188-197)
  - Hook commands use absolute paths (199-215)
  - Hook JSON is built with an encoder (217-222)
  - Hook scripts treat their input as untrusted (224-234)
  - Long-running hooks run async when they needn't block (236-255)
  - Hooks on every session, prompt or message stay fast (257-268)

- [write-settings.md](write-settings.md): writing settings: choosing the permission mode, permission rules, the sandbox
  and other isolation, and what to enforce through managed settings
  - The permission mode matches the goal (28-71)
  - bypassPermissions runs only inside a container, a VM or the sandbox runtime (73-107)
  - Isolation matches what the run is exposed to (109-154)
  - A container or sandbox runtime keeps secrets out and writes narrow (156-199)
  - A Bash sandbox that must hold runs in strict mode and doesn't fall back (201-239)
  - A Bash sandbox keeps its exceptions narrow (241-290)
  - Routine auto mode blocks are taught to the classifier, not approved each time (292-354)
  - Shell allow rules for auto mode leave risky arguments to the classifier (356-365)
  - Frequent read-only prompts in Manual mode go on an allowlist (367-378)
  - A permission rule lives in the scope of the people it applies to (380-406)
  - Sensitive repositories have project-specific permission settings (408-412)
  - Organisation policy uses the managed control that covers it (414-449)
  - Managed policy that must hold comes from an OS-protected source (451-492)
  - Required isolation is enforced, not only committed (494-552)
  - HIPAA-ready organisations using Claude Code (local mode) start managed settings from the recommended sample
    (554-595)

- [compose.md](compose.md): making several tools work together within Claude's context
  - Each tool does what it is best at (5-21)
  - Instructions at several levels add up (23-28)
  - The whole setup has a context budget (30-50)
  - Skill descriptions do not overlap (52-59)

- [verify.md](verify.md): proving that a tool works before calling it done
  - It loaded (20-33)
  - Work the tool does has a check (35-66)
  - A hook is seen to load and to act (68-87)
  - A skill is checked for triggering and for output, separately (89-99)
  - A skill is compared with a fresh run without it (101-110)
  - Watch which bundled files Claude opens (112-118)
  - A skill is tested on every model it will run on (120-125)
  - Skills that change many files validate a plan first (127-134)
  - A skill's validation script names the problem (136-142)
  - A skill's steps loop until validation passes (144-151)
  - A skill is tried on real tasks and by its users (153-161)
  - A plugin subagent's delegation is measured with claude plugin eval (163-170)

- [maintain.md](maintain.md): keeping existing tools useful, and finding the ones to cut
  - Read the symptoms (5-12)
  - Prune, and revisit after model releases (14-19)
  - Cut hooks and deny rules that guard preferences (21-30)
  - Turn off MCP servers you don't use (32-37)
  - Use the built-in audits (39-52)
  - Capture a gap while it is fresh (54-60)
  - Cut skills that are never invoked (62-74)
  - Review allowed-tools before running a repository's skills (76-82)
