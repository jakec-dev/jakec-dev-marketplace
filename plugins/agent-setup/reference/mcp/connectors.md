# Connectors from claude.ai

How connectors, the MCP servers added in claude.ai, reach Claude Code, what controls them, how they take files and how
to turn them off.

## Contents

- Where connectors come from
- When a connector is missing or needs signing in
- Adding a connector from the terminal
- Messages from `claude mcp add --web`
- Organization and tool approval controls
- Sending files to a connector
- Turning connectors off

## Where connectors come from

- If you've logged into Claude Code with a claude.ai account, MCP servers you've added in claude.ai, known as
  connectors, are automatically available in Claude Code. Add them at
  `claude.ai/customize/connectors` (on Team and Enterprise plans, an Owner can
  add them for the organization), complete any required authentication in claude.ai, and view and manage them with
  `/mcp`, which shows that they come from claude.ai.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- Anthropic also provides some connectors itself, without you or an Owner adding them. On accounts where Claude Docs is
  available, `/mcp` lists `claude.ai Claude Docs` with no setup, and Claude uses it when you ask for a document meant
  for other people. You can turn off only this connector, as under Turning connectors off.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- Claude Code marks a connector `managed` in `/mcp` and in the `/plugin` manager when your organization manages its
  authentication in claude.ai. This doesn't change how Claude Code connects to it or applies your organization's tool
  controls.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- Connectors you have never signed in to are collapsed behind a `Show unused connectors` row at the end of the
  claude.ai section of `/mcp`; select it to expand them. A connector you signed in to before stays visible even when it
  needs re-authentication.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- A server you've added in Claude Code takes precedence over a claude.ai connector that points at the same URL. `/mcp`
  then lists the connector as hidden and shows how to remove the duplicate if you'd rather use the connector.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- Some Anthropic-hosted connectors, such as Microsoft 365, Gmail and Google Calendar, don't support local OAuth from
  Claude Code. When a server you added with `claude mcp add` or in `.mcp.json` points at one of these hosts and you
  sign in with `/mcp` or `claude mcp login`, Claude Code shows `is Anthropic-hosted and doesn't support local OAuth`.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
  - The hosts include `microsoft365.mcp.claude.com`, `gmail.mcp.claude.com` and `gcal.mcp.claude.com`.
  - Remove your entry with `claude mcp remove <name>`, so it can't hide the connector at the same URL, then connect the
    service at `claude.ai/customize/connectors` with the account you use in Claude Code. The connector then appears in
    Claude Code automatically if your active authentication method is a claude.ai subscription login.
    [errors › Server is Anthropic-hosted and doesn't support local OAuth](https://code.claude.com/docs/en/errors#anthropic-hosted-and-doesnt-support-local-oauth)
- In terminal and JetBrains sessions Claude Code fetches connectors from claude.ai itself, and the settings in this file
  and managed MCP configuration govern them. In cloud sessions the cloud host passes them in, and in the desktop
  app's local and SSH sessions the app delivers them.
  [mcp › How connectors reach Claude Code](https://code.claude.com/docs/en/mcp#how-connectors-reach-claude-code)
- Connector traffic routes through `mcp-proxy.anthropic.com`, so allow it in your proxy configuration and firewall
  rules. Connectors are enabled by default for claude.ai-authenticated users.
  [network-config › Network access requirements](https://code.claude.com/docs/en/network-config#network-access-requirements)

## When a connector is missing or needs signing in

- For a connector delivered to a cloud session, reconnect it at `claude.ai/customize/connectors` when it needs
  authorizing again. The session uses the authorization you granted in claude.ai.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
- Connectors are fetched only when your active authentication method is a claude.ai subscription login. They aren't
  loaded, even if you previously ran `/login`, when:
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
  - `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` or `apiKeyHelper` is active.
  - A third-party provider such as Amazon Bedrock or Google Cloud's Agent Platform is active.
  - `ANTHROPIC_PROFILE`, the federation variables or an active Anthropic profile supplies the credential.
  - `CLAUDE_CODE_OAUTH_TOKEN` holds a token from `claude setup-token`.
- If `/mcp` doesn't list a connector you added, run `/status` to see which authentication method is active. Unset the
  environment variable, remove the `apiKeyHelper` setting or switch off the profile, then run `/login` and select your
  claude.ai account.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- If a temporary network problem keeps the connector list from loading at session start, Claude Code retries the fetch
  up to three times in the background. If the connectors still haven't appeared, restart Claude Code.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- If `/mcp` shows a connector as `session token rejected`, or its detail view shows
  `claude.ai rejected the session token`, claude.ai rejected the token from your Claude Code login, and authorizing the
  connector again doesn't clear it. Run `/login`, then reconnect the connector from `/mcp`.
  [mcp › Use MCP servers from claude.ai](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai)
- When a connector needs authentication in a session you drive over Remote Control, run
  `claude mcp login "claude.ai <name>" --no-browser` in a terminal on the machine where the session runs. It prints a
  claude.ai link and exits; finish authorizing in your browser. A new session then connects with no further step. In
  the running session, run `/mcp reconnect claude.ai <name>`, without quotes.
  [remote-control › Authorize a connector again from your shell](https://code.claude.com/docs/en/remote-control#authorize-a-connector-again-from-your-shell)

  ```bash
  claude mcp login "claude.ai Slack" --no-browser
  ```

## Adding a connector from the terminal

- `claude mcp add --web <name> <url>` adds a remote MCP server with an `https://` address to your claude.ai account as
  a connector. It needs a claude.ai login on a Pro, Max, Ultra, Team or Enterprise plan. Your Claude Code
  configuration doesn't change: to add the server there instead, or to set a scope, headers or OAuth options, use
  `claude mcp add --transport http`. Put the address in quotes if it has a `?` or `&`.
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)

  ```bash
  claude mcp add --web notion https://mcp.notion.com/mcp
  ```

- Claude Code usually opens claude.ai in your browser; if none opens, visit the printed link. Use the same account and
  organization on claude.ai that Claude Code is signed in to.
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)
- The command ends without waiting if it says `already connected` or `needs no sign-in from you` (go straight to
  loading the tools), or if Claude ran it for you, you piped its input or output, or you're in a cloud session (it
  prints the link and what to click, then exits: finish on claude.ai, then load the tools).
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)
- The command prints which of these to do on claude.ai:
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)
  - **Click Connect**: the address matches a verified listing in the Anthropic Directory. The connector takes the
    listing's name, not the name you typed.
  - **Add the connector, then connect it**: the address didn't match a verified listing. Check the name and address on
    the form, and make sure you trust the server before you add it.
  - **Finish connecting**: a connector at that address is already on your account. Sign in on the page that opens, or
    connect it at `claude.ai/customize/connectors`. If the page shows no Connect and the command is still waiting, press
    Enter to check whether the server works without a sign-in.
