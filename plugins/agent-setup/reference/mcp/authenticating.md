# Authenticating to MCP servers

Signing in to a remote MCP server: OAuth, callback ports, pre-configured credentials, scopes, fixed headers,
`headersHelper`, and servers behind a gateway or proxy.

## Contents

- When a server needs authentication
- Signing in
- Expired or rejected tokens
- Signing out and removing stored sign-ins
- Fixed callback port
- Pre-configured OAuth credentials
- OAuth metadata discovery
- OAuth scopes
- Gateways, proxies and network settings
- Dynamic headers with `headersHelper`
- Where a helper runs and what it can read
- Trust before a helper runs
- Not stated by the documentation

## When a server needs authentication

- To sign in to an HTTP or SSE server that uses OAuth 2.0, run `/mcp` in an interactive session or
  `claude mcp login <name>` in your shell. For a `claude -p` or Agent SDK run, sign in on the same machine before you
  start the run.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
- Some servers need pre-configured credentials first, and you connect some Anthropic-hosted connectors on claude.ai
  instead.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
- Claude Code marks a remote server as needing authentication when the server responds with `401 Unauthorized` or
  `403 Forbidden`. For a server you haven't signed in to, either status code flags it in `/mcp` so you can complete the
  OAuth flow.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
- For a claude.ai connector, a `401` caused by claude.ai rejecting your session token doesn't flag the connector,
  because re-authorizing it can't fix your login. Claude Code shows the
  [session-token-rejected state](https://code.claude.com/docs/en/errors#claude-ai-rejected-the-session-token) instead.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
- For a server that rejects your configured `Authorization` header while connecting, you see a failed connection with no
  OAuth fallback. Try these fixes in your `headers` or `headersHelper` configuration:
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
  - Check that the token is valid for the MCP endpoint.
  - If you set the header from a `${VAR}` reference, check whether Claude Code reads that variable as empty, as it does
    for some credential variables.
  - Remove the header to use the OAuth flow.
- Claude Code shows a startup notice when one or more configured servers need authentication. It counts only servers
  you can sign in to from Claude Code.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)
- The notice announces each server once and leaves it out of the count at later launches until that server has connected
  and needs sign-in again. `/mcp` still lists every server that needs sign-in.
  [mcp › Authenticate with remote MCP servers](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers)

## Signing in

- In a session, add the server, run `/mcp` at the Claude Code prompt, then follow the steps in your browser to log in.
  [mcp › Sign in to an MCP server from a session](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-from-a-session)

  ```bash
  claude mcp add --transport http sentry https://mcp.sentry.dev/mcp
  ```

- Adding the same name at the same scope again fails with `MCP server sentry already exists in local config`.
  [mcp › Sign in to an MCP server from a session](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-from-a-session)
