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
  - What a plugin is (24-38)
  - Plugin layout (40-62)
  - A minimal plugin (64-101)
  - Load a plugin for one session (103-180)
  - Session-only plugins (182-201)
  - Load a plugin in every session (203-227)
  - `claude plugin init` (229-258)
  - `claude plugin validate` (260-295)
  - The JSON validation report (297-318)
  - Advice on the README (320-344)
  - `claude plugin test` (346-353)
  - Check a plugin while you develop it (355-387)
  - Convert an existing `.claude/` setup (389-431)
  - Share a plugin without a marketplace (433-457)

- [components.md](components.md): what each component of a plugin needs: skills, commands, agents, hooks, MCP servers,
  LSP servers, executables, themes, output styles and monitors, and the directory for stored data
  - Adding a component (21-55)
  - Skills and commands (57-87)
  - Agents and hooks (89-99)
  - Workflows (101-122)
  - MCP servers (124-168)
  - LSP servers (170-228)
  - Executables (230-247)
  - Themes and output styles (249-294)
  - Monitors (296-330)
  - User configuration values (332-376)
  - Plugin paths and stored data (378-390)
  - Not stated by the documentation (392-396)

- [manifest.md](manifest.md): writing `plugin.json`: every field, component paths, `userConfig`, the path variables and
  where each resolves, and how the manifest combines with a marketplace entry
  - The manifest file (25-96)
  - Unrecognised fields and validation (98-117)
  - Fields (119-159)
  - Metadata fields (161-216)
  - Component path forms (218-231)
  - `commands` (233-262)
  - `lspServers` (264-303)
  - `experimental.monitors` (305-338)
  - Path rules (340-363)
  - How a key combines with its default location (365-382)
  - User configuration (384-461)
  - Referencing a saved value (463-481)
  - Path variables (483-518)
  - Standard layout (520-542)
  - Marketplace entries and the manifest (544-568)
  - Not stated by the documentation (570-577)

- [marketplace.md](marketplace.md): writing `marketplace.json`: top-level fields, plugin entries, strict mode, reserved
  names, and what validation reports
  - The marketplace file (22-62)
  - Top-level fields (64-81)
  - Reserved marketplace names (83-134)
  - Plugin entries (136-174)
  - Entry name and manifest name (176-190)
  - How an entry combines with plugin.json (192-212)
  - Strict mode (214-226)
  - Relative paths and submodules (228-248)
  - Validating (250-273)
  - Validation messages (275-337)
  - Problems validation does not report (339-350)
  - Testing locally and hosting (352-374)
  - Not stated by the documentation (376-383)

- [sources.md](sources.md): where a plugin or a marketplace is fetched from: each source type and its fields, pins,
  private access and `headersHelper`
  - Plugin source types (29-58)
  - `ref` and `sha` pins (60-79)
  - Relative paths and bare names (81-109)
  - Git submodules in the marketplace repository (111-139)
  - `github`, `url` and `git-subdir` sources (141-190)
  - `npm` sources (192-231)
  - `archive` sources (233-251)
  - `command` sources (253-318)
  - Marketplace source types (320-357)
  - Marketplace source fields (359-378)
  - Sources in settings and policy lists (380-420)
  - Private git access (422-447)
  - Users without a git-host account (449-470)
  - Background auto-update and credentials (472-503)
  - Headers for archive downloads (505-550)
  - Writing a `headersHelper` command (552-578)
  - When a command is skipped or headers are dropped (580-603)
  - Acceptance of an entry's command (605-634)
  - When a marketplace `url` source's command runs (636-652)
  - Not stated by the documentation (654-661)

- [releasing.md](releasing.md): publishing a plugin and keeping it current: hosting a marketplace, versions, tags,
  release channels, renames and removals, and Anthropic's directory
  - Distribution routes (27-49)
  - Before a release (51-81)
  - Publishing from the plugin's own repository (83-103)
  - Hosting a marketplace (105-147)
  - Download and extraction limits (149-168)
  - Files in a hosted marketplace (170-179)
  - Organisation settings and company rollout (181-209)
  - How updates reach users (211-229)
  - Versions (231-253)
  - Holding users on one version (255-265)
  - Release channels (267-304)
  - `claude plugin tag` (306-337)
  - Earlier compatible releases (339-366)
  - Changing a command source (368-381)
  - Renames (383-433)
  - Removals (435-448)
  - What a marketplace cannot do (450-464)
  - Anthropic's directory (466-494)

- [dependencies.md](dependencies.md): a plugin that needs another plugin: declaring, version constraints, how they
  resolve and install
  - Declaring a dependency (21-67)
  - Bundles (69-97)
  - Dependencies in another marketplace (99-141)
  - Testing with a local dependency (143-168)
  - Tagging releases that others constrain (170-201)
  - Dependencies with a non-git source (203-217)
  - When a dependency installs (219-229)
  - How a constraint resolves (231-259)
  - Constraints from several plugins (261-281)
  - A plugin loaded from claude.ai (283-297)
  - Removing unneeded dependencies (299-324)
  - Not stated by the documentation (326-330)

