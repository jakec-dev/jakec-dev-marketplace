# Skills from MCP servers

Finding, approving and limiting the skills an MCP server provides, and turning them on or off.

## Contents

- Finding and calling
- Approval
- Permission rules for a server's skills
- Scanning and limits
- Where MCP skills work
- Turning skills on for Team and Enterprise
- Turning skills on for cloud providers
- Restricting and turning off
- Troubleshooting
- Not stated by the documentation

## Finding and calling

- With Skills over MCP, a server can provide skills alongside its tools. This works for claude.ai connectors, servers
  you add and servers from plugins. To serve skills from a server you build, implement the
  [Skills extension](https://modelcontextprotocol.io/extensions/skills/overview).
  [mcp › Use skills from MCP servers](https://code.claude.com/docs/en/mcp#use-skills-from-mcp-servers)
- To find a skill, type `/` at the prompt. In the terminal you can also run `/skills`. To use a skill, ask Claude, or
  type its name as a command.
  [mcp › Find and call MCP skills by name](https://code.claude.com/docs/en/mcp#run-an-mcp-skill)
- A skill's name is `<server>:<skill>`, so a `pdf` skill on a server you added as `docs` runs as
  `/docs:pdf report.pdf`. Connector and plugin servers add a prefix, such as `claude_ai_Docs:pdf` in the terminal for a
  connector named Docs, or `plugin_my-plugin_docs:pdf` for a `docs` server from `my-plugin`. In `<server>`, spaces and
  punctuation other than `-` become `_`.
  [mcp › Find and call MCP skills by name](https://code.claude.com/docs/en/mcp#run-an-mcp-skill)
- Claude reads a skill's supporting files from the server as MCP resources.
  [skills › Skills from MCP servers](https://code.claude.com/docs/en/skills#skills-from-mcp-servers)
- You can't use these features of local skills in an MCP skill:
  [skills › Features Claude Code ignores in MCP skills](https://code.claude.com/docs/en/skills#features-claude-code-ignores-in-mcp-skills)
  - Frontmatter fields: `allowed-tools`, `disallowed-tools`, `hooks`, `model`, `effort`, `context`, `agent`,
    `background`, `shell`, `paths` and `metadata`
  - `!` commands
  - `@` file references
  - `${CLAUDE_PROJECT_DIR}` and `${CLAUDE_SESSION_ID}` substitution

## Approval

- When Claude tries to load an MCP skill in auto mode, the classifier replaces most prompts and decides without reading
  the skill. In Manual or `acceptEdits` mode, you see a prompt.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- In the terminal, select **Allow this version**, if shown, to skip the prompt and the classifier until the skill's
  files change. To remove the approval, delete its rule in `/permissions`.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- With an `ask` rule or the **Restrict to Always ask** connector option, Claude needs your approval each time it loads a
  skill, including in auto, plan and `bypassPermissions` modes.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- In plan mode without an `ask` rule or **Restrict to Always ask**, you see the prompt for allowed versions too, but the
  skill can load without a prompt in terminal sessions with bypass available.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)
- When you type a skill's command at the prompt or send it over Remote Control, the skill can load without approval.
  [mcp › Approvals for MCP skills](https://code.claude.com/docs/en/mcp#approvals-for-mcp-skills)

## Permission rules for a server's skills

- Add a permission rule to block an MCP server's skills, see a prompt each time Claude loads one, or skip the prompt.
  In the terminal, run `/permissions` to add one. These examples use `docs` as the server name:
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
- You can't skip an MCP skill's prompt with an `allow` rule for the skill's name: set a rule for its server.
  [skills › Restrict Claude's skill access](https://code.claude.com/docs/en/skills#restrict-claude’s-skill-access)
- With `deny` rules, normal resource reads from the server are still allowed. To block those on every server, along with
  the supporting files of skills you allow, deny `ReadMcpResourceTool`.
  [mcp › Set rules for a server's skills](https://code.claude.com/docs/en/mcp#block-a-servers-skills-or-ask-first)

## Scanning and limits

- Skills can direct Claude to run code, and servers can change skills at any time. Add only servers you trust.
  [mcp › Security scanning for MCP skills](https://code.claude.com/docs/en/mcp#safety-of-mcp-skills)
- Anthropic scans skills from some connectors, with exceptions and limitations. In some organisations, including those
  with zero data retention or customer-managed encryption keys, connector skills load without a scan after an Owner
  turns on the **Skills over MCP** setting.
  [mcp › Security scanning for MCP skills](https://code.claude.com/docs/en/mcp#safety-of-mcp-skills)
- Otherwise, for these connectors, a skill version can load only after its scan finishes, and a version that fails the
  scan is blocked:
  [mcp › Security scanning for MCP skills](https://code.claude.com/docs/en/mcp#safety-of-mcp-skills)
  - Third-party Directory connectors you add on claude.ai
  - Custom connectors, while your Enterprise organisation keeps security scanning turned on in the **Policy** tab or
    page of **Organization settings**. The setting is named **Plugin security scanning** or
    **Skill and plugin security scanning**.
- Anthropic doesn't scan skills from other connectors or servers, including Directory servers added with
  `claude mcp add`.
  [mcp › Security scanning for MCP skills](https://code.claude.com/docs/en/mcp#safety-of-mcp-skills)
- Each server shows up to 100 skills.
  [mcp › MCP skill limitations](https://code.claude.com/docs/en/mcp#limitations-of-mcp-skills)
- Scanned skills have these limits:
  [mcp › MCP skill limitations](https://code.claude.com/docs/en/mcp#limitations-of-mcp-skills)
  - Size: 16 MiB and 512 files per skill.
  - Files the scan can skip: PNG, JPEG, GIF, BMP, ICO, SVG, PDF, WOFF, WOFF2, TTF, EOT, MP3, MP4, WAV, AVI, MOV, and
    common dependency lock files.
  - Unsupported files: skills with a `.zip` archive or a system file such as `.DS_Store` don't load. A skill can fail
    the scan if it has compiled code, minified code, or an archive the scan can't open.

## Where MCP skills work

- Whether MCP skills are on depends on how you sign in, subject to the conditions below:
  [mcp › MCP skill availability](https://code.claude.com/docs/en/mcp#requirements-for-skills-from-mcp-servers)

  | Sign-in | MCP skills |
  | :- | :- |
  | `/login` on a Pro, Max or Ultra plan | On |
  | `/login` on a Team or Enterprise plan | Off until your organisation turns them on. On by default from January 21, 2027 |
  | A cloud provider such as Amazon Bedrock | Off until your administrator turns them on |
  | An API key or a Console login | On |
  | A long-lived token from a Pro, Max, Ultra, Team or Enterprise plan | On |

- With an API key, a Console login or a long-lived token, claude.ai connectors don't load, so you can use skills only
  from other MCP servers.
  [mcp › MCP skill availability](https://code.claude.com/docs/en/mcp#requirements-for-skills-from-mcp-servers)
- With those three sign-ins, MCP skills are off if your organisation uses zero data retention or customer-managed
  encryption keys, or has product feedback turned off.
  [mcp › Where MCP skills are supported](https://code.claude.com/docs/en/mcp#where-mcp-skills-are-supported)
- You can use MCP skills in a terminal, including in JetBrains IDEs. You need a Fable model, or Claude Opus 4.8,
  Sonnet 5, Haiku 5.5, or later.
  [mcp › Where MCP skills are supported](https://code.claude.com/docs/en/mcp#where-mcp-skills-are-supported)
- Unless you use a cloud provider, you need a direct connection to Anthropic with feature flag fetching on.
  [mcp › Where MCP skills are supported](https://code.claude.com/docs/en/mcp#where-mcp-skills-are-supported)
- MCP skills aren't supported in these setups:
  [mcp › Where MCP skills are supported](https://code.claude.com/docs/en/mcp#where-mcp-skills-are-supported)
  - Sessions: `claude -p`, GitHub Actions and the Agent SDK.
  - `claude remote-control` server mode: Team and Enterprise plans, and sessions you didn't start at claude.ai/code or
    in the Desktop or mobile app.
  - Connections: a custom `ANTHROPIC_BASE_URL`, `apiKeyHelper` and `ANTHROPIC_AUTH_TOKEN`. On a cloud provider, the
    endpoint requirement under Turning skills on for cloud providers applies instead.
  - Compliance: organisations with HIPAA enabled. On a cloud provider, your administrator decides instead.

## Turning skills on for Team and Enterprise

- To turn on MCP skills for Team or Enterprise members who sign in with `/login`:
  [mcp › Turn on MCP skills for organizations](https://code.claude.com/docs/en/mcp#turn-on-skills-for-an-organization)
  - Connectors: an Owner turns on the **Skills over MCP** setting in **Organization settings > Connectors**. Your
    organisation's **Plugins and skills** setting must also be on.
  - Other servers, including plugin servers: set `disableDirectMcpSkills` to `false` in managed settings, in the
    highest-ranked admin source you use.
- If your Enterprise organisation uses custom roles, also turn on the **Skills over MCP** permission in
  **Organization settings > Roles** for each role whose members need skills from connectors.
  [mcp › Turn on MCP skills for organizations](https://code.claude.com/docs/en/mcp#turn-on-skills-for-an-organization)
- Turn skills on only if you trust your members' servers: skill instructions or code can make Claude take unintended
  actions, including through prompt injection.
  [mcp › Turn on MCP skills for organizations](https://code.claude.com/docs/en/mcp#turn-on-skills-for-an-organization)
- On January 21, 2027, MCP skills turn on by default for Team and Enterprise members who sign in with `/login`. The
  default stays off for organisations with a compliance setting such as HIPAA, zero data retention or customer-managed
  encryption keys.
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)
- To keep MCP skills off, change both of these settings before January 21, 2027:
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)
  - Connectors: an Owner selects **Keep disabled** for **Skills over MCP** in **Organization settings > Connectors**.
    If the Owner doesn't see the **Keep disabled** button, connector skills don't change on January 21.
  - Other servers, including plugin servers: set `disableDirectMcpSkills` to `true` in a managed settings source you
    already use. With a managed settings file or MDM policy, this also turns off these servers' skills for other
    sign-ins, such as API keys.
- If you leave `disableDirectMcpSkills` unset, skills from servers other than connectors turn on with the default
  change in terminal, VS Code and local Desktop app sessions.
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)
- If you turn on the **Plugins and skills** setting after January 21, 2027, the **Skills over MCP** setting can turn on
  too, so confirm that it's still off.
  [mcp › Keep MCP skills off when the Team and Enterprise default changes](https://code.claude.com/docs/en/mcp#mcp-skills-default-change)

## Turning skills on for cloud providers

- Set `disableDirectMcpSkills` to `false` in managed settings, in the highest-ranked admin source that reaches cloud
  provider sessions. If that source already sets it to `false` for Team or Enterprise members, MCP skills turn on for
  cloud provider sessions too.
  [mcp › Turn on MCP skills on cloud providers](https://code.claude.com/docs/en/mcp#mcp-skills-on-cloud-providers)
- These cloud providers support MCP skills: Amazon Bedrock, Claude Platform on AWS, Google Cloud's Agent Platform,
  Claude Models on Google Cloud (Anthropic managed) and Microsoft Foundry. Developers also need a supported model and
  session type.
  [mcp › Turn on MCP skills on cloud providers](https://code.claude.com/docs/en/mcp#mcp-skills-on-cloud-providers)
- Before you set it to `false`, check:
  [mcp › Turn on MCP skills on cloud providers](https://code.claude.com/docs/en/mcp#mcp-skills-on-cloud-providers)
  - MCP servers: turn skills on only if you trust the servers your developers add. Anthropic doesn't scan these skills.
  - Endpoints: connect Claude Code to your cloud provider's endpoint. MCP skills stay off when Claude Code connects
    through a Claude apps gateway, or when `ANTHROPIC_BEDROCK_BASE_URL` or a similar variable points at a proxy or LLM
    gateway.
  - Compliance: decide whether your HIPAA or zero data retention requirements allow MCP skills. On a cloud provider,
    Claude Code doesn't check the compliance settings of your Anthropic organisation.

## Restricting and turning off

- To block one connector's skills, including typed commands, and keep its tools available, open the connector in
  **Organization settings > Connectors** and turn off the **Skills from this connector** switch.
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
- To restrict a connector's skills and unconfigured tools together, change
  **Default restriction for unconfigured tools**:
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
  - **Restrict to Always ask**: Claude needs approval each time it loads a skill.
  - **Restrict to Blocked**: no skill loads, including typed commands.
- Per-tool connector controls don't apply to skills.
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
- On devices you manage, developers can sign in with a personal plan, an API key or a long-lived token, where your
  organisation's defaults don't apply. To turn skills off on those devices, set these keys to `true` in a managed
  settings file or MDM policy:
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
  - `disableDirectMcpSkills`: turns off skills from servers other than connectors.
  - `disableClaudeAiConnectors`: turns off the connectors Claude Code fetches, including their skills and tools.
- Normal resource reads from MCP servers are still allowed when skills are turned off.
  [mcp › Restrict MCP skills for organizations](https://code.claude.com/docs/en/mcp#restrict-mcp-skills-for-organizations)
- If any admin source sets `disableDirectMcpSkills` to `true`, the skills stay off.
  [settings-reference › `disableDirectMcpSkills`](https://code.claude.com/docs/en/settings-reference#disabledirectmcpskills)
- Claude Code ignores a `disableDirectMcpSkills` value of `false` in the Windows HKCU registry.
  [settings-reference › `disableDirectMcpSkills`](https://code.claude.com/docs/en/settings-reference#disabledirectmcpskills)
- The managed `"skills"` lock in `strictPluginOnlyCustomization` also blocks skills from MCP servers that users,
  projects and `--mcp-config` add. Skills from claude.ai connectors still load.
  [settings-reference › `strictPluginOnlyCustomization.skills`](https://code.claude.com/docs/en/settings-reference#strictpluginonlycustomization-skills)

## Troubleshooting

- If skills from MCP servers are missing, check the supported setups, approval, the `claude --debug=mcp` log and these
  cases:
  [mcp › Troubleshoot MCP skills](https://code.claude.com/docs/en/mcp#troubleshoot-mcp-skills)

  | What you see | What to do |
  | :- | :- |
  | A **Features** row in `/status` that names a variable, such as `DISABLE_TELEMETRY` | Unset the variable to turn [feature flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching) on, then restart Claude Code |
  | `Unknown command`, or Claude treats the command as text | Send it again. |
  | `Claude Code could not read whether your organization limits this connector` in a prompt | Restart Claude Code |
  | `scan of this skill has no result yet` | Retry in a minute, and again after 15 minutes. If you still see the message, ask the connector's provider to check for causes such as an [unsupported `.zip` archive](https://code.claude.com/docs/en/mcp#limitations-of-mcp-skills). |
  | `scan stopped this version` | Tell the connector's provider |
  | A connector or server shows tools but no skills | Ask its provider whether it serves skills to Claude Code. Anthropic keeps skills off for some connectors. |
  | No **Protocol** row on a connected server's `/mcp` page | Confirm the server supports [MCP revision](https://code.claude.com/docs/en/mcp#mcp-client-runtimes) 2026-07-28 or later, over HTTP or stdio. If a stdio server takes over 3 seconds to start, change its command from `npx` to the installed program, then select **Reconnect**. |

## Not stated by the documentation

- Whether `skillOverrides`, or the visibility cycle in `/skills`, applies to skills from MCP servers.
  [skills › Override skill visibility from settings](https://code.claude.com/docs/en/skills#override-skill-visibility-from-settings)
