# Plugins topics

- `creating.md`: starting a plugin and working on it without a marketplace: the directory layout, `claude plugin init`,
  `--plugin-dir`, `--plugin-url`, skills-directory plugins, converting a `.claude/` setup, `claude plugin validate` and
  `claude plugin test`
- `components.md`: what each component of a plugin needs: skills, commands, agents, hooks, MCP servers, LSP servers,
  executables, themes, output styles and monitors, and the directory for stored data
- `manifest.md`: writing `plugin.json`: every field, component paths, `userConfig`, the path variables and where each
  resolves, and how the manifest combines with a marketplace entry
- `marketplace.md`: writing `marketplace.json`: top-level fields, plugin entries, strict mode, reserved names, and what
  validation reports
- `sources.md`: where a plugin or a marketplace is fetched from: each source type and its fields, pins, private access
  and `headersHelper`
- `releasing.md`: publishing a plugin and keeping it current: hosting a marketplace, versions, tags, release channels,
  renames and removals, and Anthropic's directory
- `dependencies.md`: a plugin that needs another plugin: declaring, version constraints, how they resolve and install
- `installing.md`: installing and managing plugins as a user: scopes, adding a marketplace, the `claude plugin` and
  `/plugin` commands, updates, trust and review before an install, and Anthropic's marketplaces
- `loading.md`: what Claude Code loads and when: where a plugin comes from and is enabled, the cache, how a version is
  computed, auto-update, `/reload-plugins`, and name conflicts
- `managed.md`: an organisation's control of plugins: requiring, pre-installing and restricting them, update policy,
  containers and CI
- `recommending.md`: suggesting a plugin to people who don't have it: `relevance` in an entry and hints from a command
  line tool
- `evaluating.md`: testing a plugin with `claude plugin eval`: cases, graders, fixtures, mocks, isolation, CI and results,
  and its messages
- `measuring.md`: what a plugin costs in context and whether anyone uses it
- `troubleshooting.md`: a plugin or marketplace that doesn't add, install, load, update or validate, with each message and
  its fix

Mods, the plugin modules that change Claude Code's interface and behaviour, are a separate type with no reference yet. What
a skill, hook, MCP server, subagent or settings key does inside a plugin belongs to that type's own reference.
