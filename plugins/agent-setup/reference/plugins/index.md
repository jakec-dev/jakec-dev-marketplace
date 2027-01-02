# Plugins reference

How a Claude Code plugin is laid out, tested, published, installed, loaded and controlled, and what goes wrong at each
step.

## Contents

- [Key facts](#key-facts)
- [Stated in other references](#stated-in-other-references)
- [Topics](#topics)

## Key facts

- Only `plugin.json` goes inside `.claude-plugin/`. Components saved there don't load.
  See [creating.md › Plugin layout](creating.md).
- The `version` in `plugin.json` is read before the one in the marketplace entry, and users keep their cached copy until
  the computed version changes, however many commits you push. To let users track commits, leave `version` out of both.
  See [loading.md › Versions](loading.md).
- Setting `enabledPlugins` in a repository doesn't install the plugin: each contributor runs `claude plugin install
  <name>@<marketplace> --scope project`, unless a local marketplace lists it by a relative path.
  See [managed.md › Requiring plugins per repository](managed.md).
- A repository's `extraKnownMarketplaces` entries apply only in a folder the contributor has trusted. In an untrusted
  folder Claude Code ignores them without a message.
  See [managed.md › Requiring plugins per repository](managed.md).
- An installed plugin is usually a cached copy of its own directory, so a script can't reach a file outside it, and a
  component path that resolves outside the plugin is rejected.
  See [loading.md › In-place and copied plugins](loading.md).
- A path in `commands`, `agents`, `outputStyles`, `workflows`, `experimental.themes` or `experimental.monitors` replaces
  the scan of the default directory.
  See [manifest.md › How a key combines with its default location](manifest.md).
- In a marketplace that users add by the URL of its JSON file, an entry whose `source` is a relative path fails at
  install.
  See [releasing.md › Hosting a marketplace](releasing.md).
- Auto-update is off by default for most marketplaces that aren't Anthropic's official ones or from claude.ai, so your
  users stay on an old version until they update or turn it on.
  See [loading.md › Marketplace refresh and auto-update](loading.md).
- After you copy a `.claude/` setup into a plugin, the originals stay loaded beside it, and a hook that is in both
  places runs twice.
  See [creating.md › Convert an existing `.claude/` setup](creating.md).
- Claude Code's permission rules and sandbox cover the tool calls Claude makes, not the code a plugin runs by itself.
  See [installing.md › What an enabled plugin adds and can do](installing.md).

## Stated in other references

These facts belong to another type's reference, in the directory beside this one. Read the section there.

- How a plugin's hooks are laid out, and how the manifest and the entry add to them: `hooks/placing.md › Plugin hooks`
  and `› Plugin manifest and marketplace entry hooks`.
- Where a plugin keeps data that survives an update, and how it installs its own packages: `hooks/placing.md › Plugin
  paths, data and updates`.
- How a hook command names a file in the plugin: `hooks/configuring.md › Plugin options and path placeholders in hook
  commands`.
- What to read in a plugin before you install it: `hooks/excluding.md › Reviewing a plugin's hooks`.
- Why a plugin's hook doesn't load or fire: `hooks/troubleshooting.md › Plugin hooks`.
- Which plugin hooks and monitors run under `allowManagedHooksOnly`, and how to keep developers from editing a
  force-enabled plugin's hooks: `hooks/excluding.md › Restricting hooks to managed ones`.
- Which edits to a skills-directory plugin need `/reload-plugins`: `skills/loading.md › Changes on disk`.
- Why `skillOverrides` doesn't hide a marketplace plugin's skill: `skills/excluding.md › skillOverrides`.
- How a plugin's skills are laid out and named: `skills/placing.md › Plugin skill layout` and `› Command names`.
- What `claude plugin validate` checks in a skill, and its exit codes: `skills/troubleshooting.md › Validate skill
  files`.
- How an eval shows that a skill was used, and which graders don't count toward a score: `skills/troubleshooting.md ›
  Measure a skill with evals`.
- How policy blocks plugins in a skills directory: `skills/excluding.md › Skills-directory plugins`.
- What the cache does with a symlink inside a plugin, by where it leads: `skills/placing.md › Plugin skill layout`.
- Why the path variables are empty in commands Claude runs through the Bash tool, and what skill and agent content write
  instead: `skills/writing.md › Plugin skills`.
- What makes a plugin in a repository's `.claude/skills/` load, and which copy wins a shared name: `skills/placing.md
  › Locations`.
- Which plugins keep `allowed-tools` when only managed permission rules apply: `skills/permissions.md › When only
  managed permission rules apply`.
- When a monitor starts, by its `when` field: `skills/invoking.md › Monitors started by a skill`.
- Which frontmatter fields a plugin's agent ignores: `subagents/frontmatter.md › Plugin agents`.
- How a plugin's agents are named: `subagents/placing.md › Plugin agents`.
- When telemetry shows the real name of a plugin that isn't Anthropic's, and how to hide it: `subagents/observing.md ›
  Seeing subagents in OpenTelemetry`.
- How a folder gets the trust that `extraKnownMarketplaces` needs, also for `claude -p`: `settings/permissions.md ›
  Project allow rules and workspace trust`.
- Why a plugin enabled in an `--add-dir` directory doesn't load: `settings/placing.md › Additional directories and
  worktrees`.
- Why a plugin command succeeds but changes nothing, with `does not load (...), so Claude Code ignores the whole file`:
  `settings/troubleshooting.md › Settings file errors and warnings`.
- Why a `claude plugin` command stops with `Your organization's managed settings need your approval`, and what an
  invalid managed plugin key enforces: `settings/troubleshooting.md › Managed settings: dropped entries and errors`.
- How the plugin keys combine across managed sources: `settings/managed.md › Keys read from every admin source`,
  `› Compose every managed source` and `› Split a file-based policy across teams`.
- Which files can turn off `syncClaudeAiPlugins`: `settings/placing.md › Exceptions to managed settings precedence`.
- Why Claude is prompted or denied when it edits a plugin loaded with `--plugin-dir` or in place from a local
  marketplace: `settings/modes.md › Protected paths`.
- How a plugin ships an MCP server: `mcp/placing.md › Declaring servers in a plugin`.
- Why a deployed `managed-mcp.json` stops a plugin's MCP server: `mcp/managed.md › managed-mcp.json`.
- Why a plugin's MCP server doesn't start: `mcp/troubleshooting.md › Plugin servers`.

## Topics

- [creating.md](creating.md): starting a plugin and working on it without a marketplace: the directory layout, `claude
  plugin init`, `--plugin-dir`, `--plugin-url`, skills-directory plugins, converting a `.claude/` setup, `claude plugin
  validate` and `claude plugin test`
  - What a plugin is
  - Plugin layout
  - A minimal plugin
  - Load a plugin for one session
  - Session-only plugins
  - Load a plugin in every session
  - `claude plugin init`
  - `claude plugin validate`
  - The JSON validation report
  - Advice on the README
  - `claude plugin test`
  - Check a plugin while you develop it
  - Convert an existing `.claude/` setup
  - Share a plugin without a marketplace

- [components.md](components.md): what each component of a plugin needs: skills, commands, agents, hooks, MCP servers,
  LSP servers, executables, themes, output styles and monitors, and the directory for stored data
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

- [manifest.md](manifest.md): writing `plugin.json`: every field, component paths, `userConfig`, the path variables and
  where each resolves, and how the manifest combines with a marketplace entry
  - The manifest file
  - Unrecognised fields and validation
  - Fields
  - Metadata fields
  - Component path forms
  - `commands`
  - `lspServers`
  - `experimental.monitors`
  - Path rules
  - How a key combines with its default location
  - User configuration
  - Referencing a saved value
  - Path variables
  - Standard layout
  - Marketplace entries and the manifest
  - Not stated by the documentation

- [marketplace.md](marketplace.md): writing `marketplace.json`: top-level fields, plugin entries, strict mode, reserved
  names, and what validation reports
  - The marketplace file
  - Top-level fields
  - Reserved marketplace names
  - Plugin entries
  - Entry name and manifest name
  - How an entry combines with plugin.json
  - Strict mode
  - Relative paths and submodules
  - Validating
  - Validation messages
  - Problems validation does not report
  - Testing locally and hosting
  - Not stated by the documentation

- [sources.md](sources.md): where a plugin or a marketplace is fetched from: each source type and its fields, pins,
  private access and `headersHelper`
  - Plugin source types
  - `ref` and `sha` pins
  - Relative paths and bare names
  - Git submodules in the marketplace repository
  - `github`, `url` and `git-subdir` sources
  - `npm` sources
  - `archive` sources
  - `command` sources
  - Marketplace source types
  - Marketplace source fields
  - Sources in settings and policy lists
  - Private git access
  - Users without a git-host account
  - Background auto-update and credentials
  - Headers for archive downloads
  - Writing a `headersHelper` command
  - When a command is skipped or headers are dropped
  - Acceptance of an entry's command
  - When a marketplace `url` source's command runs
  - Not stated by the documentation

- [releasing.md](releasing.md): publishing a plugin and keeping it current: hosting a marketplace, versions, tags,
  release channels, renames and removals, and Anthropic's directory
  - Distribution routes
  - Before a release
  - Publishing from the plugin's own repository
  - Hosting a marketplace
  - Download and extraction limits
  - Files in a hosted marketplace
  - Organisation settings and company rollout
  - How updates reach users
  - Versions
  - Holding users on one version
  - Release channels
  - `claude plugin tag`
  - Earlier compatible releases
  - Changing a command source
  - Renames
  - Removals
  - What a marketplace cannot do
  - Anthropic's directory

- [dependencies.md](dependencies.md): a plugin that needs another plugin: declaring, version constraints, how they
  resolve and install
  - Declaring a dependency
  - Bundles
  - Dependencies in another marketplace
  - Testing with a local dependency
  - Tagging releases that others constrain
  - Dependencies with a non-git source
  - When a dependency installs
  - How a constraint resolves
  - Constraints from several plugins
  - A plugin loaded from claude.ai
  - Removing unneeded dependencies
  - Not stated by the documentation

- [installing.md](installing.md): installing and managing plugins as a user: scopes, adding a marketplace, the `claude
  plugin` and `/plugin` commands, updates, trust and review before an install, and Anthropic's marketplaces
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

- [loading.md](loading.md): what Claude Code loads and when: where a plugin comes from and is enabled, the cache, how a
  version is computed, auto-update, `/reload-plugins`, and name conflicts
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

- [managed.md](managed.md): an organisation's control of plugins: requiring, pre-installing and restricting them, update
  policy, containers and CI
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

- [recommending.md](recommending.md): suggesting a plugin to people who don't have it: `relevance` in an entry and hints
  from a command line tool
  - How relevance suggestions work
  - Writing a `relevance` block
  - Signal matching
  - Validating a `relevance` block
  - Enabling suggestions in managed settings
  - What the user sees from relevance
  - Hints from a command line tool
  - Hint format
  - When the hint prompt appears
  - The hint dialog

- [evaluating.md](evaluating.md): testing a plugin with `claude plugin eval`: cases, graders, fixtures, mocks,
  isolation, CI and results, and its messages
  - What the command does and needs
  - Runs, scores and the baseline
  - `claude plugin eval init`
  - Suite layout
  - `prompt.md`
  - `case.yaml`, fixtures and history
  - Graders
  - MCP mocks
  - Targets and command options
  - Tool grants
  - Trust and what a run can access
  - Isolation
  - CI and exit codes
  - Results
  - Messages and symptoms
  - Not stated by the documentation

- [measuring.md](measuring.md): what a plugin costs in context and whether anyone uses it
  - `claude plugin details`
  - The cost figures
  - Lowering the always-on figure
  - Cost shown before install
  - Who can see a plugin's usage
  - Usage on one user's machine
  - Sources for an organisation
  - Plugin events in OpenTelemetry
  - Which plugin names reach the backend
  - The Analytics API
  - Not stated by the documentation

- [troubleshooting.md](troubleshooting.md): a plugin or marketplace that doesn't add, install, load, update or validate,
  with each message and its fix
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
