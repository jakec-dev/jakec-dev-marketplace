# MCP reference

What Claude Code does with MCP servers: how they are added, where their definitions live, how they sign in, run and give
Claude their tools, and how to control them, turn them off or find out why one isn't working.

## Contents

- [Key facts](#key-facts)
- [Topics](#topics)

## Key facts

- `settings.json` does not read an `mcpServers` key. Project servers live in `.mcp.json` at the project's root, and
  local- and user-scoped servers in `~/.claude.json`.
  See [placing.md › Scopes and where entries are stored](placing.md).
- `claude mcp add` writes to local scope by default: the server loads only for you, in the project where you added it.
  See [placing.md › Scopes and where entries are stored](placing.md).
- An entry that has a `url` but no `type` is a configuration error, because Claude Code reads an entry with no `type` as
  a stdio server.
  See [adding.md › HTTP and SSE servers](adding.md).
- When one name is defined at several scopes, Claude Code uses the whole entry from the highest one (local, project,
  then user) and never merges fields. See [placing.md › Precedence and duplicates](placing.md).
- An interactive session asks before it uses a server from `.mcp.json`; a `claude -p` run connects to it without asking,
  even in a folder nobody has trusted, unless `disabledMcpjsonServers` rejects it.
  See [placing.md › Approval and workspace trust](placing.md).
- A repository can't approve its own servers: `enableAllProjectMcpServers` or `enabledMcpjsonServers` committed to
  `.claude/settings.json` is ignored until you trust the folder.
  See [placing.md › Approval and workspace trust](placing.md).
- Relative paths in a stdio server's `command` or `args` resolve against the directory Claude Code was launched from,
  not against `.mcp.json`. See [troubleshooting.md › A server fails to connect](troubleshooting.md).
- Claude Code reads `.mcp.json` at startup, so an edit needs a new session.
  See [placing.md › `.mcp.json` and project servers](placing.md).
- Local MCP servers run outside the sandbox, with the same access you have on your computer.
  See [running.md › The server process and its requests](running.md).
- A `serverName` entry in `allowedMcpServers` or `deniedMcpServers` is not a security control, because a user can give
  any server that name; match by `serverUrl` or `serverCommand`. See [managed.md › Allowlists and
  denylists](managed.md).
- Without `allowManagedMcpServersOnly`, users can broaden a managed `allowedMcpServers` list from their own settings.
  See [managed.md › Allowlists and denylists](managed.md).
- A tool whose full name is over 128 characters isn't sent to Claude, while the server's other tools keep working.
  See [tools.md › Tool names](tools.md).

## Topics

- [adding.md](adding.md): adding a server with a command: `claude mcp add`, `add-json`, `add-from-claude-desktop`,
  `--mcp-config`, the transports (HTTP, SSE, stdio, WebSocket), servers written for another client, and listing or
  removing servers
  - Before you add a server
  - HTTP and SSE servers
  - Stdio servers
  - WebSocket servers
  - Setup instructions written for another client
  - Adding from JSON
  - Importing from other clients
  - Passing servers for one run with `--mcp-config`
  - Checking the connection
  - Listing and removing servers
  - Finding and building servers
  - Not stated by the documentation

- [placing.md](placing.md): which file holds a server and what an entry may contain: the local, project and user scopes,
  `.mcp.json`, precedence between scopes, variable expansion, project approvals and workspace trust, servers a plugin
  provides, and `mcpServers` in other places
  - Scopes and where entries are stored
  - Precedence and duplicates
  - `.mcp.json` and project servers
  - Approval and workspace trust
  - Approval settings keys
  - Environment variables in entries
  - Plugin-provided servers
  - Declaring servers in a plugin
  - Not stated by the documentation

- [authenticating.md](authenticating.md): signing in to a remote server: OAuth, callback ports, pre-configured
  credentials, scopes, fixed headers, `headersHelper`, servers behind a gateway or proxy
  - When a server needs authentication
  - Signing in
  - Expired or rejected tokens
  - Signing out and removing stored sign-ins
  - Fixed callback port
  - Pre-configured OAuth credentials
  - OAuth metadata discovery
  - OAuth scopes
  - Gateways, proxies and network settings
  - Dynamic headers with `headersHelper`
  - Where a helper runs and what it can read
  - Trust before a helper runs
  - Not stated by the documentation

- [running.md](running.md): what happens to a server during a session: connection, status, reconnection, disabling, time
  limits, background calls and MCP tasks, channels and events
  - Server status and `/mcp`
  - Startup and waiting for servers
  - Client runtimes and protocol revision
  - Changes while connected
  - Dropped and failed connections
  - The server process and its requests
  - Session changes
  - Time limits on tool calls
  - Background tool calls
  - MCP tasks
  - Waiting for, exiting and resuming MCP tasks
  - Events and channels
  - Not stated by the documentation

- [tools.md](tools.md): how a server's tools, resources and prompts reach Claude: names, schemas, output limits, tool
  search, per-tool approval, elicitation, resources, prompts as commands
  - Tool names
  - What loads at session start
  - Tool search settings
  - Tool search through a gateway
  - One server loaded upfront or deferred
  - Server changes and the prompt cache
  - Output limits
  - Images in tool results
  - Elicitation
  - Resources
  - Prompts as commands

- [connectors.md](connectors.md): connectors from claude.ai in Claude Code: how they arrive, organization controls,
  files, turning them off
  - Where connectors come from
  - When a connector is missing or needs signing in
  - Adding a connector from the terminal
  - Messages from `claude mcp add --web`
  - Organization and tool approval controls
  - Sending files to a connector
  - Turning connectors off

- [skills.md](skills.md): skills that a server provides: finding, approving, limits, turning them on or off
  - Finding and calling
  - Approval
  - Permission rules for a server's skills
  - Scanning and limits
  - Where MCP skills work
  - Turning skills on for Team and Enterprise
  - Turning skills on for cloud providers
  - Restricting and turning off
  - Troubleshooting
  - Not stated by the documentation

- [managed.md](managed.md): an organisation's control of servers: `managed-mcp.json`, `managedMcpServers`, allowlists
  and denylists
  - Choosing a control
  - Where each control is set
  - `managed-mcp.json`
  - Provided servers (`managedMcpServers`)
  - Allowlists and denylists
  - How a server is evaluated
  - Locks, managed sources and invalid values
  - Other managed controls
  - What users see
  - Monitoring use
  - Not stated by the documentation

- [excluding.md](excluding.md): stopping servers from loading outside a managed policy: disabling,
  `--strict-mcp-config`, `--bare`, safe mode, settings keys
  - Turning one server off
  - Loading only the servers you pass
  - Leaving out a repository's servers
  - Safe mode and a clean configuration
  - Not stated by the documentation

- [authoring.md](authoring.md): what the author of a server sets so that it works well in Claude Code: `_meta` fields,
  tasks, tool descriptions, schemas, and Claude Code itself as a server
  - Descriptions and server instructions
  - Loading upfront or deferred
  - Input schemas
  - Result size, approval and safe repeats
  - Elicitation modes
  - Answering a call with a task
  - Task status, results and questions
  - Task time to live and poll interval
  - Skills that a server provides
  - What a server receives from Claude Code
  - Claude Code as an MCP server
  - Not stated by the documentation

- [troubleshooting.md](troubleshooting.md): a server that doesn't connect, load, sign in or show its tools, with each
  message and its fix
  - Where to look
  - A server is missing or does not load
  - Configuration warnings
  - Adding, importing or removing fails
  - A server fails to connect
  - Tools are missing
  - Sign-in fails
  - A credential is rejected or unreadable mid-session
  - A tool call fails
  - Plugin servers
  - `claude -p` runs
