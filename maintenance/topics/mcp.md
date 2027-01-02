# MCP topics

- `adding.md`: adding a server with a command: `claude mcp add`, `add-json`, `add-from-claude-desktop`, `--mcp-config`,
  the transports (HTTP, SSE, stdio, WebSocket), servers written for another client, and listing or removing servers
- `placing.md`: which file holds a server and what an entry may contain: the local, project and user scopes, `.mcp.json`,
  precedence between scopes, variable expansion, project approvals and workspace trust, servers a plugin provides, and
  `mcpServers` in other places
- `authenticating.md`: signing in to a remote server: OAuth, callback ports, pre-configured credentials, scopes, fixed
  headers, `headersHelper`, servers behind a gateway or proxy
- `running.md`: what happens to a server during a session: connection, status, reconnection, disabling, time limits,
  background calls and MCP tasks, channels and events
- `tools.md`: how a server's tools, resources and prompts reach Claude: names, schemas, output limits, tool search,
  per-tool approval, elicitation, resources, prompts as commands
- `connectors.md`: connectors from claude.ai in Claude Code: how they arrive, organization controls, files, turning them
  off
- `skills.md`: skills that a server provides: finding, approving, limits, turning them on or off
- `managed.md`: an organisation's control of servers: `managed-mcp.json`, `managedMcpServers`, allowlists and denylists
- `excluding.md`: stopping servers from loading outside a managed policy: disabling, `--strict-mcp-config`, `--bare`,
  safe mode, settings keys
- `authoring.md`: what the author of a server sets so that it works well in Claude Code: `_meta` fields, tasks, tool
  descriptions, schemas, and Claude Code itself as a server
- `troubleshooting.md`: a server that doesn't connect, load, sign in or show its tools, with each message and its fix

Permission rules for MCP tools belong to the settings type (`settings/permissions.md`), hooks that match MCP tools to the
hooks type, and `mcpServers` in a subagent's frontmatter to the subagents type. This type names them in a few words.
