# Sandbox

Configuring the sandbox: what it restricts, how to turn it on, and the filesystem, network and organisation settings.

## Contents

- What the sandbox covers
- What runs outside the sandbox
- Turning it on
- Linux and WSL2 setup
- Sandbox modes
- The unsandboxed retry and strict sandbox mode
- Permission rules and permission modes
- Filesystem settings
- Sandbox path prefixes
- Protected paths
- Disabling filesystem isolation
- Excluded commands
- Network settings
- Proxies
- Enforcing the sandbox for an organisation
- Repository settings that a policy ignores
- Settings for special environments
- Not stated by the documentation

## What the sandbox covers

- Bash sandboxing runs Claude's shell commands in a sandbox, a set of limits that your operating system puts on a
  running program. Sandboxing is off until you turn it on.
  [sandboxing › Bash sandboxing overview](https://code.claude.com/docs/en/sandboxing#page-title)
- Sandboxing covers commands from three tools: Bash, PowerShell (if you turn on the PowerShell tool), and Monitor, which
  runs a command in the background and streams its output to Claude. Programs that Bash, PowerShell, or Monitor commands
  start run in the sandbox too.
  [sandboxing › Commands that Bash sandboxing covers](https://code.claude.com/docs/en/sandboxing#commands-that-bash-sandboxing-covers)
- Bash sandboxing runs on macOS, Linux, and WSL2. On Windows, run Claude Code in WSL2 to use it.
  [sandboxing › Bash sandboxing overview](https://code.claude.com/docs/en/sandboxing#page-title)
- Sandboxing works on every provider.
  [feature-availability › Features available on every provider](https://code.claude.com/docs/en/feature-availability#features-available-on-every-provider)
- Bash sandboxing isn't a security boundary. Anyone who can choose the commands Claude runs, for example through a
  malicious repository, can get around it; one way is to have Claude rerun a command outside the sandbox. To limit what
  Claude Code itself can reach, run it in a container or virtual machine.
  [sandboxing › Bash sandboxing overview](https://code.claude.com/docs/en/sandboxing#page-title)
- This table shows what a sandboxed command can reach before you change any sandbox settings. A host is a website or
  server, named by its domain, such as `example.com`. For hosts outside your allowed list, your permission mode decides
  whether you're asked, the command connects, or it's blocked.
  [sandbox-reference › Default access for sandboxed commands](https://code.claude.com/docs/en/sandbox-reference#filesystem-isolation)

  | What the command touches | What it can reach by default |
  | :- | :- |
  | Writing files | Your [working directories](https://code.claude.com/docs/en/permissions#working-directories), a temporary folder at `$TMPDIR`, and [some other folders](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem) |
  | Reading files | Most files you can read on the computer running Claude Code, including credential files such as `~/.npmrc` and `~/.kube/config`. Some [common credential locations are hidden](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default) |
  | Environment variables | Claude Code's environment, including secrets such as `GITHUB_TOKEN` if you exported them |
  | Network | Hosts on your [allowed list](https://code.claude.com/docs/en/sandbox-setup#network-isolation), which starts empty |

## What runs outside the sandbox

- Claude's file and web tools, such as Read, Edit, Write, WebFetch, and WebSearch, run outside the sandbox and follow
  your permission rules. Apps that Claude controls through computer use run unsandboxed too, and so do the git commands
  Claude Code runs for features such as worktrees.
  [sandbox-reference › What runs outside the sandbox](https://code.claude.com/docs/en/sandbox-reference#what-runs-outside-the-sandbox)
- Programs configured in Claude Code can run with the same access you have on your computer, for example local MCP
  servers, plugin LSP servers and monitors, mods, and your status line command and `apiKeyHelper` script.
  [sandbox-reference › What runs outside the sandbox](https://code.claude.com/docs/en/sandbox-reference#what-runs-outside-the-sandbox)
- Shell commands can run unsandboxed too, for example commands you exclude, commands Claude retries outside the sandbox,
  commands you type after `!` at the Claude Code prompt, and commands Claude runs when sandboxing fails to start.
  [sandbox-reference › What runs outside the sandbox](https://code.claude.com/docs/en/sandbox-reference#what-runs-outside-the-sandbox)
- To limit tools and commands that run outside the sandbox, run Claude Code (local mode) in a container or virtual
  machine with a network allowlist.
  [sandbox-reference › What runs outside the sandbox](https://code.claude.com/docs/en/sandbox-reference#what-runs-outside-the-sandbox)
- In Code Mode, your sandbox settings apply to the shell commands that code runs. The JavaScript itself and its file,
  web, and MCP tool calls run outside the sandbox.
  [code-mode › Limit shell commands with the sandbox](https://code.claude.com/docs/en/code-mode#limit-shell-commands-with-the-sandbox)
- A sandboxed command can write to parts of your repository's `.git` folder. If it plants malicious files there, git may
  write files or run programs outside the sandbox the next time you, Claude Code, or CI runs git.
  [sandbox-reference › Git data written inside the sandbox](https://code.claude.com/docs/en/sandbox-reference#git-data)
- To lower this risk, use auto mode with the regular permissions sandbox mode, or block writes to the `.git` folder with
  `filesystem.denyWrite`. In a linked worktree, block the main repository's `.git` folder. If you block writes, git
  commands that write, such as `git commit`, fail inside the sandbox.
  [sandbox-reference › Git data written inside the sandbox](https://code.claude.com/docs/en/sandbox-reference#git-data)

## Turning it on

- `sandbox` is an object in any settings file with the keys `enabled`, `failIfUnavailable`, `autoAllowBashIfSandboxed`,
  `excludedCommands`, `allowUnsandboxedCommands`, `enableWeakerNestedSandbox`, `enableWeakerNetworkIsolation`,
  `allowAppleEvents`, `allowNestedUserNamespaces`, `bwrapPath`, `socatPath`, `ignoreViolations`, and `ripgrep`, plus the
  `filesystem`, `network`, and `credentials` objects. It is unset by default, so Claude Code runs commands without a
  sandbox. [settings-reference › `sandbox`](https://code.claude.com/docs/en/settings-reference#sandbox)
- If you set the `enabled` or `failIfUnavailable` key in managed settings, the managed value applies. Claude Code merges
  array keys across the settings scopes the session loads, so a developer can append entries.
  [settings-reference › `sandbox`](https://code.claude.com/docs/en/settings-reference#sandbox)
- `sandbox.enabled` is a Boolean, `false` by default, that turns sandboxing on for Bash commands. It can be set in any
  file, with limits on project and local settings. Set it in `~/.claude/settings.json` to sandbox every project; when
  you pick a mode in the `/sandbox` panel, Claude Code writes the key to `.claude/settings.local.json` for the current
  project. [settings-reference › `sandbox.enabled`](https://code.claude.com/docs/en/settings-reference#sandbox-enabled)

  ```json
  {
    "sandbox": {
      "enabled": true
    }
  }
  ```

- To turn sandboxing on, choose one of two sandbox modes, then turn sandboxing on for one project or across projects. If
  you use auto mode, restart Claude Code after turning sandboxing on. After the restart, Claude can list the websites
  and servers a command needs.
  [sandbox-setup › Turn on Bash sandboxing](https://code.claude.com/docs/en/sandbox-setup#get-started)
- The `/sandbox` command turns sandboxing on for one project. A project is the folder you started Claude Code in, or the
  git repository that contains that folder. On the **Mode** tab of the panel, pick a sandbox mode; the check mark shows
  the sandbox mode in use. Claude Code saves the mode you pick in the project's `.claude/settings.local.json` file and
  prints a line such as `✓ Sandbox enabled with regular bash permissions`.
  [sandbox-setup › Turn on sandboxing for one project with `/sandbox`](https://code.claude.com/docs/en/sandbox-setup#turn-on-for-one-project)
- To turn sandboxing on across projects, add `sandbox.enabled` set to `true` to `~/.claude/settings.json`. To use
  auto-allow, set both `sandbox.enabled` and `sandbox.autoAllowBashIfSandboxed` to `true`.
  [sandbox-setup › Turn on sandboxing across projects](https://code.claude.com/docs/en/sandbox-setup#turn-on-across-projects)
- The file decides whether a sandbox setting applies across your projects or to one. `~/.claude/settings.json` applies
  across projects. `.claude/settings.local.json` applies to one project, and Claude Code can ignore entries in this
  file, such as when managed settings set `allowManagedDomainsOnly` to `true` or `allowUnsandboxedCommands` to `false`.
  Background sessions read settings from the folder they run in.
  [sandbox-reference › Settings files for sandbox settings](https://code.claude.com/docs/en/sandbox-reference#settings-files-for-sandbox-settings)
- By default, Claude's commands run outside the sandbox when sandboxing is unavailable, such as when bubblewrap isn't
  installed. Type `/status` to see a **Sandbox not running** line with the reason.
  [sandbox-setup › Require a working sandbox](https://code.claude.com/docs/en/sandbox-setup#require-a-working-sandbox)
- `sandbox.failIfUnavailable` is a Boolean, `false` by default, that can be set in any file, with limits on project and
  local settings. With `true`, Claude Code exits with an error at startup when `sandbox.enabled` is `true` but the
  sandbox can't start because the platform doesn't support it or the dependency check fails; on a platform the sandbox
  doesn't support, Claude Code doesn't start with this key on. A session in an Anthropic-hosted environment can start
  anyway, with sandboxing dependencies missing, and doesn't enforce your `sandbox` rules. Managed deployments that
  require sandboxing can use this setting.
  [settings-reference › `sandbox.failIfUnavailable`](https://code.claude.com/docs/en/settings-reference#sandbox-failifunavailable),
  [sandbox-admin-config › Plan for tools and commands that run unsandboxed](https://code.claude.com/docs/en/sandbox-admin-config#plan-for-what-runs-outside-the-sandbox)
- With `failIfUnavailable` set to `false`, Claude Code can run commands unsandboxed when the sandbox can't start. On
  native Windows in strict sandbox mode, it refuses PowerShell commands other than some excluded ones.
  [settings-reference › `sandbox.failIfUnavailable`](https://code.claude.com/docs/en/settings-reference#sandbox-failifunavailable)
- To check that sandboxing works, run this check in the Manual permission mode; other permission modes can approve
  Claude's request to rerun a command outside the sandbox, and the rerun can then succeed. Start Claude Code in a
  project where sandboxing is on, in a project folder other than your home folder, which the first test command writes
  to. Ask Claude to run these two commands, and approve each one if asked:
  [sandbox-setup › Check that sandboxing works](https://code.claude.com/docs/en/sandbox-setup#confirm-commands-run-inside-the-sandbox)

  ```bash
  touch ~/sandbox-probe
  curl --noproxy '*' https://example.com
  ```

- If Claude asks to rerun either command unsandboxed, choose the **No** option. The first command fails with
  `Read-only file system` on Linux and WSL2, or `Operation not permitted` on macOS. The second fails with
  `Could not resolve host`. If the file `~/sandbox-probe` appears, delete it, then type `/sandbox` to check that
  sandboxing is on and the programs it needs are installed.
  [sandbox-setup › Check that sandboxing works](https://code.claude.com/docs/en/sandbox-setup#confirm-commands-run-inside-the-sandbox)
- To turn sandboxing off for the project you're in, run `/sandbox` and select the **No sandbox** option on the **Mode**
  tab. The option can be missing when your administrator turned on the `allowManagedDomainsOnly` setting and you turned
  sandboxing on in your user settings file, `~/.claude/settings.json`. To bring the option back, remove the
  `sandbox.enabled` key from your user settings file; sandboxing then also turns off in other projects that rely on that
  file. [sandbox-setup › Turn off sandboxing](https://code.claude.com/docs/en/sandbox-setup#turn-off-sandboxing)

## Linux and WSL2 setup

- Bash sandboxing runs on macOS with nothing to install. On Linux and WSL2, install bubblewrap and socat, two programs
  the Linux sandbox uses: on Debian or Ubuntu, run `sudo apt-get install bubblewrap socat`, then restart Claude Code. On
  Ubuntu, AppArmor can stop bubblewrap from starting. On Windows, run Claude Code in WSL2 to use Bash sandboxing, and
  install what Linux and WSL2 need.
  [sandbox-setup › Prerequisites](https://code.claude.com/docs/en/sandbox-setup#set-up-linux-and-wsl2)
- When a program that the sandbox needs is missing, the `/sandbox` panel shows only the **Dependencies** tab. The tab
  lists each program and marks the missing ones. Install them, then restart Claude Code. If the tab reports Ubuntu's
  AppArmor restriction, fix the restriction.
  [sandbox-setup › If `/sandbox` shows only the Dependencies tab](https://code.claude.com/docs/en/sandbox-setup#dependencies-tab)
- `sandbox.bwrapPath` points the sandbox at a bubblewrap binary installed outside `PATH`, such as a vendored copy on an
  air-gapped host. Claude Code uses the path both for the startup dependency check and when it wraps each sandboxed
  command. It is a string holding an absolute path (Claude Code drops a relative path and falls back to `PATH` lookup),
  unset by default so Claude Code finds `bwrap` on `PATH`, and read only from managed settings. Linux and WSL2 only.
  [settings-reference › `sandbox.bwrapPath`](https://code.claude.com/docs/en/settings-reference#sandbox-bwrappath)
- `sandbox.socatPath` points the sandbox network proxy at a `socat` binary installed outside `PATH`. It is a string
  holding an absolute path (Claude Code drops a relative path and falls back to `PATH` lookup), unset by default so
  Claude Code finds `socat` on `PATH`, and read only from managed settings. Linux and WSL2 only.
  [settings-reference › `sandbox.socatPath`](https://code.claude.com/docs/en/settings-reference#sandbox-socatpath)

  In `managed-settings.json`:

  ```json
  {
    "sandbox": {
      "enabled": true,
      "bwrapPath": "/opt/admin/bwrap",
      "socatPath": "/opt/admin/socat"
    }
  }
  ```

## Sandbox modes

- A sandbox mode sets how often Claude Code asks you to approve sandboxed commands. Both sandbox modes apply the same
  limits. This table shows what each sandbox mode does and when to pick it:
  [sandbox-setup › Choose a sandbox mode](https://code.claude.com/docs/en/sandbox-setup#sandbox-modes)

  | Mode (label in `/sandbox`) | What happens | Pick it when |
  | - | - | - |
  | **Sandbox commands, with regular permissions** | Claude Code asks for approval as your permission rules and permission mode say. | You want to keep reviewing commands. |
  | **Sandbox commands, with auto-allow** | Claude Code approves most sandboxed Bash commands for you, so you see fewer prompts. | You want fewer prompts. |

- Regular permissions is the default. With auto-allow, some commands can still prompt, such as ones that match an ask
  rule like `Bash(git push *)`.
  [sandbox-setup › Choose a sandbox mode](https://code.claude.com/docs/en/sandbox-setup#sandbox-modes)
- Auto-allow is a sandbox mode; auto mode is a permission mode in which a classifier reviews Claude's actions.
  Auto-allow doesn't approve commands in auto mode.
  [sandbox-setup › Choose a sandbox mode](https://code.claude.com/docs/en/sandbox-setup#sandbox-modes)
- With auto-allow, Bash commands can change or delete files with no prompt, in folders that sandboxed commands can write
  to. A script a command writes there can later run outside the sandbox: for example, Claude can ask to rerun it
  unsandboxed, or you might run it yourself.
  [sandbox-setup › Choose a sandbox mode](https://code.claude.com/docs/en/sandbox-setup#sandbox-modes)
- `sandbox.autoAllowBashIfSandboxed` is a Boolean, `false` by default, that can be set in any file. With `true`, Claude
  Code runs most sandboxed Bash commands without a permission prompt, and `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` turns
  auto-allow off. With `false`, sandboxed commands go through the regular permission flow, so your allow rules and
  permission mode decide; the `/sandbox` **Mode** tab calls this regular permissions mode. Commands that can't run in
  the sandbox still go through the regular permission flow.
  [settings-reference › `sandbox.autoAllowBashIfSandboxed`](https://code.claude.com/docs/en/settings-reference#sandbox-autoallowbashifsandboxed)

  ```json
  {
    "sandbox": {
      "enabled": true,
      "autoAllowBashIfSandboxed": true
    }
  }
  ```

- To set `autoAllowBashIfSandboxed` to `true` in managed settings, add it to the `sandbox` block of your highest-ranked
  managed source.
  [settings-reference › `sandbox.autoAllowBashIfSandboxed`](https://code.claude.com/docs/en/settings-reference#sandbox-autoallowbashifsandboxed)
- If `permissions.blockReadsOutsideWorkingDirectories` is also on, the `autoAllowBashIfSandboxed` setting can change
  [whether you or the auto mode classifier reviews](https://code.claude.com/docs/en/permission-modes#actions-no-mode-auto-approves)
  a command that reads outside your working directories.
  [settings-reference › `sandbox.autoAllowBashIfSandboxed`](https://code.claude.com/docs/en/settings-reference#sandbox-autoallowbashifsandboxed)
- With auto-allow on, Claude Code can still ask about or block sandboxed commands, for example:
  [sandbox-reference › Commands auto-allow can still ask about](https://code.claude.com/docs/en/sandbox-reference#commands-auto-allow-can-still-ask-about)
  - Commands that match a Bash deny rule, or an ask rule such as `Bash(git push *)`
  - Some commands that name a path under a `Read` or `Edit` deny rule, even one in the `allowRead` list
  - A top-level `rm` or `rmdir` command on a recognized critical path
  - PowerShell commands and some Monitor commands
  - Commands in plan mode or auto mode
  - Commands that set a variable first, such as `FOO=bar npm test`

## The unsandboxed retry and strict sandbox mode

- By default, Claude can ask to retry a command outside the sandbox, such as after the command fails. In the Manual
  permission mode, you see a prompt; in a terminal, its title includes the word **unsandboxed**. A matching allow rule,
  auto mode's classifier, or `bypassPermissions` mode can approve the request with no prompt. The table under Permission
  rules and permission modes gives each mode.
  [sandbox-setup › Turn off unsandboxed retries](https://code.claude.com/docs/en/sandbox-setup#turn-off-the-retry-with-strict-sandbox-mode)
- To be prompted on Bash retries in auto mode and `bypassPermissions` mode, add an ask rule for
  `Bash(dangerouslyDisableSandbox:true)`.
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands)
- `sandbox.allowUnsandboxedCommands` is a Boolean, `true` by default, that can be set in any file. With `true`, Claude
  can retry a command outside the sandbox with the `dangerouslyDisableSandbox` parameter, such as after the sandbox
  blocks it. With `false`, Claude Code ignores the `dangerouslyDisableSandbox` parameter when the value in effect comes
  from user settings, `--settings`, or managed settings; by default, the same applies when the value in effect comes
  from a project or local file. While the sandbox is running, commands that Claude runs are then sandboxed unless they
  match an `excludedCommands` entry.
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands)

  This turns on strict sandbox mode in managed settings:

  ```json
  {
    "sandbox": {
      "enabled": true,
      "allowUnsandboxedCommands": false
    }
  }
  ```

- To turn off these retries from `/sandbox`, select **Strict sandbox mode** on the **Overrides** tab. Commands you
  exclude can still run outside the sandbox.
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands),
  [sandbox-setup › Turn off unsandboxed retries](https://code.claude.com/docs/en/sandbox-setup#turn-off-the-retry-with-strict-sandbox-mode)
- If you set `allowUnsandboxedCommands` to `false` in user settings, `--settings`, or managed settings, it overrides a
  project's `true`. With `false` in managed settings or `--settings`, Claude Code can also ignore some repository
  settings, as Repository settings that a policy ignores lists.
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands)
- Commands you type at the `!` shell-mode prompt run outside the sandbox in most sessions, whether
  `allowUnsandboxedCommands` is `true` or `false`.
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands)
- In Code Mode, to keep commands in the sandbox when code requests to run them unsandboxed, turn on strict sandbox mode.
  In auto mode, the classifier reviews the code that makes the request, and the command has no separate review.
  [code-mode › Limit shell commands with the sandbox](https://code.claude.com/docs/en/code-mode#limit-shell-commands-with-the-sandbox)

## Permission rules and permission modes

- A shell command that Claude wants to run goes through permissions first, then sandboxing. Permissions decide whether
  the command runs: Claude Code checks your permission rules and your permission mode. Sandboxing limits the command
  while it runs: by default, the operating system allows or blocks the command's file writes, a blocked write fails with
  an error, and Claude Code also checks the websites and servers the command connects to.
  [sandboxing › How permissions and sandboxing work together](https://code.claude.com/docs/en/sandboxing#how-sandboxing-relates-to-permissions-and-permission-modes)
- For example, with Claude Code started in `~/my-app`, an approved `touch ~/notes.txt` fails with
  `Read-only file system` on Linux and WSL2, or `Operation not permitted` on macOS, because your home folder is outside
  the folders that sandboxed commands can write to. In auto mode, the sandbox blocks the same write, and Claude can then
  rerun the command outside the sandbox without asking you.
  [sandboxing › How permissions and sandboxing work together](https://code.claude.com/docs/en/sandboxing#how-sandboxing-relates-to-permissions-and-permission-modes)
- Claude Code can apply these permission rules from your settings files to sandboxed commands:
  [sandbox-reference › Permission rules that change sandbox access](https://code.claude.com/docs/en/sandbox-reference#permission-rules)
  - **Domains**: `WebFetch(domain:host)` allow and deny rules. The **Yes, and don't ask again** option on a network
    prompt adds one of these allow rules.
  - **Write paths**: `Edit(path)` allow and deny rules
  - **Read paths**: `Read(path)` deny rules
- For domains in these rules, use an exact host or `*.example.com`, because sandboxing ignores domain wildcards such as
  `example.*`. For wildcards in paths, check the wildcard table under Sandbox path prefixes.
  [sandbox-reference › Permission rules that change sandbox access](https://code.claude.com/docs/en/sandbox-reference#permission-rules)
- While sandboxing is on, your permission mode still decides when a command tries to connect to a host you haven't
  allowed, and when Claude asks to run a command unsandboxed, such as after a failure. A denied domain, the
  `strictAllowlist` setting, or the managed `allowManagedDomainsOnly` setting can refuse a host before your permission
  mode sees it. This table shows what each permission mode does with both requests, in both sandbox modes and even with
  an empty list of allowed domains:
  [sandbox-reference › New hosts and unsandboxed commands by permission mode](https://code.claude.com/docs/en/sandbox-reference#hosts-outside-your-allowed-domains)

  | Permission mode | Host you haven't allowed | Unsandboxed command needing approval |
  | :- | :- | :- |
  | Manual, `acceptEdits` | You're asked | You're asked |
  | `auto` | Claude can name the host in the command's `allowed_domains` parameter for the [classifier](https://code.claude.com/docs/en/permission-modes#how-the-classifier-evaluates-actions) to review with the command. Hosts Claude didn't name can be blocked | The classifier decides, apart from [actions no mode auto-approves](https://code.claude.com/docs/en/permission-modes#actions-no-mode-auto-approves) |
  | `plan` | The command can connect if `bypassPermissions` mode is available. Otherwise, you're asked | See [how plan mode handles commands](https://code.claude.com/docs/en/permission-modes#analyze-before-you-edit-with-plan-mode) |
  | `dontAsk` | Blocked | Denied |
  | `bypassPermissions` | The command connects with no prompt | The command can run with no prompt, apart from [actions no mode auto-approves](https://code.claude.com/docs/en/permission-modes#actions-no-mode-auto-approves) |

- Some unsandboxed commands can skip approval, for example:
  [sandbox-reference › New hosts and unsandboxed commands by permission mode](https://code.claude.com/docs/en/sandbox-reference#hosts-outside-your-allowed-domains)
  - Unsandboxed retries and excluded commands that match an allow rule such as `Bash(curl *)`
  - Read-only excluded commands
  - Excluded filesystem commands, such as `mkdir` and `touch`, in `acceptEdits` mode

## Filesystem settings

- `sandbox.filesystem` controls which paths sandboxed commands can read and write. Any file can set it. It is an object
  with the `allowWrite`, `denyWrite`, `denyRead`, `allowRead`, and `ask` arrays, plus the `allowManagedReadPathsOnly`
  and `disabled` Booleans, and it is unset by default so the default read and write limits apply.
  [settings-reference › `sandbox.filesystem`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem)

  ```json
  {
    "sandbox": {
      "filesystem": {
        "allowWrite": ["/tmp/build", "~/.kube"],
        "denyRead": ["~/.pgpass"]
      }
    }
  }
  ```

- By default, sandboxed commands can write to paths such as these: the working directory and the per-user temp
  directory; directories you add with `--add-dir`, `/add-dir`, or `permissions.additionalDirectories`; and `/tmp/claude`
  and `~/.npm/_logs`.
  [settings-reference › `sandbox.filesystem`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem)
- On macOS and Linux, sandboxed Bash subprocesses receive a short fallback `$TMPDIR` under the system default when the
  `CLAUDE_CODE_TMPDIR` override is a long path, since some tools fail when temp paths get too long.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Claude Code enforces these lists at the OS sandbox boundary, so they apply to every subprocess a sandboxed command
  starts, such as `kubectl`, `terraform`, or `npm`.
  [settings-reference › `sandbox.filesystem`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem)
- Claude Code merges these lists across the settings files the session loads, apart from locked and excluded sources:
  [settings-reference › `sandbox.filesystem`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem)
  - **Managed-only locks**: the `allowManagedReadPathsOnly` setting limits `allowRead` to entries from managed settings,
    and `allowManagedDomainsOnly` does the same for allowed domains
  - **Repository entries**: if you set `allowManagedDomainsOnly` to `true`, or set `allowUnsandboxedCommands` to `false`
    in managed settings or `--settings`, Claude Code can ignore some entries in a repository's settings files
  - **Excluded sources**: if you exclude a source with `--setting-sources` or the Agent SDK's `settingSources` option,
    its `filesystem` entries, `Edit` rules, and `Read` deny rules don't apply to the sandbox
- When you edit a list during a session, Claude Code applies the change to the running session.
  [settings-reference › `sandbox.filesystem`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem)
- `sandbox.filesystem.allowWrite` adds paths where sandboxed commands can write, beyond the working directory, the
  per-user temp directory, and the directories you've added with `--add-dir`, `/add-dir`, or
  `permissions.additionalDirectories`. Use it when a subprocess such as `kubectl` or a build tool needs to write outside
  the project. It is an array of path strings that can be set in any file, with limits on project and local settings,
  and is unset by default, so sandboxed commands have the default write access.
  [settings-reference › `sandbox.filesystem.allowWrite`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowwrite)
- For `allowWrite`, avoid directories on `$PATH`, system configuration, and shell startup files, because code written
  there can run outside the sandbox later.
  [settings-reference › `sandbox.filesystem.allowWrite`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowwrite)
- A program that keeps a cache or build output outside the folder you started Claude Code in can fail when it first
  writes there. On Linux and WSL2, an `allowWrite` entry for a path that doesn't exist yet has no effect: create each
  folder before you add it, or writes there fail with `Read-only file system`.
  [sandbox-setup › Allow writes to another folder](https://code.claude.com/docs/en/sandbox-setup#allow-writes-to-another-folder),
  [settings-reference › `sandbox.filesystem.allowWrite`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowwrite)
- Claude Code merges `allowWrite` entries and the paths from your `Edit(...)` allow permission rules across the settings
  scopes the session loads, excluding the ones from repository settings while the
  `permissions.blockReadsOutsideWorkingDirectories` setting is on. If managed settings or `--settings` include certain
  keys, which Repository settings that a policy ignores names, or a read deny, such as a `denyRead` entry, Claude Code
  can also exclude a repository's entries. To change a file at a protected path, edit it yourself.
  [settings-reference › `sandbox.filesystem.allowWrite`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowwrite)
- `sandbox.filesystem.denyWrite` blocks sandboxed commands from writing to specific paths, including paths inside a
  directory that is otherwise writable. It is an array of path strings, unset by default, and can be set in any file.
  Claude Code merges entries across every settings scope the session loads.
  [settings-reference › `sandbox.filesystem.denyWrite`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-denywrite)

  ```json
  {
    "sandbox": {
      "filesystem": {
        "denyWrite": ["/etc", "/usr/local/bin"]
      }
    }
  }
  ```

- `sandbox.filesystem.denyRead` blocks sandboxed commands from reading specific paths, such as credential files that the
  default read policy would otherwise expose. It is an array of path strings that can be set in any file; unset by
  default, so sandboxed commands keep the default read access, which excludes common credential locations. To protect a
  credential file and keep it usable through the sandbox proxy, use `sandbox.credentials` instead. Claude Code merges
  entries across every settings scope the session loads.
  [settings-reference › `sandbox.filesystem.denyRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-denyread)
- On Linux and WSL2, your working directory and the paths you grant write access to stay readable if they're at or
  inside a path that `denyRead` lists.
  [settings-reference › `sandbox.filesystem.denyRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-denyread)
- `sandbox.filesystem.allowRead` re-opens reading for specific paths inside a region that `denyRead` blocks or that's
  hidden by default. It is an array of path strings, unset by default, that can be set in any file with limits on
  project and local settings. An exact or wildcard `denyRead` entry stays blocked inside a broader `allowRead`
  directory. When a wildcard `denyRead` entry such as `~/**/.env` matches a directory, Claude Code blocks reads of its
  contents as well.
  [settings-reference › `sandbox.filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread)
- In project or local settings, Claude Code ignores an `allowRead` entry for a credential location that's hidden by
  default or for a path inside one.
  [settings-reference › `sandbox.filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread)
- Claude Code resolves a `.` entry to the project root in project settings and to `~/.claude` in user settings. It
  merges `allowRead` entries across the settings files the session loads unless `allowManagedReadPathsOnly` is set, and
  excludes entries from repository settings while the `permissions.blockReadsOutsideWorkingDirectories` setting is on.
  [settings-reference › `sandbox.filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread)
- Claude Code can also exclude a repository's `allowRead` entries in these cases:
  [settings-reference › `sandbox.filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread)
  - Managed settings or `--settings` include certain keys, which Repository settings that a policy ignores names, or a
    read deny, such as a `denyRead` entry.
  - An `ask` entry in your user settings blocks reads. Claude Code then excludes some entries, such as those at or
    inside the blocked path.
- In project settings, this example limits what sandboxed commands can read in your home directory and keeps the project
  readable:
  [settings-reference › `sandbox.filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread)

  ```json
  {
    "sandbox": {
      "filesystem": {
        "denyRead": ["~/"],
        "allowRead": ["."]
      }
    }
  }
  ```

- `sandbox.filesystem.ask` lists paths that you want to approve before sandboxed commands use them. If a blocked
  command's error names the path, you see a permission prompt after Claude finishes responding. It can be set in any
  file and is unset by default. It is an array of path strings, or objects with a `path` field and these optional
  fields:
  [settings-reference › `sandbox.filesystem.ask`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-ask)
  - `access`: `"write"` to block only writes
  - `reason`: text to show in the permission prompt, ignored in project and local settings
  - `yesLasts`: `"session"` to remove the choice to save your approval for later sessions

  This example for your user settings blocks access to `~/Notes` and write access to `~/Reports` until you allow each
  path:

  ```json
  {
    "sandbox": {
      "filesystem": {
        "ask": [
          "~/Notes",
          { "path": "~/Reports", "access": "write", "yesLasts": "session" }
        ]
      }
    }
  }
  ```

- Your approval of an `ask` path lasts for the current session. If the permission prompt offers **always**, choose it to
  save an allow rule that you can delete in `/permissions`. What your approval allows depends on where the entry is:
  [settings-reference › `sandbox.filesystem.ask`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-ask)
  - **User settings, managed settings, or `--settings`**: reads, plus writes as with `allowWrite`
  - **Project or local settings**: the access that commands would have without the entry
- Access to a path that `ask` lists doesn't depend on your approval in these cases:
  [settings-reference › `sandbox.filesystem.ask`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-ask)
  - **Not blocked**: cases include Claude's file tools, commands outside the sandbox, and reads that an applied
    `allowRead` entry at or inside the path allows
  - **Readable on Linux and WSL2**: the session's starting folder or an added working directory, if it's at or inside
    the path
  - **Still blocked after you approve**: access that `denyRead` and `denyWrite` entries or `Read` and `Edit` deny rules
    block
  - **Blocked with no permission prompt**: cases include `claude -p` runs and entries from the Enterprise Admin Console
    or parent settings
- Sandboxed commands can read files in your home folder by default. To limit those reads, set
  `permissions.blockReadsOutsideWorkingDirectories` to `true`. The key limits what sandboxed commands can read in your
  home folder and in common mount points, such as `/mnt`; they can still read your working directories and some files
  that Git and Claude Code need. Claude's file tools, such as Read and Grep, also refuse most reads outside your working
  directories.
  [sandbox-reference › Block reads outside your working directories](https://code.claude.com/docs/en/sandbox-reference#block-reads-outside-your-working-directories)
- When `permissions.blockReadsOutsideWorkingDirectories` is on and sandboxing is on, the block also covers sandboxed
  commands. Claude Code denies them read access to your home directory and to the other roots that hold user files:
  `/Users`, `/home`, `/root`, `/Volumes`, `/mnt`, `/media`, `/run/media`, and `/srv`. It then re-opens the working
  directories, worktrees Claude Code creates in the session, the session temp directory, and the parts of `~/.claude`
  that commands need, such as skills and plugins. While the block is in force, `allowRead` and `allowWrite` entries from
  repository settings don't count.
  [settings-reference › Sandboxed commands under the block](https://code.claude.com/docs/en/settings-reference#sandboxed-commands-under-the-block)
- When the session's working directory is a linked git worktree, including one Claude Code entered mid-session, the
  repository's common `.git` directory stays readable and writable to sandboxed commands, so git keeps working there.
  [settings-reference › Sandboxed commands under the block](https://code.claude.com/docs/en/settings-reference#sandboxed-commands-under-the-block)
- The block doesn't reach sandboxed commands, while Claude's file tools keep enforcing it, when filesystem isolation is
  off through `sandbox.filesystem.disabled`, when `allowManagedReadPathsOnly` is set, or when the path of the directory
  you started Claude Code in contains a glob character such as `*`, `?`, or `[`.
  [settings-reference › Sandboxed commands under the block](https://code.claude.com/docs/en/settings-reference#sandboxed-commands-under-the-block)
- Under the block, Claude Code re-opens your global git configuration files to sandboxed commands so `git` keeps your
  identity and settings: `~/.gitconfig`; the `config`, `ignore`, and `attributes` files under `$XDG_CONFIG_HOME/git`,
  which defaults to `~/.config/git`; and files your global git configuration names through `[include]`, `[includeIf]`,
  `core.excludesFile`, or `core.attributesFile`.
  [settings-reference › Sandboxed commands under the block](https://code.claude.com/docs/en/settings-reference#sandboxed-commands-under-the-block)
- Claude Code judges each re-opened file separately. When a file lies where a sandboxed command can write, directly or
  through a symlink, Claude Code doesn't re-open the files it names. On Linux and WSL2, a configuration file that is a
  symlink can stay unreadable at its own path, and `git` then runs without it. `~/.git-credentials` and
  `$XDG_CONFIG_HOME/git/credentials` stay blocked.
  [settings-reference › Sandboxed commands under the block](https://code.claude.com/docs/en/settings-reference#sandboxed-commands-under-the-block)
- If a re-opened file holds a secret, such as an `http.extraHeader` token, add its path to
  `sandbox.filesystem.denyRead`. A `denyRead` entry that covers a file always takes precedence over this re-open.
  [settings-reference › Sandboxed commands under the block](https://code.claude.com/docs/en/settings-reference#sandboxed-commands-under-the-block)
- `sandbox.filesystem.allowManagedReadPathsOnly` is a Boolean, `false` by default, read from managed settings only. With
  `true`, Claude Code honors only the `allowRead` entries from managed settings; with `false`, `allowRead` entries from
  other settings files can merge in. Claude Code still merges `denyRead` entries from every settings scope the session
  loads.
  [settings-reference › `sandbox.filesystem.allowManagedReadPathsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowmanagedreadpathsonly)

  ```json
  {
    "sandbox": {
      "filesystem": {
        "denyRead": ["~/"],
        "allowRead": ["~/work"],
        "allowManagedReadPathsOnly": true
      }
    }
  }
  ```

- If your organization sets Claude Desktop's `allowedWorkspaceFolders` policy, Desktop turns
  `allowManagedReadPathsOnly` on in the settings it passes to Claude Code.
  [settings-reference › `sandbox.filesystem.allowManagedReadPathsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowmanagedreadpathsonly)
- `sandbox.ignoreViolations` silences sandbox violation reports for paths you expect a command to probe and be refused,
  such as a tool that checks `/etc/hosts` on startup, so those denials don't show up as violations or in what Claude
  sees. The sandbox still blocks the access; only the report is suppressed. Keys are substrings to match against the
  command, with `*` matching every command, and values are substrings of the violation to ignore for that command, such
  as a filesystem path. It can be set in any file, with limits on project and local settings, and is unset by default so
  every violation is reported.
  [settings-reference › `sandbox.ignoreViolations`](https://code.claude.com/docs/en/settings-reference#sandbox-ignoreviolations)

  ```json
  {
    "sandbox": {
      "ignoreViolations": {
        "*": ["/etc/hosts"]
      }
    }
  }
  ```

## Sandbox path prefixes

- Paths in the `sandbox.filesystem` lists and in `credentials.files` resolve by their prefix:
  [settings-reference › Sandbox path prefixes](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)

  | Prefix | Meaning | Example |
  | :- | :- | :- |
  | `/` | Absolute path from filesystem root | `/tmp/build` stays `/tmp/build` |
  | `~/` | Relative to home directory | `~/.kube` becomes `$HOME/.kube` |
  | `./` or no prefix | Relative to the project root for project settings, or to `~/.claude` for user settings | `./output` in `.claude/settings.json` resolves to `<project-root>/output` |

- The `//path` prefix for absolute paths also works. If you use single-slash `/path` expecting project-relative
  resolution, switch to `./path`. Sandbox filesystem paths differ from Read and Edit permission rules, which use
  `//path` for absolute and `/path` for project-relative: sandbox filesystem paths use standard conventions, so
  `/tmp/build` is an absolute path.
  [settings-reference › Sandbox path prefixes](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)
- In the `sandbox.filesystem` lists, Claude Code strips a trailing slash from a directory path, so `~/.aws` and
  `~/.aws/` match the same directory.
  [settings-reference › Sandbox path prefixes](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)
- The wildcards `*`, `?`, and `**` work in the following path lists on macOS and in fewer places on Linux and WSL2.
  [settings-reference › Where wildcards work in sandbox paths](https://code.claude.com/docs/en/settings-reference#where-wildcards-work-in-sandbox-paths)

  | `sandbox.filesystem` list | What works on Linux and WSL2 | Example that doesn't work on Linux and WSL2 | What to write instead |
  | :- | :- | :- | :- |
  | `denyRead`, `allowRead`, and [`ask`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-ask) for reads | A trailing `/**` works, so `~/build/**` covers the same directory as `~/build`. Any other wildcard works only after the first directory name of the entry's [full path](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes). | `/**/*.pem` in `denyRead` covers nothing, so it blocks no reads | `/srv/**/*.pem`, with one entry for each top-level directory |
  | `allowWrite`, `denyWrite`, and `ask` for writes | Only a trailing `/**` works, so `~/build/**` covers the same directory as `~/build` | `./src/*` covers only a file or directory in `src` that is itself named `*`, and nothing when there is none | `./src`, which covers everything under `src`, or one entry for each path |

- In `~/keys/*.pem`, the wildcard comes after the first directory name, which is `home` for a home directory of
  `/home/alice` (the entry's full path is `/home/alice/keys/*.pem`). On Linux and WSL2, the **Config** tab of `/sandbox`
  warns about `Edit` permission rules that contain a wildcard other than a trailing `/**`; those wildcards don't work
  for sandboxed commands, so add each path the rule should cover, or the directory that holds them, to `allowWrite` for
  an allow rule or `denyWrite` for a deny rule.
  [settings-reference › Where wildcards work in sandbox paths](https://code.claude.com/docs/en/settings-reference#where-wildcards-work-in-sandbox-paths)
- To allow or block a directory whose name contains brackets, write the name as it is, such as `./app/[slug]`, where
  `[slug]` is the directory's real name. That entry covers everything under the directory, so leave off a trailing
  `/**`. On macOS and on Linux and WSL2, the `app/[slug]` directory has to exist when the sandboxed command starts.
  [settings-reference › Directory names with brackets, braces, or parentheses](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)
- Brackets such as `[slug]`: in every list on macOS, and in `denyRead` and `allowRead` on Linux and WSL2, the brackets
  in `./app/[slug]` are also a pattern, so the entry also matches any path under `app` named with one character from
  `slug`, such as `app/s` or `app/g`. With that entry in `allowRead`, or in `allowWrite` on macOS, sandboxed commands
  can reach those paths as well; rename any they shouldn't reach.
  [settings-reference › Directory names with brackets, braces, or parentheses](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)
- Brackets such as `[user-id]` or `[post-id]`, where the hyphen's left character sorts after its right:
  `./app/[user-id]` covers only the directory with exactly that name, in every list on every platform.
  [settings-reference › Directory names with brackets, braces, or parentheses](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)
- Braces and parentheses are ordinary characters, so `~/data/{keys,tokens}` covers one directory named `{keys,tokens}`,
  not two alternatives. To cover `~/data/keys` and `~/data/tokens`, add each as its own entry.
  [settings-reference › Directory names with brackets, braces, or parentheses](https://code.claude.com/docs/en/settings-reference#sandbox-path-prefixes)

## Protected paths

- A sandboxed command's writes to some configuration files can fail, even inside your working directories. Such files
  include `.claude` settings files, `.mcp.json`, `.git/hooks`, `.git/config`, `.zshrc`, `.vscode`, `.idea`, and most of
  `~/.claude`. For example, `git config user.name "Your Name"` writes to `.git/config` and can fail. Edit these
  configuration files yourself, outside Claude Code.
  [sandbox-reference › Configuration files that sandboxed writes can fail on](https://code.claude.com/docs/en/sandbox-reference#protected-paths)
- To see more paths for your session, run `/sandbox` and check the **Writes denied** row on the **Config** tab.
  [sandbox-reference › Configuration files that sandboxed writes can fail on](https://code.claude.com/docs/en/sandbox-reference#protected-paths)

## Disabling filesystem isolation

- `sandbox.filesystem.disabled` is a Boolean, `false` by default, that skips filesystem isolation while keeping network
  isolation. Sandboxed commands get unrestricted read and write access to the host filesystem.
  [settings-reference › `sandbox.filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled)

  This leaves the filesystem open and pre-allows GitHub and npm:

  ```json
  {
    "sandbox": {
      "enabled": true,
      "filesystem": {
        "disabled": true
      },
      "network": {
        "allowedDomains": ["github.com", "*.npmjs.org"]
      }
    }
  }
  ```

- With `filesystem.disabled` on, sandboxed commands can write anywhere you can, including shell startup files,
  executables on `$PATH`, and `~/.claude/settings.json`, and so widen their own access. That risk remains when the
  `allowManagedDomainsOnly` setting is on. Use this key only for workloads you trust.
  [settings-reference › `sandbox.filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled)
- Scope of `filesystem.disabled`: `User or managed`. When managed settings configure `sandbox.filesystem` at all, or
  list a `sandbox.credentials.files` entry with `"mode": "deny"`, or set `sandbox.credentials.preset` to `"standard"`,
  only managed settings can set it. `Read` or `Edit` deny rules don't lock it. Claude Code ignores the key while
  `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` is set to `1`.
  [settings-reference › `sandbox.filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled)
- With filesystem isolation off, Claude Code doesn't enforce the following limits, while `credentials.envVars` entries
  and applied `mask` entries keep working:
  [settings-reference › `sandbox.filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled)
  - `denyRead`, `denyWrite`, and `ask` entries
  - Deny entries in `credentials.files`, including `mask` entries that fell back to denying
  - The list of locations hidden by default

## Excluded commands

- `sandbox.excludedCommands` names commands that Claude Code runs outside the sandbox, such as tools that don't work
  under it. To run a program that fails inside the sandbox, add a pattern for its command; first, try allowing the
  folders and hosts that the program needs, because that keeps the command sandboxed.
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands),
  [sandbox-setup › Run a program outside the sandbox](https://code.claude.com/docs/en/sandbox-setup#run-commands-outside-the-sandbox-with-excludedcommands)
- It is an array of command patterns, unset by default so no command is excluded, and can be set in any file. Each entry
  uses the same syntax as the content of a `Bash(...)` permission rule: an exact command, a prefix such as `docker *`,
  or a wildcard pattern. A pattern with no wildcard is an exact match, so `docker` matches only `docker` with no
  arguments; end a pattern with ` *` to match the command with or without arguments.
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands),
  [sandbox-setup › Run a program outside the sandbox](https://code.claude.com/docs/en/sandbox-setup#run-commands-outside-the-sandbox-with-excludedcommands)

  ```json
  {
    "sandbox": {
      "excludedCommands": ["docker compose *"]
    }
  }
  ```

  This pattern runs `docker compose` commands outside the sandbox.
- Entries combine into one list. Claude Code ignores entries in `.claude/settings.json` and
  `.claude/settings.local.json` when certain managed or `--settings` keys are set, which Repository settings that a
  policy ignores names. On Linux and WSL2, it ignores the whole list while `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` is set to
  `1`.
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands)
- Your entries take a Bash call out of the sandbox only when they cover every command in it, and some call shapes stay
  sandboxed even then. A `docker *` entry alone doesn't take `npm ci && docker build .` out of the sandbox.
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands)
- Claude Code can keep a Bash call sandboxed when it has one of these shapes, among others:
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands)
  - A full path or a `make` target, such as `/usr/local/bin/docker ps` or `make up`, under a `docker *` entry
  - A command starting with `sudo`, `eval`, `xargs`, or `unshare`
  - A `cd`, `pushd`, or `popd`, wherever it appears in the call
  - A command substitution, a subshell, or a control-flow block such as `if` or `for`
  - A redirection, such as `docker build . > build.log` or a `<<EOF` heredoc, other than one that only duplicates a file
    descriptor, as `2>&1` does
  - A command name that comes from a variable
  - A `git clone`, `git init`, `git worktree add`, `git worktree move`, or `git bundle create` with a path argument that
    is absolute, starts with `~`, or contains a `..` segment
- For example, `cd build && docker compose up` stays sandboxed under a `docker *` entry, and adding a `cd` entry doesn't
  change that. Under a `git *` entry, `git clone <url> vendor/lib` runs outside the sandbox, but `git clone <url>
  ~/tools` stays sandboxed, because a clone writes a whole tree of files, possibly executable ones, wherever its
  destination path points.
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands)
- Excluded commands still go through the regular permission flow, so an excluded command can skip the prompt; the table
  under Permission rules and permission modes gives each mode. The `excludedCommands` list isn't a security boundary: an
  excluded command can run unsandboxed, with the same access to files, credentials, and hosts that you have.
  [settings-reference › `sandbox.excludedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-excludedcommands),
  [sandbox-setup › Run a program outside the sandbox](https://code.claude.com/docs/en/sandbox-setup#run-commands-outside-the-sandbox-with-excludedcommands)
- Claude can edit a script or Docker Compose file first, then run it unsandboxed. Keep each pattern as narrow as the
  program allows.
  [sandbox-setup › Run a program outside the sandbox](https://code.claude.com/docs/en/sandbox-setup#run-commands-outside-the-sandbox-with-excludedcommands)

## Network settings

- By default, the operating system blocks a sandboxed command's direct network connections, so the command connects
  through a sandbox network proxy on your computer. The proxy checks each host against your allowed and denied domains.
  [sandbox-reference › Sandbox network proxy](https://code.claude.com/docs/en/sandbox-reference#sandbox-network-proxy)
- Most database drivers ignore the proxy's environment variables, such as `HTTPS_PROXY`, so they fail to connect, even
  to hosts you allow. The proxy checks hostnames, which can leave room for domain fronting.
  [sandbox-reference › Sandbox network proxy](https://code.claude.com/docs/en/sandbox-reference#sandbox-network-proxy)
- To let sandboxed commands connect to a website or server, allow its host name, such as `example.com`. In the Manual
  permission mode, a command that tries to connect to a host you haven't allowed can bring up the **Network request
  outside of sandbox** prompt. The **Yes** option allows that host for the session. To allow hosts ahead of time, list
  them in `sandbox.network.allowedDomains` in `~/.claude/settings.json`. The table under Permission rules and
  permission modes gives the other modes.
  [sandbox-setup › Allow a website or server](https://code.claude.com/docs/en/sandbox-setup#network-isolation)
- A command can send anything it reads to a host you allow, so avoid broad hosts such as `github.com`.
  [sandbox-setup › Allow a website or server](https://code.claude.com/docs/en/sandbox-setup#network-isolation)
- `sandbox.network` controls which hosts, ports, and sockets sandboxed commands can reach. It is an object with the
  sub-keys below, unset by default, so no domains are pre-allowed and your permission mode decides what happens to each
  new host. It can be set in any file; `strictAllowlist`, `allowManagedDomainsOnly`, and `tlsTerminate` are read from
  fewer sources, as their entries say.
  [settings-reference › `sandbox.network`](https://code.claude.com/docs/en/settings-reference#sandbox-network)

  ```json
  {
    "sandbox": {
      "network": {
        "allowedDomains": ["github.com", "*.npmjs.org"],
        "deniedDomains": ["uploads.github.com"],
        "allowLocalBinding": true
      }
    }
  }
  ```

- Claude Code merges the array sub-keys of `sandbox.network` across settings scopes, so a project can add domains to
  your user list unless Claude Code ignores repository entries.
  [settings-reference › `sandbox.network`](https://code.claude.com/docs/en/settings-reference#sandbox-network)
- `sandbox.network.allowedDomains` pre-allows domains for outbound traffic from sandboxed commands, so the sandbox
  doesn't prompt for them. Wildcards such as `*.example.com` match subdomains, and an optional `:port` suffix limits an
  entry to one port. An entry without a port matches every port, so a portless `localhost` or IP entry matches every
  service there. It is an array of strings, each a domain, wildcard pattern, or IP literal, unset by default. It can be
  set in any file, with limits on project and local settings, and only from managed settings when
  `allowManagedDomainsOnly` is set.
  [settings-reference › `sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains)

  ```json
  {
    "sandbox": {
      "network": {
        "allowedDomains": ["github.com", "*.npmjs.org", "api.example.com:443"]
      }
    }
  }
  ```

  This pre-allows GitHub on every port, every npm subdomain, and one API host on port 443 only.
- A domain entry without a wildcard matches only the exact host it names, so `bitbucket.org` doesn't match
  `ssh.bitbucket.org`, Bitbucket Cloud's SSH host. To match a domain and its subdomains, list both `example.com` and
  `*.example.com`. A `*` inside or at the end of a name, as in `example.*`, matches nothing.
  [settings-reference › `sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains)
- Write IPv6 literals in `allowedDomains` bracketed, with an optional port: `"[::1]"` allows every port and
  `"[::1]:443"` one port. If `claude doctor` reports `Sandbox network domain entries have unreliable spellings`, apply
  the fix it prints.
  [settings-reference › `sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains)
- `sandbox.network.deniedDomains` blocks domains for outbound traffic from sandboxed commands, using the same wildcard,
  port, and IPv6 syntax as `allowedDomains`. A denied domain stays blocked even when an `allowedDomains` entry matches
  it too. It is an array of strings, unset by default, and can be set in any file. Claude Code merges this list from
  every settings source the session loads even when `allowManagedDomainsOnly` is set. An entry written with the trailing
  dot that marks a fully qualified domain name, such as `example.com.`, blocks the same connections as `example.com`.
  [settings-reference › `sandbox.network.deniedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-denieddomains)
- A `deniedDomains` entry without a wildcard blocks only the exact host it names, so `bitbucket.org` doesn't block
  `ssh.bitbucket.org`, Bitbucket Cloud's SSH host. To block both and every other subdomain, list `bitbucket.org` and
  `*.bitbucket.org`.
  [settings-reference › `sandbox.network.deniedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-denieddomains)
- On GitLab, Bitbucket, and Azure DevOps, Claude Code reads and writes through the host's web API for `/ship`. To stop
  the web API calls, add the host's name, with no port, to `sandbox.network.deniedDomains`. That also stops `/ship`'s
  commit and push. A notice that Claude Code is `about to read` the API can still appear, but the call isn't made. Git
  commands that Claude Code runs itself still contact the host.
  [ship-command › Where your GitLab, Bitbucket, or Azure DevOps token goes](https://code.claude.com/docs/en/ship-command#where-your-gitlab-bitbucket-or-azure-devops-token-goes)
- For the Monitor tool's WebSocket watch, Claude Code denies a host listed in `sandbox.network.deniedDomains` and, when
  `sandbox.network.allowManagedDomainsOnly` is set in managed settings, any host outside the managed allowlist.
  [tools-reference › Addresses and hosts denied to WebSocket watches](https://code.claude.com/docs/en/tools-reference#addresses-and-hosts-denied-to-websocket-watches)
- `sandbox.network.strictAllowlist` denies sandboxed commands access to hosts outside the allowlist instead of prompting
  for approval. The allowlist is `allowedDomains` plus domains from `WebFetch(domain:...)` allow rules in your settings,
  or only the managed settings entries when `allowManagedDomainsOnly` is set. With this key on, Claude Code ignores a
  repository's allowlist entries and auto mode's per-command allowed domains. It is a Boolean, `false` by default, with
  the scope `User or managed`, and `--settings`; a repository can't turn it on or off.
  [settings-reference › `sandbox.network.strictAllowlist`](https://code.claude.com/docs/en/settings-reference#sandbox-network-strictallowlist)
- With `strictAllowlist` `false`, Claude Code allows, asks you about, or refuses a host outside the allowlist by
  permission mode, unless a setting such as `allowManagedDomainsOnly` refuses it first. When any of the honored sources
  sets the `strictAllowlist` key to `true`, it stays on. In-process tools such as `WebFetch` still follow their
  permission rules.
  [settings-reference › `sandbox.network.strictAllowlist`](https://code.claude.com/docs/en/settings-reference#sandbox-network-strictallowlist)

  ```json
  {
    "sandbox": {
      "network": {
        "strictAllowlist": true
      }
    }
  }
  ```

- `sandbox.network.allowManagedDomainsOnly` locks the network allowlist to what managed settings define. It is a
  Boolean, `false` by default, read from managed settings only. With `true`, the sandbox honors only managed allow
  entries, such as `allowedDomains` and `WebFetch(domain:...)` allow rules, and blocks a non-allowed domain
  automatically; with `false`, domains from other settings files can merge into the allowlist. By default, the
  `WebFetch` tool doesn't read this key, so its own permission rules still apply.
  [settings-reference › `sandbox.network.allowManagedDomainsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowmanageddomainsonly)

  ```json
  {
    "sandbox": {
      "network": {
        "allowManagedDomainsOnly": true,
        "allowedDomains": ["github.com", "*.npmjs.org"]
      }
    }
  }
  ```

- While `allowManagedDomainsOnly` is `true`, Claude Code ignores some repository settings and auto mode's per-command
  allowed domains, and only managed settings can set a proxy port.
  [settings-reference › `sandbox.network.allowManagedDomainsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowmanageddomainsonly)
- Locking network domains with `allowManagedDomainsOnly` and an empty managed domain list blocks all sandboxed outbound
  traffic.
  [claude-apps-gateway › Lock behavior across sources](https://code.claude.com/docs/en/claude-apps-gateway#lock-behavior-across-sources)
- `sandbox.network.allowUnixSockets` lists the Unix socket paths sandboxed commands can connect to on macOS. Claude Code
  ignores this list on Linux and WSL2, where the seccomp filter can't inspect socket paths; use `allowAllUnixSockets`
  there instead. It is an array of strings, each a socket path, unset by default so the macOS sandbox blocks every Unix
  socket, and can be set in any file with limits on project and local settings.
  [settings-reference › `sandbox.network.allowUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowunixsockets)

  ```json
  {
    "sandbox": {
      "network": {
        "allowUnixSockets": ["~/.ssh-agent.sock"]
      }
    }
  }
  ```

- A socket path can grant broad access: allowing `/var/run/docker.sock`, for example, lets a sandboxed command control
  the Docker daemon.
  [settings-reference › `sandbox.network.allowUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowunixsockets)
- `sandbox.network.allowAllUnixSockets` lets sandboxed commands connect to every Unix socket, including the Docker
  socket, which can give control of the host, and on Linux and WSL2 also to VM sockets, the `AF_VSOCK` address family.
  On Linux and WSL2, the sandbox's seccomp filter blocks `socket(AF_UNIX, ...)` calls, so use this key to permit Unix
  sockets there. On WSL2, `true` also reopens the interop socket that launches Windows binaries such as `cmd.exe` and
  `powershell.exe`. With `false`, the sandbox blocks Unix-socket connections: on macOS except the paths in
  `allowUnixSockets`, and on Linux and WSL2 through the seccomp filter. It is a Boolean, `false` by default, that can be
  set in any file with limits on project and local settings.
  [settings-reference › `sandbox.network.allowAllUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowallunixsockets)
- `sandbox.network.allowLocalBinding` lets sandboxed commands on macOS listen on network ports, for example to start a
  dev server, and connect to any port on localhost; with `false`, they can't listen on a port or connect directly to
  servers on localhost. A command that listens on a non-loopback address accepts connections from other machines. A
  localhost service with no authentication, such as a debugger, can act for the command outside the sandbox. The key has
  no effect on Linux and WSL2, where each sandboxed command has its own loopback interface. It is a Boolean, `false` by
  default, that can be set in any file with limits on project and local settings.
  [settings-reference › `sandbox.network.allowLocalBinding`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowlocalbinding)
- `sandbox.network.allowMachLookup` lists additional XPC and Mach service names the macOS sandbox may look up. Tools
  that communicate over XPC, such as the iOS Simulator or Playwright, need their services listed here. Sandboxed
  commands can reach outside the sandbox to each service that you list, and the sandbox doesn't confine what those
  services do for those commands. It is an array of strings, each a service name; a single trailing `*` matches a
  prefix, and `"*"` alone matches every service. It is unset by default and can be set in any file, with limits on
  project and local settings.
  [settings-reference › `sandbox.network.allowMachLookup`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowmachlookup)

  ```json
  {
    "sandbox": {
      "network": {
        "allowMachLookup": ["com.apple.CoreSimulator.*"]
      }
    }
  }
  ```

- `sandbox.network.tlsTerminate` makes the sandbox proxy terminate TLS so it can read the contents of HTTPS requests. It
  is experimental: `mask` credential substitution requires it, and TLS termination doesn't add content filtering. Set
  `{}` to generate an ephemeral certificate authority for the session, or set `caCertPath` and `caKeyPath` (each a file
  path) to use your own. It is unset by default, so the proxy doesn't terminate or inspect TLS.
  [settings-reference › `sandbox.network.tlsTerminate`](https://code.claude.com/docs/en/settings-reference#sandbox-network-tlsterminate)
- `tlsTerminate` is read from user or managed settings; a repository can't switch it on or supply a certificate
  authority. When more than one honored source sets it, Claude Code uses the value from the highest-precedence source:
  managed settings, then the `--settings` flag, then user settings.
  [settings-reference › `sandbox.network.tlsTerminate`](https://code.claude.com/docs/en/settings-reference#sandbox-network-tlsterminate)

  ```json
  {
    "sandbox": {
      "network": {
        "tlsTerminate": {}
      }
    }
  }
  ```

## Proxies

- If your network uses a corporate proxy, set the `HTTPS_PROXY` or `HTTP_PROXY` environment variable to an `http://` or
  `https://` URL. The sandbox network proxy then checks each host against your allowed and denied domains, and sends
  allowed traffic on through your corporate proxy.
  [sandbox-admin-config › Send sandboxed traffic through a corporate proxy](https://code.claude.com/docs/en/sandbox-admin-config#use-a-corporate-proxy)
- `sandbox.network.httpProxyPort` points the sandbox at your own HTTP proxy instead of the one Claude Code runs;
  `sandbox.network.socksProxyPort` points it at your own SOCKS5 proxy. Organizations do this to inspect HTTPS traffic,
  apply their own filtering rules, or log requests. Each is a number, a local TCP port, unset by default so Claude Code
  runs its own proxy.
  [settings-reference › `sandbox.network.httpProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-httpproxyport),
  [settings-reference › `sandbox.network.socksProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-socksproxyport)

  ```json
  {
    "sandbox": {
      "network": {
        "httpProxyPort": 8080,
        "socksProxyPort": 8081
      }
    }
  }
  ```

- Your proxy takes over filtering, and Claude Code stops applying its domain lists and network prompts to traffic sent
  there.
  [settings-reference › `sandbox.network.httpProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-httpproxyport),
  [settings-reference › `sandbox.network.socksProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-socksproxyport)
- Set `socksProxyPort` too if your proxy should carry SOCKS traffic. Otherwise commands can use the built-in proxy for
  SOCKS traffic. If your network requires a corporate proxy, configure your proxy to forward to it. For a proxy on
  another machine, set `HTTPS_PROXY` instead.
  [settings-reference › `sandbox.network.httpProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-httpproxyport)
- Scope of `httpProxyPort`: any file, and only managed settings when `allowManagedDomainsOnly` is set. `socksProxyPort`
  has the same limits. Claude Code ignores a port in project and local settings in these cases:
  [settings-reference › `sandbox.network.httpProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-httpproxyport),
  [settings-reference › `sandbox.network.socksProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-socksproxyport)
  - The `allowUnsandboxedCommands` key is `false` in managed settings, or in `--settings` unless managed settings set it
    to `true`
  - The `strictAllowlist` key is on
  - Managed settings or `--settings` deny a domain

## Enforcing the sandbox for an organisation

- The built-in Bash sandbox is the only isolation approach Claude Code enforces itself. A dev container is a convention
  rather than an enforcement boundary, because Claude Code does not require a container; to stop developers running
  Claude Code outside one, use your organization's device management or software allowlisting tools.
  [sandbox-environments › Enforce isolation across an organization](https://code.claude.com/docs/en/sandbox-environments#enforce-isolation-across-an-organization)
- You can require Bash sandboxing on your organization's computers through managed settings. Under the example policy,
  Claude Code exits at startup on native Windows, and on Linux or WSL2 when the `bubblewrap` or `socat` package is
  missing, so prepare your computers before you deploy the policy.
  [sandbox-admin-config › Require Bash sandboxing for your organization](https://code.claude.com/docs/en/sandbox-admin-config#page-title)
- On Linux and WSL2, install the `bubblewrap` and `socat` packages. On Ubuntu, check whether you need an AppArmor
  profile for bubblewrap.
  [sandbox-admin-config › Prepare Linux and WSL2 computers](https://code.claude.com/docs/en/sandbox-admin-config#prepare-linux-and-windows-machines)
- If you deploy your policy on Windows, set the `wslInheritsWindowsSettings` key to `true` so that Claude Code in WSL2
  reads that policy. Set the key in the HKLM registry or the Windows managed settings file.
  [sandbox-admin-config › Prepare Linux and WSL2 computers](https://code.claude.com/docs/en/sandbox-admin-config#prepare-linux-and-windows-machines)
- On Windows, Bash sandboxing runs only in WSL2. Before you deploy the policy, handle Windows computers in one of
  these ways:
  [sandbox-admin-config › Choose a rollout option for Windows computers](https://code.claude.com/docs/en/sandbox-admin-config#plan-for-native-windows)
  - **Move developers to WSL2**: have them install Claude Code in WSL2, then prepare their WSL2 setup. If you use
    server-managed settings, pick this option, because those settings reach native Windows computers too.
  - **Skip Windows computers**: deliver the policy through MDM or a `managed-settings.json` file to macOS and Linux
    computers only
- If you change the `failIfUnavailable` key to `false` or remove it, Claude Code starts on native Windows but can't
  sandbox commands. Bash tool commands run unsandboxed. If you also set the `sandbox.allowUnsandboxedCommands` key to
  `false`, PowerShell tool commands don't run, except for some excluded commands; on most computers without Git for
  Windows, PowerShell is Claude's only shell.
  [sandbox-admin-config › Choose a rollout option for Windows computers](https://code.claude.com/docs/en/sandbox-admin-config#plan-for-native-windows)
- To require Bash sandboxing, deliver a policy as managed settings, and start with one test computer per platform. This
  example policy requires Bash sandboxing, sets a managed list of allowed hosts, and denies two credential paths and
  one environment variable; replace the hosts and credential entries with your own.
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)

  ```json
  {
    "sandbox": {
      "enabled": true,
      "failIfUnavailable": true,
      "allowUnsandboxedCommands": false,
      "autoAllowBashIfSandboxed": false,
      "enableWeakerNestedSandbox": false,
      "enableWeakerNetworkIsolation": false,
      "allowAppleEvents": false,
      "allowNestedUserNamespaces": false,
      "allowNewRepositories": false,
      "filesystem": { "disabled": false },
      "network": {
        "allowManagedDomainsOnly": true,
        "allowedDomains": ["git.example.com", "packages.example.com"],
        "allowAllUnixSockets": false,
        "allowLocalBinding": false
      },
      "credentials": {
        "files": [
          { "path": "~/.aws/credentials", "mode": "deny" },
          { "path": "~/.ssh", "mode": "deny" }
        ],
        "envVars": [{ "name": "GITHUB_TOKEN", "mode": "deny" }]
      }
    }
  }
  ```

- This table shows what each key in the example policy does once you deploy it:
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)

  | Key | Result |
  | - | - |
  | [`enabled`](https://code.claude.com/docs/en/settings-reference#sandbox-enabled) | Claude Code turns on Bash sandboxing and uses the managed value over any value a developer sets |
  | `failIfUnavailable` | Claude Code exits when sandboxing fails its startup check, such as with a missing package, and [refuses sandboxed commands](https://code.claude.com/docs/en/sandbox-troubleshooting#commands-refused-with-sandbox-is-required) if sandboxing fails later in the session. After a later failure, excluded commands and commands a developer types [after `!`](https://code.claude.com/docs/en/interactive-mode#shell-mode-with-prefix) can run. |
  | [`allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands) | Claude Code ignores Claude's requests to [run a command unsandboxed](https://code.claude.com/docs/en/sandbox-setup#the-unsandboxed-retry-escape-hatch) |
  | [`autoAllowBashIfSandboxed`](https://code.claude.com/docs/en/settings-reference#sandbox-autoallowbashifsandboxed) | Sandboxed commands follow permission rules and the permission mode. Set the key to `true` to turn on [auto-allow](https://code.claude.com/docs/en/sandbox-setup#auto-allow-mode), which approves most sandboxed Bash commands with no prompt. |
  | [`network.allowManagedDomainsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowmanageddomainsonly), [`network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains) | The [sandbox network proxy](https://code.claude.com/docs/en/sandbox-reference#sandbox-network-proxy) refuses hosts you haven't allowed in managed settings, including [hosts Claude names for a command in auto mode](https://code.claude.com/docs/en/sandbox-reference#per-command-allowed-domains-in-auto-mode) |
  | [`credentials`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials) | The sandbox blocks reads of the listed paths, and Claude Code removes the listed variables from the environment it starts sandboxed commands with. If you deny `~/.ssh`, [git over SSH can fail](https://code.claude.com/docs/en/sandbox-troubleshooting#git-over-ssh-fails) in sandboxed commands. |
  | The other keys set to `false` | [Settings that loosen sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#keep-developers-from-widening-the-policy) stay off |

- If you remove the `failIfUnavailable` key from the example, Claude Code runs Bash commands unsandboxed when sandboxing
  fails its startup check. Keep the `allowedDomains` list to the hosts your developers need, because sandboxed commands
  can send data to any allowed host.
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)
- Some tools and commands run unsandboxed under your policy, and developers can exclude more commands with the
  `excludedCommands` key.
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)
- Some shell commands can run outside your policy's limits. Commands matching an `excludedCommands` entry from you or a
  developer can run unsandboxed and reach the same files, credentials, and hosts as the developer.
  [sandbox-admin-config › Plan for tools and commands that run unsandboxed](https://code.claude.com/docs/en/sandbox-admin-config#plan-for-what-runs-outside-the-sandbox)
- Test your policy on one computer per platform, with the programs your teams use, including programs that write to the
  macOS Keychain. To confirm your policy loaded, run `/status`: the `Setting sources` line lists
  `Enterprise managed settings`. To confirm a write outside the project fails, open a project folder other than your
  home folder, run `claude --permission-mode manual`, ask Claude to run `touch ~/sandbox-probe`, and approve the
  command. The command fails with `Read-only file system` on Linux and WSL2, or `Operation not permitted` on macOS.
  [sandbox-admin-config › Test your sandboxing policy on one computer per platform](https://code.claude.com/docs/en/sandbox-admin-config#test-your-policy-on-one-machine-per-platform)
- When a program your teams use fails under the policy, find the setting for its error in the sandbox troubleshooting
  page, then add that setting to your managed settings.
  [sandbox-admin-config › Test your sandboxing policy on one computer per platform](https://code.claude.com/docs/en/sandbox-admin-config#test-your-policy-on-one-machine-per-platform)
- Developers can loosen Bash sandboxing in `~/.claude/settings.json` or with the `--settings` flag. This table lists
  settings you can lock against developer changes, with keys named by their path in the `sandbox` object:
  [sandbox-admin-config › Limit which sandbox settings developers can change](https://code.claude.com/docs/en/sandbox-admin-config#keep-developers-from-widening-the-policy)

  | Setting | How to lock it in managed settings |
  | - | - |
  | `network.allowedDomains`, `WebFetch(domain:...)` allow rules, [`network.httpProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-httpproxyport), [`network.socksProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-socksproxyport) | Set `network.allowManagedDomainsOnly` to `true`. Otherwise, traffic a developer sends through their own proxy port skips your managed allowed and denied domains. |
  | [`filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread) | Set [`filesystem.allowManagedReadPathsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowmanagedreadpathsonly) to `true` |
  | [`credentials.preset`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-preset) | Set the key to `"standard"`. Developers can still open a location that's [hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default), such as with a `filesystem.allowRead` entry. [Some Claude Desktop sessions](https://code.claude.com/docs/en/sandbox-reference#hidden-credentials-in-claude-desktop) ignore the key, so add managed `deny` entries for the locations to hide there. |
  | [`filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled), [`enableWeakerNestedSandbox`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernestedsandbox), [`enableWeakerNetworkIsolation`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernetworkisolation), [`allowAppleEvents`](https://code.claude.com/docs/en/settings-reference#sandbox-allowappleevents), [`allowNestedUserNamespaces`](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces), [`allowNewRepositories`](https://code.claude.com/docs/en/settings-reference#sandbox-allownewrepositories), [`network.allowAllUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowallunixsockets), [`network.allowLocalBinding`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowlocalbinding) | Set each key to `false` |

- Developers can add entries to the following keys, on top of your managed entries: `excludedCommands`,
  `filesystem.allowWrite`, `filesystem.ask`, `network.allowUnixSockets`, `network.allowMachLookup`, and
  `ignoreViolations`. Developers can also add paths that sandboxed commands can write to with `Edit` allow rules, the
  `permissions.additionalDirectories` setting, and the `--add-dir` flag.
  [sandbox-admin-config › Limit which sandbox settings developers can change](https://code.claude.com/docs/en/sandbox-admin-config#keep-developers-from-widening-the-policy)

## Repository settings that a policy ignores

- A repository's `.claude/settings.json` and `.claude/settings.local.json` files can contain entries that loosen Bash
  sandboxing. You can have Claude Code ignore some of those entries. In managed settings, set the `sandbox.enabled` key
  to `true` and make either of these changes; the example policy makes both:
  [sandbox-admin-config › Limit how a repository can loosen Bash sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#repository-settings-under-an-admin-required-sandbox)
  - Set the `sandbox.network.allowManagedDomainsOnly` key to `true`
  - Set the `sandbox.allowUnsandboxedCommands` key to `false`. You can also set `allowUnsandboxedCommands` to `false`
    with the `--settings` flag, unless managed settings set it to `true`.
- After either change, Claude Code ignores these repository entries for sandboxed commands:
  [sandbox-admin-config › Limit how a repository can loosen Bash sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#repository-settings-under-an-admin-required-sandbox)

  | Repository setting | Entries Claude Code ignores |
  | - | - |
  | `excludedCommands`, `ignoreViolations`, `allowedDomains`, `allowUnixSockets`, `allowMachLookup` | List entries |
  | `httpProxyPort`, `socksProxyPort` | Port values |
  | `allowWrite`, `Edit` allow rules, `additionalDirectories` | Write paths |
  | `WebFetch` allow rules | Hosts |
  | `enableWeakerNestedSandbox`, `enableWeakerNetworkIsolation`, `allowAllUnixSockets`, `allowLocalBinding` | A `true` value |
  | `enabled`, `failIfUnavailable` | A `false` value, when that key is `true` in user settings |
  | `allowRead` | Network paths, paths with a wildcard other than a trailing `/**`, and paths at or under a path denied in managed settings, `--settings`, or user settings |

- If a repository needs one of these entries, move the entry to managed settings. Developers might see no notice when
  Claude Code ignores a repository entry.
  [sandbox-admin-config › Limit how a repository can loosen Bash sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#repository-settings-under-an-admin-required-sandbox)
- Claude Code still applies a repository's deny entries and its `autoAllowBashIfSandboxed` value. To control auto-allow,
  set the `autoAllowBashIfSandboxed` key in your policy.
  [sandbox-admin-config › Limit how a repository can loosen Bash sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#repository-settings-under-an-admin-required-sandbox)

## Settings for special environments

- `sandbox.enableWeakerNestedSandbox` runs the Linux sandbox inside an unprivileged Docker container, where bubblewrap
  can't mount a fresh `/proc`. Instead the inner sandbox bind-mounts the container's existing `/proc`, which exposes
  process information that a fresh mount would hide. This reduces security; use it only when the outer container
  already provides the isolation you need. It is a Boolean, `false` by default (a fresh `/proc` doesn't work in an
  unprivileged Docker container), can be set in any file with limits on project and local settings, and is Linux and
  WSL2 only.
  [settings-reference › `sandbox.enableWeakerNestedSandbox`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernestedsandbox)
- `sandbox.enableWeakerNetworkIsolation` lets sandboxed commands on macOS reach the system TLS trust service,
  `com.apple.trustd.agent`. Go-based tools such as `gh`, `gcloud`, and `terraform` need it to verify TLS certificates
  when you use `network.httpProxyPort` with a MITM proxy and a custom CA. This reduces security by opening a potential
  data exfiltration path through the trust service. It is a Boolean, `false` by default, can be set in any file with
  limits on project and local settings. If you don't use a MITM proxy, list the failing tools in `excludedCommands`
  instead.
  [settings-reference › `sandbox.enableWeakerNetworkIsolation`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernetworkisolation)
- `sandbox.allowAppleEvents` lets sandboxed commands on macOS send Apple Events, which `open`, `osascript`, and tools
  that open URLs in a browser need; without it they fail with error `-600`. With this key on, sandboxed commands can
  launch other applications unsandboxed with no user prompt. They can also send AppleScript commands to running
  applications such as Terminal, subject to the per-app macOS automation-consent prompt (TCC). It is a Boolean, `false`
  by default, with the scope `User or managed`.
  [settings-reference › `sandbox.allowAppleEvents`](https://code.claude.com/docs/en/settings-reference#sandbox-allowappleevents)
- To run one such tool outside the sandbox, add a pattern such as `open *` to the `excludedCommands` setting instead. An
  excluded `open` command can launch any file or app, including one Claude wrote.
  [settings-reference › `sandbox.allowAppleEvents`](https://code.claude.com/docs/en/settings-reference#sandbox-allowappleevents)
- `sandbox.allowNestedUserNamespaces` lets sandboxed commands on Linux and WSL2 create user namespaces, which Chromium's
  and Electron's own sandbox, a nested bubblewrap, and `unshare` need. If you set it to `true`, you loosen Bash
  sandboxing: code from a sandboxed command can end up running outside the sandbox. For rootless Podman or Buildah, use
  `excludedCommands` instead, because the sandbox stops them in other ways too. It is a Boolean, `false` by default.
  [settings-reference › `sandbox.allowNestedUserNamespaces`](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces)
- A `true` for `allowNestedUserNamespaces` counts from `~/.claude/settings.json`, JSON passed with `--settings`, or
  managed settings; Claude Code ignores a `true` in a project's `.claude/settings.json` or
  `.claude/settings.local.json`. In a session with `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB` set to `1`, Claude Code ignores a
  `true` from every source. A `false` counts from any file, by settings precedence; with `false`, the key allows nothing
  extra and the sandbox's default applies.
  [settings-reference › `sandbox.allowNestedUserNamespaces`](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces)
- With `allowNestedUserNamespaces` on, don't rely on any of the sandbox's restrictions, including protected paths and
  `credentials.files` entries, to stop a malicious command. In auto-allow mode, that command can run without a
  permission prompt. If your organization has a security team, check with them before you turn the key on.
  [settings-reference › `sandbox.allowNestedUserNamespaces`](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces)
- `sandbox.allowNewRepositories` lets sandboxed commands on macOS clone or create a Git repository in a new folder up to
  two levels inside your working directory, such as `lib` or `vendor/lib`. A path that starts with a dot, such as
  `.build/lib`, stays blocked. Turning this key on weakens the sandbox. With `false`, on macOS, a sandboxed `git clone`
  into a new folder in your working directory can fail with `Operation not permitted`. It is a Boolean, `false` by
  default, with the scope `User or managed`.
  [settings-reference › `sandbox.allowNewRepositories`](https://code.claude.com/docs/en/settings-reference#sandbox-allownewrepositories)

  ```json
  {
    "sandbox": {
      "enabled": true,
      "allowNewRepositories": true
    }
  }
  ```

- `sandbox.ripgrep` points the sandbox at a ripgrep binary of your own, for example when your platform needs a
  differently built `rg`. It is an object with `command` (the path to the ripgrep binary) and optional `args` (an array
  of arguments to prepend). Scope: user or managed settings. It is unset by default, so the sandbox uses the same
  ripgrep binary as Claude Code: the bundled binary unless you set `USE_BUILTIN_RIPGREP` to `0`.
  [settings-reference › `sandbox.ripgrep`](https://code.claude.com/docs/en/settings-reference#sandbox-ripgrep)

  ```json
  {
    "sandbox": {
      "ripgrep": {
        "command": "/usr/local/bin/rg"
      }
    }
  }
  ```

## Not stated by the documentation

- Which sessions sandbox a command you type after `!`: the documentation says only that it runs outside the sandbox in
  most sessions.
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands)
- How to install bubblewrap and socat on distributions other than Debian and Ubuntu.
  [sandbox-setup › Prerequisites](https://code.claude.com/docs/en/sandbox-setup#set-up-linux-and-wsl2)
- What a command's own list of allowed domains can contain in auto mode, and how long its approval lasts.
  [sandbox-reference › New hosts and unsandboxed commands by permission mode](https://code.claude.com/docs/en/sandbox-reference#hosts-outside-your-allowed-domains)
