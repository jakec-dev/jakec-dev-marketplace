# Writing a server for Claude Code

What the author of an MCP server sets so that it works well in Claude Code (descriptions, schemas, `_meta` fields,
elicitation, tasks and the stdio environment), and how to use Claude Code itself as a server.

## Contents

- Descriptions and server instructions
- Loading upfront or deferred
- Input schemas
- Result size, approval and safe repeats
- Elicitation modes
- Answering a call with a task
- Task status, results and questions
- Task time to live and poll interval
- Skills that a server provides
- What a server receives from Claude Code
- Claude Code as an MCP server
- Not stated by the documentation

## Descriptions and server instructions

- With tool search on, server instructions become more useful: they help Claude understand when to search for your
  tools, similar to how skills work. Make them clear and descriptive, and explain what category of tasks your tools
  handle, when Claude should search for your tools, and the key capabilities your server provides.
  [mcp › Tool search for MCP server authors](https://code.claude.com/docs/en/mcp#tool-search-for-mcp-server-authors)
- By default, Claude Code cuts server instructions, and the description of a tool that loads upfront, at 4,096
  characters, and the description of a tool that Claude loads through tool search at 16,384. Claude sees only the text
  before the cut.
  [mcp › Tool search for MCP server authors](https://code.claude.com/docs/en/mcp#tool-search-for-mcp-server-authors)
- Keep descriptions and instructions concise, and put critical details near the start. When tool search matches
  Claude's query against a tool's description, it reads only the part within the shorter limit, so put the words Claude
  would search for near the start too.
  [mcp › Tool search for MCP server authors](https://code.claude.com/docs/en/mcp#tool-search-for-mcp-server-authors)
- A tool keeps the shorter limit whenever it isn't deferred, for example when tool search is off, when the tool is
  marked to load upfront, or when its server is exempt from deferral.
  [mcp › Tool search for MCP server authors](https://code.claude.com/docs/en/mcp#tool-search-for-mcp-server-authors)
- A user can set `CLAUDE_CODE_MAX_MCP_DESCRIPTION_LENGTH` to a number of characters, which Claude Code then uses for
  both limits, for the MCP servers in their session: `8192` raises the 4,096 limit and lowers the 16,384 one.
  [mcp › Change the description length limits](https://code.claude.com/docs/en/mcp#change-the-description-length-limits)
- `CLAUDE_CODE_MAX_MCP_DESCRIPTION_LENGTH` accepts a positive whole number in plain digits. Anything else is ignored and
  the defaults apply.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Descriptions and instructions from some of the MCP servers that Anthropic hosts at `api.anthropic.com` reach Claude in
  full, and that variable doesn't cut them.
  [mcp › Change the description length limits](https://code.claude.com/docs/en/mcp#change-the-description-length-limits)

## Loading upfront or deferred

- To control how one of your server's tools loads, set `"anthropic/alwaysLoad"` in that tool's `_meta` object. The
  person who adds your server can also set `alwaysLoad` for the whole server in their configuration, and their setting
  can override yours.
  [mcp › Mark a tool to load upfront or stay deferred](https://code.claude.com/docs/en/mcp#per-tool-alwaysload)

  | Your tool's value | What happens |
  | :- | :- |
  | `true` | The tool loads upfront. Startup doesn't wait for your server because of this value. The person configuring your server can still [defer all of its tools](https://code.claude.com/docs/en/mcp#defer-a-servers-tools) |
  | `false` | The tool stays deferred when their configuration sets `"alwaysLoad": true`. This applies when your server is passed with [`--mcp-config`](https://code.claude.com/docs/en/cli-reference#cli-flags), supplied by an [Agent SDK application](https://code.claude.com/docs/en/agent-sdk/mcp#in-code), or provided by a [plugin](https://code.claude.com/docs/en/mcp#plugin-provided-mcp-servers). On other servers the tool loads upfront |

  ```json
  {
    "name": "search_tickets",
    "description": "Searches the ticket tracker by keyword",
    "_meta": {
      "anthropic/alwaysLoad": true
    }
  }
  ```

## Input schemas

- The Claude API doesn't accept `anyOf`, `oneOf` or `allOf` at the root of a tool's input schema. Tools that have one
  stay available: Claude Code flattens the schema into a single object and prepends a sentence to the tool's
  description that tells Claude which parameter groups belong together. Combinators nested inside `properties` are sent
  unchanged.
  [mcp › Tool input schemas with a root-level combinator](https://code.claude.com/docs/en/mcp#tool-input-schemas-with-a-root-level-combinator)
  - `allOf`: properties from every branch are merged, and each branch's `required` list still applies.
  - `anyOf` and `oneOf`: properties from every branch are merged, and each branch's `required` list is described in
    the tool description.
- After flattening, your server receives whichever arguments Claude chose, so keep validating the combination
  server-side.
  [mcp › Tool input schemas with a root-level combinator](https://code.claude.com/docs/en/mcp#tool-input-schemas-with-a-root-level-combinator)
- A tool with a root-level combinator is skipped when Claude Code can't produce a schema the API accepts, or when
  feature flag fetching is on but the flags haven't arrived. The server's log records the reason, and the server's
  other tools stay available.
  [mcp › Tool input schemas with a root-level combinator](https://code.claude.com/docs/en/mcp#tool-input-schemas-with-a-root-level-combinator)
- As it loads a server's tools, Claude Code excludes a tool whose input schema breaks either of these rules; the
  server's other tools are unaffected:
  [mcp › Tools with invalid input schemas](https://code.claude.com/docs/en/mcp#tools-with-invalid-input-schemas)
  - Top-level property names must be 1 to 64 characters long and use only ASCII letters and digits, `_`, `.` and `-`.
  - The schema must be valid against the JSON Schema draft 2020-12 meta-schema. Claude Code applies this check to
    schemas that declare no `$schema` or declare draft 2020-12. A schema that declares another dialect skips this
    check, though the property-name check still applies.
- When Claude Code excludes a tool, it records the reason in the server's log and tells Claude which tools it excluded
  and why, so you can ask Claude why a tool is missing. A schema fixed on the server brings the tool back the next time
  Claude Code loads the server's tools.
  [mcp › Tools with invalid input schemas](https://code.claude.com/docs/en/mcp#tools-with-invalid-input-schemas)
- When feature flag fetching is on but the flags haven't arrived, a tool that breaks a rule isn't excluded: Claude gets
  it unchanged, and the server's log records `input schema would be rejected by the Anthropic API`.
  [mcp › Tools with invalid input schemas](https://code.claude.com/docs/en/mcp#tools-with-invalid-input-schemas)
- A debug log line containing `the API refused this tool's input schema` names a tool whose schema the API rejected.
  Claude Code removes some or all of that schema and resends the request, so Claude can still call the tool. Fix the
  schema on the server (the line ends with `The API said:` and the reason), and validate the arguments the server
  receives, because Claude's calls might not match your schema.
  [mcp › Tools whose input schema the API refuses](https://code.claude.com/docs/en/mcp#tools-whose-input-schema-the-api-refuses)

## Result size, approval and safe repeats

- By default, successful results that exceed 50,000 characters are saved to disk and replaced with a file reference. To
  let a tool return more, such as a database schema or a full file tree, set `_meta["anthropic/maxResultSizeChars"]` in
  its `tools/list` entry. Claude Code raises that tool's threshold to the value, up to a hard ceiling of 500,000
  characters.
  [mcp › Raise the limit for a specific tool](https://code.claude.com/docs/en/mcp#raise-the-limit-for-a-specific-tool)
- For text content, the annotation applies independently of `MAX_MCP_OUTPUT_TOKENS`, so users don't need to raise that
  variable. Tools that return image data are still subject to the token limit.
  [mcp › Raise the limit for a specific tool](https://code.claude.com/docs/en/mcp#raise-the-limit-for-a-specific-tool)

  ```json
  {
    "name": "get_schema",
    "description": "Returns the full database schema",
    "_meta": {
      "anthropic/maxResultSizeChars": 200000
    }
  }
  ```

- To require explicit approval for a tool, set `_meta["anthropic/requiresUserInteraction"]` to `true` in its
  `tools/list` entry. The value must be the JSON Boolean `true`; any other value is ignored. Use it for tools whose
  permission prompt is itself the point, such as a consent or access-grant step. Other tools from the same server keep
  their normal permission behaviour.
  [mcp › Require approval for a specific tool](https://code.claude.com/docs/en/mcp#require-approval-for-a-specific-tool)
- Claude Code shows that tool's permission prompt on every call Claude makes, even in `acceptEdits`, `auto` and
  `bypassPermissions` modes, and offers no "don't ask again" option. Allow rules that match the tool don't skip the
  prompt. In `dontAsk` mode, or a `-p` run with nothing to answer the prompt, Claude Code denies the call.
  [mcp › Require approval for a specific tool](https://code.claude.com/docs/en/mcp#require-approval-for-a-specific-tool)
- On a surface that normally lets you approve tool calls with one tap, such as Remote Control, Claude Code withholds the
  one-tap action for a flagged tool and shows the tool's full permission prompt instead.
  [mcp › Require approval for a specific tool](https://code.claude.com/docs/en/mcp#require-approval-for-a-specific-tool)
- In non-interactive mode with `--permission-prompt-tool`, an `allow` result from the prompt tool for a flagged tool
  becomes a deny with the message `MCP tool requires user interaction; not supported via --permission-prompt-tool`.
  [mcp › Require approval for a specific tool](https://code.claude.com/docs/en/mcp#require-approval-for-a-specific-tool)
- Mark the tools that are safe to call twice, so that Claude Code can repeat a call that was pending when a connection
  closed: it can repeat such a call to an HTTP server or a claude.ai connector once, on a new connection. A call it
  doesn't repeat can fail with `connection closed before the tool call was answered`.
  [mcp › Mark tools that are safe to call twice](https://code.claude.com/docs/en/mcp#tool-calls-pending-when-a-connection-closes)
- To mark a tool, set one of these `annotations` to `true` in its `tools/list` entry:
  [mcp › Mark tools that are safe to call twice](https://code.claude.com/docs/en/mcp#tool-calls-pending-when-a-connection-closes)
  - `idempotentHint`: the tool can change something, and calling it again with the same arguments is safe.
  - `readOnlyHint`: the tool changes nothing. Claude Code also runs the tool's calls in parallel with other read-only
    calls.

  ```json
  {
    "name": "set_issue_status",
    "annotations": {
      "idempotentHint": true
    }
  }
  ```

## Elicitation modes

- The client capabilities Claude Code sends when it connects tell your server which elicitation modes it can request.
  It declares `elicitation: {form: {}, url: {}}`, so a server can request both, on connections that use protocol
  revision 2026-07-28, and on connections on revision 2025-11-25 and older to the stdio, `sse`, `http` and `ws` servers
  in a user's Claude Code MCP configuration.
  [mcp › Elicitation modes Claude Code declares](https://code.claude.com/docs/en/mcp#elicitation-modes-claude-code-declares)
- On its other connections on the earlier revisions, such as to claude.ai connectors, Claude Code declares the bare
  `elicitation: {}`, which permits elicitation requests in form mode only.
  [mcp › Elicitation modes Claude Code declares](https://code.claude.com/docs/en/mcp#elicitation-modes-claude-code-declares)
- A server built on Java MCP SDK 0.17.0 or earlier can refuse a declaration that has `form` and `url` in it.
  [mcp › Elicitation modes Claude Code declares](https://code.claude.com/docs/en/mcp#elicitation-modes-claude-code-declares)

## Answering a call with a task

- A server can answer a long-running `tools/call` with a task, as the
  [MCP tasks extension](https://modelcontextprotocol.io/extensions/tasks/overview) defines. On a protocol revision
  2026-07-28 connection, each request carries Claude Code's client capabilities at
  `params._meta["io.modelcontextprotocol/clientCapabilities"]`, with `"io.modelcontextprotocol/tasks": {}` under
  `extensions`. A `tools/call` request that
  [can't become a task](https://code.claude.com/docs/en/mcp#requirements-for-mcp-tasks) omits that extension.
  [mcp › MCP tasks for server authors](https://code.claude.com/docs/en/mcp#mcp-tasks-for-server-authors)
- Answer with a task only when the request carries the extension; otherwise the call fails with the tool error
  `Unsupported result type 'task' for tools/call`. It fails the same way if your answer has no `taskId` or no valid
  `status`.
  [mcp › Answer the call with a task](https://code.claude.com/docs/en/mcp#answer-the-call-with-a-task)
- On an HTTP or claude.ai connector server, the task answer has to start within the per-request timer (60 seconds by
  default), so accept the job and answer first, then do the work.
  [mcp › Answer the call with a task](https://code.claude.com/docs/en/mcp#answer-the-call-with-a-task)
- The task object is the JSON-RPC `result` of your `tools/call` response and needs no `content` array. Claude Code
  accepts one that omits `createdAt`, `lastUpdatedAt` or `ttlMs`, or that sets `pollIntervalMs` to `null`.
  [mcp › Answer the call with a task](https://code.claude.com/docs/en/mcp#answer-the-call-with-a-task)

  ```json
  {
    "resultType": "task",
    "taskId": "build-7f3a9c2e",
    "status": "working",
    "statusMessage": "Compiling, 40 of 212 files done",
    "createdAt": "2026-10-22T14:03:07Z",
    "lastUpdatedAt": "2026-10-22T14:03:07Z",
    "ttlMs": null,
    "pollIntervalMs": 10000
  }
  ```

  | Field | How Claude Code handles it |
  | - | - |
  | `resultType` | Set it to `"task"` to mark the reply as a task. Without it, Claude Code reads the reply as a plain result |
  | `taskId` | Required. At most 1,024 printable ASCII characters with no spaces, or the call fails with a tool error beginning `MCP server "<name>" returned a malformed task handle for tool "<tool>"`. Keep the ID answerable across connections, because after a resume Claude Code asks about it on a new connection |
  | `status` | Required. One of `working`, `input_required`, `completed`, `failed`, or `cancelled`. Another value gives the `Unsupported result type` error |
  | `createdAt`, `lastUpdatedAt`, `ttlMs` | Required by the tasks extension, and `ttlMs` may be `null`. Claude Code doesn't drop a task because its `ttlMs` has passed |
  | `pollIntervalMs` | Optional. Milliseconds between `tasks/get` requests, read again from each `tasks/get` response. Outside the cloud, Claude Code clamps the value to between 250 and 30000, and uses 2000 when the field is absent or `null` |
  | `statusMessage` | Optional. `/tasks` shows the value from your latest `tasks/get` response, not this first one, and a response that omits the field clears it. A [status message from Claude Code](https://code.claude.com/docs/en/mcp#status-messages-on-an-mcp-task) can take its place |

## Task status, results and questions

- Right after the task answer, Claude Code sends `tasks/get` with `{ "taskId": ... }`, then repeats it once per poll
  interval. The tasks extension requires your response to carry `"resultType": "complete"` along with `taskId`,
  `status`, `createdAt`, `lastUpdatedAt` and `ttlMs`. `ttlMs` may be `null`, and `statusMessage` and `pollIntervalMs`
  are optional.
  [mcp › Report status, results, and questions](https://code.claude.com/docs/en/mcp#report-status-results-and-questions)

  ```json
  {
    "resultType": "complete",
    "taskId": "build-7f3a9c2e",
    "status": "completed",
    "createdAt": "2026-10-22T14:03:07Z",
    "lastUpdatedAt": "2026-10-22T14:09:41Z",
    "ttlMs": null,
    "result": {
      "content": [{ "type": "text", "text": "Build succeeded: 212 files, 0 warnings" }]
    }
  }
  ```

  | Status, method, or response | How Claude Code handles it |
  | - | - |
  | `working` | Keeps polling |
  | `completed` | Gives Claude the normal `tools/call` result in the top-level `result` object. `isError: true` in it is reported as a failure |
  | `failed` | Tells Claude the `message` of the top-level `error` object `{ code, message, data }`, which the tasks extension requires on a failed task. Without that `message`, Claude gets `statusMessage` instead, or else `Task failed` |
  | `cancelled` | Tells Claude `statusMessage`, or else `Task was cancelled by the server` |
  | `input_required` | Reads `inputRequests`, an object that maps a key you choose to `{ method, params }`. Claude Code answers each key once through `tasks/update` with `{ taskId, inputResponses }`, where `inputResponses` maps the same key to that request's result. Keys beyond 16 per task are ignored |
  | Methods in `inputRequests` | `elicitation/create` reaches a person in interactive terminal sessions. `roots/list` is served outside the cloud. When Claude Code can't serve a request, it asks the server to cancel the task |
  | Another `status` value | Claude Code asks the server to cancel the task and reports it to Claude as failed |
  | JSON-RPC error `-32602` | Read as an unknown task ID. For a task in the background outside the cloud, Claude Code keeps asking for up to five minutes, then reports the outcome to Claude as unknown |
  | `tasks/cancel` | Sent, for example, when Claude or the person stops the task while the server is connected. Not sent on exit |
  | `tasks/result`, `tasks/list`, `notifications/tasks` | Not used, so put the outcome in your `tasks/get` responses |

## Task time to live and poll interval

- Keep a finished task's result for at least an hour, and longer if you can. A person can exit while a remote server's
  task runs and resume the session later, and Claude then gets the result only if your server still knows the task.
  [mcp › Choose a time to live and a poll interval](https://code.claude.com/docs/en/mcp#choose-a-time-to-live-and-a-poll-interval)
- Set `ttlMs` and `pollIntervalMs`, both in milliseconds, in your `tools/call` answer and your `tasks/get` responses.
  [mcp › Choose a time to live and a poll interval](https://code.claude.com/docs/en/mcp#choose-a-time-to-live-and-a-poll-interval)
  - `ttlMs`: how long your server keeps the task, counted from its creation. Send your longest run time plus the time
    you keep the result, such as `5400000` for a 30-minute job and one hour, or `null` if your server keeps tasks with
    no time limit.
  - `pollIntervalMs`: send 10000 to 30000 for a job that runs longer than a minute, so your server answers fewer status
    checks, and 2000 for a shorter job, so Claude gets the result sooner.
- Keep `pollIntervalMs` at 30000 or below: in cloud sessions and claude.ai chats, checks can follow a higher value as
  sent and delay the result.
  [mcp › Choose a time to live and a poll interval](https://code.claude.com/docs/en/mcp#choose-a-time-to-live-and-a-poll-interval)

## Skills that a server provides

- List every file in the skill with its SHA-256 digest, as the
  [Skills extension](https://modelcontextprotocol.io/extensions/skills/overview) describes.
  [mcp › Choose between plugin skills and MCP skills](https://code.claude.com/docs/en/mcp#choose-between-plugin-skills-and-mcp-skills)
- Put a skill in either your plugin or your server, because a skill in both can appear twice: `my-plugin:pdf` and
  `docs:pdf`, for example.
  [mcp › Choose between plugin skills and MCP skills](https://code.claude.com/docs/en/mcp#choose-between-plugin-skills-and-mcp-skills)
- You can't use these features of local skills in an MCP skill:
  [skills › Features Claude Code ignores in MCP skills](https://code.claude.com/docs/en/skills#features-claude-code-ignores-in-mcp-skills)
  - Frontmatter fields: `allowed-tools`, `disallowed-tools`, `hooks`, `model`, `effort`, `context`, `agent`,
    `background`, `shell`, `paths` and `metadata`
  - `!` commands
  - `@` file references
  - `${CLAUDE_PROJECT_DIR}` and `${CLAUDE_SESSION_ID}` substitution

## What a server receives from Claude Code

- Claude Code sets `CLAUDECODE` to `1` in stdio MCP server subprocesses, as it does in Bash and PowerShell tool, tmux,
  hook and status line subprocesses, and IDE extensions set it in their integrated terminals.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- `CLAUDE_CODE_CHILD_SESSION` is not set for stdio MCP server subprocesses, so it tells a process spawned directly by a
  tool call or hook apart from one inside a stdio server.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- A stdio MCP server subprocess gets the session ID in `CLAUDE_CODE_SESSION_ID` and retains the ID it was spawned with.
  On `--resume <session-id>` it receives the resumed ID; on `--continue`, or `--resume` without an explicit ID, it may
  receive the initial startup ID instead.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Claude Code can tell most MCP servers when tool search or Code Mode is on, with `com.anthropic/tool-search` and
  `com.anthropic/code-mode` keys in the `_meta` of `tools/list` requests. It can send them by default.
  `CLAUDE_CODE_MCP_TOOL_DISCOVERY=1` turns this on and `0` omits the keys; the variable is ignored in project and local
  settings.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## Claude Code as an MCP server

- `claude mcp serve` starts Claude Code as a stdio MCP server that other applications can connect to. The command keeps
  running while it waits for a client to connect over stdin and stdout.
  [mcp › Use Claude Code as an MCP server](https://code.claude.com/docs/en/mcp#use-claude-code-as-an-mcp-server)
- A client's configuration, such as Claude Desktop's `claude_desktop_config.json`, takes this entry. `command` must
  reference the Claude Code executable: if `claude` is not in your system's PATH, give the full path (`which claude`
  prints it), or you get errors like `spawn claude ENOENT`.
  [mcp › Use Claude Code as an MCP server](https://code.claude.com/docs/en/mcp#use-claude-code-as-an-mcp-server)

  ```json
  {
    "mcpServers": {
      "claude-code": {
        "type": "stdio",
        "command": "claude",
        "args": ["mcp", "serve"],
        "env": {}
      }
    }
  }
  ```

- The server only exposes Claude Code's tools to the client, so the client is responsible for implementing user
  confirmation for individual tool calls.
  [mcp › Use Claude Code as an MCP server](https://code.claude.com/docs/en/mcp#use-claude-code-as-an-mcp-server)
- A `backgroundOutputPath` field in the JSON text of a Bash or PowerShell result from `claude mcp serve` means the call
  left its command running in the background: the client set `run_in_background: true`, or a foreground command moved
  there on reaching its timeout. It holds the path of the output file, which the client can open or pass as `file_path`
  to the server's `Read` tool.
  [mcp › Read a background command's output as an MCP client](https://code.claude.com/docs/en/mcp#read-a-background-command’s-output-as-an-mcp-client)
- Nothing marks the end of that file, and the client isn't notified. To tell when the command has finished, append an
  `echo` of a fixed string to the `command` value, as in `npm test; echo DONE`, and look for the string in the file.
  [mcp › Read a background command's output as an MCP client](https://code.claude.com/docs/en/mcp#read-a-background-command’s-output-as-an-mcp-client)
- To read the end of long output, call `Read` with `offset` and `limit`, which works at any file size (with only
  `file_path` it returns the first page, or fails when the file exceeds the size limit): first with both set to `1` to
  get `totalLines`, then with `offset` set to `totalLines` minus nine and `limit` `10`.
  [mcp › Read a background command's output as an MCP client](https://code.claude.com/docs/en/mcp#read-a-background-command’s-output-as-an-mcp-client)

## Not stated by the documentation

- What values the `com.anthropic/tool-search` and `com.anthropic/code-mode` keys carry.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Which of Claude Code's tools `claude mcp serve` exposes besides Bash, PowerShell and `Read`, and whether the
  permission rules and hooks in the user's settings apply to a client's calls.
  [mcp › Use Claude Code as an MCP server](https://code.claude.com/docs/en/mcp#use-claude-code-as-an-mcp-server)
