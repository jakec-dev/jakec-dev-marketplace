# Running MCP servers

What happens to an MCP server during a session: status, connection, reconnection, the server process, session changes,
time limits, background calls, MCP tasks, events and channels.

## Contents

- Server status and `/mcp`
- Startup and waiting for servers
- Client runtimes and protocol revision
- Changes while connected
- Dropped and failed connections
- The server process and its requests
- Session changes
- Time limits on tool calls
- Background tool calls
- MCP tasks
- Waiting for, exiting and resuming MCP tasks
- Events and channels
- Not stated by the documentation

## Server status and `/mcp`

- `/mcp [(reconnect|enable|disable) (<server>|all)]` manages server connections and OAuth authentication. With no
  argument it opens the interactive list; `reconnect`, `enable` or `disable` with a server name or `all` changes
  connection state without opening it.
  [commands › All commands](https://code.claude.com/docs/en/commands#all-commands)
- In `-p` mode, `/mcp` with no argument prints a text summary of server status.
  [headless › Create a commit](https://code.claude.com/docs/en/headless#create-a-commit)
- A background session needs attaching for `/mcp`: if its row shows text like `open this session to manage MCP
  servers`, press `Enter` on the row and type the command again. To manage a server without attaching, send
  `/mcp reconnect <server>`, `/mcp enable <server>` or `/mcp disable <server>` from the peek panel.
  [agent-view › Attach to a session](https://code.claude.com/docs/en/agent-view#attach-to-a-session)
- `claude mcp add` confirms a successful add with an `Added ...` line, which means the configuration was written. If it
  prints a `was not saved` or `may not have been saved` message instead, see
  [was not saved](https://code.claude.com/docs/en/errors#mcp-server-was-not-saved-or-removed) or
  [may not have been saved](https://code.claude.com/docs/en/errors#mcp-server-may-not-have-been-saved-or-removed).
  [mcp › Server status](https://code.claude.com/docs/en/mcp#server-status)
- `claude mcp list` shows a health status next to each server it lists, such as `✔ Connected`,
  `! Needs authentication` or `✘ Failed to connect`. A failure status means Claude Code couldn't connect to that
  server, not that the list command failed.
  [mcp › Server status](https://code.claude.com/docs/en/mcp#server-status)
- These statuses report a configuration decision, so `claude mcp get <name>` prints them without connecting to the
  server, and `claude mcp list` prints all but `Rejected`:
  [mcp › Server status](https://code.claude.com/docs/en/mcp#server-status)

  | Status | Meaning and fix |
  | :- | :- |
  | ``⏸ Pending approval (run `claude` here and approve when asked)`` | A project-scoped server from `.mcp.json` that you haven't approved. Run `claude` in the project folder and approve it when asked |
  | `Rejected (see disabledMcpjsonServers in settings)` | A `.mcp.json` server that a `disabledMcpjsonServers` entry rejects. If you rejected it when asked, run `claude mcp reset-project-choices` from the project folder, which resets your approvals and rejections of the project's servers, then run `claude` there and approve it |
  | `⊘ Disabled for this project (re-enable via /mcp)` | A server that the project's `disabledMcpServers` list names. Turn it back on from the `/mcp` panel |
  | `✘ Blocked by enterprise managed policy` | A server that one of your organisation's policies refuses. A server blocked by an allowlist, a denylist or another restriction in [managed MCP configuration](https://code.claude.com/docs/en/managed-mcp#how-restrictions-appear-to-users) is hidden from both commands rather than shown with this status. Ask your administrator which policy blocks it |

- The `/mcp` panel shows the tool count next to each connected server and flags servers that advertise the tools
  capability but expose no tools.
  [mcp › Tool availability](https://code.claude.com/docs/en/mcp#tool-availability)

## Startup and waiting for servers

- If your request needs tools from a server that is still connecting in the background, Claude waits for that server
  before continuing:
  [mcp › Tool availability](https://code.claude.com/docs/en/mcp#tool-availability)
  - With tool search, the default, the wait happens inside the `ToolSearch` call.
  - Without tool search, Claude uses the `WaitForMcpServers` tool. Such configurations include
    `ENABLE_TOOL_SEARCH=false`, and a model earlier than Claude Opus 4.5, Claude Sonnet 4.5 and Claude Haiku 4.5 on
    Google Cloud's Agent Platform. For an `ANTHROPIC_BASE_URL` gateway, see
    [Tool search through an LLM gateway](https://code.claude.com/docs/en/mcp#tool-search-through-a-gateway).
  - On a Microsoft Foundry deployment hosted on Azure, Claude starts on the tool-search path, and after Claude Code
    switches that deployment to upfront loading, tools from a server that finishes connecting are available on
    Claude's next request.
- With tool search on, when a server finishes connecting while Claude is working, Claude Code lists its tool names to
  Claude on its next request in the same turn, so Claude can call them without waiting for your next message.
  [mcp › Tool availability](https://code.claude.com/docs/en/mcp#tool-availability)
- After you resume a session, Claude can call a tool from the saved conversation while its server is still connecting.
  During the server's first connection attempt, Claude Code holds the call for up to 10 seconds. If the server doesn't
  connect in time, the call fails with the `No such tool available` tool error.
  [mcp › Tool availability](https://code.claude.com/docs/en/mcp#tool-availability)
- When you pass `--mcp-config` with `-p`, Claude Code waits for still-pending servers before the first turn, up to the
  `MCP_TIMEOUT` startup timeout, 30 seconds by default. A remote server with a cached tool list skips the wait and
  shows `pending` in `system/init`. In a self-hosted environment, a shorter wait applies.
  [headless › Fail CI when a plugin or MCP server doesn’t load](https://code.claude.com/docs/en/headless#fail-ci-when-a-plugin-or-mcp-server-doesn’t-load)
- In `-p` mode without `--input-format stream-json`, Claude Code waits for still-pending servers before the first turn,
  whatever `MCP_CONNECTION_NONBLOCKING` says. When you pass `--mcp-config`, that wait has a longer deadline. Set that
  variable to `0` to make a non-interactive session wait for MCP servers at startup.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_MCP_STARTUP_WAIT_MS` sets how long in milliseconds the first turn of a non-interactive session waits for
  servers still connecting, in place of the default first-turn wait. In a self-hosted environment, it changes only how
  long the wait lasts. Some servers keep a wait of their own regardless of the value; `0` skips the wait for every
  other server.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `MCP_CONNECT_TIMEOUT_MS` is how long blocking MCP startup waits in a non-interactive session for the connection batch
  before snapshotting the tool list, in milliseconds (default `5000`). It applies when `MCP_CONNECTION_NONBLOCKING=0`
  or for servers marked `alwaysLoad: true`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- With `--permission-prompt-tool`, Claude Code waits for that tool's MCP server to connect before the first turn, up to
  the `MCP_TIMEOUT` startup timeout, 30 seconds by default.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
- During startup, Claude Code connects at most `MCP_SERVER_CONNECTION_BATCH_SIZE` local (stdio) servers in parallel
  (default `3`) and `MCP_REMOTE_SERVER_CONNECTION_BATCH_SIZE` remote (HTTP/SSE) servers (default `20`).
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- With the discovery cache on (`MCP_DISCOVERY_CACHE=1`, or a gradual rollout), these variables govern its entries for
  remote HTTP and SSE servers:
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
  - `MCP_DISCOVERY_CACHE_TTL_S`: seconds an entry is used without refreshing (default `900`). At a start where the
    entry is older, Claude Code still uses it but refreshes it in the background. Capped at
    `MCP_DISCOVERY_CACHE_MAX_STALE_S`.
  - `MCP_DISCOVERY_CACHE_MAX_STALE_S`: maximum age in seconds (default `14400`, capped at 7 days). At a start where
    the entry is older, Claude Code discards it and connects the server at startup.
  - `MCP_DISCOVERY_CACHE_STRIKES`: how many background refreshes in a row can fail before Claude Code discards the
    entry and connects the server at the next start (default `1`). Raise it if your network drops occasionally.

## Client runtimes and protocol revision

- Claude Code connects to MCP servers through the v2 client runtime, built on MCP TypeScript SDK 2.x, which supports
  MCP protocol revision 2026-07-28. Outside compatibility mode, it:
  [mcp › MCP client runtimes](https://code.claude.com/docs/en/mcp#mcp-client-runtimes)
  - Asks HTTP, stdio and claude.ai connector servers whether they support revision 2026-07-28 and uses it with those
    that do. Other servers connect with the earlier handshake.
  - Fails an MCP OAuth sign-in whose authorisation response names an unexpected issuer.
  - Sends MCP OAuth credentials only to a token endpoint served over HTTPS or at `localhost`, `*.localhost`,
    `127.0.0.1` or `::1`. Sign-in fails for a server whose token endpoint uses `http://` anywhere else, such as a
    device on your local network.
- Anthropic can keep a specific server on the earlier handshake, or off its notification stream, with a feature flag
  that Claude Code fetches.
  [mcp › MCP client runtimes](https://code.claude.com/docs/en/mcp#mcp-client-runtimes)
- With `MCP_PROTOCOL_NEGOTIATION` unset, Claude Code can skip asking a stdio server about the new revision for 7 days,
  for example after the server exits when asked. If an upgraded stdio server still connects on the earlier handshake,
  set the variable to `auto`. To stop Claude Code asking servers about revision 2026-07-28, set it to `legacy`.
  [mcp › MCP client runtimes](https://code.claude.com/docs/en/mcp#mcp-client-runtimes)
- Starting Claude Code with `MCP_SDK_GENERATION=v1` runs the v2 runtime in compatibility mode:
  [mcp › Compatibility mode](https://code.claude.com/docs/en/mcp#compatibility-mode)
  - Every server connects with the earlier handshake, whatever `MCP_PROTOCOL_NEGOTIATION` says.
  - Tool calls don't become MCP tasks.
  - An MCP OAuth sign-in continues when the authorisation response names an unexpected issuer, or names none where the
    server's metadata promises one.
  - MCP OAuth token requests can go to an `http://` token endpoint that isn't at `localhost`, `*.localhost`,
    `127.0.0.1` or `::1`.
- With `MCP_SDK_GENERATION=v1` set, a sign-in can complete during an authorisation server mix-up attack, and your
  credentials can cross the network unencrypted. Remove the variable when your servers work without it.
  [mcp › Compatibility mode](https://code.claude.com/docs/en/mcp#compatibility-mode)
- To check whether a session with a server runs in compatibility mode, start it with
  `claude --debug-file /tmp/claude-debug.log` and search the file for `mcp runtime arm`. In compatibility mode, that
  line ends with `(source: env_v1_compat)`.
  [mcp › Compatibility mode](https://code.claude.com/docs/en/mcp#compatibility-mode)

## Changes while connected

- A server can change its tools, prompts or resources while connected and send a `list_changed` notification. In an
  interactive terminal session, Claude Code fetches the updated list, so you don't need to reconnect. In `-p` mode, it
  refreshes only the tool list.
  [mcp › Dynamic tool updates](https://code.claude.com/docs/en/mcp#dynamic-tool-updates)
- If a refresh request fails, Claude Code keeps the server's previously discovered tools, prompts and resources until a
  later refresh succeeds.
  [mcp › Dynamic tool updates](https://code.claude.com/docs/en/mcp#dynamic-tool-updates)
- From a server on revision 2026-07-28, Claude Code receives `list_changed` over a stream it holds open, and reopens it
  when it closes. If the stream keeps closing, Claude Code can wait about six hours before the next try, or stop trying
  for that connection. You keep the last fetched tools, prompts and resources; to pick up changes sooner, reconnect the
  server from `/mcp`.
  [mcp › Notification streams on the v2 runtime](https://code.claude.com/docs/en/mcp#notification-streams-on-the-v2-runtime)

## Dropped and failed connections

- Claude Code reconnects a remote server that drops mid-session and retries an HTTP or SSE server's first connection
  after a transient error.
  [mcp › Automatic reconnection](https://code.claude.com/docs/en/mcp#automatic-reconnection)
- For a dropped remote server, Claude Code first tries to reconnect up to five times with exponential backoff, starting
  at one second and doubling each time:
  [mcp › Mid-session drops of a remote server](https://code.claude.com/docs/en/mcp#mid-session-drops-of-a-remote-server)
  - In an interactive session, `/mcp` shows the server as pending meanwhile. After five failures, Claude Code marks it
    failed, or as needing authentication when it needs authorising again; reconnect a failed server from `/mcp`.
  - If `/mcp` shows the failed server as `retrying`, you can wait: Claude Code can keep retrying for up to about a day.
    To stop the retries, disable the server for the project from `/mcp`.
- If all five attempts fail in a `claude -p` run, the run continues without the server's tools:
  [mcp › Mid-session drops of a remote server](https://code.claude.com/docs/en/mcp#mid-session-drops-of-a-remote-server)
  - After a transient error, such as a 5xx response or a timeout, Claude Code keeps retrying an HTTP or SSE server in
    the background for up to about half an hour, or about a day for some servers, and the tools become available again
    when one connects. To reconnect it in `claude -p` before then, start the run again.
  - When the server needs you to sign in again and `claude mcp list` shows it, sign in with `claude mcp login <name>`
    in your shell, then start the run again.
- When an HTTP or SSE server's first connection fails with a transient error, such as a 5xx response, a refused
  connection or a timeout, Claude Code retries up to three times, then marks the server failed.
  [mcp › Failed first connections](https://code.claude.com/docs/en/mcp#failed-first-connections)
- Those retries don't apply to:
  [mcp › Failed first connections](https://code.claude.com/docs/en/mcp#failed-first-connections)
  - A stdio server's first connection.
  - A WebSocket server's first connection. To try it again in an interactive terminal session, select **Reconnect**
    from the server's menu in `/mcp`.
  - An authentication or not-found error, which needs a configuration change. When a `headersHelper` is the server's
    only source of the `Authorization` header, Claude Code retries an authentication error anyway, since it re-runs the
    helper on each attempt.
- If a server needs more than 30 seconds to start, raise `MCP_TIMEOUT`, in milliseconds, for example
  `MCP_TIMEOUT=60000 claude`.
  [mcp › Failed first connections](https://code.claude.com/docs/en/mcp#failed-first-connections)
- What happens when a stdio server exits or fails to start:
  [mcp › Stdio servers that exit or fail to start](https://code.claude.com/docs/en/mcp#stdio-servers-that-exit-or-fail-to-start)

  | How you run Claude Code | The server's process exits mid-session | The server's first connection fails |
  | - | - | - |
  | Interactive session | Claude Code marks the server as failed. To start it again, select **Reconnect** from the server's menu in `/mcp` | Claude Code marks the server as failed. To start it again, select **Reconnect** from the server's menu in `/mcp` |
  | `claude -p` run | Claude Code starts the server again the next time Claude calls one of the server's tools, and the call runs once the server connects | The run continues without the server's tools. To have Claude Code try the connection again, start the run again. When a plugin provides the server, new runs skip the connection for 15 minutes after a failure, so wait that long first or [retry sooner](https://code.claude.com/docs/en/errors#skipping-connection-recent-failure-cached) |

- After a server connects, Claude Code retries its discovery requests, such as `tools/list`, `prompts/list` and
  `resources/list`, up to three times with short backoff after a transient network or server error. It doesn't retry
  authentication errors, 4xx responses or request timeouts.
  [mcp › Failed discovery requests](https://code.claude.com/docs/en/mcp#failed-discovery-requests)
- To retry every server that failed or needs authentication, run `/mcp reconnect all` at the prompt in an interactive
  terminal session.
  [mcp › Retry failed servers yourself](https://code.claude.com/docs/en/mcp#retry-failed-servers-yourself)
- With tool search, on by default, Claude Code tells Claude which configured server failed and its connection error, so
  Claude reports the failure, and includes the same in `ToolSearch` results that find no matching tool. Without tool
  search, it doesn't report failed connections to Claude.
  [mcp › How Claude learns that a server failed](https://code.claude.com/docs/en/mcp#how-claude-learns-that-a-server-failed)

## The server process and its requests

- When Claude Code disconnects a stdio server, for example at session end, it signals the process and waits briefly
  before forcing it to stop. A server that saves state or removes lock files at shutdown must handle the signal and
  finish in that time:
  [mcp › How Claude Code stops a stdio server](https://code.claude.com/docs/en/mcp#how-claude-code-stops-a-stdio-server)
  - macOS and Linux: `SIGINT`, then `SIGTERM` if still running 100 milliseconds later, then `SIGKILL` after a further
    400 milliseconds.
  - Windows: Claude Code closes the server's stdin, then ends its process tree if still running 300 milliseconds later.
- `CLAUDE_CODE_SHELL_PREFIX` wraps the commands that start stdio servers, passing each as a single shell-quoted string
  in `$1` for the wrapper to re-evaluate.
  [corporate-launcher › Relationship to `CLAUDE_CODE_SHELL_PREFIX`](https://code.claude.com/docs/en/corporate-launcher#relationship-to-claude_code_shell_prefix)
- The wrapper must re-evaluate `$1` with a shell, for example `exec bash -c "$1"`. Treating `$1` as a bare executable
  path breaks stdio servers that pass arguments, such as `npx -y <package>`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_MCP_ALLOWLIST_ENV=1` spawns stdio servers with only a safe baseline environment plus the server's
  configured `env`, instead of inheriting your shell environment.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` removes credentials, recognised by variable name or value shape, from the
  environments of stdio servers and other subprocesses. It leaves GitHub tokens such as `GITHUB_TOKEN`, and
  `HTTP_PROXY` and `HTTPS_PROXY`, in place. Leave it unset if a subprocess needs a removed variable.
  [env-vars › What the subprocess environment scrub removes](https://code.claude.com/docs/en/env-vars#what-the-subprocess-environment-scrub-removes)
- Local MCP servers run outside the sandbox and can run with the same access you have on your computer.
  [sandbox-reference › What runs outside the sandbox](https://code.claude.com/docs/en/sandbox-reference#what-runs-outside-the-sandbox)
- To put them inside an OS boundary, run Claude Code through the sandbox runtime (`@anthropic-ai/sandbox-runtime`),
  which constrains the session's tools, hooks and MCP servers as well as shell commands.
  [sandbox-environments › Sandbox runtime](https://code.claude.com/docs/en/sandbox-environments#sandbox-runtime)
  - The runtime's `srt` command also works for a standalone MCP server.
    [sandbox-environments › Set up and launch the runtime](https://code.claude.com/docs/en/sandbox-environments#set-up-and-launch-the-runtime)
- `--restricted` removes WebFetch and the built-in tools that run commands or code, but MCP servers you pass with flags
  can still run commands.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)
- With the HIPAA configuration applied, Claude Code removes the credentials it uses to reach Anthropic, such as
  `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN`, from the environment of the MCP servers it starts.
  [hipaa-setup › Anthropic credentials in commands, hooks, and MCP servers](https://code.claude.com/docs/en/hipaa-setup#anthropic-credentials-in-commands-hooks-and-mcp-servers)
- On Linux and WSL, `CLAUDE_CODE_TOOL_MEMORY_LIMIT` (such as `4G`) can also cap local MCP server processes, kind `mcp`,
  under the same cap as Bash, PowerShell and Monitor commands; when they can't stay under it, the kernel kills a
  command. `CLAUDE_CODE_TOOL_MEMORY_CGROUP_EXCLUDE` lists kinds to exempt (`none` caps every kind, `all-new` only those
  three tools' commands). Unset, Anthropic's server-delivered configuration decides the other capped kinds.
  [tools-reference › Memory limit on Linux and WSL](https://code.claude.com/docs/en/tools-reference#memory-limit-on-linux-and-wsl)
- A server that a permission-gating hook calls, one that can block or change an action's outcome, is never capped.
  [tools-reference › Memory limit on Linux and WSL](https://code.claude.com/docs/en/tools-reference#memory-limit-on-linux-and-wsl)
- With tracing active, Claude Code adds the `traceparent` header to MCP requests over `http` or `sse` by default only
  when `ANTHROPIC_BASE_URL` is unset or points at the Anthropic API. If it points at a proxy that accepts unrecognised
  headers, set `CLAUDE_CODE_PROPAGATE_TRACEPARENT=1`.
  [monitoring-usage › Traces (beta)](https://code.claude.com/docs/en/monitoring-usage#traces-beta)

## Session changes

- An agent team teammate loads MCP servers when spawned, as a regular session does. If you start the lead with
  `--setting-sources`, teammates load from the same restricted list of sources.
  [agent-teams › Context and communication](https://code.claude.com/docs/en/agent-teams#context-and-communication)
- `/reload-plugins` doesn't apply a reload that would add or remove a plugin MCP server and invalidate the prompt
  cache. It prints a line such as `This reload changes MCP tools (<server>) — your next message will re-read the whole
  conversation instead of using the cache. Run /reload-plugins --force to apply.` Pass `--force` to apply it.
  [plugins/cli-reference › Reloads that change MCP tools](https://code.claude.com/docs/en/plugins/cli-reference#reloads-that-change-mcp-tools)
- In non-interactive mode (`-p`), `/reload-plugins` doesn't apply plugin MCP server changes.
  [commands › All commands](https://code.claude.com/docs/en/commands#all-commands)
- After `/cd`, Claude Code applies the new directory's `.mcp.json` servers, with the same approval as at startup, and
  the local-scope servers you registered in it. It disconnects the previous directory's project and local-scope
  servers, and the servers of plugins no longer enabled.
  [permissions › Move the session to another directory](https://code.claude.com/docs/en/permissions#move-the-session-to-another-directory)
- When you background a session, configuration flags from the original launch, including `--mcp-config` and
  `--strict-mcp-config`, carry through, so its MCP servers remain in effect.
  [agent-view › What carries over when you background](https://code.claude.com/docs/en/agent-view#what-carries-over-when-you-background)

## Time limits on tool calls

- To limit how long an MCP tool call can run, set a value in milliseconds:
  [mcp › Time limits on MCP tool calls](https://code.claude.com/docs/en/mcp#time-limits-on-mcp-tool-calls)
  - Per server: a `timeout` of at least 1000 in the server's configuration entry. It caps the whole call, even while
    the server reports progress, and overrides `MCP_TOOL_TIMEOUT`.
  - Across servers: `MCP_TOOL_TIMEOUT`. Unset, the limit is about 28 hours.
  - Idle calls: `CLAUDE_CODE_MCP_TOOL_IDLE_TIMEOUT`, or `0` for no idle limit. By default, a call with no response or
    progress fails after 30 minutes on stdio servers and five minutes on HTTP, SSE, WebSocket and claude.ai connector
    servers. A longer per-server `timeout` lets that server's calls stay idle that long. IDE and SDK in-process servers
    have no idle limit.
- A per-server `timeout` below 1000 is ignored; an `MCP_TOOL_TIMEOUT` value below 1000 is raised to one second.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_MCP_TOOL_IDLE_TIMEOUT` values below 1000 are raised to one second, and the value is capped at the
  effective `MCP_TOOL_TIMEOUT`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- HTTP, SSE and claude.ai connector servers also have a per-request limit of 60 seconds to start responding. Two pages
  name different variables for raising it:
  - `MCP_TIMEOUT` or the server's `timeout` field above `60000`.
    [mcp › Time limits on MCP tool calls](https://code.claude.com/docs/en/mcp#time-limits-on-mcp-tool-calls)
  - `MCP_TOOL_TIMEOUT` or the per-server `timeout` above `60000`. A lower value still shortens the overall
    tool-execution timeout but leaves the per-request limit at 60 seconds. Stdio and WebSocket servers have no
    per-request timer.
    [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## Background tool calls

- An MCP tool call in the main conversation that runs past two minutes moves to a background task; Claude keeps working
  and gets the result when the call ends. In Code Mode, a call from code waits up to ten minutes first.
  [mcp › Automatic backgrounding of long tool calls](https://code.claude.com/docs/en/mcp#automatic-backgrounding-of-long-tool-calls)
- Follow or stop the task with `/tasks`. If you stop it, Claude doesn't get the result, and the server may still finish
  the work. The task ends when you exit the session, while MCP tasks on a remote server keep running.
  [mcp › Automatic backgrounding of long tool calls](https://code.claude.com/docs/en/mcp#automatic-backgrounding-of-long-tool-calls)
- `CLAUDE_CODE_MCP_AUTO_BACKGROUND_MS` changes the threshold in milliseconds (calls from code in Code Mode still wait
  up to ten minutes if you lower it), and `0` turns backgrounding off. `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1` turns it
  off along with background commands.
  [mcp › Automatic backgrounding of long tool calls](https://code.claude.com/docs/en/mcp#automatic-backgrounding-of-long-tool-calls)
- These calls don't move to the background:
  [mcp › Automatic backgrounding of long tool calls](https://code.claude.com/docs/en/mcp#automatic-backgrounding-of-long-tool-calls)
  - Calls from subagents, except an MCP task in a cloud session or claude.ai chat.
  - Calls to IDE servers.
  - Calls in non-interactive mode, unless `CLAUDE_AUTO_BACKGROUND_TASKS` is `1`.
  - Calls with an open elicitation dialog, until you close it.

## MCP tasks

- An MCP task is a long job, such as a report export or a build, that a server runs itself using the MCP tasks
  extension. In the main conversation, the tool call returns once the server accepts the job, so Claude keeps working.
  The footer shows a count such as `1 MCP task`, and Claude Code follows the task by checking its status.
  [mcp › MCP tasks that run on the server](https://code.claude.com/docs/en/mcp#mcp-tasks-that-run-on-the-server)
- Outside cloud sessions and claude.ai chats, a tool call can become a task only when all of these hold, and the server
  still decides on each call:
  [mcp › What a call needs to become an MCP task](https://code.claude.com/docs/en/mcp#requirements-for-mcp-tasks)
  - The server supports tasks and is an HTTP, stdio or claude.ai connector server on revision 2026-07-28.
  - Anthropic has turned tasks on for your kind of session: terminal CLI sessions, Agent SDK sessions and GitHub Actions
    runs have them. VS Code and desktop app sessions have
    [their own conditions](https://code.claude.com/docs/en/mcp#mcp-tasks-in-vs-code-and-desktop).
  - If feature-flag fetching is off, for example on Amazon Bedrock or with telemetry turned off, the session is an
    interactive terminal session.
  - The call comes from the main conversation, or from a non-fork subagent that the main conversation started. A
    subagent's call needs an interactive terminal session that fetches feature flags, and a server that isn't defined
    in the subagent's own file.
  - The session is interactive, or it is an Agent SDK session or a `claude -p` run reading
    `--input-format stream-json` with `CLAUDE_AUTO_BACKGROUND_TASKS` at `1`, `CLAUDE_CODE_DISABLE_MCP_TASK_BACKGROUND`
    not `1` and `CLAUDE_CODE_MCP_AUTO_BACKGROUND_MS` not `0`.
- To get a task's result in an Agent SDK or stream-json session, keep the session's input open until the task ends.
  [mcp › What a call needs to become an MCP task](https://code.claude.com/docs/en/mcp#requirements-for-mcp-tasks)
- To stop a task, select it in `/tasks` and press `x`, or ask Claude to. Claude Code permanently stops following it and
  asks the server to cancel, though the server may still finish. Reconnect a disconnected server from `/mcp` first so
  the request can go out.
  [mcp › Stop an MCP task or get its result](https://code.claude.com/docs/en/mcp#stop-an-mcp-task-or-get-its-result)
- When a task ends, the transcript shows a line such as `MCP task <server task id> (<server>/<tool>) completed.`; ask
  Claude for the result. When a subagent's call becomes a task in a terminal session, the subagent waits for the result.
  [mcp › Stop an MCP task or get its result](https://code.claude.com/docs/en/mcp#stop-an-mcp-task-or-get-its-result)
- A running task can open an elicitation dialog to ask you for input; if `/tasks` is open, close it to see the dialog.
  Unless Claude is set to wait for the result, press `Esc` to answer later, and reopen the question from `/tasks`, the
  task's details, then `Enter`.
  [mcp › Answer a question from an MCP task](https://code.claude.com/docs/en/mcp#answer-a-question-from-an-mcp-task)
- In `claude -p` runs, Claude Code asks the server to cancel a task that asks a question, without running your
  `Elicitation` hooks.
  [mcp › Answer a question from an MCP task](https://code.claude.com/docs/en/mcp#answer-a-question-from-an-mcp-task)
- These messages, in a task's `/tasks` entry or closing transcript line, mean Claude Code can't reach the server or the
  task. While one shows in `/tasks`, the job may still be running and Claude Code keeps checking. The `300s` and
  configuration messages stay on the entry even after contact returns.
  [mcp › Status messages on an MCP task](https://code.claude.com/docs/en/mcp#status-messages-on-an-mcp-task)

  | Message | What you can do |
  | - | - |
  | `reconnecting…` | If it remains, reconnect from `/mcp` |
  | `server '<name>' did not reconnect within 300s` | Reconnect from `/mcp` |
  | `needs a sign-in to <server>` or `server '<name>' asked for a sign-in, and none was accepted within 300s` | Sign in from `/mcp` |
  | `status requests come back with errors; retrying…` or `the server rejected this task's id; asking again…` | Wait while Claude Code retries |
  | `status requests to server '<name>' came back with errors, and none succeeded in 300s` | Check the server's health or logs |
  | `server '<name>' is not configured in this session; the task may still be running on it` | If a claude.ai connector is still loading, wait for it. Otherwise, restore the server under the same name, then resume the session again |
  | A message beginning `server '<name>' was reconfigured to a different transport since this task was created` | Restore the earlier connection settings, such as the URL, command, args, env, headers, or timeout, then resume the session again |
  | A transcript line ending `outcome unknown.` | Claude Code stopped following the task, and a second call may repeat the work. Before calling the tool again, find out from the server what was done, for example by asking Claude to use the server's other tools |

## Waiting for, exiting and resuming MCP tasks

- A task in the background has no Claude Code time limit by default, outside cloud sessions and claude.ai chats. The
  tool call time limits, including the wall-clock limit and idle timeout, apply until the server answers the call with
  the task, or for the whole task if you make Claude wait. Answered status checks count as activity for the idle
  timeout.
  [mcp › Time limits on MCP tasks](https://code.claude.com/docs/en/mcp#time-limits-on-mcp-tasks)
- To make Claude wait in an interactive terminal session, set one of these, for example in the `env` block of
  `settings.json`:
  [mcp › Make Claude wait for the result of an MCP task](https://code.claude.com/docs/en/mcp#make-claude-wait-for-the-result-of-an-mcp-task)
  - `CLAUDE_CODE_MCP_AUTO_BACKGROUND_MS=0`: Claude waits for every MCP tool call until it ends.
  - `CLAUDE_CODE_DISABLE_MCP_TASK_BACKGROUND=1`: Claude waits for a task's result. While automatic backgrounding is on,
    the call still moves to a background task after two minutes by default; stay in the session until it ends, because
    you lose its result if you exit or background the session.

  ```json
  {
    "env": {
      "CLAUDE_CODE_MCP_AUTO_BACKGROUND_MS": "0"
    }
  }
  ```

- While Claude waits, pressing `Esc` or reaching the wall-clock limit or idle timeout ends the call, and Claude Code
  asks the server to cancel the task.
  [mcp › Make Claude wait for the result of an MCP task](https://code.claude.com/docs/en/mcp#make-claude-wait-for-the-result-of-an-mcp-task)
- What happens to a running task when you leave, background or return to a session:
  [mcp › Exit, clear, or resume while an MCP task runs](https://code.claude.com/docs/en/mcp#exit-clear-or-resume-while-an-mcp-task-runs)

  | Situation | What happens to the task | What you can do |
  | - | - | - |
  | You run `/clear` or `/branch`, or `/resume` another session that isn't [running in the background](https://code.claude.com/docs/en/sessions#resume-a-running-background-session) | While Claude Code stays open, the result arrives in your current conversation | After an exit, `claude --resume` the session the task started in |
  | You exit Claude Code without backgrounding the session | A remote server's task keeps running | Stop it in `/tasks` first, or resume the same session later |
  | You [background the session](https://code.claude.com/docs/en/agent-view#send-the-session-to-the-background) and haven't made Claude wait | A task started in the current main conversation moves to the background session if its server is remote, with no `headers` or `headersHelper` configured | If the task moved, [attach to the background session](https://code.claude.com/docs/en/agent-view#attach-to-a-session) and ask Claude for the result |
  | You return interactively to the session that has the task and isn't running in the background: `claude --resume`, `claude --continue`, or `/resume` | Once the server connects, Claude Code follows the task again, and Claude gets the result if it finished meanwhile and the server still knows it | Keep the server's name and connection settings unchanged |
  | You start a new session, use `--fork-session`, or resume in a one-shot `claude -p "<prompt>"` run | That session or run doesn't follow the task | Attach to the session that has the task, or resume that session interactively or with `--input-format stream-json` |

- A stdio server's process stops when Claude Code exits. Let a task on a stdio server finish, or stop it in `/tasks`,
  before you exit, unless the server's documentation says tasks continue after it stops.
  [mcp › Exit, clear, or resume while an MCP task runs](https://code.claude.com/docs/en/mcp#exit-clear-or-resume-while-an-mcp-task-runs)

- What a resumed session needs to follow its running tasks, and finished results that Claude hasn't read yet, are kept
  in `~/.claude/projects/<project>/<session>/mcp-tasks/`. Claude Code deletes those files once they are older than
  `cleanupPeriodDays`, 30 days by default.
  [claude-directory › Cleaned up automatically](https://code.claude.com/docs/en/claude-directory#cleaned-up-automatically)

## Events and channels

- The `McpEvents` tool lists the events that connected servers offer and subscribes to one. The `ReadNotifications` tool
  reads MCP events.
  [tools-reference › Tools reference](https://code.claude.com/docs/en/tools-reference)
- If a connected server offers MCP events, such as a finished build, Claude can subscribe to one and start working when
  it arrives. MCP events are in public beta and may change.
  [mcp › Subscribe to events from an MCP server](https://code.claude.com/docs/en/mcp#mcp-events)
- Subscribe only to events from servers you trust: an event can contain text others wrote to steer Claude (prompt
  injection), and Claude can act on it with your current permissions while you're away.
  [mcp › Subscribe to events from an MCP server](https://code.claude.com/docs/en/mcp#mcp-events)
- Subscribing needs all of:
  [mcp › Subscribe to events from an MCP server](https://code.claude.com/docs/en/mcp#mcp-events)
  - A claude.ai sign-in on a Pro, Max or Ultra plan.
  - A local, interactive terminal session with Code Mode off.
  - No LLM gateway, and feature-flag fetching on.
  - A model that supports auto mode.
  - An HTTP or stdio server on revision 2026-07-28 that you add to Claude Code, for example with `claude mcp add` or in
    `.mcp.json`. claude.ai connectors aren't supported.
- Claude can't subscribe in some permission modes, such as `bypassPermissions` and `dontAsk`.
  [mcp › Subscribe to events from an MCP server](https://code.claude.com/docs/en/mcp#mcp-events)
- To turn events on, start Claude Code from your shell with `CLAUDE_CODE_EXPERIMENTAL_MCP_EVENTS=1` set, ask Claude
  which events it can subscribe to, name one, such as `Subscribe to build.finished for the main branch`, and approve the
  permission prompt.
  If Claude has no tool for events and you meet the requirements, also set `CLAUDE_CODE_EXPERIMENTAL_CODE_MODE` to `0`
  and start a new session.
  [mcp › Subscribe to events from an MCP server](https://code.claude.com/docs/en/mcp#mcp-events)
- Claude Code ignores `CLAUDE_CODE_EXPERIMENTAL_MCP_EVENTS` in project and local settings.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- To stop a subscription, ask Claude, or run `/tasks`, select it and press `x`. Exiting or `/clear` also ends it.
  Claude stops responding to events after 20 responses without a message from you; send a message to resume.
  [mcp › Subscribe to events from an MCP server](https://code.claude.com/docs/en/mcp#mcp-events)
- A server can also push messages into your session as a
  [channel](https://code.claude.com/docs/en/channels). Outside compatibility mode, a channel server that negotiates
  revision 2026-07-28 can't deliver channel messages, so Claude Code doesn't register it as a channel. To keep it on the
  earlier handshake, set `MCP_PROTOCOL_NEGOTIATION` to `legacy`, which also stops Claude Code asking your other servers
  about that revision.
  [mcp › Push messages with channels](https://code.claude.com/docs/en/mcp#push-messages-with-channels)

## Not stated by the documentation

- How long the first-turn wait lasts in `-p` mode without `--mcp-config`.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Whether the environment scrub also removes a credential set in a stdio server's own `env` block.
  [env-vars › What the subprocess environment scrub removes](https://code.claude.com/docs/en/env-vars#what-the-subprocess-environment-scrub-removes)
