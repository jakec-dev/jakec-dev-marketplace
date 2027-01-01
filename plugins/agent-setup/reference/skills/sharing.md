# Sharing skills

Getting skills to more people or sessions: committing them, plugins, managed deployment, added directories, skills
synced from claude.ai and skills from MCP servers.

## Contents

- Scopes for sharing
- Added directories
- Directories listed in settings
- Skills synced from claude.ai
- What a synced skill can do
- Skills from MCP servers
- Not stated by the documentation

## Scopes for sharing

- Skills can be distributed at different scopes depending on your audience:
  [skills › Share skills](https://code.claude.com/docs/en/skills#share-skills)
  - **Project skills**: Commit `.claude/skills/` to version control
  - **Plugins**: Create a `skills/` directory in your [plugin](https://code.claude.com/docs/en/plugins/overview)
  - **Managed**: Deploy organization-wide through [managed settings](https://code.claude.com/docs/en/managed-settings)

## Added directories

- When you add a directory with `--add-dir` or `/add-dir`, Claude Code loads the skills in that directory's
  `.claude/skills/`, along with its `.claude/commands/` and `.claude/agents/`. Directories the Agent SDK adds through
  `additionalDirectories` in TypeScript or `add_dirs` in Python load the same way, because the SDK passes them as
  `--add-dir`.
  [skills › Load skills from a directory outside the project](https://code.claude.com/docs/en/skills#skills-from-additional-directories)
- These loads depend on the `project` setting source, which is on by default. A `strictPluginOnlyCustomization`
  policy, bare mode, and `--safe-mode` each restrict them further.
  [skills › Load skills from a directory outside the project](https://code.claude.com/docs/en/skills#skills-from-additional-directories)
- Skills, commands, and subagents from any flag-added directory load through the `project` setting source, so they
  don't load when you exclude that source with `--setting-sources` on the CLI or `settingSources` in the SDK.
  [permissions › Additional directories grant file access, not configuration](https://code.claude.com/docs/en/permissions#additional-directories-grant-file-access-not-configuration)
- Most `.claude/` configuration is not discovered from added directories. Skills and command files are among the
  exceptions, and the exceptions apply to directories added with the `--add-dir` flag or the `/add-dir` command,
  including directories the Agent SDK adds through the flag. A `permissions.additionalDirectories` entry loads skills
  and command files only when you list it in `.claude/settings.local.json`.
  [permissions › Additional directories grant file access, not configuration](https://code.claude.com/docs/en/permissions#additional-directories-grant-file-access-not-configuration)

  | Configuration | Loaded from `--add-dir` |
  | :- | :- |
  | [Skills](https://code.claude.com/docs/en/skills) in `.claude/skills/` | Yes, with live reload |
  | [Command files](https://code.claude.com/docs/en/skills#where-skills-live) in `.claude/commands/` | Yes, without live reload. When the added directory and your project both define a command with the same name, Claude Code runs your project's command |

- To load the skills, commands, and subagents from a subdirectory of your primary working directory mid-session, run
  `/add-dir` with that subdirectory's path. Claude Code loads them for the rest of the session without adding a
  working directory.
  [permissions › Additional directories grant file access, not configuration](https://code.claude.com/docs/en/permissions#additional-directories-grant-file-access-not-configuration)
- You already have file access to a subdirectory of the working directory, so `/add-dir` for one only loads its
  skills, commands, and agents. Before loading them, Claude Code checks that the directory's real location,
  with any symlinks resolved, is inside the working directory. When it can't resolve that location, it loads nothing
  and shows this message:
  [errors › Directory couldn't be resolved to a real location](https://code.claude.com/docs/en/errors#directory-couldnt-be-resolved-to-a-real-location)

  ```text
  packages/app couldn't be resolved to a real location, so its skills, commands, and agents weren't loaded. Check that it is a directory inside the working directory and try again.
  ```

  - Check that the path names a real directory inside the working directory, then run `/add-dir` again. The message
    doesn't change your file access; it only reports that the directory's `.claude/` content wasn't loaded.

## Directories listed in settings

- You can load skills and commands from a directory you list in `.claude/settings.local.json` when the directory is
  outside your other working directories. If your project isn't in a Git repository, or Git has ever tracked
  `.claude/settings.local.json`, pass the directory with the `--add-dir` flag instead. Otherwise, list the directory,
  then trust it and your project:
  [permissions › Load skills from a directory listed in `settings.local.json`](https://code.claude.com/docs/en/permissions#load-skills-from-a-listed-directory)
  1. List the directory under `permissions.additionalDirectories` in your project's `.claude/settings.local.json`
     file. Skip this step if you saved the directory in this project with **Yes, and remember this directory** in
     `/add-dir`.
  2. Start Claude Code in the listed directory and accept the trust dialog if it appears.
  3. Start Claude Code in your project. If the trust dialog appears, accept it, then restart Claude Code.

## Skills synced from claude.ai

- If you use Cowork or cloud sessions, or sign in to Claude Code in your terminal with a claude.ai account, Claude Code
  loads the skills enabled for your claude.ai account, with no setup on your part. Those skills include the ones you
  create or turn on in your claude.ai settings, skills your organization provides there, and Anthropic's built-in
  skills such as `pdf` and `xlsx`.
  [skills › Skills synced from claude.ai](https://code.claude.com/docs/en/skills#how-synced-skills-behave)
- Claude Code downloads a synced skill from your account rather than reading a file you wrote on the machine where the
  session runs, so it applies rules to synced skills that don't apply to skills in the skills locations.
  [skills › Skills synced from claude.ai](https://code.claude.com/docs/en/skills#how-synced-skills-behave)
- In Cowork and cloud sessions, Claude Code loads those skills. In terminal sessions, it syncs them in sessions where
  you sign in with your claude.ai account, and downloads them in the background when the session starts.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
- A short non-interactive run can finish before a newly added skill downloads, in which case a later session downloads
  it. On a machine that hasn't synced your skills before, set `CLAUDE_CODE_SYNC_SKILLS` to `1` to make the run wait
  for the skill list before it answers the prompt.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
- `CLAUDE_CODE_SYNC_SKILLS`: set to `1` to make Claude Code download the skills enabled for your claude.ai account. A
  `-p` run on a machine that hasn't synced skills before also waits up to `CLAUDE_CODE_SYNC_SKILLS_WAIT_TIMEOUT_MS`
  for the skill list. Requires claude.ai authentication. Terminal sessions where you sign in with your claude.ai
  account sync these skills without this variable.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_SYNC_SKILLS_WAIT_TIMEOUT_MS`: timeout in milliseconds for that skill list wait (default: 5000). When
  exceeded, the first query runs with whichever skills have arrived.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Project and local settings can't set `CLAUDE_CODE_SYNC_SKILLS` in `env`: Claude Code drops it and logs a warning you
  can see with `claude --debug`. Set it in your shell, user settings, or managed settings instead.
  [settings-reference › Variables Claude Code ignores in `env`](https://code.claude.com/docs/en/settings-reference#variables-claude-code-ignores-in-env)
- To sync skills without `CLAUDE_CODE_SYNC_SKILLS`, a terminal session needs both a `/login` sign-in with your
  claude.ai account and feature-flag fetching. If you set only `DISABLE_TELEMETRY` or `DO_NOT_TRACK`, which turn
  fetching off, you can still sync, unless you also point `ANTHROPIC_BASE_URL` at a host other than Anthropic's.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
- Without `CLAUDE_CODE_SYNC_SKILLS`, a terminal session doesn't sync skills when a profile or federation credential
  ranks above your login or you set `ANTHROPIC_AUTH_TOKEN`, `CLAUDE_CODE_OAUTH_TOKEN`, or `apiKeyHelper`. With or
  without that variable, terminal sessions that don't sync include:
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
  - A session with only `CLAUDE_CODE_OAUTH_TOKEN` and no account in `~/.claude.json`, or with no claude.ai
    credential, such as one with only an API key
  - A Claude apps gateway session, one on a third-party provider such as Amazon Bedrock, or one where you set
    `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`
  - A session in bare mode or one you start with `--safe-mode`
  - A session where managed settings lock skills to plugin sources, or one you start with a `--setting-sources` list
    that omits `user`
- Claude Code skips the feature-flag fetch in these sessions:
  [env-vars › Features that need feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching)
  - A session where you set `CLAUDE_CODE_DISABLE_FEATURE_FLAGS`, `DISABLE_TELEMETRY`, `DO_NOT_TRACK`, or
    `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`. What each variable's row says about fetching:
    [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
    - `CLAUDE_CODE_DISABLE_FEATURE_FLAGS`: set to `1`, it turns off feature-flag fetching. The older name,
      `DISABLE_GROWTHBOOK`, still works.
    - `DISABLE_TELEMETRY`: setting it to `0` or `false` still opts out; it also disables feature-flag fetching.
    - `DO_NOT_TRACK`: set to `1`, it has the same effect as `DISABLE_TELEMETRY`, including on fetching. Claude Code
      reads it as a standard boolean, so `0` leaves telemetry on.
    - `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`: setting it to `0` or `false` still disables this traffic; it also
      disables feature-flag fetching.
  - A session on a third-party provider, such as Amazon Bedrock, Claude Platform on AWS, Google Cloud's Agent
    Platform, or Microsoft Foundry, unless a host platform that embeds Claude Code sets
    `CLAUDE_CODE_PROVIDER_MANAGED_BY_HOST`
    [env-vars › Features that need feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching)
  - A Claude apps gateway session
    [env-vars › Features that need feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching)
  - A session that the VS Code extension starts while VS Code's telemetry setting is off
    [env-vars › Features that need feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching)
- If you sign in with `/login` during a session, restart Claude Code to start syncing.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
- Claude Code downloads synced skills and never uploads them. If you or Claude edit a file under
  `~/.claude/skills/synced/`, the change isn't saved to your claude.ai account, and a later sync can overwrite or
  remove it. To change a synced skill, update it on claude.ai; the next sync downloads the new version.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
- To see which skills synced, run `/skills`; the menu lists them under `claude.ai sync`.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)
- Some of Anthropic's skills, such as `pdf` and `xlsx`, always sync. For the rest, turn a skill on or off in your
  skills settings on claude.ai to change whether it syncs.
  [skills › Where synced skills load](https://code.claude.com/docs/en/skills#where-synced-skills-load)

## What a synced skill can do

- A synced skill's `allowed-tools` field applies in terminal, VS Code, and Agent SDK sessions on your machine. If
  your organization turns on the `allowManagedPermissionRulesOnly` setting, the field doesn't apply.
  [skills › How Claude Code handles the frontmatter of a synced skill](https://code.claude.com/docs/en/skills#how-claude-code-handles-the-frontmatter-of-a-synced-skill)
- Claude Code sanitizes the display text a synced skill supplies, such as its description. It removes control
  characters, and in text that reaches Claude, such as the description, it also escapes angle brackets so the text
  can't imitate Claude Code's internal formatting.
  [skills › How Claude Code handles the frontmatter of a synced skill](https://code.claude.com/docs/en/skills#how-claude-code-handles-the-frontmatter-of-a-synced-skill)
- What Claude Code does with a synced skill's body depends on where the session runs:
  [skills › How Claude Code handles the body of a synced skill](https://code.claude.com/docs/en/skills#how-claude-code-handles-the-body-of-a-synced-skill)
  - In a cloud session, `!` commands can run under the usual permission checks.
  - In a Cowork session on your desktop, the body keeps the behavior a local skill has, except that Claude Code
    replaces every `!` command line with the `disableSkillShellExecution` placeholder, as it does for every skill you
    supply there.
  - In a terminal or VS Code session, `!` commands can run under the usual permission checks. To stop them, turn on the
    `disableSkillShellExecution` setting, which also stops `!` commands in your own skills and in plugins.
  - In a terminal or VS Code session, a synced skill's `!` lines, `@` file references, and `${CLAUDE_PROJECT_DIR}` and
    `${CLAUDE_SESSION_ID}` placeholders can also reach Claude as literal text.

## Skills from MCP servers

- Put each skill in either the plugin or the MCP server, because a skill in both can appear twice, such as
  `my-plugin:pdf` and `docs:pdf`.
  [mcp › Choose between plugin skills and MCP skills](https://code.claude.com/docs/en/mcp#choose-between-plugin-skills-and-mcp-skills)
- For Team and Enterprise members who sign in with `/login`, MCP server skills are off until they're turned on. From
  January 21, 2027 they're on by default, except for organizations with a compliance setting such as HIPAA. To turn
  them on:
  [mcp › Turn on MCP skills for organizations](https://code.claude.com/docs/en/mcp#turn-on-skills-for-an-organization)
  - **Connectors**: an Owner turns on the **Skills over MCP** setting in **Organization settings > Connectors**. Your
    organization's **Plugins and skills** setting must also be on.
  - **Other servers, including plugin servers**: set `disableDirectMcpSkills` to `false` in managed settings, in the
    highest-ranked admin source you use. For cloud sessions, set it in server-managed settings, after you check how
    they affect your device settings.
  - If your Enterprise organization uses custom roles, also turn on the **Skills over MCP** permission in
    **Organization settings > Roles** for each role whose members need skills from connectors.
- Turn skills on only if you trust your members' servers: skill instructions or code can make Claude take unintended
  actions, including through prompt injection.
  [mcp › Turn on MCP skills for organizations](https://code.claude.com/docs/en/mcp#turn-on-skills-for-an-organization)
- On a cloud provider, set `disableDirectMcpSkills` to `false` in managed settings, in the highest-ranked admin source
  that reaches cloud provider sessions. If that source already sets it to `false` for Team or Enterprise members, MCP
  skills turn on for cloud provider sessions too.
  [mcp › Turn on MCP skills on cloud providers](https://code.claude.com/docs/en/mcp#mcp-skills-on-cloud-providers)
- Amazon Bedrock, Claude Platform on AWS, Google Cloud's Agent Platform, Claude Models on Google Cloud (Anthropic
  managed), and Microsoft Foundry support MCP skills. Developers also need a supported model and session type.
  [mcp › Turn on MCP skills on cloud providers](https://code.claude.com/docs/en/mcp#mcp-skills-on-cloud-providers)
- Before you turn them on for a cloud provider, check:
  [mcp › Turn on MCP skills on cloud providers](https://code.claude.com/docs/en/mcp#mcp-skills-on-cloud-providers)
  - **MCP servers**: turn skills on only if you trust the servers that your developers add. Anthropic doesn't scan
    these skills.
  - **Endpoints**: connect Claude Code to your cloud provider's endpoint. MCP skills stay off when Claude Code connects
    through a Claude apps gateway, or when `ANTHROPIC_BEDROCK_BASE_URL` or a similar variable points at a proxy or LLM
    gateway.
  - **Compliance**: decide whether your HIPAA or zero data retention requirements allow MCP skills. On a cloud
    provider, Claude Code doesn't check the compliance settings of your Anthropic organization.

## Not stated by the documentation

- The wait for the skill list is described for a `-p` run on a machine that hasn't synced skills before; the
  documentation does not say whether `CLAUDE_CODE_SYNC_SKILLS` makes an interactive session's first query wait.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- The documentation does not say whether skills loaded from a directory listed in `.claude/settings.local.json` reload
  when their files change.
  [permissions › Load skills from a directory listed in `settings.local.json`](https://code.claude.com/docs/en/permissions#load-skills-from-a-listed-directory)
