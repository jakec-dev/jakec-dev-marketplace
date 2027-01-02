# Plugin components

What each component of a plugin needs: where its files go, the name the user sees, the manifest key that moves it, and
the values and paths a component can use.

## Contents

- Adding a component
- Skills and commands
- Agents and hooks
- Workflows
- MCP servers
- LSP servers
- Executables
- Themes and output styles
- Monitors
- User configuration values
- Plugin paths and stored data
- Not stated by the documentation

## Adding a component

- A plugin is built from components, such as skills, agents, hooks, and MCP servers. Each component has a default
  folder in the plugin, an optional manifest key in `.claude-plugin/plugin.json` that replaces or adds to that folder,
  and a name the user sees.
  [plugins/components › Add components to a plugin](https://code.claude.com/docs/en/plugins/components)
- After you add a component, run `/reload-plugins` in a running session or start a new one so Claude Code loads it. To
  check the component's file before loading it, run `claude plugin validate .` in your shell from the plugin
  directory.
  [plugins/components › Add components to a plugin](https://code.claude.com/docs/en/plugins/components)
- No kind of component is required.
  [plugins/components › Add each kind of component](https://code.claude.com/docs/en/plugins/components#add-each-kind-of-component)
- The manifest is the `plugin.json` file in a plugin's `.claude-plugin/` directory. It contains the plugin's metadata
  and the `userConfig` values that Claude Code prompts the user for. Claude Code loads a plugin without one. Inside
  the file, only `name` is required.
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)
- In the manifest, `description` is the text users see for the plugin in `/plugin`, and `version` keeps users on that
  version until you change it.
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)

  ```json
  {
    "name": "my-plugin",
    "version": "1.0.0",
    "description": "Review, formatting, and database tools for this team"
  }
  ```

- On Linux and WSL, `CLAUDE_CODE_TOOL_MEMORY_LIMIT` caps the memory of Bash, PowerShell and Monitor tool commands, and
  Claude Code can also count other kinds of processes it starts against the same limit. One kind is `plugin`: commands
  that plugins run. Set `CLAUDE_CODE_TOOL_MEMORY_CGROUP_EXCLUDE` to a comma-separated list of the kinds to exempt;
  Claude Code applies the cap to every kind not on the list. `none` caps every kind, and `all-new` caps only those three
  tools' commands. When it is unset, configuration that Anthropic delivers from the server decides the other capped
  kinds, and can change over time.
  [tools-reference › Memory limit on Linux and WSL](https://code.claude.com/docs/en/tools-reference#memory-limit-on-linux-and-wsl)

## Skills and commands

- A plugin skill is a `SKILL.md` file in its own directory under `skills/`. Claude reads every skill's `description`,
  and when what the user asks for matches it, Claude loads the skill's instructions and follows them.
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)
- The skill's command name is `/<plugin>:<directory>`, so `skills/review/SKILL.md` in `my-plugin` is
  `/my-plugin:review`. If you set `name` in the frontmatter, it replaces the last segment and the plugin prefix stays.
  [plugins/components › Skills](https://code.claude.com/docs/en/plugins/components#skills)
- A command is a single Markdown file the user runs by name, such as `/my-plugin:about`. A skill runs by name the same
  way and can also carry supporting files in its directory, so keep `commands/` for files you're moving over from
  `.claude/commands/`.
  [plugins/components › Commands](https://code.claude.com/docs/en/plugins/components#commands)
- You only need the `commands` manifest key to keep command files somewhere other than `commands/`, or to define a
  short command inside `plugin.json` without a separate Markdown file. When you set it, Claude Code reads it instead of
  scanning `commands/`.
  [plugins/components › Define commands in the manifest](https://code.claude.com/docs/en/plugins/components#define-commands-in-the-manifest)
- The `commands` key takes a path, an array of paths, or an object that maps each command name to either a `source`
  file or inline `content`. This manifest defines `/my-plugin:about` inline, with no Markdown file:
  [plugins/components › Define commands in the manifest](https://code.claude.com/docs/en/plugins/components#define-commands-in-the-manifest)

  ```json
  {
    "name": "my-plugin",
    "commands": {
      "about": {
        "content": "Summarize what this repository does in three sentences.",
        "description": "Summarize the repository"
      }
    }
  }
  ```

## Agents and hooks

- Each Markdown file under `agents/` defines one subagent: the frontmatter names it and says when to use it, and the
  body is its system prompt.
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)
- An agent file can't add hooks or MCP servers on its own, so add those as plugin hooks and MCP servers instead.
  [plugins/components › Frontmatter fields in plugin agents](https://code.claude.com/docs/en/plugins/components#frontmatter-fields-in-plugin-agents)
- A hook runs something automatically at a point in Claude Code's lifecycle, such as after every file edit: a shell
  command, an HTTP request, an MCP tool call, a prompt to a model, or a subagent. A plugin's hooks go in
  `hooks/hooks.json` at the plugin root.
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)

## Workflows

- The `workflows/` folder holds workflow `.js` files: a `meta` block, then a script body that orchestrates several
  subagents. In the plugin `my-plugin`, this one runs as `/my-plugin:audit-routes`:
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)

  ```javascript
  export const meta = {
    name: 'audit-routes',
    description: 'Audit every route handler for missing auth checks',
  }

  const found = await agent('List every .ts file under src/routes/.', {
    schema: { type: 'object', required: ['files'], properties: { files: { type: 'array', items: { type: 'string' } } } },
  })

  const audits = await pipeline(found.files, file =>
    agent(`Audit ${file} for missing authentication checks.`, { label: file }),
  )

  return audits.filter(Boolean)
  ```

## MCP servers

- Declare a plugin's MCP server in `.mcp.json` at the plugin root, in the same shape as a
  [project `.mcp.json`](https://code.claude.com/docs/en/mcp#project-scope). This file declares one server named `db`.
  Load the plugin and run `/mcp` to confirm the server appears as `plugin:my-plugin:db`.
  [plugins/components › MCP servers](https://code.claude.com/docs/en/plugins/components#mcp-servers)

  ```json
  {
    "mcpServers": {
      "db": {
        "command": "node",
        "args": ["${CLAUDE_PLUGIN_ROOT}/server.js"]
      }
    }
  }
  ```

- The server name is `plugin:<plugin>:<server>`, so the `db` server in `my-plugin` is `plugin:my-plugin:db` in `/mcp`.
  Use the same form to name the server in an
  [`mcp_tool` hook](https://code.claude.com/docs/en/hooks#mcp-tool-hook-fields).
  [plugins/components › Server names, tool names, and reloads](https://code.claude.com/docs/en/plugins/components#server-names-tool-names-and-reloads)
- Tool names are `mcp__plugin_<plugin>_<server>__<tool>`, so a `query` tool on that `db` server is
  `mcp__plugin_my-plugin_db__query`. That is the name to use in permission rules and hook matchers.
  [plugins/components › Server names, tool names, and reloads](https://code.claude.com/docs/en/plugins/components#server-names-tool-names-and-reloads)
- `${CLAUDE_PLUGIN_ROOT}` and the other path variables are substituted in `command`, `args`, and `env`. No quoting is
  needed in `args`, because each element is passed as one argument.
  [plugins/components › Server names, tool names, and reloads](https://code.claude.com/docs/en/plugins/components#server-names-tool-names-and-reloads)
- When the user runs `/reload-plugins` and
  [the reload applies](https://code.claude.com/docs/en/plugins/cli-reference#reloads-that-change-mcp-tools), a server
  whose configuration is unchanged keeps its connection. A server whose configuration changed reconnects, and one you
  removed disconnects.
  [plugins/components › Server names, tool names, and reloads](https://code.claude.com/docs/en/plugins/components#server-names-tool-names-and-reloads)
- The `mcpServers` manifest key also accepts a packaged server as an
  [MCPB file](https://github.com/modelcontextprotocol/mcpb), whose extension is `.mcpb` or `.dxt`. Point the key at
  the file, as a path inside the plugin or an `https://` URL. A bundle's own manifest can declare settings the server
  needs from the user in a `user_config` block.
  [plugins/components › Include a packaged MCPB server](https://code.claude.com/docs/en/plugins/components#include-a-packaged-mcpb-server)

  ```json
  {
    "name": "my-plugin",
    "mcpServers": "./servers/db.mcpb"
  }
  ```

## LSP servers

- An LSP server gives Claude diagnostics and code navigation for a language. If an
  [official code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence) already covers your
  language, install that instead of writing one. Otherwise declare the server in `.lsp.json` at the plugin root. This
  one connects the Go language server for `.go` files:
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)

  ```json
  {
    "gopls": {
      "command": "gopls",
      "args": ["serve"],
      "extensionToLanguage": {
        ".go": "go"
      }
    }
  }
  ```

- `.lsp.json` maps each server name directly to its configuration, with no wrapper object around the map. `command`
  is the binary's name, with its arguments in `args`. `extensionToLanguage` needs at least one extension, each
  starting with `.`.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- An invalid `.lsp.json` file still passes `claude plugin validate`. To check the file, load the plugin and open the
  `/plugin` **Errors** tab. If any entry is invalid, you see `Invalid LSP server config for ".lsp.json"` and Claude
  Code skips the file.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- The plugin configures the connection but doesn't install the server binary. Claude Code starts `command` by name
  from the user's `PATH`. When the binary isn't there, the server fails to start and `claude --debug` logs
  `LSP server <name> failed to start`.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- Each file extension gets one server. When two enabled servers claim the same extension, the first registered handles
  those files and the other isn't used for them, whether the servers come from one plugin or two. The `/plugin`
  **Errors** tab shows the warning `LSP server "<name>" is not used for <ext> files`.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- The `lspServers` manifest key takes the same map inline, a path to a JSON file, or an array of those, and its
  servers add to the ones in `.lsp.json`. When a manifest server has the same name as one in `.lsp.json`, the manifest
  server replaces it.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- Send a language server's log output to stderr, not stdout. Claude Code reads a server's stdout as protocol messages
  only, and accepts message headers up to 64 KiB and a message body up to 32 MiB.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- Claude Code disconnects a server that exceeds either limit or writes non-protocol output to stdout, and counts the
  disconnect as a crash for `restartOnCrash` and `maxRestarts`. When you run with `--debug`, Claude Code writes an
  error naming the cause to the debug log.
  [plugins/components › LSP servers](https://code.claude.com/docs/en/plugins/components#lsp-servers)
- If your language server starts slowly, omit `startupTimeout` from the server's `.lsp.json` or `lspServers` entry and
  set `requestTimeout` higher than the time it takes to answer the initialize request. If you don't set
  `requestTimeout`, requests time out after `60000` milliseconds.
  [plugins/components › Configure a slow language server](https://code.claude.com/docs/en/plugins/components#configure-a-slow-language-server)
- The result of a slow startup depends on whether you set `startupTimeout`:
  [plugins/components › Configure a slow language server](https://code.claude.com/docs/en/plugins/components#configure-a-slow-language-server)
  - Unset: requests wait for the server. If it takes longer than `requestTimeout` to start, Claude's LSP tool calls
    return an `is still starting` error right away until it's ready.
  - Set: if the server doesn't start within `startupTimeout`, the waiting request fails and Claude Code stops the
    server. Claude Code restarts it on the next request, up to `maxRestarts` times, which is three by default. If the
    last restart also times out, or if you set `restartOnCrash` to `false`, the server stays stopped until you run
    `/reload-plugins`.

## Executables

- Files in `bin/` at the plugin root are on the `PATH` of the Bash tool's shell while the plugin is enabled, so Claude
  can run them as bare commands. A command that Claude runs with the PowerShell tool outside the sandbox finds them on
  its `PATH` too, and a sandboxed PowerShell command doesn't.
  [plugins/components › Executables](https://code.claude.com/docs/en/plugins/components#executables)
- Make each file executable, such as with `chmod +x bin/hello-plugin`. When you ask Claude to run `hello-plugin`, the
  Bash tool result shows the script's output.
  [plugins/components › Executables](https://code.claude.com/docs/en/plugins/components#executables)

  ```bash
  #!/bin/bash
  echo "hello from my-plugin"
  ```

- Plugin `bin/` directories come after the user's own `PATH` entries, so a plugin can't shadow `git`, `ls`, or another
  system command.
  [plugins/components › Executables](https://code.claude.com/docs/en/plugins/components#executables)

## Themes and output styles

- A plugin can include colour themes and output styles. Both appear in the same pickers as the user's own. For either
  one, setting the manifest key replaces the folder scan.
  [plugins/components › Themes and output styles](https://code.claude.com/docs/en/plugins/components#themes-and-output-styles)

  | Component | Save as | Format | Appears in | Manifest key |
  | :- | :- | :- | :- | :- |
  | Theme | `themes/<slug>.json` | The [custom theme file](https://code.claude.com/docs/en/terminal-config#create-a-custom-theme) format users write in `~/.claude/themes/` | `/theme`, under the file's `name` | `experimental.themes` |
  | Output style | `output-styles/<name>.md` | The [custom output style](https://code.claude.com/docs/en/output-styles#create-a-custom-output-style) format, with `name` and `description` frontmatter | `/output-style`, as `<plugin>:<name>` | `outputStyles` |

- Plugin themes are read-only, so when a user edits one in `/theme`, the edit is saved as a copy in their own themes
  directory.
  [plugins/components › Themes and output styles](https://code.claude.com/docs/en/plugins/components#themes-and-output-styles)
- This theme, saved as `themes/dracula.json`, recolours the prompt accent and error text on the dark preset. It appears
  in `/theme` as `Dracula`, marked as from `my-plugin`:
  [plugins/components › Themes and output styles](https://code.claude.com/docs/en/plugins/components#themes-and-output-styles)

  ```json
  {
    "name": "Dracula",
    "base": "dark",
    "overrides": {
      "claude": "#bd93f9",
      "error": "#ff5555"
    }
  }
  ```

- This output style, in the plugin `my-plugin`, appears in `/output-style` as `my-plugin:terse`:
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)

  ```markdown
  ---
  name: terse
  description: Answer in as few words as possible
  keep-coding-instructions: true
  ---

  Keep every reply short. Skip preambles and summaries.
  ```

- `force-for-plugin` is an output style frontmatter field for plugin output styles only. Set to `true`, it applies the
  style automatically whenever the plugin is enabled, and overrides the user's `outputStyle` setting. If multiple
  enabled plugins set this, Claude Code uses the first one loaded. Default: `false`.
  [output-styles › Frontmatter reference](https://code.claude.com/docs/en/output-styles#frontmatter)

## Monitors

- A monitor is a shell command that runs in the background for the whole session. What it prints reaches Claude as
  notifications, so Claude can react to a log or a status change without being asked to watch it.
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)
- Claude Code starts a monitor in the background when the session starts and keeps it running until the session ends,
  unless a `when` field makes it wait for a named skill.
  [plugins/components › Explore the plugin directory](https://code.claude.com/docs/en/plugins/components#explore-the-plugin-directory)
- Save the entries in `monitors/monitors.json`. This one tails an error log:
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)

  ```json
  [
    {
      "name": "error-log",
      "command": "tail -F ./logs/error.log",
      "description": "Application error log"
    }
  ]
  ```

- A monitor's command runs in a shell, in the session's current working directory. It runs with your full user
  permissions and outside the sandbox.
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)
- Plugin monitors don't start in non-interactive mode with the `-p` flag.
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)
- A monitor's `command` gets the path variables and `${ENV_VAR}` from the environment, but never `${user_config.*}`. A
  monitor that references one doesn't start, and monitor processes don't receive `CLAUDE_PLUGIN_OPTION_<KEY>` either.
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)
- If you disable a plugin mid-session, Claude Code doesn't stop monitors that are already running. They stop when the
  session ends.
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)
- The `experimental.monitors` manifest key takes the same array inline or a path to a JSON file, and is read instead
  of `monitors/monitors.json`.
  [plugins/components › Monitors](https://code.claude.com/docs/en/plugins/components#monitors)

## User configuration values

- Declare the values your plugin needs from the user in the `userConfig` manifest key, so users don't edit
  `settings.json` themselves. Each option appears in a dialog with its `title` as the label and its `description`
  beneath it.
  [plugins/components › Ask the user for configuration values](https://code.claude.com/docs/en/plugins/components#user-configuration)
- Set `"sensitive": true` for a token or password. The dialog then masks the input, and the value is stored in
  [Claude Code's credential store](https://code.claude.com/docs/en/settings-reference#pluginconfigs) rather than
  `settings.json`. This manifest asks for an endpoint and a token:
  [plugins/components › Ask the user for configuration values](https://code.claude.com/docs/en/plugins/components#user-configuration)

  ```json
  {
    "name": "my-plugin",
    "userConfig": {
      "api_url": {
        "type": "string",
        "title": "API URL",
        "required": true,
        "description": "Base URL of your team's API"
      },
      "api_token": {
        "type": "string",
        "title": "API token",
        "required": true,
        "description": "Token for your team's API",
        "sensitive": true
      }
    }
  }
  ```

- The configuration dialog opens when the user does either of the following in a session:
  [plugins/components › When the configuration dialog appears](https://code.claude.com/docs/en/plugins/components#when-the-configuration-dialog-appears)
  - Installs the plugin with `/plugin` or `/plugin install`, and an option marked `required` has no `default` value
    and isn't set yet
  - Enables the plugin from the **Installed** tab in `/plugin`, and any option isn't set yet
- To open the same dialog at any time, the user runs `/plugin configure <plugin>@<marketplace>`.
  [plugins/components › When the configuration dialog appears](https://code.claude.com/docs/en/plugins/components#when-the-configuration-dialog-appears)
- The `claude plugin install` shell command never prompts for `userConfig` values. To set values from the shell, pass
  each one as `--config KEY=VALUE` when you install, or pipe a JSON object to
  `claude plugin configure --values-stdin` afterward.
  [plugins/components › When the configuration dialog appears](https://code.claude.com/docs/en/plugins/components#when-the-configuration-dialog-appears)
- When options remain unset, `claude plugin install` prints a `userConfig options not yet set` line.
  [plugins/components › When the configuration dialog appears](https://code.claude.com/docs/en/plugins/components#when-the-configuration-dialog-appears)

## Plugin paths and stored data

- You don't know where your plugin will be installed, so refer to its files and data through the path variables
  rather than fixed paths. They're substituted in skill, command, and agent content, in hook and monitor commands, and
  in MCP and LSP server configurations. They're also exported to hook, MCP, and LSP processes.
  [plugins/components › Reference plugin paths and store data](https://code.claude.com/docs/en/plugins/components#path-variables-and-persistent-data)
  - `${CLAUDE_PLUGIN_ROOT}`: the plugin's install directory, whose path changes when the plugin updates
  - `${CLAUDE_PLUGIN_DATA}`: a directory that survives updates, for `node_modules`, virtual environments, and caches
  - `${CLAUDE_PROJECT_DIR}`: usually the directory the session started in
- On Windows, most substituted paths use forward slashes, as in `C:/Users/you/...`. They keep their native backslashes
  in an [exec-form hook](https://code.claude.com/docs/en/hooks#exec-form-and-shell-form) and in a hook that runs
  through PowerShell, which is the default shell on Windows when Git Bash isn't installed.
  [plugins/components › Reference plugin paths and store data](https://code.claude.com/docs/en/plugins/components#path-variables-and-persistent-data)

## Not stated by the documentation

- Which commands count as the `plugin` kind for the memory cap: the documentation says only "commands that plugins
  run", and lists `mcp`, `lsp` and `hooks` as separate kinds.
  [tools-reference › Memory limit on Linux and WSL](https://code.claude.com/docs/en/tools-reference#memory-limit-on-linux-and-wsl)