- The command ends by itself once the connector is connected; press Enter to check right away. It waits up to 10
  minutes; if you need longer, finish on claude.ai and run it again.
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)
- To load the connector's tools, run `/reload-plugins` in an open session, which also reloads connectors, or start a
  new session. Then run `/mcp` to check that it is listed.
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)
- You can't remove a connector with `claude mcp remove`. Remove it from your account at
  `claude.ai/customize/connectors`.
  [mcp › Add a connector from your terminal](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal)
- On a Team or Enterprise plan, an Owner can add connectors for the organization and members connect them. Claude Code
  checks the address against your organization's connectors and the connector directory; follow the matching case in
  place of finishing on claude.ai as above:
  [mcp › Add a connector on a Team or Enterprise plan](https://code.claude.com/docs/en/mcp#add-a-connector-on-a-team-or-enterprise-plan)
  - **Your organization added a connector at that address**: sign in on the page that opens, or connect it at
    `claude.ai/customize/connectors`. The command then finishes as above.
  - **A verified listing your organization hasn't added**: claude.ai shows a **Request** button or a note on who can
    add it. If you can add connectors, add and connect it from the listing, and the command finishes as above.
    Otherwise click **Request** or ask an Owner; if the command is still waiting, press Enter, and it ends with
    `claude.ai doesn't list`. Run it again once your organization has added it.
  - **Any other address, or `Claude Code couldn't check this address`**: the command stops. If the connector is at
    `claude.ai/customize/connectors`, connect it, then run `/reload-plugins` or start a new session. If not, ask an
    Owner to add it in **Organization settings > Connectors** on claude.ai, or add it there if you can, then run the
    command again.

## Messages from `claude mcp add --web`

Each row quotes part of a message. The command stops at the message unless the row says it continues.
[mcp › Messages from `claude mcp add --web`](https://code.claude.com/docs/en/mcp#messages-from-claude-mcp-add-web)

| Message | What to do |
| :- | :- |
| `--web isn't available with` or `--web is off here` | `--web` needs [feature-flag fetching](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching). If you turned fetching off, turn it back on. Otherwise, such as on a [third-party provider](https://code.claude.com/docs/en/third-party-integrations) or a [Claude apps gateway](https://code.claude.com/docs/en/claude-apps-gateway), add the server to your Claude Code configuration with `--transport http`. |
| `--web isn't available yet` | Check that your version and plan [support the command](https://code.claude.com/docs/en/mcp#add-a-connector-from-your-terminal), then try again: the check for your plan may not have finished. If the message stays, add the server to your Claude Code configuration with `--transport http`. On a Team or Enterprise plan, you can instead follow the **Any other address** case under [Add a connector on a Team or Enterprise plan](https://code.claude.com/docs/en/mcp#add-a-connector-on-a-team-or-enterprise-plan). |
| `--web takes only a name and an https address` | Remove the options the message names, or drop `--web` and use `--transport http` |
| `The name must be 1 to 128 characters` | Change the name to meet the limits the message lists |
| `--web needs a name, then an https:// address` | Give the name first, then the full address with `https://`: `claude mcp add --web <name> <url>` |
| `--web needs an https:// address` | Change the address. For an `http://` server, use `--transport http`. |
| `--web needs the host name in ASCII` | Change the address to use the host name the message shows |
| `claude.ai connectors connect from Anthropic's servers` | Add the server to your Claude Code configuration with `--transport http` |
| `That address looks like it has a secret` | Remove the secret and try again, or use `claude.ai/customize/connectors` as the message says |
| `Claude Code didn't find that address` or `Claude Code couldn't check this address` | Follow the **Any other address** case under [Add a connector on a Team or Enterprise plan](https://code.claude.com/docs/en/mcp#add-a-connector-on-a-team-or-enterprise-plan) |
| `Claude Code couldn't reach claude.ai` | Try again. If it keeps failing, check your network connection. |
| `Claude Code couldn't read your claude.ai connectors` | Check that [a claude.ai login is active](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai), that [connectors aren't turned off](https://code.claude.com/docs/en/mcp#disable-claude-ai-connectors), that [`CLAUDE_CODE_SAFE_MODE`](https://code.claude.com/docs/en/env-vars#variables) isn't set, and that your network allows claude.ai |
| `Your organization manages this computer's MCP servers` | Ask your administrator to add the server to the [managed configuration](https://code.claude.com/docs/en/managed-mcp) |
| `Your MCP settings or your organization's policy don't allow` | Check [`deniedMcpServers` and `allowedMcpServers`](https://code.claude.com/docs/en/managed-mcp#policy-based-control-with-allowlists-and-denylists), or ask your administrator |
| `A connector at that address is on your claude.ai account, but Claude Code can't use it` | Run `/mcp` in the project where you ran the command and turn the connector on. If your MCP settings or your organization's policy block it, check `deniedMcpServers` and `allowedMcpServers`, or ask your administrator. |
| `turned off by your organization's connector settings` | Ask an Owner for access to the connector |
| `Stopped waiting after 10 minutes` | Do what the rest of the message says |
| `claude.ai doesn't list` | Run the command again once your organization has added the connector |
| `works without a sign-in, but claude.ai hasn't marked it as connected` | Claude Code won't load the connector's tools. Add the server to your Claude Code configuration with `--transport http`. |
| `claude.ai didn't say whether` | Check at `claude.ai/customize/connectors` that the connector is connected, then run `/reload-plugins` |
| `Claude Code can't tell if` | Check at `claude.ai/customize/connectors` that the connector is connected, then run `/reload-plugins` |
| `Claude Code couldn't check the claude.ai connector directory` | The command continues. The command prints a link that opens the custom connector form, even for a server listed in the directory. Check the name and address before you add it. |
| `Your claude.ai account already has a connector` | The command continues. If claude.ai says the address is already added, connect that connector instead. |
| `MCP server has the same address` | The command continues. Interactive sessions keep using the server in your Claude Code configuration, so to use the connector, remove that server or [turn it off](https://code.claude.com/docs/en/mcp#disable-a-server-without-removing-it). |
| `isn't connected yet` | Unless the message starts `Stopped waiting`, the command continues. Finish on claude.ai with the account and organization Claude Code is signed in to. |
| `Couldn't check with claude.ai` | Unless the message starts `Stopped waiting`, the command continues and keeps trying. If it keeps failing, check your network or run `claude auth login`, then run the command again. |
| `Claude Code can't read your claude.ai connectors, so it won't check again` | The command continues but stops checking. Press Enter to try again. If that fails too, run `claude auth login`, then run the command again. |
| `Claude Code can't tell yet whether` | The command continues. When you've finished on claude.ai, press Enter. |

## Organization and tool approval controls

- Your organization can set per-tool controls on claude.ai connectors. Claude Code reads them at startup and enforces
  them locally, except in the desktop app's local and SSH sessions. Where Claude Code fetches connectors itself, run
  `/mcp` to see which setting applies to each tool.
  [mcp › Organization controls on connector tools](https://code.claude.com/docs/en/mcp#organization-controls-on-connector-tools)
- A tool set to `ask` prompts on every call Claude makes, with the reason
  `Your organization requires approval for this tool`, even in `acceptEdits`, `auto` and `bypassPermissions` modes. In
  the terminal you can't save your choice, and matching allow rules don't skip the prompt. In `dontAsk` mode, or a
  `-p` run with nothing to answer the prompt, Claude Code denies the call.
  [mcp › Organization controls on connector tools](https://code.claude.com/docs/en/mcp#organization-controls-on-connector-tools)
- A tool set to `blocked` is filtered out before Claude sees it. Where Claude Code fetches connectors itself, the
  `/mcp` tool list still shows it, marked `turned off by your organization`.
  [mcp › Organization controls on connector tools](https://code.claude.com/docs/en/mcp#organization-controls-on-connector-tools)
- In auto mode, Claude can use a connector tool without asking, even if you set it to **Needs approval**. To have
  Claude ask first in cloud sessions you start, set the tool to **Always ask** in your
  connector settings (`claude.ai/customize/connectors`), if available.
  [permission-modes › Have Claude ask before using a connector tool](https://code.claude.com/docs/en/permission-modes#connector-tools-set-to-needs-approval)

## Sending files to a connector

- To send a file from your computer to a connector that supports file transfers, ask Claude and name the file, such as
  `Attach ./reports/q3-summary.pdf to the ticket I opened today`.
  [mcp › Send files to a connector](https://code.claude.com/docs/en/mcp#send-files-to-a-connector)
- File transfers are in beta and have these requirements:
  [mcp › File transfer requirements](https://code.claude.com/docs/en/mcp#file-transfer-requirements)
  - An interactive local session you start in the terminal or VS Code.
  - Feature-flag fetching on, Code Mode off and no custom `ANTHROPIC_BASE_URL` value.
  - A connector added in claude.ai from the Anthropic Directory. Google Drive, Gmail and Microsoft 365 use their own
    file tools instead.
  - A file of up to 499 MiB.
- On Team and Enterprise plans, also ask an Owner to turn on the **File uploads to connectors** setting at
  **Organization settings > Connectors**; some organizations can't use file transfers. An Owner can't block uploads to
  Google Drive, Gmail or Microsoft 365 with this setting.
  [mcp › File transfer requirements](https://code.claude.com/docs/en/mcp#file-transfer-requirements)
- You see a permission prompt before the first file transfer from your computer to each connector other than Google
  Drive, Gmail and Microsoft 365, even in auto or `bypassPermissions` mode. In `dontAsk` mode that transfer fails, so
  approve it in another permission mode.
  [mcp › Approve files sent to a connector](https://code.claude.com/docs/en/mcp#approve-files-sent-to-a-connector)
- Any other file you send can go without a prompt, as your permission mode and rules allow. That includes files sent in
  later sessions on the same computer, and every upload to Google Drive, Gmail and Microsoft 365.
  [mcp › Approve files sent to a connector](https://code.claude.com/docs/en/mcp#approve-files-sent-to-a-connector)

## Turning connectors off

- To turn off the claude.ai connectors that Claude Code fetches itself, set `disableClaudeAiConnectors` to `true` in
  any settings scope. Connectors a cloud host delivers stay on.
  [mcp › Disable claude.ai connectors](https://code.claude.com/docs/en/mcp#disable-claude-ai-connectors)

  ```json
  {
    "disableClaudeAiConnectors": true
  }
  ```

- Setting the `ENABLE_CLAUDEAI_MCP_SERVERS` environment variable to `false` has the same effect for the current shell
  session: `ENABLE_CLAUDEAI_MCP_SERVERS=false claude`.
  [mcp › Disable claude.ai connectors](https://code.claude.com/docs/en/mcp#disable-claude-ai-connectors)
- A project-level `false` can't override a user-level or managed-level `true`. Whichever of the setting and the
  variable turns connectors off, the other can't turn them back on. Servers you pass explicitly with `--mcp-config` are
  unaffected.
  [settings-reference › `disableClaudeAiConnectors`](https://code.claude.com/docs/en/settings-reference#disableclaudeaiconnectors)
- To block individual connectors that Claude Code fetches, add them to the `deniedMcpServers` list. You can also toggle
  any such connector on or off in `/mcp` for the current project only.
  [mcp › Disable claude.ai connectors](https://code.claude.com/docs/en/mcp#disable-claude-ai-connectors)
