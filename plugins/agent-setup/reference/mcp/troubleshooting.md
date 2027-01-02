# Troubleshooting MCP servers

Finding out why a server does not connect, load, sign in, show its tools or answer a call, with each message and its
fix.

## Contents

- Where to look
- A server is missing or does not load
- Configuration warnings
- Adding, importing or removing fails
- A server fails to connect
- Tools are missing
- Sign-in fails
- A credential is rejected or unreadable mid-session
- A tool call fails
- Plugin servers
- `claude -p` runs

## Where to look

- Check a server's status with `/mcp` in a session or `claude mcp list` from your shell. The `/mcp` panel also lets you
  reconnect or authenticate without leaving the session.
  [mcp-quickstart › Troubleshooting](https://code.claude.com/docs/en/mcp-quickstart#troubleshooting)
- A remote HTTP or SSE server you have used before can show `cached`, such as
  `cached 2h ago · connects on first use · 5 tools`, in `/mcp` and `/plugin`. The tool list came from the discovery
  cache saved in a previous session, and the tools are available from your first message.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)
- The discovery cache is off by default unless a gradual rollout has enabled it for your account.
  `MCP_DISCOVERY_CACHE=1` turns it on and `0` opts out of the rollout; `"discoveryCache": false` in a server's
  configuration keeps that server out.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)
- In `/mcp`, **Disable** and **Clear authentication** discard a server's cache entry. **Reconnect** discards it on a
  connected or failed server; on a `cached` server it connects now and keeps the entry. After a discard, the next
  connection fetches the tool list from the server.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)

## A server is missing or does not load

