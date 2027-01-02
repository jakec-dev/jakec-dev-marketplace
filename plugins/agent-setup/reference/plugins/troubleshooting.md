# Troubleshooting plugins

Why a plugin or marketplace doesn't add, install, load, update or validate: each message with its cause and fix,
grouped by what you were doing. A message that names a plugin or marketplace is shown with a placeholder such as
`<name>`.

## Contents

- Where Claude Code reports a problem
- Running `/plugin` and `claude plugin`
- Adding a marketplace
- Cloning and refreshing a marketplace
- A registered marketplace that is ignored or refused
- Installing a plugin
- Dependency messages
- A plugin that installed but doesn't load
- Component paths that are dropped
- Install records and uninstalling
- Plugin servers
- Building a plugin
- `userConfig` values
- `claude plugin validate` messages
- Hosting a marketplace
- Blocked by your organisation

## Where Claude Code reports a problem

- A message belongs to the stage that produces it, which isn't always the command you ran. For example, an install
  can fail because a marketplace is missing, and that message is under Adding a marketplace.
  [plugins/troubleshooting › Troubleshoot plugins](https://code.claude.com/docs/en/plugins/troubleshooting)
- To check a plugin that does nothing after an install, run `/plugin` and open **Installed**, and confirm the plugin is
  listed and enabled. `claude plugin list` in your shell prints the same list with each plugin's version, scope, and
  `Status: ✔ enabled`.
  [plugins/troubleshooting › Plugin doesn't appear or its skills don't show up](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-doesnt-appear-or-its-skills-dont-show-up)
- The **Errors** tab of the `/plugin` panel pairs each message with a guidance line. Most messages about an installed
  plugin that isn't working come from that tab.
  [plugins/troubleshooting › Plugin doesn't appear or its skills don't show up](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-doesnt-appear-or-its-skills-dont-show-up)
- If the plugin is installed and error-free but you installed it during this session, run `/reload-plugins`. It prints
  `Reloaded:` with counts of plugins, skills, agents, hooks, and servers. When something failed it adds
  `N errors during load. Run /plugin for details.`
  [plugins/troubleshooting › Plugin doesn't appear or its skills don't show up](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-doesnt-appear-or-its-skills-dont-show-up)
- `claude plugin list --json` gives plugins with problems an `errors` field with the messages and an `errorDetails`
  field with a `type` for each. In the dependency table below, the first three rows are `dependency-unsatisfied` and
  the fourth is `dependency-version-unsatisfied`.
  [plugins/troubleshooting › Dependency errors](https://code.claude.com/docs/en/plugins/troubleshooting#dependency-errors)
- `Couldn't finish the checkout. Run with --debug.`, for a plugin or marketplace: start a session with
  `claude --debug-file <path>` and repeat the install or update in `/plugin`. Read the debug log at that path for the
  cause. [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `<file>: changed while it was read`: if `claude plugin validate` printed this, rerun it. Otherwise, restart the
  session. [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)

## Running `/plugin` and `claude plugin`

- `/plugin` is a command you type inside a running Claude Code session, and it opens an interactive panel.
  [plugins/troubleshooting › Find where `/plugin` runs](https://code.claude.com/docs/en/plugins/troubleshooting#find-where-/plugin-runs)
- `/plugin isn't available in this environment`: you typed `/plugin` where it can't run, such as in non-interactive
  mode with `claude -p` or in the Agent SDK. In a terminal you have access to, run `claude` and type `/plugin` there,
  or run `claude plugin install <plugin>@<marketplace>` in your shell without starting a session.
  [plugins/troubleshooting › `/plugin isn't available in this environment`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-isnt-available-in-this-environment)
- `zsh: no such file or directory: /plugin`, or in Bash `bash: /plugin: No such file or directory`: you typed
  `/plugin ...` at a shell prompt. Run `claude` and type the same command at the Claude Code prompt, or run
  `claude plugin install <plugin>@<marketplace>` from the shell.
  [plugins/troubleshooting › `zsh: no such file or directory: /plugin`](https://code.claude.com/docs/en/plugins/troubleshooting#zsh-no-such-file-or-directory-plugin)
- `The term '/plugin' is not recognized as the name of a cmdlet`: you typed `/plugin ...` at a PowerShell prompt. Run
  `claude`, then type `/plugin` at the Claude Code prompt, or run `claude plugin install <plugin>@<marketplace>` in
  PowerShell.
  [plugins/troubleshooting › `The term '/plugin' is not recognized as the name of a cmdlet`](https://code.claude.com/docs/en/plugins/troubleshooting#the-term-plugin-is-not-recognized-as-the-name-of-a-cmdlet)
- `claude: command not found` after `claude plugin install ...`, or on Windows
  `'claude' is not recognized as the name of a cmdlet` or
  `'claude' is not recognized as an internal or external command`: the shell couldn't find `claude` at all. The cause
  isn't the plugin command. Follow
  [Verify your PATH](https://code.claude.com/docs/en/troubleshoot-install#verify-your-path), then retry.
  [plugins/troubleshooting › `claude: command not found` after `claude plugin ...`](https://code.claude.com/docs/en/plugins/troubleshooting#claude-command-not-found-after-claude-plugin)
- `Unknown command: /<name>` in a session, or `error: unknown command '<name>'` or `error: unknown option '<flag>'` from
  the `claude` binary in your shell: several command spellings are in use that Claude Code doesn't have. The table
  maps each one to the real command.
  [plugins/troubleshooting › `Unknown command` and command spellings that don't exist](https://code.claude.com/docs/en/plugins/troubleshooting#unknown-command-and-command-spellings-that-dont-exist)

  | You typed | What Claude Code says | Use instead |
  | :- | :- | :- |
  | `claude plugin add <source>` | `error: unknown command 'add'` | `claude plugin marketplace add <source>` to add a marketplace, or `claude plugin install <plugin>@<marketplace>` to install a plugin |
  | `claude plugin install <plugin> --project` | `error: unknown option '--project'` | `claude plugin install <plugin>@<marketplace> --scope project` |
  | `/install <plugin>` | `Unknown command: /install` | `/plugin install <plugin>@<marketplace>` |
  | `/plugin add <source>` | The `/plugin` panel opens on the **Discover** tab | `/plugin marketplace add <source>` |
  | `marketplace.anthropic.com` as a source | `Invalid marketplace source format` or `That isn't a marketplace source` | `anthropics/claude-plugins-official` for the official marketplace |

- These spellings look wrong but work: `claude plugins` is an alias of `claude plugin`, `claude plugin remove` is an
  alias of `claude plugin uninstall`, and `/plugins` and `/marketplace` in a session open the same panel as `/plugin`.
  [plugins/troubleshooting › `Unknown command` and command spellings that don't exist](https://code.claude.com/docs/en/plugins/troubleshooting#unknown-command-and-command-spellings-that-dont-exist)

## Adding a marketplace

- A marketplace is a catalog you add to Claude Code from a git repository, a URL, or a local path. These messages
  appear when adding one fails or a later refresh fails.
  [plugins/troubleshooting › Add a marketplace](https://code.claude.com/docs/en/plugins/troubleshooting#add-a-marketplace)
- `Marketplace "claude-plugins-official" not found`, after `/plugin install <plugin>@claude-plugins-official` in a
  session: the official marketplace isn't registered on this machine yet. Claude Code normally registers it on its own
  the first time you start an interactive terminal session. It skips or defers that step when a policy blocks the
  source, when `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL` is set, and after a failed attempt that's
  waiting to retry. Run `/plugin marketplace add anthropics/claude-plugins-official`, then retry the install. When
  the add works, `/plugin marketplace list` shows the marketplace.
  [plugins/troubleshooting › `Marketplace "claude-plugins-official" not found`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-claude-plugins-official-not-found)
- The same string also appears in the `/plugin` **Errors** tab when a plugin listed in your settings names a
  marketplace you haven't added.
  [plugins/troubleshooting › `Marketplace "claude-plugins-official" not found`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-claude-plugins-official-not-found)
- `Marketplace "<name>" not found`, after `/plugin install` in a session: Claude Code has no marketplace by that name.
  The fix depends on the form of the command.
  [plugins/troubleshooting › `Marketplace "<name>" not found`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-not-found)
  - `/plugin install <plugin>@<name>`: the install line names a marketplace you haven't added. An install line doesn't
    say where the marketplace is hosted, and Claude Code has no index to look a marketplace name up in. Ask whoever
    sent the line for the marketplace's source, which is a GitHub `owner/repo`, a git URL, or a path. Add the
    marketplace, then run the install line again.
  - If the name starts with `claudeai-`, the marketplace is hosted on claude.ai. Add it by name from your shell with
    `claude plugin marketplace add --claudeai <name>`.
  - `/plugin install <git address>`, such as `owner/repo`: type the command while Claude is idle, and omit any
    username from an `https://` address.
  - `/plugin install <path>`: name the plugin and pass the path with `--marketplace`.
  - If you already added the marketplace, check the spelling against `/plugin marketplace list`.
- `Invalid marketplace source format` or `That isn't a marketplace source`, from `/plugin marketplace add <source>`,
  `claude plugin marketplace add <source>`, or `claude plugin install <plugin> --marketplace <source>`: the source is
  in none of the accepted forms. Retype it in one of them.
  [plugins/troubleshooting › `Invalid marketplace source format`](https://code.claude.com/docs/en/plugins/troubleshooting#invalid-marketplace-source-format)
  - A GitHub `owner/repo` shorthand
  - An `https://` or `http://` URL
  - A `user@host:path` SSH URL
  - A local path starting with `./`, `../`, `/`, or `~`
  - A bare name such as `claude-plugins-official` matches none of them. Neither does a bare hostname such as
    `marketplace.anthropic.com`.
- `'<source>' is not a valid GitHub owner/repo shorthand`, with a list of accepted forms: you passed a source with a
  slash that isn't `owner/repo`, such as `github.com/owner/repo` or a `gitlab.example.com/group/project` path. The
  `owner/repo` shorthand is GitHub-only and has to follow GitHub's naming rules, so a hostname or an extra path
  segment fails. Pass the full clone URL for a repository on any host, the `https://` URL of a hosted
  `marketplace.json`, or `./path` or an absolute path for a local checkout.
  [plugins/troubleshooting › `'<source>' is not a valid GitHub owner/repo shorthand`](https://code.claude.com/docs/en/plugins/troubleshooting#is-not-a-valid-github-owner-repo-shorthand)
- `Invalid git URL`, when you add a marketplace, install a plugin, or run an update from a git address: Claude Code
  checks every git address before running git. It refuses an address whose protocol it doesn't support, and an address
  that git could read as naming a different server or folder than the one the address shows. The text after the
  address names what to change. Rewrite the address as the message says and run the command again.
  [plugins/troubleshooting › `Invalid git URL`](https://code.claude.com/docs/en/plugins/troubleshooting#invalid-git-url)
- `Path does not exist: <path>`: you passed a local path to `marketplace add`, and nothing exists at that path. A
  relative path resolves against your current directory. Check the resolved path in the message, then run the command
  from the directory the relative path starts from, or pass an absolute path to the marketplace directory.
  [plugins/troubleshooting › `Path does not exist: <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#path-does-not-exist)
- For a local path, Claude Code accepts a directory that contains `.claude-plugin/marketplace.json`, or a path to a
  `.json` file. A path to any other file fails with `File path must point to a .json file (marketplace.json)`.
  [plugins/troubleshooting › `Path does not exist: <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#path-does-not-exist)
- `Marketplace file not found at <path>/.claude-plugin/marketplace.json`, which the add command reports as
  `Failed to add marketplace: Marketplace file not found at ...`: Claude Code cloned or downloaded the marketplace but
  found no `marketplace.json` at the expected path inside it. The default location is
  `.claude-plugin/marketplace.json` at the repository root. If you own the marketplace, put the file at that location
  and re-add the marketplace. If someone else hosts it, ask the owner for the exact source they publish.
  [plugins/troubleshooting › `Marketplace file not found at <path>/.claude-plugin/marketplace.json`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-file-not-found-at-claude-plugin-marketplace-json)
- `Cannot add marketplace "<name>": Claude Code cannot install plugins from a marketplace with this name`: the `name`
  in the marketplace's `marketplace.json` isn't valid as the part after `@` in a plugin id such as
  `my-plugin@my-marketplace`. Claude Code refuses the add and registers nothing. The rest of the message states the
  rule, as in this example, where `_internal` starts with `_`. If you own the marketplace, change `name`, for example
  to `internal-tools`, then add it again. If someone else hosts it, ask the owner to change the name.
  [plugins/troubleshooting › `Cannot add marketplace "<name>": Claude Code cannot install plugins from a marketplace with this name`](https://code.claude.com/docs/en/plugins/troubleshooting#cannot-install-plugins-from-a-marketplace-with-this-name)

  ```text
  Cannot add marketplace "_internal": Claude Code cannot install plugins from a marketplace with this name. Each part of a plugin id (plugin@marketplace) may use only the letters a-z and A-Z, digits, ".", "_" and "-", and must start with a letter or digit. The name is set by "name" in the marketplace's marketplace.json; ask its maintainer to change it.
  ```

- `Cannot add marketplace "<name>": Claude Code reserves this name and cannot register a marketplace under it`: the
  `name` in the marketplace's `marketplace.json` is one of the member names that every JavaScript object has, such as
  `constructor`, `toString`, or `valueOf`. Claude Code refuses the add and registers nothing. The owner must change
  `name` in `marketplace.json`, then you add the marketplace again.
  [plugins/troubleshooting › `Cannot add marketplace "<name>": Claude Code reserves this name and cannot register a marketplace under it`](https://code.claude.com/docs/en/plugins/troubleshooting#claude-code-reserves-this-name)
- If a settings file declares a marketplace with such a reserved name under `extraKnownMarketplaces`, Claude Code's
  attempt to add it at startup fails the same way, and the message appears on the **Errors** tab in `/plugin`.
  [plugins/troubleshooting › `Cannot add marketplace "<name>": Claude Code reserves this name and cannot register a marketplace under it`](https://code.claude.com/docs/en/plugins/troubleshooting#claude-code-reserves-this-name)
- `Cannot add marketplace "<name>": its source doesn't match its extraKnownMarketplaces entry in user or managed
  settings`: the `name` in the marketplace's `marketplace.json` already has an `extraKnownMarketplaces` entry there, and
  the source you gave differs from the one that entry lists. Claude Code refuses the add and registers nothing.
  [plugins/troubleshooting › `Cannot add marketplace "<name>": its source doesn't match its extraKnownMarketplaces entry in user or managed settings`](https://code.claude.com/docs/en/plugins/troubleshooting#cannot-add-marketplace-source-doesnt-match)
  - Two sources match when they have the same type and the same value in every field. An entry that sets a `ref` you
    didn't pass counts as different. A `github` entry also counts as different when you gave the repository as an
    `https://github.com/` URL, because Claude Code records that URL as a `git` source.
  - To use the declared source, first run `/plugin marketplace list` in a session, because Claude Code registers
    marketplaces declared in settings on its own. If the list shows the name, there's nothing to add. If it doesn't,
    add the marketplace with the source typed the way the entry writes it. For an entry whose `source` object is
    `{ "source": "github", "repo": "acme-corp/claude-plugins", "ref": "v1.2.0" }`, run
    `/plugin marketplace add acme-corp/claude-plugins#v1.2.0`.
  - To use the new source, edit or remove the `extraKnownMarketplaces` entry, then add the marketplace again. If
    managed settings declare it, ask your administrator.
- `Marketplace "<name>" is already added from a different source`: you named a new marketplace source with
  `--marketplace <source>` on the install command, in a session or from your shell, and the catalog fetched from that
  source has the same name as a marketplace you already added from a different source. Claude Code keeps the existing
  marketplace, and the plugin isn't installed. To use the marketplace you already added, run
  `/plugin install <plugin>@<name>`. To use the new source, run `/plugin marketplace remove <name>`, then retry the
  install.
  [plugins/troubleshooting › `Marketplace "<name>" is already added from a different source`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-already-added-from-a-different-source)

  ```text
  Marketplace "acme-tools" is already added from a different source (github:acme/plugins). To use this source instead, remove that marketplace first with /plugin marketplace remove acme-tools.
  ```

- `No plugins yet` on an empty **Discover** tab in `/plugin`, or `No marketplaces configured` from
  `claude plugin marketplace list`: no marketplace is registered, so there's no catalog to show. In a session, add the
  official marketplace with `/plugin marketplace add anthropics/claude-plugins-official`. When the add works,
  **Discover** lists the marketplace's plugins.
  [plugins/troubleshooting › `No plugins yet` or `No marketplaces configured`](https://code.claude.com/docs/en/plugins/troubleshooting#no-plugins-available-or-no-marketplaces-configured)
- When the name of a marketplace is another spelling of a reserved name and would need shell quoting, the refusal at
  add time reads as below. Rename the marketplace to a name that doesn't spell a reserved name and add it again.
  [errors › Marketplace name is another spelling of a reserved name](https://code.claude.com/docs/en/errors#marketplace-name-is-another-spelling-of-a-reserved-name)

  ```text
  This marketplace's name is another spelling of "<reserved>", a reserved marketplace name. It is not exactly the reserved name it appears to be.
  ```

- A policy error when you add a marketplace from a GitHub Enterprise Server URL means your organisation restricted
  marketplace sources, and an admin needs to add a `hostPattern` for the host.
  [plugins/troubleshooting › Marketplace add fails on a GitHub Enterprise Server host](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-add-fails-on-a-github-enterprise-server-host)

## Cloning and refreshing a marketplace

- `Failed to clone marketplace repository:` followed by `SSH authentication failed` or `HTTPS authentication failed`,
  when you add or update a marketplace from a git repository: first check the repository. A misspelled `owner/repo`,
  a repository that doesn't exist, or a private repository you can't see also ends in this message. Open the
  repository URL in your browser, or run `git ls-remote <url>`, to confirm it exists and you have access.
  [plugins/troubleshooting › `SSH authentication failed` or `HTTPS authentication failed`](https://code.claude.com/docs/en/plugins/troubleshooting#ssh-authentication-failed-or-https-authentication-failed)
- If the repository is right, the cause is credentials. Claude Code turns off git's prompts and askpass programs,
  including one set in `GIT_ASKPASS`, and runs SSH in batch mode, so only credentials git can get without a prompt or
  askpass program succeed. When git needs to prompt, the clone's error includes
  `fatal: Cannot prompt because user interactivity has been disabled`, `terminal prompts disabled`, or
  `fatal: unable to get password from user`. Once the check for your protocol succeeds without a prompt, run the add
  or update again.
  [plugins/troubleshooting › `SSH authentication failed` or `HTTPS authentication failed`](https://code.claude.com/docs/en/plugins/troubleshooting#ssh-authentication-failed-or-https-authentication-failed)
  - SSH: `ssh -T git@<host>` must succeed without prompting for a passphrase, and the host must already be in
    `known_hosts`.
  - HTTPS: your credential helper must hold a token for the host. For GitHub, run `gh auth login` and
    `gh auth setup-git`. For another host, store a personal access token in your git credential helper. To test,
    unset `GIT_ASKPASS` in your terminal and run `git -c core.askPass= ls-remote <url>`.
- To make Claude Code skip SSH for GitHub `owner/repo` sources, set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`. Without it,
  Claude Code clones those sources over SSH when an SSH key for `github.com` looks configured, and falls back to HTTPS
  when the SSH clone fails.
  [plugins/troubleshooting › `SSH authentication failed` or `HTTPS authentication failed`](https://code.claude.com/docs/en/plugins/troubleshooting#ssh-authentication-failed-or-https-authentication-failed)
- `SSH host key is not in your known_hosts file`, with a `ssh -T git@<host>` hint: you added a marketplace over SSH
  from a host you've never connected to. Claude Code clones with `StrictHostKeyChecking=yes`, so it refuses a host
  whose key you haven't accepted yet. Connect once from your terminal, such as `ssh -T git@github.com`, to accept the
  fingerprint, then retry. For a public repository, add the marketplace by its `https://` URL instead to avoid SSH.
  [plugins/troubleshooting › `SSH host key is not in your known_hosts file`](https://code.claude.com/docs/en/plugins/troubleshooting#ssh-host-key-is-not-in-your-known-hosts-file)
- For a host whose key changed, the message is `SSH host key has changed` with a `ssh-keygen -R <host>` hint instead.
  [plugins/troubleshooting › `SSH host key is not in your known_hosts file`](https://code.claude.com/docs/en/plugins/troubleshooting#ssh-host-key-is-not-in-your-known-hosts-file)
- `Failed to clone marketplace repository: Command 'git' not found or is in an unsafe location (current directory)`,
  on Windows: Claude Code looks for `git` on your `PATH` and refuses to run one found only in the current directory.
  Install Git for Windows so that `git` is on your `PATH`, open a new terminal, confirm `git --version` prints a
  version, and run the `marketplace add` command again.
  [plugins/troubleshooting › `Command 'git' not found or is in an unsafe location`](https://code.claude.com/docs/en/plugins/troubleshooting#command-git-not-found-or-is-in-an-unsafe-location)
- `Git clone timed out after 120s`, followed by a hint to set `CLAUDE_CODE_PLUGIN_GIT_TIMEOUT_MS`, when you add or
  update a marketplace: cloning a marketplace, and re-cloning one to update it, gets 120 seconds by default. For a
  large repository or a slow connection, raise the limit, in milliseconds, then retry in the same shell. If the
  repository is a monorepo, limit the checkout to the directories you name with
  `claude plugin marketplace add <source> --sparse <paths>`.
  [plugins/troubleshooting › `Git clone timed out after 120s`](https://code.claude.com/docs/en/plugins/troubleshooting#git-clone-timed-out-after-120s)

  ```bash
  export CLAUDE_CODE_PLUGIN_GIT_TIMEOUT_MS=300000
  ```

- Where the marketplace's git host is unreachable, every session repeats a failed refresh in the background, and
  your existing checkout stays in place. Each session, for a marketplace with auto-update on, Claude Code checks the
  git host for new commits in the background. When that check can't reach the host, it tries to clone the marketplace
  again, and offline that clone fails too.
  [plugins/troubleshooting › Marketplace updates keep failing offline](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-updates-keep-failing-offline)
- Set `CLAUDE_CODE_PLUGIN_KEEP_MARKETPLACE_ON_FAILURE=1` to skip the re-clone attempt and keep using the existing
  checkout when the check can't reach the host. Claude Code then skips the re-clone only for a checkout that already
  contains `.claude-plugin/marketplace.json`. A marketplace that was never cloned or whose clone stopped partway still
  gets the clone attempt, so add it once while online. For a fully offline deployment, pre-populate the plugins
  directory at image build time with `CLAUDE_CODE_PLUGIN_SEED_DIR` instead.
  [plugins/troubleshooting › Marketplace updates keep failing offline](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-updates-keep-failing-offline)

## A registered marketplace that is ignored or refused

- `Marketplace "<name>" is registered from an untrusted source`, printed by `claude plugin marketplace update <name>`
  for a marketplace that stopped loading along with its plugins: the marketplace is registered under a name reserved
  for official Anthropic marketplaces, but its registered source isn't an `anthropics` GitHub repository. Reserved
  names are re-checked every time a marketplace loads or refreshes.
  [plugins/troubleshooting › `Marketplace "<name>" is registered from an untrusted source`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-registered-from-an-untrusted-source)

  ```text
  Marketplace "claude-community" is registered from an untrusted source: The name 'claude-community' is reserved for official Anthropic marketplaces. Only repositories from 'github.com/anthropics/' can use this name. To fix it, remove the marketplace and re-add it from the official source.
  ```

  - For a source other than GitHub or Git, such as a local directory, the reserved-name sentence ends with
    `can only be used with GitHub sources from the 'anthropics' organization`.
  - If you use the marketplace, run `claude plugin marketplace remove <name>` in your shell, then add the marketplace
    again from the official `github.com/anthropics` repository.
  - If you publish a third-party marketplace that used the name before it became reserved, rename it and ask users to
    re-add it from your source.
  - `claude plugin marketplace add` runs the same check, and refuses a reserved name with `Failed to add marketplace:`
    followed by the same reserved-name sentence.
- `Marketplace "<name>" is added but ignored`: the marketplace has an entry in
  `~/.claude/plugins/known_marketplaces.json`, but the entry failed a check Claude Code runs every time it reads that
  file, so the marketplace and the plugins installed from it stop loading. In your shell, `claude plugin list` reports
  each affected plugin with a line that names the reason and the fix. In a session, the `/plugin` **Errors** tab puts
  the marketplace name in quotation marks, ends the line after the reason, and shows the fix on the line under it.
  [plugins/troubleshooting › `Marketplace "<name>" is added but ignored`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-added-but-ignored)

  ```text
  Marketplace team-tools is added but ignored. Its location is on a network drive, has "." or ".." in its path, or couldn't be checked. Re-add the marketplace (one added from a folder or file must be re-added from a copy on this computer), or, to trust a folder on a network drive, declare it under extraKnownMarketplaces in user or managed settings.
  ```

- The sentence after `is added but ignored` names the check the entry failed.
  [plugins/troubleshooting › `Marketplace "<name>" is added but ignored`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-added-but-ignored)
  - `Its location is on a network drive, has "." or ".." in its path, or couldn't be checked`, or the same sentence
    about `The folder or file it was added from`: the marketplace's directory, or the local path it was added from,
    is on a network location, has a `.` or `..` segment in its path, or couldn't be checked.
  - `Its git URL can't be used: <reason>` or `Its URL can't be read as an https:// or http:// address`: the entry's
    recorded source URL is one Claude Code refuses to clone or fetch from.
  - `Its source doesn't match its extraKnownMarketplaces entry in user or managed settings`: the entry doesn't match
    the `extraKnownMarketplaces` declaration of the same name.
  - `(see the debug log)` in place of a reason: Claude Code refuses the marketplace's name, such as another spelling
    of a reserved name. The debug log names the entry.
- To fix a marketplace that is added but ignored, follow the fix in the message.
  [plugins/troubleshooting › `Marketplace "<name>" is added but ignored`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-added-but-ignored)
  - In your shell, run `claude plugin marketplace remove <name>`, then add the marketplace again from a supported
    source or a local path and reinstall its plugins, which the remove command uninstalls.
  - To keep a marketplace on a network location, declare it under `extraKnownMarketplaces` in your user or managed
    settings. A declaration in a repository's `.claude/settings.json` or `.claude/settings.local.json` doesn't count.
  - For a source that differs from its settings declaration, re-add the marketplace from the declared source or
    change the declaration.
  - For a refused name, remove the marketplace, using the command after `Remove it:` when the line gives one. Adding
    it again under the same name is refused again.
- When a marketplace is already registered under another spelling of a reserved name, its entry stops loading, and
  `/plugin`, `claude plugin install`, and `claude plugin update` print the warning below. Run the
  `claude plugin marketplace remove` command it gives, or remove the entry from
  `~/.claude/plugins/known_marketplaces.json`.
  [errors › Marketplace name is another spelling of a reserved name](https://code.claude.com/docs/en/errors#marketplace-name-is-another-spelling-of-a-reserved-name)

  ```text
  known_marketplaces.json has an entry named "claude.code.plugins", another spelling of the reserved marketplace name "claude-code-plugins", so it is ignored. Remove it with: claude plugin marketplace remove claude.code.plugins
  ```

- When `claude plugin list` or the **Errors** tab reports `Claude Code refuses the marketplace name "<name>"` for a
  registered marketplace whose name impersonates an official Anthropic marketplace, choose one of these. The
  marketplace's own error reads `Claude Code refuses this marketplace's name: it looks like one of Anthropic's own`.
  [errors › Claude Code refuses the marketplace name](https://code.claude.com/docs/en/errors#claude-code-refuses-the-marketplace-name)
  - To keep a marketplace that a settings file declares inline with `"source": "settings"`, rename it before you
    remove the old name, because removing the marketplace also deletes its entry from your settings files. The
    message lists these steps:
    1. In each settings file that lists the marketplace under `extraKnownMarketplaces`, give the entry's key and its
       `source.name` one new plain-ASCII name that doesn't look like an official one. If an administrator adds the
       marketplace through your organisation's managed settings, the administrator does this step.
    2. Run `claude plugin marketplace remove <old-name>`, or remove the old name in the **Marketplaces** tab in
       `/plugin`. This also uninstalls its plugins and deletes their data, options, and secrets where it can.
    3. Start Claude Code again, in the project's folder if the file is a project's settings file. Then install the
       plugins from the renamed marketplace.
  - To keep any other marketplace, wait until its maintainer renames it, then run
    `claude plugin marketplace update <name>`.
  - To remove the marketplace, run `claude plugin marketplace remove <name>`. This also uninstalls its plugins and
    deletes their data, options, and secrets where it can.
  - If you publish the marketplace, rename it in your `marketplace.json`. Users then update the marketplace instead
    of removing it.
- Two messages report that Claude Code hasn't replaced your marketplace with the one your organisation declares in
  managed settings.
  [plugins/troubleshooting › `Marketplace "<name>", which managed settings declare, stands from another source and cannot be taken back while its declared source is unreachable`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-cannot-be-taken-back-while-its-declared-source-is-unreachable)

  ```text
  Marketplace "<name>", which managed settings declare, stands from another source and cannot be taken back while its declared source is unreachable
  ```

  ```text
  The list of installed plugins (installed_plugins.json) could not be read, so marketplace "<name>", which managed settings declare, cannot be taken back from another source
  ```

- The first of those messages: Claude Code couldn't reach the declared source. Restore your access to the declared
  source, then start a new interactive session. If you don't know what the declared source is, ask your
  administrator.
  [plugins/troubleshooting › `Marketplace "<name>", which managed settings declare, stands from another source and cannot be taken back while its declared source is unreachable`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-cannot-be-taken-back-while-its-declared-source-is-unreachable)
- The second of those messages: before Claude Code replaces your marketplace with the one your organisation
  declares, it reads `installed_plugins.json`, and that read failed. Run `claude plugin list` in your shell. If it
  reports a record that this version of Claude Code can't read, follow the steps for that message under Install
  records and uninstalling. Otherwise, make `~/.claude/plugins/installed_plugins.json` readable again, for example by
  fixing its JSON or restoring it from your own backup. After either fix, start a new interactive session so Claude
  Code can replace your marketplace.
  [plugins/troubleshooting › `The list of installed plugins (installed_plugins.json) could not be read, so marketplace "<name>", which managed settings declare, cannot be taken back from another source`](https://code.claude.com/docs/en/plugins/troubleshooting#installed-plugins-could-not-be-read-so-marketplace-cannot-be-taken-back)
- Claude Code keeps the marketplaces you've added in a registry file at `~/.claude/plugins/known_marketplaces.json`.
  A plugin command that needs the registry, such as `claude plugin install`, fails with one of two messages when
  Claude Code can't use the file.
  [errors › Failed to load marketplace configuration](https://code.claude.com/docs/en/errors#failed-to-load-marketplace-configuration)
  - `Failed to load marketplace configuration`: the file exists but isn't valid JSON or can't be read. An empty file
    fails this way too, and `claude plugin install` then reports
    `Failed to load marketplace configuration: JSON Parse error: Unexpected EOF` after
    `✘ Failed to install plugin "my-plugin":`.
  - `Marketplace configuration file is corrupted`: the file is valid JSON but its contents don't match the registry
    schema.
  - Open the file and repair the JSON, or fix the entries the message names as not matching the registry schema.
  - If you can't repair it, delete the file or replace its contents with `{}`, then re-add each marketplace with
    `claude plugin marketplace add <source>`. Claude Code re-registers the marketplaces your user or managed settings
    declare in `extraKnownMarketplaces` the next time you start it in a folder you've trusted.
- `Marketplace directory not found at path: <path>` means the marketplace's own directory is missing. For a
  marketplace you added from a local path, that directory moved or was deleted. Restore it, or remove the marketplace
  and add it again from its new location.
  [plugins/troubleshooting › `Plugin directory not found at path: <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-directory-not-found-at-path)

## Installing a plugin

- `Plugin "<name>" not found in marketplace "<marketplace>"`, from `/plugin install <name>@<marketplace>` or
  `claude plugin install <name>@<marketplace>`: the plugin name isn't in the copy of that marketplace's catalog on
  your machine. You can also see this message when you haven't added the marketplace. If the message says so, follow
  the step it gives. Otherwise, if `claude plugin marketplace update <marketplace>` in your shell prints
  `Marketplace '<marketplace>' not found`, add the marketplace first.
  [plugins/troubleshooting › `Plugin "<name>" not found in marketplace "<marketplace>"`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-not-found-in-marketplace)
- With the hint `Your local copy may be out of date — try claude plugin marketplace update <marketplace>` or
  `The marketplace couldn't be refreshed (...)`: Claude Code didn't refresh the marketplace before the lookup, such as
  when you're offline, so your copy of the catalog may be stale. Run `/plugin marketplace update <marketplace>`, then
  install again. In a terminal, `claude plugin marketplace update` prints `Updated marketplace: <name>`, and
  `/plugin marketplace update` shows `✔ Updated 1 marketplace`. If the retried install prints the same message, check
  the name.
  [plugins/troubleshooting › `not found in marketplace` with a refresh hint](https://code.claude.com/docs/en/plugins/troubleshooting#the-message-ends-with-a-refresh-hint)
- With no hint, the name is the likeliest problem. Open `/plugin`, go to **Discover**, and copy the name from the list.
  [plugins/troubleshooting › `not found in marketplace` with no hint](https://code.claude.com/docs/en/plugins/troubleshooting#the-message-has-no-hint)
- `Plugin "<name>" not found in any marketplace`, from `/plugin install <name>` with no `@marketplace`, or
  `Plugin "<name>" not found in any configured marketplace` from `claude plugin install <name>`: no registered
  marketplace has that plugin. Without a marketplace name, `claude plugin install` searches the catalogs it already
  has and doesn't refresh them first, and `/plugin install` refreshes only marketplaces that have auto-update on. Run
  `/plugin install <name>@<marketplace>`, and Claude Code refreshes that marketplace before looking the plugin up. If
  you don't know which marketplace lists the plugin, run `/plugin marketplace list` and browse **Discover** in
  `/plugin`.
  [plugins/troubleshooting › `Plugin "<name>" not found in any marketplace`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-not-found-in-any-marketplace)
- `Plugin '<name>@<marketplace>' is already installed globally`, from `/plugin install`: the plugin is already
  installed at user scope or by managed settings, so it is available in every project and there's nothing to add. If
  you typed the plugin name without `@<marketplace>`, the message omits `globally`. To change its scope, enable or
  disable it, or configure it, open `/plugin` and go to **Installed**.
  [plugins/troubleshooting › `Plugin '<name>@<marketplace>' is already installed globally`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-is-already-installed-globally)
- A plugin installed only at project or local scope doesn't trigger that message. Claude Code lets you install it at
  user scope as well.
  [plugins/troubleshooting › `Plugin '<name>@<marketplace>' is already installed globally`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-is-already-installed-globally)
- For a plugin already installed at the target scope, `claude plugin install` in your shell prints
  `Plugin "<name>@<marketplace>" is already installed (scope: user)` and exits 0. If its cache directory is missing,
  the same command re-downloads it.
  [plugins/troubleshooting › `Plugin '<name>@<marketplace>' is already installed globally`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-is-already-installed-globally)
- `"<plugin>" was not installed: it would share its folder with "<other>"`, or `would share its saved data with`,
  from `claude plugin install`, `/plugin`, or an install suggestion in a session: the refused plugin's id and an
  installed plugin's id map to the same folder on disk. They are the same once `.` and `@` are written as `-`. On
  macOS and Windows, ids that differ only in capitals map to the same folder too. The installed plugin keeps its
  files.
  [plugins/troubleshooting › `"<plugin>" was not installed: it would share its folder with "<other>"`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-would-share-its-folder)
  - When the other plugin is installed, the message says `Only one of the two can be installed.` and names the
    `claude plugin uninstall` command, or the uninstall step in `/plugin`, that removes the other plugin. Run it, then
    install again.
  - When both ids arrive in one install, such as a plugin and a dependency it needs, no install order helps. Only a
    maintainer of the marketplace that lists the two plugins can fix it, by renaming one of them. When the two come
    from different marketplaces, a maintainer of either one can.
- `This plugin uses a source type your Claude Code version does not support`, with
  `Update Claude Code and try again.`: the plugin's marketplace entry uses a source type this version of Claude Code
  can't fetch. Update Claude Code, then retry the install.
  [plugins/troubleshooting › `This plugin uses a source type your Claude Code version does not support`](https://code.claude.com/docs/en/plugins/troubleshooting#this-plugin-uses-a-source-type-your-claude-code-version-does-not-suppo)
- `Plugin archive integrity check failed`, with `The archive was not installed.`: the plugin's marketplace entry uses
  an `archive` source with a `sha256` pin, and the digest of the downloaded file doesn't match the pin. Nothing
  changes in the plugin cache. Either the file at the URL changed after the author computed the pin, the author
  entered the wrong digest, or the URL serves a different file than the author pinned.
  [plugins/troubleshooting › `Plugin archive integrity check failed`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-archive-integrity-check-failed)

  ```text
  Plugin archive integrity check failed for https://artifacts.example.com/claude-plugins/my-plugin.zip: expected sha256 6bfa50e3d2e00c052b46abe51fff89346ac803e45771f76dcf6df1ab74cca5e1, got ac52220c0914ef8ca6a602e4a7362f88d30fb021110f72a6d15b68c3fe7df2b7. The archive was not installed. Verify the sha256 in the marketplace entry, or that the URL serves the intended file.
  ```

  - If you publish the plugin, confirm the URL serves the file you intended, then recompute its digest and update the
    `sha256` value in the marketplace entry. Use `shasum -a 256 my-plugin.zip`, or
    `Get-FileHash -Algorithm SHA256 my-plugin.zip` in PowerShell.
  - If you install the plugin, run `/plugin marketplace update <name>` in a session to refresh the catalog in case
    the entry was corrected, then retry the install. If the digests still disagree after the refresh, ask the
    marketplace owner which file they pinned before installing.
- `An npm plugin source must name a registry package`, in the message when a plugin whose marketplace entry uses an
  `npm` source fails to install, update, or load: Claude Code checked the entry's `package` value before fetching
  anything and refused it. The message names the value and the reason. The marketplace's owner has to change
  `package` to a value the `npm` source accepts, or switch the entry to a `github`, `url`, or `git-subdir` source. If
  that isn't you, report the message to the owner.
  [plugins/troubleshooting › `An npm plugin source must name a registry package`](https://code.claude.com/docs/en/plugins/troubleshooting#an-npm-plugin-source-must-name-a-registry-package)

  ```text
  "github:acme/formatter" was not installed: it is not an http or https link. An npm plugin source must name a registry package (name or name@version) or link to a tarball file. For a plugin in a git repository, use a "github", "url" or "git-subdir" source.
  ```

- `npm did not load the script that saves it`, for a plugin from npm: use npm 7 or later on Node.js. If a script
  wraps npm, change the script to pass on the `NODE_OPTIONS` value that it receives.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `Plugin <name> has a corrupt manifest file` or `has an invalid manifest file`: Claude Code fetched the plugin, then
  failed to read its `.claude-plugin/plugin.json`. `claude plugin install` reports either as
  `Failed to install plugin "<name>@<marketplace>":` and exits with code 1. In the shell, the `<name>` in the
  manifest line can be a temporary directory name, and the `Failed to install plugin` prefix carries the plugin's
  real name.
  [plugins/troubleshooting › `Plugin <name> has a corrupt manifest file` or `has an invalid manifest file`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-has-a-corrupt-manifest-file-or-has-an-invalid-manifest-file)
  - `corrupt manifest file`, followed by `JSON parse error:`: the file isn't valid JSON.
  - `invalid manifest file`, followed by `Validation errors:`: the file parses but fails the schema, such as
    `name: Invalid input` for a missing required field.
  - The plugin's author has to fix the file, and the plugin can't be installed until then. If that's you, run
    `claude plugin validate <plugin-directory>` in your shell to see the same error with the offending path. If it
    isn't, report the message to the marketplace owner.
- `Couldn't install: <plugin> (<reason>)` or `Failed to install: <plugin> (<reason>)`: you selected plugins to
  install in the `/plugin` menu, none of them installed, and the menu closed with this summary. Fix what the reason
  in parentheses names. Some reasons, such as git's output after a failed clone, show only their first line, and the
  summary then ends with `Installing a plugin from its details (Enter) in /plugin shows its full error.` In that
  case, run `/plugin`, select the plugin on the **Discover** tab, and press **Enter** to install it from its details.
  If the install fails there, the details view shows the whole error.
  [plugins/troubleshooting › `Couldn't install: <plugin> (<reason>)` or `Failed to install: <plugin> (<reason>)`](https://code.claude.com/docs/en/plugins/troubleshooting#failed-to-install-from-the-plugin-menu)
- `Could not move the new copy of this plugin version into <path>`: on an install, Claude Code downloads a fresh copy
  of the plugin's files and moves it into that version's folder in the plugin cache. The move failed, usually because
  another program was using the folder while the install ran. The file-system code appears in parentheses.
  [plugins/troubleshooting › `Could not move the new copy of this plugin version into <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#could-not-move-the-new-copy-of-this-plugin-version)

  ```text
  Could not move the new copy of this plugin version into /home/user/.claude/plugins/cache/acme-tools/formatter/1.2.0: the new copy or the version folder stayed busy while the install ran (ENOTEMPTY) — usually a scanner still reading the freshly downloaded files, another program using that folder, or another process re-creating it. The previously installed copy was moved back. Run the install again once other Claude Code sessions or programs using that folder have finished.
  ```

  - `The previously installed copy was moved back`: the version you had is still installed.
  - `had to be removed first`, `was not moved back`, or `could not be moved back`: that plugin version isn't installed
    until an install succeeds.
  - No such sentence: there was no earlier copy, so the version isn't installed yet.
  - On Windows, when another program holds the installed copy itself, the message instead says that copy
    `could not be replaced` and that `It was not replaced and the new copy was discarded`, so the version you had is
    still installed.
  - A `Left on disk` list names set-aside folders inside the cache. A later install of that version or a plugin cache
    cleanup removes them, so you don't need to delete them.
  - To fix the install, close other Claude Code sessions, editors, and terminals that are using the plugin's folder
    under `~/.claude/plugins/cache`, then run the install again.
  - When the message says to check the plugin cache folder's permissions, restore your write permission on the folder
    it names and free disk space, then run the install again.
- `a settings change wasn't saved` / `couldn't turn on <plugin>`: make `~/.claude/settings.json` and the project's
  `.claude/settings.local.json` writable, then make the change again. If another tool generates the file, see
  [A change is lost in new sessions](https://code.claude.com/docs/en/settings#a-change-you-made-in-claude-code-is-lost-in-new-sessions).
  If a file isn't valid, see
  [Fix a broken settings file](https://code.claude.com/docs/en/settings#fix-a-broken-settings-file).
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)

## Dependency messages

- A plugin that declares dependencies can fail to install, or install and stay disabled, when a dependency can't be
  satisfied. During install, the refusal comes back as the install's error message. When the plugin loads, the
  `/plugin` **Errors** tab shows the problem. The table lists common messages, and quotes load-time messages as
  `claude plugin list` prints them.
  [plugins/troubleshooting › Dependency errors](https://code.claude.com/docs/en/plugins/troubleshooting#dependency-errors)

  | Message | Meaning | How to resolve |
  | :- | :- | :- |
  | `Dependency "<dep>" is not installed` | A declared dependency isn't installed. | Install it in your shell with `claude plugin install <dep>@<marketplace>`, or uninstall the plugin. If the dependency's marketplace isn't registered yet, add it and run `/reload-plugins` in your session, which installs that dependency if it can be resolved. |
  | `"<name>@synced" is loaded from your claude.ai account but meets a marketplace dependency only for other claude.ai plugins`, inside the `is not installed` message | The dependency names a marketplace, and a plugin of that name is loaded from your claude.ai account. The plugin that declares the dependency doesn't load from claude.ai, so the claude.ai plugin doesn't meet it. | In your shell, run `claude plugin install <dep>@<marketplace>` to install the dependency from its marketplace. The marketplace copy then loads instead of the claude.ai one. |
  | `Dependency "<dep>" is disabled` | The dependency is installed but turned off. | Enable the dependency, or uninstall the plugin that needs it. |
  | `Requires "<dep>" <range>, installed <version>` | The installed dependency's version is outside the plugin's declared range. | Update the dependency to a version in the range, or uninstall the plugin. |
  | `<Plugin or Dependency> "<name>" has conflicting version requirements` | No version satisfies every range that pins it. The message lists the ranges. | Uninstall or update one of the conflicting plugins, or ask the upstream author to widen its constraint. |
  | `... has version requirements too complex to intersect` or `has an invalid version requirement` | A range isn't valid semver, or the combined ranges can't be intersected. | Fix the invalid range or simplify long `\|\|` chains. |
  | `... has no git tag satisfying <range>` | The dependency's repository has no `<name>--v*` tag in the range. | Check that the upstream tags releases with that convention, or relax the range. |
  | `Dependency "<dep>" (required by <plugin>) is in marketplace "<marketplace>", which is not in the allowlist` | The dependency is in a different marketplace, and cross-marketplace resolution is off by default. | Install the dependency yourself at the same scope, in your shell with `claude plugin install <dep>@<marketplace>` plus the `--scope` you're installing the plugin at, then retry. |
  | `... still unresolved: <names>` | The named dependencies aren't met. | Run `claude plugin list` in your shell and match each error to a row in this table. |
  | `Dependencies are not installed while non-essential traffic is turned off.`, after the `still unresolved` list | [`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`](https://code.claude.com/docs/en/env-vars#variables) is set, so the plugin update installed no dependencies. | In your shell, install each listed dependency with `claude plugin install <dep>@<marketplace>`. |

## A plugin that installed but doesn't load

- `Run /reload-plugins to apply.` at the end of the install summary in `/plugin`, instead of `Plugin is now active.`:
  the `/plugin` panel closes and Claude Code runs `/reload-plugins` for you, or queues it until the response that's
  streaming finishes. A `Plugins changed. Run /reload-plugins to activate.` notice can appear at the same time. Read
  what that reload prints.
  [plugins/troubleshooting › `Run /reload-plugins to apply.`](https://code.claude.com/docs/en/plugins/troubleshooting#run-reload-plugins-to-activate)
  - `Reloaded:` with counts of plugins, skills, agents, hooks, and servers: the plugin is now active. When something
    failed to load, the line adds `N errors during load. Run /plugin for details.`
  - The line below: the reload would add or remove a plugin MCP server, or the `LSP` tool, and invalidate your prompt
    cache. For the LSP case the line starts `This reload adds the LSP tool` or `This reload removes the LSP tool`.
    Run it with `--force` to activate the plugin anyway, or start a new session.

    ```text
    This reload changes MCP tools (...) — your next message will re-read the whole conversation instead of using the cache. Run /reload-plugins --force to apply.
    ```

- `The packages it lists are not installed` or `were not installed, because ...`: `/plugin` and `claude plugin list`
  show one of these notes on a plugin whose dependency install left no `node_modules` directory. The plugin loads, but
  the parts that need the missing packages may not work.
  [plugins/troubleshooting › `The packages it lists are not installed` or `were not installed, because ...`](https://code.claude.com/docs/en/plugins/troubleshooting#the-packages-it-lists-are-not-installed)
  - `are not installed`: the install can run for this plugin but didn't finish, for example because it failed or timed
    out. To retry, run the `claude plugin update` command that the note gives, such as
    `claude plugin update formatter@my-marketplace`, in your shell, or update the plugin from `/plugin`. If the retry
    fails, the output gives the cause. While `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is set, `claude plugin update`
    and `/plugin` skip the retry and report that the plugin is at its latest version.
  - `were not installed, because ...`: the install can't run for this plugin, and the note names the reason, such as
    a Yarn, pnpm, or `bun.lockb` lockfile, or a lockfile whose package manager isn't installed on this computer.
    Updating the plugin doesn't install the packages while that reason stands. If the reason is the lockfile, the
    plugin's author has to replace it. If it's a missing package manager, install it, then update the plugin.
- `Plugin "<name>" not cached at <path>`, on the **Errors** tab with the guidance
  `Run /plugin to refresh the plugin cache`: Claude Code found no usable copy of the plugin. For example, you cleared
  the cache, so the directory its install record points at is missing. Install the plugin from your shell, then run
  `/reload-plugins` in your session. The **Errors** tab entry disappears and the plugin is listed under **Installed**.
  [plugins/troubleshooting › `Plugin "<name>" not cached at <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-not-cached-at)
  - If you opened a repository whose `.claude/settings.json` enables the plugin, run
    `claude plugin install <name>@<marketplace> --scope project` from the project, with the plugin's key from
    `enabledPlugins`.
  - Otherwise, run `claude plugin install <name>@<marketplace>`, which re-downloads a plugin whose install directory
    is missing even though its record exists.
- `Plugin "<name>" is on in project settings but isn't installed here`, on the **Errors** tab with the guidance
  `Run claude plugin install <name>@<marketplace> --scope project to install it for this project`: your project's
  `.claude/settings.json` enables the plugin. A repository's settings can enable a plugin for everyone who opens it,
  but they don't install it. When the plugin comes from an external source such as a GitHub repository or an npm
  package, Claude Code doesn't download it until you install it yourself. Run the command from the guidance line in
  your shell, then run `/reload-plugins` in your session. The entry is then gone and the plugin is listed under
  **Installed**.
  [plugins/troubleshooting › `Plugin "<name>" is on in project settings but isn't installed here`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-is-enabled-in-project-settings-but-isnt-installed-here)
- `Disabled in ~/.claude/settings.json but still loads`, on the plugin's row in `claude plugin list` or `/plugin`,
  followed by the source that enables it, such as
  `— project settings enable it, which overrides your user setting`: you set the plugin to `false` in
  `~/.claude/settings.json`, and a `true` in that higher-precedence source overrides it. To opt out of a
  project-enabled plugin on your machine, set the id to `false` in `.claude/settings.local.json`, which has higher
  precedence than the project file.
  [plugins/troubleshooting › `Disabled in ~/.claude/settings.json but still loads`](https://code.claude.com/docs/en/plugins/troubleshooting#a-plugin-you-disabled-still-loads)
- If `claude plugin list` instead marks the plugin `required by your org`, no settings file is involved: your
  organisation marks that synced plugin as required on claude.ai, and it loads even if you disabled it earlier.
  [plugins/troubleshooting › `Disabled in ~/.claude/settings.json but still loads`](https://code.claude.com/docs/en/plugins/troubleshooting#a-plugin-you-disabled-still-loads)
- Claude Code refuses to disable a plugin synced from claude.ai that your organisation marks as required. When you try
  to disable a plugin that a required plugin depends on, it refuses the same way, with a message naming the required
  plugin that needs it. Ask an Owner of your claude.ai organisation to change the plugin's required status on the
  plugins page in **Organization settings**.
  [errors › Plugin is required by your organization](https://code.claude.com/docs/en/errors#plugin-is-required-by-your-organization)
- `Plugin directory not found at path: <path>`, on the **Errors** tab: an enabled plugin's marketplace lists it by a
  relative path, such as `./plugins/my-plugin`, and no directory exists at that path inside the marketplace. If you
  maintain the marketplace, correct the entry's `source` path or restore the folder. Otherwise, report the message to
  the marketplace owner.
  [plugins/troubleshooting › `Plugin directory not found at path: <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-directory-not-found-at-path)
- `Plugin path not found: <path>`: fix the plugin path you started the session with. For a plugin synced from
  claude.ai, restart Claude Code. [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `Plugin not loaded: its manifest ... was not read`, on the **Errors** tab: Claude Code couldn't confirm that a
  marketplace plugin's manifest at `.claude-plugin/plugin.json` is inside the plugin, so it loads nothing from that
  plugin. For a plugin in a local marketplace, it also couldn't confirm that the manifest is inside that marketplace.
  The reason at the end of the message says what Claude Code found.
  [errors › Plugin not loaded: its manifest was not read](https://code.claude.com/docs/en/errors#plugin-not-loaded-its-manifest-was-not-read)

  ```text
  Plugin not loaded: its manifest /home/user/my-marketplace/my-plugin/.claude-plugin/plugin.json was not read, because it resolves to /home/user/dotfiles/my-plugin/.claude-plugin/plugin.json, outside the plugin directory and its marketplace directory
  ```

  - If the reason ends with `EACCES`, restore your execute permission on every directory leading to the manifest.
    Check the directories above the manifest, then follow each symlink you reach and check the directories leading to
    where it points. For any other error code, use the causes and steps for a path that couldn't be checked.
  - If you maintain the plugin and the reason says where the manifest resolves, the `.claude-plugin` folder or
    `plugin.json` itself is a symlink that leads there. Replace that link with a copy of what it points to.
  - If you installed the plugin and don't maintain it, report the message to its author.
- `Version: unknown` in `claude plugin list` can mean Claude Code couldn't read the commit it uses as a git-sourced
  plugin's version. The plugin may have its own repository or be inside a git-hosted marketplace. Run these in your
  shell, with the plugin's `name@marketplace` line from `claude plugin list`, then check the `Version:` line for a
  value such as a 12-character commit ID.
  [plugins/troubleshooting › A plugin installed from a git repository shows version `unknown`](https://code.claude.com/docs/en/plugins/troubleshooting#a-plugin-installed-from-a-git-repository-shows-version-unknown)

  ```shell
  claude update
  claude plugin marketplace update my-marketplace
  claude plugin update formatter@my-marketplace
  claude plugin list
  ```

  - `claude plugin marketplace update` updates Claude Code's copy of the marketplace, which holds the commit for
    plugins inside the marketplace repository. `claude plugin update` rewrites the plugin's recorded version.
  - `claude plugin update` changes one scope's block per run. For a block still showing `unknown`, rerun it with that
    block's `Scope:` value, as in `claude plugin update formatter@my-marketplace --scope project`.
- Logging out removes plugin secrets with your other saved credentials. On macOS, after you run `/logout` and log in
  again to move your login back into the Keychain, re-enter plugin secrets.
  [troubleshoot-install › Not logged in or token expired](https://code.claude.com/docs/en/troubleshoot-install#not-logged-in-or-token-expired)

## Component paths that are dropped

- `commands path not found: <absolute path>`, on the **Errors** tab with the guidance
  `Check that the path in your manifest or marketplace config is correct`: Claude Code resolved a path from your
  `plugin.json` or marketplace entry against the plugin root and found nothing there. The same message appears for
  `skills`, `agents`, and `hooks`. The path in the message is the absolute path it checked, so compare it with what's
  on disk. Fix the path or create the directory, then run `/reload-plugins`.
  [plugins/troubleshooting › `commands path not found: <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#commands-path-not-found)
- Paths in the manifest are relative to the plugin root and start with `./`. A path that resolves outside the plugin
  root is reported as `<component> path escapes plugin directory` instead and is dropped.
  [plugins/troubleshooting › `commands path not found: <path>`](https://code.claude.com/docs/en/plugins/troubleshooting#commands-path-not-found)
- In `claude plugin` command output, the path-escape error reads
  `Path escapes plugin directory: ./../shared.md (commands)`. For a symlink that leads outside the plugin, the message
  also says where the path resolves, as in
  `— it resolves to /home/user/shared/deploy.md, outside the plugin directory`.
  [errors › Path escapes plugin directory](https://code.claude.com/docs/en/errors#path-escapes-plugin-directory)
- A message that gives the full path of one of a marketplace plugin's own files, such as `hooks/hooks.json`, means
  Claude Code skipped that file. It skips the file when it can't confirm the file is inside the plugin, or inside its
  marketplace for a plugin in a local marketplace. The message reports `hooks/hooks.json` under `hooks`,
  `monitors/monitors.json` under `monitors`, and a `SKILL.md` at the plugin root under `skills`.
  [errors › Path escapes plugin directory](https://code.claude.com/docs/en/errors#path-escapes-plugin-directory)
- To fix a path that escapes the plugin directory:
  [errors › Path escapes plugin directory](https://code.claude.com/docs/en/errors#path-escapes-plugin-directory)
  - If you installed the plugin and don't maintain it, report the message to its author.
  - For a path the plugin declares, move the referenced file inside the plugin directory and point the path at it
    with a `./` relative path.
  - If the path, or a folder above it inside the plugin, is a symlink leading outside the plugin, replace the symlink
    with a copy of what it points to.
  - If the message ends with `EACCES`, restore your execute permission on every directory leading to the file or folder
    the path names, and on those leading to where each symlink on the way points. For any other error code, use the
    causes and steps for a path that couldn't be checked.
- `<component> path couldn't be checked: <path> (<code>)` in `/plugin`, such as
  `skills path couldn't be checked: /home/user/my-plugin/skills (ELOOP)`, or in `claude plugin list`
  `Path not found: /home/user/my-plugin/skills (skills, ELOOP)`: Claude Code asked the operating system whether a
  plugin path exists and got an error other than "not found", so it doesn't load what the path names.
  [errors › Path could not be checked](https://code.claude.com/docs/en/errors#path-could-not-be-checked)
  - When the path is one of a plugin's default component locations, such as the `skills/` folder, the
    `monitors/monitors.json` file, or a `SKILL.md` at the plugin root, the plugin's other components still load. When
    it is the plugin's own directory, nothing from that plugin loads.
  - `ELOOP`: a symlink in the path points at itself or forms a loop. Replace a symlink that points at itself with a
    real folder, or delete it.
  - `EIO` or `ESTALE`: the path is on a network mount that is broken or stale. Remount the share.
  - `EACCES`: one of the directories above the path denies you permission to traverse it. Restore your execute
    permission on the directories above the path.
  - Run `/reload-plugins` after fixing the path, or restart Claude Code, to load the plugin or component.
- When a plugin loads whose `commands` path in the manifest exists but holds no `.md` files and no `SKILL.md` in a
  subdirectory, the `claude --debug` log at `~/.claude/debug/<session-id>.txt` records the warning below. Nothing
  appears in the session or the **Errors** tab. Add the command files, or remove the path from the manifest.
  [plugins/troubleshooting › `Warning: No commands found in plugin <name> custom directory`](https://code.claude.com/docs/en/plugins/troubleshooting#warning-no-commands-found-in-plugin-custom-directory)

  ```text
  Warning: No commands found in plugin <name> custom directory: <path>. Expected .md files or SKILL.md in subdirectories.
  ```


## Install records and uninstalling

- `installed_plugins.json holds a record under "<id>" that this version of Claude Code cannot read`: the named record
  in `installed_plugins.json` is valid JSON under a valid plugin id, but its fields don't parse for this version. Most
  likely another version of Claude Code wrote it, perhaps a newer one. While the record is there, this version doesn't
  rewrite the file, so the record isn't lost.
  [plugins/troubleshooting › `installed_plugins.json holds a record under "<id>" that this version of Claude Code cannot read`](https://code.claude.com/docs/en/plugins/troubleshooting#installed-plugins-json-holds-a-record-this-version-cannot-read)
  - `claude plugin list` prints it as a `Note:`.
  - `claude plugin install`, `uninstall`, and `update` refuse with `Plugin "<name>" was not installed:`,
    `Plugin "<name>" was not uninstalled:`, or `Plugin "<name>" was not updated:`, followed by the same text.
  - With `--json` on any of those three commands, the result line carries the same `message` and
    `failureCode: "install_records_unreadable"`.
  - For several such records, the message reads `holds records under`.
  - When the whole file declares a format this version doesn't know, the message reads
    `installed_plugins.json is in a format (version <N>) that this version of Claude Code does not know` instead.
  - Take the message's options in order. First, update Claude Code with `claude update`. Second, if you can't update,
    uninstall the named plugin with the version of Claude Code that wrote the record. Third, if neither helps, delete
    the record from `installed_plugins.json` by hand, then restart Claude Code or run `/reload-plugins`.
- `installed_plugins.json could not be read and was rebuilt`: `claude plugin list` prints this note, with the path of
  a kept file named `installed_plugins.unreadable.<date>.<hash>.kept`, for as long as that file sits beside
  `installed_plugins.json`. An `installed_plugins.json` that isn't valid JSON, or isn't a list of plugins, can't say
  what you installed. Open the `.kept` file to see what the old file recorded, and reinstall the plugins you're
  missing. Claude Code never reads the file back, and the file ages out on the `cleanupPeriodDays` schedule.
  [plugins/troubleshooting › `installed_plugins.json could not be read and was rebuilt`](https://code.claude.com/docs/en/plugins/troubleshooting#installed-plugins-json-could-not-be-read-and-was-rebuilt)
- `install records under names that no version of Claude Code can use were removed from installed_plugins.json`:
  `claude plugin list` prints this note, with the path of a copy named
  `installed_plugins.set-aside.<date>.<hash>.json`, for as long as that copy sits beside `installed_plugins.json`. A
  record sat under a key that isn't a valid plugin id, so no version of Claude Code can use it. Claude Code copies
  such records into the `.set-aside` file and drops them from the list, and the rest of the file loads normally. The
  note ends `Nothing needs doing about these copies.` Claude Code never reads the copies back, and they age out on
  the `cleanupPeriodDays` schedule.
  [plugins/troubleshooting › `install records under names that no version of Claude Code can use were removed from installed_plugins.json`](https://code.claude.com/docs/en/plugins/troubleshooting#install-records-under-names-that-no-version-can-use)
- `"<plugin>" was not uninstalled:` followed by text that names a settings file, from `claude plugin uninstall` or
  **Uninstall** in the `/plugin` **Installed** tab: when Claude Code removed the plugin's entry from `enabledPlugins`
  and read that scope's settings files back, either the plugin was still switched on there, or a file that could
  switch it on couldn't be read or checked. The uninstall stops: the plugin stays installed and nothing it saved is
  deleted. `claude plugin uninstall` exits 1, and with `--json` the result carries
  `failureCode: "settings_still_on"`.
  [errors › Plugin was not uninstalled](https://code.claude.com/docs/en/errors#plugin-was-not-uninstalled)
  - `it is still switched on in <file>, although the settings change reported no error`: the settings write reported
    success but the entry is still there when the file is read back.
  - `it is still switched on in <file>, and the settings change failed (<error>)`: the file couldn't be saved, for the
    reason in parentheses.
  - `<file> is there and could not be read`: the file exists but couldn't be read as settings, for example because it
    isn't valid JSON, so it may still enable the plugin.
  - `<file> (not read: it is on a network path or is a link to one, or could not be checked)`: Claude Code didn't read
    the project or local settings file because the file, or the `.claude` folder that holds it, is a link that leads
    to a network location, or because it couldn't examine that path.
  - Follow the last sentence of the message: repair or replace the settings file it names, or remove the plugin's
    entry from `enabledPlugins` in that file yourself, then run the uninstall again.
- On Windows, `claude plugin uninstall` at project or local scope can report success while `claude plugin list` or
  `/plugin` still lists the plugin. `installed_plugins.json` held two install records of the plugin for the project
  folder, each spelling the folder's path differently, and one uninstall removes one of them. To check, run
  `claude plugin list --json`: the plugin's remaining row has a `projectPath` that spells the folder differently from
  where you ran the uninstall, such as `c:\work\app` for `C:\work\app`.
  [plugins/troubleshooting › A plugin stays installed after `plugin uninstall` on Windows](https://code.claude.com/docs/en/plugins/troubleshooting#a-plugin-stays-installed-after-plugin-uninstall-on-windows)
- To remove the remaining record, run the same uninstall command again, with the same `--scope`, from the same
  folder, such as `claude plugin uninstall <name>@<marketplace> --scope project`. The second run finds no record
  under its own spelling of the path, so it removes the one under the other spelling. Then run
  `claude plugin list --json` again to confirm that the row is gone.
  [plugins/troubleshooting › A plugin stays installed after `plugin uninstall` on Windows](https://code.claude.com/docs/en/plugins/troubleshooting#a-plugin-stays-installed-after-plugin-uninstall-on-windows)

## Plugin servers

- If you're the plugin's author and its MCP server starts when you load the plugin from its source directory with
  `--plugin-dir` but fails once the plugin is installed: Claude Code copies an installed plugin into its cache, so a
  path that only works from the source directory breaks. Write paths inside the plugin with `${CLAUDE_PLUGIN_ROOT}`.
  [plugins/troubleshooting › Server works with `--plugin-dir` but fails after install](https://code.claude.com/docs/en/plugins/troubleshooting#server-works-with-plugin-dir-but-fails-after-install)
- A code intelligence plugin connects to a language server binary you install separately, and Claude Code spawns it
  by command name from your `PATH`. When it doesn't start, the `/plugin` **Errors** tab shows the failure with its
  reason, such as `Executable not found in $PATH: "<binary>"`, and `claude --debug` logs it as
  `LSP server <name> failed to start: <reason>`. Install the binary and confirm it's on the `PATH` of the terminal you
  start `claude` from, for example with `which typescript-language-server`. Then start a new session.
  [plugins/troubleshooting › Language server doesn't start](https://code.claude.com/docs/en/plugins/troubleshooting#language-server-doesn’t-start)
- Language servers such as `rust-analyzer` and `pyright` index the whole project. If one uses too much memory, disable
  the plugin with `/plugin disable <plugin>` in a session and rely on Claude's built-in search tools instead.
  [plugins/troubleshooting › Language server uses too much memory](https://code.claude.com/docs/en/plugins/troubleshooting#language-server-uses-too-much-memory)
- A language server that isn't configured for the workspace can report unresolved imports for internal packages in a
  monorepo. There's nothing to fix on the Claude Code side, and the diagnostics don't stop Claude from editing code.
  [plugins/troubleshooting › False positive diagnostics in a monorepo](https://code.claude.com/docs/en/plugins/troubleshooting#false-positive-diagnostics-in-a-monorepo)
- A plugin monitor whose command references a `${user_config.KEY}` option is refused with the message below. Drop the
  reference and have the monitor script read the value from a config file.
  [errors › Plugin command references user_config in a shell command](https://code.claude.com/docs/en/errors#plugin-command-references-user-config)

  ```text
  Monitor "deploy-status" from plugin deploy-tools references ${user_config.*} in its command. The substituted value would be passed to a shell. Monitor commands cannot safely reference ${user_config.*}; have the monitor script read the value from a config file or prompt instead.
  ```

- An MCP `headersHelper` that references a `${user_config.KEY}` option is refused with the message below. Move
  `${user_config.KEY}` into the server's `headers` field, which isn't shell-parsed, or read the value inside the
  helper script.
  [errors › Plugin command references user_config in a shell command](https://code.claude.com/docs/en/errors#plugin-command-references-user-config)

  ```text
  headersHelper for MCP server 'internal-api' references ${user_config.*}. The substituted value would be passed to a shell; read the value inside the helper script instead (e.g. from an env var set in the server's "env" block).
  ```

## Building a plugin

- `hooks.json declares PreToolUse/PermissionRequest`: put the events under a `hooks` key in the file.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `claude --plugin-dir <path>` with no error, but the plugin's skills, agents, and hooks aren't there: `--plugin-dir`
  takes the plugin's root directory, the one that contains `.claude-plugin/plugin.json` and the component directories
  such as `skills/`. If you point it at a marketplace root instead, Claude Code doesn't read `marketplace.json`, so a
  plugin under `plugins/` doesn't load, and you see no error. Point the flag at the plugin directory itself, as in
  `claude --plugin-dir ./my-marketplace/plugins/my-plugin`. Then open **Installed** in `/plugin`, where the plugin's
  details pane lists its components.
  [plugins/troubleshooting › `--plugin-dir` at a marketplace root doesn't load the plugins under `plugins/`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-dir-loads-a-plugin-with-no-components)
- A plugin that works from its source directory with `--plugin-dir` but fails after install, with errors about a path
  such as `../shared-utils`: Claude Code copies an installed plugin into its cache and loads it from there, so a path
  that reaches outside the plugin's own directory points at nothing in the cache. Move the shared files inside the
  plugin directory, or reference them through a symlink inside it.
  [plugins/troubleshooting › Files the plugin references outside its directory aren't found](https://code.claude.com/docs/en/plugins/troubleshooting#files-the-plugin-references-outside-its-directory-arent-found)
- `Plugin <name> has conflicting manifests: both plugin.json and marketplace entry specify components.`: the plugin
  fails to load. It has its own `plugin.json`, and its marketplace entry sets `strict: false` while also declaring any
  of `commands`, `agents`, `skills`, `hooks`, `outputStyles`, or `themes`. Remove those fields from the entry, or set
  `strict: true` in the entry so Claude Code appends them to `plugin.json`.
  [plugins/troubleshooting › `Plugin <name> has conflicting manifests`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-has-conflicting-manifests)

## `userConfig` values

- Whether an install of a plugin that declares `userConfig` options asks for the values depends on where you run it.
  [plugins/troubleshooting › The `userConfig` dialog never appears](https://code.claude.com/docs/en/plugins/troubleshooting#the-userconfig-dialog-never-appears)
  - `/plugin install <plugin>` in a session, or the Discover tab in `/plugin`: the dialog opens when an option marked
    `required` has no `default` value and isn't set yet.
  - `claude plugin install` in your shell never prompts for `userConfig` values. It saves any `--config KEY=VALUE`
    values you pass, and when options remain unset it prints the line below. When any of the unset options is
    required, `(M required)` follows `not yet set`.

    ```text
    N userConfig options not yet set — run /plugin configure <plugin>@<marketplace> in Claude Code, or pass --config KEY=VALUE.
    ```

- If you installed from the shell, pass the values with `--config`, one flag per option, as in
  `claude plugin install my-plugin@my-marketplace --config api_url=https://example.com`. When every option is set, the
  install output carries no `not yet set` line.
  [plugins/troubleshooting › Set the `userConfig` values](https://code.claude.com/docs/en/plugins/troubleshooting#set-the-userconfig-values)
- To open the dialog afterwards, run `/plugin configure my-plugin@my-marketplace` in a session. From the shell,
  `claude plugin configure` shows which options are still unset and saves values piped in on stdin.
  [plugins/troubleshooting › Set the `userConfig` values](https://code.claude.com/docs/en/plugins/troubleshooting#set-the-userconfig-values)
- If you pass a `--config` key the manifest doesn't declare, the plugin still installs, and the command prints
  `⚠ Installed, but --config not applied: --config key "<key>" isn't declared in this plugin's userConfig.` followed
  by the keys the plugin does declare.
  [plugins/troubleshooting › Set the `userConfig` values](https://code.claude.com/docs/en/plugins/troubleshooting#set-the-userconfig-values)
- For a plugin that ships an MCPB bundle file declaring `user_config` of its own, that message reads
  `isn't declared in this plugin's userConfig or by its bundled MCP servers.` instead, and the known keys include that
  server's keys, written `<server>.<key>`. A bundle the manifest references by URL isn't read at install time, so its
  keys aren't listed and the message says to configure it in `/plugin`.
  [plugins/troubleshooting › Set the `userConfig` values](https://code.claude.com/docs/en/plugins/troubleshooting#set-the-userconfig-values)

## `claude plugin validate` messages

- The validator reads the manifest at the path you give it: `.claude-plugin/plugin.json` for a plugin directory,
  `.claude-plugin/marketplace.json` for a marketplace directory, or both for a directory that holds both. For a
  marketplace, it prefixes problems in an entry's own manifest with the entry index, as
  `plugins[1] plugin.json → json: ...`.
  [plugins/troubleshooting › `claude plugin validate` reports errors](https://code.claude.com/docs/en/plugins/troubleshooting#claude-plugin-validate-reports-errors)
- This table lists some of the messages `claude plugin validate` prints, including `Unknown field '<key>'`, a warning
  that fails validation only with `--strict`. Run the command again after each fix until it prints no errors.
  [plugins/troubleshooting › `claude plugin validate` reports errors](https://code.claude.com/docs/en/plugins/troubleshooting#claude-plugin-validate-reports-errors)

  | Message | Cause | Fix |
  | :- | :- | :- |
  | `File not found: <path>` | The path has no manifest, or doesn't exist. | Run the command against the plugin or marketplace root, the directory that contains `.claude-plugin/`. |
  | `Invalid JSON syntax: <parse error>` | The manifest, or `hooks/hooks.json`, isn't valid JSON. | Fix the JSON. Until you fix `hooks/hooks.json`, a session loads the plugin without the hooks in that file. |
  | `No manifest found in directory. Expected .claude-plugin/marketplace.json or .claude-plugin/plugin.json` | The directory has no `.claude-plugin/` manifest. | Create the manifest, or point at the right directory. |
  | `Path not found: <path>. The runtime loader will report this as a load failure.` | A component path in the manifest doesn't exist. | Fix the path or create the directory. |
  | `Path contains ".." which could be a path traversal attempt: <path>` | A component path escapes the plugin directory. | Use paths inside the plugin root. |
  | `differ only by letter case or Unicode form` or `Windows can open this path as another file` | The path can open a different file depending on the operating system. | Change the name or path as the message says. |
  | `Plugin name "<name>" is reserved: it passes as one of Anthropic's own` | The plugin's `name` is one of the [reserved names](https://code.claude.com/docs/en/plugins/manifest-reference#name). | Rename the plugin for what it does. |
  | `Must be a version range such as ">=2.1.0"; got "<value>". It will be ignored at load time.` | Claude Code can't read the `claude-code` value under `engines` as a semver range. | Set the value to a range of Claude Code versions, such as `">=2.1.0"`. See the [`engines` field](https://code.claude.com/docs/en/plugins/manifest-reference#fields). |
  | `Unknown field '<key>'` | The manifest has a field the schema doesn't define. | Remove it, or use the name the message suggests. Claude Code ignores unknown fields at load time. For `privacyPolicyUrl` and the other directory listing fields in `plugin.json`, see [Directory listing fields](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields). |

- `claude plugin validate .` from a marketplace directory also validates each entry whose `source` is a local path,
  and warns when the entry's `version` disagrees with the plugin's own manifest. The table lists the
  marketplace-level messages. Entry-level messages are the plugin messages above, prefixed with
  `plugins[N] plugin.json →`.
  [plugins/troubleshooting › Marketplace validation errors](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-validation-errors)

  | Message | Kind | Fix |
  | :- | :- | :- |
  | `Duplicate plugin name "<name>" found in marketplace` | Error | Give each plugin a unique `name`. |
  | `Path contains "..": <path>` under `plugins[N].source` | Error | Use paths relative to the marketplace root without `..` segments. |
  | `Marketplace name cannot contain control or bidirectional-formatting characters` | Error | Remove the character from the name, such as an escape or a newline. |
  | `Plugin name cannot contain control or bidirectional-formatting characters` | Error | Remove the character from the plugin `name`. |
  | `Claude Code cannot install plugins from marketplace "<name>". Each part of a plugin id (plugin@marketplace) may use only the letters a-z and A-Z, digits, ".", "_" and "-", and must start with a letter or digit. Change the marketplace's "name".` | Error | Rename the marketplace to fit the rule the message states. |
  | `Claude Code cannot install plugin "<name>". Each part of a plugin id (plugin@marketplace) may use only the letters a-z and A-Z, digits, ".", "_" and "-", and must start with a letter or digit. Change this entry's "name".` | Error | Rename the entry to fit the rule the message states. |
  | `Marketplace has no plugins defined` | Warning | Add at least one entry to `plugins`. |
  | `No marketplace description provided` | Warning | Add a top-level `description`. |
  | `Plugin name "<name>" is not kebab-case` under `plugins[N] plugin.json → name` | Warning | Rename to lowercase letters, digits, and hyphens; the claude.ai marketplace sync requires that form. |
  | `Entry declares version "<a>" but <path>/plugin.json says "<b>"` | Warning | Update the entry to match `plugin.json`, which is authoritative at install time. |
  | `Marketplace name "<name>" is reserved in Claude Desktop` | Warning | Rename the marketplace. Claude Desktop's managed marketplace sync rejects `org`, `org-provisioned`, and `unknown` in any casing. |
  | `Marketplace name "<name>" is not accepted by Claude Desktop` or `Plugin name "<name>" is not accepted by Claude Desktop` | Warning | Rename to at most 128 characters of letters, digits, `.`, `_`, and `-`, starting with a letter or digit. |

## Hosting a marketplace

- `its marketplace entry path does not stay inside the marketplace directory`: the plugin's marketplace entry declares
  a source path that Claude Code can't resolve to a location inside the marketplace's own directory, so the plugin
  doesn't install or load. The refusal covers these entries.
  [errors › Marketplace entry path does not stay inside the marketplace directory](https://code.claude.com/docs/en/errors#marketplace-entry-path-does-not-stay-inside-the-marketplace-directory)
  - An entry path that is absolute, climbs out of the marketplace with `..`, or is spelled like a network path
  - On macOS and Linux, an entry path that contains a backslash anywhere after the leading `./`
  - An entry in a marketplace fetched from a remote source, such as git or a URL, that reaches its target through a
    symlink resolving outside the marketplace directory
  - A relative entry in a marketplace added from a direct URL to its `marketplace.json`
- `claude plugin install` reports that refusal as the first message below. When an already-installed plugin's entry
  fails the same check, `claude plugin list` shows the plugin as `failed to load` with the second.
  [errors › Marketplace entry path does not stay inside the marketplace directory](https://code.claude.com/docs/en/errors#marketplace-entry-path-does-not-stay-inside-the-marketplace-directory)

  ```text
  Cannot install my-plugin@my-marketplace: its marketplace entry path does not stay inside the marketplace directory (an absolute, climbing, network-shaped, backslash-containing or link-traversing entry, an entry of a fetched marketplace that resolves or opens outside its tree — or a relative entry in a url-catalog marketplace, which has no local directory)
  ```

  ```text
  Plugin source path refused: ./my-plugin does not stay inside its marketplace directory. Check that the marketplace entry has a plain relative path.
  ```

- If you maintain the marketplace, write the entry's `source` as a plain relative path with forward slashes, such as
  `./plugins/my-plugin`, and keep any symlink it crosses pointed inside the marketplace directory. If you added the
  marketplace from a direct URL, ask the marketplace author to use another plugin source, or add the marketplace from
  its git repository instead.
  [errors › Marketplace entry path does not stay inside the marketplace directory](https://code.claude.com/docs/en/errors#marketplace-entry-path-does-not-stay-inside-the-marketplace-directory)
- When a user adds a URL-based marketplace, such as `https://example.com/marketplace.json`, Claude Code downloads only
  the `marketplace.json` file itself. It doesn't fetch plugin files by relative path from that server, so a relative
  `source` such as `./plugins/my-plugin` points at a directory that was never fetched. Give each entry a source Claude
  Code can fetch on its own, such as a GitHub repository. Alternatively, host the marketplace in a git repository and
  tell users to add it with the repository URL: for a git source, Claude Code clones the whole repository, so relative
  paths resolve.
  [plugins/troubleshooting › Plugins with relative paths fail in URL-based marketplaces](https://code.claude.com/docs/en/plugins/troubleshooting#plugins-with-relative-paths-fail-in-url-based-marketplaces)

  ```json
  { "name": "my-plugin", "source": { "source": "github", "repo": "owner/repo" } }
  ```

- A plugin at the marketplace root that runs or reads a file from a git submodule of the repository can find the
  submodule's directory empty after install. When Claude Code clones a marketplace, it fetches only the submodules
  that hold plugin files. For a plugin at the root, it decides by reading the paths in the plugin's configuration and
  the text of the plugin's files. It can't see a path that a script builds while it runs.
  [plugins/troubleshooting › A root plugin's files from a git submodule are missing after install](https://code.claude.com/docs/en/plugins/troubleshooting#a-root-plugins-files-from-a-git-submodule-are-missing-after-install)
- To fix the empty submodule, write a path into the submodule out in full where Claude Code can read it, such as
  `${CLAUDE_PLUGIN_ROOT}/vendor/tool/run.sh` in a hook command. Claude Code then fetches every submodule in the
  repository for that plugin.
  [plugins/troubleshooting › A root plugin's files from a git submodule are missing after install](https://code.claude.com/docs/en/plugins/troubleshooting#a-root-plugins-files-from-a-git-submodule-are-missing-after-install)

## Blocked by your organisation

- When managed settings restrict plugins, a command is refused with a policy message. Each entry here names the
  setting behind the refusal, so you know what to ask your administrator for.
  [plugins/troubleshooting › Blocked by your organization](https://code.claude.com/docs/en/plugins/troubleshooting#blocked-by-your-organization)
- `Marketplace source '<source>' is blocked by enterprise policy`, from `/plugin marketplace add`, `update`, or an
  install: your administrator set `blockedMarketplaces` or `strictKnownMarketplaces` in managed settings, and this
  source isn't permitted. Ask your administrator to allow the source, or add one of the allowed sources the message
  lists. The rest of the message shows what kind of policy blocked the source.
  [plugins/troubleshooting › `Marketplace source '<source>' is blocked by enterprise policy`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-source-is-blocked-by-enterprise-policy)
  - `Allowed sources: <list>`: the block comes from the `strictKnownMarketplaces` allowlist rather than the
    `blockedMarketplaces` blocklist.
  - `No external marketplaces are allowed.`: the `strictKnownMarketplaces` allowlist is empty.
  - A `Tip:` that the shorthand assumes github.com: the allowlist permits a git host by hostname, and the
    `owner/repo` shorthand you passed points at github.com. If the repository lives on your internal host, add it
    again with its full URL, such as `git@your-git-host.com:owner/repo.git`.
  - A marketplace you added before the policy became more restrictive stops refreshing too, because the policy
    applies on every refresh.
- A git address refused with `is blocked by enterprise policy`, and not with `Invalid git URL`, comes from your
  organisation's settings.
  [plugins/troubleshooting › `Invalid git URL`](https://code.claude.com/docs/en/plugins/troubleshooting#invalid-git-url)
- `Marketplace "<name>" is not in the allowed marketplace list`, or
  `Marketplace "<name>" is blocked by enterprise policy`, on the **Errors** tab for a marketplace you already have
  registered: the same managed settings apply at load time. `strictKnownMarketplaces` doesn't include this
  marketplace, or `blockedMarketplaces` names it, so Claude Code didn't load one or more of its plugins. For the
  allowlist variant, the guidance line shows the allowed sources, or
  `Contact your administrator to configure allowed marketplace sources`. For the blocklist variant it reads
  `This marketplace source is explicitly blocked by your administrator`.
  [plugins/troubleshooting › `Marketplace "<name>" is not in the allowed marketplace list`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-not-in-the-allowed-marketplace-list)
- `Plugin "<name>" is blocked by your organization's policy and cannot be installed`: managed settings block this
  plugin, its marketplace, or a dependency it needs. Ask your administrator which entry applies.
  [plugins/troubleshooting › `Plugin "<name>" is blocked by your organization's policy and cannot be installed`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-is-blocked-by-your-organizations-policy-and-cannot-be-installed)
  - An enable is refused with the same line ending `cannot be enabled`.
  - An install or update can name the reason:
    `Plugin "<name>" is from marketplace "<marketplace>", which is blocked by your organization's policy`, or
    `Plugin "<name>" depends on "<dep>", which is blocked by your organization's policy`.
  - When you install from `/plugin`, other forms include
    `Plugin "<name>" is blocked by your organization's policy and can't be installed` and
    `Can't install "<name>": dependency "<dep>" is blocked by your organization's policy`.
- `--plugin-dir copy of "<name>" ignored: your organization requires its own copy`: to load your copy too, change the
  `name` field in your copy's manifest.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `is not added on this machine, so your organization's marketplace policy keeps its plugins off`: add the marketplace.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `--plugin-dir is disabled by your organization's managed settings (disableSideloadFlags)`: you started `claude` with
  `--plugin-dir`, `--plugin-url`, `--agents`, or `--mcp-config`, and Claude Code exited with this message and
  `Plugins, custom agents, and MCP servers can only be loaded from sources your administrator has approved.` They set
  `disableSideloadFlags` in managed settings, which turns off the flags that load plugins, agents, and servers from
  arbitrary paths. Load the plugin from an approved marketplace instead, or ask your administrator to remove the
  setting.
  [plugins/troubleshooting › `--plugin-dir is disabled by your organization's managed settings (disableSideloadFlags)`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-dir-is-disabled-by-your-organizations-managed-settings-disables)
- `--plugin-dir copy of "<name>" ignored: plugin is locked by managed settings`, on the `/plugin` **Errors** tab:
  managed settings enable or disable that plugin by name, and Claude Code ignores your `--plugin-dir` copy of it so
  the flag can't override the policy.
  [plugins/troubleshooting › `--plugin-dir is disabled by your organization's managed settings (disableSideloadFlags)`](https://code.claude.com/docs/en/plugins/troubleshooting#plugin-dir-is-disabled-by-your-organizations-managed-settings-disables)
- `Command-sourced plugins are disabled by your organization's managed settings`, with
  `The plugin was not installed or updated and its command was not run.`, when you install or update a plugin with a
  `command` source: your administrator set `disableCommandPluginSources`, so Claude Code refuses to run the
  marketplace-declared command that produces the plugin. Setting `allowManagedHooksOnly` alone has the same effect
  when `disableCommandPluginSources` is unset. Ask your administrator whether the plugin can be published from a
  source type the policy allows.
  [plugins/troubleshooting › `Command-sourced plugins are disabled by your organization's managed settings`](https://code.claude.com/docs/en/plugins/troubleshooting#command-sourced-plugins-are-disabled-by-your-organizations-managed-set)
- `Marketplace '<name>' is seed-managed (<dir>)`, with a hint to ask your admin, from
  `claude plugin marketplace update <name>`: an operator pre-populated this marketplace through
  `CLAUDE_CODE_PLUGIN_SEED_DIR`, and Claude Code treats a seed-managed marketplace as read-only. A bulk
  `marketplace update` skips it and updates the others. To change the marketplace's content, ask the person who
  maintains the seed image to update it.
  [plugins/troubleshooting › `Marketplace '<name>' is seed-managed`](https://code.claude.com/docs/en/plugins/troubleshooting#marketplace-is-seed-managed)