- [installing.md](installing.md): installing and managing plugins as a user: scopes, adding a marketplace, the `claude
  plugin` and `/plugin` commands, updates, trust and review before an install, and Anthropic's marketplaces
  - Plugins and marketplaces (32-53)
  - What an enabled plugin adds and can do (55-95)
  - Install scopes (97-122)
  - Installing in a session (124-205)
  - `claude plugin` conventions (207-230)
  - `claude plugin install` (232-283)
  - JSON results and accepting a displayed command (285-334)
  - Adding a marketplace (336-407)
  - Private marketplaces (409-428)
  - Marketplaces and plugins from claude.ai (430-474)
  - Anthropic's marketplaces (476-533)
  - Marketplace tiers and refusals (535-568)
  - Reviewing a plugin and trust warnings (570-607)
  - Enabling and disabling (609-665)
  - Uninstalling (667-730)
  - Updating (732-791)
  - Listing plugins (793-862)
  - Configuring a plugin (864-914)
  - Managing marketplaces (916-989)
  - `/plugin` in a session (991-1034)
  - The Installed tab (1036-1062)
  - Code intelligence plugins (1064-1154)
  - Not stated by the documentation (1156-1163)

- [loading.md](loading.md): what Claude Code loads and when: where a plugin comes from and is enabled, the cache, how a
  version is computed, auto-update, `/reload-plugins`, and name conflicts
  - Stages: declared, fetched, loaded (26-56)
  - Plugin ids and origins (58-80)
  - Plugins shared through a repository (82-94)
  - Plugins synced from claude.ai (96-147)
  - Where a plugin is enabled (149-180)
  - Enabled in project settings but not installed (182-213)
  - Files on disk (215-253)
  - In-place and copied plugins (255-288)
  - Node.js package dependencies (290-361)
  - Versions (363-409)
  - Marketplace refresh and auto-update (411-470)
  - `/reload-plugins` (472-506)
  - Launch flags and session modes (508-531)
  - Prompt cache (533-541)
  - Name conflicts (543-571)
  - Network hosts (573-583)
  - Not stated by the documentation (585-592)

- [managed.md](managed.md): an organisation's control of plugins: requiring, pre-installing and restricting them, update
  policy, containers and CI
  - Delivering plugin policy (27-62)
  - Requiring a marketplace and its plugins (64-116)
  - Requiring plugins per repository (118-134)
  - When the plugin keys apply (136-166)
  - Confirming a rollout (168-183)
  - Seeding containers and CI (185-246)
  - Restricting marketplace sources (248-280)
  - Policy keys (282-317)
  - Allowlist entries (319-359)
  - How allowlist entries match (361-374)
  - Blocklist entries (376-405)
  - Allowing the official marketplace and your own (407-454)
  - Registration of the official marketplace (456-479)
  - Update policy (481-511)
  - Release channels for user groups (513-540)
  - Auditing (542-553)
  - What managed settings can't enforce (555-569)
  - Troubleshooting policy (571-583)

- [recommending.md](recommending.md): suggesting a plugin to people who don't have it: `relevance` in an entry and hints
  from a command line tool
  - How relevance suggestions work (19-42)
  - Writing a `relevance` block (44-104)
  - Signal matching (106-147)
  - Validating a `relevance` block (149-161)
  - Enabling suggestions in managed settings (163-208)
  - What the user sees from relevance (210-239)
  - Hints from a command line tool (241-275)
  - Hint format (277-293)
  - When the hint prompt appears (295-313)
  - The hint dialog (315-345)

- [evaluating.md](evaluating.md): testing a plugin with `claude plugin eval`: cases, graders, fixtures, mocks,
  isolation, CI and results, and its messages
  - What the command does and needs (25-56)
  - Runs, scores and the baseline (58-109)
  - `claude plugin eval init` (111-152)
  - Suite layout (154-201)
  - `prompt.md` (203-232)
  - `case.yaml`, fixtures and history (234-281)
  - Graders (283-350)
  - MCP mocks (352-438)
  - Targets and command options (440-488)
  - Tool grants (490-547)
  - Trust and what a run can access (549-570)
  - Isolation (572-602)
  - CI and exit codes (604-649)
  - Results (651-701)
  - Messages and symptoms (703-810)
  - Not stated by the documentation (812-816)

- [measuring.md](measuring.md): what a plugin costs in context and whether anyone uses it
  - `claude plugin details` (20-85)
  - The cost figures (87-105)
  - Lowering the always-on figure (107-120)
  - Cost shown before install (122-131)
  - Who can see a plugin's usage (133-147)
  - Usage on one user's machine (149-179)
  - Sources for an organisation (181-188)
  - Plugin events in OpenTelemetry (190-281)
  - Which plugin names reach the backend (283-311)
  - The Analytics API (313-329)
  - Not stated by the documentation (331-337)

- [troubleshooting.md](troubleshooting.md): a plugin or marketplace that doesn't add, install, load, update or validate,
  with each message and its fix
  - Where Claude Code reports a problem (26-50)
  - Running `/plugin` and `claude plugin` (52-89)
  - Adding a marketplace (91-213)
  - Cloning and refreshing a marketplace (215-271)
  - A registered marketplace that is ignored or refused (273-395)
  - Installing a plugin (397-526)
  - Dependency messages (528-547)
  - A plugin that installed but doesn't load (549-654)
  - Component paths that are dropped (656-708)
  - Install records and uninstalling (711-771)
  - Plugin servers (773-806)
  - Building a plugin (808-828)
  - `userConfig` values (830-859)
  - `claude plugin validate` messages (861-903)
  - Hosting a marketplace (905-953)
  - Blocked by your organisation (955-1022)
