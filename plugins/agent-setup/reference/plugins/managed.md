# Managing plugins for an organisation

How an administrator requires, pre-installs and restricts plugins with managed settings, sets update policy, and
supplies plugins to containers and CI.

## Contents

- Delivering plugin policy
- Requiring a marketplace and its plugins
- Requiring plugins per repository
- When the plugin keys apply
- Confirming a rollout
- Seeding containers and CI
- Restricting marketplace sources
- Policy keys
- Allowlist entries
- How allowlist entries match
- Blocklist entries
- Allowing the official marketplace and your own
- Registration of the official marketplace
- Update policy
- Release channels for user groups
- Auditing
- What managed settings can't enforce
- Troubleshooting policy

## Delivering plugin policy

- Managed settings let you decide which plugins Claude Code installs and allows on every machine in your organisation.
  Most of the controls in this file take effect only from managed settings.
  [plugins/org › Manage Claude Code plugins for your organization](https://code.claude.com/docs/en/plugins/org#page-title)
- Plugins you turn on for members' claude.ai accounts on the plugins page in **Organization settings** reach Claude
  Code as [synced plugins](https://code.claude.com/docs/en/plugins/loading#synced-plugins).
  [plugins/org › Manage Claude Code plugins for your organization](https://code.claude.com/docs/en/plugins/org#page-title)
- Managed settings reach a machine through one of three delivery mechanisms:
  [plugins/org › Choose a delivery mechanism](https://code.claude.com/docs/en/plugins/org#choose-a-delivery-mechanism)
  - **Server-managed settings**: set the plugin keys as JSON at **Organization settings > Claude Code > Managed
    settings**. Requires an Owner role in your Claude organisation.
  - **MDM policies**: on macOS, deliver a plist whose top-level keys are the settings keys. On Windows, store the whole
    JSON document as a string in a registry value.
  - **Managed settings file**: place a `managed-settings.json` at the platform's system path. You can also add files
    to the `managed-settings.d/` drop-in directory beside it.
- Use server-managed settings if you have a Claude for Teams or Enterprise organisation on claude.ai and your devices
  aren't all under MDM. Otherwise use an MDM policy or the managed settings file.
  [plugins/org › Choose a delivery mechanism](https://code.claude.com/docs/en/plugins/org#choose-a-delivery-mechanism)
- By default, only one of the three sources applies on a machine. Claude Code uses the first that delivers a policy
  key, checking server-managed settings first, then MDM policies, then the managed settings file.
  [plugins/org › Which managed source applies on a machine](https://code.claude.com/docs/en/plugins/org#which-managed-source-applies-on-a-machine)
- If server-managed settings deliver even one unrelated policy key, Claude Code ignores the plugin keys in an MDM
  policy or managed settings file on that machine, apart from the
  [keys it reads from every source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source).
  [plugins/org › Which managed source applies on a machine](https://code.claude.com/docs/en/plugins/org#which-managed-source-applies-on-a-machine)
- To apply every source instead, set `managedSourcesBehavior` to `"merge"`.
  [plugins/org › Which managed source applies on a machine](https://code.claude.com/docs/en/plugins/org#which-managed-source-applies-on-a-machine)
- With `"merge"`, an allowlist such as `strictKnownMarketplaces` still comes whole from the highest source that sets
  it, without entries from lower sources.
  [settings-reference › `managedSourcesBehavior`](https://code.claude.com/docs/en/settings-reference#managedsourcesbehavior)
- With managed settings, an administrator can allowlist or blocklist marketplace sources, force-enable plugins, turn
  off the `--plugin-dir` and `--plugin-url` flags and the `CLAUDE_CODE_PLUGIN_DIRS` variable, limit hooks to those from
  managed settings and force-enabled plugins, and stop plugins from members' claude.ai accounts from loading in terminal
  sessions with `syncClaudeAiPlugins`.
  [plugins/security › Enforce plugin controls for your organization](https://code.claude.com/docs/en/plugins/security#enforce-plugin-controls-for-your-organization)

## Requiring a marketplace and its plugins

- A marketplace is a catalogue of plugins that Claude Code fetches from a git repository, a URL, or a local path. Once
  you register a marketplace on a machine, Claude Code can install plugins from it.
  [plugins/org › Pre-install and require plugins](https://code.claude.com/docs/en/plugins/org#pre-install-and-require-plugins)
- To install plugins for a fleet, set two keys together in managed settings: `extraKnownMarketplaces` registers a
  marketplace on each machine, and `enabledPlugins` names the plugins to install and enable from it.
  [plugins/org › Pre-install and require plugins](https://code.claude.com/docs/en/plugins/org#pre-install-and-require-plugins)
- Add the marketplace under `extraKnownMarketplaces`, keyed by the marketplace's own `name` from its
  `marketplace.json`. Each marketplace entry carries a `source` object with a `source` field naming the type, such as
  `github`. Add each plugin under `enabledPlugins` as `plugin-name@marketplace-name`.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)

  ```json
  {
    "extraKnownMarketplaces": {
      "your-marketplace": {
        "source": { "source": "github", "repo": "your-org/your-marketplace" },
        "autoUpdate": true
      }
    },
    "enabledPlugins": {
      "code-formatter@your-marketplace": true,
      "deploy-helper@your-marketplace": true
    }
  }
  ```

- After the settings reach a machine, Claude Code registers the marketplace and installs the plugins at the start of
  the user's next session. Users see them in `/plugin`, and disabling one at their own scope doesn't stop it from
  loading, because managed settings take precedence over every other scope.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)
- To block a plugin at every scope and hide it from the marketplace listing, set it to `false` in the managed
  `enabledPlugins`.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)
- In the entry, `autoUpdate` `true` keeps the marketplace and its plugins refreshing in the background, and `false`
  turns that off. `github` is one of several source types: a `git` source takes a `url` for GitLab or an internal
  host, and a `url` source takes the address of a hosted `marketplace.json`.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)
- If the marketplace is a private git repository, each user needs read access to it. The clone of a git-based
  marketplace runs with git on the user's machine, using stored credentials and no prompts. For users without git-host
  accounts, use a seed instead.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)
- A managed marketplace entry replaces a lower-precedence entry with the same name, and the two entries' fields don't
  merge.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)
- Anthropic's official marketplace `claude-plugins-official` needs no `extraKnownMarketplaces` entry when
  `enabledPlugins` sets one of its plugins to `true`. That `name@claude-plugins-official` entry declares the
  marketplace by itself, wherever these keys apply. If you enable none of its plugins and still want it registered on
  every machine, give it an explicit entry.
  [plugins/org › Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins)
- To roll out a bundle of plugins with dependencies, put the bundle plugin in `enabledPlugins`.
  [plugins/org › Require plugins per repository](https://code.claude.com/docs/en/plugins/org#require-plugins-per-repository)

## Requiring plugins per repository

- To cover one repository's contributors instead of your whole fleet, set `extraKnownMarketplaces` and
  `enabledPlugins` in that repository's `.claude/settings.json`. The `extraKnownMarketplaces` entries apply only in a
  folder the contributor has trusted, and in an untrusted folder Claude Code ignores them without a message.
  [plugins/org › Require plugins per repository](https://code.claude.com/docs/en/plugins/org#require-plugins-per-repository)
- Setting `enabledPlugins` in the repository doesn't install the plugin. Once the marketplace is registered, ask each
  contributor to run `claude plugin install <name>@<marketplace> --scope project`. Until they do, the `/plugin`
  **Errors** tab can show a line ending in `isn't installed here`.
  [plugins/org › Require plugins per repository](https://code.claude.com/docs/en/plugins/org#require-plugins-per-repository)
- Contributors don't need the install when a local `directory` or `file` marketplace lists the plugin with a
  relative-path `source`.
  [plugins/org › Require plugins per repository](https://code.claude.com/docs/en/plugins/org#require-plugins-per-repository)
- If you use a local `directory` or `file` source with a relative path, the path resolves against your repository's
  main checkout. When you run Claude Code from a git worktree, the path still points at the main checkout, so all
  worktrees share the same marketplace location.
  [plugins/org › Require plugins per repository](https://code.claude.com/docs/en/plugins/org#require-plugins-per-repository)

## When the plugin keys apply

- The table shows when each kind of Claude Code session applies `extraKnownMarketplaces` and `enabledPlugins`, from
  managed settings and from a repository's `.claude/settings.json`.
  [plugins/org › When each surface applies the plugin keys](https://code.claude.com/docs/en/plugins/org#when-each-surface-applies-the-plugin-keys)

  | Surface | Managed `extraKnownMarketplaces` and `enabledPlugins` | Repository `.claude/settings.json` |
  | :- | :- | :- |
  | Terminal, interactive | Applied at session start on every machine that receives the settings | `extraKnownMarketplaces` applied after trust; `enabledPlugins` applied at session start |
  | `-p` and CI | Applied at session start, with installs running in the background | `extraKnownMarketplaces` in trusted folders only; `enabledPlugins` applied |

- In a `-p` or CI run, marketplaces and plugins install in the background, so a plugin can be missing from the first
  turn. Set `CLAUDE_CODE_SYNC_PLUGIN_INSTALL=1` to make the run wait for the install before its first query.
  [plugins/org › When each surface applies the plugin keys](https://code.claude.com/docs/en/plugins/org#when-each-surface-applies-the-plugin-keys)
- `CLAUDE_CODE_SYNC_PLUGIN_INSTALL_TIMEOUT_MS` is the timeout in milliseconds for the stage of synchronous plugin
  installation that includes adding marketplaces. When exceeded, Claude Code moves on to loading plugins from the
  marketplaces added so far. When unset, Claude Code waits until that stage completes.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- When `CLAUDE_CODE_SYNC_PLUGIN_INSTALL` is set, Claude Code emits `system/plugin_install` events while marketplace
  plugins install before the first turn.
  [headless › Track plugin installs](https://code.claude.com/docs/en/headless#track-plugin-installs)

  | Field | Type | Description |
  | - | - | - |
  | `type` | `"system"` | message type |
  | `subtype` | `"plugin_install"` | identifies this as a plugin install event |
  | `status` | `"started"`, `"installed"`, `"failed"`, or `"completed"` | `started` and `completed` bracket the overall install; `installed` and `failed` report individual marketplaces |
  | `name` | string, optional | marketplace name, present on `installed` and `failed` |
  | `error` | string, optional | failure message, present on `failed` |
  | `uuid` | string | unique event identifier |
  | `session_id` | string | session the event belongs to |

## Confirming a rollout

- On one machine, start Claude Code and run `/plugin`: the marketplace and the plugins are listed. In CI, run
  `claude -p` with `--output-format stream-json --verbose`: the `init` event lists the loaded plugins under `plugins`.
  [plugins/org › Confirm the rollout](https://code.claude.com/docs/en/plugins/org#confirm-the-rollout)
- Use the plugin fields in the `system/init` event to catch a plugin that didn't load:
  [headless › Fail CI when a plugin or MCP server doesn't load](https://code.claude.com/docs/en/headless#fail-ci-when-a-plugin-or-mcp-server-doesn’t-load)

  | Field | Type | Description |
  | - | - | - |
  | `plugins` | array | plugins that loaded successfully, each with `name` and `path` |
  | `plugin_errors` | array | plugin load-time errors, each with `plugin`, `type`, and `message`. Includes unsatisfied dependency versions and `--plugin-dir` load failures such as a missing path or invalid archive. The key is omitted when there are no errors |

- When a `--plugin-dir` directory or archive itself fails to load, its `plugin_errors` entry includes the resolved
  absolute path as `path`. Use it to tell which of several `--plugin-dir` values failed.
  [headless › Fail CI when a plugin or MCP server doesn't load](https://code.claude.com/docs/en/headless#fail-ci-when-a-plugin-or-mcp-server-doesn’t-load)

## Seeding containers and CI

- For container images and CI runners that can't clone at runtime, pre-populate a plugins directory at build time
  and point `CLAUDE_CODE_PLUGIN_SEED_DIR` at it. Claude Code registers the seed's marketplaces at startup and loads
  plugin caches from the seed in place, without cloning. A seed also serves users who have no git-host account.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- At build time, set `CLAUDE_CODE_PLUGIN_CACHE_DIR` to the seed path so the marketplace and plugins install there
  instead of `~/.claude/plugins`:
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)

  ```bash
  CLAUDE_CODE_PLUGIN_CACHE_DIR=/opt/claude-seed claude plugin marketplace add your-org/your-marketplace
  CLAUDE_CODE_PLUGIN_CACHE_DIR=/opt/claude-seed claude plugin install code-formatter@your-marketplace
  ```

- The seed has the same layout as `~/.claude/plugins`: `known_marketplaces.json`, `marketplaces/<name>/`, and
  `cache/<marketplace>/<plugin>/<version>/`. You can mount the seed at a different path than you built it at.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- At runtime, set `CLAUDE_CODE_PLUGIN_SEED_DIR=/opt/claude-seed` in the container's environment. To use several
  seeds, separate their paths with `:` on Unix or `;` on Windows. Claude Code uses the first seed that contains a given
  marketplace or plugin cache.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- Claude Code ignores `CLAUDE_CODE_PLUGIN_CACHE_DIR`, `CLAUDE_CODE_PLUGIN_SEED_DIR` and `CLAUDE_CODE_SYNC_PLUGINS` in
  the `env` of project and local settings.
  [settings-reference › Variables Claude Code ignores in `env`](https://code.claude.com/docs/en/settings-reference#variables-claude-code-ignores-in-env)
- The plugins in a seed aren't enabled on their own. Set `enabledPlugins` for each seed plugin you want loaded, in
  managed settings or in the repository's `.claude/settings.json`.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- To verify a seed, run `claude -p` with `--output-format stream-json --verbose` in the image. In the `init` event's
  `plugins` list, each loaded plugin's `path` is under the seed, such as
  `/opt/claude-seed/cache/your-marketplace/code-formatter/1.0.0`.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- Seed marketplaces follow these rules:
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
  - **Read-only**: Claude Code never writes to the seed and forces `autoUpdate` off for seed marketplaces.
  - **Build from the declared source**: if user or managed settings declare a seed marketplace's name in
    `extraKnownMarketplaces`, build the seed from that source and `ref`.
  - **Opting out**: when the repository's settings enable a seed plugin, users opt out with `claude plugin disable`,
    not by removing the marketplace.
  - **Update and remove fail**: `claude plugin marketplace update <name>` and `remove` without `--scope` on a seed
    marketplace fail with a message that names the seed directory.
  - **Policy still applies**: the allowlist and blocklist check a seed marketplace's recorded source too. Allow the
    source you built the seed from.
- For fleets with no outbound git access, combine a seed with `directory` or `file` marketplace sources on a shared
  mount. Set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` as well, which also turns off plugin auto-update.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- In CI/CD environments, configure a git credential helper before installing plugins from private repositories. On
  GitHub Actions, export a token with read access to the marketplace repository as `GH_TOKEN`, then run
  `gh auth setup-git`. The default workflow token can only access the workflow's own repository, so a private
  marketplace in another repository needs a personal access token or app token.
  [plugins/org › Seed containers and CI](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
- The `anthropics/claude-code-action` step takes these inputs as `with:` keys:
  [github-actions › Action parameters](https://code.claude.com/docs/en/github-actions#action-parameters)

  | Parameter | Description | Required |
  | - | - | - |
  | `plugin_marketplaces` | Newline-separated list of plugin marketplace Git URLs | No |
  | `plugins` | Newline-separated list of plugin names to install before execution | No |

- The `plugins` input takes `plugin-name@marketplace-name`, where the marketplace name comes from the marketplace's own
  manifest rather than its repository URL.
  [github-actions › Run a skill](https://code.claude.com/docs/en/github-actions#run-a-skill)

## Restricting marketplace sources

- The managed `strictKnownMarketplaces` allowlist and `blockedMarketplaces` blocklist decide which marketplace sources
  plugins may come from. A marketplace's source is the git repository, URL, or local path that Claude Code fetches it
  from. Both lists match the source of the marketplace a plugin comes from, not the plugin's own entry inside that
  marketplace.
  [plugins/org › Restrict what users can install](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install)
- Pair the lists with `disableSideloadFlags` so users can't load plugins from a local directory or URL either.
  [plugins/org › Restrict what users can install](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install)
- Both lists apply before anything downloads and again at session start:
  [plugins/org › Restrict what users can install](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install)
  - **Before a download**: the lists apply when a user adds a marketplace and on every install, update, refresh, and
    auto-update.
  - **At session start**: Claude Code checks installed marketplace plugins again. When a list stops one from loading,
    `/plugin` shows an error such as `Marketplace "<name>" is not in the allowed marketplace list` or
    `Marketplace "<name>" is blocked by enterprise policy`.
- Where the two lists are enforced depends on where you set them. Set in the claude.ai admin console, Claude Code
  enforces both lists in the sessions that
  [read server-managed settings](https://code.claude.com/docs/en/managed-settings#where-and-when-a-policy-applies).
  Set in a managed settings file, OS-level policy, or other managed source, Claude Code enforces both lists where it
  reads that source, and claude.ai doesn't read it.
  [plugins/org › Restrict what users can install](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install)
- While any allowlist is set, or a blocklist names any source other than `skills-dir`, a plugin whose marketplace
  Claude Code can't find doesn't load. `/plugin` shows the policy error for it rather than a not-found error. The
  common case is a stale `enabledPlugins` entry for a marketplace nobody registered.
  [plugins/org › Restrict what users can install](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install)
- An empty allowlist, `[]`, locks every marketplace source out, including the official marketplace.
  [plugins/org › Lock every source out](https://code.claude.com/docs/en/plugins/org#lock-every-source-out)
- The `[]` lockdown doesn't cover the plugins synced from claude.ai, which Claude Code downloads from each user's
  account rather than from a marketplace. To stop those as well, turn off the **Plugins and skills** setting on
  claude.ai for your organisation. To stop them in terminal sessions and keep that setting on, set
  `syncClaudeAiPlugins` to `false` in managed settings.
  [plugins/org › Lock every source out](https://code.claude.com/docs/en/plugins/org#lock-every-source-out)

## Policy keys

- The table lists each plugin policy key, what it enforces, and what it can't do.
  [plugins/org › Control matrix](https://code.claude.com/docs/en/plugins/org#control-matrix)

  | Key | What it enforces | What it can't do |
  | :- | :- | :- |
  | `strictKnownMarketplaces` | Allowlist of marketplace sources. `[]` blocks every source, including the official marketplace. Alias: `allowedMarketplaces` | Doesn't register a marketplace, restrict entries inside an allowed marketplace, or block `--plugin-dir` |
  | `blockedMarketplaces` | Blocklist of marketplace sources, checked before the allowlist | Doesn't block a marketplace already registered from a source it doesn't match |
  | `syncClaudeAiPlugins` | Set `false` to stop terminal sessions downloading and loading the plugins [synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins) for each user's account | Doesn't turn off one synced plugin. For that, set `"<name>@synced": false` in [`enabledPlugins`](https://code.claude.com/docs/en/settings-reference#enabledplugins) |
  | `enabledPlugins` | `true` force-enables, `false` blocks at every scope and hides the plugin | Doesn't install a plugin whose marketplace isn't registered or allowed |
  | `disableSideloadFlags` | Rejects `--plugin-dir`, `--plugin-url`, `--agents`, the Agent SDK `plugins` option, and folders named in the [`CLAUDE_CODE_PLUGIN_DIRS`](https://code.claude.com/docs/en/env-vars#variables) variable at startup, and `--mcp-config` too unless every server in it is an in-process `type: "sdk"` entry. Refuses plugin folders an Agent SDK application adds mid-session with the [`addPlugins`](https://code.claude.com/docs/en/agent-sdk/typescript#load-more-plugin-folders-with-addplugins) option | Doesn't restrict `.mcp.json`, `claude mcp add`, or servers a local Agent SDK application adds with the [`setMcpServers()`](https://code.claude.com/docs/en/agent-sdk/typescript#mcpsetserversresult) method. Pair it with the [`allowedMcpServers`](https://code.claude.com/docs/en/managed-mcp) setting |
  | `disableCommandPluginSources` | Blocks plugins with a `command` source from installing, updating, or loading. A `command` source is one whose plugin directory is produced by running a command on the machine. When unset, it takes the value of `allowManagedHooksOnly` | Doesn't affect other source types |
  | `allowManagedHooksOnly` | Restricts which hooks run. See [`allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedhooksonly) | Doesn't trust hooks from plugins users enable themselves |
  | [`allowManagedPermissionRulesOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly) | Ignores the `allowed-tools` field in a plugin's skills and commands, apart from [exempt sources](https://code.claude.com/docs/en/plugins/org#exempt-plugins-from-managed-only-rules) | Doesn't stop a plugin from loading |
  | `strictPluginOnlyCustomization` | Blocks skills, agents, hooks, and MCP servers from user and project sources. It also stops [skills-directory plugins](https://code.claude.com/docs/en/plugins/org#keep-skills-directory-plugins-loading) loading. Set `true` to cover all four types, or an array of `skills`, `agents`, `hooks`, and `mcp` values such as `["skills", "hooks"]` to cover some | Doesn't restrict which plugins users install, or reject the CLI flags that sideload plugins, agents, and MCP servers. Pair it with `strictKnownMarketplaces` and `disableSideloadFlags` |
  | `pluginSuggestionMarketplaces` | Marketplaces whose plugins may appear as install suggestions in the terminal. See [Recommend plugins](https://code.claude.com/docs/en/plugins/org#recommend-plugins) | Doesn't affect the built-in tips |
  | `pluginTrustMessage` | Appends your text to the [trust warning](https://code.claude.com/docs/en/plugins/security#trust-warning-before-you-install) in the `/plugin` details pane. Users who [type `/plugin install`](https://code.claude.com/docs/en/plugins/install#install-a-plugin) with `name@marketplace` or a [git address](https://code.claude.com/docs/en/plugins/install#install-from-a-git-address) see your text after the install | Doesn't change the warning's text |
  | [`CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL=1`](https://code.claude.com/docs/en/env-vars) | Stops interactive terminal sessions from auto-registering the official marketplace | Doesn't remove a marketplace already registered. The allowlist and blocklist gate the same auto-registration without it. A machine that started once with it set doesn't resume auto-registration after you unset it |

- Every key in the rows above is a managed setting, apart from these three:
  [plugins/org › Control matrix](https://code.claude.com/docs/en/plugins/org#control-matrix)
  - **`enabledPlugins`**: you can set it in any scope, and managed settings lock it.
  - **`syncClaudeAiPlugins`**: each user can also set it in their own user or local settings.
  - **`CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL`**: this is an environment variable that you deliver
    through the managed `env` block.
- `strictKnownMarketplaces` can also be spelled `allowedMarketplaces`, and `extraKnownMarketplaces` can also be
  spelled `additionalMarketplaces`. When a file sets both spellings, the canonical key's value applies.
  [plugins/org › Aliases for the marketplace keys](https://code.claude.com/docs/en/plugins/org#aliases-for-the-marketplace-keys)
- Older clients ignore the aliases. In a file that a mixed fleet reads, keep the canonical names.
  [plugins/org › Aliases for the marketplace keys](https://code.claude.com/docs/en/plugins/org#aliases-for-the-marketplace-keys)
- Claude Code may rewrite `additionalMarketplaces` to `extraKnownMarketplaces` when it updates the file.
  [settings-reference › Marketplace key aliases](https://code.claude.com/docs/en/settings-reference#marketplace-key-aliases)
- In a Claude apps gateway `managed` block, every other policy inherits any key it doesn't set from the `match: {}`
  catch-all, and `blockedMarketplaces` takes the union of base and policy.
  [claude-apps-gateway-config › `managed`](https://code.claude.com/docs/en/claude-apps-gateway-config#managed)

## Allowlist entries

- Set the allowlist to a list of these source objects. Most entries match exactly, `hostPattern` and `pathPattern`
  entries match as regular expressions, and `github` owner wildcards match by owner:
  [plugins/org › Allowlist with `strictKnownMarketplaces`](https://code.claude.com/docs/en/plugins/org#allowlist-with-strictknownmarketplaces)
  - **`github`**: `{ "source": "github", "repo": "your-org/approved-plugins" }`, with optional `ref` and `path`.
  - **`github` owner wildcard**: `{ "source": "github", "repo": "your-org/*" }` matches every repository under that
    owner. The `*` must stand for the whole repository name. Claude Code ignores entries such as `*/plugins` and
    `your-org/tools-*` as invalid, so they match nothing.
  - **`git`**: `{ "source": "git", "url": "https://gitlab.example.com/tools/plugins.git" }`, with optional `ref` and
    `path`.
  - **`url`**: `{ "source": "url", "url": "https://plugins.example.com/marketplace.json" }`.
  - **`file` and `directory`**: `{ "source": "file", "path": "/opt/marketplace/marketplace.json" }` or
    `{ "source": "directory", "path": "/opt/marketplace/plugins" }`, with absolute paths.
  - **`hostPattern`**: `{ "source": "hostPattern", "hostPattern": "^github\\.example\\.com$" }`, matched against the
    host of `github`, `git`, and `url` sources. The pattern matches anywhere in the hostname, so anchor it with `^` and
    `$` as shown to match the whole host. A `github` source always counts as `github.com`. Use a `hostPattern` entry
    for a GitHub Enterprise Server or GitLab host where developers create their own marketplaces.
  - **`pathPattern`**: `{ "source": "pathPattern", "pathPattern": "^/opt/approved/" }`, matched against the `path` of
    `file` and `directory` sources. The pattern matches anywhere in the path, so start it with `^` to pin a directory
    prefix.
- For a `hostPattern` entry, Claude Code takes the hostname from `url` sources, and takes it from `git` sources
  depending on the git URL's form:
  [settings-reference › Allowed source types](https://code.claude.com/docs/en/settings-reference#allowed-source-types)
  - A URL with a scheme, such as `https://` or `ssh://`: the hostname in the URL.
  - An SSH address without a scheme, in git's `user@host:path` form, such as `git@git.example.com:tools/plugins.git`:
    the host between `@` and `:`, which is the host git connects to.
  - Any other form without a scheme: no host, so no `strictKnownMarketplaces` `hostPattern` entry matches it. For a
    `blockedMarketplaces` `hostPattern`, Claude Code takes a host from a wider set of forms, so a blocklist entry can
    still match such a form.
- `file` and `directory` sources have no host and never match a `hostPattern` entry.
  [settings-reference › Allowed source types](https://code.claude.com/docs/en/settings-reference#allowed-source-types)
- The allowlist and blocklist match a
  [marketplace hosted on claude.ai](https://code.claude.com/docs/en/plugins/install#add-from-claude-ai) by its host.
  To allow or block one, add a `hostPattern` entry that matches `claude.ai` to `strictKnownMarketplaces` or
  `blockedMarketplaces`.
  [plugins/org › Marketplaces hosted on claude.ai](https://code.claude.com/docs/en/plugins/org#marketplaces-hosted-on-claude-ai)
- On the allowlist, such an entry admits your organisation's claude.ai marketplaces and the claude.ai default
  marketplaces, but not a marketplace made of a member's own claude.ai uploads or one whose scope claude.ai didn't
  state.
  [plugins/org › Marketplaces hosted on claude.ai](https://code.claude.com/docs/en/plugins/org#marketplaces-hosted-on-claude-ai)

## How allowlist entries match

- A `url` entry matches on its `url` value; `headers` aren't compared.
  [plugins/org › How entries match](https://code.claude.com/docs/en/plugins/org#how-entries-match)
- For `github` and `git` entries, the `repo` or `url`, the `ref`, and the `path` must all match, or be absent on both
  sides:
  [plugins/org › How entries match](https://code.claude.com/docs/en/plugins/org#how-entries-match)
  - An entry without `ref` doesn't cover a source with `ref: "main"`.
  - An entry for `your-org/your-marketplace` doesn't cover a `git` URL that clones the same repository.
  - A trailing slash, a `.git` suffix, or `ssh://` in place of `https://` is a different value. When a marketplace can
    be cloned by more than one URL, prefer a `hostPattern` entry.
- Owner-wildcard entries follow the exact rules for `ref` and match any `path` inside the repository unless the entry
  pins one. Wildcard matching is case-sensitive on the allowlist.
  [plugins/org › How entries match](https://code.claude.com/docs/en/plugins/org#how-entries-match)

## Blocklist entries

- `blockedMarketplaces` takes the same source objects as `strictKnownMarketplaces` and is checked first, so a source
  on both lists is blocked.
  [plugins/org › Blocklist with `blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#blocklist-with-blockedmarketplaces)
- Blocklist matching is wider than allowlist matching:
  [plugins/org › Blocklist with `blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#blocklist-with-blockedmarketplaces)
  - Git URLs are canonicalised, so the `git@` and `https://` forms, `.git` suffixes, and trailing slashes of one
    `github.com` repository all match the same entry.
  - A `github` entry also blocks the equivalent `git` URL, and the other way around.
  - For an `owner/*` entry, the owner comparison is case-insensitive.
  - An entry without `ref` or `path` blocks every ref and path of the repositories it matches.
- This entry blocks every repository under one GitHub owner:
  [plugins/org › Blocklist with `blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#blocklist-with-blockedmarketplaces)

  ```json
  {
    "blockedMarketplaces": [
      { "source": "github", "repo": "untrusted-org/*" }
    ]
  }
  ```

- The `url` entries in `blockedMarketplaces` also apply when a user adds an `https://` repository URL that Claude Code
  clones rather than fetches, such as a bare `github.com` or `gitlab.com` repository URL. The user can't add that URL
  if an entry names it. The match ignores the `.git` suffix and any ref the user appends after `#`.
  [plugins/org › Blocklist with `blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#blocklist-with-blockedmarketplaces)
- A blocklist that names only the `{ "source": "skills-dir" }` entry doesn't count as an active restriction, so it
  doesn't stop plugins whose marketplace Claude Code can't find from loading.
  [plugins/org › Blocklist with `blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#blocklist-with-blockedmarketplaces)

## Allowing the official marketplace and your own

- This managed settings policy allows the official marketplace and your own, registers both, force-enables two
  plugins, and rejects `--plugin-dir`:
  [plugins/org › Allow the official marketplace and your own](https://code.claude.com/docs/en/plugins/org#allow-the-official-marketplace-and-your-own)

  ```json
  {
    "strictKnownMarketplaces": [
      { "source": "github", "repo": "anthropics/claude-plugins-official" },
      { "source": "github", "repo": "your-org/*" },
      { "source": "skills-dir" }
    ],
    "extraKnownMarketplaces": {
      "claude-plugins-official": {
        "source": { "source": "github", "repo": "anthropics/claude-plugins-official" }
      },
      "your-marketplace": {
        "source": { "source": "github", "repo": "your-org/your-marketplace" },
        "autoUpdate": true
      }
    },
    "enabledPlugins": {
      "code-formatter@your-marketplace": true,
      "deploy-helper@your-marketplace": true
    },
    "disableSideloadFlags": true
  }
  ```

- On a machine with this policy, adding any source outside the list, for example
  `/plugin marketplace add https://example.com/other-marketplace.git`, fails with a message containing
  `is blocked by enterprise policy` followed by the allowed sources. `claude --plugin-dir ./x` exits with a message
  naming `disableSideloadFlags`.
  [plugins/org › Allow the official marketplace and your own](https://code.claude.com/docs/en/plugins/org#allow-the-official-marketplace-and-your-own)
- If you remove the `{ "source": "skills-dir" }` entry from this allowlist, skills-directory plugins stop loading.
  [plugins/org › Allow the official marketplace and your own](https://code.claude.com/docs/en/plugins/org#allow-the-official-marketplace-and-your-own)
- Register both marketplaces with explicit `extraKnownMarketplaces` entries, rather than relying on the allowlist or
  on the official marketplace registering itself:
  [plugins/org › Allow the official marketplace and your own](https://code.claude.com/docs/en/plugins/org#allow-the-official-marketplace-and-your-own)
  - **The allowlist doesn't register anything**: an `extraKnownMarketplaces` entry does, and it must itself pass the
    allowlist. Claude Code refuses to register a managed marketplace whose source the allowlist doesn't match.
  - **The official marketplace registers itself only in an interactive terminal session**: even there, it registers
    only when the allowlist permits it. A `-p` run or a terminal attached to a cloud session never registers it.
  - **A blocked attempt is remembered**: if a machine ever ran under a policy that blocked the official marketplace,
    Claude Code records the blocked attempt and doesn't retry after the policy changes. An `[]` lockdown is one such
    policy. That machine registers it again only through an `extraKnownMarketplaces` entry such as the one in this
    policy, an `enabledPlugins` entry for one of its plugins, or a manual `/plugin marketplace add`.

## Registration of the official marketplace

- The first time a developer starts an interactive terminal session, Claude Code registers the official marketplace,
  `claude-plugins-official`. It downloads the catalogue from `downloads.claude.ai` and, if that fails, clones it from
  `github.com`.
  [claude-apps-gateway-deploy › Plugin marketplace requests](https://code.claude.com/docs/en/claude-apps-gateway-deploy#plugin-marketplace-requests)
- `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` doesn't stop the first registration. Either of these managed settings
  does:
  [claude-apps-gateway-deploy › Plugin marketplace requests](https://code.claude.com/docs/en/claude-apps-gateway-deploy#plugin-marketplace-requests)
  - **A marketplace list**: a `strictKnownMarketplaces` allowlist that leaves the marketplace out, or a
    `blockedMarketplaces` entry that names it.
  - **An environment variable**: `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL` set to `"1"` in the managed
    `env` block.
- Official plugin marketplace auto-install isn't covered by `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`; disable it
  with `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables),
  [data-usage › Default behaviors by API provider](https://code.claude.com/docs/en/data-usage#default-behaviors-by-api-provider)
- With a Claude apps gateway, Claude Code fetches plugin marketplaces directly from each developer's machine, not
  through the gateway.
  [claude-apps-gateway-deploy › Plugin marketplace requests](https://code.claude.com/docs/en/claude-apps-gateway-deploy#plugin-marketplace-requests)
- The first registration can run before the developer signs in to the gateway, when no gateway policy has arrived. To
  cover that first start, deliver your choice in client-side managed settings as well as in the gateway policy's `cli`
  or `code` block.
  [claude-apps-gateway-deploy › Plugin marketplace requests](https://code.claude.com/docs/en/claude-apps-gateway-deploy#plugin-marketplace-requests)

## Update policy

- You can set update policy per marketplace, for the whole fleet, or per user group through release channels.
  [plugins/org › Set update policy](https://code.claude.com/docs/en/plugins/org#set-update-policy)
- Plugin auto-update runs in the background after startup for marketplaces that have it turned on. To decide for the
  fleet, set `"autoUpdate": true` or `false` on a managed `extraKnownMarketplaces` entry.
  [plugins/org › Turn auto-update on or off per marketplace](https://code.claude.com/docs/en/plugins/org#turn-auto-update-on-or-off-per-marketplace)
  - If the managed entry sets the field, Claude Code refuses the user's `/plugin` toggle with an error that starts
    `Auto-update for '<name>' is set by`.
  - If the managed entry leaves the field unset, the user's toggle persists.
- To turn plugin auto-update off for every marketplace, set `DISABLE_AUTOUPDATER` in the managed `env` block. The same
  variable also stops Claude Code's own updates.
  [plugins/org › Turn updates off for the whole fleet](https://code.claude.com/docs/en/plugins/org#turn-updates-off-for-the-whole-fleet)

  ```json
  {
    "env": {
      "DISABLE_AUTOUPDATER": "1"
    }
  }
  ```

- To stop Claude Code's own updates but keep plugin auto-update, add `"FORCE_AUTOUPDATE_PLUGINS": "1"` to the same
  block. The other
  [environment variables that stop plugin auto-update](https://code.claude.com/docs/en/plugins/loading#when-auto-update-runs)
  work the same way.
  [plugins/org › Turn updates off for the whole fleet](https://code.claude.com/docs/en/plugins/org#turn-updates-off-for-the-whole-fleet)
- `DISABLE_AUTOUPDATER` doesn't cover plugins with a `command` source. Claude Code re-runs each enabled one's command
  every session and installs the output when it changed. `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` stops the
  background runs.
  [plugins/org › Turn updates off for the whole fleet](https://code.claude.com/docs/en/plugins/org#turn-updates-off-for-the-whole-fleet)

## Release channels for user groups

- To run stable and early-access channels, host two marketplaces that point at different refs of the same plugins.
  You can then give each user group its own marketplace in these ways:
  [plugins/org › Assign release channels to user groups](https://code.claude.com/docs/en/plugins/org#assign-release-channels-to-user-groups)
  - **Endpoint-managed settings**: deploy a separate managed settings file or MDM profile to each group's devices. If
    a device also has an organisation-wide source, check
    [which source applies](https://code.claude.com/docs/en/managed-settings#precedence-within-the-managed-tier).
  - **Claude apps gateway**: define one gateway policy per group. By default, the gateway applies the first policy that
    matches a user, so order the policies so that each user matches their group's policy first. List every marketplace
    a group needs in its `extraKnownMarketplaces` map, because policies' maps don't merge.
  - **Server-managed settings**: on an Enterprise plan, give each group its own configuration in the admin console.
    That configuration doesn't merge with the organisation-wide one, so include every setting and marketplace the
    group needs.
- With any of these mechanisms, give the stable group this setting, and give the early-access group the same setting
  for the second marketplace, `latest-tools`:
  [plugins/org › Assign release channels to user groups](https://code.claude.com/docs/en/plugins/org#assign-release-channels-to-user-groups)

  ```json
  {
    "extraKnownMarketplaces": {
      "stable-tools": {
        "source": { "source": "github", "repo": "your-org/stable-tools" },
        "autoUpdate": true
      }
    }
  }
  ```

## Auditing

- OpenTelemetry events and the Analytics API tell you what your fleet installs and runs.
  [plugins/org › Audit and review](https://code.claude.com/docs/en/plugins/org#audit-and-review)
- `claude_code.plugin_installed` records each install, and `claude_code.plugin_loaded` records each enabled plugin at
  session start. Both events redact or omit third-party plugin and marketplace names unless you set
  `OTEL_LOG_TOOL_DETAILS=1`.
  [plugins/org › OpenTelemetry events](https://code.claude.com/docs/en/plugins/org#opentelemetry-events)
- On the Enterprise plan, `GET /v1/organizations/analytics/plugins` returns per-plugin, per-day install and
  invocation counts across Claude Code and Cowork. You can group the counts by user or RBAC group. Plugin activity
  that reaches Anthropic without a plugin name appears in one aggregate `third-party` row.
  [plugins/org › Analytics API](https://code.claude.com/docs/en/plugins/org#analytics-api)

## What managed settings can't enforce

- These requests from security reviews have no dedicated key in the current settings schema. The nearest existing
  controls are:
  [plugins/org › Plan for what managed settings can't enforce](https://code.claude.com/docs/en/plugins/org#plan-for-what-managed-settings-can’t-enforce)
  - **Per-user or per-group targeting**: deliver each group its own settings, as for release channels.
  - **Restricting entries inside an allowed marketplace**: the allowlist matches marketplace sources. To block one
    plugin from an allowed marketplace, set it to `false` in managed `enabledPlugins`.
  - **Hiding `/plugin`**: no key disables the command. The nearest equivalent combines an allowlist naming only your
    marketplace, managed `enabledPlugins` entries for the plugins you supply, and `disableSideloadFlags`.
  - **Gating `--plugin-dir` through the allowlist**: the allowlist doesn't cover `--plugin-dir`.
    `disableSideloadFlags` does.
  - **Enforcing the claude.ai plugin toggles through these keys**: you can't set these keys from the plugins page in
    **Organization settings**. What members and your organisation turn on in claude.ai reaches the CLI as synced
    plugins, which have their own controls.

## Troubleshooting policy

- If plugin policy doesn't behave as expected on a machine, check for these symptoms first:
  [plugins/org › Troubleshoot policy](https://code.claude.com/docs/en/plugins/org#troubleshoot-policy)
  - **The managed file didn't parse**: when a `managed-settings.json` isn't valid JSON, Claude Code refuses to start
    and prints an error naming the file. A file that parses but has one invalid entry keeps the rest of its policy.
  - **The managed source didn't load**: run `/status` inside Claude Code in a terminal and look for
    `Enterprise managed settings` in the list of setting sources.
  - **A user reports that a marketplace is `blocked by enterprise policy`**: to find the setting behind the message,
    see [Blocked by your organization](https://code.claude.com/docs/en/plugins/troubleshooting#blocked-by-your-organization).
  - **A plugin the user disabled in `~/.claude/settings.json` still loads**: another settings source re-enabled it,
    such as a managed `enabledPlugins` entry that force-enables it. `/plugin` and `claude plugin list` show
    `Disabled in ~/.claude/settings.json but still loads` with that settings source.
