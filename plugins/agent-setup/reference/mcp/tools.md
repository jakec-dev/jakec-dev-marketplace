# Tools, resources and prompts

How the tools, resources and prompts of an MCP server reach Claude: names, tool search, output limits, elicitation,
`@` references and commands.

## Contents

- Tool names
- What loads at session start
- Tool search settings
- Tool search through a gateway
- One server loaded upfront or deferred
- Server changes and the prompt cache
- Output limits
- Images in tool results
- Elicitation
- Resources
- Prompts as commands

## Tool names

- The full name of an MCP tool has the form `mcp__<server>__<tool>`. To see it, run `/mcp` in your session and select
  the tool.
  [mcp › Tools with names longer than 128 characters](https://code.claude.com/docs/en/mcp#tools-with-names-longer-than-128-characters)
- In tool names, characters such as `.` or spaces in a server name become `_`: the tools of a server you configured as
  `my.server` start with `mcp__my_server__`. A server that a plugin provides has a plugin-scoped form.
  [permissions › MCP](https://code.claude.com/docs/en/permissions#mcp)
- Tools from connectors that Claude Code fetches itself appear as `mcp__claude_ai_<server>__<tool>`.
  [permissions › MCP](https://code.claude.com/docs/en/permissions#mcp)
- Claude Code leaves an MCP tool out of the tools it sends to Claude when its full name is over 128 characters, because
  the Claude API rejects a request that includes such a tool. The server's other tools keep working. If `/mcp` lists a
  tool that Claude can't call, check this length.
  [mcp › Tools with names longer than 128 characters](https://code.claude.com/docs/en/mcp#tools-with-names-longer-than-128-characters)

## What loads at session start

- Tool search defers MCP tool definitions until Claude needs them. Only tool names and server instructions load at
  session start, so more MCP servers have minimal impact on the context window.
  [mcp › Scale with MCP tool search](https://code.claude.com/docs/en/mcp#scale-with-mcp-tool-search)
- Claude Code doesn't impose a fixed per-server tool cap. The practical limit is your context window budget.
  [mcp › Scale with MCP tool search](https://code.claude.com/docs/en/mcp#scale-with-mcp-tool-search)
- Run `/context all` to see how many tokens each loaded MCP tool uses.
  [features-overview › Understand how features load](https://code.claude.com/docs/en/features-overview#understand-how-features-load)

## Tool search settings

- Tool search is enabled by default.
  [mcp › Configure tool search](https://code.claude.com/docs/en/mcp#configure-tool-search)
- Claude Code uses tool search on Claude Opus 4, Claude Sonnet 4, Claude Haiku 4.5, and later models, or Opus 4.5,
  Sonnet 4.5, Haiku 4.5, and later models on Google Cloud's Agent Platform. On earlier models it loads all MCP tools
  upfront, and `ENABLE_TOOL_SEARCH=true` doesn't override this.
  [mcp › Configure tool search](https://code.claude.com/docs/en/mcp#configure-tool-search)
- Tool search isn't supported on Microsoft Foundry deployments hosted on Azure, which reject it server-side. Claude
  Code detects the rejection and loads MCP tools upfront for that deployment. `ENABLE_TOOL_SEARCH` can't override this.
  [mcp › Scale with MCP tool search](https://code.claude.com/docs/en/mcp#scale-with-mcp-tool-search)
- Outside the desktop app's Code tab, `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS` keeps tool search off, and setting
  `ENABLE_TOOL_SEARCH` yourself doesn't override it. Your organization can keep tool search on under this variable
  through managed settings, depending on how you sign in and connect.
  [mcp › Configure tool search](https://code.claude.com/docs/en/mcp#configure-tool-search)
- Set the `ENABLE_TOOL_SEARCH` environment variable in your shell or in the `env` field of `settings.json`.
  [mcp › Configure tool search](https://code.claude.com/docs/en/mcp#configure-tool-search)

| Value | Behavior |
| :- | :- |
| (unset) | All MCP tools deferred and loaded on demand. Loaded upfront on models earlier than Opus 4 and Sonnet 4, on the [earlier Agent Platform models](https://code.claude.com/docs/en/mcp#configure-tool-search), and on Microsoft Foundry deployments hosted on Azure |
| `true` | MCP tools deferred, with the same fallbacks as (unset) |
| `auto` | Threshold mode. Tools that would otherwise be deferred load upfront while their definitions total under 10% of the context window. At 10% or more, tool search turns on, and those tools can [stay deferred](https://code.claude.com/docs/en/mcp#tools-that-stay-deferred-below-the-threshold) even if the total falls under 10% |
| `auto:N` | Threshold mode with a custom percentage, where `N` is 0-100. For example, `auto:5` for 5% |
| `false` | All MCP tools loaded upfront, no deferral |

```bash
ENABLE_TOOL_SEARCH=auto:5 claude
```

- If `/context` labels tools `(deferred)` or `(loaded on-demand)` though their definitions total under the `auto`
  threshold, tool search was already on in this conversation and stayed on. The total can drop later, for example while
  MCP servers reconnect after a resume. You don't need to do anything: Claude loads each tool when a task needs it.
  [mcp › Tools that stay deferred below the `ENABLE_TOOL_SEARCH=auto` threshold](https://code.claude.com/docs/en/mcp#tools-that-stay-deferred-below-the-threshold)
- You can also disable the `ToolSearch` tool specifically, with a deny rule. If you deny `ToolSearch` or leave it out
  of `--tools`, MCP tools load upfront, but a request can still carry a placeholder `defer_loading` entry, which a
  gateway can reject.
  [mcp › Configure tool search](https://code.claude.com/docs/en/mcp#configure-tool-search)

  ```json
  {
    "permissions": {
      "deny": ["ToolSearch"]
    }
  }
  ```

## Tool search through a gateway

- When `ANTHROPIC_BASE_URL` points to a gateway, tool search is on by default. Claude Code expects the gateway to
  forward `defer_loading` tool fields and `tool_reference` blocks, along with the `anthropic-beta` header.
  [mcp › Tool search through an LLM gateway](https://code.claude.com/docs/en/mcp#tool-search-through-a-gateway)
- Claude Code can retry a request without tool search after a `400` or `422`. When the retry works, nothing shows on
  screen and MCP tools load upfront. Claude Code tries tool search again later, at the cost of another rejected request.
  [mcp › Tool search through an LLM gateway](https://code.claude.com/docs/en/mcp#tool-search-through-a-gateway)

## One server loaded upfront or deferred

- To make a server's tools visible to Claude without a search step, set `alwaysLoad` to `true` in that server's
  configuration. The tools then load into context regardless of `ENABLE_TOOL_SEARCH`. The field is available on all
  server types.
  [mcp › Exempt a server from deferral](https://code.claude.com/docs/en/mcp#exempt-a-server-from-deferral)

  ```json
  {
    "mcpServers": {
      "core-tools": {
        "type": "http",
        "url": "https://mcp.example.com/mcp",
        "alwaysLoad": true
      }
    }
  }
  ```

- Use `alwaysLoad: true` for a small number of tools that Claude needs on every turn, because each upfront tool uses
  context that your conversation would otherwise have.
  [mcp › Exempt a server from deferral](https://code.claude.com/docs/en/mcp#exempt-a-server-from-deferral)
- To keep all of a server's tools behind tool search, set `"alwaysLoad": false` in that server's entry. That includes
  tools that the server's author marked to load upfront. If you leave `alwaysLoad` out, those marked tools load upfront.
  [mcp › Defer a server's tools](https://code.claude.com/docs/en/mcp#defer-a-servers-tools)

## Server changes and the prompt cache

- With tools deferred, Claude Code keeps the tool list from the conversation's first request for the whole
  conversation, so a server that connects or disconnects mid-session doesn't disturb anything cached. A server that
  finishes connecting after the first request supplies its tools as deferred definitions that Claude loads on demand.
  [prompt-caching › Connecting or removing an MCP server](https://code.claude.com/docs/en/prompt-caching#connecting-or-removing-an-mcp-server)
- Without tool search, whether a mid-session server change invalidates the cache depends on what changed:
  [prompt-caching › Connecting or removing an MCP server](https://code.claude.com/docs/en/prompt-caching#connecting-or-removing-an-mcp-server)

| Mid-session change | Cache | Tool definitions in the next request |
| - | - | - |
| A server connects, or a [dynamic tool update](https://code.claude.com/docs/en/mcp#dynamic-tool-updates) adds tools | Invalidated | The new definitions are added |
| A server drops out with no action on your part, such as a stdio server's process exiting | Kept | The server's definitions stay unchanged |
| A remote server [reconnects automatically](https://code.claude.com/docs/en/mcp#automatic-reconnection) after its connection drops | Kept, unless a request sent while the server reconnects adds the `WaitForMcpServers` tool, which invalidates the cache once | The server's definitions stay unchanged. A request sent while the server reconnects can add `WaitForMcpServers` when the conversation hasn't listed it yet, and the tool then stays listed for the rest of the conversation |
| You remove a tool on purpose, such as with a [deny rule](https://code.claude.com/docs/en/prompt-caching#denying-an-entire-tool) or by disabling its server in `/mcp` | Invalidated | The definition is removed |

- When you resume a conversation whose tools load upfront, a server can still be connecting as the first request goes
  out. If the transcript recorded that server's tool definitions, the request includes them as recorded, so it doesn't
  change when the server finishes connecting with the same tools.
  [prompt-caching › Connecting or removing an MCP server](https://code.claude.com/docs/en/prompt-caching#connecting-or-removing-an-mcp-server)

## Output limits

- The transcript viewer displays a warning when any MCP tool output exceeds a fixed 10,000 tokens.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- The default maximum for MCP tool output is 25,000 tokens. To change it, set `MAX_MCP_OUTPUT_TOKENS`, for example in
  your shell before you start Claude Code.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)

  ```bash
  export MAX_MCP_OUTPUT_TOKENS=50000
  claude
  ```

- The variable applies to tools that don't declare their own limit. A tool that sets `anthropic/maxResultSizeChars`
  uses that value for text content, regardless of `MAX_MCP_OUTPUT_TOKENS`. Tools that return image data are still
  subject to the variable.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- When a successful result with no image content exceeds the token limit, Claude Code saves it to a file in the
  session's `tool-results` directory under `~/.claude/projects/`. A message that names the file path replaces it in the
  conversation, and Claude reads the file when it needs the content.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- A call moved to a background task reports its result through the task notification. The character limit for text
  results and the cut of error results apply to a call that completes in the foreground.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- For a tool that doesn't declare `anthropic/maxResultSizeChars`, Claude Code saves a successful result with no image
  content to a file once it's longer than 50,000 characters, whatever its token count. `MAX_MCP_OUTPUT_TOKENS` doesn't
  change this threshold.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- When a result is marked `isError: true`, Claude receives its text as the tool's error message. Error text longer than
  about 11,000 characters keeps only its first 5,000 and last 5,000 characters, with a marker between them that says
  how many characters were removed.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- When one response from an HTTP or SSE server passes 16 MiB, Claude Code stops reading it and the request fails. The
  limit applies after decompression to one JSON response body or one event of an event stream. A server maintainer can
  return less data per response, for example by paginating results.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)
- When a WebSocket server sends one message over 16 MiB, Claude Code closes the connection, and calls in progress on
  that server fail. A server maintainer can return less data per message.
  [mcp › MCP output limits and warnings](https://code.claude.com/docs/en/mcp#mcp-output-limits-and-warnings)

## Images in tool results

- When an MCP tool returns a PNG, JPEG, GIF, or WebP image, Claude sees it inline, possibly scaled down or compressed
  to fit the model's image size limits.
  [mcp › Images in tool results](https://code.claude.com/docs/en/mcp#images-in-tool-results)
- Claude Code also saves the original bytes to a file in the session's `tool-results` directory under
  `~/.claude/projects/` and gives Claude the path, so Claude can crop, convert or reuse the full-resolution file.
  [mcp › Images in tool results](https://code.claude.com/docs/en/mcp#images-in-tool-results)
- If you disable session persistence with `--no-session-persistence` or `CLAUDE_CODE_SKIP_PROMPT_HISTORY`, Claude Code
  writes no image file and Claude receives only the inline copy.
  [mcp › Images in tool results](https://code.claude.com/docs/en/mcp#images-in-tool-results)

## Elicitation

- Elicitation is a server's request for structured input from you during a task. Claude Code shows an interactive dialog
  in the terminal and passes your response back to the server. You need no configuration.
  [mcp › Respond to MCP elicitation requests](https://code.claude.com/docs/en/mcp#respond-to-mcp-elicitation-requests)
- For a background session, a reply from the peek panel doesn't answer the dialog: attach with `→` while the reply
  input is empty.
  [agent-view › Peek and reply](https://code.claude.com/docs/en/agent-view#peek-and-reply)
- In form mode, the dialog has form fields that the server defines. In URL mode, Claude Code asks whether to open a
  link in your browser, for a flow that finishes outside the terminal, such as sign-in.
  [mcp › Respond to MCP elicitation requests](https://code.claude.com/docs/en/mcp#respond-to-mcp-elicitation-requests)
- In URL mode, Claude Code passes the URL as a command-line argument to your system's URL handler and caps the length
  of that argument. When the escaped URL is over the cap, you can only decline. Each character that needs escaping, such
  as `%` or `&`, counts four times. The cap is about 8,000 characters for a URL with none of them, and roughly 4,000
  when every third character is a `%`.
  [mcp › Respond to MCP elicitation requests](https://code.claude.com/docs/en/mcp#respond-to-mcp-elicitation-requests)
- To answer elicitation requests automatically without a dialog, use the `Elicitation` hook.
  [mcp › Respond to MCP elicitation requests](https://code.claude.com/docs/en/mcp#respond-to-mcp-elicitation-requests)
- With `--permission-prompts none`, Claude Code cancels any MCP elicitation request that no `Elicitation` hook answers.
  [headless › Turn off permission prompts in unattended runs](https://code.claude.com/docs/en/headless#turn-off-permission-prompts-in-unattended-runs)

## Resources

- Type `@` in your prompt to see the resources from all connected MCP servers, beside files in the autocomplete menu.
  Resource paths are fuzzy-searchable there.
  [mcp › Reference MCP resources](https://code.claude.com/docs/en/mcp#reference-mcp-resources)
- In a prompt, reference a resource as `@server:protocol://resource/path`. One prompt can reference several. Referenced
  resources are fetched automatically and included as attachments.
  [mcp › Reference MCP resources](https://code.claude.com/docs/en/mcp#reference-mcp-resources)

  ```text
  Compare @postgres:schema://users with @docs:file://database/user-model
  ```

- With `claude -p`, a resource mention stays plain text.
  [mcp › Use MCP resources](https://code.claude.com/docs/en/mcp#use-mcp-resources)
- In a message that arrives from another session, Claude sees an `@` mention of a resource as written, and Claude Code
  attaches nothing.
  [cross-session-messaging › Message delivery](https://code.claude.com/docs/en/cross-session-messaging#message-delivery)
- Claude Code automatically provides tools to list and read MCP resources when servers support them. A resource can
  contain any type of content that the server provides.
  [mcp › Reference MCP resources](https://code.claude.com/docs/en/mcp#reference-mcp-resources)
  - The tools are `ListMcpResourcesTool` and `ReadMcpResourceTool`, which reads one resource by URI.
    [tools-reference › Tools reference](https://code.claude.com/docs/en/tools-reference)
- MCP Apps UI resources, with a `ui://` URI or the `text/html;profile=mcp-app` media type, don't appear in the `@`
  suggestions or in the resource list tool's results, so a server that offers only these shows an empty resource list.
  Reading one by its URI still works.
  [mcp › Reference MCP resources](https://code.claude.com/docs/en/mcp#reference-mcp-resources)

## Prompts as commands

- Claude Code lists each prompt of a connected server as the command `/servername:promptname (MCP)`. Type `/` to see
  them. Typing `/mcp__servername__promptname` also runs the prompt.
  [mcp › Execute MCP prompts](https://code.claude.com/docs/en/mcp#execute-mcp-prompts)
- In the `/mcp__servername__promptname` form, Claude Code replaces any character in the server name outside `A-Z`,
  `a-z`, `0-9`, `_`, and `-` with `_`, and uses the prompt name as the server declares it.
  [mcp › Execute MCP prompts](https://code.claude.com/docs/en/mcp#execute-mcp-prompts)
- Pass a prompt's arguments space-separated after the command. Claude Code parses them by the prompt's defined
  parameters, and injects the prompt's result directly into the conversation.
  [mcp › Execute MCP prompts](https://code.claude.com/docs/en/mcp#execute-mcp-prompts)

  ```text
  /mcp__jira__create_issue login-bug high
  ```

- Prompts from a server named `anthropic-skills` don't appear, because Claude Code reserves that name for skills synced
  from claude.ai. The server's tools still work. Rename the server in your MCP configuration to list its prompts.
  [mcp › Use MCP prompts as commands](https://code.claude.com/docs/en/mcp#use-mcp-prompts-as-commands)
