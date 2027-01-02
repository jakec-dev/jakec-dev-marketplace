# MCP servers under managed policy

An organisation's control of MCP servers: deploying a fixed set, providing servers, and allowing or denying the rest.

## Contents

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

## Choosing a control

- By default, anyone running Claude Code can connect any MCP server they choose. Anthropic reviews connectors against
  its listing criteria before adding them to the Anthropic Directory, but doesn't security-audit or manage any MCP
  server.
  [managed-mcp › Control MCP server access for your organization](https://code.claude.com/docs/en/managed-mcp)
- The restrictions cover the servers Claude Code loads itself, including the claude.ai connectors it fetches.
  Connectors in cloud and desktop app sessions have other controls.
  [managed-mcp › Control MCP server access for your organization](https://code.claude.com/docs/en/managed-mcp)
- Each pattern uses `managed-mcp.json` for a fixed set, the `managedMcpServers` managed setting for servers provided
  alongside the ones users add, or `allowedMcpServers` and `deniedMcpServers` to filter what users configure:
  [managed-mcp › Choose a pattern](https://code.claude.com/docs/en/managed-mcp#choose-a-pattern)

  | Pattern | What it does | Configure |
  | :- | :- | :- |
  | **Disable MCP** | No servers load except those that [load under exclusive control](https://code.claude.com/docs/en/managed-mcp#exclusive-control-with-managed-mcp-json) | `managed-mcp.json` with an empty server map |
  | **Fixed deployment** | Every user gets the servers you list, and servers they configure in Claude Code don't load | `managed-mcp.json` with the servers you want |
  | **Provided servers** | Every user gets the remote servers you list and keeps their own | `managedMcpServers` in managed settings |
  | **Approved catalog** | Publish a list of approved servers; users add the ones they want, anything else is blocked | `allowedMcpServers` + `allowManagedMcpServersOnly: true` |
  | **Plugin servers only** | Users can't add servers through `~/.claude.json` or `.mcp.json`; [skills-directory plugins](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings) stop loading as plugins, and servers from other plugins still load | [`strictPluginOnlyCustomization`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization) with `mcp` in the list |
  | **Soft allowlist** | Enforce an allowlist that users can broaden in their own settings | `allowedMcpServers` without `allowManagedMcpServersOnly` |
  | **Denylist only** | Block known-bad servers | `deniedMcpServers` |
  | **No restrictions** | Users add anything | Don't deploy any managed MCP configuration. If you use the [Enterprise Admin Console](https://claude.com/docs/third-party/claude-desktop/admin-console-claude-code), keep the **Allow local MCP servers** switch on |

- Claude Code has no built-in MCP server registry that users can browse. For the approved-catalog pattern, share the
  list and its `claude mcp add` commands where users will find them, or distribute the servers as plugins through a
  managed plugin marketplace.
  [managed-mcp › Choose a pattern](https://code.claude.com/docs/en/managed-mcp#choose-a-pattern)

## Where each control is set

- Every file and setting, what it controls, and how to deliver it:
  [managed-mcp › Configuration summary](https://code.claude.com/docs/en/managed-mcp#configuration-summary)

  | Surface | What it controls | Where it lives | How to deliver |
  | :- | :- | :- | :- |
  | `managed-mcp.json` | Fixed server set, exclusive control | System path: `/Library/Application Support/ClaudeCode/`, `/etc/claude-code/`, or `C:\Program Files\ClaudeCode\` | MDM, GPO, fleet management, or any process with administrator privileges. Cannot be set through server-managed settings |
  | `managedMcpServers` | Remote servers provided to every user alongside their own | Managed settings sources only; the setting has no effect elsewhere | A [managed settings source](https://code.claude.com/docs/en/admin-setup#decide-how-settings-reach-devices): server-managed settings, a gateway policy, `managed-settings.json`, MDM profile, or HKLM registry |
  | `allowedMcpServers` | Allowlist of permitted servers | Any [settings scope](https://code.claude.com/docs/en/settings#where-settings-live); [How a server is evaluated](https://code.claude.com/docs/en/managed-mcp#how-a-server-is-evaluated) says how lists from several scopes and managed sources combine | For enforcement, a [managed settings source](https://code.claude.com/docs/en/admin-setup#decide-how-settings-reach-devices): server-managed settings, `managed-settings.json`, MDM profile, or registry |
  | `deniedMcpServers` | Denylist of blocked servers | Any settings scope; [How a server is evaluated](https://code.claude.com/docs/en/managed-mcp#how-a-server-is-evaluated) says how lists from several scopes and managed sources combine | Same as `allowedMcpServers` |
  | `allowManagedMcpServersOnly` | Locks the allowlist to managed sources only | Managed settings sources only; [Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source) says which managed sources can turn it on. The setting has no effect in other scopes | Same as `allowedMcpServers` |
  | `allowClaudeInChromeWithManagedMcp` | Lets the built-in Claude in Chrome server run alongside `managed-mcp.json` | Managed settings on the device only: an MDM profile, the HKLM registry, or `managed-settings.json`. Server-managed settings and user-writable sources have no effect | MDM, GPO, fleet management, or any process with administrator privileges |
  | `allowAllClaudeAiMcps` | Loads the claude.ai connectors Claude Code fetches itself alongside `managed-mcp.json`. [A `managed-mcp.json` on the host that runs a cloud session still suppresses that session's connectors](https://code.claude.com/docs/en/managed-mcp#allow-claude-ai-connectors-alongside-the-managed-set) | Managed settings sources only; the setting has no effect elsewhere | Same as `allowedMcpServers` |

## `managed-mcp.json`

- Claude Code looks for the file at one of these paths. Any process with administrator privileges can deploy it,
  usually through device management such as Jamf, Group Policy or Intune.
  [managed-mcp › Deploy managed-mcp.json](https://code.claude.com/docs/en/managed-mcp#deploy-managed-mcp-json)

  | Platform | Path |
  | :- | :- |
  | macOS | `/Library/Application Support/ClaudeCode/managed-mcp.json` |
  | Linux and WSL | `/etc/claude-code/managed-mcp.json` |
  | Windows | `C:\Program Files\ClaudeCode\managed-mcp.json` |

- The file uses the same format as a project `.mcp.json` file:
  [managed-mcp › Deploy managed-mcp.json](https://code.claude.com/docs/en/managed-mcp#deploy-managed-mcp-json)

  ```json
  {
    "mcpServers": {
      "sentry": {
        "type": "http",
        "url": "https://mcp.sentry.dev/mcp"
      },
      "company-internal": {
        "type": "stdio",
        "command": "/usr/local/bin/company-mcp-server",
        "args": ["--config", "/etc/company/mcp-config.json"],
        "env": {
          "COMPANY_API_URL": "https://internal.example.com"
        }
      }
    }
  }
  ```

- When the file is deployed, the servers that can still load include:
  [managed-mcp › Exclusive control with managed-mcp.json](https://code.claude.com/docs/en/managed-mcp#exclusive-control-with-managed-mcp-json)
  - The servers the file defines, and servers you provide through `managedMcpServers`.
  - In-process servers that the app that started the session registers.
  - The server that Claude Code creates when a mod adds tools. To block those tools, stop user-installed mods from
    loading.
  - The built-in Claude in Chrome server, if you allow it alongside the managed set.
  - On a self-hosted runner, the `claude-code-remote` server, with only its repository tools.
- From their next launch, users can't use the servers in `.mcp.json` and `~/.claude.json` files or in plugins, and
  can't add servers with `--mcp-config`. The claude.ai connectors Claude Code fetches itself are suppressed too,
  unless you allow them.
  [managed-mcp › Exclusive control with managed-mcp.json](https://code.claude.com/docs/en/managed-mcp#exclusive-control-with-managed-mcp-json)
- Any user on the machine can read the file, so don't store API keys or other credentials in `env` blocks. Use
  `${VAR}` expansion from each user's environment, OAuth or per-user headers, or `headersHelper`.
  [managed-mcp › Authenticate with per-user credentials](https://code.claude.com/docs/en/managed-mcp#authenticate-with-per-user-credentials)

### Per-run flags

- While a `managed-mcp.json` that Claude Code can read and parse is deployed, a session that receives servers through
  `--mcp-config` behaves differently by host:
  [managed-mcp › Servers passed with `--mcp-config` or `--strict-mcp-config`](https://code.claude.com/docs/en/managed-mcp#servers-passed-with-mcp-config-or-strict-mcp-config)
  - On a workstation, Claude Code exits at startup with
    `You cannot dynamically configure MCP servers when an enterprise MCP config is present`.
  - In cloud sessions on a host with the file, such as a self-hosted runner, Claude Code skips the claude.ai
    connectors and other servers the cloud host delivers through `--mcp-config`, with a few exceptions. The session
    doesn't tell the user which; a warning on stderr names them, which a self-hosted runner records at `debug` level.
- If a user passes `--strict-mcp-config` while such a file is deployed, Claude Code exits at startup on a workstation
  and in a cloud session alike, because the flag asks to replace the managed set.
  [managed-mcp › Servers passed with `--mcp-config` or `--strict-mcp-config`](https://code.claude.com/docs/en/managed-mcp#servers-passed-with-mcp-config-or-strict-mcp-config)

### Blocking a server in the file

- To keep a `managed-mcp.json` server from loading, add a matching `deniedMcpServers` entry in managed or user
  settings. Deploying a separate `managed-mcp.json` file per user group can also keep a server from some users.
  [managed-mcp › How allowlists and denylists apply to the managed set](https://code.claude.com/docs/en/managed-mcp#how-allowlists-and-denylists-apply-to-the-managed-set)
- A server in the file needs an `allowedMcpServers` entry only if it uses `${VAR}` expansion outside `env`.
  [managed-mcp › How allowlists and denylists apply to the managed set](https://code.claude.com/docs/en/managed-mcp#how-allowlists-and-denylists-apply-to-the-managed-set)

### Confirming it is in effect

On a managed machine, run both checks:
[managed-mcp › Validate the configuration](https://code.claude.com/docs/en/managed-mcp#validate-the-configuration)

- `claude mcp list` shows only the servers in `managed-mcp.json`, plus any you provide through `managedMcpServers`.
  If a user's own servers still appear, Claude Code isn't reading the file: check its path and the permissions on its
  parent directories. If the file's servers don't appear and `MCP config diagnostics` lists errors for the
  enterprise config, fix them and have the user restart Claude Code.
  [managed-mcp › Validate the configuration](https://code.claude.com/docs/en/managed-mcp#validate-the-configuration)
- `claude mcp add --transport http test https://example.com/mcp` fails with
  `Cannot add MCP server: enterprise MCP configuration is active and has exclusive control over MCP servers`. The URL
  needn't be a real server, since the policy check rejects the command before anything is contacted.
  [managed-mcp › Validate the configuration](https://code.claude.com/docs/en/managed-mcp#validate-the-configuration)

### Disabling MCP

- Deploy a `managed-mcp.json` with an empty server map, `{"mcpServers": {}}`, to block every server except those that
  load under exclusive control. `claude mcp add` fails with the enterprise-policy error, and servers users had
  configured in Claude Code stop loading by their next session.
  [managed-mcp › Disable MCP entirely](https://code.claude.com/docs/en/managed-mcp#disable-mcp-entirely)
- `managedMcpServers` servers and anything else you allow alongside the managed set still load under an empty map,
  so leave those keys unset.
  [managed-mcp › Disable MCP entirely](https://code.claude.com/docs/en/managed-mcp#disable-mcp-entirely)

### claude.ai connectors and Claude in Chrome

- By default the file suppresses the claude.ai connectors Claude Code fetches itself, including ones an administrator
  configured in the claude.ai admin console. Set `"allowAllClaudeAiMcps": true` in a managed settings source to load
  the same connectors Claude Code would load without the file.
  [managed-mcp › Allow claude.ai connectors alongside the managed set](https://code.claude.com/docs/en/managed-mcp#allow-claude-ai-connectors-alongside-the-managed-set)
- Allowlists and denylists still apply to those connectors. The setting covers only connectors Claude Code fetches
  itself: plugin-provided servers stay suppressed.
  [managed-mcp › Allow claude.ai connectors alongside the managed set](https://code.claude.com/docs/en/managed-mcp#allow-claude-ai-connectors-alongside-the-managed-set)
- A `managed-mcp.json` on the host that runs a cloud session, such as a self-hosted runner host, suppresses that
  session's connectors whether or not you set `allowAllClaudeAiMcps`.
  [managed-mcp › Allow claude.ai connectors alongside the managed set](https://code.claude.com/docs/en/managed-mcp#allow-claude-ai-connectors-alongside-the-managed-set)
- Claude Code reads `allowAllClaudeAiMcps` only from admin-controlled tiers: server-managed settings, an
  MDM-deployed plist or HKLM registry key, or a system `managed-settings.json`. In user or project settings it has no
  effect.
  [managed-mcp › Allow claude.ai connectors alongside the managed set](https://code.claude.com/docs/en/managed-mcp#allow-claude-ai-connectors-alongside-the-managed-set)
- By default the file blocks Claude in Chrome in terminal sessions: users get no extension install prompt, a session
  with Chrome on by default starts without it and prints no warning, and `claude --chrome`, for a user who could
  otherwise run it, exits at startup with an error naming `allowClaudeInChromeWithManagedMcp`.
  [managed-mcp › Allow Claude in Chrome alongside the managed set](https://code.claude.com/docs/en/managed-mcp#allow-claude-in-chrome-alongside-the-managed-set)
- To allow it, set `"allowClaudeInChromeWithManagedMcp": true` in an MDM-deployed plist, HKLM registry key or system
  `managed-settings.json`, whichever of those Claude Code selects on that device. Claude Code reads it only from
  those device sources, even when server-managed settings deliver the rest of the policy. A `deniedMcpServers` entry
  for `claude-in-chrome` still blocks the server.
  [managed-mcp › Allow Claude in Chrome alongside the managed set](https://code.claude.com/docs/en/managed-mcp#allow-claude-in-chrome-alongside-the-managed-set)

## Provided servers (`managedMcpServers`)

- To give every user a set of remote servers without taking exclusive control, list them under `managedMcpServers` in
  a managed settings source: server-managed settings, a Claude apps gateway policy, an MDM profile or registry
  policy, or `managed-settings.json`. Users keep the servers they add.
  [managed-mcp › Provide servers through managed settings](https://code.claude.com/docs/en/managed-mcp#provide-servers-through-managed-settings)
- The value is an object keyed by server name. Each entry has the shape of an HTTP or SSE server in a project
  `.mcp.json`, including the optional `headers` and `oauth` members:
  [managed-mcp › Provide servers through managed settings](https://code.claude.com/docs/en/managed-mcp#provide-servers-through-managed-settings)

  ```json
  {
    "managedMcpServers": {
      "search": {
        "type": "http",
        "url": "https://search.example.com/mcp"
      },
      "records": {
        "type": "http",
        "url": "https://records.example.com/mcp",
        "headers": {
          "X-Records-Key": "key-issued-for-all-claude-code-users"
        }
      }
    }
  }
  ```

- Anyone who can read the managed settings on a machine, including the user, can read a header value set here. Use a
  credential issued for that whole audience, or leave `headers` out and let each user sign in with OAuth.
  [managed-mcp › Provide servers through managed settings](https://code.claude.com/docs/en/managed-mcp#provide-servers-through-managed-settings)

### Entry rules

- Claude Code loads an entry only when it passes every check below. It drops a failing entry, records a notice you can
  read with `/status`, and still loads the others:
  [managed-mcp › What an entry can contain](https://code.claude.com/docs/en/managed-mcp#what-an-entry-can-contain)
  - `type` is `http` or `sse`. `streamable-http` is accepted as an alias for `http`.
  - `url` is an `https://` URL. A plain `http://` URL is refused, including one that points at `localhost`.
  - The entry has no `command`, `args`, `env` or `headersHelper` member.
  - No value contains a `${VAR}` reference: these entries aren't expanded, so write literal values.
  - The server name contains only letters, numbers, hyphens and underscores, and no key or value contains control or
    invisible formatting characters.
- Claude Desktop has a managed setting of the same name whose value is an array of a different entry shape, so don't
  copy one into the other. Claude Code records a notice instead of loading the array form.
  [managed-mcp › What an entry can contain](https://code.claude.com/docs/en/managed-mcp#what-an-entry-can-contain)
- A Claude apps gateway runs the same checks when it boots.
  [managed-mcp › What an entry can contain](https://code.claude.com/docs/en/managed-mcp#what-an-entry-can-contain)

### Precedence and what users can change

- A provided server takes precedence over a server with the same name in local, project or user scope, and over a
  plugin server or claude.ai connector that points at the same URL.
  [managed-mcp › How provided servers load](https://code.claude.com/docs/en/managed-mcp#how-provided-servers-load)
- If you also deploy `managed-mcp.json`, both sets load, and the file's entry takes precedence when both define a
  name.
  [managed-mcp › How provided servers load](https://code.claude.com/docs/en/managed-mcp#how-provided-servers-load)
- Provided servers keep loading when `strictPluginOnlyCustomization` locks the `mcp` surface.
  [managed-mcp › How provided servers load](https://code.claude.com/docs/en/managed-mcp#how-provided-servers-load)
- To block a provided server, add a matching `deniedMcpServers` entry in managed or user settings. Provided servers
  skip the `allowedMcpServers` check.
  [managed-mcp › How provided servers load](https://code.claude.com/docs/en/managed-mcp#how-provided-servers-load)
- Without `managed-mcp.json`, a `--mcp-config` server of the same name replaces the provided one for that run and is
  checked against `allowedMcpServers`, and `--strict-mcp-config` leaves provided servers out with every other
  configured server. With the file deployed, both flags behave as under Per-run flags.
  [managed-mcp › How provided servers load](https://code.claude.com/docs/en/managed-mcp#how-provided-servers-load)
- Users can't edit or remove a provided server. `claude mcp remove` reports that the organisation provides it, and
  without `managed-mcp.json` an entry a user adds under the same name is saved but not used while yours is present.
  [managed-mcp › What users can see and change](https://code.claude.com/docs/en/managed-mcp#what-users-can-see-and-change)
- Users can still turn a provided server off for themselves in `/mcp`, which lists these under **Managed MCPs**.
  [managed-mcp › What users can see and change](https://code.claude.com/docs/en/managed-mcp#what-users-can-see-and-change)
- `claude mcp get` and `/mcp` show a provided server's URL as its host only, such as `https://mcp.example.com/…`, and
  `claude mcp get` shows header names without values.
  [managed-mcp › What users can see and change](https://code.claude.com/docs/en/managed-mcp#what-users-can-see-and-change)

### Which source supplies them

- Claude Code reads `managedMcpServers` from the managed source it selects. When that source sets
  `managedSourcesBehavior` to `"merge"`, it provides the servers from every admin source, and for a name two sources
  define, the higher-ranked source's entry applies whole.
  [managed-mcp › Where `managedMcpServers` applies](https://code.claude.com/docs/en/managed-mcp#where-managedmcpservers-applies)
- The key is never read from the user-writable HKCU registry, from parent settings an embedding host supplies, or
  from user, project or local settings files, where it is dropped with a warning.
  [managed-mcp › Where `managedMcpServers` applies](https://code.claude.com/docs/en/managed-mcp#where-managedmcpservers-applies)
- Across `managed-settings.json` and the `managed-settings.d/` files, a later `managedMcpServers` entry with the same
  name replaces the earlier one whole.
  [managed-settings › Split a file-based policy across teams](https://code.claude.com/docs/en/managed-settings#split-a-file-based-policy-across-teams)

### When they connect

- Through server-managed settings, on a machine with cached settings, Claude Code withholds the cached copy of the key
  until the server confirms the settings for the session, and waits for that before it loads MCP servers. If
  confirmation fails, the session continues without the provided servers and `/status` says they are withheld.
  [managed-mcp › When provided servers connect](https://code.claude.com/docs/en/managed-mcp#when-provided-servers-connect)
- Through server-managed settings, on a machine's first launch with nothing cached, an interactive session that starts
  before the settings arrive connects the servers when they do, and a `claude -p` run already started can finish
  without them.
  [managed-mcp › When provided servers connect](https://code.claude.com/docs/en/managed-mcp#when-provided-servers-connect)
- With gateway sign-in, the policy loads before the session starts, so neither delay nor skip happens.
  [managed-mcp › When provided servers connect](https://code.claude.com/docs/en/managed-mcp#when-provided-servers-connect)
- Running interactive sessions connect an added server without a restart, reconnect to a changed one, and disconnect
  a removed one once they read the changed settings. A `-p` run keeps a removed server until it ends.
  [managed-mcp › When provided servers connect](https://code.claude.com/docs/en/managed-mcp#when-provided-servers-connect)

## Allowlists and denylists

- `allowedMcpServers` and `deniedMcpServers` filter which configured servers can load, though some skip the
  allowlist. Both also filter `--mcp-config` servers, other than in-process `type: "sdk"` entries, and
  `--strict-mcp-config` bypasses neither.
  [managed-mcp › Policy-based control with allowlists and denylists](https://code.claude.com/docs/en/managed-mcp#policy-based-control-with-allowlists-and-denylists)
- The allowlist doesn't filter claude.ai connectors in the desktop app's local and SSH sessions. In cloud sessions, a
  connector can have a different URL that your `serverUrl` entry doesn't match.
  [managed-mcp › How `serverCommand` entries match](https://code.claude.com/docs/en/managed-mcp#how-servercommand-entries-match)
- By default, Claude Desktop checks the `claude_desktop_config.json` servers and desktop extensions that users add
  against your managed `allowedMcpServers` and `deniedMcpServers` lists, in local Code tab sessions but not in Chat or
  Cowork. `desktopMcpServersListScope` changes where they apply.
  [managed-mcp › How managed lists apply to servers users add to Claude Desktop](https://code.claude.com/docs/en/managed-mcp#local-servers-in-claude-desktop)
- To make the allowlist authoritative, set `allowedMcpServers` and `allowManagedMcpServersOnly: true` together in a
  managed settings source. With the lock off, users can broaden your allowlist from any settings file, including
  `~/.claude/settings.json`.
  [managed-mcp › Policy-based control with allowlists and denylists](https://code.claude.com/docs/en/managed-mcp#policy-based-control-with-allowlists-and-denylists)
- The `allowManagedPermissionRulesOnly` key doesn't enforce the MCP allowlist.
  [managed-mcp › Policy-based control with allowlists and denylists](https://code.claude.com/docs/en/managed-mcp#policy-based-control-with-allowlists-and-denylists)
- Each entry is an object with a single key:
  [managed-mcp › Match servers by URL, command, or name](https://code.claude.com/docs/en/managed-mcp#match-servers-by-url-command-or-name)

  | Key | Matches | Use for |
  | :- | :- | :- |
  | `serverUrl` | A remote server URL, exact or with `*` wildcards | HTTP and SSE servers |
  | `serverCommand` | The exact command and arguments that start a stdio server | Stdio servers |
  | `serverName` | The user-assigned label. Exact match only; wildcards are not expanded | Either type, but see [How `serverName` entries match](https://code.claude.com/docs/en/managed-mcp#how-servername-entries-match) |

- Unset and empty differ:
  [managed-mcp › Match servers by URL, command, or name](https://code.claude.com/docs/en/managed-mcp#match-servers-by-url-command-or-name)

  | Setting | Unset (default) | Empty array `[]` | Populated |
  | :- | :- | :- | :- |
  | `allowedMcpServers` | No servers blocked | No servers allowed, apart from [those that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check) | Only matching servers allowed, apart from [those that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check) |
  | `deniedMcpServers` | No servers blocked | No servers blocked | Matching servers blocked |

### `serverName`

- A `serverName` entry, in either list, is not a security control: a user can name any server `github`. For claude.ai
  connectors it matches the display name, which can change. To limit which servers can run, use `serverCommand` and
  `serverUrl` entries in a managed allowlist.
  [managed-mcp › How `serverName` entries match](https://code.claude.com/docs/en/managed-mcp#how-servername-entries-match)
- In `deniedMcpServers`, `serverName` accepts any non-empty string without leading or trailing whitespace, so
  `{ "serverName": "claude.ai Slack" }` blocks the connector listed under that exact name.
  [managed-mcp › How `serverName` entries match](https://code.claude.com/docs/en/managed-mcp#how-servername-entries-match)
- In `allowedMcpServers`, `serverName` is limited to letters, numbers, hyphens and underscores. Use `serverUrl` to
  allowlist a claude.ai connector Claude Code fetches itself.
  [managed-mcp › How `serverName` entries match](https://code.claude.com/docs/en/managed-mcp#how-servername-entries-match)

### `serverCommand`

- The entry is one array of the command and its arguments, such as
  `{ "serverCommand": ["npx", "-y", "@modelcontextprotocol/server-filesystem", "."] }`. Every argument must match
  exactly and in order, so dropping `-y` or adding a flag doesn't match.
  [managed-mcp › How `serverCommand` entries match](https://code.claude.com/docs/en/managed-mcp#how-servercommand-entries-match)
- The `env` block isn't compared, and some variables change what a program such as `node` loads at startup. To set the
  `env` values yourself, define the server in `managed-mcp.json`.
  [managed-mcp › How `serverCommand` entries match](https://code.claude.com/docs/en/managed-mcp#how-servercommand-entries-match)
- A denylist `serverCommand` entry blocks only the exact command, so the same server still loads with a different one.
  To limit which servers can run, allow each local one by command and each remote one by URL, then restrict the
  allowlist to managed settings.
  [managed-mcp › How `serverCommand` entries match](https://code.claude.com/docs/en/managed-mcp#how-servercommand-entries-match)

### `serverUrl`

- `*` wildcards work, including as the whole scheme. Hostname matching ignores case and a trailing FQDN dot; paths
  are case-sensitive.
  [managed-mcp › How `serverUrl` entries match](https://code.claude.com/docs/en/managed-mcp#how-serverurl-entries-match)
- With no port in the pattern, a hostname written out in full matches only the default port (443 for `https`, 80 for
  `http`), and a hostname containing `*` matches every port. This applies to both lists.
  [managed-mcp › How `serverUrl` entries match](https://code.claude.com/docs/en/managed-mcp#how-serverurl-entries-match)

  | Pattern | Allows |
  | :- | :- |
  | `https://mcp.example.com/*` | All paths on a specific domain, on port 443 only |
  | `https://mcp.example.com` | Also all paths on that domain, on port 443 only. A pattern with no path matches any path |
  | `https://mcp.example.com:8443/*` | All paths on that domain, on port 8443 only |
  | `https://mcp.example.com:*/*` | All paths on that domain, on any port, 443 included |
  | `https://*.example.com/*` | Any subdomain of `example.com`, on any port |
  | `http://localhost:*/*` | Any port on localhost |
  | `*://mcp.example.com/*` | Any scheme to a specific domain, each scheme on its default port only |

- So a denylist entry `https://staging.example.com/*` doesn't block `https://staging.example.com:8443/api`. Use
  `:*` for every port, and `*://staging.example.com:*/*` for any scheme and port.
  [managed-mcp › How `serverUrl` entries match](https://code.claude.com/docs/en/managed-mcp#how-serverurl-entries-match)

### Variables in entries

- `serverCommand` and `serverUrl` values expand `${VAR}` and `${VAR:-default}` before matching, in both the policy
  entry and the server's configuration, so `["${HOME}/bin/server"]` matches the same reference or the expanded path.
  On Windows, use a variable set there, such as `${USERPROFILE}`.
  [managed-mcp › Environment variables in `serverCommand` and `serverUrl` entries](https://code.claude.com/docs/en/managed-mcp#how-policy-entries-expand)
- The server's value expands from the live process environment. A policy entry expands from a pinned one, so a project
  or user settings file can't change what an allowlist entry means. It still depends on the launching shell for any
  variable it references, so use literal URLs and commands for entries you rely on for enforcement.
  [managed-mcp › Environment variables in `serverCommand` and `serverUrl` entries](https://code.claude.com/docs/en/managed-mcp#how-policy-entries-expand)

  | Entry list | Expands from | Expansion that would change a URL entry's scheme, host, or path scope |
  | - | - | - |
  | `allowedMcpServers` | The environment Claude Code started with, plus `env` values from managed settings | Claude Code ignores the entry |
  | `deniedMcpServers` | The same, and a variable with no startup value and no `:-default` fills from settings files outside the repository, such as user or managed settings, which only ever widens what the entry matches | The entry still matches |

## How a server is evaluated

- Before loading a server, including one from `managed-mcp.json`, Claude Code runs three checks in order, and runs
  them again when a user reconnects a server or turns a disabled one back on in `/mcp`. Apart from the desktop app's
  connectors, in-process `type: "sdk"` servers skip all three.
  [managed-mcp › How a server is evaluated](https://code.claude.com/docs/en/managed-mcp#how-a-server-is-evaluated)
  1. Merge the lists: allowlist entries from every settings scope combine. With `allowManagedMcpServersOnly` set to
     `true` in managed settings, allowlists outside managed settings don't count.
  2. Check the denylist: a match in managed settings, user settings or the `--settings` flag blocks the server, even
     if it is on the allowlist. The
     [errors page](https://code.claude.com/docs/en/errors#mcp-server-is-blocked-by-enterprise-managed-policy) also lists
     a matching entry in the project's `.claude/settings.json` as a cause of a block.
  3. Check the allowlist, unless the server skips it. If `allowedMcpServers` is set, the server must match by type:

| Server type | Allowed when it matches |
| :- | :- |
| Remote (HTTP or SSE) | A `serverUrl` entry. A `serverName` match counts only when the allowlist contains no `serverUrl` entries |
| Stdio | A `serverCommand` entry. A `serverName` match counts only when the allowlist contains no `serverCommand` entries |

- In this configuration, every remote server must match a URL and every local one a listed command, so a
  `serverName` entry added to this allowlist would never match. `dangerous-server` is blocked by name alone when the
  entry is in managed settings.
  [managed-mcp › Example configuration](https://code.claude.com/docs/en/managed-mcp#example-configuration)

  ```json
  {
    "allowedMcpServers": [
      { "serverUrl": "https://mcp.sentry.dev/*" },
      { "serverUrl": "https://*.internal.example.com/*" },
      { "serverCommand": ["python", "/usr/local/bin/approved-server.py"] }
    ],
    "deniedMcpServers": [
      { "serverName": "dangerous-server" },
      { "serverUrl": "https://*.untrusted.example.com/*" }
    ]
  }
  ```

### Servers that skip the allowlist check

These include, besides in-process `type: "sdk"` servers:
[managed-mcp › Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check)

- Every `managedMcpServers` entry, and any `managed-mcp.json` entry whose values use no `${VAR}` expansion outside
  `env`.
  [managed-mcp › Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check)
- Some built-in servers, such as the `ide` server for a running VS Code or JetBrains IDE, and Claude in Chrome in
  terminal sessions.
  [managed-mcp › Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check)
- The servers a Claude Tag session uses to read the Slack thread and post its replies.
  [managed-mcp › Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check)
- On a self-hosted runner, `claude-code-remote`, which loads with only its repository tools when no entry matches.
  [managed-mcp › Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check)
- The `claude-artifacts` server that publishes artifacts. If you denylist it, Claude might still publish with the
  built-in `Artifact` tool; to stop that, turn artifacts off for your organisation.
  [managed-mcp › Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check)

## Locks, managed sources and invalid values

- To make the managed allowlist the only one that applies, set `allowManagedMcpServersOnly` in the managed settings
  file. Users can still block servers with `deniedMcpServers` in their user settings.
  [managed-mcp › Restrict the allowlist to managed settings only](https://code.claude.com/docs/en/managed-mcp#restrict-the-allowlist-to-managed-settings-only)

  ```json
  {
    "allowManagedMcpServersOnly": true,
    "allowedMcpServers": [
      { "serverUrl": "https://api.githubcopilot.com/*" },
      { "serverUrl": "https://*.internal.example.com/*" }
    ]
  }
  ```

- Under the default `"first-wins"`, most keys are read only from the selected managed source, but these are read from
  every admin source (the user-writable HKCU registry is left out of that scan):
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
  - `allowAllClaudeAiMcps`.
  - `deniedMcpServers` and `disableClaudeAiConnectors`: an entry or a `true` in any admin source applies.
  - `allowManagedMcpServersOnly`: a `true` in any admin source turns the lock on. The managed `allowedMcpServers`
    list then comes from the highest-ranked admin source that sets one; a server-managed list replaces a lower
    source's list rather than combining with it.
  - `disableDirectMcpSkills`, the switch for skills from MCP servers other than claude.ai connectors.
- The lock blocks servers only when a managed source or parent settings supply an `allowedMcpServers` list.
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
- Without the lock, `allowedMcpServers` is read from the managed source Claude Code applies, so under `"first-wins"`
  an unselected admin source's list is ignored.
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
- When an admin source sets `allowManagedMcpServersOnly` or an `allowedMcpServers` list and that value isn't the one
  in force, `/status` and `claude doctor` name the source and key.
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
- With `managedSourcesBehavior` set to `"merge"`, `deniedMcpServers` entries from every source combine, while
  `allowedMcpServers` is taken whole from the highest-ranked source that sets it.
  [managed-settings › Compose every managed source](https://code.claude.com/docs/en/managed-settings#compose-every-managed-source)
- Claude Code enforces the `allowedMcpServers` value in the managed settings it applies and blocks one that an
  embedding host supplies as parent settings. With `allowManagedMcpServersOnly` on, the host's list applies only when
  no admin source sets one.
  [managed-settings › Let an embedding host add policy](https://code.claude.com/docs/en/managed-settings#let-an-embedding-host-add-policy)
- An invalid value in a managed source:
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)

  | Field | Behavior when present but invalid |
  | :- | :- |
  | `allowedMcpServers` | Enforced as an empty allowlist until the value is fixed, so no MCP servers that users add are admitted. Servers your organization delivers through [`managedMcpServers`](https://code.claude.com/docs/en/settings-reference#managedmcpservers) still load, and `managed-mcp.json` servers load per [Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check). An individual invalid entry is stripped and the valid subset is enforced. |
  | `strictPluginOnlyCustomization` | Treated as `true`, locking all four surfaces, when the value is neither a boolean nor an array. An array entry that this version doesn't recognize as a surface locks nothing; a status note counts such entries so you can check them for typos. |
  | `deniedMcpServers` | An individual invalid entry is stripped and the valid subset is enforced. A wholly invalid value is dropped with a warning, since denying every server would block servers the policy never named. |

## Other managed controls

- When `strictPluginOnlyCustomization` locks `mcp`, Claude Code stops loading servers from `~/.claude.json` and
  `.mcp.json`. It keeps loading `managed-mcp.json` servers, servers from `managedMcpServers`, and servers from plugins
  other than skills-directory plugins.
  [settings-reference › `strictPluginOnlyCustomization.mcp`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization-mcp)
- Blocking a claude.ai connector doesn't block a plugin that includes its own server for the same service. To block
  those, use the allowlist or denylist in the managed settings you install on each computer.
  [hipaa-setup › Restrict what Claude Code can reach from a developer's computer](https://code.claude.com/docs/en/hipaa-setup#restrict-what-claude-code-can-reach-from-a-developer’s-computer)
- A user's mod can keep a managed server from connecting. In that user's session, `/mcp` lists the server as held by
  that mod. To prevent it, stop user-installed mods from loading.
  [plugins/mods/admin › Know what happens by default](https://code.claude.com/docs/en/plugins/mods/admin#know-what-happens-by-default)
- With the managed setting `disableSideloadFlags` set to `true`, Claude Code rejects `--mcp-config` at startup and
  exits with an error naming it. In cloud sessions it starts and instead drops server-delivered `--mcp-config`
  entries, with exceptions such as in-process `type: "sdk"` entries, and ignores server-delivered mid-session MCP
  updates.
  [settings-reference › `disableSideloadFlags`](https://code.claude.com/docs/en/settings-reference#disablesideloadflags)
- Under `disableSideloadFlags`, a `--mcp-config` whose servers are all in-process `type: "sdk"` entries is still
  accepted, and users can still add servers with `claude mcp add` or `.mcp.json`. For per-server control, set
  `allowedMcpServers` as well.
  [settings-reference › `disableSideloadFlags`](https://code.claude.com/docs/en/settings-reference#disablesideloadflags)

## What users see

- Besides the startup exit for `--mcp-config` under `managed-mcp.json`:
  [managed-mcp › How restrictions appear to users](https://code.claude.com/docs/en/managed-mcp#how-restrictions-appear-to-users)

  | Restriction | What the user sees |
  | :- | :- |
  | `managed-mcp.json` is present and the user runs `claude mcp add` | `Cannot add MCP server: enterprise MCP configuration is active and has exclusive control over MCP servers` |
  | `managed-mcp.json` is present and a user who could otherwise run Claude in Chrome runs `claude --chrome` | Claude Code exits at startup with `Claude in Chrome is blocked by your organization's managed MCP configuration (managed-mcp.json). An administrator can allow it with allowClaudeInChromeWithManagedMcp in device policy.` |
  | The server is on a denylist and the user runs `claude mcp add` | `Cannot add MCP server "<name>": server is explicitly blocked by enterprise policy` |
  | The server isn't on the allowlist and the user runs `claude mcp add` | `Cannot add MCP server "<name>": not allowed by enterprise policy` |
  | [`strictPluginOnlyCustomization`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization) is `true` or includes `mcp`, and the user runs `claude mcp add` | [`Cannot add MCP server: your organization's managed settings allow only MCP servers that plugins provide`](https://code.claude.com/docs/en/errors#cannot-add-mcp-server-when-managed-settings-allow-only-plugin-servers) |
  | The **Allow local MCP servers** switch is off in the [Enterprise Admin Console](https://claude.com/docs/third-party/claude-desktop/admin-console-claude-code) and the user runs `claude mcp list` | `Your organization blocks MCP servers that run on this computer unless your admin allows them.` |
  | The user runs `claude mcp remove` on a server from `managedMcpServers` | `MCP server "<name>" is provided by your organization (managed settings) and cannot be removed locally.` |
  | `managed-mcp.json` takes effect while a terminal session is open | A notice that begins `Your organization now manages MCP servers on this computer` |
  | A previously configured server is now blocked by policy | The server disappears from `/mcp` and `claude mcp list` |
  | A server becomes blocked while a session is running, and the user selects **Reconnect** or turns it back on in `/mcp` | [`MCP server <name> is blocked by enterprise managed policy`](https://code.claude.com/docs/en/errors#mcp-server-is-blocked-by-enterprise-managed-policy) |

- A server that silently disappears gives the user no sign that policy is the reason, so tell affected users which
  servers are blocked when you roll out a new restriction.
  [managed-mcp › How restrictions appear to users](https://code.claude.com/docs/en/managed-mcp#how-restrictions-appear-to-users)

## Monitoring use

- With OpenTelemetry export configured, set `OTEL_LOG_TOOL_DETAILS=1` to include MCP server and tool names in tool
  events and on the cost and token counters, then aggregate them in your collector to see which servers users
  connect to.
  [managed-mcp › Monitor MCP usage](https://code.claude.com/docs/en/managed-mcp#monitor-mcp-usage)

## Not stated by the documentation

- What a WebSocket (`ws`) server must match under an allowlist: the type table names only remote (HTTP or SSE) and
  stdio servers.
  [managed-mcp › How a server is evaluated](https://code.claude.com/docs/en/managed-mcp#how-a-server-is-evaluated)
- Whether a `managed-mcp.json` that is read but has parse errors still keeps exclusive control.
  [managed-mcp › Servers passed with `--mcp-config` or `--strict-mcp-config`](https://code.claude.com/docs/en/managed-mcp#servers-passed-with-mcp-config-or-strict-mcp-config)
