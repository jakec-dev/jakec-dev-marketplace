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
  - Before you add a server (20-48)
  - HTTP and SSE servers (50-100)
  - Stdio servers (102-144)
  - WebSocket servers (146-161)
  - Setup instructions written for another client (163-212)
  - Adding from JSON (214-235)
  - Importing from other clients (237-256)
  - Passing servers for one run with `--mcp-config` (258-272)
  - Checking the connection (274-298)
  - Listing and removing servers (300-328)
  - Finding and building servers (330-337)
  - Not stated by the documentation (339-342)

- [placing.md](placing.md): which file holds a server and what an entry may contain: the local, project and user scopes,
  `.mcp.json`, precedence between scopes, variable expansion, project approvals and workspace trust, servers a plugin
  provides, and `mcpServers` in other places
  - Scopes and where entries are stored (18-75)
  - Precedence and duplicates (77-95)
  - `.mcp.json` and project servers (97-135)
  - Approval and workspace trust (137-179)
  - Approval settings keys (181-208)
  - Environment variables in entries (210-259)
  - Plugin-provided servers (261-297)
  - Declaring servers in a plugin (299-355)
  - Not stated by the documentation (357-364)

- [authenticating.md](authenticating.md): signing in to a remote server: OAuth, callback ports, pre-configured
  credentials, scopes, fixed headers, `headersHelper`, servers behind a gateway or proxy
  - When a server needs authentication (22-51)
  - Signing in (53-91)
  - Expired or rejected tokens (93-102)
  - Signing out and removing stored sign-ins (104-122)
  - Fixed callback port (124-152)
  - Pre-configured OAuth credentials (154-210)
  - OAuth metadata discovery (212-240)
  - OAuth scopes (242-278)
  - Gateways, proxies and network settings (280-306)
  - Dynamic headers with `headersHelper` (308-379)
  - Where a helper runs and what it can read (381-412)
  - Trust before a helper runs (414-434)
  - Not stated by the documentation (436-440)

- [running.md](running.md): what happens to a server during a session: connection, status, reconnection, disabling, time
  limits, background calls and MCP tasks, channels and events
  - Server status and `/mcp` (22-56)
  - Startup and waiting for servers (58-110)
  - Client runtimes and protocol revision (112-144)
  - Changes while connected (146-159)
  - Dropped and failed connections (161-212)
  - The server process and its requests (214-259)
  - Session changes (261-278)
  - Time limits on tool calls (280-303)
  - Background tool calls (305-322)
  - MCP tasks (324-375)
  - Waiting for, exiting and resuming MCP tasks (377-421)
  - Events and channels (423-460)
  - Not stated by the documentation (462-467)

- [tools.md](tools.md): how a server's tools, resources and prompts reach Claude: names, schemas, output limits, tool
  search, per-tool approval, elicitation, resources, prompts as commands
  - Tool names (20-33)
  - What loads at session start (35-43)
  - Tool search settings (45-90)
  - Tool search through a gateway (92-99)
  - One server loaded upfront or deferred (101-125)
  - Server changes and the prompt cache (127-146)
  - Output limits (148-186)
  - Images in tool results (188-198)
  - Elicitation (200-219)
  - Resources (221-247)
  - Prompts as commands (249-267)

- [connectors.md](connectors.md): connectors from claude.ai in Claude Code: how they arrive, organization controls,
  files, turning them off
  - Where connectors come from (16-54)
  - When a connector is missing or needs signing in (56-87)
  - Adding a connector from the terminal (89-139)
  - Messages from `claude mcp add --web` (141-175)
  - Organization and tool approval controls (177-194)
  - Sending files to a connector (196-218)
  - Turning connectors off (220-241)

- [skills.md](skills.md): skills that a server provides: finding, approving, limits, turning them on or off
  - Finding and calling (18-33)
  - Approval (35-50)
  - Permission rules for a server's skills (52-73)
  - Scanning and limits (75-101)
  - Where MCP skills work (103-134)
  - Turning skills on for Team and Enterprise (136-166)
  - Turning skills on for cloud providers (168-185)
  - Restricting and turning off (187-218)
  - Troubleshooting (220-234)
  - Not stated by the documentation (236-239)

- [managed.md](managed.md): an organisation's control of servers: `managed-mcp.json`, `managedMcpServers`, allowlists
  and denylists
  - Choosing a control (19-46)
  - Where each control is set (48-61)
  - `managed-mcp.json` (63-184)
  - Provided servers (`managedMcpServers`) (186-288)
  - Allowlists and denylists (290-390)
  - How a server is evaluated (392-447)
  - Locks, managed sources and invalid values (449-496)
  - Other managed controls (498-518)
  - What users see (520-540)
  - Monitoring use (542-547)
  - Not stated by the documentation (549-555)

- [excluding.md](excluding.md): stopping servers from loading outside a managed policy: disabling,
  `--strict-mcp-config`, `--bare`, safe mode, settings keys
  - Turning one server off (6-26)
  - Loading only the servers you pass (28-50)
  - Leaving out a repository's servers (52-57)
  - Safe mode and a clean configuration (59-69)
  - Not stated by the documentation (71-79)

- [authoring.md](authoring.md): what the author of a server sets so that it works well in Claude Code: `_meta` fields,
  tasks, tool descriptions, schemas, and Claude Code itself as a server
  - Descriptions and server instructions (21-46)
  - Loading upfront or deferred (48-68)
  - Input schemas (70-105)
  - Result size, approval and safe repeats (107-160)
  - Elicitation modes (162-173)
  - Answering a call with a task (175-215)
  - Task status, results and questions (217-250)
  - Task time to live and poll interval (252-266)
  - Skills that a server provides (268-282)
  - What a server receives from Claude Code (284-300)
  - Claude Code as an MCP server (302-339)
  - Not stated by the documentation (341-347)

- [troubleshooting.md](troubleshooting.md): a server that doesn't connect, load, sign in or show its tools, with each
  message and its fix
  - Where to look (20-36)
  - A server is missing or does not load (38-71)
  - Configuration warnings (73-90)
  - Adding, importing or removing fails (92-124)
  - A server fails to connect (126-176)
  - Tools are missing (178-198)
  - Sign-in fails (200-234)
  - A credential is rejected or unreadable mid-session (236-275)
  - A tool call fails (277-300)
  - Plugin servers (302-340)
  - `claude -p` runs (342-367)
