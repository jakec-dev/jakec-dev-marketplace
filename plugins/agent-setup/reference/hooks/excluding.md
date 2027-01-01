# Excluding hooks

Turning hooks off or restricting them: `disableAllHooks`, `allowManagedHooksOnly`, the HTTP hook allowlists,
`strictPluginOnlyCustomization.hooks`, workspace trust, `--bare`, `--safe-mode`, `CLAUDE_CODE_SIMPLE`, the sandbox
boundary, and reviewing a plugin's hooks before installing.

## Contents

- [Turning all hooks off](#turning-all-hooks-off)
- [Restricting hooks to managed ones](#restricting-hooks-to-managed-ones)
- [HTTP hook allowlists](#http-hook-allowlists)
- [Workspace trust](#workspace-trust)
- [Subagent frontmatter hooks and trust](#subagent-frontmatter-hooks-and-trust)
- [Session flags and environment variables](#session-flags-and-environment-variables)
- [The sandbox boundary](#the-sandbox-boundary)
- [Reviewing a plugin's hooks](#reviewing-a-plugins-hooks)
- [Not stated by the documentation](#not-stated-by-the-documentation)

## Turning all hooks off

- To remove a hook defined in a settings file, delete its entry from that file. There is no way to disable an
  individual hook while keeping it in the configuration.
  [hooks › Disable or remove hooks](https://code.claude.com/docs/en/hooks#disable-or-remove-hooks)
- To temporarily disable all hooks without removing them, set `"disableAllHooks": true` in your settings file. Scope:
  any file; type: Boolean; default: unset, so hooks run. Claude Code reads the value left after settings precedence
  applies, so a `"disableAllHooks": false` in a project's `.claude/settings.json` overrides a `true` in your user
  settings.
  [hooks › Disable or remove hooks](https://code.claude.com/docs/en/hooks#disable-or-remove-hooks),
  [settings-reference › `disableAllHooks`](https://code.claude.com/docs/en/settings-reference#disableallhooks)

  ```json
  {
    "disableAllHooks": true
  }
  ```

- To turn hooks off for one run whatever the project's settings say, pass `--settings '{"disableAllHooks": true}'`,
  which takes precedence over project and local settings. Setting it in your user settings alone isn't enough before
  `claude -p` in a repository you didn't write, because the repository's project settings take precedence over yours
  and can set it back to `false`.
  [hooks › Disable or remove hooks](https://code.claude.com/docs/en/hooks#disable-or-remove-hooks),
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)
- The key also turns off any custom status line and any custom file suggestion command; `false` lets hooks, the status
  line and the file suggestion command run. When managed settings set it, `statusLine` and `fileSuggestion`
  are off entirely. When it is `true` outside managed settings after settings precedence applies,
  they narrow to managed settings: Claude Code runs a managed value if one is deployed, and otherwise skips your value
  without warning. The `/goal` command can't run while hooks are disabled, and the `/hooks` menu shows a notice instead
  of your hooks.
  [settings-reference › `disableAllHooks`](https://code.claude.com/docs/en/settings-reference#disableallhooks),
  [settings-reference › Status line and file suggestion gates](https://code.claude.com/docs/en/settings-reference#status-line-and-file-suggestion-gates)
- Its reach depends on the file that carries it. In managed settings, Claude Code disables every configured hook,
  including managed ones, so a `PreToolUse` hook in your managed settings no longer blocks anything. It keeps running
  the hooks the Agent SDK registers in process. In any other settings file,
  Claude Code disables project and local hooks, and in most cases user and plugin hooks; managed hooks, Agent SDK hooks,
  and hooks from plugins force-enabled in managed `enabledPlugins` keep running. Only `disableAllHooks` set at the
  managed settings level can disable managed hooks.
  [settings-reference › `disableAllHooks`](https://code.claude.com/docs/en/settings-reference#disableallhooks),
  [hooks › Disable or remove hooks](https://code.claude.com/docs/en/hooks#disable-or-remove-hooks),
  [plugins/mods/admin › Choose how much to allow](https://code.claude.com/docs/en/plugins/mods/admin#choose-how-much-to-allow)
- In the Agent SDK's `managedSettings` option, on a machine where an administrator deploys managed settings, Claude Code
  ignores the key unless the administrator
  [lets an embedding host add policy](https://code.claude.com/docs/en/managed-settings#let-an-embedding-host-add-policy).
  Where it takes effect, user, project, local and plugin hooks stop, as do any in the SDK's `settings` option; an
  administrator's managed hooks, force-enabled plugins' hooks and your SDK hook callbacks keep running. Passing
  `disableAllHooks: true` there doesn't by itself disable command plugin sources.
  [settings-reference › `disableAllHooks`](https://code.claude.com/docs/en/settings-reference#disableallhooks),
  [settings-reference › `disableCommandPluginSources`](https://code.claude.com/docs/en/settings-reference#disablecommandpluginsources)
- The key also stops mods, which are plugins whose code registers hooks. In managed settings, the mods in every
  installed plugin stop, your organization's included. In any other settings file, the mods you installed stop and your
  organization's mods keep running. Mods built into Claude Code keep running in both cases, each with its own switch.
  [settings-reference › `disableAllHooks`](https://code.claude.com/docs/en/settings-reference#disableallhooks)
- In settings you deploy, an invalid `disableAllHooks`, even a quoted boolean, is dropped with a warning, because
  enforcing `true` would also unload your managed hooks. An invalid value from an embedding host can still turn off
  user, project and local hooks.
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)

## Restricting hooks to managed ones

- `allowManagedHooksOnly` restricts hook execution to hooks your organization deploys. Scope: managed; type: Boolean;
  default: unset, so hooks from every settings scope and plugin run. `true`: only managed hooks run, plus hooks the
  Agent SDK registers in process and hooks from plugins your managed settings force-enable through `enabledPlugins`;
  Claude Code matches on the full `plugin@marketplace` ID, so a plugin with the same name from a different marketplace
  stays blocked. A mod in such a plugin loads only when it counts as your organization's. `false`: hooks from every
  settings scope and plugin run.
  [settings-reference › `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedhooksonly),
  [settings-reference › What runs under `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly)

  ```json
  {
    "allowManagedHooksOnly": true
  }
  ```

- Everything else is blocked: user, project and local hooks, hooks and mods from other installed plugins, and hooks
  declared in agent frontmatter. A plugin's monitors don't start unless the plugin is force-enabled. Mods built into
  Claude Code keep running. To block only users' mods, set
  `allowManagedModsOnly` instead, which leaves users' settings hooks running.
  [settings-reference › What runs under `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly),
  [plugins/mods/admin › Choose how much to allow](https://code.claude.com/docs/en/plugins/mods/admin#choose-how-much-to-allow)
- Claude Code also reads `statusLine` and `fileSuggestion` from managed settings only, following the status line and
  file suggestion gates. It disables plugins with a `command` source, including plugins force-enabled in managed
  `enabledPlugins`, unless `disableCommandPluginSources` is explicitly set to `false`. It blocks marketplace
  `headersHelper` commands unless `disableCommandPluginSources` is explicitly set to `false`, except for a marketplace
  that managed settings themselves declare.
  [settings-reference › What runs under `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly),
  [settings-reference › Status line and file suggestion gates](https://code.claude.com/docs/en/settings-reference#status-line-and-file-suggestion-gates),
  [hooks › Hook locations](https://code.claude.com/docs/en/hooks#hook-locations)
- The `/goal` command can't run while `allowManagedHooksOnly` is set, because it depends on hooks.
  [settings-reference › What runs under `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly)
- Developers can edit a force-enabled plugin's hooks when Claude Code runs it from a copy in their `~/.claude/plugins`
  directory, as it does for plugins from a remote marketplace. To make a hook harder to edit, choose one of these
  setups:
  [settings-reference › Make force-enabled plugin hooks harder to edit](https://code.claude.com/docs/en/settings-reference#make-force-enabled-plugin-hooks-harder-to-edit)
  - Move the hook to the managed settings where you set `allowManagedHooksOnly`: it's then as hard to edit as those
    settings, which a developer with admin rights on the machine can still change. Put any script it runs on each
    machine in a directory that only an administrator can write to, parent directories included.
  - Keep the hook in a plugin: on each machine, deploy the plugin's marketplace to a directory that only an
    administrator can write to, parent directories included, declare that directory by absolute path in the managed
    `extraKnownMarketplaces` setting, and list the plugin in the marketplace by relative path. Install any Node.js
    packages it needs yourself, in the plugin's folder there. If you also restrict marketplaces with
    `strictKnownMarketplaces`, add the marketplace directory to that list, or Claude Code refuses to register it.
- Under `managedSourcesBehavior` set to `"merge"`, Claude Code treats `allowManagedHooksOnly` as a lock: it applies the
  strictest value any source sets, and a looser value applies only from the highest-ranked source.
  [managed-settings › Compose every managed source](https://code.claude.com/docs/en/managed-settings#compose-every-managed-source)
- `strictPluginOnlyCustomization` with `"hooks"` in its array locks the `hooks` surface: Claude Code stops running
  hooks from user, project and local `settings.json`, and keeps running hooks in managed settings and hooks from
  plugins other than skills-directory plugins. It also stops frontmatter hooks in personal and project agents, and in
  agents under `--add-dir` directories; those agents still load while their own surface isn't locked. Scope: managed;
  default: not locked.
  [settings-reference › `strictPluginOnlyCustomization.hooks`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization-hooks)

  ```json
  {
    "strictPluginOnlyCustomization": ["hooks"]
  }
  ```

## HTTP hook allowlists

- Set the two HTTP hook allowlists in managed settings to cover hooks your organization deploys, or in any settings
  file to cover other hooks.
  [hooks › Limit HTTP hooks](https://code.claude.com/docs/en/hooks#limit-http-hooks)
- `allowedHttpHookUrls` limits which URLs HTTP hooks can target: Claude Code runs a covered hook only if its URL matches
  a pattern in the list merged across settings files. Scope: any file, and arrays merge across settings files; type:
  array of URL patterns, with `*` as a wildcard; default: unset, so any URL is allowed.
  [settings-reference › `allowedHttpHookUrls`](https://code.claude.com/docs/en/settings-reference#allowedhttphookurls)

  ```json
  {
    "allowedHttpHookUrls": ["https://hooks.example.com/*", "http://localhost:*"]
  }
  ```

  This allows any URL under `https://hooks.example.com/` and any `http://localhost` URL.
- Hostname matching is case-insensitive and treats `hooks.example.com.`, with the trailing dot that marks a fully
  qualified domain name, the same as `hooks.example.com`.
  In the Agent SDK's `managedSettings` option, Claude Code ignores a list with entries; pass it in the SDK's
  [`settings` option](https://code.claude.com/docs/en/agent-sdk/typescript#options) instead.
  [settings-reference › `allowedHttpHookUrls`](https://code.claude.com/docs/en/settings-reference#allowedhttphookurls)
- `httpHookAllowedEnvVars` limits which environment variables HTTP hooks can put in request headers: a covered hook can
  use a variable only if both its own `allowedEnvVars` and this key's list, merged across settings files, name it.
  Scope: any file, and arrays merge across settings files; type: array of environment variable names; default: unset,
  so each hook's own `allowedEnvVars` list applies.
  In the Agent SDK's `managedSettings` option, Claude Code ignores a list with entries; pass it in the SDK's
  [`settings` option](https://code.claude.com/docs/en/agent-sdk/typescript#options) instead.
  [settings-reference › `httpHookAllowedEnvVars`](https://code.claude.com/docs/en/settings-reference#httphookallowedenvvars)

  ```json
  {
    "httpHookAllowedEnvVars": ["MY_TOKEN", "HOOK_SECRET"]
  }
  ```

- In a Claude apps gateway `managed` block with `policy_mode: layered`, the gateway refuses to start on
  `disableAllHooks`, `allowedHttpHookUrls` or `httpHookAllowedEnvVars` in any policy other than `match: {}`.
  [claude-apps-gateway-config › Settings that `policy_mode: layered` refuses](https://code.claude.com/docs/en/claude-apps-gateway-config#apply-every-matching-policy)

- When a managed source sets `allowedHttpHookUrls` or `httpHookAllowedEnvVars` to a value Claude Code can't read, it
  enforces an empty managed allowlist until you fix the value. An HTTP hook then runs only if another settings file
  lists its URL, and a header variable is interpolated only if another settings file names it. If only an individual
  entry is invalid, Claude Code strips that entry and enforces the rest. Both keys merge across settings files, so
  entries in your user, project or local settings still apply while the managed list is empty.
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)

## Workspace trust

- Claude Code checks workspace trust before it runs any hook from a settings file. In an interactive session, it holds
  back hooks from every settings file, including your own `~/.claude/settings.json`, until you accept the workspace
  trust dialog for the folder, or for a parent directory whose trust extends to it.
  [hooks › Workspace trust](https://code.claude.com/docs/en/hooks#workspace-trust)
- In a `-p` or SDK session, Claude Code never shows the dialog and treats the folder as trusted, so hooks committed in
  a repository's `.claude/settings.json` run in a folder you've never trusted.
  [hooks › Workspace trust](https://code.claude.com/docs/en/hooks#workspace-trust),
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- Before you script `claude -p` over a repository you didn't write, review its `.claude/` settings files, start with
  `--bare`, or turn hooks off for that run. `--bare` makes Claude Code skip hooks from the project; the project's
  `env` block and helpers such as `awsAuthRefresh` in its settings files still apply, and Claude Code reads
  `apiKeyHelper` only from `--settings`.
  [hooks › Workspace trust](https://code.claude.com/docs/en/hooks#workspace-trust),
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)
- Each row is one kind of content a repository can supply; the rows here are the two that hold hooks. The
  columns are the two situations in which you haven't trusted the folder itself: you trusted only a parent folder, or
  you ran `claude -p` or the SDK there, which never shows the trust dialog. The parent-folder column doesn't apply
  inside a nested repository: in an interactive session Claude Code shows the trust dialog for it, and a `claude -p` or
  SDK run there follows the `claude -p` column.
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)

  | What the repository supplies | You trusted only a parent folder | `claude -p` or the SDK, folder never trusted |
  | :- | :- | :- |
  | [Hooks](https://code.claude.com/docs/en/hooks) in settings files, the [`env`](https://code.claude.com/docs/en/settings-reference#env) block and helper commands such as [`apiKeyHelper`](https://code.claude.com/docs/en/settings-reference#apikeyhelper), and a project skill's [hooks](https://code.claude.com/docs/en/hooks#hooks-in-skills-and-agents) and [`allowed-tools`](https://code.claude.com/docs/en/skills#pre-approve-tools-for-a-skill) | Used | Used |
  | Frontmatter hooks in a project [subagent](https://code.claude.com/docs/en/sub-agents#hooks-in-subagent-frontmatter), a project [`@skills-dir` plugin](https://code.claude.com/docs/en/plugins/loading#plugins-shared-through-a-repository), and [`extraKnownMarketplaces`](https://code.claude.com/docs/en/settings-reference#extraknownmarketplaces) entries from the repository or an `--add-dir` directory | Not used, and no dialog is offered | Not used |

- To keep a repository's settings-file hooks from running under `claude -p`, pass `--setting-sources user`, or set the
  SDK's `settingSources` without project settings, so Claude Code reads neither the project's settings files nor its
  `.mcp.json`.
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)
- Command hooks execute shell commands with your full user permissions. They can modify, delete, or access any files
  your user account can access, so review and test all hook commands before adding them to your configuration.
  [hooks › Disclaimer](https://code.claude.com/docs/en/hooks#disclaimer)

## Subagent frontmatter hooks and trust

- To let a project-level subagent's frontmatter hooks run, accept the workspace trust dialog for the folder that
  contains the agent file. Hooks from user-level subagents in `~/.claude/agents/` and from definitions you pass with
  `--agents` run without this step. If you added a folder with `--add-dir` from outside your trusted workspace's
  repository, trust that folder separately: its `.claude/agents/` hooks don't inherit the workspace's grant.
  [sub-agents › Hooks in subagent frontmatter](https://code.claude.com/docs/en/sub-agents#hooks-in-subagent-frontmatter),
  [hooks › Hooks in skills and agents](https://code.claude.com/docs/en/hooks#hooks-in-skills-and-agents)
- Until you trust the folder, the subagent still runs, but Claude Code skips its frontmatter hooks and logs an error to
  the debug log explaining how to trust the folder. This is stricter than the rule for hooks in settings files:
  trusting a parent folder isn't enough, and a `-p` session doesn't count as trusted.
  [sub-agents › Hooks in subagent frontmatter](https://code.claude.com/docs/en/sub-agents#hooks-in-subagent-frontmatter)

## Session flags and environment variables

- `--bare` skips auto-discovery of your hooks. Claude Code still reads settings files and their permission rules, but a
  hook in `~/.claude/settings.json` won't run. It sets `CLAUDE_CODE_SIMPLE`, and `CLAUDE_CODE_SIMPLE=1` is equivalent
  to passing `--bare`.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode),
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags),
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Hooks still don't run in bare mode when you pass them with `--settings`, or in the `hooks/hooks.json` or `hooks`
  manifest key of a plugin you load with a flag. Agent SDK hook callbacks don't run either.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- `--bare` is the recommended mode for scripted and SDK calls that don't need hooks, and will become the default for
  `-p` in a future release.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- In `--restricted` mode, hooks you pass with flags can still run commands.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
- `--safe-mode` starts with your customizations disabled, hooks included. `CLAUDE_CODE_SAFE_MODE=1` also starts safe
  mode; with `--bg`, pass `--safe-mode` instead.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration),
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- In safe mode, command, HTTP, prompt and agent hooks set in managed settings or in force-enabled plugins stay on, as do
  your organization's mods.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)
- `CLAUDE_CODE_SIMPLE_SYSTEM_PROMPT` chooses between Claude Code's full system prompt and a shorter one with
  abbreviated tool descriptions: `1` uses the shorter prompt on any model, and `0`, `false`, `no` or `off` uses the
  full prompt on any model. Either prompt keeps the full tool set, hooks, MCP servers and CLAUDE.md discovery, so it
  doesn't turn hooks off.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` removes credentials from the environments of the subprocesses Claude Code
  starts, such as Bash commands, hooks and stdio MCP servers, which reduces what a prompt injection attack can read.
  The Claude Code process keeps the credentials for its own API calls. `claude-code-action` sets it automatically when
  `allowed_non_write_users` is configured.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables),
  [env-vars › What the subprocess environment scrub removes](https://code.claude.com/docs/en/env-vars#what-the-subprocess-environment-scrub-removes)
- The scrub recognises a credential by its variable name or by the shape of its value, so use it as one layer alongside
  narrow permission rules rather than as the only control. Leave the scrub unset if a subprocess needs one of the
  removed variables. What it does to example variables:
  [env-vars › What the subprocess environment scrub removes](https://code.claude.com/docs/en/env-vars#what-the-subprocess-environment-scrub-removes)

  | Example variable | What the scrub does |
  | :- | :- |
  | `ANTHROPIC_API_KEY`, `AWS_SECRET_ACCESS_KEY` | Removes it |
  | `NPM_TOKEN`, `DB_PASSWORD` | Removes it, because the name looks like a credential |
  | `DATABASE_URL` that contains a password | Removes it, because the value looks like a credential |
  | `PIP_INDEX_URL` or `NPM_CONFIG_REGISTRY` that contains a password | Keeps the URL and cuts the username and password from it |
  | `CLAUDE_CONFIG_DIR` | Removes it |
  | `GITHUB_TOKEN`, `GH_TOKEN`, `GH_ENTERPRISE_TOKEN`, `GITHUB_ENTERPRISE_TOKEN` | Leaves it in place, so that `gh` and scripts that call the GitHub API keep working |
  | `HTTP_PROXY`, `HTTPS_PROXY` | Leaves it in place, including a [username and password in the URL](https://code.claude.com/docs/en/network-config#basic-authentication). The [sandbox](https://code.claude.com/docs/en/sandbox-setup#network-isolation) can set these variables itself for sandboxed commands |
  | `GIT_CONFIG_COUNT`, `GIT_CONFIG_KEY_<n>`, `GIT_CONFIG_VALUE_<n>` | Leaves it in place, whatever it holds |
  | A secret whose variable name and value don't look like a credential | Leaves it in place |

## The sandbox boundary

- Sandboxing covers the shell commands Claude runs and the programs they start. Programs configured in Claude Code,
  such as command hooks, can run with the same access you have on your computer. To limit tools and commands that run
  outside the sandbox, run Claude Code (local mode) in a container or virtual machine with a network allowlist.
  [sandbox-reference › What runs outside the sandbox](https://code.claude.com/docs/en/sandbox-reference#what-runs-outside-the-sandbox)
- The `permissions.blockWritesOutsideWorkingDirectories` key makes the `Write`, `Edit`, and `NotebookEdit` tools refuse
  paths outside the working directories, apart from some of Claude Code's own files; it doesn't limit the programs
  hooks run.
  [settings-reference › `permissions.blockWritesOutsideWorkingDirectories`](https://code.claude.com/docs/en/settings-reference#permissions-blockwritesoutsideworkingdirectories)
- Running Claude Code through the sandbox runtime constrains the session's tools, hooks and MCP servers as well as shell
  commands.
  [sandbox-environments › Sandbox runtime](https://code.claude.com/docs/en/sandbox-environments#sandbox-runtime)
- Always run `--dangerously-skip-permissions` sessions inside a container, a VM, or the sandbox runtime, so that file
  tools, MCP servers and hooks are also inside the boundary.
  [sandbox-environments › How isolation relates to permission modes](https://code.claude.com/docs/en/sandbox-environments#how-isolation-relates-to-permission-modes)
- Under the sandbox runtime, your write grants include paths Claude Code loads configuration from beyond those the
  runtime blocks on its own, so deny them with `denyWrite`. A sandboxed session that can write them can persist hooks
  that run unsandboxed the next time you launch Claude Code.
  [sandbox-environments › What the runtime blocks on its own](https://code.claude.com/docs/en/sandbox-environments#what-the-runtime-blocks-on-its-own)
- A sandboxed command's writes to some configuration files, including `.claude` settings files and most of `~/.claude`,
  can fail, even inside your working directories. Edit these files yourself, outside Claude Code.
  [sandbox-reference › Configuration files that sandboxed writes can fail on](https://code.claude.com/docs/en/sandbox-reference#protected-paths)

## Reviewing a plugin's hooks

- In a Claude Code session, run `/plugin` and select the plugin: the details pane's **Will install** section lists the
  plugin's commands, agents, skills, hooks, and MCP and LSP servers. It shows that a hook exists but not what it runs.
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)
- To see what each hook runs, read `hooks/hooks.json` in the plugin's directory: it holds the command each hook runs.
  Find the directory through **Open homepage** or **View on GitHub** in the details pane, or in the marketplace
  repository that `claude plugin marketplace list` shows.
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)
- Clone the repository that holds the plugin's directory, then run
  `claude --plugin-dir <plugin directory> plugin details <plugin name>` in your shell. It reads the plugin's files
  without starting a session and prints a `Component inventory` listing, among other components, the hooks with each
  hook's event. After you install a plugin, `claude plugin details <plugin name>` prints the same inventory for the
  installed copy.
  [plugins/security › Review a plugin before you install](https://code.claude.com/docs/en/plugins/security#review-a-plugin-before-you-install)

## Not stated by the documentation

- Whether `disableAllHooks` also stops frontmatter hooks in skills and subagents: the documentation says it disables
  "project and local hooks, and in most cases user and plugin hooks" when set outside managed settings, and "every
  configured hook" in managed settings.
  [settings-reference › `disableAllHooks`](https://code.claude.com/docs/en/settings-reference#disableallhooks)
- Whether `--bare` or `CLAUDE_CODE_SIMPLE` skips hooks from managed settings: the documentation says only that they skip
  auto-discovery of hooks and that hooks passed with `--settings` or in a plugin loaded with a flag don't run, and
  states that `--safe-mode` still applies managed hooks.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- Whether `allowManagedHooksOnly` blocks hooks supplied by `--settings`, `--plugin-dir` or definitions passed with
  `--agents`: the documentation names user, project and local hooks, other installed plugins, and hooks declared in
  agent frontmatter.
  [settings-reference › What runs under `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly)
