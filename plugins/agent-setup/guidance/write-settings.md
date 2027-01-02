# Writing settings

Choosing the permission mode, permission rules, the sandbox and other isolation, and what to enforce through managed
settings.

These sections draw on Claude Code's permission modes, sandbox environments, Bash sandboxing, dev container and auto
mode configuration pages, with the best practices and security pages for which control fits a rule, and the admin
setup, server-managed settings and HIPAA setup pages for what an organisation enforces.

## Contents

- The permission mode matches the goal
- bypassPermissions runs only inside a container, a VM or the sandbox runtime
- Isolation matches what the run is exposed to
- A container or sandbox runtime keeps secrets out and writes narrow
- A Bash sandbox that must hold runs in strict mode and doesn't fall back
- A Bash sandbox keeps its exceptions narrow
- Routine auto mode blocks are taught to the classifier, not approved each time
- Shell allow rules for auto mode leave risky arguments to the classifier
- Frequent read-only prompts in Manual mode go on an allowlist
- A permission rule lives in the scope of the people it applies to
- Sensitive repositories have project-specific permission settings
- Organisation policy uses the managed control that covers it
- Managed policy that must hold comes from an OS-protected source
- Required isolation is enforced, not only committed
- HIPAA-ready organisations using Claude Code (local mode) start managed settings from the recommended sample

## The permission mode matches the goal

