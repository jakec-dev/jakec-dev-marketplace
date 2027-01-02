# Plugin loading

What Claude Code loads and when: where a plugin comes from and is enabled, the files on disk, how a version is
computed, auto-update, `/reload-plugins`, and name conflicts.

## Contents

- Stages: declared, fetched, loaded
- Plugin ids and origins
- Plugins shared through a repository
- Plugins synced from claude.ai
- Where a plugin is enabled
- Enabled in project settings but not installed
- Files on disk
- In-place and copied plugins
- Node.js package dependencies
- Versions
- Marketplace refresh and auto-update
- `/reload-plugins`
- Launch flags and session modes
- Prompt cache
- Name conflicts
- Network hosts
- Not stated by the documentation

## Stages: declared, fetched, loaded

- An `enabledPlugins` entry becomes a plugin you can use in stages: your settings declare it, Claude Code fetches it to
  disk, and the running session loads it. When a plugin doesn't behave as a settings file suggests, check which stage
  it reached.
  [plugins/loading › Check which stage a plugin reached](https://code.claude.com/docs/en/plugins/loading#check-which-stage-a-plugin-reached)
- Declared, in settings: `enabledPlugins` says which plugins should be on, and `extraKnownMarketplaces` says which
  marketplaces should exist. `claude plugin marketplace add` writes the marketplace to `extraKnownMarketplaces` in your
  user settings as well as to disk.
  [plugins/loading › Check which stage a plugin reached](https://code.claude.com/docs/en/plugins/loading#check-which-stage-a-plugin-reached)
- Fetched, on disk under `~/.claude/plugins/`:
  [plugins/loading › Check which stage a plugin reached](https://code.claude.com/docs/en/plugins/loading#check-which-stage-a-plugin-reached)
  - `known_marketplaces.json` records each marketplace Claude Code has fetched, with its `source`, `installLocation`,
    `lastUpdated`, and `autoUpdate`. There is one per user, so a marketplace you add in one project is available in
    every project.
  - `installed_plugins.json` records each install with its `scope`, `installPath`, and `version`.
  - `cache/` holds the plugin files.
- Loaded, in the running session: the plugin set Claude Code loaded at startup or at the last reload. After you install,
  update, enable, or disable a plugin outside the `/plugin` panel, run `/reload-plugins` in the session or start a new
  session.
  [plugins/loading › Check which stage a plugin reached](https://code.claude.com/docs/en/plugins/loading#check-which-stage-a-plugin-reached)
- Plugins load at session start from `installed_plugins.json` and the cache without using the network. After the
  session starts, Claude Code checks the declared marketplaces in the background:
  [plugins/loading › Plugins and marketplaces that aren't on disk at session start](https://code.claude.com/docs/en/plugins/loading#plugins-and-marketplaces-that-aren’t-on-disk-at-session-start)
  - A marketplace that settings declare but `known_marketplaces.json` lacks: Claude Code clones the marketplace and can
    download enabled plugins that aren't cached yet. In an interactive session, Claude Code then reloads plugins.
  - A declared marketplace whose source changed in settings: Claude Code re-fetches it from the new source.
- `CLAUDE_CODE_ENABLE_BACKGROUND_PLUGIN_REFRESH=1` refreshes plugin state at turn boundaries in non-interactive mode
  after a background install completes. It is off by default because the refresh changes the system prompt
  mid-session, which invalidates prompt caching for that turn.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## Plugin ids and origins

- Every plugin has an id of the form `<name>@<origin>`, which is what you see in settings files and in
  `claude plugin list --json`. The part after `@` tells you where Claude Code found the plugin:
  [plugins/loading › Find where a plugin came from](https://code.claude.com/docs/en/plugins/loading#find-where-a-plugin-came-from)

  | ID ends in | How the plugin got there | How you turn it on or off |
  | :- | :- | :- |
  | `@<marketplace>` | You installed it from a marketplace you added | `"<name>@<marketplace>": true` or `false` under `enabledPlugins` in a settings file |
  | `@inline` | You started Claude Code with `--plugin-dir` or `--plugin-url`, set [`CLAUDE_CODE_PLUGIN_DIRS`](https://code.claude.com/docs/en/env-vars#variables), or an Agent SDK app passed the `plugins` option. It loads for that session only | On for the session unless the manifest sets `defaultEnabled: false` or a settings file sets `"<name>@inline": false` |
  | `@skills-dir` | You saved a plugin directory that has a `.claude-plugin/plugin.json` under `~/.claude/skills/` or the project's `.claude/skills/` | The manifest's `defaultEnabled`, unless a settings file sets `"<name>@skills-dir"` to `true` or `false` |
  | `@synced` | You or your organization turned it on for your claude.ai account, and Claude Code [downloaded it](https://code.claude.com/docs/en/plugins/loading#synced-plugins) | On unless the manifest sets `defaultEnabled: false` [where that applies](https://code.claude.com/docs/en/plugins/loading#control-which-synced-plugins-load) or a settings file sets `"<name>@synced": false`. If your organization marks a plugin as required, disabling it yourself has no effect |

- For a marketplace plugin, `<name>` is the entry name in `marketplace.json`; for `@inline` and `@skills-dir` it is the
  `name` in the plugin's manifest.
  [plugins/loading › Find where a plugin came from](https://code.claude.com/docs/en/plugins/loading#find-where-a-plugin-came-from)
- The origin names in the table are reserved, so no marketplace can be named `inline`, `skills-dir`, or `synced`.
  [plugins/loading › Find where a plugin came from](https://code.claude.com/docs/en/plugins/loading#find-where-a-plugin-came-from)
- A marketplace plugin has two names, and they can differ:
  [plugins/loading › Entry name and manifest name](https://code.claude.com/docs/en/plugins/loading#entry-name-and-manifest-name)
  - The entry name in `marketplace.json` is the install and enable key. It is what you write in `enabledPlugins`, what
    the cache directory is named after, and what `claude plugin list` shows.
  - The `name` in the manifest is what the plugin's components are namespaced under, and what name conflicts compare.

## Plugins shared through a repository

- To share a plugin through a repository, list it under `enabledPlugins` in `.claude/settings.json` or place it under
  `.claude/skills/`. Claude Code doesn't scan a project's `.claude/plugins/` directory.
  [plugins/loading › Plugins shared through a repository](https://code.claude.com/docs/en/plugins/loading#plugins-shared-through-a-repository)
- A project-scope plugin is checked into the repository and reaches every collaborator who clones it. Beyond the trust
  check it must pass and the limits on its MCP servers, its background monitors do not load. That limit doesn't apply
  to a plugin under your own `~/.claude/skills/`.
  [plugins/loading › Trust check and component limits for repository plugins](https://code.claude.com/docs/en/plugins/loading#trust-check-and-component-limits-for-repository-plugins)
- In a CLI session, plugins installed at project scope from the main checkout also load in a worktree of the same
  repository when the worktree's `.claude/settings.json` file enables them. This applies whether you create the
  worktree with `--worktree` or with `git worktree add`.
  [worktrees › What worktrees share with the main checkout](https://code.claude.com/docs/en/worktrees#what-worktrees-share-with-the-main-checkout)

## Plugins synced from claude.ai

- A plugin you turn on for your claude.ai account also loads in Claude Code, alongside the plugins you install from
  marketplaces. That includes plugins your organization turns on for its members. Each loads as `<name>@synced`, with
  no marketplace and no install record.
  [plugins/loading › Plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins)
- In terminal sessions, a synced plugin's skills, agents, hooks, MCP servers, and LSP servers all load, with the same
  trust as a marketplace plugin you installed.
  [plugins/loading › Plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins)
- Each time you start Claude Code in a terminal, it syncs once in the background, downloading new and updated plugins
  and removing the ones that you or your organization turned off.
  [plugins/loading › Plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins)
- Because the terminal sync runs in the background, it can finish after your session has started. When it adds or
  removes a synced plugin in an interactive session, you can see `Plugins changed. Run /reload-plugins to activate.`
  Run `/reload-plugins` there to load the change, or leave it for the next time you start Claude Code.
  [plugins/loading › Sync timing in terminal sessions](https://code.claude.com/docs/en/plugins/loading#sync-timing-in-terminal-sessions)
- If you turn a plugin on or off for your claude.ai account during a terminal session, Claude Code downloads or removes
  it the next time you start Claude Code.
  [plugins/loading › Sync timing in terminal sessions](https://code.claude.com/docs/en/plugins/loading#sync-timing-in-terminal-sessions)
- In your terminal, plugins sync only in sessions where you sign in with your claude.ai account. Claude Code neither
  downloads nor loads synced plugins in these terminal sessions, even after you sign in with `/login`:
  [plugins/loading › Sign-in requirements for terminal sync](https://code.claude.com/docs/en/plugins/loading#sign-in-requirements-for-terminal-sync)
  - A session where `ANTHROPIC_AUTH_TOKEN`, `CLAUDE_CODE_OAUTH_TOKEN`, or an `apiKeyHelper` script supplies the
    credential in place of that sign-in.
  - A session that doesn't
    [fetch feature flags from Anthropic](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching),
    such as one where you set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`. If you set only `DISABLE_TELEMETRY` or
    `DO_NOT_TRACK`, plugins can still sync. Plugins don't sync if you also point `ANTHROPIC_BASE_URL` at a host other
    than Anthropic's.
  - A session in bare mode or one you start with `--safe-mode`.
  - A session you start with a `--setting-sources` list that leaves out `user`.
- If you signed in on an earlier version of Claude Code, that sign-in doesn't cover plugins until Claude Code renews it
  in the background. To get access sooner, run `/login` again. Plugin sync then starts the next time you start Claude
  Code.
  [plugins/loading › Sign-in requirements for terminal sync](https://code.claude.com/docs/en/plugins/loading#sign-in-requirements-for-terminal-sync)
- You can turn synced plugins off one at a time, except a plugin your organization requires, or turn off every synced
  plugin:
  [plugins/loading › Control which synced plugins load](https://code.claude.com/docs/en/plugins/loading#control-which-synced-plugins-load)
  - One plugin: `claude plugin disable <name>@synced` in your shell and the `/plugin` **Installed** tab in a session
    both save `"<name>@synced": false` in your user-level `enabledPlugins`. To keep the plugin out of a project's
    terminal sessions, set the same key in the project's committed `.claude/settings.json`.
  - Every synced plugin, in a machine's terminal sessions: set `syncClaudeAiPlugins` to `false` in your user settings,
    or your organization sets it in managed settings. Claude Code stops downloading, and the next time you start it,
    it moves the plugins it already synced to `~/.claude/plugins/.trash/` and no longer loads them. If your
    organization turns off the **Plugins and skills** setting on claude.ai, plugins stop syncing too.
  - A plugin your organization requires: a plugin that your organization marks as required on claude.ai loads even if
    you disabled it earlier. `claude plugin list` marks it `required by your org`, and `claude plugin disable`
    refuses it with this message:

    ```text
    Plugin "<name>@synced" is required by your organization and can't be disabled here. Contact your admin to change it.
    ```

## Where a plugin is enabled

- You can set an `enabledPlugins` entry in any of six sources. The table lists them from lowest precedence to highest,
  and who each one applies to:
  [plugins/loading › Find where a plugin is enabled](https://code.claude.com/docs/en/plugins/loading#find-where-a-plugin-is-enabled)

  | Source | Where you set it | Reaches |
  | :- | :- | :- |
  | `--add-dir` | `.claude/settings.json` or `.claude/settings.local.json` in a directory you pass with `--add-dir` | This session only, and every other source overrides it. Can be [skipped until you save trust for the directory](https://code.claude.com/docs/en/plugins/loading#enabled-in-an-add-dir-directory-but-not-loaded) |
  | `user` | `~/.claude/settings.json` | You, in every project |
  | `project` | `.claude/settings.json` | Everyone who clones the repository |
  | `local` | `.claude/settings.local.json` | You, in this repository only |
  | `flag` | The `--settings` value you pass at launch | This session only |
  | `managed` | [Managed settings](https://code.claude.com/docs/en/managed-settings) | Every user the policy covers. `true` force-enables and `false` blocks, and no other source overrides them |

- These sources merge key by key. For each plugin id, the value that applies is the one from the highest-precedence
  source that mentions the id. A source that doesn't mention the id leaves the value from the lower-precedence source
  in effect.
  [plugins/loading › Find where a plugin is enabled](https://code.claude.com/docs/en/plugins/loading#find-where-a-plugin-is-enabled)
- If you set a plugin to `false` in `~/.claude/settings.json` and it still loads, a `true` in a higher-precedence source
  is overriding it. The plugin's row in `claude plugin list` and in `/plugin` shows the message below, which names the
  source that overrode you: `project`, `project, gitignored` for `.claude/settings.local.json`, `cli flag`, or
  `managed`.
  [plugins/loading › Disabled in user settings but still loads](https://code.claude.com/docs/en/plugins/loading#disabled-in-user-settings-but-still-loads)

  ```text
  Disabled in ~/.claude/settings.json but still loads — project settings enable it, which overrides your user setting
  ```

- To opt out of a project-enabled plugin on your machine, set the id to `false` in `.claude/settings.local.json`, which
  has higher precedence than the project file.
  [plugins/loading › Disabled in user settings but still loads](https://code.claude.com/docs/en/plugins/loading#disabled-in-user-settings-but-still-loads)

## Enabled in project settings but not installed

- By default, a plugin enabled only in your project's `.claude/settings.json` doesn't load at session start until you
  install it on your machine. With the marketplace on your machine when the session starts, the `/plugin` **Errors** tab
  shows a line ending in `isn't installed here`.
  [plugins/loading › Enabled in project settings but not installed](https://code.claude.com/docs/en/plugins/loading#enabled-in-project-settings-but-not-installed)
- If the marketplace isn't on your machine yet, add it before you install. Find its source in the
  `extraKnownMarketplaces` setting of `.claude/settings.json`, or ask the project's maintainer.
  [plugins/loading › Enabled in project settings but not installed](https://code.claude.com/docs/en/plugins/loading#enabled-in-project-settings-but-not-installed)
- To install, run this in a shell from the project, using the plugin's key in `enabledPlugins`. Then run
  `/reload-plugins` in your session or start a new session to load the plugin. Repeat the install in each of your
  clones, or use `--scope user` to cover all your projects.
  [plugins/loading › Enabled in project settings but not installed](https://code.claude.com/docs/en/plugins/loading#enabled-in-project-settings-but-not-installed)

  ```shell
  claude plugin install <name>@<marketplace> --scope project
  ```

- You can load a plugin without an install in these cases:
  [plugins/loading › Enabled in project settings but not installed](https://code.claude.com/docs/en/plugins/loading#enabled-in-project-settings-but-not-installed)
  - In a [seed directory](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci): you have nothing to run.
  - Listed by a relative path in a marketplace you added from a local path: you have nothing to run, because the plugin
    loads at session start.
  - Listed by a relative path, such as `./plugins/formatter`, in the `marketplace.json` of a git marketplace you've
    added: run `/reload-plugins` to load it for the current session only. To load it for one non-interactive `-p` run,
    set `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1`.
- Claude Code fetches a plugin with an external source only when one of these sources sets the plugin to `true`:
  [plugins/loading › Enabled in project settings but not installed](https://code.claude.com/docs/en/plugins/loading#enabled-in-project-settings-but-not-installed)
  - Your user settings
  - A `.claude/settings.local.json` that git doesn't track
  - The `--settings` flag
  - Managed settings

## Files on disk

- Claude Code keeps plugin files and state records under a plugins root, which is `~/.claude/plugins` unless you set
  `CLAUDE_CODE_PLUGIN_CACHE_DIR`. Every path in the table except `synced/` and `.trash/` is relative to that root. Those
  two stay under `~/.claude/plugins`.
  [plugins/loading › Find plugins on disk](https://code.claude.com/docs/en/plugins/loading#find-plugins-on-disk)

  | Path | What it holds |
  | :- | :- |
  | `cache/<marketplace>/<plugin>/<version>/` | One directory per installed version of a marketplace plugin. `<plugin>` is the marketplace entry name and `<version>` is the [resolved version](https://code.claude.com/docs/en/plugins/loading#versions-and-updates). `${CLAUDE_PLUGIN_ROOT}` points at this directory, so its path changes with every version |
  | `data/<plugin-id>/` | The plugin's persistent directory, [named from its plugin ID](https://code.claude.com/docs/en/plugins/components#path-variables-and-persistent-data), created on first use, and kept across updates. `${CLAUDE_PLUGIN_DATA}` points at this directory. By default, Claude Code deletes it when you uninstall the plugin's only remaining installation. For `--keep-data` and the other cases where it's kept, see [plugin uninstall](https://code.claude.com/docs/en/plugins/cli-reference#plugin-uninstall) |
  | `marketplaces/<name>/` | The clone or download of a marketplace added from GitHub, another Git host, or a URL. A marketplace added from a local `file` or `directory` source has no copy here, and its `installLocation` in `known_marketplaces.json` is the path you gave |
  | `mcpb/` | The files Claude Code extracts from the [MCP bundles](https://code.claude.com/docs/en/plugins/components#include-a-packaged-mcpb-server) that plugins declare |
  | `synced/` | The plugins Claude Code [synced from your claude.ai account](https://code.claude.com/docs/en/plugins/loading#synced-plugins) |
  | `.trash/` | Plugins that the claude.ai sync removed, such as after you turn one off on claude.ai or stop syncing |
  | `installed_plugins.json` and `known_marketplaces.json` | The records of what Claude Code has installed and which marketplaces it has fetched, described under [Check which stage a plugin reached](https://code.claude.com/docs/en/plugins/loading#check-which-stage-a-plugin-reached). A [marketplace hosted on claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai) is recorded in `known_marketplaces_claudeai.json` instead |
  | `flagged-plugins.json` | Plugins Claude Code flagged as removed because their marketplace delisted them; see [Host a marketplace](https://code.claude.com/docs/en/plugins/host-marketplace) |
  | `installed_plugins.set-aside.<date>.<hash>.json` and `installed_plugins.unreadable.<date>.<hash>.kept` | Dated copies Claude Code keeps before it drops install records that no version of Claude Code can use or rebuilds an unreadable `installed_plugins.json`. See [the recovery notes](https://code.claude.com/docs/en/plugins/troubleshooting#installed-plugins-json-could-not-be-read-and-was-rebuilt). They age out on the [`cleanupPeriodDays`](https://code.claude.com/docs/en/settings-reference#cleanupperioddays) schedule |

- Don't delete `~/.claude/plugins/`, which holds your installed plugins. Its `.trash/` is where you can recover synced
  plugins that Claude Code removed.
  [claude-directory › Clear local data](https://code.claude.com/docs/en/claude-directory#clear-local-data)
- `CLAUDE_CONFIG_DIR` overrides the configuration directory (default: `~/.claude`), and plugins are stored under that
  path. [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- When you update or uninstall a plugin, Claude Code writes an `.orphaned_at` marker into the previous version
  directory. A background cleanup removes that directory once the marker is at least 14 days old, and skips a version
  that it sees a session on the same machine still using.
  [plugins/loading › Cleanup of previous versions](https://code.claude.com/docs/en/plugins/loading#cleanup-of-previous-versions)
- The sweep runs only while `installed_plugins.json` records at least one install. After you uninstall your last plugin,
  orphaned directories stay until you install another.
  [plugins/loading › Cleanup of previous versions](https://code.claude.com/docs/en/plugins/loading#cleanup-of-previous-versions)
- Claude Code deletes the files in these paths under `~/.claude/` once they are older than `cleanupPeriodDays`:
  [claude-directory › Cleaned up automatically](https://code.claude.com/docs/en/claude-directory#cleaned-up-automatically)
  - `plugins/.trash/`: Claude Code can delete a folder before the age cutoff when it is over 7 days old and has three
    newer copies, or when `.trash/` holds over 1,024 folders.
  - `plugins/data/.set-aside/`: data directories of plugins from a marketplace that your organization replaced with one
    of the same name. Their age counts from the day Claude Code moved them, and a shorter `cleanupPeriodDays` in project
    settings doesn't apply. To keep one, move it somewhere else before the sweep deletes it.
  - `plugins/mcpb/`: a bundle's age counts from the last session that used it.

## In-place and copied plugins

- Claude Code loads some plugins in place from where you keep them and copies the rest into the cache, according to
  their origin:
  [plugins/loading › In-place and copied plugins](https://code.claude.com/docs/en/plugins/loading#in-place-and-copied-plugins)
  - `--plugin-dir` and skills-directory plugins: on your machine, the directory loads in place. A `--plugin-url` archive
    or a `--plugin-dir` `.zip` is extracted into a session temp directory first.
  - Relative-path plugins in a marketplace you added from a local path: the plugin loads in place from its path inside
    the marketplace folder. Your edits to the source directory take effect at the next session start or
    `/reload-plugins`, without a version bump. Its LSP servers, like its hook
    processes and MCP servers, receive a `CLAUDE_PLUGIN_ROOT` that points at the source directory.
  - `command`-source plugins in
    [link mode](https://code.claude.com/docs/en/plugins/marketplace-reference#command-plugin-source): the directory that
    the command printed loads in place, through links in the cache entry.
  - Every other marketplace plugin: Claude Code copies the plugin into `cache/<marketplace>/<plugin>/<version>/` at
    install and loads that copy. Files outside the plugin directory aren't copied, so when a script inside a copied
    plugin reads a path above the plugin root, such as `../shared`, it doesn't find them.
- Whether a plugin loads in place or from a cached copy, Claude Code rejects a component path that resolves outside the
  plugin root, whether the path is declared in `plugin.json` or in a marketplace entry:
  [plugins/loading › Paths that escape the plugin directory](https://code.claude.com/docs/en/plugins/loading#paths-that-escape-the-plugin-directory)
  - A path that points outside the plugin as written, such as `../shared-utils`.
  - A symlink that leads outside the plugin, other than
    [links between plugins within one marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#share-files-within-a-marketplace-with-symlinks).
  - On macOS and Linux, a path that contains a backslash anywhere in it, even when the path stays inside the plugin.
    Components declared with backslash paths therefore load on Windows only, so write component paths with forward
    slashes, such as `./commands/deploy.md`.
- A rejected path appears as a
  [`path escapes plugin directory`](https://code.claude.com/docs/en/errors#path-escapes-plugin-directory) error, and the
  plugin loads without that component.
  [plugins/loading › Paths that escape the plugin directory](https://code.claude.com/docs/en/plugins/loading#paths-that-escape-the-plugin-directory)
- When a copied plugin updates mid-session, hook commands, monitors, MCP servers, and LSP servers keep using the
  previous version's path. Run `/reload-plugins` to switch hooks, MCP servers, and LSP servers to the new path.
  Monitors require a session restart.
  [plugins/loading › Updates during a running session](https://code.claude.com/docs/en/plugins/loading#updates-during-a-running-session)

## Node.js package dependencies

- When Claude Code copies a plugin into the cache, it also installs the plugin's Node.js package dependencies there, so
  the plugin's hooks and MCP servers can load them. These are the npm and Bun packages a plugin declares in its own
  `package.json`.
  [plugins/loading › Node.js package dependencies](https://code.claude.com/docs/en/plugins/loading#node-js-package-dependencies)
- Claude Code installs the dependencies into the copied version directory each time it creates one:
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)
  - When you install a plugin
  - When Claude Code updates a plugin to a new version
  - At session start when an enabled plugin isn't cached yet, such as on a new machine
- For a relative-path plugin loaded in place from a marketplace you added from a local path, Claude Code doesn't install
  the dependencies into the source directory. Install them there yourself, or from a hook into `${CLAUDE_PLUGIN_DATA}`.
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)
- The install runs only when the plugin's root directory contains both a `package.json` and a supported lockfile. The
  lockfile decides which package manager Claude Code runs:
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)

  | Lockfile | Package manager |
  | :- | :- |
  | `bun.lock` | Bun |
  | `npm-shrinkwrap.json` or `package-lock.json` | npm |

- If a plugin contains more than one of these lockfiles, Claude Code uses the first match, checking in order:
  `bun.lock`, `npm-shrinkwrap.json`, `package-lock.json`.
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)
- Claude Code skips the install in these lockfile cases:
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)
  - `bun.lockb`: Bun's binary lockfile can't be checked. Ship a text `bun.lock` or an npm lockfile instead.
  - `yarn.lock` or `pnpm-lock.yaml`: replace it with an npm lockfile.
  - A lockfile in a format Claude Code doesn't read: an npm lockfile needs a `lockfileVersion` of `2` or `3`, which npm
    7 or later writes, and a `bun.lock` needs a `lockfileVersion` no higher than `2`.
- Include an npm lockfile to reach the most users. Claude Code runs the matched lockfile's package manager from the
  user's PATH and doesn't try the other lockfile instead if that package manager is missing.
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)
- For a plugin distributed through an npm source, use `npm-shrinkwrap.json`, because npm excludes `package-lock.json`
  from published packages.
  [plugins/loading › When the dependency install runs](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-runs)
- Claude Code constrains this dependency install so that no code from the plugin or its packages executes during it,
  and bounds how long it can run:
  [plugins/loading › Limits on the dependency install](https://code.claude.com/docs/en/plugins/loading#limits-on-the-dependency-install)
  - Registry packages only: every dependency must be a registry package pinned in the lockfile to an exact version. A
    plugin with a git, GitHub, folder, workspace, or linked dependency gets no install.
  - `https` downloads: a download link in the lockfile must use `https`, unless it points at the installing user's own
    default npm registry.
  - A separate install folder: the package manager runs in a folder of its own that holds only a copy of the checked
    dependency list, so npm and Bun don't read the plugin's `.npmrc`, `.env`, or `bunfig.toml`. When the install
    succeeds, Claude Code moves the resulting `node_modules` into the plugin.
  - Frozen resolution: the install uses exactly the versions the lockfile pins, and Claude Code skips it when
    `package.json` and the lockfile don't list the same dependencies.
  - No lifecycle scripts: `--ignore-scripts` keeps `preinstall`, `install`, and `postinstall` scripts from running, so
    dependencies that build native modules in those scripts download but don't compile during this install.
  - No overrides or patches: a plugin whose `package.json` sets npm `overrides` gets no install from an npm lockfile,
    and a plugin that sets Bun `patchedDependencies` gets no install from `bun.lock`.
  - 60-second timeout: Claude Code stops an install that runs longer and treats it as failed.
- Claude Code fetches an npm-source plugin before this dependency install, and none of the package's own install scripts
  run during the fetch.
  [plugins/loading › Limits on the dependency install](https://code.claude.com/docs/en/plugins/loading#limits-on-the-dependency-install)
- You can't turn the automatic install off. No setting or environment variable disables it.
  [plugins/loading › Limits on the dependency install](https://code.claude.com/docs/en/plugins/loading#limits-on-the-dependency-install)
- If the install fails or is skipped, the plugin still loads, but the parts of it that need the missing packages may
  not work.
  [plugins/loading › When the dependency install fails or is skipped](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-fails-or-is-skipped)
- `/plugin` and `claude plugin list` show a note on an enabled plugin whose cached copy has a lockfile and a
  `package.json` that lists runtime dependencies, but no `node_modules` directory. The note says whether the install
  didn't finish or can't run for this plugin.
  [plugins/loading › When the dependency install fails or is skipped](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-fails-or-is-skipped)
- When the automatic install can't provide a dependency, install it from a hook into the
  [persistent data directory](https://code.claude.com/docs/en/plugins/components#path-variables-and-persistent-data).
  That includes packages that need their lifecycle scripts to build, Python dependencies, plugins locked with Yarn or
  pnpm, and dependencies that aren't registry packages, such as git dependencies.
  [plugins/loading › When the dependency install fails or is skipped](https://code.claude.com/docs/en/plugins/loading#when-the-dependency-install-fails-or-is-skipped)

## Versions

- Claude Code computes a version for every plugin it installs, and that version is how it detects an update.
  `claude plugin update` and background auto-update compute the version again and don't replace the cached copy when it
  matches what `installed_plugins.json` records. An update that you start can still retry an unfinished dependency
  install in that copy.
  [plugins/loading › Versions and updates](https://code.claude.com/docs/en/plugins/loading#versions-and-updates)
- If a plugin's author pushed new commits and `claude plugin update` prints
  `<name> is already at the latest version (<version>).`, the version Claude Code computes for the plugin is unchanged,
  so the plugin's files on disk don't change. A manifest that pins `"version"` is one way the computed version stays
  the same across commits.
  [plugins/loading › Versions and updates](https://code.claude.com/docs/en/plugins/loading#versions-and-updates)
- The version also names the plugin's cache directory.
  [plugins/loading › Versions and updates](https://code.claude.com/docs/en/plugins/loading#versions-and-updates)
- A plugin loaded in place from a marketplace you added from a local path loads its current source files at every
  session start, whatever its version string says.
  [plugins/loading › Versions and updates](https://code.claude.com/docs/en/plugins/loading#versions-and-updates)
- For a plugin from a marketplace hosted on claude.ai, the version claude.ai records for the plugin is its version, and
  the manifest's `version` isn't read.
  [plugins/loading › Versions and updates](https://code.claude.com/docs/en/plugins/loading#versions-and-updates)
- For a marketplace you added by source, Claude Code picks the rule by the `source` type of the plugin's marketplace
  entry. For every [source type](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources) except
  `command`:
  [plugins/loading › How Claude Code computes the version](https://code.claude.com/docs/en/plugins/loading#how-claude-code-computes-the-version)
  1. The `version` field in the plugin's manifest comes first.
  2. Then the `version` field in the plugin's marketplace entry.
  3. When neither is set, the version comes from the source type:

  | Source type | Version when no `version` field is set |
  | :- | :- |
  | `github`, `url`, or `git-subdir` | The commit SHA of the source, shortened to 12 characters. A `git-subdir` version also carries a hash of the subdirectory path |
  | `archive` | The SHA-256 digest, shortened to 12 characters: the `sha256` pin in the marketplace entry, or the digest of the downloaded file when there is no pin |
  | Relative path inside a Git-hosted marketplace | The commit SHA of the installed directory |
  | Local directory, when neither the plugin directory nor its marketplace is a git repository | `unknown` |
  | `npm` | `unknown` |

- Claude Code doesn't take the version from a repository that encloses the install path, such as a git-managed
  `~/.claude`.
  [plugins/loading › How Claude Code computes the version](https://code.claude.com/docs/en/plugins/loading#how-claude-code-computes-the-version)
- For a `command` source, Claude Code always derives the version from what the command produced: a 12-character hash on
  its own, or `<manifest version>-<hash>` when the manifest sets one. The marketplace entry's `version` is ignored for
  command sources.
  [plugins/loading › How Claude Code computes the version](https://code.claude.com/docs/en/plugins/loading#how-claude-code-computes-the-version)
- Because the manifest comes first, a manifest that pins `"version": "1.0.0"` keeps every user on the cached copy until
  its author changes the string, however many commits they push. To let users track commits instead, leave `version`
  out of both the manifest and the entry.
  [plugins/loading › How Claude Code computes the version](https://code.claude.com/docs/en/plugins/loading#how-claude-code-computes-the-version)

## Marketplace refresh and auto-update

- When you install a plugin, Claude Code looks it up in its local copy of the marketplace catalog. The table shows which
  combinations of plugin name and command refresh the local copy:
  [plugins/loading › When Claude Code refreshes a marketplace before an install](https://code.claude.com/docs/en/plugins/loading#when-claude-code-refreshes-a-marketplace-before-an-install)

  | Plugin name | Command | What Claude Code refreshes |
  | :- | :- | :- |
  | `name@marketplace` | `/plugin install` or `claude plugin install` | The named marketplace, before the lookup |
  | `name` alone | `/plugin install` | Only marketplaces that have auto-update on, and only after the lookup misses |
  | `name` alone | `claude plugin install` | Nothing. It reads the cached catalogs without refreshing |

- The refresh before a `name@marketplace` install doesn't depend on the marketplace's auto-update setting or on
  `DISABLE_AUTOUPDATER`. When the refresh fails, the install proceeds from the cached catalog and
  `claude plugin install` reports `marketplace not refreshed`.
  [plugins/loading › When Claude Code refreshes a marketplace before an install](https://code.claude.com/docs/en/plugins/loading#when-claude-code-refreshes-a-marketplace-before-an-install)
- Claude Code skips the refresh before a `name@marketplace` install when:
  [plugins/loading › When Claude Code refreshes a marketplace before an install](https://code.claude.com/docs/en/plugins/loading#when-claude-code-refreshes-a-marketplace-before-an-install)
  - The marketplace was added from a local `file` or `directory` source, or is defined inline in settings with a
    [`settings` source](https://code.claude.com/docs/en/settings-reference#extraknownmarketplaces).
  - A seed directory supplies the marketplace.
  - Claude Code refreshed the marketplace within the last 30 seconds.
  - You set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`.
  - Managed settings block the marketplace, in which case Claude Code also refuses the install.
- In an interactive session, after you send your first message, Claude Code waits a random delay of up to ten minutes.
  It then refreshes every marketplace with auto-update on and updates the plugins installed from them on disk.
  [plugins/loading › When auto-update runs](https://code.claude.com/docs/en/plugins/loading#when-auto-update-runs)
- To load the new versions in a running session, run `/reload-plugins`. Otherwise, they load by the next time you start
  Claude Code.
  [plugins/loading › When auto-update runs](https://code.claude.com/docs/en/plugins/loading#when-auto-update-runs)
- To decide whether a marketplace auto-updates, Claude Code uses the first of these that applies:
  [plugins/loading › Which marketplaces and plugins auto-update](https://code.claude.com/docs/en/plugins/loading#which-marketplaces-and-plugins-auto-update)
  1. `autoUpdate` on its `extraKnownMarketplaces` entry in a settings file.
  2. `autoUpdate` on its `known_marketplaces.json` entry, which the auto-update toggle under `/plugin` **Marketplaces**
     writes. When your user, project, or local settings also declare the marketplace under `extraKnownMarketplaces`, the
     toggle writes `autoUpdate` there as well.
  3. The default: on for Anthropic's official marketplaces such as `claude-plugins-official`, off for
     `knowledge-work-plugins` and `first-party-plugins`, on for marketplaces added from claude.ai, and off for most
     other marketplaces.
- If you set the environment variable `DISABLE_UPDATES=1`, `DISABLE_AUTOUPDATER=1`, or
  `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, auto-update is off for every marketplace and the auto-update toggle is
  hidden, unless you also set `FORCE_AUTOUPDATE_PLUGINS=1`.
  [plugins/loading › Which marketplaces and plugins auto-update](https://code.claude.com/docs/en/plugins/loading#which-marketplaces-and-plugins-auto-update)
- Auto-update also skips a plugin whose marketplace entry declares a `headersHelper` command.
  [plugins/loading › Which marketplaces and plugins auto-update](https://code.claude.com/docs/en/plugins/loading#which-marketplaces-and-plugins-auto-update)
- Plugins with a `command` source don't wait for the auto-update pass. The printed directory reflects the tool's state
  at the time the command ran, so Claude Code runs the command again at these times:
  [plugins/loading › When a command source re-runs](https://code.claude.com/docs/en/plugins/loading#when-a-command-source-re-runs)
  - Every time you install or update the plugin.
  - Once per session for each enabled command-sourced plugin, in the background, shortly after the session starts. This
    run doesn't depend on the marketplace's auto-update setting or on `DISABLE_AUTOUPDATER`.
  - At startup or on `/reload-plugins`, when an enabled plugin's installed version is missing from the plugin cache.
- Claude Code skips the two background runs of a `command` source when you set
  `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`. Explicit installs and updates still run the command with that variable
  set.
  [plugins/loading › When a command source re-runs](https://code.claude.com/docs/en/plugins/loading#when-a-command-source-re-runs)
- When the command's hashed output has changed, Claude Code installs the result as a new version and reloads it in the
  running interactive session. If reloading would invalidate the session's prompt cache, your session keeps the old
  version until you run `/reload-plugins --force`.
  [plugins/loading › When a command source re-runs](https://code.claude.com/docs/en/plugins/loading#when-a-command-source-re-runs)

## `/reload-plugins`

- `/reload-plugins [--force]` applies pending plugin changes to the running session without restarting it. Pending
  changes are plugins you installed, updated, enabled, disabled, or edited on disk since the session started.
  [plugins/cli-reference › /reload-plugins](https://code.claude.com/docs/en/plugins/cli-reference#reload-plugins)
- When you close the `/plugin` panel with pending changes you made in it, Claude Code runs `/reload-plugins` for you.
  Run it yourself after plugin changes that happen outside the panel, such as a `claude plugin` command you ran in
  another terminal.
  [plugins/cli-reference › /reload-plugins](https://code.claude.com/docs/en/plugins/cli-reference#reload-plugins)
- `--force` applies the reload even when it would invalidate the prompt cache. `force` without dashes works too.
  [plugins/cli-reference › /reload-plugins](https://code.claude.com/docs/en/plugins/cli-reference#reload-plugins)
- In the one summary line the reload prints, which begins `Reloaded:`, the skills count covers every skill a plugin
  provides, both its `commands/` entries and its `SKILL.md` skills.
  [plugins/cli-reference › Reload summary](https://code.claude.com/docs/en/plugins/cli-reference#reload-summary)
- When a reloaded plugin is missing a dependency that Claude Code can resolve, Claude Code installs the dependency. When
  the reload applies, the summary includes `(+ N dependencies: <names>) resolved`. If Claude Code doesn't apply the
  reload or the summary shows `installed but not applied`, run `/reload-plugins --force`.
  [plugins/cli-reference › Dependencies installed during a reload](https://code.claude.com/docs/en/plugins/cli-reference#dependencies-installed-during-a-reload)
- When the reload would add or remove the `LSP` tool, as when it would add or remove a plugin MCP server, and that
  change would invalidate the prompt cache, Claude Code doesn't apply the reload. Pass `--force` to apply it anyway.
  [plugins/cli-reference › Reloads that change MCP tools](https://code.claude.com/docs/en/plugins/cli-reference#reloads-that-change-mcp-tools)
- `/reload-plugins` also runs in sessions without an interactive terminal, such as non-interactive mode with `-p`. In
  those sessions, the command runs only when you type it into the session yourself, such as in the `-p` prompt.
  [plugins/cli-reference › Sessions without an interactive terminal](https://code.claude.com/docs/en/plugins/cli-reference#sessions-without-an-interactive-terminal)
- In a session without an interactive terminal, when the command arrives another way, such as through Remote Control
  or a message relayed from Slack, it replies
  `/reload-plugins isn't available over a remote connection in this session.` and reloads nothing.
  [plugins/cli-reference › Sessions without an interactive terminal](https://code.claude.com/docs/en/plugins/cli-reference#sessions-without-an-interactive-terminal)
- The reload in a session without an interactive terminal doesn't connect or disconnect plugin MCP servers. Those
  changes take effect in your next session.
  [plugins/cli-reference › Sessions without an interactive terminal](https://code.claude.com/docs/en/plugins/cli-reference#sessions-without-an-interactive-terminal)
- When you move the session with `/cd`, Claude Code applies the plugins the new directory's settings enable, apart from
  ones that need an install. The change is part of the move, without the full re-read warning that pauses a
  `/reload-plugins`.
  [prompt-caching › When plugin changes apply](https://code.claude.com/docs/en/prompt-caching#when-plugin-changes-apply)

## Launch flags and session modes

- In bare mode, pass the context you need with a flag:
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)

  | To load | Use |
  | - | - |
  | A plugin | `--plugin-dir <path>`, `--plugin-url <url>` |

- In bare mode, the hooks of a plugin you load with a flag still don't run.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- `claude --safe-mode` starts a session with plugins disabled. In a plugin that managed settings force-enable, the
  command, HTTP, prompt, and agent hooks stay on, and the skills, agents, commands, and MCP servers are turned off.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)
- Agent view applies `--plugin-dir` to itself and passes it through to the sessions you dispatch from it, so a plugin
  you load this way is available in those sessions. Repeat `--plugin-dir` once per value: `claude agents` doesn't
  support the space-separated form. You can place `--plugin-dir` before or after `agents`.
  [agent-view › Settings, plugins, and MCP servers](https://code.claude.com/docs/en/agent-view#settings-plugins-and-mcp-servers)
- When you background a session, configuration flags from the original launch, including `--plugin-dir`, carry through
  to the backgrounded session.
  [agent-view › What carries over when you background](https://code.claude.com/docs/en/agent-view#what-carries-over-when-you-background)
- A wrapper-injected `--plugin-dir` placed before the `remote-control` verb never reaches the sessions Remote Control
  starts. Claude Code ignores it, as a flag that is harmless to drop, and Remote Control starts.
  [errors › Not carried over to the sessions Remote Control starts](https://code.claude.com/docs/en/errors#not-carried-over-to-the-sessions-remote-control-starts)

## Prompt cache

- Claude Code never invalidates the cache for a plugin's skills, commands, agents, hooks, monitors, or themes. It
  appends their content after the existing conversation, so the next request pays for that content and still reads
  everything before it from the cache.
  [prompt-caching › Plugin components that keep the cache](https://code.claude.com/docs/en/prompt-caching#plugin-components-that-keep-the-cache)
- When you disable a plugin you enabled earlier in the session, Claude Code restores the previous request shape. If
  that prefix is still within its cache lifetime, the next request reads the older cache entry instead of rebuilding.
  [prompt-caching › Plugins you enable and then disable in one session](https://code.claude.com/docs/en/prompt-caching#plugins-you-enable-and-then-disable-in-one-session)

## Name conflicts

- When enabled plugins from different origins share a manifest name, this order decides which one loads in a terminal
  session, from highest precedence to lowest:
  [plugins/loading › Name conflicts](https://code.claude.com/docs/en/plugins/loading#name-conflicts)
  1. A plugin whose id appears in managed settings `enabledPlugins`, as `true` or `false`. A `--plugin-dir` copy whose
     manifest name matches the id's name part isn't loaded, and you see
     `--plugin-dir copy of "<name>" ignored: plugin is locked by managed settings`.
  2. An enabled `--plugin-dir`, `--plugin-url`, or `CLAUDE_CODE_PLUGIN_DIRS` plugin. It replaces a same-named installed
     marketplace plugin or skills-directory plugin. An installed marketplace plugin is replaced silently:
     `claude plugin list` still shows the marketplace row as enabled, because that row reflects your settings. Only the
     log Claude Code writes under `~/.claude/debug/` when you start with `--debug` records
     `Plugin "<name>" from --plugin-dir overrides installed version`.
  3. An installed marketplace plugin.
  4. A skills-directory plugin.
  5. A plugin synced from claude.ai. In a terminal session, when an enabled plugin from another origin has the same
     name, Claude Code loads that plugin and reports the synced copy as not loaded. To use the claude.ai copy instead,
     disable your own copy.
- Because the order compares manifest names, a `--plugin-dir` plugin named `hello-plugin` replaces
  `hello@example-marketplace` when that plugin's manifest also says `"name": "hello-plugin"`.
  [plugins/loading › Name conflicts](https://code.claude.com/docs/en/plugins/loading#name-conflicts)
- A disabled session-only plugin doesn't shadow, so the marketplace copy loads instead. The origin table shows the
  `"<name>@inline": false` entry that disables one.
  [plugins/loading › Keep a session-only plugin from loading](https://code.claude.com/docs/en/plugins/loading#keep-a-session-only-plugin-from-loading)
- When you install and enable two plugins with the same manifest name from different marketplaces, one plugin per name
  loads a [hooks module](https://code.claude.com/docs/en/plugins/mods/overview), as one per name registers its
  `hooks/hooks.json` hooks. In the `/plugin` **Errors** tab, the note for the left-out copy begins
  `Its hooks module does not load` for a hooks module.
  [plugins/loading › Hooks when two enabled plugins share a name](https://code.claude.com/docs/en/plugins/loading#hooks-when-two-enabled-plugins-share-a-name)

## Network hosts

- Claude Code requires access to these URLs for plugins and marketplaces. Allowlist them in your proxy configuration
  and firewall rules:
  [network-config › Network access requirements](https://code.claude.com/docs/en/network-config#network-access-requirements)
  - `downloads.claude.ai`: plugin executable downloads.
  - `storage.googleapis.com`: plugin install counts and metadata shown in `/plugin`.
  - `registry.npmjs.org`: plugin installs (fetching npm-source plugin packages and installing plugins' Node.js package
    dependencies).
  - `github.com`: cloning GitHub-hosted plugin marketplaces and plugins, including the official Anthropic marketplace,
    over HTTPS or SSH. To clone GitHub `owner/repo` sources over HTTPS only, set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`.

## Not stated by the documentation

- Whether plugin auto-update runs in a session that is not interactive. The documentation states the auto-update pass
  for an interactive session.
  [plugins/loading › When auto-update runs](https://code.claude.com/docs/en/plugins/loading#when-auto-update-runs)
- Where `synced/` and `.trash/` sit when `CLAUDE_CONFIG_DIR` is set. One section says they stay under
  `~/.claude/plugins`; the variable's row says plugins are stored under the path it names.
  [plugins/loading › Find plugins on disk](https://code.claude.com/docs/en/plugins/loading#find-plugins-on-disk)