- `/mcp` shows `No MCP servers` when Claude Code found none for the current directory. A local-scoped server is tied to
  the repository root (or the exact directory outside git) where `claude mcp add` ran: add it again from this project,
  or with `--scope user`.
  [mcp-quickstart › /mcp shows No MCP servers](https://code.claude.com/docs/en/mcp-quickstart#mcp-shows-no-mcp-servers)
- The files are `~/.claude.json` and `<project>/.mcp.json`. Claude Code does not read `~/.claude/.mcp.json`,
  `~/.claude/config/mcp.json`, `~/.claude/mcp.json` or `%APPDATA%\Claude\mcp.json`.
  [mcp-quickstart › /mcp shows No MCP servers](https://code.claude.com/docs/en/mcp-quickstart#mcp-shows-no-mcp-servers)
- `.mcp.json` servers never load when the file is under `.claude/`, or they sit under a top-level `servers` key (as in
  VS Code's `mcp.json`). Put `.mcp.json` at the repository root, with servers under `mcpServers`.
  [debug-your-config › Check common causes](https://code.claude.com/docs/en/debug-your-config#check-common-causes)
- `Can't add to .mcp.json: it lists servers at the top level`: move the servers under an `mcpServers` key.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `declares type "claudeai-proxy", which only claude.ai connectors use`: remove the entry from your MCP config.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- Claude Code skips a malformed `.mcp.json` entry and loads the others. The parse warning in `claude mcp list` names the
  offending field.
  [mcp-quickstart › /mcp shows No MCP servers](https://code.claude.com/docs/en/mcp-quickstart#mcp-shows-no-mcp-servers)
- Claude Code reads `.mcp.json` at session start: exit and restart after editing it. If you rejected a project server
  when prompted, run `claude mcp reset-project-choices`.
  [mcp-quickstart › Changes to .mcp.json don't take effect](https://code.claude.com/docs/en/mcp-quickstart#changes-to-mcp-json-dont-take-effect)
- A remote server with an empty `url` shows `not configured` and Claude Code does not try to connect; its `/mcp` detail
  reads `No URL configured for this server`. Set `url`. A plugin can ship such a placeholder for a connector you
  configure later, so it is not reported as an error.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)
- `MCP server <name> is blocked by enterprise managed policy` appears when you **Reconnect** or turn a disabled server
  back on in `/mcp`. Any of these can cause it: a matching `deniedMcpServers` entry (including one in your own
  `~/.claude/settings.json` or the project's `.claude/settings.json`), an `allowedMcpServers` list the server does not
  match, `strictPluginOnlyCustomization` with `mcp` locked for a server in `~/.claude.json` or `.mcp.json`, or
  `disableClaudeAiConnectors` for a claude.ai connector.
  [errors › MCP server is blocked by enterprise managed policy](https://code.claude.com/docs/en/errors#mcp-server-is-blocked-by-enterprise-managed-policy)
  - Check your own user and project settings first; if none explains the block, ask your administrator which managed
    setting does.

## Configuration warnings

- **Hidden whitespace**: `claude mcp list` and `/mcp` warn when `command`, `url`, an `args` entry, or a value or key
  name under `env` or `headers` has leading or trailing whitespace, for example
  `Leading or trailing whitespace in: headers.Authorization`. Claude Code uses the value as written, so edit it.
  [mcp › Configuration warnings](https://code.claude.com/docs/en/mcp#configuration-warnings)
- **Same name in more than one scope** with different endpoints: `claude mcp list` and `/mcp` warn, quoting each
  endpoint with `${VAR}` unexpanded. Keep one and run `claude mcp remove <name> --scope <scope>` on the others. OAuth
  sign-ins are stored per endpoint, so a project where another definition loads needs its own sign-in.
  [mcp › Configuration warnings](https://code.claude.com/docs/en/mcp#configuration-warnings)
- **Reserved names**: built-in server names, including `workspace`, `claude-in-chrome`, `computer-use`, `Claude Preview`
  and `Claude Browser`, are reserved. A configured server with one is skipped at load with a warning to rename it, and
  `claude mcp add` rejects it.
  [mcp › Configuration warnings](https://code.claude.com/docs/en/mcp#configuration-warnings)
- **Missing environment variable**: for a `${VAR}` that is unset and has no `:-default`, `claude mcp list` and `/mcp`
  name the variable, and the server still loads with the `${VAR}` text unexpanded. Set it or use `${VAR:-default}`.
  Some credential variables in a remote server's `url` and `headers` instead read as empty, with no warning.
  [mcp › Configuration warnings](https://code.claude.com/docs/en/mcp#configuration-warnings)

## Adding, importing or removing fails

- A "server already exists" failure means that name is taken at the same scope: run `claude mcp remove <name>` or choose
  another name. If `remove` reports `exists in multiple scopes`, pass `--scope`.
  [mcp-quickstart › Server already exists](https://code.claude.com/docs/en/mcp-quickstart#server-already-exists)
- `Could not import <name>: <reason>` from `claude mcp add-from-claude-desktop`: the other selected servers are still
  imported. The reason is usually the name check (only letters, numbers, hyphens and underscores), else failed
  validation or your organisation's MCP policy. For a name, rename it in `claude_desktop_config.json` and run the
  command again, or add it with `claude mcp add` or `add-json` under a valid name.
  [errors › Could not import a server from Claude Desktop](https://code.claude.com/docs/en/errors#could-not-import-a-server-from-claude-desktop)
- `Cannot add MCP server to scope: managed`: `claude mcp add` and `add-json` cannot write that scope. Use `local` (the
  default), `user` or `project`, or to serve the whole organisation add it to `managedMcpServers` in managed settings.
  [errors › Cannot add MCP server to the managed scope](https://code.claude.com/docs/en/errors#cannot-add-mcp-server-to-the-managed-scope)
- `Cannot add MCP server: your organization's managed settings allow only MCP servers that plugins provide. …` comes
  from `add` and `add-json` (exit code 1) when `strictPluginOnlyCustomization` is `true` or includes `mcp`.
  `add-from-claude-desktop` and `/import` give it for each server not added.
  [errors › Cannot add MCP server when managed settings allow only plugin servers](https://code.claude.com/docs/en/errors#cannot-add-mcp-server-when-managed-settings-allow-only-plugin-servers)
  - Install a plugin that provides the server, or ask your administrator to distribute one or, for a remote HTTP or SSE
    server, to use `managedMcpServers`.
- `Can't read .mcp.json: it isn't a regular file or is larger than 2097152 bytes. …` from a command that reads
  it, such as `claude mcp add --scope project` or `claude mcp remove`: replace the file in the current directory
  with an ordinary JSON file, or delete it, then rerun.
  [errors › Can't read .mcp.json](https://code.claude.com/docs/en/errors#cant-read-mcp-json)
- `MCP server "<name>" was not saved to <path>` (or `was not removed from`): the change did not reach `~/.claude.json`.
  For a `local`-scope server, the path is followed by `(local scope for /path/to/project)`.
  If other Claude Code processes may hold its lock, rerun with a longer `CLAUDE_CODE_CONFIG_LOCK_WAIT_MS`, such as
  `60000`. If the file is read-only or sandbox-protected, make it writable or run outside the sandbox.
  [errors › MCP server was not saved or removed](https://code.claude.com/docs/en/errors#mcp-server-was-not-saved-or-removed)
- `MCP server "<name>" may not have been saved` (or `may not have been removed`), for `user` or `local` scope: run
  `claude mcp get <name>` (for local scope, from the server's project directory). If the server is missing after
  an add, or still listed after a remove, repeat the command. With the reason `the file was not found`, a server you
  removed may still be configured.
  [errors › MCP server may not have been saved or removed](https://code.claude.com/docs/en/errors#mcp-server-may-not-have-been-saved-or-removed)

## A server fails to connect

- `✘ Failed to connect` and `✘ Connection error` mean the server did not start or the URL did not respond. They
  can also mean an HTTP server rejected the token in `headers.Authorization`; one wanting a token you have not
  configured shows `! Needs authentication`.
  [mcp-quickstart › Status shows Failed to connect or Connection error](https://code.claude.com/docs/en/mcp-quickstart#status-shows-failed-to-connect-or-connection-error)
- For `Failed to connect`, `claude mcp list` (on the status line) and `claude mcp get <name>` (`Issue:` line) give the
  HTTP status or error code, plus any error text the server returned. The `/mcp` detail view shows the same
  server-reported text in its `Issue:` row. Credential-like text is redacted and the expanded URL is never included.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)
- `Connection error` carries no detail, because the exception text can embed the URL.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)
- When authentication from `/mcp` completes but the connection still fails with an HTTP status or transport error code,
  the message adds the code and the URL's origin (scheme, host and any named port), without path or query. For local,
  project, user or managed servers, a `${VAR}` in the host is not expanded there. With no status or code, only the
  error text shows.
  [mcp › Server status detail](https://code.claude.com/docs/en/mcp#server-status-detail)
- An HTTP `404` shows `MCP endpoint not found at <origin>. Check the URL in your MCP config.` in `/mcp`. Compare the
  path from `claude mcp get <name>` with the server's documented endpoint, then `claude mcp remove <name>` and add it
  again.
  [mcp-quickstart › Status shows Failed to connect or Connection error](https://code.claude.com/docs/en/mcp-quickstart#status-shows-failed-to-connect-or-connection-error)
- For HTTP servers, `curl -I <url>` (`curl.exe` in PowerShell) tells the cases apart:
  [mcp-quickstart › Status shows Failed to connect or Connection error](https://code.claude.com/docs/en/mcp-quickstart#status-shows-failed-to-connect-or-connection-error)
  - `404` or `405`: the server is up and reachable; many MCP endpoints answer only POST.
  - `401` or `403`: authenticate, by browser sign-in or, for token servers,
    `--header "Authorization: Bearer <token>"` on `claude mcp add`.
  - No response: check the URL and your network.
- For stdio servers, run the configured command in your terminal. If it errors, the message names what is missing. If it
  starts and waits for input, the server works: compare with `claude mcp get <name>`. A different command usually means
  the `--` separator was omitted, so remove and re-add. For a hand-written `.mcp.json`, check its syntax and location.
  [mcp-quickstart › Status shows Failed to connect or Connection error](https://code.claude.com/docs/en/mcp-quickstart#status-shows-failed-to-connect-or-connection-error)
- A stdio server that shows failed often has relative file paths in `command` or `args`: they resolve against the
  directory you launched Claude Code from, not the location of `.mcp.json`.
  [debug-your-config › Check MCP servers](https://code.claude.com/docs/en/debug-your-config#check-mcp-servers)
- Use absolute paths for local scripts; executables on `PATH` such as `npx` or `uvx` work as they are.
  [debug-your-config › Check common causes](https://code.claude.com/docs/en/debug-your-config#check-common-causes)
- A startup timeout means the server took longer than the default 30-second startup timeout (a first `npx` run
  downloads the package). Raise `MCP_TIMEOUT` in milliseconds, such as `MCP_TIMEOUT=60000 claude`.
  [mcp-quickstart › Connection timed out at startup](https://code.claude.com/docs/en/mcp-quickstart#connection-timed-out-at-startup)
- `MCP server "<name>" connection timed out. Your computer went to sleep or its clock changed while connecting.`:
  reconnect with the computer kept awake (`/mcp` › **Reconnect**, or rerun the `claude -p`, `claude mcp list` or
  `claude mcp get` command).
  [errors › MCP server connection timed out during a sleep or clock change](https://code.claude.com/docs/en/errors#mcp-server-connection-timed-out-during-a-sleep-or-clock-change)
  - If a rerun then starts `Skipping connection (recent failure cached`, wait 15 minutes and run it again.
- `This server (Java MCP SDK 0.17.0 or older) rejected Claude Code's elicitation capability. …`: servers on Java
  MCP SDK 0.11.0 through 0.17.0 cannot parse the elicitation modes Claude Code declares. Upgrade the server to
  0.17.1 or later (Spring AI 1.0.7+ or 1.1.6+), or add `"bareElicitationCapability": true` to its entry (stdio,
  `sse`, `http` or `ws`) and restart Claude Code.
  [errors › MCP server rejected the elicitation capability](https://code.claude.com/docs/en/errors#mcp-server-rejected-the-elicitation-capability)
  - Remove the field after upgrading. The server can also fail with its own text, such as `Unrecognized field "form"`;
    the same fixes apply.

## Tools are missing

- A connected server that lists zero tools started but is not returning a tool list. Select **Reconnect** in `/mcp`; if
  the count stays zero, run `claude --debug=mcp` and read the server's stderr in `~/.claude/debug/<session-id>.txt`.
  [debug-your-config › Check MCP servers](https://code.claude.com/docs/en/debug-your-config#check-mcp-servers)
- An empty tool list usually means a required environment variable, such as an API key, is missing. Pass it with
  `--env KEY=value` on `claude mcp add` or in the entry's `env`.
  [mcp-quickstart › Server connects but no tools appear](https://code.claude.com/docs/en/mcp-quickstart#server-connects-but-no-tools-appear)
- A tool whose full name, such as `mcp__<server>__<tool>`, exceeds 128 characters is left out; the others work. A
  `claude --debug` session logs
  `Tool "mcp__<server>__<tool>" is not sent to Claude: its name has <N> characters and the API accepts at most 128`.
  [errors › MCP tool name over 128 characters](https://code.claude.com/docs/en/errors#mcp-tool-name-over-128-characters)
  - For a server in your own configuration, shorten its name and update permission rules and hook matchers that use it.
    For a plugin's server, ask the maintainer to shorten the server or tool name.
- `API Error: 400 ... tools.N.custom.input_schema: JSON schema is invalid` or
  `...input_schema.properties: Property keys should match pattern '^[a-zA-Z0-9_.-]{1,64}$'`: Claude Code normally
  excludes such MCP tools at load, but the error can still occur, such as when feature flag fetching is on and the flags
  have not arrived, or a schema declares a `$schema` dialect other than draft 2020-12.
  [errors › Tool input schema is invalid](https://code.claude.com/docs/en/errors#tool-input-schema-is-invalid)
  - `N` is only a position in the request. Check each server's log for a line naming a tool whose input schema would be
    rejected, or disable servers one at a time; then remove or disable that server.

## Sign-in fails

- If OAuth sign-in fails or the browser does not open, run `/mcp`, select the server and choose `Authenticate` again, or
  copy the URL shown in the terminal and open it yourself.
  [mcp-quickstart › OAuth sign-in fails or browser doesn't open](https://code.claude.com/docs/en/mcp-quickstart#oauth-sign-in-fails-or-browser-doesnt-open)
- `OAuth callback port <port> is already in use — another process may be holding it. …`: find the process with the
  suggested `lsof -ti:<port> -sTCP:LISTEN` (Windows: `netstat -ano | findstr :<port>`) and stop it or wait. If another
  program needs the port permanently, register a different redirect URI and set its port with `--callback-port` or
  `MCP_OAUTH_CALLBACK_PORT`, whichever you use. Then sign in again.
  [errors › OAuth callback port is already in use](https://code.claude.com/docs/en/errors#oauth-callback-port-is-already-in-use)
- `No available ports for OAuth redirect`: something, such as security software or a sandbox policy, stops Claude Code
  listening on `127.0.0.1`. Allow it, then sign in again.
  [errors › No available ports for OAuth redirect](https://code.claude.com/docs/en/errors#no-available-ports-for-oauth-redirect)
- `This server's URL is missing or not a valid URL, so sign-in can't start. …`: the configured `url` does not
  parse. Fix it, or set the variable its `${VAR}` names, then sign in again.
  [errors › MCP server URL is missing or not a valid URL](https://code.claude.com/docs/en/errors#mcp-server-url-is-missing-or-not-a-valid-url)
- `Issuer mismatch in authorization response (RFC 9207): expected "…", received "…"`: the redirect's `iss` is
  not the issuer in the server's OAuth metadata. A redirect with no `iss` passes unless the metadata sets
  `authorization_response_iss_parameter_supported`.
  [errors › Issuer mismatch in authorization response](https://code.claude.com/docs/en/errors#issuer-mismatch-in-authorization-response)
  - Retry from `/mcp`; if it repeats, report it to the server operator, as the fix is server-side. Meanwhile
    `MCP_SDK_GENERATION=v1` turns the check off, losing mix-up attack protection for every server and letting token
    requests go over plain HTTP.
- `Stopped an OAuth request …: <first> redirected it …`: an OAuth endpoint redirected the request. Ask whoever
  runs the first address to remove or fix the redirect, then retry from `/mcp`.
  [errors › Stopped an OAuth request](https://code.claude.com/docs/en/errors#stopped-an-oauth-request)
- `Refusing to send credentials to non-https token endpoint '<url>'. …` appears after browser sign-in and again
  on token refresh. On the v2 runtime, by default, token requests need HTTPS except at `localhost`,
  `*.localhost`, `127.0.0.1` or `::1`.
  [errors › Refusing to send credentials to non-https token endpoint](https://code.claude.com/docs/en/errors#refusing-to-send-credentials-to-non-https-token-endpoint)
  - Serve the token endpoint over HTTPS (such as behind a TLS-terminating reverse proxy or tunnel) and advertise that
    address. Or start with `MCP_SDK_GENERATION=v1` and sign in again: credentials can then cross the network
    unencrypted, and a sign-in to any server can pass the issuer check, so prefer HTTPS.
  - For a server URL with a query string or long random-looking path segment, MCP SDK errors are redacted to
    `from the MCP SDK for <redacted URL>`; that can be this error only if the token endpoint is such an `http://` one.

## A credential is rejected or unreadable mid-session

- `MCP server "<name>" needs you to sign in again (run /mcp to re-authenticate)`, for a server or claude.ai connector
  you sign in to from Claude Code: run `/mcp`, select it and sign in again.
  [errors › MCP server needs you to sign in again](https://code.claude.com/docs/en/errors#mcp-server-needs-you-to-sign-in-again)
- `MCP server "<name>" rejected the credential from its headersHelper (check the helper and run /mcp to reconnect, …)`
  appears after Claude Code already re-ran the helper and retried once. Check the helper's credential, then reconnect
  from `/mcp`, which runs it again; authenticate instead if the server also uses OAuth.
  [errors › MCP server needs you to sign in again](https://code.claude.com/docs/en/errors#mcp-server-needs-you-to-sign-in-again)
- `MCP server "<name>" rejected the Authorization header in its config (update it, then run /mcp to reconnect)`: update
  the static header where the server is configured, then reconnect.
  [errors › MCP server needs you to sign in again](https://code.claude.com/docs/en/errors#mcp-server-needs-you-to-sign-in-again)
- `MCP server "<name>" needs additional permissions (scope: "<scope>") — run /mcp to re-authenticate` (HTTP 403
  `insufficient_scope`): authenticate again from `/mcp`. Claude Code requests the named scope, unless `oauth.scopes` or
  `authServerMetadataUrl` is set, when it requests that setting's scopes; add the scope to a pinned `oauth.scopes`
  first.
  [errors › MCP server needs you to sign in again](https://code.claude.com/docs/en/errors#mcp-server-needs-you-to-sign-in-again)
- `Server rejected the Authorization header minted by the configured headersHelper (HTTP 401). …` (or 403) marks the
  connection failed, with no OAuth fallback. Each attempt re-runs the helper, so a retry can clear a transient
  rejection.
  [errors › Server rejected the Authorization header minted by the configured headersHelper](https://code.claude.com/docs/en/errors#server-rejected-the-authorization-header-minted-by-the-configured-headershelper)
  - Run the helper as Claude Code does: from the same directory, with the variables it sets and, for a server from a
    project `.mcp.json`, plugin or project agent file, without the credential variables it removes. Check the
    `Authorization` value it prints, fix it, then **Reconnect** in `/mcp`.
- A skipped `headersHelper` (folder without saved trust, message `headersHelper not run`) goes to the debug log in an
  interactive session, not to the screen. Trust accepted in your home directory lasts only for that session, so work
  from a trusted project directory.
  [errors › headersHelper not run](https://code.claude.com/docs/en/errors#headershelper-not-run)
- `Couldn't read the stored credentials for MCP server "<name>", so the request didn't run. …`: stored sign-ins are
  unchanged. Retry once the store can be read, and sign in again only if the server then asks.
  [errors › Couldn't read the stored credentials for MCP server](https://code.claude.com/docs/en/errors#couldnt-read-the-stored-credentials-for-mcp-server)
- `A request to MCP server "<name>" was sent without your stored credentials, so the server rejected it. …`: on
  macOS in `claude -p`, the keychain became readable after the request had gone. Try again.
  [errors › Couldn't read the stored credentials for MCP server](https://code.claude.com/docs/en/errors#couldnt-read-the-stored-credentials-for-mcp-server)
  - If the message says to unlock the keychain, run `claude doctor` in the same shell. If it warns
    `macOS Keychain is not writable` (or there is no `claude` command), run
    `security unlock-keychain ~/Library/Keychains/login.keychain-db`; with no keychain warning, skip it. Then rerun
    `claude -p`, or reconnect a failed server in `/mcp` and ask again.
  - If the server then needs authentication, Claude Code found no usable sign-in: use `/mcp` or
    `claude mcp login <name>`.

## A tool call fails

- `MCP server "<name>" connection closed before the tool call was answered. …`, for an HTTP server or claude.ai
  connector: the tool may have run. Check in the service it acts on before running it again; if it ran, tell Claude the
  outcome.
  [errors › MCP server connection closed before the tool call was answered](https://code.claude.com/docs/en/errors#connection-closed-before-the-tool-call-was-answered)
  - You need not reconnect first: Claude Code connects again for the next call to that server.
- `MCP server "<name>" is disabled — re-enable it via /mcp to use its tools`: Claude called a tool on a server that is
  turned off, and it did not run. Turn it on in `/mcp` if Claude needs it.
  [errors › MCP server is disabled](https://code.claude.com/docs/en/errors#mcp-server-is-disabled)
- `The server's response is not a valid MCP response, so it was not read`: check whether the request ran before
  retrying, and report the error to the server's author.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- `MCP server "<name>" has stopped. Call one of its tools or reconnect it.`: a stdio server's process exited. Select
  **Reconnect** from the server's menu in `/mcp`; in a `claude -p` run, Claude's next call to one of its tools starts it
  again.
  [mcp › Stdio servers that exit or fail to start](https://code.claude.com/docs/en/mcp#stdio-servers-that-exit-or-fail-to-start)
- `Couldn't revoke the MCP sign-in for …` or `Couldn't revoke <N> MCP sign-ins`: revoke each sign-in at the
  service the message names.
  [errors › Find your error](https://code.claude.com/docs/en/errors#find-your-error)
- In non-interactive mode, `MCP server "<name>" tool "<tool>" timed out after <N>s. The server asked the user a
  question, …` means an elicitation went unanswered. Answer it with an `Elicitation` hook, set a longer per-server
  `timeout` in milliseconds, or run interactively.
  [errors › MCP tool call timed out with the server's question unanswered](https://code.claude.com/docs/en/errors#mcp-tool-call-timed-out-with-the-servers-question-unanswered)

## Plugin servers

- A plugin's server that fails can show `Invalid MCP server config for "<server>": <error>` on the **Errors** tab, or be
  listed in `/mcp` but never connected.
  [plugins/troubleshooting › Invalid MCP server config and MCP servers that don't start](https://code.claude.com/docs/en/plugins/troubleshooting#invalid-mcp-server-config-for-and-mcp-servers-that-dont-start)
  - `Missing environment variables: <names>`: set them in the shell you start Claude Code from, then start a new
    session.
  - `URL is unset or invalid`: a `${user_config.*}` option the URL uses is unset; run `/plugin configure <plugin>`.
  - `has an invalid MCP url` or `headersHelper for MCP server '<server>' references ${user_config.*}`: fix the plugin's
    `url` or `headersHelper`, or report it to the author.
- `Bundled MCP server "<name>" was not started: it needs configuration`: an MCPB bundle's required `user_config` value
  is missing or invalid; the rest of the plugin works. For a marketplace plugin, choose **Configure** on `/plugin`'s
  **Installed** tab; the server starts once the reload after saving applies.
  [plugins/troubleshooting › Invalid MCP server config and MCP servers that don't start](https://code.claude.com/docs/en/plugins/troubleshooting#invalid-mcp-server-config-for-and-mcp-servers-that-dont-start)
- To read a plugin server's startup error, run `claude --debug` and open `~/.claude/debug/<session-id>.txt`; nothing
  prints to the terminal. A plugin stdio server that failed under 15 minutes before is not started: select **Reconnect**
  in `/mcp`, then open the log.
  [plugins/troubleshooting › Server is configured but never connects](https://code.claude.com/docs/en/plugins/troubleshooting#server-is-configured-but-never-connects)
- A plugin `.mcp.json` entry that fails the schema is dropped, with `Invalid MCP server config for <server> in <path>`
  in the debug log. `claude plugin validate <dir>` reports it without loading the plugin.
  [plugins/troubleshooting › Server is configured but never connects](https://code.claude.com/docs/en/plugins/troubleshooting#server-is-configured-but-never-connects)
- `claude plugin validate` checks the MCP servers in `.mcp.json`, files `mcpServers` names and inline in `plugin.json`.
  [plugins/manifest-reference › Validate the manifest](https://code.claude.com/docs/en/plugins/manifest-reference#validate-the-manifest)
  - Errors: an entry that would be dropped at load, a `${user_config.KEY}` the manifest does not declare, a remote `url`
    that is not a valid absolute URL.
  - Warnings: `http://` or `ws://` to a non-loopback host, and a header value that looks like a literal credential.
- `Skipping connection (recent failure cached; retries automatically in 15 min, or edit the plugin config to retry now)`
  means a plugin's stdio server failed under 15 minutes earlier. The message replaces that failure's error; if a new
  attempt fails too, Claude Code reports that attempt's error instead. That session does not retry on its own; a new
  session or run at least 15 minutes after the last failure does. To retry sooner:
  [errors › Skipping connection (recent failure cached)](https://code.claude.com/docs/en/errors#skipping-connection-recent-failure-cached)
  - Interactive: `/mcp`, select the server, **Reconnect**.
  - `claude -p`: reconnect it in an interactive session that loads the same plugin, on the same machine, OS account and
    `CLAUDE_CONFIG_DIR`; the next run then tries it.
  - Developing the plugin: change the server's `command`, `args` or `env` in `.mcp.json` or `plugin.json`.
- `path not read: <path> is absolute or has a ".." part` (such as `mcp-servers path not read: …`): a plugin names its
  MCP server file that way, so the plugin loads without those servers. Use a `./` path inside the plugin with no `..`,
  even one that would stay inside; if the plugin is not yours, report it to the author.
  [errors › Server file path not read](https://code.claude.com/docs/en/errors#server-file-path-not-read)

## `claude -p` runs

- Claude Code skips a `--mcp-config` entry that fails validation, for example a `url` with no `type`, and the run still
  exits cleanly. Check the `system/init` event:
  [headless › Fail CI when a plugin or MCP server doesn't load](https://code.claude.com/docs/en/headless#fail-ci-when-a-plugin-or-mcp-server-doesn’t-load)
  - `mcp_servers`: each server's `name` and `status`; skipped ones are absent.
  - `mcp_server_errors`: each skipped entry's `name`, `type` (such as `unknown_type`, `url_missing_type`,
    `invalid_config`, `reserved_name`) and `message`; omitted when there are none, so CI can fail on a non-empty array.
- In a terminal, stderr also gets a warning such as `Warning: 1 MCP server skipped due to invalid config:` with each
  reason. With stderr redirected or captured, no warning prints and only `mcp_server_errors` reports it.
  [headless › Fail CI when a plugin or MCP server doesn't load](https://code.claude.com/docs/en/headless#fail-ci-when-a-plugin-or-mcp-server-doesn’t-load)
- `Error: MCP tool <name> (passed via --permission-prompt-tool) not found. …`: its server never connected or no server
  has that tool. The prompt is still sent, and the run exits with code 1 on the first tool call.
  [errors › MCP permission prompt tool not found](https://code.claude.com/docs/en/errors#mcp-permission-prompt-tool-not-found)
  - Confirm the server is `connected` in the init line's `mcp_servers` (`--output-format stream-json --verbose`), and
    the name matches `mcp__<server>__<tool>`. The wait is the `MCP_TIMEOUT` connection timeout, 30 seconds; raise it for
    a slower server.
- `Permission prompt tool returned an invalid result. …`: the waiting call did not run, even if allowed. Return
  one text block whose text is `{"behavior": "allow"}` (optionally with `updatedInput`) or `{"behavior": "deny",
  "message": "<reason>"}`, and no `structuredContent`, which your MCP SDK may add on its own.
  [errors › Permission prompt tool returned an invalid result](https://code.claude.com/docs/en/errors#permission-prompt-tool-returned-an-invalid-result)
  - To stop the SDK adding `structuredContent`, register the tool with `structured_output=False` (`FastMCP` or
    `MCPServer` from `mcp.server`), with `output_schema=None` and a string return (`FastMCP` from `fastmcp`), or without
    `outputSchema` (MCP TypeScript SDK).
  - If it happens only with inputs of about 40 KB or more, do not copy the input into `updatedInput` or `message`; to
    change one that large, raise the prompt tool's output limit.
