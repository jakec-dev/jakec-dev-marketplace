# Skill permissions

Granting and removing tools while a skill runs, and the permission rules and hooks that control which skills Claude
can invoke.

## Contents

- Pre-approving tools with `allowed-tools`
- Removing tools with `disallowed-tools`
- Workspace trust
- When only managed permission rules apply
- When managed settings lock hooks to plugins
- Allowing and denying skills with `Skill(...)` rules
- Approvals and rules for MCP skills
- Hooks on skill invocation
- Not stated by the documentation

## Pre-approving tools with `allowed-tools`

- When you or Claude invoke a skill, its `allowed-tools` field lets Claude use the listed tools without prompting you
  for approval, within limits such as these:
  [skills › Pre-approve tools for a skill](https://code.claude.com/docs/en/skills#pre-approve-tools-for-a-skill)
  - In the main conversation, the grant clears when you send a message after the turn that invokes the skill ends. To
    pre-approve tools for the whole session, add allow rules to your permission settings instead.
  - Claude can still call tools that aren't listed, under your permission settings.
  - In auto mode, the classifier can block a Bash or PowerShell command listed in `allowed-tools`.
- This skill lets Claude run git commands without per-use approval whenever you invoke it:
  [skills › Pre-approve tools for a skill](https://code.claude.com/docs/en/skills#pre-approve-tools-for-a-skill)

  ```yaml
  ---
  name: commit
  description: Stage and commit the current changes
  disable-model-invocation: true
  allowed-tools: Bash(git add *) Bash(git commit *) Bash(git status *)
  ---
  ```

- A skill's `allowed-tools` frontmatter accepts the same rule format as permission rules, `ToolName(specifier)`.
  [tools-reference › Configure tools with permission rules and hooks](https://code.claude.com/docs/en/tools-reference#configure-tools-with-permission-rules-and-hooks)
- For a tool from a plugin-bundled MCP server, a skill's `allowed-tools` list uses the tool's full name,
  `mcp__plugin_<plugin-name>_<server-name>__<tool-name>`, where any character outside `A-Z`, `a-z`, `0-9`, `_`, and
  `-` is replaced with `_`.
  [mcp › Plugin-provided MCP servers](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers)

## Removing tools with `disallowed-tools`

- To block tools while a skill is active, list them in the skill's `disallowed-tools` field. Without `context: fork`,
  the restriction applies to calls Claude makes after you or Claude invoke the skill, for the rest of that turn. With
  `context: fork`, it applies to the forked subagent's calls.
  [skills › Pre-approve tools for a skill](https://code.claude.com/docs/en/skills#pre-approve-tools-for-a-skill)
- To block tools across all skills and prompts, add deny rules in your permission settings.
  [skills › Pre-approve tools for a skill](https://code.claude.com/docs/en/skills#pre-approve-tools-for-a-skill)

## Workspace trust

- Claude Code applies a project skill's `allowed-tools` even in a `-p` run in a folder you've never trusted, and also
  when you trusted only a parent folder. A skill can grant itself broad tool access, so review the `allowed-tools` of
  skills checked into a repository before you run Claude Code there.
  [skills › Pre-approve tools for a skill](https://code.claude.com/docs/en/skills#pre-approve-tools-for-a-skill)
  [permissions › What runs before you trust a folder](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder)

## When only managed permission rules apply

- `Skill(...)` rules are [permission rules](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access).
  `allowManagedPermissionRulesOnly` limits which permission rules (allow, ask and deny) apply from user, project,
  local and `--settings` files and from `--allowedTools`, so move the ones you rely on into managed settings.
  `--disallowedTools` rules and the current session's `deny` and `ask` rules still apply.
  [settings-reference › `allowManagedPermissionRulesOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly)
- When your organization sets `allowManagedPermissionRulesOnly` in managed settings, Claude Code ignores the
  `allowed-tools` frontmatter in skills and `.claude/commands/` files from these sources:
  [settings-reference › `allowManagedPermissionRulesOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly)
  - A repository's `.claude/` directory
  - Your `~/.claude/skills/` and `~/.claude/commands/` directories, including skills synced from claude.ai
  - An `--add-dir` directory
  - Plugins declared with a `.claude-plugin` manifest inside `~/.claude/skills/` or the project's `.claude/skills/`
  - Plugins installed from a marketplace or synced from claude.ai, apart from exempt sources
  - Plugins loaded for one session only, whose ids end in `@inline`, when all of these hold:
    - The session is a Code session or Cowork session, other than a cloud session, for which the Claude Desktop app
      itself starts Claude Code
    - Your managed settings set the key, not only an embedding host's parent settings
- Skills from managed settings and bundled skills keep their `allowed-tools`. `@inline` plugins outside those Desktop
  sessions keep theirs too, except one named `anthropic-skills`. A skill's `disallowed-tools` still applies.
  [settings-reference › `allowManagedPermissionRulesOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly)
- The tools an affected skill lists go through your organization's managed rules and the normal permission prompt
  instead. Run `/status` to list each skill whose `allowed-tools` Claude Code has ignored so far in the session.
  [skills › When only managed permission rules apply](https://code.claude.com/docs/en/skills#when-only-managed-permission-rules-apply)
- To exempt the `allowed-tools` field in your own marketplace's plugins, declare that marketplace in the managed
  `extraKnownMarketplaces` setting. Without that, developers can get permission prompts for the tools that a plugin's
  skills and commands pre-approve.
  [plugins/org › Exempt plugin `allowed-tools` frontmatter from managed-only rules](https://code.claude.com/docs/en/plugins/org#exempt-plugins-from-managed-only-rules)
- `allowManagedPermissionRulesOnly` applies to that field in plugins from every source except these:
  [plugins/org › Exempt plugin `allowed-tools` frontmatter from managed-only rules](https://code.claude.com/docs/en/plugins/org#exempt-plugins-from-managed-only-rules)
  - Marketplaces in your managed settings: declared in `extraKnownMarketplaces`, or matched by a
    `strictKnownMarketplaces` entry other than a `hostPattern` or `pathPattern` entry. Entries an embedding host
    supplies as parent settings don't count.
  - Your organization's claude.ai marketplaces: one your organization added, or a default marketplace that claude.ai
    hosts itself. It counts when the developer is signed in to that organization, with or without an
    `extraKnownMarketplaces` entry. A marketplace of a member's own uploads doesn't count.
  - Anthropic: built-in plugins, and an official marketplace registered from Anthropic's GitHub organization with no
    `ref` or `path` field. In cloud sessions, synced plugins that claude.ai marks as official count too.
  - Session-only plugins, such as one loaded with `--plugin-dir`, apart from the Claude Desktop and `anthropic-skills`
    cases. To block that flag, turn on `disableSideloadFlags`.
- If `/status` lists a skill from your marketplace as ignored, check that the marketplace's entry meets the conditions
  for its type, for example:
  [plugins/org › Exempt plugin `allowed-tools` frontmatter from managed-only rules](https://code.claude.com/docs/en/plugins/org#exempt-plugins-from-managed-only-rules)
  - A `github` entry in `strictKnownMarketplaces`: its `path` field matches the path the marketplace was added with,
    or both omit it.
  - A marketplace you define inline with the `settings` source: omit `command` plugin entries, and give each `npm`
    plugin entry a `registry` field and a bare `package` name such as `@example/formatter`, with no version, URL or
    `npm:` alias in it.

## When managed settings lock hooks to plugins

- When your organization's managed settings list `hooks` in `strictPluginOnlyCustomization`, a personal or project
  skill whose frontmatter declares `hooks` loses its `allowed-tools` pre-approval, so your users get permission
  prompts for the tools that field lists. When such a skill runs in a subagent through `context: fork`, it keeps the
  pre-approval. A skill that declares no `hooks` keeps its pre-approval too.
  [skills › When managed settings lock hooks to plugins](https://code.claude.com/docs/en/skills#when-managed-settings-lock-hooks-to-plugins)
  [settings-reference › `strictPluginOnlyCustomization.hooks`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization-hooks)
- To restore the pre-approval for a personal or project skill under that setting, remove `hooks` from the skill's
  frontmatter, because its hooks don't run under that setting.
  [skills › When managed settings lock hooks to plugins](https://code.claude.com/docs/en/skills#when-managed-settings-lock-hooks-to-plugins)

## Allowing and denying skills with `Skill(...)` rules

- A few built-in commands are also available through the Skill tool, including `/init` and `/security-review`.
  Other built-in commands such as `/compact` aren't.
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)
- **Disable all skills** by denying the Skill tool in `/permissions`, with the deny rule `Skill`.
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)
- **Allow or deny specific skills** using permission rules. Permission syntax: `Skill(name)` for exact match,
  `Skill(name *)` for prefix match with any arguments. When you add allow rules, Claude isn't limited to the skills
  they name.
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)

  ```text
  # Allow rules: skip the prompt
  Skill(commit)
  Skill(review-pr *)

  # Deny specific skills
  Skill(deploy *)
  ```

- What a `deny` rule blocks beyond the name you write, by the kind of name in the rule:
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)

  | Your `deny` rule names | Example rule | Claude Code also blocks |
  | :- | :- | :- |
  | An alias | `Skill(review)` | The bundled `/code-review`, through its `/review` alias |
  | An unqualified name | `Skill(deploy)` | A [nested skill](https://code.claude.com/docs/en/skills#where-skills-live) listed as `apps/web:deploy` |
  | A [skill synced from claude.ai](https://code.claude.com/docs/en/skills#how-synced-skills-behave) | `Skill(anthropic-skills:deploy)` | That skill when Claude Desktop delivers it to a session as a plugin |
  | The plugin form of a synced skill | `Skill(deploy:deploy)` | The synced skill |
  | A skill in the [parameter form](https://code.claude.com/docs/en/permissions#match-by-input-parameter) | `Skill(skill:deploy)` | The skill whichever of its names Claude calls it by, including its alias and display name |

- Claude Code matches an `allow` rule only against the skill's own name and the name in Claude's invocation. To
  approve a synced skill without a prompt, add an `allow` rule with the name its `Use skill` prompt shows. These
  examples use names in the reserved `anthropic-skills` namespace:
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)
  - `Skill(anthropic-skills:pdf)` approves the synced `pdf` skill
  - `Skill(anthropic-skills *)` approves every synced skill in that namespace
  - `Skill(anthropic *)` doesn't cover `anthropic-skills:pdf`, because a prefix outside the namespace doesn't match
    the names inside it

## Approvals and rules for MCP skills

- When Claude tries to load an MCP skill in auto mode, the classifier replaces most prompts and decides without reading
  the skill. In Manual or `acceptEdits` mode, you see a prompt.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- In the terminal, select **Allow this version**, if shown, to skip the prompt and the classifier until the skill's
  files change. To remove the approval, delete its rule in `/permissions`.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- With an ask rule or the **Restrict to Always ask** connector option, Claude needs your approval each time it loads a
  skill, including in auto, plan and `bypassPermissions` modes. In plan mode without either, you see the prompt for
  allowed versions too, but the skill can load without a prompt in terminal sessions with bypass available.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- When you type an MCP skill's command at the prompt or send it over Remote Control, the skill can load without
  approval.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- Use a permission rule for the server: you can't skip an MCP skill's prompt with an `allow` rule for the skill's
  name.
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)
- Rules for a server named `docs`; in the terminal, run `/permissions` to add one:
  [mcp › Set rules for a server's skills](https://code.claude.com/docs/en/mcp#block-a-servers-skills-or-ask-first)

  | To | Add to | Rule |
  | :- | :- | :- |
  | Block its skills, including typed commands | `deny` | `Skill(mcp__docs__*)` |
  | Block only its `pdf` skill | `deny` | `Skill(docs:pdf)` |
  | Block its skills and tools | `deny` | `mcp__docs` |
  | See a prompt each time Claude loads one | `ask` | `Skill(mcp__docs__*)` |
  | Approve all versions of its skills | `allow` | `Skill(mcp__docs__*)` |

- Add the `allow` rule to user or managed settings. It works for servers you added at user or local scope and for
  managed servers, but not for connectors, `.mcp.json` servers or plugin servers.
  [mcp › Set rules for a server's skills](https://code.claude.com/docs/en/mcp#block-a-servers-skills-or-ask-first)
- With `deny` rules, normal resource reads from the server are still allowed. To block those on every server, along
  with the supporting files of skills you allow, deny `ReadMcpResourceTool`.
  [mcp › Set rules for a server's skills](https://code.claude.com/docs/en/mcp#block-a-servers-skills-or-ask-first)

## Hooks on skill invocation

- A `PreToolUse` hook matching the `Skill` tool fires only when Claude calls the tool, but typing `/skillname`
  directly bypasses `PreToolUse`. `UserPromptExpansion` fires on that direct path. It matches on `command_name`;
  leave the matcher empty to fire on every prompt-type command. For example, a hook matching `deploy` can block
  `/deploy` unless an approval file is present, or a hook matching a review skill can append the team's review
  checklist as `additionalContext`. It can also inject context for a particular skill.
  [hooks › UserPromptExpansion](https://code.claude.com/docs/en/hooks#userpromptexpansion)
- When the prompt is a skill or custom command you typed, such as `/deploy staging`, a `UserPromptSubmit` hook
  receives that line as you typed it rather than the expanded skill content. If the hook blocks the prompt, the
  command doesn't run, so shell commands the skill injects with `` !`<command>` `` don't run either. To match on the
  command's name or arguments instead, use `UserPromptExpansion`. In the VS Code extension, the `prompt` field can
  include your open file's path or selected text before the command, so a hook checking the start can miss it.
  [hooks › UserPromptSubmit input](https://code.claude.com/docs/en/hooks#userpromptsubmit-input)
- `UserPromptExpansion` hooks receive `expansion_type` and `command_name` in addition to the common input fields.
  `expansion_type` is `slash_command` for skill and custom commands.
  [hooks › UserPromptExpansion input](https://code.claude.com/docs/en/hooks#userpromptexpansion-input)
- In a `UserPromptExpansion` hook's output, `"decision": "block"` prevents the command from expanding, and `reason`
  is shown to the user. `additionalContext` is a string added to Claude's context alongside the expanded prompt.
  A hook that blocks by exiting 2 routes the same way as `reason`: the block message shows the stderr text to the
  user.
  [hooks › UserPromptExpansion decision control](https://code.claude.com/docs/en/hooks#userpromptexpansion-decision-control)

## Not stated by the documentation

- Stated for Claude invoking a skill through the Skill tool; the documentation does not say whether `Skill` deny
  rules stop you typing `/name` directly, except for an MCP server's skills.
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)
- Stated for injected commands that deny and ask rules still apply despite `allowed-tools`; the documentation does not
  say the same for Claude's own calls to the listed tools.
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
