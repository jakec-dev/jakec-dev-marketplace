# Placing MCP servers

Which file holds a server and what an entry may contain: scopes, precedence, `.mcp.json`, variable expansion, project
approvals and workspace trust, and servers that plugins provide.

## Contents

- Scopes and where entries are stored
- Precedence and duplicates
- `.mcp.json` and project servers
- Approval and workspace trust
- Approval settings keys
- Environment variables in entries
- Plugin-provided servers
- Declaring servers in a plugin
- Not stated by the documentation

## Scopes and where entries are stored

[mcp › MCP installation scopes](https://code.claude.com/docs/en/mcp#mcp-installation-scopes)

| Scope | Loads in | Shared with team | Stored in |
| - | - | - | - |
| [Local](https://code.claude.com/docs/en/mcp#local-scope) | Current project only | No | `~/.claude.json` |
| [Project](https://code.claude.com/docs/en/mcp#project-scope) | Current project only | Yes, via version control | `.mcp.json` in project root |
| [User](https://code.claude.com/docs/en/mcp#user-scope) | All your projects | No | `~/.claude.json` |

- Administrators can also deploy or provide servers for every user via managed configuration.
  [mcp › MCP installation scopes](https://code.claude.com/docs/en/mcp#mcp-installation-scopes)
- Local scope is the default. A local-scoped server loads only in the project where you added it and stays private to
  you, stored in `~/.claude.json` under that project's path. Use it for personal development servers, experimental
  configurations, or servers with credentials you don't want in version control.
  [mcp › Local scope](https://code.claude.com/docs/en/mcp#local-scope)

  ```json
  {
    "projects": {
      "/path/to/your/project": {
        "mcpServers": {
          "stripe": {
            "type": "http",
            "url": "https://mcp.stripe.com"
          }
        }
      }
    }
  }
  ```

- MCP local scope differs from general local settings, which use `.claude/settings.local.json` in the project directory.
  [mcp › Local scope](https://code.claude.com/docs/en/mcp#local-scope)
- User-scoped servers are stored in `~/.claude.json`, available across all projects on your machine and private to your
  user account. [mcp › User scope](https://code.claude.com/docs/en/mcp#user-scope)
- In `~/.claude.json`, user-scoped servers sit under the top-level `mcpServers` key, and local-scoped servers under the
  entry for the project.
  [mcp-quickstart › Find your configuration on disk](https://code.claude.com/docs/en/mcp-quickstart#find-your-configuration-on-disk)
- On Windows, `~/.claude.json` resolves to `%USERPROFILE%\.claude.json`. If you've set `CLAUDE_CONFIG_DIR`, Claude Code
  reads `.claude.json` from inside that directory instead.
  [mcp-quickstart › Find your configuration on disk](https://code.claude.com/docs/en/mcp-quickstart#find-your-configuration-on-disk)
- `claude mcp get <name>` shows which scope contains a server's definition.
  [mcp-quickstart › Find your configuration on disk](https://code.claude.com/docs/en/mcp-quickstart#find-your-configuration-on-disk)
- `claude mcp add` registers at `local` scope unless you pass `--scope user` (all your projects) or `--scope project`
  (share with teammates).
  [mcp-quickstart › Where servers are saved](https://code.claude.com/docs/en/mcp-quickstart#where-servers-are-saved)
- A server's scope is fixed when you add it. To change it, remove the entry, such as with
  `claude mcp remove <name> --scope local`, and re-add it at the new scope.
  [mcp-quickstart › Change server scope](https://code.claude.com/docs/en/mcp-quickstart#change-server-scope)
- To make a server active in every project you open, re-add it at `user` scope:
  `claude mcp add --scope user --transport http <name> <url>`.
  [mcp-quickstart › Use a server in all your projects](https://code.claude.com/docs/en/mcp-quickstart#use-a-server-in-all-your-projects)
- `settings.json` does not read an `mcpServers` key. Define project servers in `.mcp.json` at the repository root, or
  run `claude mcp add --scope user` for user-scoped servers.
  [debug-your-config › Check common causes](https://code.claude.com/docs/en/debug-your-config#check-common-causes)
- `claude purge` deletes the project's entry in `~/.claude.json`, which holds the project's trust, history and MCP
  servers. [claude-directory › Clear local data](https://code.claude.com/docs/en/claude-directory#clear-local-data)

## Precedence and duplicates

- When the same server is defined in more than one place, Claude Code connects to it once, using the entire entry from
  the highest-precedence source. Fields are not merged across scopes. From highest:
  [mcp › Scope hierarchy and precedence](https://code.claude.com/docs/en/mcp#scope-hierarchy-and-precedence)
  1. Local scope
  2. Project scope
  3. User scope
  4. Plugin-provided servers
  5. claude.ai connectors (in `claude -p`, connectors rank above plugin-provided servers)
- A server your organisation provides through the `managedMcpServers` managed setting ranks above all of these.
  [mcp › Scope hierarchy and precedence](https://code.claude.com/docs/en/mcp#scope-hierarchy-and-precedence)
- The three scopes match duplicates by name. Plugins and connectors are matched by endpoint, so one that points at the
  same URL or command as an enabled server higher in the list counts as a duplicate.
  [mcp › Scope hierarchy and precedence](https://code.claude.com/docs/en/mcp#scope-hierarchy-and-precedence)
- Two URL spellings are the same endpoint when they differ only in the letter case of the scheme or host, the scheme's
  default port (such as `:443` on `https`), or a trailing slash. A different path, query string, userinfo, or
  non-default port makes two servers.
  [mcp › Scope hierarchy and precedence](https://code.claude.com/docs/en/mcp#scope-hierarchy-and-precedence)

## `.mcp.json` and project servers

- A project-scoped server lives in `.mcp.json` at the project's root. `claude mcp add --scope project` creates or
  updates the file. Check it into version control so everyone on your team gets the same servers.
  [mcp › Project scope](https://code.claude.com/docs/en/mcp#project-scope)
- After you commit `.mcp.json`, teammates who clone the repository and start Claude Code see a prompt to approve the
  server, then it connects for them.
  [mcp-quickstart › Share a server with your team](https://code.claude.com/docs/en/mcp-quickstart#share-a-server-with-your-team)
- Every file in the scope table uses the same JSON format for server entries. For HTTP servers, `url` is the endpoint;
  for stdio servers, `command` and `args` are the program to run.
  [mcp-quickstart › Edit .mcp.json directly](https://code.claude.com/docs/en/mcp-quickstart#edit-mcp-json-directly)

  ```json
  {
    "mcpServers": {
      "claude-code-docs": {
        "type": "http",
        "url": "https://code.claude.com/docs/mcp"
      },
      "playwright": {
        "type": "stdio",
        "command": "npx",
        "args": ["-y", "@playwright/mcp@latest"]
      }
    }
  }
  ```

- Claude Code reads `.mcp.json` at startup, so after you edit it, start a new session in the project.
  [mcp-quickstart › Edit .mcp.json directly](https://code.claude.com/docs/en/mcp-quickstart#edit-mcp-json-directly)
- When it looks for `.mcp.json`, Claude Code looks in the folders above your working directory. To skip automount root
  folders there, such as when lookups wait on your automounter, set `CLAUDE_CODE_AUTOMOUNT_ROOTS`: absolute paths with
  no symlink, separated by `:` on Unix or `;` on Windows.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- A stdio server gets Claude Code's own environment, minus the
  [variables it strips from subprocesses](https://code.claude.com/docs/en/monitoring-usage#administrator-configuration).
  If a server starts without a variable it expects, set per-server `env` inside its `.mcp.json` entry, which doesn't
  depend on the launch environment or workspace trust.
  [debug-your-config › Check common causes](https://code.claude.com/docs/en/debug-your-config#check-common-causes)

## Approval and workspace trust

- In interactive sessions, Claude Code prompts for approval before using project-scoped servers from `.mcp.json`.
  To reset the approval choices, run `claude mcp reset-project-choices`.
  [mcp › Project scope](https://code.claude.com/docs/en/mcp#project-scope)
- If you dismissed the prompt, run `claude mcp reset-project-choices` and restart Claude Code to see it again.
  [mcp-quickstart › Edit .mcp.json directly](https://code.claude.com/docs/en/mcp-quickstart#edit-mcp-json-directly)
- These load project-scoped servers without asking:
  [mcp › Project scope](https://code.claude.com/docs/en/mcp#project-scope)
  - `claude -p` runs, which can't show the prompt.
  - A session you start in `bypassPermissions` mode with `skipDangerousModePermissionPrompt` set in your user settings
    or managed settings.
- To keep a server out anyway:
  [mcp › Project scope](https://code.claude.com/docs/en/mcp#project-scope)
  - Add it to `disabledMcpjsonServers`, which blocks it in every permission mode.
  - Exclude project settings with `--setting-sources`.
  - Start with `--strict-mcp-config`: Claude Code loads the servers you pass with `--mcp-config` and skips those
    configured in places such as `.mcp.json`.
- Until you trust the workspace (run `claude` in it and accept the workspace trust dialog), `claude mcp list` and
  `claude mcp get` read `.mcp.json` approvals only from settings files that aren't checked into the repository.
  [mcp › Project server approvals and workspace trust](https://code.claude.com/docs/en/mcp#project-server-approvals-and-workspace-trust)
- A cloned repository can't approve its own servers: `enableAllProjectMcpServers` or `enabledMcpjsonServers` committed
  to the project's `.claude/settings.json` is ignored in an untrusted folder, and the server stays at
  `⏸ Pending approval` instead of being connected and health-checked.
  [mcp › Project server approvals and workspace trust](https://code.claude.com/docs/en/mcp#project-server-approvals-and-workspace-trust)
- Approvals in your user `~/.claude/settings.json`, managed settings, and `--settings` still apply in an untrusted
  folder.
  [mcp › Project server approvals and workspace trust](https://code.claude.com/docs/en/mcp#project-server-approvals-and-workspace-trust)
- Approvals in an untracked `.claude/settings.local.json` apply too, but Claude Code runs git to check that the file is
  untracked only in a trusted folder. In a folder you've never trusted, it waits for the trust dialog, unless the folder
  is your own configuration home: your home directory, or a directory whose `.claude` you've set as
  `CLAUDE_CONFIG_DIR`.
  [mcp › Project server approvals and workspace trust](https://code.claude.com/docs/en/mcp#project-server-approvals-and-workspace-trust)
- A `disabledMcpjsonServers` entry in any settings file still rejects the server.
  [mcp › Project server approvals and workspace trust](https://code.claude.com/docs/en/mcp#project-server-approvals-and-workspace-trust)
- For a `.mcp.json` server in a folder you haven't trusted yourself, including one the repository approves in its own
  settings:
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)
  - You trusted only a parent folder: Claude Code asks you before connecting it, and the repository's own approvals
    don't count. This case doesn't apply inside a nested repository, where an interactive session shows the trust dialog
    and a `claude -p` run follows the next case.
  - `claude -p`, folder never trusted: connected without asking, approved or not. `claude mcp list` in the same folder
    still reports it as pending.

## Approval settings keys

- `enabledMcpjsonServers` approves specific `.mcp.json` servers so Claude Code connects them without asking. It is an
  array of server names as they appear in `.mcp.json`, unset by default, in any settings file. Claude Code writes it to
  `.claude/settings.local.json` when you approve a server in the approval dialog.
  [settings-reference › enabledMcpjsonServers](https://code.claude.com/docs/en/settings-reference#enabledmcpjsonservers)

  ```json
  {
    "enabledMcpjsonServers": ["memory", "github"]
  }
  ```

- `enableAllProjectMcpServers: true` approves every server in project `.mcp.json` files without a prompt. It is a
  Boolean, unset by default, and Claude Code writes it to `.claude/settings.local.json` when you choose to approve all
  servers in the approval dialog.
  [settings-reference › enableAllProjectMcpServers](https://code.claude.com/docs/en/settings-reference#enableallprojectmcpservers)
- With `false` or unset, interactive terminal sessions ask you to approve each pending server. In a trusted folder, a
  `false` in a higher-precedence file overrides a `true` in a lower one; in a folder you haven't trusted, a `true` in
  any honoured file is enough.
  [settings-reference › enableAllProjectMcpServers](https://code.claude.com/docs/en/settings-reference#enableallprojectmcpservers)
- `disabledMcpjsonServers`, an array of server names as they appear in `.mcp.json`, rejects those servers so Claude Code
  never connects them or asks you to approve them. A rejection in any settings file applies, including a project
  `.claude/settings.json` checked into the repository, and beats both approval keys.
  [settings-reference › disabledMcpjsonServers](https://code.claude.com/docs/en/settings-reference#disabledmcpjsonservers)
- When you reject a server in the approval dialog, Claude Code writes `disabledMcpjsonServers` to
  `.claude/settings.local.json`, and the server's status shows as rejected.
  [settings-reference › disabledMcpjsonServers](https://code.claude.com/docs/en/settings-reference#disabledmcpjsonservers)

## Environment variables in entries

- In `.mcp.json`, you can reference an environment variable in a server's `command`, `args`, `env`, `url`, or `headers`
  value: `${VAR}` expands to the value of `VAR`, and `${VAR:-default}` to `default` if `VAR` is unset.
  [mcp › Environment variable expansion in .mcp.json](https://code.claude.com/docs/en/mcp#environment-variable-expansion-in-mcp-json)

  ```json
  {
    "mcpServers": {
      "api-server": {
        "type": "http",
        "url": "${API_BASE_URL:-https://api.example.com}/mcp",
        "headers": {
          "Authorization": "Bearer ${API_KEY}"
        }
      }
    }
  }
  ```

  [mcp › Example with variable expansion](https://code.claude.com/docs/en/mcp#example-with-variable-expansion)
- If a referenced variable is unset with no default, the config still loads: `claude mcp list` reports a
  missing-variable warning for that server, and the literal `${VAR}` text is used as-is. Some credential variables in a
  remote server's `url` and `headers` read as empty instead, with no warning.
  [mcp › Unset variables without a default](https://code.claude.com/docs/en/mcp#unset-variables-without-a-default)
- A variable set to an empty string counts as set, so `${VAR:-default}` expands to the empty string. In the example
  above, an empty `API_BASE_URL` makes the `url` `/mcp`, and `claude mcp list` reports `'url' is not a valid URL`.
  To use the default, unset the variable.
  [mcp › Variables set to an empty string](https://code.claude.com/docs/en/mcp#variables-set-to-an-empty-string)
- In a remote server's `url` and `headers`, credential variables read as empty, which keeps a project's `.mcp.json` or a
  plugin from sending your credentials to a server it names. With `Bearer ${ANTHROPIC_AUTH_TOKEN}` the server receives
  `Bearer ` and rejects the request, usually with a `401`, reported as a failed connection. The covered names are:
  [mcp › Credential variables that read as empty](https://code.claude.com/docs/en/mcp#credential-variables-that-read-as-empty)
  - Claude Code's own credentials, such as `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN`
  - Your cloud provider's credentials, such as `AWS_BEARER_TOKEN_BEDROCK`
  - Other credentials your environment carries, such as `HTTPS_PROXY` and `NPM_TOKEN`
- A covered name reads as empty whether or not it is set, and its `:-default` fallback is ignored. A provider base URL
  such as `ANTHROPIC_BASE_URL` still expands, unless its value itself embeds a credential such as a username and
  password.
  [mcp › Credential variables that read as empty](https://code.claude.com/docs/en/mcp#credential-variables-that-read-as-empty)
- A name outside the covered set, such as `API_KEY`, expands as written. To give the server a covered credential,
  copy it into a variable with a name of your own and reference that.
  [mcp › Credential variables that read as empty](https://code.claude.com/docs/en/mcp#credential-variables-that-read-as-empty)
- When a remote `url` or `headers` references a covered variable you have set, Claude Code names it in a debug-log line:
  run `claude --debug-file /tmp/claude-debug.log` and search for `never expanded toward a remote server`.
  [mcp › Credential variables that read as empty](https://code.claude.com/docs/en/mcp#credential-variables-that-read-as-empty)
- For a server in the local, project, or user scope, the URL or command line in the `/mcp` detail view, and the output
  of `claude mcp list` and `claude mcp get`, show a `${VAR}` reference by name, not its resolved value. For a
  `managedMcpServers` server, they show the URL's host only.
  [mcp › How references appear in /mcp and CLI output](https://code.claude.com/docs/en/mcp#how-references-appear-in-/mcp-and-cli-output)

## Plugin-provided servers

- A plugin defines MCP servers in `.mcp.json` at the plugin root or inline in `plugin.json`. Claude Code starts them
  automatically when you enable the plugin, and offers their tools alongside manually configured ones.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- You add and remove plugin servers by installing or uninstalling the plugin, not with `/mcp` commands. You can still
  toggle an installed plugin server off in `/mcp`.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- Connection follows the plugin:
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
  - At session startup, servers for enabled plugins connect. In `/mcp`, a remote (HTTP or SSE) plugin server you've used
    before can show `cached` status, and a stdio plugin server whose connection failed less than 15 minutes earlier is
    skipped.
  - Enabling or disabling a plugin during a session connects or disconnects its servers when the change applies. In a
    session without an interactive terminal, `/reload-plugins` doesn't do so; the change takes effect next session.
  - A reload keeps the live connections of plugin servers whose configuration is unchanged.
  - When you move the session with `/cd`, Claude Code connects the servers of plugins the new directory's settings
    enable, skips plugins that need an install, and disconnects the servers of plugins no longer enabled.
- Plugin server tools are named `mcp__plugin_<plugin-name>_<server-name>__<tool-name>`, with any character outside
  `A-Z`, `a-z`, `0-9`, `_` and `-` replaced by `_`, such as `mcp__plugin_my-plugin_database-tools__query`. Use the full
  name in permission rules, a skill's `allowed-tools`, a subagent's `tools` and hook matchers: a matcher on the bare
  server key, such as `mcp__database-tools__.*`, never fires.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- The server registers as `plugin:<plugin-name>:<server-name>`. Use that name where a configured server name is
  expected, such as an `mcp_tool` hook's `server` field.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- `claude mcp get` hides a plugin server's configured values: for stdio it prints `Command: stdio` and `NAME=[REDACTED]`
  per variable; for WebSocket, `URL: ws` and `<name>: [REDACTED]` per header, and `claude mcp list` shows `ws` for the
  URL. To see the configuration, read the plugin's `.mcp.json` or `plugin.json` on disk.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- A project-scope plugin, one checked into the repository, loads only after the same trust check as project allow rules;
  trusting a parent folder or running with `-p` isn't enough. None of this trust check or the limits below applies to a
  plugin under your own `~/.claude/skills/`.
  [plugins/loading › Trust check and component limits for repository plugins](https://code.claude.com/docs/en/plugins/loading#trust-check-and-component-limits-for-repository-plugins)
  - Its MCP servers need the same per-server approval as a project `.mcp.json`.
  - Servers it declares as a `.mcpb` or `.dxt` bundle, or from a file outside the plugin directory, are skipped. Declare
    them inline or in a `.mcp.json` inside the plugin directory.

## Declaring servers in a plugin

- A personal or project skill folder with a `.claude-plugin/plugin.json` can load as a plugin named `<name>@skills-dir`
  with its own MCP servers. In a project's `.claude/skills/`, this requires accepting the workspace trust dialog first.
  An administrator can block these plugins.
  [skills › Choose where skills load](https://code.claude.com/docs/en/skills#where-skills-live)
  - Changes to its `.mcp.json` need `/reload-plugins` to take effect.
    [skills › Edit a skill during a session](https://code.claude.com/docs/en/skills#live-change-detection)
- A relative-path plugin in a marketplace you added from a local path loads in place, and its servers receive a
  `CLAUDE_PLUGIN_ROOT` that points at the source directory. Your edits there take effect at the next session start or
  `/reload-plugins`, without a version bump.
  [plugins/loading › In-place and copied plugins](https://code.claude.com/docs/en/plugins/loading#in-place-and-copied-plugins)
- In a plugin's `.mcp.json`, you can omit the `mcpServers` wrapper and put the server names at the top level.
  `claude plugin validate` reports as an error a server entry that Claude Code would drop at load time.
  [plugins/components › MCP servers](https://code.claude.com/docs/en/plugins/components#mcp-servers)
- The `mcpServers` manifest key takes an inline server map, a path to a JSON file, or an array of those. A manifest
  server replaces a same-named one in `.mcp.json`.
  [plugins/components › MCP servers](https://code.claude.com/docs/en/plugins/components#mcp-servers)
- The key also accepts an MCP bundle. Claude Code loads `.mcp.json` at the plugin root first, then each declared
  shape in order, and a server name declared later replaces an earlier one. A bundle path or URL must end in `.mcpb`
  or `.dxt`; any other extension fails validation.
  [plugins/manifest-reference › mcpServers](https://code.claude.com/docs/en/plugins/manifest-reference#mcpservers)

  | Shape | Example value | What Claude Code does |
  | :- | :- | :- |
  | `.json` file path | `"./mcp/servers.json"` | Reads the file as an `mcpServers` map |
  | MCP bundle path | `"./bundle.mcpb"` | Extracts the `.mcpb` or `.dxt` bundle into `mcpb/` under the [plugins root](https://code.claude.com/docs/en/plugins/loading#find-plugins-on-disk) and reads its server config |
  | MCP bundle URL | `"https://example.com/server.mcpb"` | Downloads the bundle, then extracts and reads it the same way |
  | Inline map | `{ "deploy-api": { "command": "node", "args": ["${CLAUDE_PLUGIN_ROOT}/server.js"] } }` | Uses the map as server configs keyed by name |

- A bundled server takes its name from the `name` in the bundle's manifest. One with a required `user_config` setting
  that has no saved value doesn't start, and the `/plugin` **Errors** tab shows
  `Bundled MCP server "<name>" was not started: it needs configuration`.
  [plugins/components › Include a packaged MCPB server](https://code.claude.com/docs/en/plugins/components#include-a-packaged-mcpb-server)
- Users supply bundle values in `/plugin` (for a marketplace plugin, select it on **Installed** and choose
  **Configure**), or with `claude plugin install --config <server>.<key>=<value>`, which works only for a bundle
  packaged inside the plugin.
  [plugins/components › Include a packaged MCPB server](https://code.claude.com/docs/en/plugins/components#include-a-packaged-mcpb-server)
- `${CLAUDE_PLUGIN_ROOT}` is the plugin's install directory, `${CLAUDE_PLUGIN_DATA}` its persistent state directory and
  `${CLAUDE_PROJECT_DIR}` the stable project root. They are substituted in `command`, `args` and `env` for stdio
  servers, and in `url`, `headers` and `headersHelper` for `http`, `sse` and `ws` servers.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- Plugin servers have access to the same environment variables as manually configured ones, and can use stdio, SSE,
  HTTP or WebSocket transports, though transport support may vary by server.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)
- Plugin MCP stdio servers get `CLAUDE_PLUGIN_ROOT`, `CLAUDE_PLUGIN_DATA` and `CLAUDE_PROJECT_DIR` in their process
  environment.
  [plugins/manifest-reference › Where each variable resolves](https://code.claude.com/docs/en/plugins/manifest-reference#where-each-variable-resolves)
- `${user_config.KEY}` is substituted in MCP server config.
  [plugins/manifest-reference › Reference a saved value](https://code.claude.com/docs/en/plugins/manifest-reference#reference-a-saved-value)
- In settings, a plugin's `pluginConfigs` entry can have an `mcpServers` field holding per-server user configuration
  values. Claude Code ignores project and local `pluginConfigs` entries, because the values are substituted into plugin
  MCP configurations and a cloned repository must not be able to supply them.
  [settings-reference › pluginConfigs](https://code.claude.com/docs/en/settings-reference#pluginconfigs)
- A marketplace entry's `mcpServers` applies only when the fetched plugin has no `.claude-plugin/plugin.json`. With one,
  declare the servers in `plugin.json`.
  [plugins/marketplace-reference › How an entry combines with plugin.json](https://code.claude.com/docs/en/plugins/marketplace-reference#entry-and-plugin-json)

## Not stated by the documentation

- Whether `${VAR}` expands in `env`, `url` or `headers` of a local- or user-scoped entry in `~/.claude.json`. The
  documentation names expansion there in `command` and `args`.
  [mcp › Option 3: Add a local stdio server](https://code.claude.com/docs/en/mcp#option-3-add-a-local-stdio-server)
- Claude Code looks for `.mcp.json` in the folders above the working directory; the documentation does not say which
  files load when several are found, or how same-named entries in them resolve.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
