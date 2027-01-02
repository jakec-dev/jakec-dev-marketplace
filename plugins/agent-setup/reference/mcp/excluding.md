# Stopping MCP servers from loading

How to keep a server from loading without a managed policy: turning one off, or starting a session without some or all
of them.

## Turning one server off

- Toggle a server off in the `/mcp` panel to stop Claude Code from connecting to it without losing its configuration.
  It stays listed in `/mcp`, marked as disabled.
  [mcp › Disable a server without removing it](https://code.claude.com/docs/en/mcp#disable-a-server-without-removing-it)
- To turn one off without opening the panel, run `/mcp disable <name>`, which removes its tool definitions from context.
  [errors › Prompt is too long](https://code.claude.com/docs/en/errors#prompt-is-too-long)
- Claude Code records a toggle per project in `~/.claude.json`, in one of two lists that cover disjoint sets of
  servers:
  [mcp › Disable a server without removing it](https://code.claude.com/docs/en/mcp#disable-a-server-without-removing-it)
  - `disabledMcpServers`: an opt-out list for user-configured servers, plugin servers, servers your organization
    provides through managed settings, the claude.ai connectors Claude Code fetches itself, and built-in servers that
    default to on. Claude Code doesn't connect to a server listed here. A connector you toggle off is written under its
    display name, such as `claude.ai Slack`.
  - `enabledMcpServers`: an opt-in list for built-in servers that default to off, such as `computer-use`.
- Claude Code consults exactly one of the two lists for each server, so neither overrides the other. It ignores a
  regular server in `enabledMcpServers`, and a default-off built-in server in `disabledMcpServers`.
  [mcp › Disable a server without removing it](https://code.claude.com/docs/en/mcp#disable-a-server-without-removing-it)
- Neither list is related to `enabledMcpjsonServers` and `disabledMcpjsonServers`, which control approval of servers
  defined in a project's `.mcp.json`.
  [mcp › Disable a server without removing it](https://code.claude.com/docs/en/mcp#disable-a-server-without-removing-it)

## Loading only the servers you pass

- `--strict-mcp-config` skips the MCP servers configured in places such as `.mcp.json`, `~/.claude.json` or a plugin,
  and loads the ones you pass with `--mcp-config`. Claude Code can still load the built-in `claude-artifacts` server
  unless artifacts are turned off for the session. Where a `managed-mcp.json` file is deployed, Claude Code exits at
  startup when you pass the flag.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)

  ```bash
  claude --strict-mcp-config --mcp-config ./mcp.json
  ```

- `--bare` skips auto-discovery of MCP servers: only servers supplied on the command line connect, for example with
  `--mcp-config`, and a server in the project's `.mcp.json` won't run. An interactive bare session also skips the
  automatic IDE connection unless you pass `--ide`.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- Setting `CLAUDE_CODE_SIMPLE` to `1` is equivalent to passing `--bare`, and MCP tools from `--mcp-config` are still
  available.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

- `--tools` doesn't affect MCP tools. To deny those too, pass `--disallowedTools "mcp__*"`, which removes every MCP tool
  from Claude's context.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)

## Leaving out a repository's servers

- Before you run `claude -p` in a repository you didn't write, you can pass `--setting-sources user`, so Claude Code
  reads neither the project's settings files nor its `.mcp.json`, or start with `--bare`, which skips `.mcp.json`
  servers from the project.
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)

## Safe mode and a clean configuration

- `claude --safe-mode` starts a session with your customizations disabled, MCP servers among them. It also turns off
  managed MCP servers and MCP servers in force-enabled plugins.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)
- Setting `CLAUDE_CODE_SAFE_MODE` to `1` also starts in safe mode; with `--bg`, pass `--safe-mode` instead.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- A session started with `CLAUDE_CONFIG_DIR` set to a fresh directory and `--setting-sources user` leaves out your own
  configuration and the project's, including `.mcp.json`. Managed settings still apply, and claude.ai connectors still
  load if you log in with a claude.ai account.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)

## Not stated by the documentation

- Does safe mode stop claude.ai connectors from loading? The list of what it disables names MCP servers, not connectors,
  but a set `CLAUDE_CODE_SAFE_MODE` is one listed cause of `Claude Code couldn't read your claude.ai connectors`.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)
- Does `--strict-mcp-config` skip claude.ai connectors? The CLI reference names places such as `.mcp.json`,
  `~/.claude.json` and plugins; the Agent SDK's Python reference says its `strict_mcp_config` option, which maps to the
  flag, ignores them.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
