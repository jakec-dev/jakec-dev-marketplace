---
name: write-instructions
description: Writes, fixes, shortens or explains the instruction files Claude Code reads, CLAUDE.md, CLAUDE.local.md, AGENTS.md and rules in .claude/rules/, or says when another tool fits better. Use when the user wants Claude to know or follow something in every session or for some files, wants one of these files written, edited, split or cut down, or asks why an instruction isn't loading or isn't followed.
allowed-tools: Read, Glob, Grep
---

# Write instructions

Base the work on the plugin's reference, which says how Claude Code finds and loads instruction files, and its
guidance, which says what makes an instruction good. Not on memory: an instruction in a file Claude doesn't read, or a
rule whose pattern matches nothing, fails without an error.

To find out what a repository's instructions should say, rather than write something the user has in mind, use
`/agent-setup:find-setup-content`, which tests each candidate.

**Open this plugin's files with the Read tool only.** Claude Code blocks `cd`, `grep`, `cat` and `awk` on them, or asks
the user first, because they are outside the project. To find a section, don't search for its heading: each `index.md`
ends with a Topics list that gives the lines of every section. `(120-168)` is `offset` 120, `limit` 49.

1. **Read both indexes in full:** `${CLAUDE_PLUGIN_ROOT}/reference/instructions/index.md` and
   `${CLAUDE_PLUGIN_ROOT}/guidance/index.md`. Their key facts and key principles apply to every task.
2. **Read `${CLAUDE_PLUGIN_ROOT}/guidance/write.md` in full,** then pick the other sections the task needs from the two
   Topics lists. Read each one by its lines in the Topics list.
   - To pick the file, read `choose.md › The instruction file the repository already uses` and the `placing.md` section
     for it. Where the repository has an `AGENTS.md`, or the user asks for one, read `agents-md.md` too.
   - For a rule with `paths`, read `scoping.md`.
   - To write a whole file, or to cut one down, read `discover.md › What the codebase already says` and
     `discover.md › Signs that something belongs in CLAUDE.md`.
   - To explain why an instruction isn't loaded or followed, read `troubleshooting.md` and `loading.md`.
3. **Find the instruction files that already exist:** `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md`
   and `AGENTS.md` at any depth, and `.claude/rules/**/*.md`. Read the ones that load where the new instruction
   would apply, so that it repeats and contradicts none of them, and goes into a file Claude actually reads.
4. **Check that an instruction file is the right tool,** and the right one, against the `choose.md` sections:
   - Something that must hold every time or run at a fixed point is a hook or a deny rule.
   - A procedure, or reference material needed sometimes, is a skill.
   - Something about the response rather than the project is an output style.
   - An instruction for some files only is a path-scoped rule or a nested `CLAUDE.md`, not a line in the root file.

   Say which tool fits and why, and offer that instead. Write the instruction anyway only if the user still wants it.
5. **Do the task:** write or fix the file, or answer the question.
   - Edit a file that exists rather than replacing it, and keep what the task doesn't touch.
   - Check each command, path and name you write against the repository.
   - In a whole file, state only what Claude couldn't find in the repository or wouldn't look for. Where that leaves
     little, write a short file, and ask the user what Claude keeps getting wrong rather than fill it.
   - To cut a file down, sort each part: keep it, move it to the tool that loads it only when needed, or delete it
     because the code or a linter already says it. Say where each part went. Nothing that the repository doesn't show
     is deleted without the user's agreement.
   - Follow the reference for how the file must be written, and make the result pass the `Check:` line of every
     guidance section you read. Where the reference lists something as not stated by the documentation, say so rather
     than guess.
6. **Check the silent failures** before calling it done:
   - [ ] The file is one Claude reads here: a new `CLAUDE.md` or `CLAUDE.local.md` beside an `AGENTS.md` imports it with
         `@AGENTS.md` (`agents-md.md › When Claude reads AGENTS.md`).
   - [ ] Each `@path` import exists, and has no quotes around it (`writing.md › Imports`).
   - [ ] A rule's frontmatter opens on the file's first line and holds no field but `paths`, and each pattern matches
         a file in the repository, unless the rule is for files still to come (`scoping.md › Glob patterns`).
7. **Say how to verify it:** how to confirm the file loaded, such as `/context all` in a new session, and what to try to
   see it change Claude's behaviour (`verify.md › It loaded`).
