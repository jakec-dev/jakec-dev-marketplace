# Audit what exists

Check every item the stock-take found, in this order. The first three find items that mislead or do nothing, and are
proved by reading, so they need no trial.

## Contents

- Broken: it can't do what it was written for
- Stale: it contradicts the repository
- Unsafe: it grants more than it should
- Duplicated or enforced elsewhere
- In the wrong place
- Weak: it works, and could work better
- Likely inert

## Broken: it can't do what it was written for

Most mistakes in a setup fail without an error, so an item that looks right can have done nothing since it was
written. For each type the repository has, read `${CLAUDE_PLUGIN_ROOT}/reference/<type>/index.md`, whose key facts
are mostly these silent failures, and hold each item of that type against every key fact that could apply to it. Then
check what only the files can show:

| Item | Check | Reference |
| --- | --- | --- |
| `CLAUDE.md`, `AGENTS.md`, rules | Which of them Claude reads, given the others present. Each `@import` path exists. Each `paths` pattern matches a file that `git ls-files` lists. No frontmatter field but `paths` | `instructions/index.md`, `loading.md` |
| Skills and commands | The folder holds `SKILL.md`. Every frontmatter field is in the table. Every file the body names exists in the skill's folder. A `context: fork` skill holds a task that stands alone | `skills/index.md`, `frontmatter.md` |
| Subagents | Every frontmatter field is in the table, and its value is one the table allows. `name` is set and unique. Every tool, skill and MCP server named exists | `subagents/index.md`, `frontmatter.md`, `tools.md` |
| Hooks | The event exists and supports a matcher, where there is one. The matcher can match a real tool name. The script exists, can be executed, and uses the exit code and JSON shape the event reads | `hooks/index.md`, `events.md`, `input-output.md` |
| Settings | The JSON parses. Each key exists, and the file it is in is one that key is read from. Each permission rule has a form that matches the calls it is meant for | `settings/index.md`, `keys.md`, `permissions.md` |
| `.mcp.json` | The JSON parses. Every entry with a `url` has a `type`. Each local command or file it starts exists, with no path that depends on the launch directory. Each environment variable it expands is documented for whoever clones the repository | `mcp/index.md`, `adding.md`, `placing.md` |
| Plugins | For a plugin the settings enable: its marketplace is declared too, and the instructions for contributors give the install command. For a plugin the repository holds: only `plugin.json` and `marketplace.json` are in `.claude-plugin/`, no path leads outside the plugin, and `version` is in one place | `plugins/index.md`, `managed.md`, `manifest.md` |

Look a field or key up in its table rather than trusting memory: one that seems wrong may be new, and one that seems
right may be ignored in this file. Cite the reference section in the finding. Where the reference says the
documentation leaves a question open, report it as open.

A hook script's logic needs reading too: run nothing, but follow its input to its exit code for the case it should
block and for one it shouldn't.

## Stale: it contradicts the repository

An instruction that contradicts the current code, scripts or configuration, such as a command that no longer exists.
Cite both sides. Claude can follow an instruction file over the code that contradicts it, so these mislead silently.
Check every command, path, file, version and named pattern an item states. Before calling a skill, command or agent
missing, check the places a name resolves outside the repository: Claude Code's bundled skills, such as `/verify`, the
enabled plugins and the user's own `~/.claude/`.

## Unsafe: it grants more than it should

- An allow rule, or a skill's `allowed-tools`, broad enough to run any command, such as `Bash(*)` or an interpreter
  with a wildcard (`maintain.md › Review allowed-tools before running a repository's skills`).
- An instruction that must hold every time, such as never touching a file, with no hook or deny rule behind it
  (`choose.md › Must happen every time: a hook`).
- A secret written into a committed file. Name the file and line, and never repeat the value.

## Duplicated or enforced elsewhere

- Prose for what a linter, type check, CI job or hook already enforces.
- The same fact in two files, or a README restated in an instruction file.
- Two skills or two subagents whose descriptions claim the same request
  (`compose.md › Skill descriptions do not overlap`).
- A hook or deny rule for what is only a preference (`maintain.md › Cut hooks and deny rules that guard preferences`).

## In the wrong place

Hold each item against `choose.md`, such as a procedure in `CLAUDE.md` that should be a skill, or an instruction for
one directory that loads in every session (`compose.md › The whole setup has a context budget`).

## Weak: it works, and could work better

Hold each item that is left against the `- Check:` line of every section in the `write-*.md` file for its type, and
`write.md` for instruction files. Report a failed check only with the rewrite that would pass it, and only where the
difference would change what Claude does: a vague instruction, a description that omits when to use the skill, a
reviewer with write access. Wording that merely reads better is not a finding. Test a rewrite that changes an item's
meaning or reach like any other proposal, with the current text as `without.txt`.

## Likely inert

A convention the code already shows consistently. Propose testing it, not deleting it: it still matters in new areas
and new repositories, and costs little where it loads only on demand.