- For a server you just added that requires sign-in, `claude mcp list` shows `! Needs authentication`. In `/mcp`,
  select the server, press Enter, and choose `Authenticate`. After you approve the connection in the browser, the
  server's status changes to connected.
  [mcp-quickstart › Connect a server that requires sign-in](https://code.claude.com/docs/en/mcp-quickstart#connect-a-server-that-requires-sign-in)
- Authentication tokens are stored securely and refreshed automatically.
  [mcp › Sign in to an MCP server from a session](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-from-a-session)
- If your browser doesn't open automatically, copy the provided URL and open it manually. If the browser redirect fails
  with a connection error after authenticating, paste the full callback URL from your browser's address bar into the URL
  prompt that appears in Claude Code.
  [mcp › Sign in to an MCP server from a session](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-from-a-session)
- `claude mcp login <name>` runs a configured server's OAuth flow directly from your shell, without opening the `/mcp`
  panel (a claude.ai connector has its own steps).
  [mcp › Authenticate from the command line](https://code.claude.com/docs/en/mcp#authenticate-from-the-command-line)
- `claude mcp login` detects when no local browser is available, such as during an SSH session or on Linux without a
  display server, and prints the authorization URL instead. Open it on your local machine, then paste the full redirect
  URL from your browser's address bar back at the prompt.
  [mcp › Authenticate from the command line](https://code.claude.com/docs/en/mcp#authenticate-from-the-command-line)
- The paste step needs an interactive terminal, so connect with `ssh -t`. Pass `--no-browser` to force the URL prompt
  even when a local browser is detected.
  [mcp › Authenticate from the command line](https://code.claude.com/docs/en/mcp#authenticate-from-the-command-line)

  ```bash
  claude mcp login sentry --no-browser
  ```

- A server that authenticates with a static token instead of OAuth takes the token at add time with
  `--header "Authorization: Bearer <token>"`.
  [mcp-quickstart › Connect a server that requires sign-in](https://code.claude.com/docs/en/mcp-quickstart#connect-a-server-that-requires-sign-in)

## Expired or rejected tokens

- To sign in again to an OAuth server, run `/mcp`, select the server, and sign in from its menu.
  [mcp › Sign in again after a server rejects your token](https://code.claude.com/docs/en/mcp#sign-in-again-after-a-server-rejects-your-token)
- When a server rejects your stored token with `401 Unauthorized`, Claude Code tries once more. If the server rejects
  that attempt too, `/mcp` shows that the server needs authentication.
  [mcp › Sign in again after a server rejects your token](https://code.claude.com/docs/en/mcp#sign-in-again-after-a-server-rejects-your-token)
  - Stored login with a refresh token: Claude Code refreshes the token, reconnects, and retries the request once.
  - Stored login with no refresh token: Claude Code connects once without the token. If the server answers, its tools
    work while you're signed out, and the rejected token is deleted.

## Signing out and removing stored sign-ins

- To sign out of a server, select it in `/mcp`, then select **Clear authentication**. Claude Code deletes the server's
  stored tokens and, if the authorization server supports revocation, asks it to revoke them.
  [mcp › Sign out of an MCP server](https://code.claude.com/docs/en/mcp#sign-out-of-an-mcp-server)
- If the service you signed in to lists the apps connected to your account, remove Claude Code there too.
  [mcp › Sign out of an MCP server](https://code.claude.com/docs/en/mcp#sign-out-of-an-mcp-server)
- To clear stored credentials from your shell, run `claude mcp logout <name>`.
  [mcp › Authenticate from the command line](https://code.claude.com/docs/en/mcp#authenticate-from-the-command-line)
- To sign out of a claude.ai connector, disconnect it at
  `https://claude.ai/customize/connectors`.
  [mcp › Sign out of an MCP server](https://code.claude.com/docs/en/mcp#sign-out-of-an-mcp-server)
- On macOS, when you log out of Claude Code (`/logout`), it removes credentials such as your login, saved MCP server
  logins, and plugin secrets from both the Keychain and the plaintext file. After the Keychain repair that ends in
  logging out and back in, re-authorize your MCP servers.
  [troubleshoot-install › Not logged in or token expired](https://code.claude.com/docs/en/troubleshoot-install#not-logged-in-or-token-expired)
- Uninstalling a plugin doesn't revoke the sign-in tokens for its MCP servers, and they can remain on your computer. If
  the service you signed in to lists connected apps, remove Claude Code there.
  [plugins/security › Remove a plugin you no longer trust](https://code.claude.com/docs/en/plugins/security#remove-a-plugin-you-no-longer-trust)

## Fixed callback port

- By default, Claude Code picks a random available port for the OAuth callback. Some servers require a specific redirect
  URI registered in advance: use `--callback-port` to fix the port so it matches a pre-registered redirect URI of the
  form `http://localhost:PORT/callback`.
  [mcp › Use a fixed OAuth callback port](https://code.claude.com/docs/en/mcp#use-a-fixed-oauth-callback-port)
- You can use `--callback-port` on its own (with dynamic client registration) or together with `--client-id` (with
  pre-configured credentials).
  [mcp › Use a fixed OAuth callback port](https://code.claude.com/docs/en/mcp#use-a-fixed-oauth-callback-port)

  ```bash
  # Fixed callback port with dynamic client registration
  claude mcp add --transport http \
    --callback-port 8080 \
    my-server https://mcp.example.com/mcp
  ```

- With `claude mcp add-json`, set `callbackPort` in the `oauth` object. Set it on its own to fix only the port and let
  Claude Code register the client automatically.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)

  ```bash
  claude mcp add-json my-server \
    '{"type":"http","url":"https://mcp.example.com/mcp","oauth":{"callbackPort":8080}}'
  ```

- `MCP_OAUTH_CALLBACK_PORT` sets a fixed port for the OAuth redirect callback, as an alternative to `--callback-port`
  when adding an MCP server with pre-configured credentials.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## Pre-configured OAuth credentials

- Some servers don't support automatic OAuth setup through Dynamic Client Registration. An error like
  "Incompatible auth server: does not support dynamic client registration" means the server requires pre-configured
  credentials.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- Claude Code also supports servers that use a Client ID Metadata Document (CIMD) instead of Dynamic Client
  Registration, and discovers these automatically. If automatic discovery fails, register an OAuth app through the
  server's developer portal, then provide the credentials when adding the server.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- When you register the app, if the form asks for a redirect URI, pick any available port and enter
  `http://localhost:PORT/callback`. Set the callback port to the port in the registered URI.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- If you already added the server, run `claude mcp remove <name>` first. Then add it with your client ID and port, and
  run `/mcp` to log in through the browser.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- `claude mcp add` takes `--client-id` and `--callback-port` as flags. `--client-secret` prompts for the secret with
  masked input.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)

  ```bash
  claude mcp add --transport http \
    --client-id your-client-id --client-secret --callback-port 8080 \
    my-server https://mcp.example.com/mcp
  ```

- `claude mcp add-json` takes `clientId` and `callbackPort` in an `oauth` object, with `--client-secret` as a separate
  flag.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)

  ```bash
  claude mcp add-json my-server \
    '{"type":"http","url":"https://mcp.example.com/mcp","oauth":{"clientId":"your-client-id","callbackPort":8080}}' \
    --client-secret
  ```

- To skip the interactive prompt, such as in CI, set the secret in the `MCP_CLIENT_SECRET` environment variable:
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)

  ```bash
  MCP_CLIENT_SECRET=your-secret claude mcp add --transport http \
    --client-id your-client-id --client-secret --callback-port 8080 \
    my-server https://mcp.example.com/mcp
  ```

- The client secret is stored in your system keychain (macOS) or a credentials file, not in your config. You can set it
  only when you add the server: `claude mcp login` and `/mcp` use the stored secret and don't prompt for one or read
  `MCP_CLIENT_SECRET`.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- To add or change the secret later, run `claude mcp remove <name>`, then add the server again with `--client-secret`
  and the same `--scope`.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- For a public OAuth client with no secret, use only `--client-id` without `--client-secret`.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)
- These flags apply only to HTTP and SSE transports. Use `claude mcp get <name>` to verify that OAuth credentials are
  configured for a server.
  [mcp › Use pre-configured OAuth credentials](https://code.claude.com/docs/en/mcp#use-pre-configured-oauth-credentials)

## OAuth metadata discovery

- By default, Claude Code first checks RFC 9728 Protected Resource Metadata at `/.well-known/oauth-protected-resource`,
  then falls back to RFC 8414 authorization server metadata at `/.well-known/oauth-authorization-server`.
  [mcp › Override OAuth metadata discovery](https://code.claude.com/docs/en/mcp#override-oauth-metadata-discovery)
- Set `authServerMetadataUrl` in the `oauth` object of the server's config in `.mcp.json` to bypass that chain, when the
  server's standard endpoints error or you want to route discovery through an internal proxy. The URL must use
  `https://`.
  [mcp › Override OAuth metadata discovery](https://code.claude.com/docs/en/mcp#override-oauth-metadata-discovery)

  ```json
  {
    "mcpServers": {
      "my-server": {
        "type": "http",
        "url": "https://mcp.example.com/mcp",
        "oauth": {
          "authServerMetadataUrl": "https://auth.example.com/.well-known/openid-configuration"
        }
      }
    }
  }
  ```

- The metadata URL's `scopes_supported` overrides the scopes the upstream server advertises.
  [mcp › Override OAuth metadata discovery](https://code.claude.com/docs/en/mcp#override-oauth-metadata-discovery)
- A custom server that returns a `WWW-Authenticate` header pointing to its authorization server gets the same automatic
  discovery as any other remote server.
  [mcp › Override OAuth metadata discovery](https://code.claude.com/docs/en/mcp#override-oauth-metadata-discovery)

## OAuth scopes

- Set `oauth.scopes` to pin the scopes Claude Code requests during authorization, which is the supported way to restrict
  a server to an approved subset. The value is a single space-separated string.
  [mcp › Restrict OAuth scopes](https://code.claude.com/docs/en/mcp#restrict-oauth-scopes)

  ```json
  {
    "mcpServers": {
      "slack": {
        "type": "http",
        "url": "https://mcp.slack.com/mcp",
        "oauth": {
          "scopes": "channels:read chat:write search:read"
        }
      }
    }
  }
  ```

- `oauth.scopes` takes precedence over both `authServerMetadataUrl` and the scopes the server discovers at
  `/.well-known`. Leave it unset to let the MCP server determine the requested scopes.
  [mcp › Restrict OAuth scopes](https://code.claude.com/docs/en/mcp#restrict-oauth-scopes)
- When `oauth.scopes` isn't set, Claude Code doesn't request the full `scopes_supported` catalog from automatically
  discovered authorization server metadata. Metadata fetched from a configured `authServerMetadataUrl` still supplies
  its `scopes_supported` as the requested scopes.
  [mcp › Restrict OAuth scopes](https://code.claude.com/docs/en/mcp#restrict-oauth-scopes)
- If the authorization server advertises `offline_access` in `scopes_supported`, Claude Code appends it to the pinned
  scopes so the access token can be refreshed without a new browser sign-in.
  [mcp › Restrict OAuth scopes](https://code.claude.com/docs/en/mcp#restrict-oauth-scopes)
- If the server later returns a 403 `insufficient_scope` for a tool call, the call can fail with a
  [`needs additional permissions`](https://code.claude.com/docs/en/errors#mcp-server-needs-you-to-sign-in-again) message that names the scope the
  server asks for, and the server shows as needing authentication in `/mcp`.
  [mcp › Add a scope the server asks for](https://code.claude.com/docs/en/mcp#add-a-scope-the-server-asks-for)
- If that scope isn't in your pinned `oauth.scopes`, add it, then run `/mcp` and authenticate again.
  Claude Code requests the pinned scopes rather than the scope the server named.
  [mcp › Add a scope the server asks for](https://code.claude.com/docs/en/mcp#add-a-scope-the-server-asks-for)

## Gateways, proxies and network settings

- OAuth sign-in fails when a gateway or proxy requires a header of its own, such as `X-API-Key`, and Claude Code doesn't
  send it. For a server whose configuration you can edit, set the header, under the name the proxy reads, with
  `--header`, the `headers` field, or a `headersHelper`.
  [mcp › Use OAuth with a server behind an authenticating proxy](https://code.claude.com/docs/en/mcp#use-oauth-with-a-server-behind-an-authenticating-proxy)
  [mcp › Sign in to an MCP server behind a gateway that requires a header](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-behind-a-gateway-that-requires-a-header)
- For a server that managed MCP or a plugin supplies, ask your administrator or the plugin's author to add the header to
  the server's entry.
  [mcp › Sign in to an MCP server behind a gateway that requires a header](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-behind-a-gateway-that-requires-a-header)
- For the OAuth sign-in behind such a proxy, keep `Authorization` out of the configured headers, then sign in with
  `claude mcp login <name>` in your shell. If you configure an `Authorization` header, Claude Code uses it as the
  server's credential and doesn't fall back to OAuth for that server.
  [mcp › Use OAuth with a server behind an authenticating proxy](https://code.claude.com/docs/en/mcp#use-oauth-with-a-server-behind-an-authenticating-proxy)
- Claude Code adds the configured headers except `Authorization` to the sign-in, token refresh, and token revocation
  requests it sends to the server's origin, which is the scheme, host, and port in its `url`.
  [mcp › Sign in to an MCP server behind a gateway that requires a header](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-behind-a-gateway-that-requires-a-header)
- The browser doesn't send the configured headers to the authorization page. If it gets the gateway's error instead of
  the page, ask whoever runs the gateway to let the page through without the header.
  [mcp › Sign in to an MCP server behind a gateway that requires a header](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-behind-a-gateway-that-requires-a-header)
- If a gateway in front of an authorization server on another origin requires the header too, sign-in fails there. Ask
  whoever runs that gateway to let OAuth requests through without the header.
  [mcp › Sign in to an MCP server behind a gateway that requires a header](https://code.claude.com/docs/en/mcp#sign-in-to-an-mcp-server-behind-a-gateway-that-requires-a-header)
- When you sign in to a remote MCP server, Claude Code applies your proxy, CA, and client certificate variables to the
  sign-in requests it sends. For `claude mcp login`, set them in your shell, `~/.claude/settings.json`, or a managed
  settings file, not in project or local settings.
  [network-config › Enterprise network configuration](https://code.claude.com/docs/en/network-config)

## Dynamic headers with `headersHelper`

- For authentication such as Kerberos, short-lived tokens, or internal SSO that needs headers generated at connection
  time, set the server's `headersHelper` to a command. Claude Code runs it when connecting and merges its output into
  the headers it sends.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)

  ```json
  {
    "mcpServers": {
      "internal-api": {
        "type": "http",
        "url": "https://mcp.internal.example.com",
        "headersHelper": "/opt/bin/get-mcp-auth-headers.sh"
      }
    }
  }
  ```

- The command can also be inline:
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)

  ```json
  {
    "mcpServers": {
      "internal-api": {
        "type": "http",
        "url": "https://mcp.internal.example.com",
        "headersHelper": "echo '{\"Authorization\": \"Bearer '\"$(get-token)\"'\"}'"
      }
    }
  }
  ```

- The command must write a JSON object of string key-value pairs to stdout. Claude Code runs it in a shell and gives up
  on it after 10 seconds.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- Claude Code picks the command's working directory by where you configured the server, so give the script as an
  absolute path or put it on `PATH`.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- Dynamic headers override any static `headers` with the same name.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- Claude Code runs the helper fresh on each connection, at session start and on reconnect, once the trust rule for
  project and local-scope servers lets it run. It doesn't cache the result, so your script is responsible for any token
  reuse.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- If a tool call returns `401 Unauthorized` or `403 Forbidden`, Claude Code re-runs the helper under the same rule,
  reconnects with the fresh headers, and retries the call once. It marks the server as needing authentication in `/mcp`
  only if that retry also fails.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- When the helper's output includes an `Authorization` header, Claude Code uses that credential as the server's
  authentication and doesn't fall back to OAuth.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- If the server rejects the helper's credential while connecting, Claude Code reports the connection as failed rather
  than needing authentication. Fix the credential your helper returns, then reconnect from `/mcp` to re-run the helper.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- Claude Code sets these environment variables when executing the helper, so one script can serve multiple servers:
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)

  | Variable | Value |
  | :- | :- |
  | `CLAUDE_CODE_MCP_SERVER_NAME` | the name of the MCP server |
  | `CLAUDE_CODE_MCP_SERVER_URL` | the URL of the MCP server |
  | `CLAUDE_PLUGIN_ROOT` | the plugin's root directory. Set only when a [plugin](https://code.claude.com/docs/en/plugins/components#mcp-servers) provides the server |

- A plugin-provided `headersHelper` can't reference the plugin's `${user_config.*}` values, because the command runs
  through a shell. Claude Code reports the server as misconfigured with an
  [error](https://code.claude.com/docs/en/errors#plugin-command-references-user-config) and doesn't substitute the value.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
- Instead, put `${user_config.KEY}` in the server's `headers` field, which isn't shell-parsed, or have the helper script
  read the value from a config file.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)

## Where a helper runs and what it can read

- Claude Code picks the `headersHelper` command's working directory from the configuration that declares the server. A
  `cd` that Claude runs in Bash doesn't move it, and `/cd` moves it only for servers that run from the session's primary
  working directory. A relative path in the command resolves against:
  [mcp › Where the helper runs](https://code.claude.com/docs/en/mcp#where-the-helper-runs)

  | Where you configured the server | Working directory |
  | :- | :- |
  | A [plugin](https://code.claude.com/docs/en/plugins/components#mcp-servers) | The plugin's root directory |
  | A project `.mcp.json` or a [local-scope](https://code.claude.com/docs/en/mcp#local-scope) server | The project directory the server is declared in |
  | An agent file in your project, a server from the SDK's `mcpServers` option or `setMcpServers()` method, or [`--mcp-config`](https://code.claude.com/docs/en/cli-reference) | The session's [primary working directory](https://code.claude.com/docs/en/permissions#working-directories) |
  | [User scope](https://code.claude.com/docs/en/mcp#user-scope), [managed MCP](https://code.claude.com/docs/en/managed-mcp), a [claude.ai connector](https://code.claude.com/docs/en/mcp#use-mcp-servers-from-claude-ai), or an agent file from outside your project, including one from an `--add-dir` directory | Your configuration directory, `~/.claude` unless you set [`CLAUDE_CONFIG_DIR`](https://code.claude.com/docs/en/env-vars) |

- For a `headersHelper` that a repository or plugin supplies, Claude Code runs the command without the credential
  variables from your environment, such as `ANTHROPIC_API_KEY`. Where you configured the server decides this:
  [mcp › Which variables a helper can read](https://code.claude.com/docs/en/mcp#which-variables-a-helper-can-read)
  - Removed: a server in a project `.mcp.json` or in a plugin, and an inline server in an agent file from your project
    or from an `--add-dir` directory.
  - Not removed: a server at user or local scope, in managed MCP, from a claude.ai connector, or supplied by the SDK or
    `--mcp-config`, and an inline server in an agent file from `~/.claude/agents/`, from managed settings, or passed
    with `--agents`.
- Apart from Git's `GIT_CONFIG_KEY_<n>` variables, Claude Code removes every variable whose name looks like a
  credential, such as one with `TOKEN`, `SECRET`, `PASSWORD`, `KEY`, or `AUTH` in it in either letter case, so
  `ANTHROPIC_API_KEY` and `MY_REGISTRY_TOKEN` are both removed. It also removes a fixed list of credential variables
  whose names don't follow that pattern, such as `ANTHROPIC_CUSTOM_HEADERS`.
  [mcp › Which variables a helper can read](https://code.claude.com/docs/en/mcp#which-variables-a-helper-can-read)
- When this applies to your helper, have the script read its credential from a file or a credential store.
  [mcp › Which variables a helper can read](https://code.claude.com/docs/en/mcp#which-variables-a-helper-can-read)
- If the server's `url` carries the live value of one of these variables, such as `MY_REGISTRY_TOKEN`, the
  `CLAUDE_CODE_MCP_SERVER_URL` value the helper receives has that part replaced with `REDACTED` as well.
  [mcp › Which variables a helper can read](https://code.claude.com/docs/en/mcp#which-variables-a-helper-can-read)

## Trust before a helper runs

- Claude Code executes a `headersHelper` as an arbitrary shell command. For a server in a project `.mcp.json` or at
  local scope, it runs the helper only after you accept the trust dialog for the project directory the server is
  declared in.
  [mcp › Trust a folder before its headersHelper runs](https://code.claude.com/docs/en/mcp#trust-a-folder-before-its-headershelper-runs)
- A parent folder's trust doesn't count, and neither does the automatic trust a `claude -p` or SDK session gets for
  hooks in settings files.
  [mcp › Trust a folder before its headersHelper runs](https://code.claude.com/docs/en/mcp#trust-a-folder-before-its-headershelper-runs)
- Until you trust the folder, Claude Code connects the server with its static `headers` alone. In a `claude -p` or SDK
  session it also prints one [`headersHelper not run`](https://code.claude.com/docs/en/errors#headershelper-not-run) line per server to stderr,
  telling you how to grant the trust.
  [mcp › Trust a folder before its headersHelper runs](https://code.claude.com/docs/en/mcp#trust-a-folder-before-its-headershelper-runs)
- To trust without a dialog, set `projects["<path>"].hasTrustDialogAccepted` to `true` in `~/.claude.json`, where
  `<path>` is the folder Claude Code
  [keys the trust on](https://code.claude.com/docs/en/permissions#project-allow-rules-and-workspace-trust).
  [mcp › Trust a folder before its headersHelper runs](https://code.claude.com/docs/en/mcp#trust-a-folder-before-its-headershelper-runs)
- Claude Code applies the same rule to a server declared inline in an agent file, checking where that file came from:
  your project, for a file in its `.claude/agents/` directory, or an `--add-dir` directory. Until you trust that project
  or directory itself, Claude Code doesn't load the server at all, so its helper never runs.
  [mcp › Trust a folder before its headersHelper runs](https://code.claude.com/docs/en/mcp#trust-a-folder-before-its-headershelper-runs)

## Not stated by the documentation

- What Claude Code does when a `headersHelper` exits with an error, prints something other than the required JSON, or
  exceeds the 10 seconds: whether it connects with the static `headers` or fails the connection.
  [mcp › Use dynamic headers for custom authentication](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication)
