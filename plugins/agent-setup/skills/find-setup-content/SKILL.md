---
name: find-setup-content
description: Audits a repository's Claude Code setup and finds what it is missing. Reports what is broken, stale, unsafe, duplicated or weak in its CLAUDE.md, AGENTS.md, rules, skills, subagents, hooks, settings, plugins and .mcp.json, and what the codebase shows should be added, each with its evidence and, where reading can't settle it, the result of a with-and-without test. Use when the user asks what to put in any of these, wants to set Claude Code up for a repository, or wants an existing setup audited, reviewed, improved or cleaned up.
allowed-tools: Read, Glob, Grep, Bash(git log *), Bash(git show *), Bash(git ls-files *), Bash(git shortlog *), Bash(mktemp *), Bash(${CLAUDE_SKILL_DIR}/scripts/try-content.sh *)
---

# Find setup content

Produces a report of proposals; it writes no tool into the repository, and tests each proposal in
throwaway clones. The `write-instructions`, `write-skill`, `write-subagent`, `write-hook`, `write-mcp`,
`write-plugin` and `write-settings` skills write each proposal the user accepts.

Base every proposal on evidence from this repository, not on a list of what repositories usually hold. Most of what a
setup could say makes no difference: Claude copies what the code already shows. What earns its place is what Claude
would get wrong without it, and only a run without it settles that, so every proposal to add or cut is tested before
it is reported. An existing item that is broken or stale is the exception: reading proves it.

A question about one part only, such as what to put in `CLAUDE.md`, needs only the steps for that part.

**Open this plugin's files with the Read tool only.** Claude Code blocks `cd`, `grep`, `cat` and `awk` on them, or asks
the user first, because they are outside the project. To find a section, don't search for its heading: each `index.md`
ends with a Topics list that gives the lines of every section. `(120-168)` is `offset` 120, `limit` 49.

1. **Read `${CLAUDE_PLUGIN_ROOT}/guidance/index.md` in full,** then `discover.md` and `choose.md` in full. Read the
   `write-*.md` section a proposal's tool needs before proposing it. Read a section by its lines in the index's Topics
   list.
2. **Take stock of the setup:** find and read `CLAUDE.md`, `CLAUDE.local.md` and `AGENTS.md` at every level,
   `.claude/rules/`, `.claude/skills/`, `.claude/commands/`, `.claude/agents/`, `.claude/output-styles/`,
   `.claude/settings.json` and `.claude/settings.local.json` with the hook scripts they run, `.mcp.json`, and the
   instruction files of other tools (`.cursor/rules/`, `.github/copilot-instructions.md`). Note the plugins
   the repository enables: a convention a shared plugin already carries needs no copy here.
3. **Find candidates** in the evidence the repository leaves, without starting from categories:
   - **Repeated shapes in the code:** many sibling files or directories built the same way. The next one will be
     built the same way, so the shape is a candidate convention or process.
   - **Repeated change shapes in history:** run `git log --name-status` over the last few hundred commits and group
     commits by the roles of the files they touch together, such as a module, its test, its story and an export.
     A shape that recurs is a candidate process; the files it touches beyond the obvious one are its hidden steps.
   - **Tools that half-do a job:** package scripts, generators, CLIs, templates, codegen. The candidate is the
     process around the tool: what it leaves for someone to do.
   - **Processes people wrote down:** READMEs, contributing guides, merge request templates, docs, decision records.
   - **Corrections and repeated instructions,** when the user can point to them: review comments that recur across
     merge requests, things they keep telling Claude, auto memory `feedback` notes. Ask before reading transcripts.
   - **First-time work:** for a new repository, or a new area of an old one, the organisation's conventions that the
     code cannot yet show.

   For each candidate, record its kind (convention, process, fact or guardrail), the evidence with counts and
   examples, and, for a process, the steps no single finished example shows.
4. **Filter.** Drop a candidate that:
   - Claude could find by reading the code and would go and look for (`discover.md › What the codebase already
     says`). A convention the code shows consistently is one: count the examples that follow it and any that don't.
   - is generic advice, or a one-off incident.
   - a linter, type check, CI job or hook can enforce: propose the enforcement instead (`choose.md › Must happen
     every time: a hook`).

   Keep a process only where Claude would miss steps without it: commands to run, files to change elsewhere, an
   order, a check that proves it done, or a nearest example that is incomplete or misleading.
5. **Audit what exists** by [audit.md](audit.md): read it in full, and check every item the stock-take found against
   it, most dangerous first. Skip it only when there is no setup yet, or the user asked only what to add.
