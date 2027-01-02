---
name: write-plugin
description: Creates, fixes, tests, publishes or explains Claude Code plugins and plugin marketplaces, or says when another tool fits better. Use when the user wants to package skills, hooks, agents or MCP servers as a plugin, share a Claude Code setup across repositories or with a team, write plugin.json or marketplace.json, release or update a plugin, require or restrict plugins for an organisation, write plugin evals, or asks why a plugin isn't installing, loading or updating.
allowed-tools: Read, Glob, Grep
---

# Write a plugin

Base the work on the plugin's reference, which says how Claude Code finds, installs and loads plugins, and its guidance,
which says when a plugin is the right tool. Not on memory: a component in the wrong directory doesn't load, and a
release that changes no version reaches nobody, and neither gives the author an error.

What goes inside a plugin has its own skills: `/agent-setup:write-skill`, `/agent-setup:write-hook`,
`/agent-setup:write-subagent` and `/agent-setup:write-mcp`. Use them for a component's contents, and this one for the
package around it. A mod, a module that changes Claude Code's own interface, has no reference here: say so, and use the
documentation at `https://code.claude.com/docs/en/plugins/mods/overview`.

**Open this plugin's files with the Read tool only.** Claude Code blocks `cd`, `grep`, `cat` and `awk` on them, or asks
the user first, because they are outside the project. To find a section, don't search for its heading: each `index.md`
ends with a Topics list that gives the lines of every section. `(120-168)` is `offset` 120, `limit` 49.

1. **Read both indexes in full:** `${CLAUDE_PLUGIN_ROOT}/reference/plugins/index.md` and
   `${CLAUDE_PLUGIN_ROOT}/guidance/index.md`. Their key facts and key principles apply to every task.
2. **Pick the sections the task needs** from the two Topics lists, and from `Stated in other references` for what a
   component does inside a plugin. Read each one by its lines in the Topics list.
   - To start a plugin, read `creating.md › Plugin layout` and `› A minimal plugin`. To package a setup that exists,
     read `creating.md › Convert an existing .claude/ setup`, and the rows of `Stated in other references` for each
     component it holds.
   - For a component that has no skill of its own, such as an LSP server, a monitor or an output style, read its section
     in `components.md`. For a field of `plugin.json`, read `manifest.md`.
   - To publish, read `releasing.md › Distribution routes` and `› Versions`, `marketplace.md › Plugin entries`, and the
     section of `sources.md` for the entry's source type.
   - To give a team or an organisation a plugin, read `managed.md › Requiring plugins per repository` or
     `› Requiring a marketplace and its plugins`. To restrict plugins, read `managed.md › Policy keys`.
   - For evals, read `evaluating.md`. For what a plugin costs or whether it is used, read `measuring.md`.
   - To explain why a plugin doesn't install, load or update, read `loading.md › Stages: declared, fetched, loaded`,
     then the section of `troubleshooting.md` for the step that fails.
3. **Find what already exists:** look for `**/.claude-plugin/*.json` and `.claude/**`, and search for `enabledPlugins`
   and `extraKnownMarketplaces` in `.claude/settings*.json` and `~/.claude/settings.json`.
4. **Check that a plugin is the right tool** against `choose.md › The same setup in another repository: a plugin`. A
   setup that one repository uses stays in its `.claude/`. Say which fits and why, and offer that instead. Write the
   plugin anyway if the user still wants it.
5. **Do the task:** write or fix the files, or answer the question.
   - Copy every script a hook or server calls into the plugin, and name it through `${CLAUDE_PLUGIN_ROOT}`.
   - When you package a setup, name each part that changes or stops working in the plugin: new names with the plugin's
     prefix, agent fields that Claude Code ignores, and instructions in `CLAUDE.md` or `.claude/rules/`, which have to
     become a skill. While the originals stay, say that a hook in both places runs twice.
   - Keep `version` in one place, and say how the user releases from now on.
   - Write field names and values exactly as the reference gives them. Where it lists something as not stated by the
     documentation, say so rather than guess.
6. **Check the silent failures** before calling it done:
   - [ ] Only `plugin.json` and `marketplace.json` are in `.claude-plugin/`; every component directory is at the
         plugin's root (`creating.md › Plugin layout`).
   - [ ] No path in the plugin leads outside its directory, and none names `.claude/` or `${CLAUDE_PROJECT_DIR}` for a
         file the plugin ships (`loading.md › In-place and copied plugins`).
   - [ ] `version` isn't in both `plugin.json` and the marketplace entry (`releasing.md › Versions`).
   - [ ] No `CLAUDE.md` at the plugin's root is expected to load (`choose.md › Instructions shipped in a plugin are
         skills`).
   - [ ] A plugin that a repository's settings turn on also has its install command written down for contributors
         (`loading.md › Enabled in project settings but not installed`).
7. **Say how to verify it:** give the command for the user to run, `claude plugin validate --strict <path>`, then
   `claude --plugin-dir <path>` and one request or `/<plugin>:<skill>` that uses the plugin. For a release, name the
   command that shows the version people get, `claude plugin list`.
