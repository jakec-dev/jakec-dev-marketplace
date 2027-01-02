# Adding MCP servers

Adding a server with a command or for one run, importing servers from other clients, and listing or removing them.

## Contents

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

## Before you add a server

- Verify you trust each server before connecting it. Servers that fetch external content can expose you to
  [prompt injection risk](https://code.claude.com/docs/en/security#protect-against-prompt-injection).
  [mcp › Find and build MCP servers](https://code.claude.com/docs/en/mcp#find-and-build-mcp-servers)
- Run `claude mcp add` in your terminal, not inside a `claude` session, to configure the server before starting a
  conversation.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)
- `claude mcp add` works the same in every shell, including PowerShell and Command Prompt.
  [mcp-quickstart › Where servers are saved](https://code.claude.com/docs/en/mcp-quickstart#where-servers-are-saved)
- Each `claude mcp add` and `claude mcp add-json` command writes to local scope unless you add `--scope project` or
  `--scope user`.
  [mcp › Add a server from setup instructions written for another client](https://code.claude.com/docs/en/mcp#add-a-server-from-setup-instructions-written-for-another-client)
- Local scope registers the server to you, in this project: it isn't active if you start Claude Code in a different
  project. To register a server once for all your projects, add it at user scope.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)
- The name is one you choose. Claude Code uses it to label the server's tools in Claude's output and to refer to the
  server in commands like `claude mcp remove`.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)
- Server names added through `claude mcp` commands can contain only letters, numbers, hyphens, and underscores.
  [mcp › Import MCP servers from Claude Desktop](https://code.claude.com/docs/en/mcp#import-mcp-servers-from-claude-desktop)
- Adding the same name at the same scope again fails, for example with
  `MCP server sentry already exists in local config`.
  [mcp › Sign in to an MCP server from a session](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-from-a-session)
- `CLAUDE_CODE_CONFIG_LOCK_WAIT_MS` is how many milliseconds a command adding or removing a `user` or `local` scope
  MCP server, such as `claude mcp add`, keeps trying for the lock on `~/.claude.json` before it
  [fails](https://code.claude.com/docs/en/errors#mcp-server-was-not-saved-or-removed). With it unset, the command
  waits about 10 to 20 seconds, and a shorter value changes nothing.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## HTTP and SSE servers

- HTTP servers are the recommended option for connecting to remote MCP servers, and the most widely supported
  transport for cloud-based services.
  [mcp › Option 1: Add a remote HTTP server](https://code.claude.com/docs/en/mcp#option-1-add-a-remote-http-server)

  ```bash
  # Basic syntax
  claude mcp add --transport http <name> <url>

  # Example with Bearer token
  claude mcp add --transport http secure-api https://api.example.com/mcp \
    --header "Authorization: Bearer your-token"
  ```

- In JSON configuration (`.mcp.json`, `~/.claude.json`, or `claude mcp add-json`), the `type` field accepts
  `streamable-http`, the MCP specification's name for this transport, as an alias for `http`.
  [mcp › Option 1: Add a remote HTTP server](https://code.claude.com/docs/en/mcp#option-1-add-a-remote-http-server)
- A JSON entry that has a `url` but no `type` is a configuration error, because Claude Code reads an entry with no
  `type` as a stdio server. Claude Code skips that server and reports
  `MCP server "<name>" has a "url" but no "type"; add "type": "http" (or "sse" / "ws") to this entry`.
  [mcp › Option 1: Add a remote HTTP server](https://code.claude.com/docs/en/mcp#option-1-add-a-remote-http-server)
- Only an SDK host application, such as an Agent SDK application or the desktop app, can register an in-process
  `"type": "sdk"` server. Claude Code skips such an entry in `.mcp.json`, `~/.claude.json`, or settings and reports
  `Skipped — MCP server "<name>" declares type "sdk", which only an SDK host application can register`.
  [mcp › Option 1: Add a remote HTTP server](https://code.claude.com/docs/en/mcp#option-1-add-a-remote-http-server)
- In `--output-format stream-json` runs, Claude Code also reports a skipped `--mcp-config` entry in the
  `system/init` event's `mcp_server_errors` field, so scripts can detect that the server never loaded.
  [mcp › Option 1: Add a remote HTTP server](https://code.claude.com/docs/en/mcp#option-1-add-a-remote-http-server)
- The SSE (Server-Sent Events) transport is deprecated. Use HTTP servers instead, where available.
  [mcp › Option 2: Add a remote SSE server](https://code.claude.com/docs/en/mcp#option-2-add-a-remote-sse-server)
- For a service that exposes only an SSE endpoint, use the same `claude mcp add --transport http <name> <url>`
  command: Claude Code tries the HTTP transport first and switches to SSE when the server doesn't accept it. To
  connect over SSE directly, pass `--transport sse`.
  [mcp › Option 2: Add a remote SSE server](https://code.claude.com/docs/en/mcp#option-2-add-a-remote-sse-server)

  ```bash
  claude mcp add --transport sse private-api https://api.company.com/sse \
    --header "X-API-Key: your-key-here"
  ```

- `claude mcp add` saves the configuration without validating credentials, so a placeholder token is accepted but the
  server fails to connect later. In `/mcp`, a server with bad credentials shows `✘`, and its
  [failure detail](https://code.claude.com/docs/en/mcp#server-status-detail) includes the HTTP status the server
  returned, such as a 401.
  [mcp › Example: Connect to GitHub for code reviews](https://code.claude.com/docs/en/mcp#example-connect-to-github-for-code-reviews)

  ```bash
  claude mcp add --transport http github https://api.githubcopilot.com/mcp/ \
    --header "Authorization: Bearer YOUR_GITHUB_PAT"
  ```

## Stdio servers

- A stdio server is a local process Claude Code starts on your machine, suited to tools that need direct system
  access or custom scripts.
  [mcp › Option 3: Add a local stdio server](https://code.claude.com/docs/en/mcp#option-3-add-a-local-stdio-server)

  ```bash
  # Basic syntax
  claude mcp add [options] <name> -- <command> [args...]

  # Example with an environment variable
  claude mcp add --env AIRTABLE_API_KEY=YOUR_KEY --transport stdio airtable \
    -- npx -y airtable-mcp-server
  ```

- `stdio` is the default transport, so a local server needs no `--transport` flag:
  `claude mcp add playwright -- npx -y @playwright/mcp@latest`.
  [mcp-quickstart › Add a local server](https://code.claude.com/docs/en/mcp-quickstart#add-a-local-server)
- The `--` separates Claude's own options, such as `--transport`, `--env`, and `--scope`, from the command and
  arguments that run the server, and everything after it is passed to the server untouched. Without `--`, Claude Code
  would try to parse the server's flags, such as `--port`, as its own options.
  [mcp › Option 3: Add a local stdio server](https://code.claude.com/docs/en/mcp#option-3-add-a-local-stdio-server)
- `--env` accepts multiple `KEY=value` pairs. If the server name comes directly after `--env`, the CLI reads the name
  as another pair and rejects it, so place at least one other option, such as `--transport stdio`, between `--env`
  and the server name.
  [mcp › Option 3: Add a local stdio server](https://code.claude.com/docs/en/mcp#option-3-add-a-local-stdio-server)
- Claude Code sets `CLAUDE_PROJECT_DIR` in the spawned server's environment. To resolve paths without depending on
  the working directory, read it inside the server process, for example `process.env.CLAUDE_PROJECT_DIR` in Node or
  `os.environ["CLAUDE_PROJECT_DIR"]` in Python.
  [mcp › Option 3: Add a local stdio server](https://code.claude.com/docs/en/mcp#option-3-add-a-local-stdio-server)
- `CLAUDE_PROJECT_DIR` isn't set in Claude Code's own environment, so referencing it via `${VAR}` expansion in the
  `command` or `args` of a project-scoped `.mcp.json` entry, or of a local- or user-scoped entry in `~/.claude.json`,
  requires a default such as `${CLAUDE_PROJECT_DIR:-.}`. Plugin-provided MCP configurations substitute
  `${CLAUDE_PROJECT_DIR}` directly and don't need the default.
  [mcp › Option 3: Add a local stdio server](https://code.claude.com/docs/en/mcp#option-3-add-a-local-stdio-server)
- For a database server that takes a connection string, such as DBHub, use a read-only database user in it so the
  queries Claude runs can't modify data.
  [mcp › Example: Query your PostgreSQL database](https://code.claude.com/docs/en/mcp#example-query-your-postgresql-database)

  ```bash
  claude mcp add --transport stdio db -- npx -y @bytebase/dbhub \
    --dsn "postgresql://readonly:pass@prod.db.com:5432/analytics"
  ```

## WebSocket servers

- WebSocket servers hold a persistent bidirectional connection. Use HTTP instead if you need OAuth, the
  `claude mcp add --transport` flag, or MCP events. The `--transport` flag doesn't accept `ws`: configure these
  servers in `.mcp.json` or with `claude mcp add-json`.
  [mcp › Option 4: Add a remote WebSocket server](https://code.claude.com/docs/en/mcp#option-4-add-a-remote-websocket-server)

  ```bash
  claude mcp add-json socket-server \
    '{"type":"ws","url":"wss://mcp.example.com/socket","headers":{"Authorization":"Bearer YOUR_TOKEN"}}'
  ```

- A `type: "ws"` entry accepts the same `url`, `headers`, `headersHelper`, `timeout`, and `alwaysLoad` fields as
  `http`. Authentication is header-only: pass a static token in `headers` or generate one at connect time with
  `headersHelper`.
  [mcp › Option 4: Add a remote WebSocket server](https://code.claude.com/docs/en/mcp#option-4-add-a-remote-websocket-server)

## Setup instructions written for another client

- When instructions for Claude Desktop, Cursor, or another MCP client give no `claude mcp add` command, look for one
  of these.
  [mcp › Add a server from setup instructions written for another client](https://code.claude.com/docs/en/mcp#add-a-server-from-setup-instructions-written-for-another-client)

  | What the instructions give | What it means | How to add it |
  | :- | :- | :- |
  | A URL such as `https://mcp.example.com/mcp` | The server is remote | `claude mcp add --transport` |
  | A launch command such as `npx -y <MCP_SERVER_PACKAGE>` | The server runs on your machine | `claude mcp add` with `--` |
  | An `mcpServers` JSON block | Configuration for another client's settings file | `claude mcp add-json` |

- For an `https://` URL, add it with `--transport http`, including when the instructions say the endpoint uses SSE
  (see HTTP and SSE servers). For a `wss://` URL, use the WebSocket form, since `--transport` doesn't accept `ws`. Pass
  an API key or token header the instructions give with `--header`.
  [mcp › Add a server from a URL](https://code.claude.com/docs/en/mcp#add-a-server-from-a-url)
- For an `npx`, `uvx`, or binary launch command, put the whole command after `--`, so flags such as `-y` reach it.
  Pass environment variables the instructions ask for with `--env`, after the server name and before `--`.
  [mcp › Add a server from an `npx`, `uvx`, or binary command](https://code.claude.com/docs/en/mcp#add-a-server-from-an-npx-uvx-or-binary-command)

  ```bash
  claude mcp add <name> --env <KEY>=<value> -- npx -y <MCP_SERVER_PACKAGE>
  ```

- An `mcpServers` block written for another MCP client uses the wrapper key and entry shape Claude Code reads. Pass
  `claude mcp add-json` the object inside `mcpServers`, not the wrapper. The key is the server name.
  [mcp › Add a server from an `mcpServers` JSON block](https://code.claude.com/docs/en/mcp#add-a-server-from-an-mcpservers-json-block)

  ```json
  {
    "mcpServers": {
      "example": {
        "command": "npx",
        "args": ["-y", "<MCP_SERVER_PACKAGE>"]
      }
    }
  }
  ```

  ```bash
  claude mcp add-json example '{"command":"npx","args":["-y","<MCP_SERVER_PACKAGE>"]}'
  ```

- Two entries need a repair first. For a `url` with no `type`, add `"type": "http"`, `"type": "sse"`, or
  `"type": "ws"` to match the endpoint. For a key with characters other than letters, numbers, hyphens, and
  underscores, pick a server name that uses only those characters.
  [mcp › Add a server from an `mcpServers` JSON block](https://code.claude.com/docs/en/mcp#add-a-server-from-an-mcpservers-json-block)
- To share such a server with your team, add `--scope project`, or add the entry under `mcpServers` in `.mcp.json`
  at your project root and commit it.
  [mcp › Add a server from an `mcpServers` JSON block](https://code.claude.com/docs/en/mcp#add-a-server-from-an-mcpservers-json-block)

## Adding from JSON

- `claude mcp add-json <name> '<json>'` adds a server from its JSON configuration. The JSON must conform to the MCP
  server configuration schema and be properly escaped for your shell. Verify with `claude mcp get <name>`.
  [mcp › Add MCP servers from JSON configuration](https://code.claude.com/docs/en/mcp#add-mcp-servers-from-json-configuration)

  ```bash
  # HTTP server
  claude mcp add-json weather-api '{"type":"http","url":"https://api.weather.com/mcp","headers":{"Authorization":"Bearer token"}}'

  # stdio server
  claude mcp add-json local-weather '{"type":"stdio","command":"/path/to/weather-cli","args":["--api-key","abc123"],"env":{"CACHE_DIR":"/tmp"}}'

  # HTTP server with pre-configured OAuth credentials
  claude mcp add-json my-server '{"type":"http","url":"https://mcp.example.com/mcp","oauth":{"clientId":"your-client-id","callbackPort":8080}}' --client-secret
  ```

- To pipe the JSON in, pass `-` in its place: `cat server.json | claude mcp add-json <name> -`. Run the command
  outside a Claude Code session.
  [mcp › Add MCP servers from JSON configuration](https://code.claude.com/docs/en/mcp#add-mcp-servers-from-json-configuration)
- Use `--scope user` to add the server to your user configuration instead of this project's local scope.
  [mcp › Add MCP servers from JSON configuration](https://code.claude.com/docs/en/mcp#add-mcp-servers-from-json-configuration)

## Importing from other clients

- `claude mcp add-from-claude-desktop` opens an interactive dialog to select which Claude Desktop servers to import.
  Verify with `claude mcp list`. It works only on macOS and Windows Subsystem for Linux (WSL), reading the Claude
  Desktop configuration file from its standard location. Use `--scope user` to add the servers to your user
  configuration.
  [mcp › Import MCP servers from Claude Desktop](https://code.claude.com/docs/en/mcp#import-mcp-servers-from-claude-desktop)
- Imported servers keep their Claude Desktop names when valid. A name with any other character than letters, numbers,
  hyphens, and underscores, such as a space, can't be imported: the import reports each rejected name and still imports
  the other servers you selected. A name that already exists gets a numerical suffix, such as `server_1`.
  [mcp › Import MCP servers from Claude Desktop](https://code.claude.com/docs/en/mcp#import-mcp-servers-from-claude-desktop)
- `/import [codex|gemini|cursor] [--dry-run] [--yes]` brings configuration from OpenAI Codex, Google Gemini CLI, or
  Cursor on your machine into Claude Code, including MCP servers. `--dry-run` previews without writing anything, and
  `--yes` skips the interactive picker. With `-p`, `/import` lists what it found and gives you the command that
  confirms the import.
  [commands › All commands](https://code.claude.com/docs/en/commands#all-commands)
- `/import` isn't available on Amazon Bedrock, Google Cloud's Agent Platform, Microsoft Foundry, or Claude Platform on
  AWS, through a Claude apps gateway, or when you turn off
  [feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching).
  [commands › All commands](https://code.claude.com/docs/en/commands#all-commands)

## Passing servers for one run with `--mcp-config`

- `--mcp-config` loads MCP servers from JSON files or strings (space-separated), for example
  `claude --mcp-config ./mcp.json`.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
- For `claude --continue` or `claude --resume`, pass `--mcp-config` again, because Claude Code doesn't restore it.
  The exception is a background session: don't repeat launch flags when you reopen one while it runs, or when you
  resume it by full session ID with `--bg` after it stops.
  [sessions › Flags to pass again when you resume](https://code.claude.com/docs/en/sessions#flags-to-pass-again-when-you-resume)
- `claude agents` passes `--mcp-config` and `--strict-mcp-config` (skip the configured servers and load the ones from
  `--mcp-config`) through to the sessions you dispatch from agent view.
  [agent-view › Settings, plugins, and MCP servers](https://code.claude.com/docs/en/agent-view#settings-plugins-and-mcp-servers)
- With `claude agents`, repeat `--mcp-config` once per value, since the space-separated form isn't supported. Keep it
  after `agents`: placed before, `claude agents --json` fails with an `unknown option` error.
  [agent-view › Settings, plugins, and MCP servers](https://code.claude.com/docs/en/agent-view#settings-plugins-and-mcp-servers)

## Checking the connection

- `claude mcp add` and `claude mcp add-json` print an `Added ...` line on success. To check that Claude Code
  connected, run `claude mcp get <name>`. A `.mcp.json` server also needs approval.
  [mcp › Add a server from an `mcpServers` JSON block](https://code.claude.com/docs/en/mcp#add-a-server-from-an-mcpservers-json-block)
- `claude mcp add` also prints a `File modified:` line showing the configuration file it wrote.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)
- The `Added` confirmation means the entry was saved, not that the command runs: check with `claude mcp list`. The
  first check of an `npx` server can show `✘ Failed to connect` while `npx` downloads the package, so wait a moment
  and run it again.
  [mcp-quickstart › Add a local server](https://code.claude.com/docs/en/mcp-quickstart#add-a-local-server)
- `claude mcp list` shows each server with a status indicator. Some legacy Windows consoles show `√` and `×` in place
  of `✔` and `✘`.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)

  | Status | Meaning |
  | :- | :- |
  | `✔ Connected` | Ready to use. This is what you should see for `claude-code-docs` |
  | `! Connected · tools fetch failed` | The server connected but couldn't list its tools. Run `claude mcp get <name>` for the error detail |
  | `! Needs authentication` | The server is reachable but needs a browser sign-in, or a token passed with `--header`. See [Connect a server that requires sign-in](https://code.claude.com/docs/en/mcp-quickstart#connect-a-server-that-requires-sign-in) |
  | `✘ Failed to connect` | Server didn't respond. See [Troubleshooting](https://code.claude.com/docs/en/mcp-quickstart#troubleshooting) |
  | `✘ Connection error` | The connection attempt threw an error. See [Troubleshooting](https://code.claude.com/docs/en/mcp-quickstart#troubleshooting) |
  | ``⏸ Pending approval (run `claude` here and approve when asked)`` | A project-scoped server you haven't approved yet. See [Edit .mcp.json directly](https://code.claude.com/docs/en/mcp-quickstart#edit-mcp-json-directly) |
  | `⊘ Disabled for this project (re-enable via /mcp)` | A server turned off for this project by the project's `disabledMcpServers` list. See [Disable a server without removing it](https://code.claude.com/docs/en/mcp#disable-a-server-without-removing-it) |
  | `✘ Blocked by enterprise managed policy` | One of your organization's policies blocks this server, so Claude Code won't connect. Ask your administrator which policy. See [Server status](https://code.claude.com/docs/en/mcp#server-status) |

## Listing and removing servers

- Manage configured servers with these commands.
  [mcp › Managing your servers](https://code.claude.com/docs/en/mcp#managing-your-servers)

  ```bash
  # List all configured servers
  claude mcp list

  # Get details for a specific server
  claude mcp get notion

  # Remove a server
  claude mcp remove notion

  # (within Claude Code) Check server status
  /mcp
  ```

- When you remove a remote server, Claude Code also deletes the OAuth tokens and client registration it stored for
  it, but doesn't revoke the tokens at the authorization server. To revoke them, where that server supports it, run
  `claude mcp logout <name>` in your shell before `claude mcp remove <name>`.
  [mcp › Managing your servers](https://code.claude.com/docs/en/mcp#managing-your-servers)
- `claude mcp remove` confirms with a line such as `Removed MCP server "claude-code-docs" from local config` and a
  `File modified:` line.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)
- Each connected server takes some space in Claude's context window, because its tool names and server instructions
  load into every session. Removing servers you no longer use keeps that space free.
  [mcp-quickstart › Add and verify a server](https://code.claude.com/docs/en/mcp-quickstart#add-and-verify-a-server)

## Finding and building servers

- The Anthropic Directory (`claude.ai/directory`) lists reviewed connectors. You can add any remote server
  listed there with `claude mcp add`.
  [mcp › Find and build MCP servers](https://code.claude.com/docs/en/mcp#find-and-build-mcp-servers)
- Claude can scaffold a remote HTTP or local stdio server with the official `mcp-server-dev` plugin: install it with
  `/plugin install mcp-server-dev@claude-plugins-official`, then run `/mcp-server-dev:build-mcp-server`.
  [mcp › Find and build MCP servers](https://code.claude.com/docs/en/mcp#find-and-build-mcp-servers)

## Not stated by the documentation

- What the file or string passed to `--mcp-config` must contain, such as whether it needs the `mcpServers` wrapper.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
