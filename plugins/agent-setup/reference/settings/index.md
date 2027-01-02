# Settings reference

What Claude Code does with settings: which files hold them and how they combine, how to write and change them, the
keys they accept, permission rules, permission modes, auto mode, the sandbox and its credential protection, how an
organisation delivers managed settings, and how to find out why a setting doesn't apply.

## Contents

- [Key facts](#key-facts)
- [Topics](#topics)

## Key facts

- A key whose Scope in the settings index isn't `Any file`, such as `User or managed` or `Managed`, never applies
  from a repository's `.claude/settings.json`, apart from a few that a repository file can still switch off;
  `requiredMinimumVersion` and `requiredMaximumVersion` are ignored outside managed settings with no warning.
  See [keys.md › Settings index](keys.md), [keys.md › Managed-only keys with a narrower source](keys.md) and
  [troubleshooting.md › A change is lost or doesn't reach others](troubleshooting.md).
- A project's `permissions.allow` rules and `permissions.additionalDirectories` apply only after the folder's
  workspace trust dialog is accepted, and a `claude -p` run or SDK session never shows that dialog.
  See [permissions.md › Project allow rules and workspace trust](permissions.md).
- `permissions.defaultMode` set to `auto` or `bypassPermissions` doesn't take effect from a project or local settings
  file. With `bypassPermissions` in one of them and no `defaultMode` in another settings file, the session starts in
  Manual mode.
  See [modes.md › Which mode a session starts in](modes.md).
- A Bash rule matches the command as Claude writes it, so `Bash(curl *)` doesn't match `/usr/bin/curl` or
  `sh -c 'curl …'`.
  See [permissions.md › Bash rules](permissions.md).
- A `.claudeignore` file has no effect: block files with `Read` deny rules, which still don't cover subprocesses or
  commands that read files without naming them.
  See [permissions.md › Read and Edit rules](permissions.md).
- Path rules for `Write`, `NotebookEdit`, `Glob` and `Grep` with a path other than `*` are accepted but never match;
  file permissions are checked against `Edit(path)` and `Read(path)` rules.
  See [permissions.md › Read and Edit rules](permissions.md).
- An MCP allow rule with a specifier, added to allow only some of a tool's calls, matches no call; write MCP allow
  rules without a specifier.
  See [permissions.md › MCP rules](permissions.md).
- A `/path` rule anchors at a directory tied to the settings file that defines it: in user settings,
  `Read(/secrets/**)` blocks `~/.claude/secrets/**`, not a directory in your project.
  See [permissions.md › Read and Edit rules](permissions.md).
- In `sandbox.filesystem` paths, `/path` is absolute, unlike in `Read` and `Edit` rules; write `./path` for a
  project-relative path in project settings.
  See [sandbox.md › Sandbox path prefixes](sandbox.md).
- On Linux and WSL2, a wildcard in a sandbox path often matches nothing, with no error: `/**/*.pem` in `denyRead` blocks
  no reads. Write a path that starts with a named directory, such as `/srv/**/*.pem`.
  See [sandbox.md › Sandbox path prefixes](sandbox.md).
- The sandbox hides common credential locations such as `~/.ssh` and `~/.aws` from commands by default, and sandboxed
  commands still prompt unless `sandbox.autoAllowBashIfSandboxed` is `true`.
  See [credentials.md › Credentials hidden by default](credentials.md) and [sandbox.md › Sandbox modes](sandbox.md).
- Project and local settings can't set some variables in their `env` block: Claude Code drops each one, apart from
  a few values that turn telemetry off, and logs a warning you can see with `claude --debug`.
  See [configuring.md › The env key](configuring.md).
- Usage metrics and error reports are turned off with environment variables such as `DISABLE_TELEMETRY`, set in `env`
  or the shell, not with a settings key; only `feedbackSurveyRate` turns something off as a key.
  See [configuring.md › The env key](configuring.md).

## Topics

- [placing.md](placing.md): knowing the settings files, which sources load and how they combine (user, project, local
  and managed scopes, finding and creating the files, sharing with a team, keeping personal settings out of a repository
  and where git and worktrees keep the local file, `--setting-sources` and `--restricted`, precedence, list merging and
  the exceptions to managed precedence, additional directories and the settings they do or don't load, global config
  `~/.claude.json` versus settings files)
  - Settings files and their scopes (19-54)
  - Finding, creating and sharing the files (56-92)
  - The local file in a git repository (94-133)
  - Choosing which sources load (135-163)
  - Precedence (165-188)
  - Lists merge instead of overriding (190-216)
  - Precedence examples (218-237)
  - Exceptions to managed settings precedence (239-278)
  - Additional directories and worktrees (280-312)
  - The global config file (314-327)
  - Not stated by the documentation (329-333)

- [configuring.md](configuring.md): writing and changing settings (file format, `/config`, editing a file, per-session
  flags such as `--settings`, the `env` key and how it meets the shell and env-var precedence, when edits take effect,
  example settings files)
  - Ways to change a setting (18-21)
  - The /config menu (23-57)
  - Editing a settings file (59-89)
  - Changing a setting for one session (91-127)
  - When edits take effect (129-147)
  - The env key (149-309)
  - Environment variables and settings precedence (311-344)
  - Resuming a session (346-354)
  - Example settings files (356-535)

- [keys.md](keys.md): looking up a key (the settings index with each key's scope, and where a feature key's scope is
  narrower than the index shows)
  - Settings index (12-284)
  - Managed-only keys with a narrower source (286-306)
  - User or managed keys (308-323)
  - Any-file keys with a narrower source (325-355)

- [permissions.md](permissions.md): writing permission rules (the permission system, `permissions` and
  `allow`/`ask`/`deny`, rule syntax and wildcards, tool-specific rules for Bash, PowerShell, Read and Edit, WebFetch,
  MCP and Cd, working directories and `additionalDirectories`, `blockReadsOutsideWorkingDirectories` and
  `blockWritesOutsideWorkingDirectories`, which tools need permission, WebSocket watches, project allow rules and
  workspace trust, managed-only permission rules, how permission rules meet the sandbox)
  - How prompts, saved rules and rule order work (29-60)
  - The `permissions` key and its arrays (62-97)
  - Rule syntax and wildcards (99-208)
  - Bash rules (210-264)
  - PowerShell rules (266-287)
  - Read and Edit rules (289-360)
  - Symlinks (362-379)
  - Network paths (381-392)
  - WebFetch rules (394-433)
  - MCP rules (435-467)
  - Cd rules (469-480)
  - Rules for other tools (482-507)
  - Working directories (509-529)
  - Moving the session with `/cd` (531-536)
  - Project allow rules and workspace trust (538-571)
  - Managed-only permission rules (573-587)
  - How permissions meet the sandbox (589-595)
  - Blocking file-tool reads and writes outside the working directories (597-635)
  - Command-line flags (637-641)
  - Not stated by the documentation (643-648)

- [modes.md](modes.md): choosing and setting a permission mode (the modes, `defaultMode`, which mode a session starts
  in, switching, acceptEdits, plan, dontAsk, `denyInsteadOfPrompting`, bypassPermissions and the keys that disable it or
  skip its prompts, protected paths, critical paths and their prompts)
  - The modes (25-90)
  - Which mode a session starts in (92-126)
  - Setting the starting mode (128-223)
  - Switching modes in a session (225-273)
  - acceptEdits (275-302)
  - plan (304-374)
  - dontAsk (376-393)
  - bypassPermissions (395-474)
  - Unattended runs (476-584)
  - Resuming a session (586-636)
  - Protected paths (638-694)
  - Critical paths (696-788)
  - Mounted drive prompt (790-839)
  - Critical-path removals in each mode (841-890)
  - Turning off the critical-path removal prompt (892-945)
  - Remove-Item in PowerShell (947-969)

- [auto-mode.md](auto-mode.md): configuring auto mode (the classifier and its model, what it blocks by default,
  `autoMode` and its environment, block and allow entries, `/auto-mode-setup`, `classifyAllShell`, `disableAutoMode`,
  `useAutoModeDuringPlan`, fallback, reviewing and fixing denials)
  - Availability and the classifier (26-52)
  - Disabling auto mode (54-78)
  - Server-side classifier review (80-171)
  - When Claude Code's own classifier requests end (173-226)
  - The classifier model (228-280)
  - What the classifier blocks and allows by default (282-419)
  - Boundaries and approvals stated in conversation (421-446)
  - When auto mode falls back (448-493)
  - How actions are evaluated (495-566)
  - Where the classifier reads `autoMode` (568-597)
  - Human checkpoints with ask and deny rules (599-629)
  - Define trusted infrastructure (631-737)
  - Generate environment entries with `/auto-mode-setup` (739-795)
  - Override the block and allow rules (797-863)
  - Related settings keys (865-906)
  - The `claude auto-mode` subcommands (908-929)
  - Review and fix denials (931-1011)

- [sandbox.md](sandbox.md): configuring the sandbox (what it restricts and what runs outside it, enabling and platform
  setup, sandbox modes and the unsandboxed retry, filesystem and network settings and path prefixes, excluded commands,
  protected paths, how the sandbox meets permission rules and modes, organisation enforcement and locks, proxies)
  - What the sandbox covers (26-53)
  - What runs outside the sandbox (55-79)
  - Turning it on (81-155)
  - Linux and WSL2 setup (157-188)
  - Sandbox modes (190-241)
  - The unsandboxed retry and strict sandbox mode (243-285)
  - Permission rules and permission modes (287-327)
  - Filesystem settings (329-555)
  - Sandbox path prefixes (557-604)
  - Protected paths (606-614)
  - Disabling filesystem isolation (616-652)
  - Excluded commands (654-708)
  - Network settings (710-908)
  - Proxies (910-949)
  - Enforcing the sandbox for an organisation (951-1061)
  - Repository settings that a policy ignores (1063-1090)
  - Settings for special environments (1092-1162)
  - Not stated by the documentation (1164-1172)

- [credentials.md](credentials.md): protecting credentials from sandboxed commands (the locations hidden by default and
  `preset`, `sandbox.credentials`, masking environment variables and files, AWS re-signing, plaintext injection)
  - Declaring credentials (18-42)
  - Credentials hidden by default (44-77)
  - Scope and trust (79-85)
  - Masking requirements (87-90)
  - Environment variables (92-147)
  - Credential files (149-203)
  - AWS re-signing (205-241)
  - Plaintext injection (243-255)
  - Invalid entries in managed settings (257-261)

- [managed.md](managed.md): delivering organisation-managed settings (managed files and delivery mechanisms,
  server-managed settings and group configurations, how managed sources combine, keys only a managed source can set,
  `policyHelper`, `managedSourcesBehavior`, `parentSettingsBehavior`, approval dialogs, fail-closed startup, checking a
  policy is in force, enterprise keys)
  - Deploy a managed settings file (33-55)
  - Choose a delivery mechanism (57-77)
  - Where and when a policy applies (79-89)
  - Where each mechanism stores the policy (91-109)
  - Split a file-based policy across teams (111-125)
  - How managed sources combine (127-150)
  - Keys read from every admin source (152-185)
  - Login keys (187-192)
  - Compose every managed source (194-222)
  - Compute the policy with a helper program (224-270)
  - Parent settings from an embedding host (272-347)
  - WSL and the Windows policy chain (349-361)
  - Keys only a managed source can set (363-390)
  - Pin endpoints for `allowedProviders` (392-402)
  - Block sideloading (404-414)
  - Server-managed settings (416-487)
  - Fetch and caching (489-540)
  - Fail-closed startup (542-566)
  - Security approval dialogs (568-635)
  - Platform availability (637-652)
  - Check that a policy is in force (654-677)
  - What a developer can change (679-705)
  - Security considerations (707-729)
  - Dev containers (731-740)

- [troubleshooting.md](troubleshooting.md): checking why a setting doesn't apply (confirming what loaded and resolved
  settings, broken files and size limits, `~/.claude.json` errors, Remote Control `--settings` errors, ignored values,
  lost changes, invalid or dropped entries, settings, permission and managed error messages, sandbox failures and their
  fixes)
  - Confirm what loaded (18-54)
  - Settings file errors and warnings (56-205)
  - A value you set is ignored (207-231)
  - A change is lost or doesn't reach others (233-276)
  - Permission rule warnings and errors (278-506)
  - Managed settings: dropped entries and errors (508-798)
  - Auto mode denials (800-888)
  - Sandbox failures (890-1026)
  - Sandbox refusals, locks and leftover files (1028-1108)