6. **Place each proposal** by `choose.md`, and by where the knowledge is used:
   - Work done for the first time in an empty area needs a skill, not a path-scoped rule: a path rule loads only
     once Claude reads, edits or writes a matching file, so in an area with none yet it arrives after the first file
     is written, not while Claude plans the work.
   - A convention for every repository belongs in a shared plugin, not copied into each repository.
   - A process whose steps no example shows is a user-invoked or Claude-invoked skill
     (`choose.md › Needed sometimes, or a procedure: a skill`). It holds those steps, such as deleting the example
     a generator leaves, and points to the nearest example for the rest: a step the code already shows changes
     nothing.

   Check every claim a proposal makes about this repository against the code before reporting it: a file it says
   shows a pattern, a command it names, what a linter or CI job rejects. A wrong claim is a stale instruction from
   the day it is written.
7. **Test each proposal, and each existing item the audit calls inert or would rewrite,** with it and without it. An
   item that is broken, stale or unsafe is not tested: its evidence is the reference, or the file it contradicts.
   - Make one working directory with `mktemp -d`, and in it write a spec for each, at `<dir>/<name>/`:
     - `prompt.txt`: one realistic task that would need the knowledge, without naming it. Pick a case where
       Claude's default could differ from the convention: the textbook case of a well-known pattern, such as a
       `Card` for compound components, passes with or without it and tests nothing;
     - `check.sh`: a check of the files, run with bash in the checkout after Claude stops, that exits 0 when the
       difference is there, such as no `interface` declaration in the new file, or no file of the generator's
       example left; for a process, check the steps no example shows. Trials can edit files but not run commands,
       so a step that ends in a command, such as a commit, shows only in the commands Claude tried, which `--show`
       lists, and its check can't pass in either arm;
     - the proposal's content as plain files in the spec, such as `rule.md`, and `add.txt` placing each at the path
       step 6 chose, one `<file> <repository path>` line each, such as `rule.md .claude/rules/types.md`. Test a
       `CLAUDE.md` addition as a rule without `paths`, which loads the same way;
     - `remove.txt`: for an existing item, its path, so that the without-arm loses it. For part of an existing file,
       such as one section of `AGENTS.md`, write the file without that part into the spec instead and place it with
       `without.txt`, in `add.txt`'s format, which only the without-arm gets.
   - From the repository root, run `${CLAUDE_SKILL_DIR}/scripts/try-content.sh <dir>/<name> <dir>/<name>-out` with the
     longest timeout the shell allows, not in the background: `allowed-tools` approves the script only for this turn,
     and a background task's result arrives in a later one. It runs three trials per arm at once, each a full Claude
     session in a fresh clone of `HEAD` with only the project's settings. It prints each arm's check passes and how
     often the instructions loaded or the skill was invoked, then a line per trial with its check output and what
     Claude looked at. `try-content.sh -h` lists its options, such as `--no-hooks` when a hook would hide the
     difference or run a build the trial can't, such as a Stop hook running tests. If the run outlasts the shell's
     timeout and moves to the background, wait for it, then read its output file for the summary. A skill that ships
     in a plugin is tested with `claude plugin eval` instead
     (`verify.md › A skill is compared with a fresh run without it`).
   - For more, read through the script, since the session may not be allowed to read `<dir>`, and run it on its own,
     not piped: `${CLAUDE_SKILL_DIR}/scripts/try-content.sh --show <dir>/<name>-out <arm>-<run>`, such as
     `without-1`, prints that trial's tool calls, check output and diff.
   - A with-run where the content never loaded, or the skill was never invoked, tested the placement, not the
     content: change the home or the description and run again before judging it.
   - When both arms pass, look at what the without-runs looked at. If they found the knowledge in the repository,
     such as a docs page, it needs no tool. If they never looked and passed anyway, the task matched Claude's
     default: try a second task where the default could differ before calling the content redundant.
   - Keep a proposal only where the with-arm passes clearly more often than the without-arm. Cut an existing item
     whose arms show no difference only if it is always loaded. When the arms are close, read the trials' diffs
     before judging, since a check can miss what it was meant to catch.
8. **Report** in five groups: **Fix** (broken, stale or unsafe), **Cut or move**, **Improve** (weak, with the rewrite),
   **Add**, **Test before deciding**. Each item gives the evidence, the proposed tool and file, and, for what was
   tested, the result per arm, copied from the script's summary for that spec, with the spec's path, so the user can
   rerun it. For a broken item, say what it was meant to do and what happens instead. **Test before deciding** holds
   what could not be tested here, such as a task that needs dependencies installed or an MCP server, with why. Say which
   types were checked and found sound, in one line, and end with what was not checked, such as history beyond the
   commits read, or sessions the user did not share.
