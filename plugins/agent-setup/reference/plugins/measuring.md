# Measuring plugins

What a plugin costs in context and whether anyone uses it: `claude plugin details`, the figures it prints, the places
one user sees a plugin's use, and the telemetry an organisation reads.

## Contents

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

## `claude plugin details`

- `claude plugin details <name>` shows a plugin's component inventory and its projected token cost. `<name>` is a
  plugin `name` or `name@marketplace`. The command takes no flags beyond `--help`.
  [plugins/cli-reference › plugin details](https://code.claude.com/docs/en/plugins/cli-reference#plugin-details)
- The plugin must be loaded: installed, found in a skills directory, or passed with `--plugin-dir` or `--plugin-url`
  in the same command.
  [plugins/cli-reference › plugin details](https://code.claude.com/docs/en/plugins/cli-reference#plugin-details)
- You run it in your shell, not at the prompt of a running Claude Code session. For a plugin on disk, pass the
  directory in the same command, as in `claude --plugin-dir ./formatter plugin details formatter`.
  [plugins/measure › Measure what a plugin costs](https://code.claude.com/docs/en/plugins/measure#measure-what-a-plugin-costs)
- Claude Code prints the plugin's name, version, description, and source, then these sections:
  [plugins/cli-reference › plugin details](https://code.claude.com/docs/en/plugins/cli-reference#plugin-details)
  - **`Component inventory`**: the plugin's skills, agents, hooks, MCP servers, and LSP servers
  - **`Permissions`**: tools that skills and commands pre-approve, shell commands they run, and hook commands. Requires
    [feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching)
  - **`Projected token cost`**: the always-on tokens the plugin adds to every session
  - **`Per-component (rounded)`**: always-on and on-invoke estimates for each skill, agent, and command. Omitted when
    the plugin has none
- The output for an installed plugin named `formatter` that has two skills, a command, an agent, a hook, and an MCP
  server:
  [plugins/measure › Measure what a plugin costs](https://code.claude.com/docs/en/plugins/measure#measure-what-a-plugin-costs)

  ```text
  formatter 1.0.0
    Description: Formats and lints code on save
    Source: formatter@my-marketplace

  Component inventory
    Skills (3)  format-all, format-code, lint-fix
    Agents (1)  style-reviewer
    Hooks (1)  PostToolUse  (harness-only — no model context cost)
    MCP servers (1)  formatter-tools  (tool schemas resolved at runtime; not counted)
    LSP servers (0)

  Permissions
    Hook PostToolUse: ${CLAUDE_PLUGIN_ROOT}/scripts/format.sh

  Projected token cost
    Always-on:   ~146 tok   added to every session

  Per-component (rounded)
    component       always-on  on-invoke
    format-code           ~40        ~30
    lint-fix              ~50        ~30
    style-reviewer        ~40        ~40
    format-all           < 20        ~30

    On-invoke cost is paid each time a skill or agent fires.
    Token counts are estimates and may differ from actual usage.
  ```

- For a plugin that isn't loaded, Claude Code prints this message and exits `1`:
  [plugins/cli-reference › plugin details](https://code.claude.com/docs/en/plugins/cli-reference#plugin-details)

  ```text
  Plugin "formatter" not found. Run `claude plugin list` to see installed plugins, or pass --plugin-dir <path> to load one from disk.
  ```

- An ID that ends in `@builtin` names one of the plugins built into Claude Code. If you pass such an ID and Claude Code
  doesn't find that plugin, the message reads instead:
  [plugins/cli-reference › plugin details](https://code.claude.com/docs/en/plugins/cli-reference#plugin-details)

  ```text
  Plugin "<name>@builtin" not found. Built-in plugins don't appear in `claude plugin list`. To see the ones available in a session, run /plugin in Claude Code and open the Installed tab.
  ```

## The cost figures

- Every session where a plugin is enabled includes the names and descriptions of its skills, agents, and commands in
  Claude's context, and those tokens count against the user's usage whether or not the plugin gets used.
  [plugins/measure › Measure plugin cost and usage](https://code.claude.com/docs/en/plugins/measure)
- **Component inventory** is what Claude Code found in the plugin. Commands are counted with skills, so the command
  `format-all` appears under `Skills`.
  [plugins/measure › Measure what a plugin costs](https://code.claude.com/docs/en/plugins/measure#measure-what-a-plugin-costs)
- Hooks and MCP servers get no cost estimate and no per-component row. To see what a plugin's MCP tools add, run
  `/context` in a session with the plugin enabled and read the `MCP tools` category.
  [plugins/measure › Measure what a plugin costs](https://code.claude.com/docs/en/plugins/measure#measure-what-a-plugin-costs)
- **Always-on** is the tokens that the names and descriptions of the plugin's skills, agents, and commands add to every
  session where the plugin is enabled, whether or not anything runs. This is the number every user carries, and the
  one to reduce.
  [plugins/measure › Measure what a plugin costs](https://code.claude.com/docs/en/plugins/measure#measure-what-a-plugin-costs)
- In **Per-component**, each row splits one skill, agent, or command into its always-on share and its on-invoke cost,
  which is the body that loads only when that component runs. The always-on column shows which component contributes
  most.
  [plugins/measure › Measure what a plugin costs](https://code.claude.com/docs/en/plugins/measure#measure-what-a-plugin-costs)

## Lowering the always-on figure

- The always-on figure counts each component's name plus its `description` and `when_to_use` frontmatter.
  [plugins/measure › Lower the always-on figure](https://code.claude.com/docs/en/plugins/measure#lower-the-always-on-figure)
- A plugin's maintainer can lower it in these ways:
  [plugins/measure › Lower the always-on figure](https://code.claude.com/docs/en/plugins/measure#lower-the-always-on-figure)
  - Shorten skill and agent descriptions.
  - Split a large plugin so users install only the components they need.
- A skill's description is also what Claude matches a request against, so a shorter one can stop the skill triggering.
  After you trim descriptions, check triggering with a
  [`tool_used: Skill` grader](https://code.claude.com/docs/en/plugin-evals#write-a-case-manually) in your eval suite.
  [plugins/measure › Lower the always-on figure](https://code.claude.com/docs/en/plugins/measure#lower-the-always-on-figure)
- Someone who only uses the plugin can disable or uninstall it.
  [plugins/measure › Lower the always-on figure](https://code.claude.com/docs/en/plugins/measure#lower-the-always-on-figure)

## Cost shown before install

- Plugins in the official marketplace show their cost to users before install. In `/plugin`, when a user browses a
  marketplace's plugin list and selects a plugin, the details pane shows a **Context cost** section with an
  `Every turn:` line and a `When invoked:` line.
  [plugins/measure › Cost shown to users before install](https://code.claude.com/docs/en/plugins/measure#cost-shown-to-users-before-install)
- When the always-on figure is 2,000 tokens or more, the `Every turn:` line appears highlighted.
  [plugins/measure › Cost shown to users before install](https://code.claude.com/docs/en/plugins/measure#cost-shown-to-users-before-install)
- A plugin in your own marketplace has no **Context cost** section.
  [plugins/measure › Cost shown to users before install](https://code.claude.com/docs/en/plugins/measure#cost-shown-to-users-before-install)

## Who can see a plugin's usage

- Claude Code doesn't report a plugin's usage back to its author. Usage is recorded on the machine of each person who
  installed the plugin, so what an author can learn depends on the author's relationship to those people:
  [plugins/measure › Check whether a plugin is used](https://code.claude.com/docs/en/plugins/measure#check-whether-a-plugin-is-used)
  - **You administer Claude Code for their organization**: the OpenTelemetry events and the Analytics API count installs
    and skill activations across every machine.
  - **They're teammates you can ask**: each user's own Claude Code shows them whether they still use the plugin, in four
    places: the `/plugin` panel, `/skill-doctor`, `/doctor`, and `/usage`. All four are commands the user runs at the
    Claude Code prompt in a session on their own machine.
  - **Neither**: you have no usage signal from Claude Code for that plugin.
- For usage of a plugin listed in Anthropic's directory, see
  [Track published plugin usage](https://claude.com/docs/connectors/building/after-publishing#track-published-plugin-usage)
  on claude.com.
  [plugins/measure › Check whether a plugin is used](https://code.claude.com/docs/en/plugins/measure#check-whether-a-plugin-is-used)

## Usage on one user's machine

- On the **Installed** tab of `/plugin`, an enabled marketplace plugin the user installed moves under a
  **Not used recently** header after at least 14 days and 10 sessions unused. The plugin's details also show a
  last-used time.
  [plugins/measure › Not used recently in `/plugin`](https://code.claude.com/docs/en/plugins/measure#not-used-recently-in-/plugin)
- The **Not used recently** header never appears for:
  [plugins/measure › Not used recently in `/plugin`](https://code.claude.com/docs/en/plugins/measure#not-used-recently-in-/plugin)
  - Plugins loaded with `--plugin-dir` or from a skills directory
  - Plugins enabled through managed settings, or mounted from a
    [seed directory](https://code.claude.com/docs/en/plugins/org#seed-containers-and-ci)
  - Plugins that include a theme, output style, monitor, or workflow, because those are in use without a tracked
    invocation
  - Plugins the user marked as favorites
- A plugin's language server counts as used when it delivers diagnostics or answers a code navigation request, so an
  LSP plugin whose server is active in your sessions isn't listed as unused.
  [plugins/measure › Not used recently in `/plugin`](https://code.claude.com/docs/en/plugins/measure#not-used-recently-in-/plugin)
- When the user's organization sets
  [`strictKnownMarketplaces`](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install), neither the
  header nor the last-used time appears.
  [plugins/measure › Not used recently in `/plugin`](https://code.claude.com/docs/en/plugins/measure#not-used-recently-in-/plugin)
- `/skill-doctor` shows what each of your skills costs and how often it gets used. It flags skills that are in Claude's
  skill listing but have never been invoked, including skills from plugins. In an interactive session, the report
  opens in the `/plugin` manager's **Stats** tab.
  [plugins/measure › Find skills that never run](https://code.claude.com/docs/en/plugins/measure#find-skills-that-never-run)
- The `/doctor` checkup lists each user-installed skill, MCP server, and plugin, and recommends disabling the ones that
  were not used.
  [plugins/measure › Unused plugins in `/doctor`](https://code.claude.com/docs/en/plugins/measure#unused-plugins-in-/doctor)
- On a Pro, Max, Ultra, Team, or Enterprise plan, the `/usage` breakdown attributes recent usage to skills, subagents,
  plugins, and MCP servers as a share of the total.
  [plugins/measure › Usage share in `/usage`](https://code.claude.com/docs/en/plugins/measure#usage-share-in-/usage)

## Sources for an organisation

- If you administer Claude Code for an organization, you can measure plugin cost and usage across every machine from
  either of these sources:
  [plugins/measure › Measure across a fleet](https://code.claude.com/docs/en/plugins/measure#measure-across-a-fleet)
  - **OpenTelemetry events**: Claude Code exports these to your own backend once you
    [configure an exporter](https://code.claude.com/docs/en/monitoring-usage).
  - **Analytics API**: served from Anthropic's records, with no exporter needed.

## Plugin events in OpenTelemetry

- These OpenTelemetry events and attributes answer each plugin question from your backend:
  [plugins/measure › OpenTelemetry events for plugin installs and use](https://code.claude.com/docs/en/plugins/measure#pick-the-opentelemetry-event-for-each-question)

  | Question | OpenTelemetry event or attribute |
  | :- | :- |
  | Which plugins get installed, and from where | [`claude_code.plugin_installed`](https://code.claude.com/docs/en/monitoring-usage#plugin-installed-event), one per install |
  | Which plugins are active in how many sessions | [`claude_code.plugin_loaded`](https://code.claude.com/docs/en/monitoring-usage#plugin-loaded-event), one per enabled plugin at session start |
  | Which skills activate, and which plugin owns them | [`claude_code.skill_activated`](https://code.claude.com/docs/en/monitoring-usage#skill-activated-event), with `plugin.name` and `marketplace.name` for plugin skills |
  | What a plugin's hooks report | [`claude_code.hook_plugin_metrics`](https://code.claude.com/docs/en/monitoring-usage#hook-plugin-metrics-event), emitted only for hooks in official-marketplace plugins |
  | What a plugin costs in API spend | `plugin.name` and `marketplace.name` on the [cost counter](https://code.claude.com/docs/en/monitoring-usage#cost-counter), set when the active skill or subagent belongs to a plugin |

- `claude_code.plugin_installed` is logged when a plugin finishes installing, from both the `claude plugin install`
  CLI command and the interactive `/plugin` UI. Its attributes, besides the standard attributes:
  [monitoring-usage › Plugin installed event](https://code.claude.com/docs/en/monitoring-usage#plugin-installed-event)
  - `event.name`: `"plugin_installed"`
  - `event.timestamp`: ISO 8601 timestamp
  - `event.sequence`: per-process counter for ordering events
  - `marketplace.is_official`: `"true"` if the marketplace is an official Anthropic marketplace, `"false"` otherwise
  - `install.trigger`: `"cli"` or `"ui"`
  - `plugin.name`: Name of the installed plugin. For third-party marketplaces this is included only when
    `OTEL_LOG_TOOL_DETAILS=1`
  - `plugin.version`: Plugin version when declared in the marketplace entry. For third-party marketplaces this is
    included only when `OTEL_LOG_TOOL_DETAILS=1`
  - `marketplace.name`: Marketplace the plugin was installed from. For third-party marketplaces this is included only
    when `OTEL_LOG_TOOL_DETAILS=1`
- `claude_code.plugin_loaded` is logged once per enabled plugin at session start. Use it to inventory which plugins
  are active across your fleet, as a complement to `plugin_installed`, which records the install action itself. Its
  attributes, besides the standard attributes:
  [monitoring-usage › Plugin loaded event](https://code.claude.com/docs/en/monitoring-usage#plugin-loaded-event)
  - `event.name`: `"plugin_loaded"`
  - `event.timestamp`: ISO 8601 timestamp
  - `event.sequence`: per-process counter for ordering events
  - `plugin.name`: name of the plugin. For plugins outside the official marketplace and built-in bundle the value is
    `"third-party"` unless `OTEL_LOG_TOOL_DETAILS=1`
  - `marketplace.name`: marketplace the plugin was installed from, when known. Redacted to `"third-party"` under the
    same condition as `plugin.name`
  - `plugin.version`: version from the plugin manifest. Included only when the name is not redacted and the manifest
    declares a version
  - `plugin.scope`: provenance category for the plugin: `"official"`, `"community"`, `"org"`, `"user-local"`, or
    `"default-bundle"`
  - `enabled_via`: how the plugin was enabled: `"default-enable"`, `"org-policy"`, `"admin-install"`, `"seed-mount"`,
    or `"user-install"`. The `"admin-install"` value means the plugin is set to required or auto-install in
    **Organization settings**
  - `plugin_id_hash`: deterministic hash of the plugin name and marketplace, sent only to your configured exporter.
    Lets you count the distinct third-party plugins loaded across your fleet without recording their names. For
    [plugins synced from claude.ai](https://code.claude.com/docs/en/plugins/loading#synced-plugins), Claude Code hashes
    the plugin name with the marketplace name that claude.ai reports for the plugin, or with `synced` otherwise
  - `has_hooks`: whether the plugin contributes hooks, through hook configuration or as a mod
  - `has_mcp`: whether the plugin contributes MCP servers
  - `host_owned_mcp`: `true` when the SDK host manages this plugin's MCP connections and Claude Code skipped reading
    the plugin's MCP server configuration, `false` otherwise
  - `skill_path_count`: number of skill directories the plugin declares
  - `command_path_count`: number of command directories the plugin declares
  - `agent_path_count`: number of agent directories the plugin declares
  - `safe_mode`: `"true"` when the session was started with `--safe-mode`, `"false"` otherwise. In safe mode, this
    event also fires for plugins that don't load
- The loaded event's `plugin.scope` reports where the plugin came from whether or not its name is redacted, such as
  `org` for a plugin your managed settings enable or `user-local` for any other third-party plugin.
  [plugins/security › Find plugins in telemetry](https://code.claude.com/docs/en/plugins/security#find-plugins-in-telemetry)
- `claude_code.mcp_server_connection`, logged when an MCP server connects, disconnects, or fails to connect, carries
  these plugin attributes. It carries them without `OTEL_LOG_TOOL_DETAILS=1`, which its `server_name` and `error`
  attributes need.
  [monitoring-usage › MCP server connection event](https://code.claude.com/docs/en/monitoring-usage#mcp-server-connection-event)
  - `is_plugin`: `true` when the server is provided by a plugin, `false` otherwise
  - `plugin_id_hash` (when `is_plugin` is `true`): Stable hash of the plugin name and marketplace, for grouping events
    by plugin without exposing the name. Claude Code computes it as described under the plugin loaded event
  - `plugin.name` (when `is_plugin` is `true`): Name of the plugin that provides the server. For third-party plugins
    this is the literal string `"third-party"` unless `OTEL_LOG_TOOL_DETAILS=1`. Plugins from official Anthropic
    marketplaces and the built-in bundle are identified by name. The `plugin_id_hash` and `plugin.name` attributes flow
    to your own monitoring backend and are not sent to Anthropic
- On `claude_code.user_prompt`, `command_source` is the origin of the command when present: `builtin`, `custom`, or
  `mcp`. Plugin-provided commands report as `custom`. `command_name` is also `custom` for them, unless
  `OTEL_LOG_TOOL_DETAILS=1` is set.
  [monitoring-usage › User prompt event](https://code.claude.com/docs/en/monitoring-usage#user-prompt-event)
- `plugin.name` and `marketplace.name` are also attributes of these records, with the cost counter's definitions and
  redaction:
  - the [token counter](https://code.claude.com/docs/en/monitoring-usage#token-counter)
  - the [API request event](https://code.claude.com/docs/en/monitoring-usage#api-request-event),
    `claude_code.api_request`
  - the [API error event](https://code.claude.com/docs/en/monitoring-usage#api-error-event), `claude_code.api_error`
  - the [API refusal event](https://code.claude.com/docs/en/monitoring-usage#api-refusal-event),
    `claude_code.api_refusal`
- On the cost counter, `marketplace.name` is the marketplace the owning plugin was installed from. It is only emitted
  for official-marketplace plugins, even with `OTEL_LOG_TOOL_DETAILS=1` set, and is absent otherwise.
  [monitoring-usage › Cost counter](https://code.claude.com/docs/en/monitoring-usage#cost-counter)
- On the cost counter, `mcp_server.name` shows a remote server with a fixed URL that an official-marketplace plugin
  declares as `plugin_<plugin>_<server>`. The name is `custom` when the plugin's marketplace copy didn't come from
  Anthropic's registered source, such as one mounted from a seed directory in a cloud session. `mcp_tool.name` can read
  `custom` where `mcp_server.name` shows the name.
  [monitoring-usage › Cost counter](https://code.claude.com/docs/en/monitoring-usage#cost-counter)

## Which plugin names reach the backend

- A marketplace's tier (official, community or third-party, set by its name) decides which plugin names appear in
  these records, if your organization exports Claude Code's OpenTelemetry events to its own backend:
  [plugins/security › Find plugins in telemetry](https://code.claude.com/docs/en/plugins/security#find-plugins-in-telemetry)
  - **Plugin loaded event**: the event reports official-tier plugin and marketplace names as they are. For the
    community and third-party tiers, `plugin.name` and `marketplace.name` are the literal string `third-party` unless
    you set `OTEL_LOG_TOOL_DETAILS=1`.
  - **Plugin installed event**: unless you set `OTEL_LOG_TOOL_DETAILS=1`, the event omits the name fields for
    non-official plugins instead of reporting `third-party`.
  - **Claude Code Analytics API**: Claude Code reports plugins from the official and community tiers by name and
    reports every other plugin as `third-party`.
- Plugins from the official marketplace report their plugin name and marketplace name to your backend verbatim. On
  plugin and skill events, every other plugin's name is redacted or omitted by default, including a plugin from your
  organization's own marketplace.
  [plugins/measure › Redacted plugin names in your backend](https://code.claude.com/docs/en/plugins/measure#redacted-plugin-names-in-your-backend)
- To get real names on some events, set the `OTEL_LOG_TOOL_DETAILS` environment variable to `1` on the machines that
  export telemetry, for example in the `env` block of the same managed settings that configure the exporter:
  [plugins/measure › Redacted plugin names in your backend](https://code.claude.com/docs/en/plugins/measure#redacted-plugin-names-in-your-backend)

  | Event | Default | With `OTEL_LOG_TOOL_DETAILS=1` |
  | :- | :- | :- |
  | `plugin_loaded` | `plugin.name` and `marketplace.name` are the literal string `third-party` | Real names |
  | `plugin_installed`, `skill_activated` | `plugin.name` and `marketplace.name` omitted; on `skill_activated`, `skill.name` is `custom_skill` | Real names |
  | Cost counter | `plugin.name` is `third-party` or [the real name](https://code.claude.com/docs/en/monitoring-usage#cost-counter); `marketplace.name` absent | Real `plugin.name`; `marketplace.name` still absent |

- On `plugin_loaded`, `plugin_id_hash` still identifies each plugin by default, so you can count distinct third-party
  plugins.
  [plugins/measure › Redacted plugin names in your backend](https://code.claude.com/docs/en/plugins/measure#redacted-plugin-names-in-your-backend)

## The Analytics API

- On the Enterprise plan, the Analytics API answers "which plugins does my organization install and invoke" from
  Anthropic's records, with no exporter needed.
  [`GET /v1/organizations/analytics/plugins`](https://platform.claude.com/docs/en/api/beta/organization/analytics/plugins/list)
  returns per-plugin, per-day install and invocation counts across Claude Code and Cowork, which you can group by
  user, RBAC group, or product.
  [plugins/measure › Query the Analytics API](https://code.claude.com/docs/en/plugins/measure#query-the-analytics-api)
- Plugin activity that reaches Anthropic without a plugin name appears in one aggregate `third-party` row.
  [plugins/measure › Query the Analytics API](https://code.claude.com/docs/en/plugins/measure#query-the-analytics-api)
- Authenticate the request with an API key that has the `read:analytics` scope, which a Primary Owner creates as
  described under
  [Access data programmatically](https://code.claude.com/docs/en/analytics#access-data-programmatically).
  [plugins/measure › Query the Analytics API](https://code.claude.com/docs/en/plugins/measure#query-the-analytics-api)
- The [endpoint reference](https://platform.claude.com/docs/en/api/beta/organization/analytics/plugins/list) gives the
  parameters and response fields.
  [plugins/measure › Query the Analytics API](https://code.claude.com/docs/en/plugins/measure#query-the-analytics-api)

## Not stated by the documentation

- Whether a plugin in a community-tier marketplace shows a **Context cost** section. The documentation states it for
  plugins in the official marketplace and for a plugin in your own marketplace.
  [plugins/measure › Cost shown to users before install](https://code.claude.com/docs/en/plugins/measure#cost-shown-to-users-before-install)
- Whether the **Not used recently** threshold of 14 days and 10 sessions can be changed.
  [plugins/measure › Not used recently in `/plugin`](https://code.claude.com/docs/en/plugins/measure#not-used-recently-in-/plugin)
