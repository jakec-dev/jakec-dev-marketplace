# Excluding skills

Stopping skills from loading or being seen: `skillOverrides`, `disableBundledSkills`,
`CLAUDE_CODE_DISABLE_POLICY_SKILLS`, `strictPluginOnlyCustomization`, MCP server skills, `syncClaudeAiSkills`,
removing a skill, the `--bare`, `--safe-mode` and `--disable-slash-commands` flags, and what blocks skills-directory
plugins.

## Contents

- [`skillOverrides`](#skilloverrides)
- [Bundled skills](#bundled-skills)
- [`/ship` and `/steward`](#ship-and-steward)
- [Managed policy skills](#managed-policy-skills)
- [`strictPluginOnlyCustomization`](#strictpluginonlycustomization)
- [Skills from MCP servers](#skills-from-mcp-servers)
- [`syncClaudeAiSkills`](#syncclaudeaiskills)
- [Removing a skill](#removing-a-skill)
- [Skills-directory plugins](#skills-directory-plugins)
- [Session flags](#session-flags)
- [Not stated by the documentation](#not-stated-by-the-documentation)

## `skillOverrides`

- The `skillOverrides` setting hides or collapses a skill without editing its `SKILL.md`, such as one checked into a
  shared project repo. Claude Code applies the value under each skill's name to the skill list Claude sees and to your
  `/` autocomplete. Scope: any file; default: unset, so every skill is `"on"`.
  [settings-reference › `skillOverrides`](https://code.claude.com/docs/en/settings-reference#skilloverrides),
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- Each key is a skill name and each value is one of four states. A skill absent from `skillOverrides` is treated as
  `"on"`. The `/skills` menu labels the `"user-invocable-only"` state `user-only`.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)

  | Value | Listed to Claude | In `/` menu |
  | :- | :- | :- |
  | `"on"` | Name and description | Yes |
  | `"name-only"` | Name only | Yes |
  | `"user-invocable-only"` | Hidden | Yes |
  | `"off"` | Hidden | Hidden |

  ```json
  {
    "skillOverrides": {
      "legacy-context": "name-only",
      "deploy": "off"
    }
  }
  ```

- `"off"` also hides the skill from the command lists advertised to Remote Control clients and to Agent SDK callers,
  in addition to the terminal `/` menu. Invoking a hidden skill by its full name returns the `skillOverrides` error
  instead of running it.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- The `/skills` menu writes the setting for you: highlight a skill and press `Space` to cycle states, then `Esc` to
  save to `.claude/settings.local.json`.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- The `/skills` menu can't cycle plugin skills, skills whose frontmatter sets `disable-model-invocation: true`, or
  skills with a `skillOverrides` entry in managed settings or the `--settings` flag.
  [commands › All commands](https://code.claude.com/docs/en/commands#all-commands)
- In VS Code, the `/skills` entry of the command menu changes a skill's visibility.
  [vs-code-settings › Use the prompt box's command menu](https://code.claude.com/docs/en/vs-code-settings#command-menu)
- Skills from plugins installed from a marketplace aren't affected by `skillOverrides`; manage those through `/plugin`
  instead.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings),
  [settings-reference › `skillOverrides`](https://code.claude.com/docs/en/settings-reference#skilloverrides)
- Some bundled skills have aliases, such as `checkup` for `/doctor`. An entry under an alias in managed settings or in
  a file passed with `--settings` applies to the skill behind the alias. Through an alias you can only restrict a skill
  further, never make it more visible, and an entry under the skill's own name in managed settings takes precedence.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- In user, project, and local settings, Claude Code matches entries against skill names only: an entry for `review`
  there applies to a skill named `review`, not to the bundled `/code-review` through its `/review` alias.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- `/auto-mode-setup` is a built-in command rather than a bundled skill, so a `skillOverrides` entry such as
  `"auto-mode-setup": "off"` still applies to it, but `disableBundledSkills` doesn't turn it off.
  [auto-mode-config › Turn off `/auto-mode-setup`](https://code.claude.com/docs/en/auto-mode-config#turn-off-auto-mode-setup)
- In a Claude apps gateway's `managed` policies, by default a user who matches several role policies gets only the
  first, merged onto the `match: {}` catch-all base. `skillOverrides` is a record-typed key: a matched policy's block
  shallow-merges onto that base, overriding the keys it sets and inheriting the rest.
  [claude-apps-gateway-config › `managed`](https://code.claude.com/docs/en/claude-apps-gateway-config#managed)
- In a Claude apps gateway with `policy_mode: layered` set beside `policies` in `managed`, every policy that matches a
  user applies, down to the first `match: {}` policy. `skillOverrides` entries then merge by name across the matching
  policies, and the first-listed matching policy that sets a name supplies its value.
  [claude-apps-gateway-config › Apply every matching policy](https://code.claude.com/docs/en/claude-apps-gateway-config#apply-every-matching-policy)

## Bundled skills

- `disableBundledSkills` set to `true` turns off the skills and workflows included with Claude Code: Claude Code
  removes bundled skills and workflows entirely, while built-in commands such as `/init` stay typable but are hidden
  from the model. Scope: any file; type: Boolean; default: unset, so bundled skills load.
  [settings-reference › `disableBundledSkills`](https://code.claude.com/docs/en/settings-reference#disablebundledskills),
  [skills › Bundled skills](https://code.claude.com/docs/en/skills#bundled-skills)

  ```json
  {
    "disableBundledSkills": true
  }
  ```

- `CLAUDE_CODE_DISABLE_BUNDLED_SKILLS` set to `1` turns bundled skills off for one session; whichever of it and
  `disableBundledSkills` turns them off, the other can't turn them back on.
  [settings-reference › `disableBundledSkills`](https://code.claude.com/docs/en/settings-reference#disablebundledskills)
- Skills from plugins, `.claude/skills/`, and `.claude/commands/` are unaffected by `disableBundledSkills`.
  [settings-reference › `disableBundledSkills`](https://code.claude.com/docs/en/settings-reference#disablebundledskills)
- The `/doctor` setup checkup stays typable when `disableBundledSkills` is on. To hide it, set a `skillOverrides`
  entry of `"doctor": "off"`, or set `DISABLE_DOCTOR_COMMAND` to `1`, which hides the `/doctor` skill and its
  `/checkup` alias but doesn't affect the `claude doctor` terminal command.
  [skills › Bundled skills](https://code.claude.com/docs/en/skills#bundled-skills),
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- The `/doctor prompt-audit` instruction-file audit runs through the bundled `/claude-api` skill. It's unavailable
  while that skill is turned off in `skillOverrides` or with `disableBundledSkills`.
  [memory › Audit your instruction files](https://code.claude.com/docs/en/memory#audit-your-instruction-files)
- Claude Code's bundled skills include `/doctor`, `/code-review`, `/batch`, `/debug`, `/loop`, and `/claude-api`. The
  commands reference lists bundled skills alongside built-in commands, marked **Skill** in the Purpose column.
  [skills › Bundled skills](https://code.claude.com/docs/en/skills#bundled-skills)
- A bundled skill such as `/code-review` has its instructions built into Claude Code, so there is no `SKILL.md` file
  on disk to open or edit.
  [code-review-local › Change or build on the review](https://code.claude.com/docs/en/code-review-local#change-or-build-on-the-review)
- Bundled skills are prompt-based: they give Claude detailed instructions and let it orchestrate the work using its
  tools. Most built-in commands instead execute fixed logic directly.
  [skills › Bundled skills](https://code.claude.com/docs/en/skills#bundled-skills)
- Claude invokes some bundled skills automatically when relevant. Most bundled skills are available in every session,
  but `/workflow-authoring`, for example, is available only when dynamic workflows are enabled.
  [skills › Bundled skills](https://code.claude.com/docs/en/skills#bundled-skills)
- For hosts that embed Claude Code and supply their own browser guidance, `CLAUDE_CODE_DISABLE_CFC_PROMPT` set to
  `1` keeps the Claude in Chrome browser tools available while omitting the Chrome section of the system prompt and
  the `/claude-in-chrome` bundled skill.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_DISABLE_CRON` set to `1` disables session-scoped scheduled tasks: the `/loop` skill and `CronCreate`
  become unavailable and any already-scheduled tasks stop firing, including tasks that are already running
  mid-session.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## `/ship` and `/steward`

- To turn off both commands for an organization, set `"ship-local": "off"` and `"steward": "off"` under
  `skillOverrides` in managed settings, or set `CLAUDE_CODE_DISABLE_SHIP` to `1`, for example under `env` in managed
  settings. `ship-local` is the skill behind `/ship`.
  [ship-command › Turn off /ship and /steward for your organization](https://code.claude.com/docs/en/ship-command#turn-off-/ship-and-/steward-for-your-organization)
- To keep your own skill or command called `/ship` or `/steward`, turn off both built-in ones with
  `CLAUDE_CODE_DISABLE_SHIP` set to `1` under `env` in user settings or a project's `.claude/settings.json`, then
  restart. Before you set it, remove any `"off"` entry for your command under `skillOverrides`.
  [ship-command-troubleshooting › Keep a custom /ship or /steward without renaming](https://code.claude.com/docs/en/ship-command-troubleshooting#keep-a-custom-/ship-or-/steward-without-renaming)
- To turn off only the built-in `/ship` and keep `/steward`, set `"ship-local": "off"` under `skillOverrides` in a
  settings file, then restart.
  [ship-command-troubleshooting › Keep a custom /ship or /steward without renaming](https://code.claude.com/docs/en/ship-command-troubleshooting#keep-a-custom-/ship-or-/steward-without-renaming)
- When `/ship` or `/steward` prints `Bundled skills are disabled by your organization's policy`, ask an Owner to turn on
  **Plugins and skills** on claude.ai.
  [ship-command-troubleshooting › /ship or /steward printed a message and didn't start](https://code.claude.com/docs/en/ship-command-troubleshooting#/ship-or-/steward-printed-a-message-and-didn’t-start)
- In a session that skips feature-flag fetching, you can't run `/ship` or `/steward`, except on a third-party provider
  or in a Claude apps gateway session.
  [env-vars › Features that need feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching)

## Managed policy skills

- `CLAUDE_CODE_DISABLE_POLICY_SKILLS` set to `1` skips loading skills from the system-wide managed skills directory,
  for container or CI sessions that should not load operator-provisioned skills.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## `strictPluginOnlyCustomization`

- `strictPluginOnlyCustomization` has scope managed. Its type is `true`, to lock all four surfaces, or an array
  naming the ones to lock, from `"skills"`, `"agents"`, `"hooks"`, and `"mcp"`. Default: unset, so nothing
  is locked. Claude Code ignores surface names it doesn't recognize rather than failing the settings
  file.
  [settings-reference › `strictPluginOnlyCustomization`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization)
- Locking the `skills` surface stops Claude Code loading skills from `~/.claude/skills/` and `.claude/skills/`, custom
  commands from `~/.claude/commands/` and `.claude/commands/`, and skills and commands under `--add-dir` directories.
  It keeps loading bundled skills, skills in the managed policy directory, and skills from plugins other than
  skills-directory plugins.
  [settings-reference › `strictPluginOnlyCustomization.skills`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization-skills)

  ```json
  {
    "strictPluginOnlyCustomization": ["skills"]
  }
  ```

- The `skills` lock also blocks skills from MCP servers that users, projects, and `--mcp-config` add. Skills from
  claude.ai connectors still load.
  [settings-reference › `strictPluginOnlyCustomization.skills`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization-skills)

- These keys have their own fallback:
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)

  | Field | Behavior when present but invalid |
  | :- | :- |
  | `strictPluginOnlyCustomization` | Treated as `true`, locking all four surfaces, when the value is neither a boolean nor an array. An array entry that this version doesn't recognize as a surface locks nothing; a status note counts such entries so you can check them for typos. |

## Skills from MCP servers

- The `disableDirectMcpSkills` managed setting turns skills from MCP servers on or off for an organization. It covers
  every server except claude.ai connectors; for connectors, an Owner uses the **Skills over MCP** switch in
  **Organization settings > Connectors**.
  [settings-reference › `disableDirectMcpSkills`](https://code.claude.com/docs/en/settings-reference#disabledirectmcpskills)
  - **Type**: Boolean
    - `true`: turns off skills from these servers. The servers keep their tools, and claude.ai connectors keep their
      skills
    - `false`: on Team and Enterprise plans, allows these skills. They stay off for servers you lock out with
      `strictPluginOnlyCustomization`, and if your organization isn't eligible. On other plans, `false` is the same as
      unset
    - `false` on a cloud provider: allows these skills. Check the endpoint and compliance requirements first
  - **Default**: unset. These skills are off on cloud providers and for Team and Enterprise members who sign in to
    claude.ai with `/login`. Other sign-ins differ
- A `true` in any admin source turns these skills off. To turn them on, set `false` in the highest-ranked admin source
  you use. Claude Code ignores a `false` in the HKCU registry.
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
- On January 21, 2027, MCP skills turn on by default for Team and Enterprise members who sign in with `/login`. The
  default stays off for organizations with a compliance setting such as HIPAA, zero data retention, or
  customer-managed encryption keys.
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)
- To keep MCP skills off, change both of these before January 21:
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)
  - **Connectors**: an Owner selects **Keep disabled** for **Skills over MCP** in
    **Organization settings > Connectors**. If the Owner doesn't see that button, connector skills don't change on
    January 21.
  - **Other servers, including plugin servers**: set `disableDirectMcpSkills` to `true` in a managed settings source
    you already use. A managed settings file or MDM policy also turns them off for other sign-ins, such as API keys. If
    you leave it unset, these skills turn on in terminal, VS Code, and local Desktop app sessions.
- If you turn on the **Plugins and skills** setting after January 21, the **Skills over MCP** setting can turn on too,
  so confirm that it's still off.
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)
- To restrict one connector's skills, open the connector in **Organization settings > Connectors** and turn off the
  **Skills from this connector** switch. This blocks its skills, including typed commands, and keeps its tools.
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
- To restrict a connector's skills and unconfigured tools together, change **Default restriction for unconfigured
  tools**. **Restrict to Always ask** needs approval each time Claude loads a skill, and **Restrict to Blocked** loads
  no skill, including typed commands. Per-tool controls don't apply to skills.
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
- On devices you manage, developers can sign in with a personal plan, an API key, or a long-lived token, where your
  organization's defaults don't apply. To turn skills off there, set these keys to `true` in a managed settings file or
  MDM policy:
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
  - `disableDirectMcpSkills`: turns off skills from servers other than connectors
  - `disableClaudeAiConnectors`: turns off the connectors Claude Code fetches, including their skills and tools
- Normal resource reads from MCP servers are still allowed when skills are turned off.
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)

## `syncClaudeAiSkills`

- `syncClaudeAiSkills` set to `false` stops Claude Code downloading the skills enabled for your claude.ai account in
  terminal sessions, and can move the ones already downloaded to a `.trash/` folder. `true` is the same as unset.
  Scope: user, local, or managed, and files passed with `--settings`. Default: unset, so sessions signed in with your
  claude.ai account sync your skills.
  [settings-reference › `syncClaudeAiSkills`](https://code.claude.com/docs/en/settings-reference#syncclaudeaiskills)

  ```json
  {
    "syncClaudeAiSkills": false
  }
  ```

- To stop syncing on a machine, set it in user settings. An organization can set the same key in managed settings.
  [skills › Turn off skill sync](https://code.claude.com/docs/en/skills#turn-off-skill-sync)
- Claude Code honors `false` from any managed source, `--settings`, `~/.claude/settings.json`, or
  `.claude/settings.local.json`, even when the winning managed source sets `true`; a `false` in
  `.claude/settings.json` is ignored. Claude Code reads the key from every admin source, and it can only deny.
  [settings › Exceptions to managed settings precedence](https://code.claude.com/docs/en/settings#exceptions-to-managed-settings-precedence),
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
- To stop syncing for everyone, an organization can turn off the **Plugins and skills** setting on claude.ai. The
  downloaded skills then stop loading and move to a `.trash/` folder, where you can recover the files until Claude Code
  deletes them.
  [skills › Turn off skill sync](https://code.claude.com/docs/en/skills#turn-off-skill-sync)

## Removing a skill

- How you remove a skill depends on where it came from:
  [skills › Remove a skill](https://code.claude.com/docs/en/skills#remove-a-skill)
  - **Personal or project skill**: delete its directory, `~/.claude/skills/<skill-name>/` or
    `.claude/skills/<skill-name>/`. Claude Code drops it from `/skills` in the current session; content already loaded
    from it follows the skill content lifecycle.
  - **Enterprise skill**: an administrator deletes its directory from `.claude/skills/` inside the managed settings
    directory, for example `/etc/claude-code/.claude/skills/<skill-name>/` on Linux.
  - **Plugin skill**: disable or uninstall the plugin that provides it, from the `/plugin` menu or with
    `/plugin uninstall <plugin-name>@<marketplace-name>`. Claude Code unloads the plugin's skills when the change
    applies or when you restart.
  - **Skill synced from claude.ai**: turn the skill off for your claude.ai account. In your terminal, restart Claude
    Code and run `/skills` to check that the skill is gone. If it is still listed, wait 10 minutes and restart again.
    If you delete the skill's files manually instead, the next sync downloads them again while the skill stays enabled
    on claude.ai.
  - **Bundled skill**: set `disableBundledSkills` to `true` to turn off bundled skills, or set one skill to `"off"` in
    `skillOverrides` to hide it.
- `/plugin-authoring` is a skill from a built-in plugin, which you can turn off in `/plugin`.
  [commands › All commands](https://code.claude.com/docs/en/commands#all-commands)
- To keep a personal or project skill but stop Claude from invoking it on its own, set
  `disable-model-invocation: true` in its frontmatter, or `"user-invocable-only"` in `skillOverrides` when you don't
  want to edit the file.
  [skills › Remove a skill](https://code.claude.com/docs/en/skills#remove-a-skill)

## Skills-directory plugins

- Skills-directory plugins are folders under `~/.claude/skills/` or a project's `.claude/skills/` that carry a
  `.claude-plugin/plugin.json`. They come from you or your repository rather than from a marketplace. Claude Code skips
  them when your administrator sets one of these restrictions in managed settings:
  [plugins/loading › Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings),
  [plugins/org › Keep skills-directory plugins loading](https://code.claude.com/docs/en/plugins/org#keep-skills-directory-plugins-loading),
  [settings-reference › Allowed source types](https://code.claude.com/docs/en/settings-reference#allowed-source-types),
  [plugins/org › Blocklist with `blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#blocklist-with-blockedmarketplaces),
  [settings-reference › `blockedMarketplaces`](https://code.claude.com/docs/en/settings-reference#blockedmarketplaces)
  - **Customization locked to plugins**: `strictPluginOnlyCustomization` set to `true` or to an array naming one or
    more kinds of customization to lock. It skips the whole plugin when any one kind is locked, such as `mcp`,
    whichever components it has, and whether or not the `{ "source": "skills-dir" }` entry is present.
    [settings-reference › `strictPluginOnlyCustomization`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization),
    [plugins/loading › Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings),
    [plugins/org › Keep skills-directory plugins loading](https://code.claude.com/docs/en/plugins/org#keep-skills-directory-plugins-loading)
  - **Marketplace sources restricted**: a `strictKnownMarketplaces` allowlist without a `{ "source": "skills-dir" }`
    entry, where any allowlist counts, even an empty one. It stops them loading from both `~/.claude/skills/` and
    a project's `.claude/skills/`.
  - **Skills-directory plugins blocklisted**: a `blockedMarketplaces` list with a `{ "source": "skills-dir" }` entry.
    It stops them loading from both locations without restricting any marketplace.
- A skipped folder produces no error: `/plugin` and `claude plugin list` show no plugin and no error. Its
  `/<name>:<skill>` commands and agents are missing, as are its hooks and MCP servers.
  [plugins/loading › Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings)
- Unless skills are among the locked kinds, a `SKILL.md` at the skipped folder's root still loads as a plain skill. In
  that case `/<name>` keeps working, and the `/plugin` **Installed** tab lists that skill under **Skills**.
  [plugins/loading › Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings)
- To confirm the cause, run `/status` in a Claude Code session. If the `Setting sources` line lists
  `Enterprise managed settings`, ask your administrator whether one of these settings applies to you.
  [plugins/loading › Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings)
- To load the whole plugin, add it to a marketplace your organization allows and install it from there. To load it for
  one session instead, start `claude` from your shell with `--plugin-dir` and the folder's path, which works unless
  your administrator has also turned off that flag.
  [plugins/loading › Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings)
- To keep skills-directory plugins loading, add the `{ "source": "skills-dir" }` entry to the `strictKnownMarketplaces`
  allowlist and leave `strictPluginOnlyCustomization` unset. The entry has no meaning outside
  `strictKnownMarketplaces` and `blockedMarketplaces`, and the allowlist doesn't apply to plain skills, meaning a
  `SKILL.md` without that manifest.
  [settings-reference › Allowed source types](https://code.claude.com/docs/en/settings-reference#allowed-source-types),
  [plugins/org › Keep skills-directory plugins loading](https://code.claude.com/docs/en/plugins/org#keep-skills-directory-plugins-loading)
- A `{ "source": "skills-dir" }` entry in `strictKnownMarketplaces` matches no marketplace.
  [plugins/org › Allowlist with `strictKnownMarketplaces`](https://code.claude.com/docs/en/plugins/org#allowlist-with-strictknownmarketplaces)
- `claude plugin init` or `claude plugin enable` stops with
  `Plugins from ~/.claude/skills/ are blocked by your organization's managed settings` when managed settings block the
  `skills-dir` source. The message names `strictKnownMarketplaces or blockedMarketplaces` and asks your administrator
  to add `{"source":"skills-dir"}` to `strictKnownMarketplaces` or remove it from `blockedMarketplaces`.
  [plugins/troubleshooting › `Plugins from ~/.claude/skills/ are blocked by your organization's managed settings`](https://code.claude.com/docs/en/plugins/troubleshooting#plugins-from-claude-skills-are-blocked-by-your-organizations-managed-s)

## Session flags

- `--disable-slash-commands` disables all skills and commands for the session.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
- `--bare` skips auto-discovery of skills and custom commands. It sets `CLAUDE_CODE_SIMPLE`. Skills in a directory you
  pass with `--add-dir` still load: bare mode loads skills from its `.claude/skills/` folder, but still skips its
  `.claude/commands/` folder.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags),
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- Setting `CLAUDE_CODE_SIMPLE` to `1` directly is equivalent to `--bare`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `--safe-mode` starts with your customizations disabled, including skills and custom commands. It sets
  `CLAUDE_CODE_SAFE_MODE`, and setting that variable to `1` also starts safe mode.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags),
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration),
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- In safe mode, managed skills, and skills and commands in force-enabled plugins, are turned off, although the policy
  in managed settings stays on.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)

## Not stated by the documentation

- For `useAutoModeDuringPlan`, a `false` in a user or local file left out with an option such as `--setting-sources`
  doesn't count; the documentation does not say whether the same holds for `syncClaudeAiSkills`, which the same list
  says can only deny.
  [managed-settings › Keys read from every admin source](https://code.claude.com/docs/en/managed-settings#keys-read-from-every-admin-source)
- Stated for `/auto-mode-setup`; the documentation does not say whether `skillOverrides` applies to other built-in
  commands.
  [auto-mode-config › Turn off `/auto-mode-setup`](https://code.claude.com/docs/en/auto-mode-config#turn-off-auto-mode-setup)
- The documentation does not say whether a `--setting-sources` list without `user` or `project` stops skills you
  wrote yourself in `~/.claude/skills/` or `.claude/skills/` loading in the CLI; it says only that such a list
  without `user` stops syncing skills from claude.ai, and that `--add-dir` skill loads depend on `project`. The
  excluded Agent SDK skills page states it for the SDK.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags),
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load),
  [skills › Load skills from a directory outside the project](https://code.claude.com/docs/en/skills#skills-from-additional-directories)
- In bare mode Claude isn't given the list of available skills, including skills from an `--add-dir` folder; the
  documentation does not say whether Claude can invoke such a skill anyway.
  [headless › Start faster with bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode)
- The documentation does not say whether `skillOverrides` applies to skills from plugins that aren't installed from a
  marketplace, such as one you load with `--plugin-dir`.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
- The documentation does not say which settings file the VS Code `/skills` entry writes when you change a skill's
  visibility.
  [vs-code-settings › Use the prompt box's command menu](https://code.claude.com/docs/en/vs-code-settings#command-menu)
