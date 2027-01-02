# agent-setup

A Claude Code plugin that keeps a repository's Claude Code setup current as Claude Code changes.

A Claude Code setup is everything that shapes how Claude Code behaves in a repository: the instruction file
(`CLAUDE.md` or `AGENTS.md`), rules in `.claude/rules/`, skills, subagents, hooks and settings. Claude Code's
behaviour changes often, and a setup written carefully a month ago can describe behaviour that no longer exists.
`agent-setup` notices those changes, works out which parts of a repository's setup they affect, and proposes the
fix as a pull request for review.

## Status

In development. Eight skills are ready to use; the rest of the setup, and the automatic updates, are still to come.

## Skills

| Skill | What it does |
| --- | --- |
| `/agent-setup:find-setup-content` | Proposes what the setup should hold, and audits the setup you have: what fails silently, what does nothing, what has gone stale and what to improve |
| `/agent-setup:write-hook` | Writes, fixes or explains a hook, or says when another tool fits better |
| `/agent-setup:write-instructions` | Writes, fixes, shortens or explains `CLAUDE.md`, `AGENTS.md` and rules in `.claude/rules/`, or says when another tool fits better |
| `/agent-setup:write-mcp` | Adds, fixes or explains MCP servers, their scope, sign-in and policy, or says when another tool fits better |
| `/agent-setup:write-plugin` | Creates, fixes, tests, publishes or explains a plugin or a marketplace, or says when another tool fits better |
| `/agent-setup:write-settings` | Writes, fixes or explains settings: permission rules and modes, auto mode, the sandbox and managed settings, or says when another tool fits better |
| `/agent-setup:write-skill` | Writes, fixes or explains a skill or custom command, or says when another tool fits better |
| `/agent-setup:write-subagent` | Writes, fixes or explains a subagent, or says when another tool fits better |

Claude also uses each skill on its own when a request matches its description. Each reads the plugin's reference,
built from Claude Code's documentation, and its guidance on what makes a Claude tool good, before it writes
anything.

## Reference

The reference in `reference/` covers these tool types, one directory each, with an `index.md` to start from:

| Type | What it covers |
| --- | --- |
| `instructions` | `CLAUDE.md`, `AGENTS.md` and rules in `.claude/rules/` |
| `skills` | Skills and custom commands |
| `hooks` | Hooks in settings, plugins, skills and subagents |
| `subagents` | Subagent definitions, built-in agents, forks, isolation and running in the background |
| `mcp` | MCP servers: adding, scopes, sign-in, tools, connectors, managed control, and writing a server for Claude Code |
| `plugins` | Plugins and marketplaces: layout, manifest, sources, releases, installing, loading, managed control, evals and cost |
| `settings` | Settings files and precedence, `env`, permission rules and modes, auto mode, the sandbox and managed settings |

## Install

```text
/plugin marketplace add jakec-dev/jakec-dev-marketplace
/plugin install agent-setup@jakec-dev-marketplace
```

## Licence

[MIT](../../LICENSE).