- "Permission modes decide whether Claude asks before an action, and the Bash sandbox and outer isolation boundaries
  decide what an action can reach once it runs. Each row below pairs a goal with the flags or settings that get you
  there and the isolation it needs, as a starting point."

  | You want to | Start with | Isolation needed | Notes |
  | :- | :- | :- | :- |
  | Answer permission prompts yourself | Manual mode: `claude --permission-mode default` | None | Sensitive work, unfamiliar code |
  | Iterate locally with fewer prompts, without a classifier | Manual mode plus the Bash sandbox in [auto-allow mode](https://code.claude.com/docs/en/sandbox-setup#sandbox-modes): `claude --permission-mode default`, then run `/sandbox` and select auto-allow | The built-in Bash sandbox, on macOS, Linux, and WSL2 | Some commands still prompt, as [Auto-allow mode](https://code.claude.com/docs/en/sandbox-setup#auto-allow-mode) describes. To turn the sandbox on from a settings file instead, set [`sandbox.enabled`](https://code.claude.com/docs/en/settings-reference#sandbox-enabled) and [`sandbox.autoAllowBashIfSandboxed`](https://code.claude.com/docs/en/settings-reference#sandbox-autoallowbashifsandboxed) to `true` |
  | Explore before changing anything | `claude --permission-mode plan` | None | See [Review and approve a plan](https://code.claude.com/docs/en/permission-modes#review-and-approve-a-plan) |
  | Work hands-off in auto mode | `claude --permission-mode auto`, the [built-in starting permission mode](https://code.claude.com/docs/en/permission-modes#which-mode-a-session-starts-in) | None; a sandbox or container adds defense in depth | Requires a [supported model](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode), and your organization can [turn auto mode off](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode) |
  | Run unattended in CI and deny tool calls that need approval | `claude -p "run the test suite" --permission-mode dontAsk --allowedTools "Bash(npm test)" "Read"` | None beyond what your CI runner provides | [Cloud sessions](https://code.claude.com/docs/en/claude-code-on-the-web) ignore `dontAsk` from settings files |
  | Run fully unattended inside a container | `claude -p "<prompt>" --dangerously-skip-permissions` | Required: a container, VM, or the [sandbox runtime](https://code.claude.com/docs/en/sandbox-environments#sandbox-runtime); on Linux and macOS, run it as a [non-root user](https://code.claude.com/docs/en/permission-modes#skip-all-checks-with-bypasspermissions-mode) | Cloud sessions ignore this mode from settings files. In this `-p` run, the [few calls that would still prompt](https://code.claude.com/docs/en/permission-modes#skip-all-checks-with-bypasspermissions-mode) are denied instead |

  [permission-modes › Common setups](https://code.claude.com/docs/en/permission-modes#common-setups)
- The Available modes table gives what Claude can do without a permission prompt in each mode on your computer, and
  what each mode is best for. Manual mode appears under its config value, `default`.

  | Mode | What runs without asking | Best for |
  | :- | :- | :- |
  | `default` | File reads inside your working directories and actions such as [starting a subagent](https://code.claude.com/docs/en/tools-reference#agent-tool-behavior) | Sensitive work, unfamiliar code |
  | `acceptEdits` | Reads, file edits, and common filesystem commands (`mkdir`, `touch`, `mv`, `cp`, etc.) | Iterating on code you're reviewing |
  | `plan` | Reads, plus commands that the [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode) classifier reviews and approves | Exploring a codebase before changing it |
  | `auto` | Everything, with background safety checks | Long tasks, reducing prompt fatigue |
  | `dontAsk` | File reads inside your working directories and pre-approved tools; anything that would prompt is denied, though a [mod](https://code.claude.com/docs/en/plugins/mods/overview) you installed can still approve some of those calls | Locked-down CI and scripts |
  | `bypassPermissions` | Everything, with a few exceptions | Isolated containers and VMs only |

  [permission-modes › Available modes](https://code.claude.com/docs/en/permission-modes#available-modes)
- A new terminal session takes its permission mode from the first of these that applies: the `--permission-mode`
  flag or `--dangerously-skip-permissions`, then `permissions.defaultMode` in a settings file, then the built-in
  default. If you set `"auto"` or `"bypassPermissions"` in `.claude/settings.json` or `.claude/settings.local.json`,
  the value doesn't take effect. If you set `"bypassPermissions"` in one of those files and no other settings file
  sets `defaultMode`, the session starts in Manual mode.
  [permission-modes › Which mode a session starts in](https://code.claude.com/docs/en/permission-modes#which-mode-a-session-starts-in)
- "Auto mode reduces permission prompts but does not guarantee safety. Use it for tasks where you trust the general
  direction, not as a replacement for review on sensitive operations."
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
- "To keep auto mode working from February 16, 2027," keep Claude Code updated "and check that your sessions use
  server-side classifier review. Otherwise, you can see a permission prompt or a denial for actions auto mode would
  check."
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
- Check: does the mode a session starts in, by flag, an effective `defaultMode` or the built-in default, match the
  Common setups row or the Available modes "Best for" entry for its goal?

## bypassPermissions runs only inside a container, a VM or the sandbox runtime

- "Always run `--dangerously-skip-permissions` sessions inside a container, a VM, or the sandbox runtime, so that file
  tools, MCP servers, and hooks are also inside the boundary. On Linux and macOS, Claude Code refuses to start with
  this flag when running as root, so run the container, VM, or sandbox runtime as a non-root user."
  [sandbox-environments › How isolation relates to permission modes](https://code.claude.com/docs/en/sandbox-environments#how-isolation-relates-to-permission-modes)
- permission-modes adds that the refusal also covers `sudo`: its message "means you started or allowed
  `bypassPermissions` mode as root or under `sudo`", and the fix is to "Start Claude Code again as a non-root user."
  [permission-modes › Skip all checks with bypassPermissions mode](https://code.claude.com/docs/en/permission-modes#skip-all-checks-with-bypasspermissions-mode)
- On where the mode is safe, two pages say different things. permission-modes warns: "Only use this mode in isolated
  environments like containers, VMs, or dev containers without internet access, where Claude Code cannot damage your
  host system." The dev container page instead says to pair the flag with network egress restrictions, so that
  they limit what a bypassed session can reach.
  [permission-modes › Skip all checks with bypassPermissions mode](https://code.claude.com/docs/en/permission-modes#skip-all-checks-with-bypasspermissions-mode)
  [devcontainer › Run without permission prompts](https://code.claude.com/docs/en/devcontainer#run-without-permission-prompts)
- "Most tool calls run unreviewed in `bypassPermissions` mode, so prompt injection or unintended actions can go
  unchecked. For background safety checks with far fewer permission prompts, use auto mode instead."
  [permission-modes › Skip all checks with bypassPermissions mode](https://code.claude.com/docs/en/permission-modes#skip-all-checks-with-bypasspermissions-mode)
- `bypassPermissions` "approves everything your deny and ask rules don't cover, which only makes sense in a disposable
  container."
  [best-practices › Change the permission mode](https://code.claude.com/docs/en/best-practices#change-the-permission-mode)
- "When executed with `--dangerously-skip-permissions`, dev containers do not prevent a malicious project from
  exfiltrating anything accessible inside the container, including the Claude Code credentials stored in
  `~/.claude`. Only use dev containers when developing with trusted repositories, and monitor Claude's activities."
  [devcontainer › Development containers](https://code.claude.com/docs/en/devcontainer#page-title)
- In a dev container, "Skipping permission prompts removes your opportunity to review tool calls before they run.
  Claude can still modify any file in the bind-mounted workspace, which appears directly on your host, and reach
  anything the container's network policy allows." The reference container's firewall script and its
  `NET_ADMIN` and `NET_RAW` capabilities "are not required for Claude Code itself: you can leave them out and rely on
  your own network controls instead."
  [devcontainer › Run without permission prompts](https://code.claude.com/docs/en/devcontainer#run-without-permission-prompts)
  [devcontainer › Restrict network egress](https://code.claude.com/docs/en/devcontainer#restrict-network-egress)
- Check: does every use of `--dangerously-skip-permissions` or `bypassPermissions` run inside a container, a VM or the
  sandbox runtime, with network egress restricted or blocked, on Linux and macOS as a non-root user, and in a dev
  container only for a trusted repository?

## Isolation matches what the run is exposed to

- Isolating Claude Code "limits which files a session can change and what it can reach on the network. This matters
  most when you let Claude work with fewer permission prompts or run it unattended."
  [sandbox-environments › Choose a sandbox environment](https://code.claude.com/docs/en/sandbox-environments#page-title)
- "Match your goal to a row below, then read the detail section that follows."

  | You want to | Start with |
  | :- | :- |
  | Reduce permission prompts outside [auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode) on your own machine | The [sandboxed Bash tool](https://code.claude.com/docs/en/sandboxing) in auto-allow mode, configured with `/sandbox` |
  | Let Claude work unattended with `--dangerously-skip-permissions` or auto mode | The preconfigured [dev container](https://code.claude.com/docs/en/devcontainer), any container or VM, or the [sandbox runtime](https://code.claude.com/docs/en/sandbox-environments#sandbox-runtime) |
  | Isolate MCP servers and hooks as well as Bash, without Docker | The sandbox runtime |
  | Standardize a sandboxed environment across a team | The preconfigured [dev container](https://code.claude.com/docs/en/devcontainer), copied into your repository |
  | Require isolation for every developer in your organization | [Enforce isolation across an organization](https://code.claude.com/docs/en/sandbox-environments#enforce-isolation-across-an-organization) |
  | Work on a native Windows host | A container or VM, or run the Bash sandbox inside WSL2 |

  [sandbox-environments › Choose an approach](https://code.claude.com/docs/en/sandbox-environments#choose-an-approach)
- Auto mode "replaces the prompt with a classifier that reviews actions. The classifier is a per-action control, not
  an isolation boundary, so an isolation boundary still adds defense in depth for unattended runs, and is not
  required the way it is for `--dangerously-skip-permissions`." The sandboxed Bash tool "on its own constrains only
  shell commands, so it is not sufficient for fully unattended runs in either mode. You can layer approaches: running
  the sandboxed Bash tool inside a container or VM gives you OS-level command restrictions on top of the outer
  environment boundary."
  [sandbox-environments › How isolation relates to permission modes](https://code.claude.com/docs/en/sandbox-environments#how-isolation-relates-to-permission-modes)
- The sandboxed Bash tool isolates "Bash, PowerShell, and Monitor tool commands and their child processes"; "Built-in
  file tools, MCP servers, and hooks still run directly on your host. The sandbox runtime and your own container or VM
  put the whole Claude Code process inside the isolation boundary, so file tools, MCP servers, and hooks are restricted
  too."
  [sandbox-environments › Compare sandboxing approaches](https://code.claude.com/docs/en/sandbox-environments#compare-sandboxing-approaches)
- "Bash sandboxing isn't a security boundary. Anyone who can choose the commands Claude runs, for example through a
  malicious repository, can get around it. One way is to have Claude rerun a command outside the sandbox. To limit what
  Claude Code itself can reach, run it in a container or virtual machine."
  [sandboxing › Bash sandboxing overview](https://code.claude.com/docs/en/sandboxing#page-title)
- A virtual machine: "Use this approach when your security policy requires kernel-level separation between the agent
  and the host, or when no host-level approach meets your compliance requirements."
  [sandbox-environments › Virtual machine](https://code.claude.com/docs/en/sandbox-environments#virtual-machine)
- For working with untrusted content: "Use virtual machines (VMs) to run scripts and make tool calls, especially when
  interacting with external web services".
  [security › Additional safeguards](https://code.claude.com/docs/en/security#additional-safeguards)
- For working with sensitive code: "For additional isolation, run the whole Claude Code (local mode) process inside
  the sandbox runtime or a dev container".
  [security › Working with sensitive code](https://code.claude.com/docs/en/security#working-with-sensitive-code)
- Check: does the isolation match the Choose an approach row for the goal, where one fits, with auto mode's row read as
  defence in depth rather than a requirement; is a fully unattended run inside a container, a VM or the sandbox runtime
  rather than the sandboxed Bash tool alone; and is a setup that must limit what Claude Code itself can reach inside a
  container or VM?

## A container or sandbox runtime keeps secrets out and writes narrow

- "With any approach, a session that can reach the network can leak data Claude can read. A session that can write to
  your project directory can change the code in it." "Isolation also does not change what is sent to the model. Your
  prompts and the files Claude reads are transmitted to the Anthropic API or your configured provider with or without
  a sandbox."
  [sandbox-environments › Compare sandboxing approaches](https://code.claude.com/docs/en/sandbox-environments#compare-sandboxing-approaches)
- For a dev container: "Avoid mounting host secrets such as `~/.ssh` or cloud credential files into the container;
  prefer repository-scoped or short-lived tokens."
  [devcontainer › Development containers](https://code.claude.com/docs/en/devcontainer#page-title)
- For a custom container, "The same checklist applies as for any container you operate: review what is mounted
  writable, what credentials and tokens are reachable inside it, and what the network egress policy allows."
  [sandbox-environments › Custom container](https://code.claude.com/docs/en/sandbox-environments#custom-container)
- For the sandbox runtime, allow write access to at least your project directory, Claude Code's configuration paths
  `~/.claude` and `~/.claude.json`, and the directory where Claude Code writes runtime files, which unless you set
  `CLAUDE_CODE_TMPDIR` is `/tmp` on Linux and WSL2 and `/private/tmp` on macOS ("`/tmp` is a symlink to that
  directory, and Seatbelt checks the resolved path"). "On Linux and WSL2, the runtime applies write grants only to
  paths that already exist. In a fresh environment, create Claude Code's configuration paths before the first
  launch." Allow `api.anthropic.com` or your provider's endpoint; on a third-party provider keep `api.anthropic.com`
  as well, because the WebFetch domain safety check still calls it by default unless you set
  `skipWebFetchPreflight: true`. Allow `claude.ai` and `platform.claude.com`, which OAuth sign-in and token refresh
  require. Install the runtime "globally, under a prefix outside every path you allow writes to".
  [sandbox-environments › Set up and launch the runtime](https://code.claude.com/docs/en/sandbox-environments#set-up-and-launch-the-runtime)
- "`denyWrite` takes precedence over `allowWrite`."
  [sandbox-environments › What the runtime blocks on its own](https://code.claude.com/docs/en/sandbox-environments#what-the-runtime-blocks-on-its-own)
- If `~/.srt-settings.json` doesn't exist and you don't pass `--settings`, the runtime starts anyway, blocks network
  access and confines writes to built-in runtime paths: "Don't take a clean start as proof your settings loaded."
  "Your write grants still include other paths Claude Code loads configuration from, so deny those with `denyWrite`. A
  sandboxed session that can write them can persist hooks, permission rules, or MCP servers that run unsandboxed the
  next time you launch Claude Code."
  [sandbox-environments › What the runtime blocks on its own](https://code.claude.com/docs/en/sandbox-environments#what-the-runtime-blocks-on-its-own)
- "On Linux and WSL2, the runtime builds the deny list once at launch", and it "does not cover anything the session
  creates later, such as `git init`, `git clone`, or scaffolding."
  [sandbox-environments › What the runtime blocks on its own](https://code.claude.com/docs/en/sandbox-environments#what-the-runtime-blocks-on-its-own)
- After unattended runs, "Review the paths you kept writable. On Linux and WSL2, also review anything the session
  created."
  [sandbox-environments › After unattended runs](https://code.claude.com/docs/en/sandbox-environments#after-unattended-runs)
- Check: does a dev container mount no host secrets such as `~/.ssh` or cloud credential files, are a custom container's
  writable mounts, reachable credentials and egress policy limited to what the run needs, and does a sandbox runtime
  setup grant writes to at least the project directory, `~/.claude`, `~/.claude.json` and the runtime directory
  (`CLAUDE_CODE_TMPDIR`, else `/tmp` on Linux and WSL2 and `/private/tmp` on macOS), with those paths existing before
  launch on Linux and WSL2, allow `api.anthropic.com` or its provider's endpoint (both, on a third-party provider,
  unless `skipWebFetchPreflight` is `true`) and `claude.ai` and `platform.claude.com`, deny writes to the other
  configuration paths its grants include, and install the runtime outside every writable path?

## A Bash sandbox that must hold runs in strict mode and doesn't fall back

- "By default Claude can still ask to retry a blocked command outside the sandbox, and that request goes through the
  normal permission flow. Strict sandbox mode, in the `/sandbox` **Overrides** tab, turns that retry off."
  [best-practices › Limit access with permission rules and the sandbox](https://code.claude.com/docs/en/best-practices#limit-access-with-permission-rules-and-the-sandbox)
- The documentation lists the sandbox in strict mode among the deterministic controls for what Claude can touch, with
  deny rules and managed settings; auto mode's classifier is the non-deterministic one. Strict mode doesn't make Bash
  sandboxing a security boundary, as "Isolation matches what the run is exposed to" states.
  [best-practices › Deterministic and non-deterministic instructions](https://code.claude.com/docs/en/best-practices#deterministic-and-non-deterministic-instructions)
- "To keep these retries inside the sandbox, turn on strict sandbox mode with the **Strict sandbox mode** option on the
  **Overrides** tab of `/sandbox`. Commands you exclude and commands you type after `!` can still run outside it. To
  set strict sandbox mode in a settings file, set `sandbox.allowUnsandboxedCommands` to `false` in
  `~/.claude/settings.json`."
  [sandbox-setup › Turn off unsandboxed retries](https://code.claude.com/docs/en/sandbox-setup#turn-off-the-retry-with-strict-sandbox-mode)
- For `sandbox.allowUnsandboxedCommands`, "If you set `false` in user settings, `--settings`, or managed settings, it
  overrides a project's `true`." With `false`, "While the sandbox is running, commands that Claude runs are then
  sandboxed unless they match an `excludedCommands` entry".
  [settings-reference › `sandbox.allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands)
- The example managed policy sets both keys. Its table "shows what each key in the example policy does once you deploy
  it":

  | Key | Result |
  | - | - |
  | `failIfUnavailable` | Claude Code exits when sandboxing fails its startup check, such as with a missing package, and [refuses sandboxed commands](https://code.claude.com/docs/en/sandbox-troubleshooting#commands-refused-with-sandbox-is-required) if sandboxing fails later in the session. After a later failure, excluded commands and commands a developer types [after `!`](https://code.claude.com/docs/en/interactive-mode#shell-mode-with-prefix) can run. |
  | [`allowUnsandboxedCommands`](https://code.claude.com/docs/en/settings-reference#sandbox-allowunsandboxedcommands) | Claude Code ignores Claude's requests to [run a command unsandboxed](https://code.claude.com/docs/en/sandbox-setup#the-unsandboxed-retry-escape-hatch) |

  "If you remove the `failIfUnavailable` key from the example, Claude Code runs Bash commands unsandboxed when
  sandboxing fails its startup check."
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)
- "On Windows, Bash sandboxing runs only in WSL2. If your policy sets the `sandbox.enabled` and
  `sandbox.failIfUnavailable` keys to `true`, Claude Code exits at startup on native Windows."
  [sandbox-admin-config › Choose a rollout option for Windows computers](https://code.claude.com/docs/en/sandbox-admin-config#plan-for-native-windows)
- For one person: "By default, Claude's commands run outside the sandbox when sandboxing is unavailable". "To make
  Claude Code refuse to start in that case, set `sandbox.failIfUnavailable` to `true` in `~/.claude/settings.json`."
  [sandbox-setup › Require a working sandbox](https://code.claude.com/docs/en/sandbox-setup#require-a-working-sandbox)
- Check: where a Bash sandbox must keep Claude's commands inside it, is `sandbox.enabled` `true` and
  `allowUnsandboxedCommands` `false` in the settings in effect, with no `excludedCommands` entry for a command that must
  stay sandboxed, and, where it must not fall back to running unsandboxed, `failIfUnavailable` `true` on macOS, Linux
  and WSL2 hosts?

## A Bash sandbox keeps its exceptions narrow

- "A command can send anything it reads to a host you allow, so avoid broad hosts such as `github.com`."
  [sandbox-setup › Allow a website or server](https://code.claude.com/docs/en/sandbox-setup#network-isolation)
- For a managed policy: "Keep the `allowedDomains` list to the hosts your developers need, because sandboxed commands
  can send data to any allowed host. The sandbox network proxy filters by hostname, which can leave room for domain
  fronting."
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)
- For `sandbox.filesystem.allowWrite`: "Keep any folder you allow off your `$PATH` and away from shell startup files
  such as `~/.bashrc`. A command could write a program there, and that program could later run outside the sandbox."
  [sandbox-setup › Allow writes to another folder](https://code.claude.com/docs/en/sandbox-setup#allow-writes-to-another-folder)
- On macOS, for `sandbox.network.allowUnixSockets`: "A socket path can grant broad access: allowing
  `/var/run/docker.sock`, for example, lets a sandboxed command control the Docker daemon."
  [settings-reference › `sandbox.network.allowUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowunixsockets)
- On Linux and WSL2, the only key for sockets is `sandbox.network.allowAllUnixSockets`, which lets sandboxed commands
  "connect to every Unix socket, including the Docker socket, which can give control of the host."
  [settings-reference › `sandbox.network.allowAllUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowallunixsockets)
- `enableWeakerNestedSandbox` "reduces security; use it only when the outer container already provides the isolation
  you need."
  [settings-reference › `sandbox.enableWeakerNestedSandbox`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernestedsandbox)
- On macOS, with `allowAppleEvents` on, "sandboxed commands can launch other applications unsandboxed with no user
  prompt."
  [settings-reference › `sandbox.allowAppleEvents`](https://code.claude.com/docs/en/settings-reference#sandbox-allowappleevents)
- On Linux and WSL2, if you set `allowNestedUserNamespaces` to `true`, "you loosen Bash sandboxing: code from a
  sandboxed command can end up running outside the sandbox."
  [settings-reference › `sandbox.allowNestedUserNamespaces`](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces)
- On macOS, for `network.allowMachLookup`: "Tools that communicate over XPC, such as the iOS Simulator or Playwright,
  need their services listed here. Sandboxed commands can reach outside the sandbox to each service that you list, and
  the sandbox doesn't confine what those services do for those commands."
  [settings-reference › `sandbox.network.allowMachLookup`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowmachlookup)
- Before you add a program that fails inside the sandbox to `sandbox.excludedCommands`: "First, try allowing the
  folders and hosts that the program needs, because that keeps the command sandboxed." For a program you do exclude:
  "Claude can edit a script or Docker Compose file first, then run it unsandboxed. Keep each pattern as narrow as the
  program allows."
  [sandbox-setup › Run a program outside the sandbox](https://code.claude.com/docs/en/sandbox-setup#run-commands-outside-the-sandbox-with-excludedcommands)
- "A sandboxed command can write to parts of your repository's `.git` folder. If it plants malicious files there, git
  may write files or run programs outside the sandbox the next time you, Claude Code, or CI runs git." "To lower this
  risk, use auto mode with the regular permissions sandbox mode, or block writes to the `.git` folder. In a linked
  worktree, block the main repository's `.git` folder. If you block writes, git commands that write, such as `git
  commit`, fail inside the sandbox."
  [sandbox-reference › Git data written inside the sandbox](https://code.claude.com/docs/en/sandbox-reference#git-data)
- Check: does the sandbox configuration allow no broad host such as `github.com`, no write folder on `$PATH` or holding
  a shell startup file, and no socket access that gives control of the host, such as `/var/run/docker.sock` or
  `network.allowAllUnixSockets`, unless a program needs it; allow a folder or host rather than add an `excludedCommands`
  entry where that is all a program needs, and keep each `excludedCommands` pattern as narrow as the program allows;
  list `network.allowMachLookup` entries only for the services of tools that communicate over XPC; set
  `allowAppleEvents` or `allowNestedUserNamespaces` only where a program the setup runs needs it, and
  `enableWeakerNestedSandbox` only where an outer container provides the isolation; and, where the setup must lower the
  risk of a command planting files in `.git`, use auto mode with the regular permissions sandbox mode, or block writes
  to `.git` and accept that `git commit` then fails inside the sandbox?

## Routine auto mode blocks are taught to the classifier, not approved each time

- "The opposite problem is the classifier repeatedly stopping something that's routine in your setup. Rather than
  approving it manually every time, add it to `autoMode.allow` or describe your trusted infrastructure in the auto
  mode configuration. It's plain English rather than patterns, and `/auto-mode-setup` can draft the `environment` part
  for you from your project and recent sessions":

  ```json
  {
    "autoMode": {
      "environment": [
        "$defaults",
        "Source control: github.com/example-org and every repo under it"
      ],
      "allow": [
        "$defaults",
        "Deploying to the staging namespace is fine, it's isolated from production and resets nightly"
      ]
    }
  }
  ```

  The example is a `~/.claude/settings.json`. "Keep `"$defaults"` in every list you set, because without it your
  entries can replace that list's built-in rules instead of adding to them. You can lose the built-in context in
  `environment`, the exceptions in `allow`, and the blocks on force pushes and production deploys in `soft_deny`."
  "The `autoMode` block also has to live in
  `~/.claude/settings.json` rather than the project, because the classifier ignores `autoMode` in project settings."
  [best-practices › Change the permission mode](https://code.claude.com/docs/en/best-practices#change-the-permission-mode)
- For a call the classifier judged unsafe, shown by a `Blocked by auto mode` line, "try an environment entry, an
  `allow` rule, or a retry": a destination Claude needs throughout the task, such as a package registry, an internal
  domain, or a repository host, goes in `autoMode.environment`; a command you want allowed from now on is an `allow`
  rule; for a one-off action you did intend, state that intent in your next message and let Claude retry.
  [auto-mode-config › Fix a denial with an allow rule, an environment entry, or a retry](https://code.claude.com/docs/en/auto-mode-config#fix-a-denial-with-an-allow-rule-an-environment-entry-or-a-retry)
- "For most organizations, `autoMode.environment` is the only field you need to set." "Start with the defaults and
  add your source control org and key internal services. Add trusted domains and cloud buckets next. Fill the rest as
  blocks come up."
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)
- "The classifier reads the CLAUDE.md content that loads at launch. Files that load on demand, such as a CLAUDE.md in
  a subdirectory of your working directory or a path-scoped rule, aren't added to that content when they load. Put an
  instruction like "never force push" in your project-root CLAUDE.md to steer both Claude and the classifier." It
  reads `autoMode` from these scopes:

  | Scope | File | Use for |
  | :- | :- | :- |
  | One developer | `~/.claude/settings.json` | Personal trusted infrastructure |
  | Organization-wide | [Managed settings](https://code.claude.com/docs/en/server-managed-settings) | Trusted infrastructure distributed to all developers |
  | `--settings` flag or Agent SDK | Inline JSON | Per-invocation overrides for automation |

  "The classifier doesn't read `autoMode` from project settings in `.claude/settings.json` or
  `.claude/settings.local.json`", because a checked-in repo or a build step could otherwise inject its own allow rules.
  "Because allow rules act as exceptions to soft block rules inside the classifier, a developer-added `allow` entry can
  override an organization `soft_deny` entry: the combination is additive, not a hard policy boundary."
  [auto-mode-config › Where the classifier reads configuration](https://code.claude.com/docs/en/auto-mode-config#where-the-classifier-reads-configuration)
- "Include `"$defaults"` in every list you set, so you don't lose any built-in rules it holds." "`hard_deny` rules
  block first. User intent and `allow` exceptions don't apply."
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- When you accept an `/auto-mode-setup` draft: "If you chose to add to the `environment` list in
  `~/.claude/settings.json`, you keep any `"$defaults"` entry in it. If you chose to replace that list, you lose that
  entry, so add `"$defaults"` back if you want the default entries".
  [auto-mode-config › Review and save the draft](https://code.claude.com/docs/en/auto-mode-config#review-and-save-the-draft)
- Check: is a destination the classifier keeps blocking in `autoMode.environment` and a command to allow from now on
  in `autoMode.allow`, in `~/.claude/settings.json`, managed settings or a `--settings` file and not the project's
  settings files, with `"$defaults"` in every `autoMode` list the file sets?

## Shell allow rules for auto mode leave risky arguments to the classifier

- In auto mode, narrow Bash and PowerShell allow rules such as `Bash(npm test)` stay in effect by default. "A narrow
  rule can still let a destructive argument through without the classifier seeing it, for example a script path or flag
  the rule's prefix didn't anticipate." "Set `autoMode.classifyAllShell` to `true` to suspend your Bash and PowerShell
  allow rules while auto mode is active". Commands that only an allow rule would have approved then "take longer,
  because each waits for a classifier decision."
  [auto-mode-config › Suspend shell allow rules](https://code.claude.com/docs/en/auto-mode-config#route-all-shell-commands-through-the-classifier)
- Check: in a setup that runs in auto mode, does each Bash or PowerShell allow rule leave no room for a destructive
  argument, or is `autoMode.classifyAllShell` `true`?

## Frequent read-only prompts in Manual mode go on an allowlist

- In Manual mode, "you approve every edit and every command that isn't read-only yourself. Safe, but after the tenth
  prompt you start approving without reading, and nothing moves while you're away from the keyboard." "If Manual then
  asks too often, `/fewer-permission-prompts` scans your recent transcripts for common read-only Bash and MCP calls and
  adds them to an allowlist in `.claude/settings.json`."
  [best-practices › Change the permission mode](https://code.claude.com/docs/en/best-practices#change-the-permission-mode)
- `/doctor` checks **Permissions**: "an offer to make auto mode your default permission mode and to pre-approve
  read-only commands that keep getting denied".
  [skills › Check your setup with /doctor](https://code.claude.com/docs/en/skills#check-your-setup-with-/doctor)
- Check: for a setup used in Manual mode, are the read-only Bash and MCP calls its sessions make often, such as those
  `/fewer-permission-prompts` proposes, on an allowlist?

## A permission rule lives in the scope of the people it applies to

- "Where a rule lives decides who it applies to." `.claude/settings.local.json` and `~/.claude/settings.json` "are
  yours alone. When you select **Yes, and don't ask again** for a command, Claude Code saves that rule to the local
  file." `.claude/settings.json` belongs to the repo: "Once you commit them, they apply to everyone who works in the
  repo. Its deny rules apply right away. Its `allow` rules wait until each person accepts the trust dialog for that
  folder". Managed settings belong to the organisation, and "they're the place for a security team's
  policy"; "Organisation policy uses the managed control that covers it" says which key.
  [best-practices › Choose who a rule applies to](https://code.claude.com/docs/en/best-practices#choose-who-a-rule-applies-to)
- `.claude/settings.local.json` "is normally your own file, so Claude Code applies its allow rules and additional
  directories without the trust step. When the file is tracked in git, or `.claude` is a symlink, Claude Code treats
  it as repository-supplied instead and holds its rules until you trust the folder." It runs git to tell the two apart
  only once you've trusted the folder or in a `-p` or SDK session; until then, outside your configuration home, it
  "holds the file's rules like project settings".
  [permissions › When your local settings file needs trust](https://code.claude.com/docs/en/permissions#when-your-local-settings-file-needs-trust)
- "Claude Code shows the trust dialog in interactive terminal sessions, but not in `claude -p` or SDK sessions", so in
  a folder never trusted, `permissions.allow` rules and `additionalDirectories` in `.claude/settings.json`
  are "Not used. Claude Code prints a `this workspace has not been trusted` warning to stderr".
  [permissions › Project allow rules and workspace trust](https://code.claude.com/docs/en/permissions#project-allow-rules-and-workspace-trust)
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)
- "Share approved permission configurations through version control".
  [security › Team security](https://code.claude.com/docs/en/security#team-security)
- Check: is each permission rule in the file that matches who it is for: one person's in an untracked
  `.claude/settings.local.json` (not under a symlinked `.claude`) or `~/.claude/settings.json`, the team's committed in
  `.claude/settings.json`, with a security team's policy in managed settings, and are allow rules and
  `additionalDirectories` entries a `claude -p` run or SDK session needs in a folder never trusted not left only in the
  project's `.claude/settings.json`?

## Sensitive repositories have project-specific permission settings

- "Use project-specific permission settings for sensitive repositories".
  [security › Working with sensitive code](https://code.claude.com/docs/en/security#working-with-sensitive-code)
- Check: does a sensitive repository have project-specific permission settings?

## Organisation policy uses the managed control that covers it

- "Managed settings can lock down tools, turn on sandboxing, restrict MCP servers and plugin sources, and control which
  hooks run. Each row is a control surface with the setting keys that drive it."

  | Control | What it does | Key settings |
  | :- | :- | :- |
  | [Permission rules](https://code.claude.com/docs/en/permissions) | Allow, ask, or deny specific tools and commands | `permissions.allow`, `permissions.deny` |
  | [Permission lockdown](https://code.claude.com/docs/en/permissions#managed-only-settings) | Limit which [permission rules](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly) from developers' settings apply. Disable `--dangerously-skip-permissions` | `allowManagedPermissionRulesOnly`, `permissions.disableBypassPermissionsMode` |
  | [Starting permission mode](https://code.claude.com/docs/en/permission-modes#which-mode-a-session-starts-in) | Choose the permission mode your developers' terminal sessions start in instead of the built-in starting permission mode, or remove auto mode. [Switch permission modes](https://code.claude.com/docs/en/permission-modes#switch-permission-modes) lists when the VS Code extension reads a `defaultMode` you set | `permissions.defaultMode`, `permissions.disableAutoMode` |
  | [Sandboxing](https://code.claude.com/docs/en/sandboxing) | OS-level filesystem and network isolation with domain allowlists | `sandbox.enabled`, `sandbox.network.allowedDomains` |
  | [Customization lockdown](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization) | Block skills, agents, hooks, and MCP servers from user and project sources. Locking skills also stops the [skills your developers enable on claude.ai](https://code.claude.com/docs/en/skills#where-synced-skills-load) from syncing | `strictPluginOnlyCustomization` |
  | [Hook restrictions](https://code.claude.com/docs/en/settings-reference#allowmanagedhooksonly) | Restrict which hooks run and restrict HTTP hook URLs; see [what runs under `allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly) for the full effect list | `allowManagedHooksOnly`, `allowedHttpHookUrls` |

  [admin-setup › Decide what to enforce](https://code.claude.com/docs/en/admin-setup#decide-what-to-enforce)
- The HIPAA setup page states what managed settings restrict on a developer's computer, where by default "programs
  that Claude Code starts" (shell commands that Claude runs, hooks and local MCP servers, and programs that a mod
  starts) "can reach the same files and services the developer can." "To limit what runs and which hosts shell
  commands can connect to, set these restrictions in managed settings":

  | To restrict | Setting |
  | :- | :- |
  | Which commands Claude runs | [Permission rules](https://code.claude.com/docs/en/permissions#managed-settings) |
  | Which hosts sandboxed shell commands connect to | [Required Bash sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings), with a [locked list of allowed hosts](https://code.claude.com/docs/en/sandbox-admin-config#keep-developers-from-widening-the-policy) |
  | Hooks and mods that developers and their plugins add | The [`allowManagedHooksOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedhooksonly) key. Check [what still runs](https://code.claude.com/docs/en/settings-reference#what-runs-under-allowmanagedhooksonly) when it's set |
  | Which MCP servers load | [Managed MCP configuration](https://code.claude.com/docs/en/managed-mcp), such as an allowlist of servers |
  | Where developers install plugins from | [Marketplace allowlist or blocklist](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install) |

  "Blocking a connector or requiring the sandbox leaves gaps such as these": "blocking a connector doesn't block a
  plugin that includes its own server for the same service. To block those, restrict MCP servers in the managed
  settings you install on each computer"; and "hooks, local MCP servers, and mods run outside the sandbox, and by
  default developers can exclude commands from it. Bash sandboxing isn't a security boundary." "To limit anything else
  that runs on a developer's computer, use your device management and firewall tools."
  [hipaa-setup › Restrict what Claude Code can reach from a developer's computer](https://code.claude.com/docs/en/hipaa-setup#restrict-what-claude-code-can-reach-from-a-developer’s-computer)
- Check: is each permission, sandbox, hook or customisation requirement the organisation must enforce set in managed
  settings through the key or setting the tables name?

## Managed policy that must hold comes from an OS-protected source

- "If your devices are enrolled in an MDM or endpoint management solution, endpoint-managed settings provide stronger
  security guarantees because the settings file can be protected from user modification at the OS level.
  Endpoint-managed settings don't reach cloud sessions in Anthropic-hosted environments, so organizations whose
  developers run cloud sessions should configure server-managed settings as well."

  | Approach | Best for |
  | :- | :- |
  | **Server-managed settings** | Organizations without MDM, or users on unmanaged devices |
  | **[Endpoint-managed settings](https://code.claude.com/docs/en/managed-settings#delivery-mechanisms)** | Organizations with MDM or endpoint management |

  [server-managed-settings › Choose between server-managed and endpoint-managed settings](https://code.claude.com/docs/en/server-managed-settings#choose-between-server-managed-and-endpoint-managed-settings)
- "Server-managed settings provide centralized policy enforcement, but they operate as a client-side control, not a
  security boundary. On unmanaged devices, a user doesn't need admin or sudo access to bypass them." When a user
  configures a third-party model provider, "Server-managed settings are bypassed". "For stronger enforcement
  guarantees, use endpoint-managed settings on devices enrolled in an MDM solution."
  [server-managed-settings › Security considerations](https://code.claude.com/docs/en/server-managed-settings#security-considerations)
- "Delivery through the claude.ai admin console requires a Claude for Teams or Enterprise plan." Deployments on Amazon
  Bedrock, Google Cloud's Agent Platform, or Microsoft Foundry "can get the same remote delivery by running a Claude
  apps gateway, or use one of the file-based or OS-level mechanisms instead." "If your organization mixes providers,
  configure server-managed settings for claude.ai users plus a file-based or plist/registry fallback so other users
  still receive managed policy." "The plist and HKLM registry locations work with any provider and resist tampering
  because they require admin privileges to write. The Windows user registry at HKCU is writable without elevation, so
  treat it as a convenience default rather than an enforcement channel."
  [admin-setup › Decide how settings reach devices](https://code.claude.com/docs/en/admin-setup#decide-how-settings-reach-devices)
- In a dev container, a Dockerfile step can copy `managed-settings.json` into place, but "Because the Dockerfile lives
  in the repository, anyone with write access can change or remove this step. To keep policy out of the repository,
  deliver managed settings through server-managed settings instead."
  [devcontainer › Enforce organization policy](https://code.claude.com/docs/en/devcontainer#enforce-organization-policy)
- "On WSL, `/etc/claude-code` is user-writable as well."
  [managed-settings › When an admin document counts as present](https://code.claude.com/docs/en/managed-settings#present-admin-documents)
  "By default, WSL reads only the Linux file path at `/etc/claude-code`. To extend your Windows registry and
  `C:\Program Files\ClaudeCode` policy to WSL on the same machine, set `wslInheritsWindowsSettings: true` in either of
  those admin-only Windows sources."
  [admin-setup › Decide how settings reach devices](https://code.claude.com/docs/en/admin-setup#decide-how-settings-reach-devices)
- Check: is policy that must hold against developers delivered through MDM, the plist or HKLM registry, or a managed
  file the OS protects from user writes (on WSL, the Windows sources through `wslInheritsWindowsSettings`, not
  `/etc/claude-code`), not HKCU, a file a repository's Dockerfile installs, or, on devices enrolled in MDM,
  server-managed settings alone; where developers run cloud sessions in Anthropic-hosted environments, is it in
  server-managed settings too, where the plan or a gateway allows; and where the organisation mixes providers and uses
  server-managed settings, do the other users get it from a file-based or plist/registry source?

## Required isolation is enforced, not only committed

- Dev containers: "commit the example dev container to your repositories to standardize the environment across a team.
  This is a convention rather than an enforcement boundary, because Claude Code does not require a container. If
  developers should not be able to run Claude Code outside it, enforce that with your organization's device
  management or software allowlisting tools." Custom containers and VMs: "distribute Claude Code through the approved
  image and use your organization's device management or software allowlisting tools to prevent installation outside
  it."
  [sandbox-environments › Enforce isolation across an organization](https://code.claude.com/docs/en/sandbox-environments#enforce-isolation-across-an-organization)
- For the built-in Bash sandbox: "Deliver the `sandbox` settings keys through managed settings, either as a file
  managed by your MDM or from claude.ai as server-managed settings. Start from the example sandbox policy."
  [sandbox-environments › Enforce isolation across an organization](https://code.claude.com/docs/en/sandbox-environments#enforce-isolation-across-an-organization)
- The example policy "requires Bash sandboxing, sets a managed list of allowed hosts, and denies two credential paths
  and one environment variable. Replace the hosts and credential entries with your own." It sets `enabled` to `true`
  with the two keys covered under "A Bash sandbox that must hold runs in strict mode and doesn't fall back",
  `autoAllowBashIfSandboxed` and each key in the last row of the lock table to `false`,
  `network.allowManagedDomainsOnly` to `true` with an `allowedDomains` list, and `credentials` entries with `"mode":
  "deny"` for `~/.aws/credentials`, `~/.ssh` and `GITHUB_TOKEN`. For `credentials`: "The sandbox blocks reads of the
  listed paths, and Claude Code removes the listed variables from the environment it starts sandboxed commands with.
  If you deny `~/.ssh`, git over SSH can fail in sandboxed commands."
  [sandbox-admin-config › Deploy a Bash sandboxing policy](https://code.claude.com/docs/en/sandbox-admin-config#enforce-sandboxing-with-managed-settings)
- Because a policy with `sandbox.enabled` and `sandbox.failIfUnavailable` `true` makes Claude Code exit at startup on
  native Windows, "Before you deploy the policy, handle Windows computers in one of the following ways": move
  developers to WSL2 ("If you use server-managed settings, pick this option, because those settings reach native
  Windows computers too"), or skip Windows computers: "deliver the policy through MDM or a `managed-settings.json` file
  to macOS and Linux computers only". "If you change the `failIfUnavailable` key to `false` or remove it, Claude Code
  starts on native Windows but can't sandbox commands", and Bash tool commands run unsandboxed.
  [sandbox-admin-config › Choose a rollout option for Windows computers](https://code.claude.com/docs/en/sandbox-admin-config#plan-for-native-windows)
- "Developers can loosen Bash sandboxing in `~/.claude/settings.json` or with the `--settings` flag. This table lists
  settings you can lock against developer changes, with keys named by their path in the `sandbox` object":

  | Setting | How to lock it in managed settings |
  | - | - |
  | `network.allowedDomains`, `WebFetch(domain:...)` allow rules, [`network.httpProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-httpproxyport), [`network.socksProxyPort`](https://code.claude.com/docs/en/settings-reference#sandbox-network-socksproxyport) | Set `network.allowManagedDomainsOnly` to `true`. Otherwise, traffic a developer sends through their own proxy port skips your managed allowed and denied domains. |
  | [`filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread) | Set [`filesystem.allowManagedReadPathsOnly`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowmanagedreadpathsonly) to `true` |
  | [`credentials.preset`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-preset) | Set the key to `"standard"`. Developers can still open a location that's [hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default), such as with a `filesystem.allowRead` entry. [Some Claude Desktop sessions](https://code.claude.com/docs/en/sandbox-reference#hidden-credentials-in-claude-desktop) ignore the key, so add managed `deny` entries for the locations to hide there. |
  | [`filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled), [`enableWeakerNestedSandbox`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernestedsandbox), [`enableWeakerNetworkIsolation`](https://code.claude.com/docs/en/settings-reference#sandbox-enableweakernetworkisolation), [`allowAppleEvents`](https://code.claude.com/docs/en/settings-reference#sandbox-allowappleevents), [`allowNestedUserNamespaces`](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces), [`allowNewRepositories`](https://code.claude.com/docs/en/settings-reference#sandbox-allownewrepositories), [`network.allowAllUnixSockets`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowallunixsockets), [`network.allowLocalBinding`](https://code.claude.com/docs/en/settings-reference#sandbox-network-allowlocalbinding) | Set each key to `false` |

  "Developers can add entries to the following keys, on top of your managed entries": `excludedCommands`,
  `filesystem.allowWrite`, `filesystem.ask`, `network.allowUnixSockets`, `network.allowMachLookup` and
  `ignoreViolations`. "Developers can also add paths that sandboxed commands can write to with `Edit` allow rules, the
  `permissions.additionalDirectories` setting, and the `--add-dir` flag."
  [sandbox-admin-config › Limit which sandbox settings developers can change](https://code.claude.com/docs/en/sandbox-admin-config#keep-developers-from-widening-the-policy)
- With `sandbox.enabled` `true` in managed settings and either `sandbox.network.allowManagedDomainsOnly` `true` or
  `sandbox.allowUnsandboxedCommands` `false`, as in the example policy, Claude Code ignores entries in a repository's
  `.claude/settings.json` and `.claude/settings.local.json` that loosen Bash sandboxing, such as `excludedCommands`,
  `allowedDomains` and `allowWrite` entries. "If a repository needs one of these entries, move the entry to managed
  settings. Developers might see no notice when Claude Code ignores a repository entry." "Claude Code still applies a
  repository's deny entries and its `autoAllowBashIfSandboxed` value. To control auto-allow, set the
  `autoAllowBashIfSandboxed` key in your policy."
  [sandbox-admin-config › Limit how a repository can loosen Bash sandboxing](https://code.claude.com/docs/en/sandbox-admin-config#repository-settings-under-an-admin-required-sandbox)
- Check: where every developer must run isolated, is the chosen approach enforced: for the Bash sandbox, managed
  `sandbox` keys with `enabled` `true` and strict mode as "A Bash sandbox that must hold runs in strict mode and
  doesn't fall back" asks, `allowedDomains` kept to the hosts developers need, each key in the lock table's last row
  `false` unless the organisation needs it, `network.allowManagedDomainsOnly` and `filesystem.allowManagedReadPathsOnly`
  `true` where developers must not widen domains or reads, `autoAllowBashIfSandboxed` set where a repository must not
  choose it, each entry a repository needs moved into managed settings, and native Windows computers moved to WSL2 or
  left out of the delivery; for a container or VM, device management or software allowlisting rather than a committed
  dev container alone?

## HIPAA-ready organisations using Claude Code (local mode) start managed settings from the recommended sample

- Managed settings can "direct developers to sign in with a Claude Enterprise account, to block cloud providers and
  gateways, and to set how many days every computer keeps local session data. The settings apply whether or not the
  HIPAA configuration is in effect." "The settings in this section are a sample that we recommend as a starting
  point. Your organization is responsible for deciding what its own environment needs and for confirming that its
  configuration meets those needs." The sample sets four keys:

  ```json
  {
    "forceLoginMethod": "claudeai",
    "forceLoginOrgUUID": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
    "allowedProviders": ["anthropic"],
    "cleanupPeriodDays": 30
  }
  ```

  "If developers will run cloud sessions, have an Owner set their policy in server-managed settings, because managed
  settings that you deploy to computers don't reach cloud sessions. Include the keys from your managed settings file."
  [hipaa-setup › Deploy managed settings](https://code.claude.com/docs/en/hipaa-setup#deploy-managed-settings)
- What to set each key to and what Claude Code enforces:

  | Key | Set it to | What Claude Code enforces |
  | :- | :- | :- |
  | [`forceLoginMethod`](https://code.claude.com/docs/en/settings-reference#forceloginmethod) | `"claudeai"` | Claude Code directs developers to claude.ai sign-in instead of Claude Console |
  | [`forceLoginOrgUUID`](https://code.claude.com/docs/en/settings-reference#forceloginorguuid) | Your organization ID, which an [Owner](https://code.claude.com/docs/en/server-managed-settings#access-control) can copy from claude.ai admin settings | Claude Code exits at startup when the claude.ai sign-in belongs to another organization |
  | [`allowedProviders`](https://code.claude.com/docs/en/settings-reference#allowedproviders) | `["anthropic"]` | Claude Code refuses to start on a cloud provider or a gateway |
  | [`cleanupPeriodDays`](https://code.claude.com/docs/en/settings-reference#cleanupperioddays) | The number of days your records policy lets a computer keep session data | Every computer deletes old session data after the same number of days |

  "Check the `forceLoginOrgUUID` value before you deploy it. If it doesn't match your organization ID, Claude Code exits
  at startup for every developer who signs in with a claude.ai account." "The HIPAA configuration doesn't limit
  `cleanupPeriodDays`, so a developer can raise it in their own settings. When you set it in managed settings, Claude
  Code ignores the developer's value." "With `forceLoginMethod` or `forceLoginOrgUUID` set, Claude Code also refuses
  sessions that authenticate with `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, or `apiKeyHelper`."
  [hipaa-setup › What each key does](https://code.claude.com/docs/en/hipaa-setup#what-each-key-does)
- Even with these keys deployed, some sessions can still run without the HIPAA configuration. `forceLoginOrgUUID`
  checks only claude.ai sign-ins, so Claude Console sign-ins and federation credentials are not checked. And "if your
  organization also uses server-managed settings, have an Owner add the same keys there."
  [hipaa-setup › Sessions the managed settings keys don't block](https://code.claude.com/docs/en/hipaa-setup#sessions-the-managed-settings-keys-don’t-block)
- Check: for a HIPAA-ready organisation using Claude Code (local mode), do its managed settings start from the sample's
  four keys, with `forceLoginOrgUUID` checked against the organisation ID and `cleanupPeriodDays` set to its records
  policy, and the same keys in server-managed settings where it uses them or its developers run cloud sessions?
