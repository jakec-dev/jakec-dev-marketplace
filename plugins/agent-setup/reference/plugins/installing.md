# Installing and managing plugins

Installing and managing plugins as a user: scopes, adding a marketplace, the `claude plugin` and `/plugin` commands,
updates, trust and review before an install, and Anthropic's marketplaces.

## Contents

- Plugins and marketplaces
- What an enabled plugin adds and can do
- Install scopes
- Installing in a session
- `claude plugin` conventions
- `claude plugin install`
- JSON results and accepting a displayed command
- Adding a marketplace
- Private marketplaces
- Marketplaces and plugins from claude.ai
- Anthropic's marketplaces
- Marketplace tiers and refusals
- Reviewing a plugin and trust warnings
- Enabling and disabling
- Uninstalling
- Updating
- Listing plugins
- Configuring a plugin
- Managing marketplaces
- `/plugin` in a session
- The Installed tab
- Code intelligence plugins
- Not stated by the documentation

## Plugins and marketplaces

- A Claude Code plugin is a directory of skills, agents, hooks, MCP servers, or other components that Claude Code
  installs and loads as one unit. Most plugins come from a marketplace; you can also load a plugin from a folder.
  [plugins/overview › Plugins overview](https://code.claude.com/docs/en/plugins/overview)
- A plugin is a directory of components, usually with a manifest. The manifest, a JSON file at
  `.claude-plugin/plugin.json`, gives the plugin its name and can add a version, a description, and other metadata.
  [plugins/overview › Understand what a plugin is](https://code.claude.com/docs/en/plugins/overview#understand-what-a-plugin-is)
- A marketplace is a repository or directory with a `.claude-plugin/marketplace.json` file that lists plugins and where
  to fetch each one. It's a catalog, not a hosted store. You add a marketplace once, then install plugins from it by
  name, such as `commit-commands@claude-plugins-official`.
  [plugins/overview › Get plugins from a marketplace](https://code.claude.com/docs/en/plugins/overview#get-plugins-from-a-marketplace)
- A plugin marketplace isn't Claude Marketplace, the website at claude.com/marketplace where you browse plugins,
  connectors, partner products, and service partners. It isn't a marketplace you add with `/plugin marketplace add`.
  [plugins/overview › Get plugins from a marketplace](https://code.claude.com/docs/en/plugins/overview#get-plugins-from-a-marketplace)
- Before a plugin you installed gives you a skill you can run, it has to be present at each of these layers:
  [plugins/overview › Make an installed plugin available in your session](https://code.claude.com/docs/en/plugins/overview#make-an-installed-plugin-available-in-your-session)
  - **Settings**: your settings list the marketplaces you've added and the plugins that are enabled.
  - **Disk**: `~/.claude/plugins/` holds what Claude Code has fetched and installed.
  - **Session**: plugins load at startup, or when you reload plugins.
- Installing a plugin adds its skills, agents, hooks, and MCP servers to Claude Code on your machine.
  [plugins/install › Install and manage plugins](https://code.claude.com/docs/en/plugins/install)

## What an enabled plugin adds and can do

- An enabled plugin is part of every session, not only the sessions where you use it.
  [plugins/overview › What an enabled plugin adds to your sessions](https://code.claude.com/docs/en/plugins/overview#what-an-enabled-plugin-adds-to-your-sessions)
  - **Context and usage**: for each skill, agent, and command that Claude can invoke on its own, the name and
    description are in Claude's context on every turn. Those tokens count toward your usage even in sessions where
    nothing from the plugin runs. The full text of a skill or agent loads only when it's used. What the plugin's MCP
    servers add per turn follows MCP tool search.
  - **Processes**: MCP servers the plugin defines run alongside each session where it's enabled, and its hooks fire at
    their events.
  - **Permissions**: what the plugin runs, it runs as you.
- To stop a plugin without uninstalling it, disable it with `/plugin` or, in your shell, `claude plugin disable`.
  [plugins/overview › What an enabled plugin adds to your sessions](https://code.claude.com/docs/en/plugins/overview#what-an-enabled-plugin-adds-to-your-sessions)
- A Claude Code plugin you install can execute arbitrary code on your machine with your user privileges. A
  marketplace's name doesn't tell you what each plugin in it does, so review a plugin before you install it whichever
  marketplace it comes from.
  [plugins/security › Plugin security and trust](https://code.claude.com/docs/en/plugins/security)
- Here's what an installed plugin can do:
  [plugins/security › Understand what a plugin can do](https://code.claude.com/docs/en/plugins/security#understand-what-a-plugin-can-do)
  - **Hooks**: a plugin's hooks run as shell commands at points in Claude Code's lifecycle, such as before or after a
    tool call.
  - **Monitors**: a plugin's monitors run as background shell commands that Claude Code starts on its own when the
    session starts, when you reload plugins, or the first time a named skill runs.
  - **MCP and LSP servers**: Claude Code connects to the MCP servers an enabled plugin declares and gives Claude their
    tools. A stdio MCP server runs as a process that Claude Code starts on your machine. Claude Code also starts the
    language servers the plugin declares.
  - **`bin/` directory**: Claude Code adds each enabled plugin's `bin/` directory to the `PATH` of the Bash tool's
    shell, so Claude's Bash commands can run any executable there. A command that Claude runs with the PowerShell tool
    gets those directories on its `PATH` when it runs outside the sandbox, and not when it runs inside it.
  - **Skills, commands, and agents**: these enter Claude's context as instructions, so they influence what Claude does
    with the tools it already has.
  - **Updates**: when auto-update is on for the marketplace you installed a plugin from, Claude Code updates that plugin
    in the background, so the files you reviewed can change on disk.
- Claude Code's permission rules and sandbox cover the tool calls Claude makes, not the code a plugin runs by itself:
  [plugins/security › Understand what a plugin can do](https://code.claude.com/docs/en/plugins/security#understand-what-a-plugin-can-do)
  - Command hooks and monitors are shell commands that run with your full user permissions. Claude Code runs hooks,
    monitors, MCP servers and LSP servers outside the sandbox.
  - A call to one of the plugin's MCP tools, and a Bash command that runs an executable from the plugin's `bin/`, are
    tool calls, so your permission rules apply to them.
- Installing a plugin also enables it, unless its `defaultEnabled` field is `false` and you haven't enabled it yourself.
  [plugins/security › Understand what a plugin can do](https://code.claude.com/docs/en/plugins/security#understand-what-a-plugin-can-do)

## Install scopes

- Each scope records the plugin in its own settings file:
  [plugins/install › Choose an install scope](https://code.claude.com/docs/en/plugins/install#choose-an-install-scope)
  - **User scope**: the plugin is enabled for you in every project on this machine. The entry goes in `enabledPlugins`
    in `~/.claude/settings.json`.
  - **Project scope**: the plugin is enabled for everyone who works in this repository. The entry goes in
    `.claude/settings.json`, which you commit. Committing that entry turns the plugin on for your collaborators but
    doesn't download it to their machines. Each collaborator also runs
    `claude plugin install <name>@<marketplace> --scope project` once per clone.
  - **Local scope**: the plugin is enabled for you in this repository only. The entry goes in
    `.claude/settings.local.json`.
- A plugin whose author set `defaultEnabled` to start it turned off is installed but stays off until you turn it on with
  `claude plugin enable <name>` in your shell, or from the **Installed** tab of `/plugin` in a session.
  [plugins/install › Choose an install scope](https://code.claude.com/docs/en/plugins/install#choose-an-install-scope)
- When the same plugin is set at several scopes, the local setting overrides the project setting, and the project
  setting overrides the user setting.
  [plugins/install › Choose an install scope](https://code.claude.com/docs/en/plugins/install#choose-an-install-scope)
- The terminal, the desktop app's local sessions, and the VS Code extension on one computer read the same settings
  files, so a plugin you install at user scope in any of them is available in the other two.
  [plugins/install › Choose an install scope](https://code.claude.com/docs/en/plugins/install#choose-an-install-scope)
- A cloud session, including one in the browser at claude.ai/code, doesn't load the plugins in your local settings.
  [plugins/overview › Understand install scopes](https://code.claude.com/docs/en/plugins/overview#understand-install-scopes)
- To share a plugin with everyone who clones the project, run `claude plugin install` with `--scope project` and commit
  `.claude/settings.json`. Then have each person add the marketplace and run the same command in their own clone.
  [plugins/cli-reference › plugin install](https://code.claude.com/docs/en/plugins/cli-reference#plugin-install)

## Installing in a session

- To install at user scope without a confirmation step, type `/plugin install` with the plugin's name and marketplace,
  or pick the plugin from the command's suggestion list. A command that the install runs can then run without a prompt.
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)

  ```text
  /plugin install commit-commands@claude-plugins-official
  ```

- To review the plugin and choose a scope first, run `/plugin install` with the plugin's name alone, without picking a
  suggestion, which opens the plugin's details. If several marketplaces list that name, check the **Marketplace** row in
  the details pane. To browse instead, run `/plugin` with no plugin name: the panel opens on the **Discover** tab,
  which lists the plugins from your marketplaces.
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)
- If the name isn't in any of your marketplaces, you see `Plugin "<name>" not found in any marketplace`.
  [plugins/anthropic-marketplaces › Browse and install from Anthropic's marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#browse-and-install-from-anthropic’s-marketplaces)
- The details pane shows the plugin's description. It can also show:
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)
  - **Will install**: the commands, agents, skills, hooks, and MCP and LSP servers the plugin adds.
  - **Last updated**: shown for a plugin in Anthropic's official marketplace.
  - **Context cost**: for a plugin in Anthropic's official marketplace, two token estimates. **Every turn** is what the
    plugin adds to each message you send, and **When invoked** is what its skills and agents add once Claude loads
    them. To see the estimates, open the plugin from the **Marketplaces** tab in `/plugin`.
- The details pane offers three install options:
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)
  - **Install for you (user scope)**: you get the plugin in every project on this machine
  - **Install for all collaborators on this repository (project scope)**: it's enabled for everyone who works in this
    repository
  - **Install for you, in this repo only (local scope)**: you get it in this repository only
- After you select a scope, Claude Code installs the plugin, then prints an install summary. The end of the summary
  tells you whether the plugin is usable in this session yet:
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)
  - **Active now**: `Plugin is now active.`
  - **Active, but a server needs setup**: `Plugin is now active.` is followed by a note that starts
    `Its bundled MCP server needs`. The plugin's bundled MCP server can't start until you set its options. Select the
    plugin on the **Installed** tab in `/plugin` and choose **Configure**.
  - **Reload needed**: `Run /reload-plugins to apply.` The panel closes and Claude Code runs that reload for you. If the
    reload would invalidate the prompt cache, it warns and leaves the plugin pending instead. Run
    `/reload-plugins --force` to activate it anyway, which costs one uncached request.
  - **Load error**: the summary includes `The plugin couldn't` or `Part of the plugin didn't load`. Open the **Errors**
    tab in `/plugin` for the reason.
- To confirm the plugin works, type `/` and look for the plugin's skills under its name, in the form
  `/<plugin>:<skill>`. The **Installed** tab in `/plugin` lists the plugin with its scope, and `claude plugin list` in
  your shell prints the same list with `Version`, `Scope`, and `Status` lines.
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)
- On claude.com/marketplace, a plugin's **Claude Code** button copies the install command in its shell form,
  `claude plugin install <name>@claude-plugins-official`.
  [plugins/install › Install a plugin](https://code.claude.com/docs/en/plugins/install#install-a-plugin)
- To install a plugin straight from its git repository, run `/plugin install` with the repository's address in a
  terminal session. Use a GitHub `owner/repo`, an `https://` clone URL without a username, or a `git@` address. Claude
  Code installs without a confirmation step, so clone the repository and read the plugin's source first. Type
  `/plugin install` yourself, then type or paste the address.
  [plugins/install › Install from a git address](https://code.claude.com/docs/en/plugins/install#install-from-a-git-address)

  ```text
  /plugin install your-org/deploy-helper
  ```

- When the repository at that git address holds one plugin, Claude Code installs it at user scope and runs
  `/reload-plugins`. With several plugins, you see their names. Install one with
  `/plugin install <plugin>@<marketplace>`.
  [plugins/install › Install from a git address](https://code.claude.com/docs/en/plugins/install#install-from-a-git-address)
- To install a plugin from a marketplace you haven't added yet, name the marketplace source with `--marketplace` on the
  install command, in a session or from your shell. The source takes the same forms as `/plugin marketplace add`, such
  as GitHub `owner/repo`, a git URL, or a local path. Give the plugin name by itself, without an `@marketplace` suffix.
  [plugins/install › Add a marketplace and install in one command](https://code.claude.com/docs/en/plugins/install#add-a-marketplace-and-install-in-one-command)
- In a session, the `--marketplace` source can't contain spaces. If you type the command with a git address such as
  `owner/repo`, the plugin installs at user scope without a confirmation step. With a local path or a hosted
  `marketplace.json` URL, you confirm a marketplace you haven't added yet, then you choose an install scope in the
  plugin's details.
  [plugins/install › Add and install in a session](https://code.claude.com/docs/en/plugins/install#add-and-install-in-a-session)

  ```text
  /plugin install deploy-helper --marketplace your-org/plugins
  ```

- Some places you run Claude Code have no plugin browser of their own:
  [plugins/install › JetBrains, non-interactive runs, and the Agent SDK](https://code.claude.com/docs/en/plugins/install#other-places-you-run-claude-code)
  - **JetBrains IDEs**: the JetBrains plugin runs Claude Code in the IDE's terminal, so the terminal steps apply there.
  - **`claude -p`**: `/plugin` doesn't run, and Claude replies `/plugin isn't available in this environment.` Plugins
    you already installed do load. Install and manage them from your shell with `claude plugin` commands.

## `claude plugin` conventions

- Run `claude plugin <subcommand>` from your shell or a script, outside a Claude Code session. `claude plugins` is an
  alias for `claude plugin`.
  [plugins/cli-reference › claude plugin commands](https://code.claude.com/docs/en/plugins/cli-reference#claude-plugin-commands)
- Every subcommand shares these exit codes, plugin arguments, and scope values:
  [plugins/cli-reference › claude plugin commands](https://code.claude.com/docs/en/plugins/cli-reference#claude-plugin-commands)
  - **Exit codes**: `0` on success and `1` on failure. `validate` adds exit `2` for an unexpected error, and `eval` adds
    codes of its own.
  - **Plugin arguments**: a `<plugin>` argument is a plugin `name` or `name@marketplace`. When two marketplaces offer
    the same name, use the qualified form. `configure` and `restore-set-aside` take only the qualified form.
  - **Scopes**: `--scope` takes `user`, `project`, or `local`, and names the settings file the command writes to.
    `update` also takes `managed`.
- In a terminal, success lines leave out `Successfully`, as in `Installed plugin:`. When stdout or stderr isn't a
  terminal, `Successfully` stays.
  [plugins/cli-reference › claude plugin commands](https://code.claude.com/docs/en/plugins/cli-reference#claude-plugin-commands)
- The documentation's flag tables list each subcommand's commonly used options, not every option. Run
  `claude plugin --help` in your shell to see which subcommands your version has, and
  `claude plugin <subcommand> --help` for a subcommand's full option list.
  [plugins/cli-reference › Plugin commands reference](https://code.claude.com/docs/en/plugins/cli-reference)
- `claude plugin install`, `enable`, `disable`, and `uninstall` change the same settings the `/plugin` panel does. Each
  takes `--scope` to target one scope. When you omit it, `enable` and `disable` act on the most specific scope whose
  settings already list the plugin, and `install` and `uninstall` act on user scope.
  [plugins/install › Manage plugins from your shell](https://code.claude.com/docs/en/plugins/install#manage-plugins-from-your-shell)

## `claude plugin install`

- `claude plugin install <plugin> [options]` installs a plugin from one of your marketplaces. `i` is an alias for
  `install`. [plugins/cli-reference › plugin install](https://code.claude.com/docs/en/plugins/cli-reference#plugin-install)

  | Flag | Description |
  | :- | :- |
  | `-s, --scope <scope>` | Installation scope: `user`, `project`, or `local`. Defaults to `user` |
  | `--config <key=value>` | Set a [`userConfig`](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration) option the plugin's manifest declares. Repeat the flag for each option. A key written `<server>.<key>` sets a setting that a [bundled MCP server](https://code.claude.com/docs/en/plugins/components#include-a-packaged-mcpb-server) declares in its own `user_config` instead, for a bundle file shipped inside the plugin |
  | `-y, --yes` | Accept the displayed install command without the `Run this command now?` prompt. Ignored when the command runs inside a Claude Code session, such as from the Bash tool or a hook |
  | `--accept-command <sha256>` | Accept the displayed install command whose `sha256` a previous [`--json` run](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result) reported in `shownCommand`, in place of `-y`. Can't be combined with `-y`. See [Accept a displayed install command](https://code.claude.com/docs/en/plugins/cli-reference#accept-a-displayed-install-command) |
  | `--json` | Print the result as one JSON object on the last line of stdout instead of the human-readable message, for use in scripts. See [JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result) |
  | `--marketplace <source>` | Install `<plugin>`, given by its bare name, from the marketplace at `<source>`, adding the marketplace first if you haven't added it yet. See [Add a marketplace and install in one command](https://code.claude.com/docs/en/plugins/install#add-a-marketplace-and-install-in-one-command) |

- Most plugins install without a prompt. For a plugin whose marketplace entry runs a command to install it or sets a
  `headersHelper` for its download, Claude Code first prints the command and asks `Run this command now? [y/N]`.
  [plugins/cli-reference › plugin install](https://code.claude.com/docs/en/plugins/cli-reference#plugin-install)
- Pass `-y` from your own terminal to accept the displayed command without the prompt. Without a TTY, and when Claude
  runs the command:
  [plugins/cli-reference › plugin install](https://code.claude.com/docs/en/plugins/cli-reference#plugin-install)
  - **stdin or stdout isn't a TTY, and you pass neither `-y` nor `--accept-command`**: the install is refused. The
    output says the command was only displayed, and the exit code is `1`
  - **Claude runs the command through its Bash tool**: `-y` is ignored. Run the command from your own terminal instead
- `claude plugin install formatter@my-marketplace --scope project` prints
  `Successfully installed plugin: formatter@my-marketplace (scope: project)`. When nothing new is installed, the output
  says why:
  [plugins/cli-reference › plugin install](https://code.claude.com/docs/en/plugins/cli-reference#plugin-install)
  - **Already installed at that scope**: the output is
    `Plugin "formatter@my-marketplace" is already installed (scope: project)` and the exit code is `0`
  - **You decline a command-source prompt**: the output is `Aborted.` and the exit code is `1`
  - **You decline a `headersHelper` prompt, or it can't be confirmed without a TTY**: the output is
    `Aborted — the command was not run.` and the exit code is `1`
- After `claude plugin install` in your shell, start a new session to load the plugin, or run `/reload-plugins` in a
  session that's already open.
  [plugins/install › Install from your shell](https://code.claude.com/docs/en/plugins/install#install-from-your-shell)
- On a machine where no one has opened an interactive Claude Code session yet, the official marketplace isn't
  registered, so a script that installs from it runs `claude plugin marketplace add anthropics/claude-plugins-official`
  before the install.
  [plugins/install › Install from your shell](https://code.claude.com/docs/en/plugins/install#install-from-your-shell)
- Some plugins install by running a command that their marketplace names, called a `command` source.
  `claude plugin install` shows you that command and asks you to accept it before it runs. A script has no one to
  answer that prompt, so pass `--yes` there to accept it.
  [plugins/install › Install from your shell](https://code.claude.com/docs/en/plugins/install#install-from-your-shell)
- `claude plugin install deploy-helper --marketplace your-org/plugins` adds the marketplace without a confirmation
  step. A marketplace you've already added from that source is reused. A new one is added under the same organization
  policy checks as `claude plugin marketplace add`, and is declared in your user settings even when you pass
  `--scope project`. If you haven't added that marketplace yet, your terminal shows
  `Added marketplace: <name> (declared in user settings)`, and the command then installs the plugin.
  [plugins/install › Add and install from your shell](https://code.claude.com/docs/en/plugins/install#add-and-install-from-your-shell)
- When you install a plugin that declares dependencies from a marketplace, Claude Code also installs and enables the
  declared dependencies at the same scope. The success message lists them.
  [plugins/install › Plugins with dependencies](https://code.claude.com/docs/en/plugins/install#plugins-with-dependencies)

## JSON results and accepting a displayed command

- When you pass `--json` to `plugin install`, the last line of stdout is one JSON object. Parse only that line, because
  Claude Code prints any command the marketplace declares ahead of it.
  [plugins/cli-reference › JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result)
- Three fields are always present. Other fields, such as `pluginId`, `scope`, and `failureCode`, appear only when they
  apply. [plugins/cli-reference › JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result)
  - `command`: the subcommand that ran, such as `install`
  - `outcome`: `ok` or `failed`
  - `message`: a human-readable description of the result
- Two fields report how a `command` source ran:
  [plugins/cli-reference › JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result)
  - `commandPrinted`: `true` when the install succeeded and the source's command wrote to stderr
  - `commandFailed`: `true` when the source's command exited with an error, was killed by a signal, or timed out
- The `--json` option on `plugin uninstall`, `plugin update`, `plugin enable`, and `plugin disable` prints the same
  object with that subcommand's own fields.
  [plugins/cli-reference › JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result)
- A usage error, such as an invalid `--scope`, prints no result line and exits `1` with the reason on stderr.
  [plugins/cli-reference › JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result)
- On `plugin marketplace add`, `plugin marketplace remove`, and `plugin marketplace update`, `--json` prints one JSON
  object on the last line of stdout with `command`, `outcome`, and `message` fields. The `command` value is
  `marketplace-add`, `marketplace-remove`, or `marketplace-update`. This is the result of
  `claude plugin marketplace remove your-marketplace --json`:
  [plugins/cli-reference › JSON result for marketplace commands](https://code.claude.com/docs/en/plugins/cli-reference#json-result-for-marketplace-commands)

  ```json
  {"command":"marketplace-remove","outcome":"ok","marketplace":"your-marketplace","message":"Successfully removed marketplace: your-marketplace"}
  ```

- In the marketplace commands' JSON result, these fields appear only when they apply:
  [plugins/cli-reference › JSON result for marketplace commands](https://code.claude.com/docs/en/plugins/cli-reference#json-result-for-marketplace-commands)
  - `marketplace`: the name of the marketplace the command acted on
  - `failureCode`: a code for why the command failed, such as `invalid_source`
- `plugin marketplace add` and `plugin marketplace remove` can print no result line when the argument is the reserved
  name `anthropic-plugin-directory`, so check the exit code for that name.
  [plugins/cli-reference › JSON result for marketplace commands](https://code.claude.com/docs/en/plugins/cli-reference#json-result-for-marketplace-commands)
- When a `--json` run displays a marketplace-declared command and doesn't run it, the `failed` result also carries a
  `shownCommand` object. Its fields include the command as displayed, the plugin it belongs to, and the command's
  `sha256`.
  [plugins/cli-reference › Accept a displayed install command](https://code.claude.com/docs/en/plugins/cli-reference#accept-a-displayed-install-command)
- To accept exactly that command, re-run with that `sha256` as `--accept-command` from your own terminal, because the
  flag has no effect inside a Claude Code session.
  [plugins/cli-reference › Accept a displayed install command](https://code.claude.com/docs/en/plugins/cli-reference#accept-a-displayed-install-command)
- The `sha256` counts as acceptance for exactly that command, plugin, and marketplace catalog. If any of them changed
  since the command was displayed, Claude Code doesn't accept the `sha256` and shows the command again. A change that
  the run's own marketplace refresh fetches also counts as such a change.
  [plugins/cli-reference › Accept a displayed install command](https://code.claude.com/docs/en/plugins/cli-reference#accept-a-displayed-install-command)
- If `shownCommand.acceptCommandMatched` is `false`, the `sha256` you passed doesn't match the command now displayed.
  Review that command before re-running with its `sha256`.
  [plugins/cli-reference › Accept a displayed install command](https://code.claude.com/docs/en/plugins/cli-reference#accept-a-displayed-install-command)

## Adding a marketplace

- Claude Code has to know about a marketplace before you can install from it. You add a marketplace once. After that,
  its plugins appear on the **Discover** tab and install with `/plugin install <plugin>@<marketplace>` in a session or
  `claude plugin install <plugin>@<marketplace>` in your shell, where `<marketplace>` is the name the marketplace
  registered under.
  [plugins/install › Add a marketplace](https://code.claude.com/docs/en/plugins/install#add-a-marketplace)
- The marketplace name is the `name` field of the repository's `marketplace.json`, and Claude Code prints it once it
  has added the marketplace.
  [plugins/anthropic-marketplaces › Third-party marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#third-party-marketplaces)
- In a Claude Code session, run `/plugin marketplace add` followed by the marketplace's source. From your shell,
  `claude plugin marketplace add` takes the same sources. `/plugin market` also works as a shorter form of
  `/plugin marketplace`.
  [plugins/install › Add a marketplace](https://code.claude.com/docs/en/plugins/install#add-a-marketplace)

  | Source | What you type | Example |
  | :- | :- | :- |
  | GitHub repository | `owner/repo`. Add `#ref` to pin a branch or tag. | `/plugin marketplace add anthropics/claude-plugins-official`, or `/plugin marketplace add your-org/plugins#v1.2.0` to pin the `v1.2.0` tag |
  | Git repository on any host | The full clone URL. Add `#ref` to pin a branch or tag. | `/plugin marketplace add https://gitlab.example.com/your-group/your-marketplace.git#v1.0.0` |
  | Local directory or file | A relative or absolute path to a directory that holds `.claude-plugin/marketplace.json`, or to the JSON file itself. Start a relative path with `./` or `../`, because Claude Code reads a bare `name/name` as a GitHub repository. | `/plugin marketplace add ./my-marketplace` |
  | Hosted `marketplace.json` | Its `https://` URL | `/plugin marketplace add https://example.com/marketplace.json` |

- Include the `https://` prefix on every URL, or use the `git@host:path` form for SSH. If you type a bare
  `gitlab.example.com/your-group/your-marketplace.git`, Claude Code reads it as GitHub `owner/repo` shorthand and
  rejects it. [plugins/install › Add a marketplace](https://code.claude.com/docs/en/plugins/install#add-a-marketplace)
- To confirm the add worked, run `/plugin` in a Claude Code session and look for the marketplace on the
  **Marketplaces** tab.
  [plugins/install › Add a marketplace](https://code.claude.com/docs/en/plugins/install#add-a-marketplace)
- `claude plugin marketplace <subcommand>` follows the exit-code convention of the plugin commands. Its `--scope` flag
  has no `-s` short form.
  [plugins/cli-reference › claude plugin marketplace commands](https://code.claude.com/docs/en/plugins/cli-reference#claude-plugin-marketplace-commands)
- `claude plugin marketplace add <source> [options]` adds a marketplace from a GitHub repository, a git URL, a hosted
  `marketplace.json`, or a local path, and declares it in a settings file.
  [plugins/cli-reference › plugin marketplace add](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-add)

  | Flag | Description |
  | :- | :- |
  | `--scope <scope>` | Settings file to declare the marketplace in: `user`, `project`, or `local`. Defaults to `user` |
  | `--sparse <paths...>` | Limit the git checkout to these directories, for monorepos. `github` and `git` sources only |
  | `--claudeai` | Read the argument as the name of a [marketplace hosted on claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai) instead of a source |
  | `--json` | Print whether the command succeeded, and its message, as one JSON object on the last line of stdout, in the [JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#json-result-for-marketplace-commands). Has no effect with `--claudeai` |

- `<source>` takes any of the forms in this table, and its form decides the source type and how Claude Code fetches the
  marketplace.
  [plugins/cli-reference › plugin marketplace add](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-add)

  | You type | Source type | How Claude Code fetches it |
  | :- | :- | :- |
  | `owner/repo`, `owner/repo#ref`, or `owner/repo@ref` | `github` | Clones the GitHub repository, pinned to `ref` when given. Owner and repo must follow GitHub naming rules |
  | `user@host:path[.git][#ref]` | `git` | Clones over SSH |
  | An `http://` or `https://` URL that ends in `.git[#ref]` or contains `/_git/`, such as `https://example.com/repo.git` | `git` | Clones the URL, including Azure DevOps URLs |
  | `https://github.com/owner/repo` or `https://gitlab.com/namespace/project`, or the same over `http://` | `git` | Clones the URL after appending `.git` |
  | Any other `http://` or `https://` URL, including a self-hosted git host without `.git` | `url` | Fetches the URL as a `marketplace.json`. To clone a repository there instead, append `.git` |
  | `./path`, `../path`, `/path`, or `~/path` to a directory | `directory` | Reads the directory in place. On Windows, `.\`, `..\`, and `C:\` forms also work |
  | The same path forms, to a `.json` file | `file` | Reads the file in place |

- For a host whose clone URLs don't carry the `.git` suffix, such as AWS CodeCommit, add the marketplace as a git entry
  in `extraKnownMarketplaces` instead. Claude Code clones a git entry whether or not its URL ends in `.git`.
  [plugins/cli-reference › plugin marketplace add](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-add)
- Claude Code also clones a `gitlab.com` URL with nested subgroups, such as
  `https://gitlab.com/group/subgroup/project`.
  [plugins/cli-reference › plugin marketplace add](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-add)
- `claude plugin marketplace add your-org/your-marketplace --scope project` prints
  `Successfully added marketplace: your-marketplace (declared in project settings)`, using the `name` from the
  marketplace's own manifest. A repeat add or an invalid source prints one of these results instead:
  [plugins/cli-reference › plugin marketplace add](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-add)
  - **Marketplace already on disk**: the output is
    `Marketplace 'your-marketplace' already on disk — declared in project settings` and the exit code is `0`
  - **Unrecognized source**: the output is `Invalid marketplace source format. Try: owner/repo, https://..., or ./path`
    and the exit code is `1`
  - **Bare host such as `gitlab.example.com/team/plugins`**: the add fails as an invalid `owner/repo` shorthand, and
    the message tells you to add `https://` or use a local path

## Private marketplaces

- A private marketplace is one in a repository you need credentials to clone, on GitHub or any other git host. You add
  it with the same `/plugin marketplace add` or `claude plugin marketplace add` command as a public one. Claude Code
  clones it with the git credentials already on your machine and never prompts, so each way of connecting has a
  requirement:
  [plugins/install › Add a private marketplace](https://code.claude.com/docs/en/plugins/install#add-a-private-marketplace)
  - **HTTPS**: your git credential helpers apply, so access you set up with `gh auth login`, the macOS Keychain, or
    `git-credential-store` works. Git's prompts and askpass programs are off, including one set in `GIT_ASKPASS`, so
    the clone fails instead of prompting when git would have to ask for a credential.
  - **SSH**: the host must already be in your `known_hosts` file and the key must work without a passphrase prompt. If
    your git setup names an SSH program in `GIT_SSH_COMMAND`, `GIT_SSH`, or your git config's `core.sshCommand`, Claude
    Code runs that program.
  - **GitHub `owner/repo` shorthand**: Claude Code checks whether your SSH key authenticates to `github.com`, then
    clones over SSH if it does and over HTTPS if it doesn't. Set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` to skip that check
    and always clone over HTTPS.
- The same credentials apply when you run `/plugin install`, `/plugin marketplace update`, and `claude plugin update`.
  [plugins/install › Add a private marketplace](https://code.claude.com/docs/en/plugins/install#add-a-private-marketplace)
- If your organization registers the marketplace for you through managed settings, you don't add it yourself.
  [plugins/install › Add a private marketplace](https://code.claude.com/docs/en/plugins/install#add-a-private-marketplace)

## Marketplaces and plugins from claude.ai

- Your claude.ai account is a separate source of plugins, alongside the marketplaces you install from:
  [plugins/install › Plugins from your claude.ai account](https://code.claude.com/docs/en/plugins/install#plugins-from-your-claude-ai-account)
  - **What arrives**: every plugin you turn on for your claude.ai account, and every plugin your organization turns on
    for its members. In a terminal session they sync in the background each time you start Claude Code while signed in
    with that account.
  - **Where you see them**: in `/plugin`, and in `claude plugin list` under the ID `<name>@synced`. You can turn one off
    at your own scope unless your organization requires it.
  - **What doesn't go the other way**: plugins you install with `/plugin` or `claude plugin install` stay on this
    machine and aren't added to your claude.ai account.
- The **Installed** tab in `/plugin` also lists the plugins synced from your claude.ai account. Enable or disable one
  there, unless your organization marked the plugin as required. To remove one, turn the plugin off on claude.ai.
  [plugins/install › Manage plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/install#manage-plugins-synced-from-claude-ai)
- When Claude Code syncs an added or removed plugin into an interactive session, you can see
  `Plugins changed. Run /reload-plugins to activate.` in that session. Run `/reload-plugins` there to load the change,
  or leave it for the next time you start Claude Code.
  [plugins/install › Manage plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/install#manage-plugins-synced-from-claude-ai)
- In terminal sessions where plugins sync from your claude.ai account, claude.ai can also list plugin marketplaces for
  you, such as your organization's plugin library and your own claude.ai uploads. You add one of these by its name
  rather than by a source:
  [plugins/install › Add a marketplace from claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai)
  - **Inside a session**: run `/plugin` and go to the **Marketplaces** tab, which lists the marketplaces from
    claude.ai. Select one there to add it.
  - **From your shell**: run `claude plugin marketplace list`, which prints them in a `From claude.ai:` section. Then
    run `claude plugin marketplace add` with the `--claudeai` flag and the name shown in the list.

  ```bash
  claude plugin marketplace add --claudeai claudeai-organization-library
  ```

- Claude Code registers a claude.ai marketplace under a local name that starts with `claudeai-`, derived from the name
  that claude.ai lists it under. For example, a marketplace listed as "Organization library" becomes
  `claudeai-organization-library`. Install its plugins by that name, for example with
  `claude plugin install <plugin>@claudeai-organization-library`.
  [plugins/install › Add a marketplace from claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai)
- If you sign out, or sign in to a different claude.ai organization, a marketplace added from claude.ai stays
  configured but shows no plugins, and the plugins you already installed from it keep loading.
  [plugins/install › Add a marketplace from claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai)
- The `From claude.ai:` section can also list git-based marketplaces shared through claude.ai, and it prints a source
  for each of those. Add them by that source, not with `--claudeai`.
  [plugins/install › Add a marketplace from claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai)
- With `--claudeai`, `claude plugin marketplace add` refuses `--scope` and `--sparse`. The marketplace is hosted for
  your account, not declared in a settings file, so you can't share it through a project's `.claude/settings.json`.
  [plugins/cli-reference › plugin marketplace add](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-add)

## Anthropic's marketplaces

- Anthropic's official plugin marketplace for Claude Code is a catalog of plugins in the
  `anthropics/claude-plugins-official` GitHub repository. Its name is `claude-plugins-official`, as in
  `/plugin install commit-commands@claude-plugins-official`.
  [plugins/anthropic-marketplaces › Anthropic's marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces)
- Besides the official `claude-plugins-official` marketplace, Anthropic publishes topic-specific marketplaces, such as
  `anthropics/skills` and `anthropics/knowledge-work-plugins`, which you add in a Claude Code session with
  `/plugin marketplace add <owner>/<repo>`.
  [plugins/anthropic-marketplaces › Anthropic's marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#anthropic’s-marketplaces)
- Claude Code adds the official marketplace the first time you start an interactive terminal session, unless a managed
  policy or the `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL` variable blocks it.
  [plugins/anthropic-marketplaces › Anthropic's marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#anthropic’s-marketplaces)
- Most of what the official marketplace lists comes from partners and other authors rather than from Anthropic: tool
  vendors publish plugins that connect Claude Code to their services, and Anthropic maintains a smaller set of its own,
  such as `commit-commands`, `code-review`, `feature-dev`, and the language server plugins. To see what's in it, use
  the **Discover** tab of `/plugin` in a Claude Code session, which you can search, or browse
  [Claude Marketplace](https://claude.com/marketplace/plugins) on the web.
  [plugins/anthropic-marketplaces › Find plugins in the official marketplace](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#find-plugins-in-the-official-marketplace)
- Claude Marketplace on the web shows install counts and marks some plugins **Anthropic verified**. On GitHub,
  `.claude-plugin/marketplace.json` in the marketplace's repository is the catalog itself.
  [plugins/anthropic-marketplaces › Browse and install from Anthropic's marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#browse-and-install-from-anthropic’s-marketplaces)
- Anthropic's directory is separate from these marketplaces. The directory is the catalog on claude.ai. A plugin you
  add from the directory on claude.ai reaches Claude Code through account sync.
  [plugins/anthropic-marketplaces › Browse and install from Anthropic's marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#browse-and-install-from-anthropic’s-marketplaces)
- Many popular plugins aren't in any Anthropic marketplace. They're in their authors' own marketplaces, usually a
  GitHub repository with a `.claude-plugin/marketplace.json` at its root. Anthropic doesn't review third-party
  marketplaces. To use one, add its repository in a Claude Code session with `/plugin marketplace add <owner>/<repo>`,
  then install with `/plugin install <plugin>@<marketplace-name>`.
  [plugins/anthropic-marketplaces › Third-party marketplaces](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#third-party-marketplaces)
- The community marketplace, `claude-community` in `anthropics/claude-plugins-community`, is deprecated, and plugins you
  installed from it may stop loading.
  [plugins/anthropic-marketplaces › Deprecated `claude-community` marketplace](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#add-the-community-marketplace)
- If you sign in to Claude Code with a claude.ai account, switch to the community plugin's copy on claude.ai to keep
  using it:
  [plugins/anthropic-marketplaces › Deprecated `claude-community` marketplace](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#add-the-community-marketplace)
  1. Add the plugin to your account at claude.ai/plugins, then start Claude Code again, which downloads it in the
     background.
  2. To confirm the download, run `claude plugin list` in your shell and look for `<plugin>@synced` under
     `Synced from claude.ai`. It can show as not loaded until you disable the community copy.
  3. In your shell, run `claude plugin disable <plugin>@claude-community` so that your next session loads the claude.ai
     copy. For a plugin installed at project scope, run it in the project with `--scope local` to disable it for you
     alone.
- If you sign in another way, or the community plugin isn't on claude.ai or doesn't sync, look for it in the official
  marketplace or its author's marketplace. After you install it, disable the community copy with
  `claude plugin disable <plugin>@claude-community`.
  [plugins/anthropic-marketplaces › Deprecated `claude-community` marketplace](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#add-the-community-marketplace)
- The `claude-code-plugins` marketplace in `anthropics/claude-code` is deprecated. To add a plugin, run
  `claude plugin install <plugin>@claude-plugins-official` in your shell, and skip any tutorial step that runs
  `/plugin marketplace add anthropics/claude-code`.
  [plugins/anthropic-marketplaces › Deprecated `claude-code-plugins` marketplace](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#deprecated-claude-code-plugins-marketplace)
- Unless you have one of the two plugins below, you can leave your `claude-code-plugins` plugins and the marketplace as
  they are. They update from the `claude-plugins-official` repository.
  [plugins/anthropic-marketplaces › Deprecated `claude-code-plugins` marketplace](https://code.claude.com/docs/en/plugins/anthropic-marketplaces#deprecated-claude-code-plugins-marketplace)
  - **`ralph-wiggum`**: this plugin is now `ralph-loop`, and its commands start with `/ralph-loop:`. If those commands
    aren't available, run `claude plugin install ralph-loop@claude-plugins-official` in your shell.
  - **`claude-opus-4-5-migration`**: this plugin is retired, so remove it by running
    `claude plugin uninstall claude-opus-4-5-migration@claude-code-plugins` in your shell.

## Marketplace tiers and refusals

- A marketplace's name places it in one of three tiers: official, community, or third-party. Claude Code accepts the
  official and community names for marketplaces sourced from `github.com/anthropics/` repositories. A marketplace that
  a coworker or your organization publishes is third-party.
  [plugins/security › Identify Anthropic's marketplaces by name](https://code.claude.com/docs/en/plugins/security#marketplace-tiers)

  | Tier | Which marketplaces |
  | :- | :- |
  | Official | The [official marketplace names](https://code.claude.com/docs/en/plugins/security#official-marketplace-names), such as `claude-plugins-official` |
  | Community | `claude-community`, `claude-plugins-community`, and `healthcare` |
  | Third-party | Every other marketplace |

- Whatever the tier, a plugin you install can run code with your user privileges.
  [plugins/overview › Tell Anthropic's marketplaces from third-party ones](https://code.claude.com/docs/en/plugins/overview#tell-anthropic’s-marketplaces-from-third-party-ones)
- Where the `claude-community` catalog pins a plugin to a commit SHA, which it does for nearly every entry, Claude Code
  refuses to install a different commit.
  [plugins/security › Identify Anthropic's marketplaces by name](https://code.claude.com/docs/en/plugins/security#marketplace-tiers)
- These marketplace names make up the official tier: `claude-plugins-official`, `claude-code-marketplace`,
  `claude-code-plugins`, `anthropic-marketplace`, `anthropic-plugins`, `agent-skills`, `anthropic-agent-skills`,
  `life-sciences`, `knowledge-work-plugins`, `claude-for-legal`, `claude-for-financial-services`,
  `financial-services-plugins`, `first-party-plugins`, `claude-tag-plugins`.
  [plugins/security › Official marketplace names](https://code.claude.com/docs/en/plugins/security#official-marketplace-names)
- Claude Code refuses to load a marketplace or to install a plugin in these cases, each with its own error message:
  [plugins/security › Untrusted marketplace sources and failed integrity checks](https://code.claude.com/docs/en/plugins/security#untrusted-marketplace-sources-and-failed-integrity-checks)
  - **Untrusted marketplace source**: when a marketplace you added uses an official or community name but its source is
    outside `github.com/anthropics/`, Claude Code stops loading the marketplace and the plugins you installed from it.
    The error is
    [Marketplace is registered from an untrusted source](https://code.claude.com/docs/en/errors#marketplace-is-registered-from-an-untrusted-source).
  - **Archive integrity**: when a marketplace entry pins an `archive` source to a `sha256` digest and the downloaded
    file's digest doesn't match it, Claude Code refuses the install. The error is
    [Plugin archive integrity check failed](https://code.claude.com/docs/en/errors#plugin-archive-integrity-check-failed).
- The `sha256` pin is separate from the community catalog's commit SHA pin, which selects the git commit to check out.
  [plugins/security › Untrusted marketplace sources and failed integrity checks](https://code.claude.com/docs/en/plugins/security#untrusted-marketplace-sources-and-failed-integrity-checks)

## Reviewing a plugin and trust warnings

- Before you install a plugin, look at what it adds and where it comes from. In your shell, run
  `claude plugin marketplace list` to print the source each marketplace was added from, such as a GitHub repository or
  a directory.
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)
- In the details pane's **Will install** section, for a plugin Anthropic has no published component data for, the
  section shows what the marketplace entry declares, or a note: `Components will be discovered at installation` for a
  plugin stored inside the marketplace, or `Component summary not available for remote plugin` for one fetched from
  elsewhere.
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)
- The **Will install** section shows that a hook exists but not what it runs. In the plugin's directory in its
  repository, besides `hooks/hooks.json`, read these files:
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)
  - **`.mcp.json`**: each server's command or URL
  - **`bin/`**: every file in the directory
- The `Component inventory` that `claude plugin details` prints, for a clone loaded with `--plugin-dir` or for an
  installed plugin, lists the plugin's skills and commands, agents, hooks with each hook's event, and MCP and LSP
  servers. The installed copy it reads is under `~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/`.
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)
- The details pane you open from the **Discover** or **Marketplaces** tab in `/plugin` shows the same trust warning for
  each plugin.
  [plugins/security › Recognize when Claude Code refuses or warns](https://code.claude.com/docs/en/plugins/security#recognize-when-claude-code-refuses-or-warns)
- The warning reads the same whatever marketplace the plugin comes from. If your organization sets `pluginTrustMessage`
  in managed settings, Claude Code appends that text to the warning.
  [plugins/security › Trust warning before you install](https://code.claude.com/docs/en/plugins/security#trust-warning-before-you-install)

  ```text
  Plugins can run code on your computer, with access to your files and shell. Make sure you trust a plugin before installing, updating, or using it. Anthropic does not control what MCP servers, files, or other software are included in plugins and cannot verify that they will work as intended or that they won't change. See each plugin's homepage for more information.
  ```

- When `claude plugin install` or `claude plugin enable` prints `Review what <plugin> can do`, read the lines under it.
  They list broad permissions the plugin gives itself, such as running any shell command without asking. If you don't
  accept them, remove the plugin. The warning needs
  [feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching).
  [plugins/security › Permissions warning after you install](https://code.claude.com/docs/en/plugins/security#permissions-warning-after-you-install)
- The permissions warning doesn't list everything a plugin can run, such as MCP servers.
  [plugins/security › Permissions warning after you install](https://code.claude.com/docs/en/plugins/security#permissions-warning-after-you-install)

## Enabling and disabling

- `claude plugin enable <plugin> [options]` enables a disabled plugin. For a plugin synced from claude.ai, pass
  `<name>@synced` as the plugin.
  [plugins/cli-reference › plugin enable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-enable)

  | Flag | Description |
  | :- | :- |
  | `-s, --scope <scope>` | Scope to enable at: `user`, `project`, or `local`. Auto-detected when omitted |
  | `--json` | Print the result as one JSON object on the last line of stdout, in the [same format as `plugin install --json`](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result) |

- Without `--scope`, `plugin enable` checks your settings files in the order local, project, user, and uses the first
  scope that mentions the plugin. `claude plugin enable formatter` prints
  `Successfully enabled plugin: formatter (scope: project)`, naming the scope it detected.
  [plugins/cli-reference › plugin enable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-enable)
- If you pass a `--scope` where the plugin isn't declared, the command either writes an override or fails:
  [plugins/cli-reference › plugin enable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-enable)
  - **A scope that takes precedence over the declaring one**: Claude Code writes an override at the scope you passed.
    For example, `claude plugin disable formatter --scope local` turns off a project-enabled plugin for you alone
  - **Any other scope**: the command fails with
    `Plugin "formatter" is installed at project scope, not user. Use --scope project or omit --scope to auto-detect.`
- If the plugin is already enabled at the resolved scope, the command prints `Plugin "formatter" is already enabled`
  and exits `1`. With `--json`, the result has `"failureCode": "already_in_goal_state"` and
  `"alreadyInGoalState": true`, so a script can treat that case as success.
  [plugins/cli-reference › plugin enable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-enable)
- When the plugin declares dependencies, Claude Code enables them too. The command fails in these cases:
  [plugins/cli-reference › plugin enable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-enable)
  - **A dependency is not installed**: enable fails and prints the `claude plugin install` command for each missing
    dependency
  - **A dependency is blocked by your organization's plugin policy**: enable fails and names the blocked dependency
  - **A dependency is set to `false` at a scope with higher precedence than the target scope**: enable fails. Enable
    the dependency at that scope, or pass `--scope` to write there
- `claude plugin disable [plugin] [options]` disables a plugin without uninstalling it. For a plugin synced from
  claude.ai, pass `<name>@synced` as the plugin.
  [plugins/cli-reference › plugin disable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-disable)

  | Flag | Description |
  | :- | :- |
  | `-a, --all` | Disable every enabled plugin. Can't be combined with a plugin name or `--scope` |
  | `-s, --scope <scope>` | Scope to disable at: `user`, `project`, or `local`. Auto-detected when omitted |
  | `--json` | Print the result as one JSON object on the last line of stdout, in the [same format as `plugin install --json`](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result) |

- Without `--scope`, `plugin disable` auto-detects the scope in the same local, project, user order as
  `plugin enable`. `claude plugin disable formatter` prints `Successfully disabled plugin: formatter (scope: project)`.
  [plugins/cli-reference › plugin disable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-disable)
- If you pass neither a plugin name nor `--all`, Claude Code prints
  `Please specify a plugin name or use --all to disable all plugins` and exits `1`. Disabling a plugin that is already
  disabled prints `Plugin "formatter" is already disabled` and exits `1`, as `plugin enable` does for an
  already-enabled plugin.
  [plugins/cli-reference › plugin disable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-disable)
- `plugin disable` fails for a plugin that is still required:
  [plugins/cli-reference › plugin disable](https://code.claude.com/docs/en/plugins/cli-reference#plugin-disable)
  - **Another enabled plugin depends on it**: the command fails and names the dependents to disable first
  - **Your organization requires it as a synced plugin**: the command fails and saves nothing
- When you disable a plugin from a marketplace and another enabled plugin still needs it, Claude Code refuses and prints
  a chained command that disables both in the right order.
  [plugins/install › Plugins with dependencies](https://code.claude.com/docs/en/plugins/install#plugins-with-dependencies)

## Uninstalling

- `claude plugin uninstall <plugin> [options]` removes an installed plugin from one scope. `remove` and `rm` are
  aliases for `uninstall`.
  [plugins/cli-reference › plugin uninstall](https://code.claude.com/docs/en/plugins/cli-reference#plugin-uninstall)

  | Flag | Description |
  | :- | :- |
  | `-s, --scope <scope>` | Uninstall from scope: `user`, `project`, or `local`. Defaults to `user` |
  | `--keep-data` | Preserve the plugin's persistent data directory, `~/.claude/plugins/data/<id>/` |
  | `--prune` | Also remove auto-installed [dependencies](https://code.claude.com/docs/en/plugins/dependencies) that no remaining plugin needs |
  | `-y, --yes` | Skip the `--prune` confirmation prompt. Required with `--prune` when stdin or stdout isn't a TTY |
  | `--json` | Print the result as one JSON object on the last line of stdout, in the [same format as `plugin install --json`](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result). Can't be combined with `--prune` |

- `claude plugin uninstall formatter@my-marketplace --scope project` prints
  `Successfully uninstalled plugin: formatter (scope: project)`. When the plugin isn't installed at that scope, the
  command prints a line that starts `Failed to uninstall plugin "formatter@my-marketplace":` and exits `1`.
  [plugins/cli-reference › plugin uninstall](https://code.claude.com/docs/en/plugins/cli-reference#plugin-uninstall)
- If the failure line continues with `"formatter" was not uninstalled:` and names a settings file, Claude Code couldn't
  confirm that the scope's settings no longer switch the plugin on, so the plugin stays installed with everything it
  saved. With `--json`, the result carries `failureCode: "settings_still_on"`.
  [plugins/cli-reference › plugin uninstall](https://code.claude.com/docs/en/plugins/cli-reference#plugin-uninstall)
- If you uninstall a plugin that's still installed at another scope or in another project, Claude Code keeps the
  plugin's stored options and secrets and data directory, `~/.claude/plugins/data/<id>/`. With `--json`, you see
  `keptData: false` both when Claude Code deletes the directory and when another installation is the only reason it
  remains.
  [plugins/cli-reference › What an uninstall deletes and keeps](https://code.claude.com/docs/en/plugins/cli-reference#what-an-uninstall-deletes-and-keeps)
- When you uninstall the plugin's only remaining installation, Claude Code deletes the options, secrets, and data
  directory. Some or all of them can still remain, for example:
  [plugins/cli-reference › What an uninstall deletes and keeps](https://code.claude.com/docs/en/plugins/cli-reference#what-an-uninstall-deletes-and-keeps)
  - If you pass `--keep-data`, or select the **Yes, uninstall and keep its data** option when `/plugin` asks about the
    data, the data directory remains
  - When another installed plugin uses the same folder, such as one whose ID differs from this one only in letter case,
    the data directory remains
  - When Claude Code can't read the list of installed plugins back after it removes the plugin from that scope, the
    options, secrets, and data directory all stay, because the plugin may still be installed at another scope. The
    uninstall still succeeds. The message lists what stayed and how to delete it, and with `--json` the result carries
    `savedKept: "install_records_unreadable"`
- In these cases, you see `keptData: true` with `--json`, or `· data preserved` if `/plugin` asked about the data.
  [plugins/cli-reference › What an uninstall deletes and keeps](https://code.claude.com/docs/en/plugins/cli-reference#what-an-uninstall-deletes-and-keeps)
- When Claude Code deletes the options and secrets, it also deletes the files extracted into `~/.claude/plugins/mcpb/`
  from the plugin's MCP bundles. It keeps them while another plugin uses an identical bundle. Any extracted files you
  still find there are cleaned up automatically once no session has used them for the `cleanupPeriodDays` period.
  [plugins/cli-reference › What an uninstall deletes and keeps](https://code.claude.com/docs/en/plugins/cli-reference#what-an-uninstall-deletes-and-keeps)
- When you choose **Uninstall** for a plugin that this repository's `.claude/settings.json` enables, whether from the
  **Installed** tab or with `/plugin uninstall`, Claude Code asks whether to disable it for you or uninstall it for
  everyone:
  [plugins/install › Uninstall a plugin the project enables](https://code.claude.com/docs/en/plugins/install#uninstall-a-plugin-the-project-enables)
  - **Disable for me**: Claude Code writes `false` for the plugin in your `.claude/settings.local.json` and leaves it
    installed for the project.
  - **Uninstall for everyone**: Claude Code removes the plugin from the shared `.claude/settings.json`.
- When you uninstall a plugin from a marketplace that has dependencies, auto-installed dependencies stay until you run
  `claude plugin prune` in your shell.
  [plugins/install › Plugins with dependencies](https://code.claude.com/docs/en/plugins/install#plugins-with-dependencies)
- To remove a plugin you no longer trust, run `claude plugin uninstall <plugin>` in your shell with the `--scope` you
  installed it at. Add `--prune` to also remove auto-installed dependencies that no remaining plugin needs. Then
  restart any open sessions, which still run the plugin.
  [plugins/security › Remove a plugin you no longer trust](https://code.claude.com/docs/en/plugins/security#remove-a-plugin-you-no-longer-trust)
- After the uninstall, the plugin's files stay on disk under `~/.claude/plugins/cache/` for at least 14 days before a
  background sweep removes them. After you uninstall your last plugin, orphaned directories stay until you install
  another. To delete the files now, remove the plugin's directory under
  `~/.claude/plugins/cache/<marketplace>/<plugin>/` yourself. The uninstall doesn't revoke the plugin's MCP sign-in
  tokens either. If you don't trust the marketplace's owner, remove the marketplace too.
  [plugins/security › Remove a plugin you no longer trust](https://code.claude.com/docs/en/plugins/security#remove-a-plugin-you-no-longer-trust)

## Updating

- Plugins update automatically when the marketplace they came from has auto-update turned on. After a session starts,
  Claude Code refreshes those marketplaces and updates the on-disk copies of the plugins you installed from them. To
  load the new versions in a running session, run `/reload-plugins`. Otherwise, they load by the next time you start
  Claude Code.
  [plugins/install › Keep plugins updated](https://code.claude.com/docs/en/plugins/install#keep-plugins-updated)
- These are the auto-update defaults for each kind of marketplace:
  [plugins/install › Keep plugins updated](https://code.claude.com/docs/en/plugins/install#keep-plugins-updated)
  - **On by default**: `claude-plugins-official` and the other official marketplace names except
    `knowledge-work-plugins` and `first-party-plugins`, plus marketplaces added from claude.ai.
  - **Off by default**: most other marketplaces, including the community marketplace, third-party marketplaces, and
    local development marketplaces.
- To turn auto-update on or off for a marketplace, run `/plugin` in a Claude Code session and go to the
  **Marketplaces** tab. Select the marketplace to open its menu, then turn auto-update on or off.
  [plugins/install › Turn auto-update on or off for a marketplace](https://code.claude.com/docs/en/plugins/install#turn-auto-update-on-or-off-for-a-marketplace)
- To update one plugin, open it on the **Installed** tab in `/plugin` during a session and select **Update now**, or
  run `claude plugin update <plugin>@<marketplace>` in your shell.
  [plugins/install › Update plugins now](https://code.claude.com/docs/en/plugins/install#update-plugins-now)
- There's no command that updates every plugin at once. To update the plugins you installed from one marketplace at
  once, go to the **Marketplaces** tab in `/plugin`, select the marketplace, and choose **Update marketplace**. That
  refreshes the marketplace's listing, updates the plugins you installed from it, and reports any plugin it left for
  you to update yourself.
  [plugins/install › Update plugins now](https://code.claude.com/docs/en/plugins/install#update-plugins-now)
- A plugin with a `command` source or with a marketplace entry that sets a `headersHelper` command isn't updated by
  **Update marketplace**, so you update it from its view on the **Installed** tab or with
  `claude plugin update <plugin>@<marketplace>`.
  [plugins/install › Update plugins now](https://code.claude.com/docs/en/plugins/install#update-plugins-now)
- If you run `claude plugin marketplace update` in your shell with no name, it refreshes every marketplace's listing
  but leaves your installed plugins at their current versions.
  [plugins/install › Update plugins now](https://code.claude.com/docs/en/plugins/install#update-plugins-now)
- `claude plugin update <plugin> [options]` updates a plugin to the latest version its marketplace offers. The new
  version loads in your next session, or after you run `/reload-plugins` in a running one.
  [plugins/cli-reference › plugin update](https://code.claude.com/docs/en/plugins/cli-reference#plugin-update)

  | Flag | Description |
  | :- | :- |
  | `-s, --scope <scope>` | Scope to update: `user`, `project`, `local`, or `managed`. Auto-detected when omitted |
  | `-y, --yes` | Accept a changed install command from a [command-source](https://code.claude.com/docs/en/plugins/host-marketplace) plugin, without the prompt. Required when stdin or stdout isn't a TTY, unless you pass `--accept-command` |
  | `--accept-command <sha256>` | Accept the marketplace-declared command whose `sha256` a previous [`--json` run](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result) reported in `shownCommand`, in place of `-y`. Can't be combined with `-y` |
  | `--json` | Print the result as one JSON object on the last line of stdout, in the [same format as `plugin install --json`](https://code.claude.com/docs/en/plugins/cli-reference#plugin-json-result) |

- `claude plugin update formatter@my-marketplace` prints
  `Checking for updates for plugin "formatter@my-marketplace"…`, then the result. When nothing is newer, it prints
  `formatter is already at the latest version (1.0.0).` and exits `0`, unless it retries the plugin's dependency
  install and that install fails.
  [plugins/cli-reference › plugin update](https://code.claude.com/docs/en/plugins/cli-reference#plugin-update)
- If you omit `--scope`, `plugin update` updates the plugin at the most specific scope it's installed at for your
  current project, checking local, project, user, then managed.
  [plugins/cli-reference › Which scope the command updates](https://code.claude.com/docs/en/plugins/cli-reference#which-scope-the-command-updates)
- `managed` is the one scope you can update but not install to.
  [plugins/cli-reference › Which scope the command updates](https://code.claude.com/docs/en/plugins/cli-reference#which-scope-the-command-updates)
- You can pass `plugin update` a bare plugin name, which the command matches against your installed plugins. When
  installed plugins from different marketplaces share the name, the command refuses the update and lists the qualified
  `plugin-name@marketplace-name` commands to run instead.
  [plugins/cli-reference › Update by bare name](https://code.claude.com/docs/en/plugins/cli-reference#update-by-bare-name)
- When the plugin is already at its latest version, `plugin update` can also retry an unfinished dependency install in
  its cached copy. If the retry fails, the output is `Failed to update plugin "formatter@my-marketplace"` with the
  reason and the exit code is `1`.
  [plugins/cli-reference › Retry an unfinished dependency install](https://code.claude.com/docs/en/plugins/cli-reference#retry-an-unfinished-dependency-install)

## Listing plugins

- `claude plugin list [options]` lists installed plugins with their version, scope, and status.
  [plugins/cli-reference › plugin list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-list)

  | Flag | Description |
  | :- | :- |
  | `--json` | Print the list as JSON |
  | `--available` | Also list marketplace plugins that aren't installed, or are installed only for other projects. Has no effect without `--json` |
  | `--data-size [plugin]` | Measure each installed plugin's [saved data directory](https://code.claude.com/docs/en/plugins/cli-reference#what-an-uninstall-deletes-and-keeps), or only the named plugin's, given as `name@marketplace`. Has no effect without `--json`. If the name has no install record, the command prints `--data-size names a plugin that is not installed` and exits `1` instead of printing the list |

- Claude Code groups the human-readable output by how each plugin loads:
  [plugins/cli-reference › plugin list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-list)
  - **`Installed plugins:`**: plugins you installed from a marketplace
  - **`Session-only plugins (--plugin-dir / --plugin-url):`**: plugins loaded by those flags in the same command, as in
    `claude --plugin-dir ./my-plugin plugin list`
  - **`Skills-directory plugins (.claude/skills/*):`**: plugins Claude Code found in a skills directory
  - **`Synced from claude.ai`**: plugins synced from your claude.ai account
- With nothing in any group, Claude Code prints
  ``No plugins installed. Use `claude plugin install` to install a plugin.``
  [plugins/cli-reference › plugin list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-list)
- With `--json`, Claude Code prints an array with one object per installation. `id`, `version`, `scope`, `enabled`, and
  `installPath` are always present, and the others appear only when they apply.
  [plugins/cli-reference › JSON output](https://code.claude.com/docs/en/plugins/cli-reference#json-output)

  | Field | Type | Description |
  | :- | :- | :- |
  | `id` | string | `name@marketplace` for installs, `name@inline` for session-only plugins, `name@skills-dir` for skills-directory plugins, `name@synced` for plugins synced from claude.ai |
  | `version` | string | For a marketplace install, the [version Claude Code computed](https://code.claude.com/docs/en/plugins/loading#versions-and-updates) at install. For a session-only, skills-directory, or synced plugin, the manifest's `version`, or `unknown` when it declares none |
  | `scope` | string | `user`, `project`, `local`, or `managed` for installs; `user` or `project` for skills-directory plugins; `session` for session-only plugins; `synced` for plugins synced from claude.ai |
  | `enabled` | boolean | Whether the plugin is enabled in your merged settings |
  | `installPath` | string | Directory the plugin loads from, except for a plugin that sessions [load in place](https://code.claude.com/docs/en/plugins/loading#in-place-and-copied-plugins) from its marketplace's folder |
  | `readFromFolder` | string | For a plugin that sessions [load in place](https://code.claude.com/docs/en/plugins/loading#in-place-and-copied-plugins) from its marketplace's folder, the plugin's source directory inside that folder |
  | `folderVersion` | string | With `readFromFolder`, the plugin's `version` as Claude Code loaded it from that folder, which can differ from the `version` field above. Absent when the plugin didn't load or declares no version |
  | `installedAt` | string | ISO timestamp of the install. Marketplace installs only |
  | `lastUpdated` | string | ISO timestamp of the last update. Marketplace installs only |
  | `projectPath` | string | Project the install belongs to. `project` and `local` scope only |
  | `mcpServers` | object | The plugin's MCP server definitions, when a marketplace-installed plugin has any |
  | `mcpServerNamespace` | string | The `<plugin-name>` part of each [`plugin:<plugin-name>:<server-name>` server name](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers). Present with the `mcpServers` field |
  | `errors` | array of strings | Load errors |
  | `notes` | array of strings | Warnings that aren't load errors, such as authoring issues or [packages that aren't installed](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-fails-or-is-skipped) |
  | `errorDetails` | array of objects | One object per `errors` entry, giving its diagnostic `type` and the names it refers to, such as the plugin, marketplace, server, or file. The `cause` field on some objects names what went wrong, such as `not-enabled` or `not-cached` |
  | `noteDetails` | array of objects | The same detail objects for each `notes` entry |
  | `hasUserConfig` | boolean | Present and `true` when the plugin loaded and its manifest declares [`userConfig` options](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration). Absent for a plugin that failed to load, whatever its manifest declares |
  | `requiredByOrganization` | boolean | Present and `true` for a synced plugin that [your organization requires](https://code.claude.com/docs/en/plugins/loading#control-which-synced-plugins-load) |
  | `projectEnabled` | boolean | Whether the project's shared `.claude/settings.json` turns the plugin on. Marketplace installs only |
  | `dataDirSize` | object | With `--data-size`, the size of the plugin's [saved data directory](https://code.claude.com/docs/en/plugins/cli-reference#what-an-uninstall-deletes-and-keeps) as `bytes` and `human`; absent when the directory is missing or empty. Marketplace installs only |
  | `dataDirUnreadable` | boolean | With `--data-size`, `true` when the saved data directory exists but couldn't be measured. Marketplace installs only |

- With `--json --available`, Claude Code prints one object instead of an array. The object's `installed` field contains
  the array of installed-plugin objects. The `available` field contains one object per marketplace plugin that isn't
  installed, or is installed only for other projects. Each object in `available` has these fields:
  [plugins/cli-reference › JSON output](https://code.claude.com/docs/en/plugins/cli-reference#json-output)

  | Field | Type | Description |
  | :- | :- | :- |
  | `pluginId` | string | `name@marketplace` |
  | `name` | string | The plugin's name in the marketplace |
  | `marketplaceName` | string | The marketplace that offers it |
  | `source` | string or object | The marketplace entry's [source](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources): a string for a relative path, an object otherwise |
  | `description` | string | The entry's description, when it has one |
  | `version` | string | The entry's version, when it declares one |
  | `installCount` | number | Install count, when Claude Code has one for the plugin |
  | `onlyInOtherProjects` | boolean | Present and `true` when the plugin is installed only for other projects |
  | `notInSettings` | boolean | Present whenever `onlyInOtherProjects` is present. The value is `true` when no settings that apply in this project turn the plugin on or off, otherwise `false` |

- In your shell, `claude plugin details <name>` for an installed plugin prints an `Always-on` line, the number of tokens
  the plugin adds to every session where it's enabled, and per-component rows that show which skill or agent
  contributes most.
  [plugins/install › See what an installed plugin adds to your sessions](https://code.claude.com/docs/en/plugins/install#see-what-an-installed-plugin-adds-to-your-sessions)

## Configuring a plugin

- `claude plugin configure <plugin>` shows an installed plugin's `userConfig` options and which are set, or saves
  values piped in on stdin.
  [plugins/cli-reference › plugin configure](https://code.claude.com/docs/en/plugins/cli-reference#plugin-configure)

  | Flag | Description |
  | :- | :- |
  | `--values-stdin` | Read option values from stdin as a JSON object of single-line strings and save them. Options you leave out keep their saved values |
  | `--json` | Print the result as one JSON object on stdout. Without `--values-stdin`, the object carries the options' `schema` and `choices`, their starting `inputs`, and the `configured` and `unconfigured` option names. With `--values-stdin`, it carries the `saved` option names and, when they could be read back, the `unconfigured` ones |

- Without flags, the command lists each option with up to three labels: `required` or `optional`, then `sensitive` for
  an option the manifest declares sensitive, then `set` or `not set`. It prints no saved values. With `--json`, the
  output includes the saved values of options that aren't sensitive, and never the text of a sensitive one.
  [plugins/cli-reference › plugin configure](https://code.claude.com/docs/en/plugins/cli-reference#plugin-configure)
- To save values, write them to a file as a JSON object that maps option keys to string values, then pass the file on
  stdin. This example sets one option named `api_url` from a file `values.json` that contains
  `{"api_url": "https://example.com"}`:
  [plugins/cli-reference › plugin configure](https://code.claude.com/docs/en/plugins/cli-reference#plugin-configure)

  ```bash
  claude plugin configure formatter@my-marketplace --values-stdin < values.json
  ```

- Claude Code validates each value against the option's declared type and prints
  `Configuration saved. Restart Claude Code to apply it.` If you pass a key the manifest doesn't declare, or a value
  that fails validation, the command saves nothing, prints `Failed to save configuration:` with the reason, and exits
  `1`. With `--json`, a refused value also prints an object on stdout whose `refused` field carries the `message` and,
  when one option is at fault, its `option` key.
  [plugins/cli-reference › plugin configure](https://code.claude.com/docs/en/plugins/cli-reference#plugin-configure)
- Pass the plugin's full `name@marketplace` id, as `claude plugin list` shows it. `configure` doesn't accept a bare
  `name`. When no loaded plugin has that id, the command prints `No installed plugin has the id "<plugin>".` and exits
  `1`. [plugins/cli-reference › plugin configure](https://code.claude.com/docs/en/plugins/cli-reference#plugin-configure)
- For the settings of a bundled MCP server, use `plugin install --config` or the **Configure** item in `/plugin`.
  [plugins/cli-reference › plugin configure](https://code.claude.com/docs/en/plugins/cli-reference#plugin-configure)
- `claude plugin restore-set-aside <plugin>@<marketplace> [options]` restores or deletes the options and secrets that
  Claude Code set aside when your organization replaced a plugin marketplace with one of the same name.
  [plugins/cli-reference › plugin restore-set-aside](https://code.claude.com/docs/en/plugins/cli-reference#plugin-restore-set-aside)

  | Flag | Description |
  | :- | :- |
  | `--discard` | Delete the set-aside options and secrets instead of restoring them |

- Restore them to let any plugin installed under that `name@marketplace` id read them, including one from the
  replacement marketplace. Otherwise, leave them set aside, or pass `--discard` to delete them. If the id already holds
  a value for an option, restoring can keep that value and drop the set-aside one.
  [plugins/cli-reference › plugin restore-set-aside](https://code.claude.com/docs/en/plugins/cli-reference#plugin-restore-set-aside)
- Pass the plugin's full `name@marketplace` id, copied from the note that `claude plugin list` prints without `--json`.
  If `restore-set-aside` prints `No options or secrets are set aside for <plugin>.`, check that you passed the full id,
  because a bare `name` matches nothing.
  [plugins/cli-reference › plugin restore-set-aside](https://code.claude.com/docs/en/plugins/cli-reference#plugin-restore-set-aside)

## Managing marketplaces

- The **Marketplaces** tab in `/plugin` lists every marketplace you registered, along with its source. Select one to
  browse its plugins, update its listing, turn auto-update on or off, or remove it.
  [plugins/install › Manage marketplaces](https://code.claude.com/docs/en/plugins/install#manage-marketplaces)

  | Action | In your shell | Inside a session |
  | :- | :- | :- |
  | List marketplaces | `claude plugin marketplace list` | `/plugin marketplace list` |
  | Update a marketplace's listing | `claude plugin marketplace update <name>` | `/plugin marketplace update <name>` |
  | Remove a marketplace | `claude plugin marketplace remove <name>` | `/plugin marketplace remove <name>` |

- The **Remove marketplace** option in the **Marketplaces** tab lists the plugins that removing the marketplace
  uninstalls before you confirm.
  [plugins/install › Manage marketplaces](https://code.claude.com/docs/en/plugins/install#manage-marketplaces)
- `claude plugin marketplace list [options]` lists every marketplace you've added, with its source. It prints
  `Configured marketplaces:` and one `Source:` line per marketplace, or `No marketplaces configured`. `--json` prints
  the list as JSON.
  [plugins/cli-reference › plugin marketplace list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-list)
- With `--json`, Claude Code prints an array with one object per marketplace, carrying the fields below. Every field is
  a string.
  [plugins/cli-reference › plugin marketplace list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-list)

  | Field | Description |
  | :- | :- |
  | `name` | The marketplace's name |
  | `source` | `github`, `git`, `url`, `directory`, `file`, or `claudeai` |
  | `repo` | `owner/repo`. `github` sources only |
  | `url` | The clone or fetch URL. `git` and `url` sources only |
  | `path` | The local path. `directory` and `file` sources only |
  | `ref` | The pinned branch, tag, or commit SHA. `github` and `git` sources, only when pinned |
  | `installLocation` | Where Claude Code cached the marketplace |

- An added claude.ai marketplace has no local clone, so its entry carries its claude.ai identifiers, `marketplaceId`
  and `organizationUuid`, in place of `installLocation`. It also carries `scope` when one is recorded, and `status`.
  [plugins/cli-reference › plugin marketplace list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-list)
- If your terminal sessions sync plugins from your claude.ai account, the text listing ends with a `From claude.ai:`
  section. That section names the marketplaces claude.ai lists for your account that you haven't added, both git-based
  and hosted. The `--json` output covers configured marketplaces only and leaves the section out.
  [plugins/cli-reference › plugin marketplace list](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-list)
- `claude plugin marketplace remove <name> [options]` removes a marketplace's declaration from your settings. `rm` is
  an alias for `remove`. The `<name>` is the marketplace name that `plugin marketplace list` shows, not the source you
  passed to `add`.
  [plugins/cli-reference › plugin marketplace remove](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-remove)

  | Flag | Description |
  | :- | :- |
  | `--scope <scope>` | Remove the declaration from one settings scope: `user`, `project`, or `local`. Without it, Claude Code removes the declaration from every scope |
  | `--json` | Print whether the command succeeded, and its message, as one JSON object on the last line of stdout, in the [JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#json-result-for-marketplace-commands) |

- When you remove a marketplace from the last scope that declares it, Claude Code also deletes its cache and uninstalls
  every plugin you installed from it. It also deletes their saved options and secrets and data where it can. To
  refresh a marketplace without losing its plugins, run `plugin marketplace update` instead.
  [plugins/cli-reference › plugin marketplace remove](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-remove)
- `claude plugin marketplace remove your-marketplace` prints `Successfully removed marketplace: your-marketplace`. When
  the command uninstalls plugins, the output lists them under a line such as
  `Also uninstalled 2 plugins from this marketplace:`. To use one of them again, add the marketplace back and reinstall
  the plugin.
  [plugins/cli-reference › plugin marketplace remove](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-remove)
- If you scope to a settings file that doesn't declare the marketplace, the command fails with
  `Marketplace 'your-marketplace' is not declared in project settings. Omit --scope to remove it from all scopes.`
  [plugins/cli-reference › plugin marketplace remove](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-remove)
- `claude plugin marketplace update [name] [options]` refreshes one marketplace, or every marketplace, from its source
  to fetch new plugins and versions. A marketplace added with a branch or tag `ref` updates to the latest commit of
  that ref, not the repository's default branch.
  [plugins/cli-reference › plugin marketplace update](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-update)

  | Flag | Description |
  | :- | :- |
  | `--json` | Print whether the command succeeded, and its message, as one JSON object on the last line of stdout, in the [JSON result format](https://code.claude.com/docs/en/plugins/cli-reference#json-result-for-marketplace-commands). Without a name, the command refuses `--json` and exits `1` |

- `claude plugin marketplace update your-marketplace` prints `Successfully updated marketplace: your-marketplace`. When
  you omit the name, it prints a count such as `Successfully updated 2 marketplaces`.
  [plugins/cli-reference › plugin marketplace update](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-update)

## `/plugin` in a session

- In an interactive terminal session, `/plugin` opens the plugin panel. `/plugins` and `/marketplace` are aliases for
  `/plugin`. In a `claude -p` run, Claude Code replies that `/plugin` isn't available in this environment.
  [plugins/cli-reference › /plugin in a session](https://code.claude.com/docs/en/plugins/cli-reference#plugin-in-a-session)
- This table lists the `/plugin` commands for an interactive terminal session. A `<plugin>` is a plugin `name` or
  `name@marketplace`. For other subcommands, such as `update`, run `claude plugin` in your shell.
  [plugins/cli-reference › /plugin in a session](https://code.claude.com/docs/en/plugins/cli-reference#plugin-in-a-session)

  | Command | Aliases | What it does |
  | :- | :- | :- |
  | `/plugin` | | Opens the panel on the **Discover** tab |
  | `/plugin help` | | Prints the list of `/plugin` subcommands inline |
  | `/plugin list [--enabled\|--disabled]` | `ls` | Prints your marketplace-installed plugins inline, with version, scope, and status. A filter flag shows only that state. A plugin whose enable state hasn't been applied yet is marked `run /reload-plugins to apply` |
  | `/plugin errors` | | Opens the **Errors** tab, in sessions where [`/notifications`](https://code.claude.com/docs/en/commands#all-commands) is available. Anywhere else it opens the panel on the **Discover** tab |
  | `/plugin install` | `i` | Opens the **Discover** tab |
  | `/plugin install <plugin>` | `i` | With `name` alone, opens the plugin's details in the **Discover** tab. If you type `name@marketplace`, the plugin [installs at user scope](https://code.claude.com/docs/en/plugins/install#install-a-plugin) |
  | `/plugin install <git address>` | `i` | Installs the repository's plugin at user scope when you [type the command](https://code.claude.com/docs/en/plugins/install#install-from-a-git-address). With several plugins in the repository, lists their names instead. If you pass a path, you see [`Marketplace "<name>" not found`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-not-found) |
  | `/plugin install <plugin> --marketplace <source>` | `i` | Adds the marketplace at `<source>` if you haven't added it yet, then installs the plugin or opens its details. See [Add a marketplace and install in one command](https://code.claude.com/docs/en/plugins/install#add-a-marketplace-and-install-in-one-command) |
  | `/plugin manage` | | Opens the **Installed** tab |
  | `/plugin stats` | | Opens the **Stats** tab, in sessions where [`/skill-doctor`](https://code.claude.com/docs/en/skills#find-unused-skills) is available. Anywhere else it opens the panel on the **Discover** tab |
  | `/plugin enable <plugin>` | | Opens the plugin on the **Installed** or **Built-in** tab and enables it |
  | `/plugin disable <plugin>` | | Opens the plugin on the **Installed** or **Built-in** tab and disables it |
  | `/plugin uninstall <plugin>` | | Opens the **Installed** tab at the plugin and uninstalls it |
  | `/plugin configure <plugin>` | `config` | Opens the plugin's [`userConfig`](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration) dialog, or reports that the plugin declares none |
  | `/plugin validate <path>` | | Prints the validation result inline |
  | `/plugin tag [path] [--push] [--dry-run] [--force]` | | Creates the release tag as `claude plugin tag` does. Accepts `--push`, `--dry-run`, and `--force` or `-f`; with any other flag or an extra argument, Claude Code prints usage instead |
  | `/plugin marketplace` | `market` | Does nothing visible. Pass `add`, `list`, `update`, or `remove` |
  | `/plugin marketplace add [source]` | `market add` | With a source, adds it and reports the result. Without one, opens the **Add marketplace** input |
  | `/plugin marketplace list` | `market list` | Prints your marketplace names inline |
  | `/plugin marketplace update [name]` | `market update` | Opens the **Marketplaces** tab. With a name, refreshes that marketplace there |
  | `/plugin marketplace remove [name]` | `market remove`, `market rm`, `marketplace rm` | Opens the **Marketplaces** tab. With a name, removes that marketplace there |

- If you run `/plugin disable`, `uninstall`, or `configure` on a plugin that isn't built in or on the **Installed**
  tab, you see a message ending in `installed in this project`.
  [plugins/cli-reference › /plugin in a session](https://code.claude.com/docs/en/plugins/cli-reference#plugin-in-a-session)
- Actions available in the `Plugin` keybinding context:
  [keybindings › Plugin actions](https://code.claude.com/docs/en/keybindings#plugin-actions)

  | Action | Default | Description |
  | :- | :- | :- |
  | `plugin:toggle` | Space | Toggle plugin selection |
  | `plugin:install` | I | Install selected plugins |
  | `plugin:favorite` | F | Favorite the selected plugin so it sorts near the top of the Installed tab |

## The Installed tab

- The **Installed** tab in `/plugin` lists your plugins with actions to enable, disable, update, or uninstall each one.
  In a Claude Code session, run `/plugin` and press **Tab** to reach it, or run `/plugin enable`, `/plugin disable`, or
  `/plugin uninstall` to open the panel and make that change there.
  [plugins/install › Manage installed plugins](https://code.claude.com/docs/en/plugins/install#manage-installed-plugins)
- Disabled plugins other than your favorites are grouped under a collapsed header at the bottom of the list. Type to
  filter by name or description. Press **Space** to enable or disable the selected plugin, and **f** to favorite it.
  Press **Enter** to open a plugin's details.
  [plugins/install › Manage installed plugins](https://code.claude.com/docs/en/plugins/install#manage-installed-plugins)
- A plugin's details menu offers **Disable plugin** or **Enable plugin**, **Update now**, and **Uninstall**. Two more
  items appear for plugins that take settings, and a plugin can show both:
  [plugins/install › Manage installed plugins](https://code.claude.com/docs/en/plugins/install#manage-installed-plugins)
  - **Configure options**: shown when the plugin's manifest declares `userConfig` options you can change. Opens the
    dialog for those options
  - **Configure**: shown when a marketplace plugin includes a bundled MCP server. Sets that server's own `user_config`
    settings
- The tab can also show plugins at **Managed** scope. Your organization installed those through managed settings, and
  you can't enable, disable, or uninstall them here.
  [plugins/install › Manage installed plugins](https://code.claude.com/docs/en/plugins/install#manage-installed-plugins)
- When you close the `/plugin` panel with pending changes you made in it, Claude Code runs `/reload-plugins` for you to
  apply them. If the reload would invalidate the prompt cache, it warns and leaves the changes pending instead. Run
  `/reload-plugins --force` to apply them anyway.
  [plugins/install › Manage installed plugins](https://code.claude.com/docs/en/plugins/install#manage-installed-plugins)
- On the **Installed** tab, the **Not used recently** header shows unused plugins that still add startup and context
  cost, which you can disable or uninstall.
  [plugins/install › Find plugins you no longer use](https://code.claude.com/docs/en/plugins/install#find-plugins-you-no-longer-use)

## Code intelligence plugins

- A code intelligence plugin connects Claude Code to a language server for one language through the Language Server
  Protocol (LSP). You install the plugin from Anthropic's official marketplace and the language server binary on your
  machine. [plugins/code-intelligence › Code intelligence plugins](https://code.claude.com/docs/en/plugins/code-intelligence)
- Code intelligence plugins work in terminal sessions. In cloud sessions, Claude Code doesn't start plugin language
  servers, so Claude gets no diagnostics or code navigation there.
  [plugins/code-intelligence › Code intelligence plugins](https://code.claude.com/docs/en/plugins/code-intelligence)
- A code intelligence plugin tells Claude Code which command starts the language server and which file extensions it
  handles. Install the language server binary first, then the plugin, then confirm the server starts.
  [plugins/code-intelligence › Install a code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence#install-a-code-intelligence-plugin)

  | Language | Plugin | Binary |
  | :- | :- | :- |
  | C/C++ | [`clangd-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/clangd-lsp) | `clangd` |
  | C# | [`csharp-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/csharp-lsp) | `csharp-ls`, a .NET tool |
  | Go | [`gopls-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/gopls-lsp) | `gopls`, installed with `go install` |
  | Java | [`jdtls-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/jdtls-lsp) | `jdtls`, from Eclipse JDT.LS |
  | Kotlin | [`kotlin-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/kotlin-lsp) | `kotlin-lsp`, from JetBrains' Homebrew tap |
  | Liquid | [`liquid-lsp`](https://github.com/Shopify/liquid-skills/tree/main/plugins/liquid-lsp) | `shopify`, from the Shopify CLI |
  | Lua | [`lua-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/lua-lsp) | `lua-language-server`, from Homebrew, a Linux package manager or its releases page |
  | PHP | [`php-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/php-lsp) | `intelephense`, installed with npm |
  | Python | [`pyright-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/pyright-lsp) | `pyright-langserver`, from the `pyright` package |
  | Ruby | [`ruby-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/ruby-lsp) | `ruby-lsp`, a gem |
  | Rust | [`rust-analyzer-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/rust-analyzer-lsp) | `rust-analyzer`, a rustup component |
  | Swift | [`swift-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/swift-lsp) | `sourcekit-lsp`, included with the Swift toolchain |
  | TypeScript and JavaScript | [`typescript-lsp`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/typescript-lsp) | `typescript-language-server`, installed with npm |

- Anthropic maintains every plugin in the table except `liquid-lsp`, which Shopify maintains and the official
  marketplace lists. To find the command that installs the binary, follow the plugin's link in the table to its
  README. For TypeScript, that command is `npm install -g typescript-language-server typescript`.
  [plugins/code-intelligence › Install a code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence#install-a-code-intelligence-plugin)
- After you install the binary, confirm it's on the `PATH` of the shell you start `claude` from, for example with
  `which typescript-language-server`, or `Get-Command typescript-language-server` in PowerShell.
  [plugins/code-intelligence › Install a code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence#install-a-code-intelligence-plugin)
- In a terminal session, paste `/plugin install typescript-lsp@claude-plugins-official` at the prompt, with your
  language's plugin in place of `typescript-lsp`. If a panel opens, select **Install for you (user scope)**. The install
  is done when you see `Plugin is now active.`
  [plugins/code-intelligence › Install a code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence#install-a-code-intelligence-plugin)
- The language server starts the first time Claude edits a file with one of the plugin's extensions. To see it work,
  ask Claude to introduce a type error in a file of that language and then fix it, then check the conversation for a
  diagnostics line:
  [plugins/code-intelligence › Install a code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence#install-a-code-intelligence-plugin)
  - **A diagnostics line appears**: `Found N new diagnostic issues in M files (ctrl+o to expand)` under the edit that
    introduced the error means the server started.
  - **No diagnostics line appears**: run `/plugin` and open the **Errors** tab. A row reading
    `Executable not found in $PATH: "<binary>"` names the binary to install.
- After you install a missing binary, Claude Code tries again the next time Claude edits a matching file. If you
  installed the binary into a directory that isn't on the `PATH` of the shell you started `claude` from, start a new
  session from a shell where it is.
  [plugins/code-intelligence › Install a code intelligence plugin](https://code.claude.com/docs/en/plugins/code-intelligence#install-a-code-intelligence-plugin)
- With a language server running, Claude gains diagnostics and code navigation:
  [plugins/code-intelligence › See what Claude gains](https://code.claude.com/docs/en/plugins/code-intelligence#see-what-claude-gains)
  - **Diagnostics after edits**: after Claude edits or writes files the server handles, Claude receives the errors and
    warnings the server reports.
  - **Code navigation**: Claude has an `LSP` tool that looks up symbols through the server. The tool is read-only.
- After Claude edits a file the server handles, the conversation shows only the `Found N new diagnostic issues`
  summary. To read the issues themselves, press **Ctrl+O**.
  [plugins/code-intelligence › Read the diagnostics yourself](https://code.claude.com/docs/en/plugins/code-intelligence#read-the-diagnostics-yourself)
- If a language server binary is already on your `PATH` and the plugin that uses it isn't installed, Claude Code offers
  to install the plugin for you in a dialog titled **LSP plugin recommendation**.
  [plugins/code-intelligence › Accept or dismiss the recommendation dialog](https://code.claude.com/docs/en/plugins/code-intelligence#accept-or-dismiss-the-recommendation-dialog)
- The **LSP plugin recommendation** dialog can appear after Claude edits a file. These conditions affect whether it
  appears and which plugin it offers:
  [plugins/code-intelligence › When the recommendation dialog appears](https://code.claude.com/docs/en/plugins/code-intelligence#when-the-recommendation-dialog-appears)
  - **A plugin matches the file**: one of the marketplaces you've added, or the official marketplace Claude Code
    registered for you, lists a code intelligence plugin for that file's extension, and the plugin's binary is
    installed.
  - **Official first**: when more than one marketplace offers a plugin for the extension, the dialog offers the
    official marketplace's plugin.
  - **Once per session**: the dialog appears at most once in a session, for the first matching file Claude edits.
- The dialog names the plugin and offers these choices:
  [plugins/code-intelligence › Respond to the recommendation dialog](https://code.claude.com/docs/en/plugins/code-intelligence#respond-to-the-recommendation-dialog)
  - **Yes, install**: Claude Code installs the plugin for your user account. If you see `restart to apply`, start a new
    session to load the language server.
  - **Not now**: the dialog closes, and a later session can offer the plugin again. Pressing **Esc** does the same.
  - **Never for this plugin**: the dialog stops appearing for that plugin.
  - **Disable all LSP recommendations**: the dialog stops appearing for every language.
- If you don't choose an option, Claude Code closes the dialog after 30 seconds and counts that as ignored. The count
  is kept across sessions. After five ignored dialogs, Claude Code stops recommending plugins, the same as if you'd
  chosen **Disable all LSP recommendations**.
  [plugins/code-intelligence › Respond to the recommendation dialog](https://code.claude.com/docs/en/plugins/code-intelligence#respond-to-the-recommendation-dialog)
- To turn the dialog back on after you chose **Disable all LSP recommendations** or ignored it five times, remove the
  `lspRecommendationDisabled` and `lspRecommendationIgnoredCount` keys from `~/.claude.json`. If you chose
  **Never for this plugin** and want that plugin offered again, remove its `name@marketplace` id from the
  `lspRecommendationNeverPlugins` list in the same file.
  [plugins/code-intelligence › Turn recommendations back on](https://code.claude.com/docs/en/plugins/code-intelligence#turn-recommendations-back-on)
- If your language isn't in the table of official plugins, you can still connect a language server: write a plugin with
  an `.lsp.json` file that names the server command and the file extensions it handles, then load the plugin with
  `--plugin-dir` or publish it to a marketplace.
  [plugins/code-intelligence › Add a language without an official plugin](https://code.claude.com/docs/en/plugins/code-intelligence#add-a-language-without-an-official-plugin)

## Not stated by the documentation

- What `claude plugin install <name>` does with a bare name that two of your marketplaces offer: the documentation says
  to use the qualified form, and states a refusal only for `plugin update`.
  [plugins/cli-reference › claude plugin commands](https://code.claude.com/docs/en/plugins/cli-reference#claude-plugin-commands)
- Which scope `/plugin enable <plugin>` and `/plugin disable <plugin>` write to in a session: the scope order is stated
  for the `claude plugin enable` and `claude plugin disable` shell commands.
  [plugins/cli-reference › /plugin in a session](https://code.claude.com/docs/en/plugins/cli-reference#plugin-in-a-session)
