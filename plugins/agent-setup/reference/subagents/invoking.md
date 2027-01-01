# Invoking subagents

How Claude chooses a subagent and how to invoke one: descriptions, built-in subagents, natural language, @-mentions,
`--agent` and the `agent` setting, subagent names and reusing a definition as an agent team teammate.

## Contents

- [How Claude chooses](#how-claude-chooses)
- [Built-in subagents](#built-in-subagents)
- [Invoking one yourself](#invoking-one-yourself)
- [Running the whole session as a subagent](#running-the-whole-session-as-a-subagent)
- [Subagent names](#subagent-names)
- [Agent team teammates](#agent-team-teammates)
- [Resumed sessions](#resumed-sessions)
- [Not stated by the documentation](#not-stated-by-the-documentation)

## How Claude chooses

- Each subagent runs in its own context window with a custom system prompt, specific tool access and your permission
  rules, and sends its own requests, which count toward the same usage limits as the main conversation. Claude uses each
  subagent's description to decide when to delegate tasks.
  [sub-agents › Create custom subagents](https://code.claude.com/docs/en/sub-agents#page-title)
- Claude automatically delegates tasks based on the task description in your request, the `description` field in
  subagent configurations, and current context. To encourage proactive delegation, include phrases like "use
  proactively" in your subagent's description field.
  [sub-agents › Understand automatic delegation](https://code.claude.com/docs/en/sub-agents#understand-automatic-delegation)
- Descriptions take up context, so keep them short. When the combined descriptions of your subagents other than the
  built-in ones exceed 15,000 tokens, Claude Code shows a startup warning, and still loads every subagent. Trim the
  `description` fields and move detail into each subagent's system prompt, which only loads when that subagent runs.
  [sub-agents › Create custom subagents](https://code.claude.com/docs/en/sub-agents#page-title),
  [sub-agents › Understand automatic delegation](https://code.claude.com/docs/en/sub-agents#understand-automatic-delegation)
- If a subagent ships in a plugin, `claude plugin eval` measures how reliably Claude delegates to it across
  realistic prompts: it runs each prompt with and without the plugin and scores the results.
  [sub-agents › Understand automatic delegation](https://code.claude.com/docs/en/sub-agents#understand-automatic-delegation)
- In the transcript, a delegation appears as a tool call row showing the subagent's name followed by a short task
  description, such as `code-improver(Suggest code improvements)`.
  [sub-agents › Quickstart: create your first subagent](https://code.claude.com/docs/en/sub-agents#quickstart-create-your-first-subagent)

## Built-in subagents

- Claude Code includes built-in subagents that Claude automatically uses when appropriate. Each inherits the parent
  conversation's permission rules; most run with a restricted tool set.
  [sub-agents › Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents)
- **Explore**: a fast agent optimized for searching and analyzing codebases. Its tools include Bash and MCP tools and
  exclude Edit, Write, and NotebookEdit. Its purpose is file discovery, code search and codebase exploration. Claude
  delegates to it when it needs to search or understand a codebase without making changes, which keeps exploration
  results out of the main conversation context. When invoking it, Claude specifies a thoroughness level: **quick** for
  targeted lookups, **medium** for balanced exploration, or **very thorough** for comprehensive analysis.
  [sub-agents › Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents)
  - Model: the parent conversation's model. When the parent conversation runs Fable, it depends on how you connect. With
    a Claude subscription, an Anthropic Console account, or an [LLM gateway](https://code.claude.com/docs/en/llm-gateway)
    reached through `ANTHROPIC_BASE_URL`, Explore runs on the Opus model that the `opus` alias resolves to. On Amazon
    Bedrock, Google Cloud's Agent Platform, Microsoft Foundry, Claude Platform on AWS, or a Claude apps gateway,
    Explore stays on Fable.
  - A user or project subagent named `Explore` overrides the built-in and keeps its own `model` field, so define one
    with `model: haiku` to run exploration on a lower-cost model.
- On a self-hosted runner with `--trust-workspace false`, Claude Code ignores a project subagent that has a built-in
  name.
  [sub-agents › Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents)
- **Plan**: a planning agent Claude can use during plan mode to design an implementation. Its model inherits from the
  parent conversation, unless you set `CLAUDE_CODE_SUBAGENT_MODEL` and force it onto every subagent. Its tools include
  Bash and MCP tools and exclude Edit, Write, and NotebookEdit.
  [sub-agents › Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents)
- **General-purpose**: a capable agent for complex, multi-step tasks that require both exploration and action. Its
  tools are every tool available to subagents. Its model is the parent conversation's by default, following the model
  order. Claude delegates to it when the task requires both exploration and modification, complex reasoning to
  interpret results, or multiple dependent steps.
  [sub-agents › Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents)
- Claude Code includes additional helper agents for specific tasks:
  [sub-agents › Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents)

  | Agent | Model | When Claude uses it |
  | :- | :- | :- |
  | claude | None of its own; follows the model order when Claude spawns it as a subagent | When a task doesn't fit a more specialized agent. A catch-all with every tool available to subagents. Also the default agent for a dispatched [background session](https://code.claude.com/docs/en/agent-view); [which permission mode it starts in](https://code.claude.com/docs/en/agent-view#permission-mode-model-and-effort) depends on how the session was started |
  | statusline-setup | Sonnet | When you run `/statusline` to configure your status line |
  | claude-code-guide | Haiku. The agent can switch if the [default Haiku](https://code.claude.com/docs/en/model-config#model-aliases) isn't available in your cloud provider account or [LLM gateway](https://code.claude.com/docs/en/llm-gateway) and you haven't [pinned one](https://code.claude.com/docs/en/model-config#pin-models-for-third-party-deployments). It can then use the [`CLAUDE_CODE_SUBAGENT_MODEL`](https://code.claude.com/docs/en/sub-agents#choose-a-model) variable's value, or else your conversation's model | When you ask questions about Claude Code features |
  | web-fetch | Haiku, or the model of the conversation that starts it [when it can't use Haiku](https://code.claude.com/docs/en/tools-reference#which-model-the-web-fetch-subagent-runs-on) | When Claude reads a web page in a [session that uses this subagent](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent) |

- When Claude needs a web page, it can call the Agent tool to pass `web-fetch` the URL and a question about the page.
  The subagent calls WebFetch, reads the page and sends Claude the answer.
  [tools-reference › The web-fetch subagent](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent)
- A session can use `web-fetch` when you're signed in with a claude.ai account. It is off in setups such as these: you
  turned it off, you connect through an LLM gateway, or Claude Code doesn't fetch feature flags, such as on Amazon
  Bedrock or with `DISABLE_TELEMETRY` set. Without it, Claude calls WebFetch itself, and the model Claude Code uses for
  background tasks reads the page.
  [tools-reference › The web-fetch subagent](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent)
- Signs that the subagent fetched a page: in the terminal, the permission prompt's title is
  `Fetch · from the web-fetch agent`; in VS Code, the fetch appears as an **Agent** row; in `claude -p` or the Agent
  SDK, the `system/init` event lists `web-fetch` under `agents` and no `WebFetch` under `tools`.
  [tools-reference › The web-fetch subagent](https://code.claude.com/docs/en/tools-reference#web-fetch-subagent)
- Subagents work on every provider.
  [feature-availability › Features available on every provider](https://code.claude.com/docs/en/feature-availability#features-available-on-every-provider)

## Invoking one yourself

- Three patterns escalate from a one-off suggestion to a session-wide default: natural language, where you name the
  subagent in your prompt and Claude decides whether to delegate; an @-mention, which tells Claude to run the subagent
  for one task; and session-wide, where the whole session runs as that subagent via the `--agent` flag or the `agent`
  setting.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)
- Natural language has no special syntax. Name the subagent and Claude typically delegates:
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)

  ```text
  Use the test-runner subagent to fix failing tests
  Have the code-reviewer subagent look at my recent changes
  ```

- To @-mention a subagent, type `@` and pick it from the typeahead, the same way you @-mention files. Your full message
  still goes to Claude, which writes the subagent's task prompt based on what you asked.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)

  ```text
  @"code-reviewer (agent)" look at the auth changes
  ```

- Subagents from an enabled plugin appear in the typeahead under their scoped name, such as `my-plugin:code-reviewer`
  or `my-plugin:review:security` when the plugin organizes agents into subfolders.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)
- You can type the mention manually without the picker: `@agent-<name>` for local subagents, or `@agent-` followed by
  the scoped name for plugin subagents, for example `@agent-my-plugin:code-reviewer`. While you type this form the
  typeahead shows file matches rather than agents, but the agent mention still resolves when you submit.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)

## Running the whole session as a subagent

- Pass `--agent <name>` to start a session where the main thread itself takes on that subagent's tool restrictions
  and model. The agent name appears as `@<name>` in the startup header so you can confirm it's active. You can also
  pass a built-in subagent, such as `Explore`.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)

  ```bash
  claude --agent code-reviewer
  ```

- Unless the agent's prompt is empty, a custom subagent's system prompt replaces the default Claude Code system
  prompt entirely, the same way `--system-prompt` does (CLAUDE.md files still load, and `omitClaudeMd` is ignored).
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)
- For a plugin-provided subagent, you can pass only the agent name and Claude Code finds it. If multiple plugins
  provide agents with the same name, pass the scoped name to disambiguate. If the plugin places the agent in a
  subfolder of its `agents/` directory, include the subfolder in the scoped name, for example
  `claude --agent my-plugin:review:security`.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)

  ```bash
  claude --agent security-reviewer
  claude --agent my-plugin:security-reviewer
  ```

- To make a subagent the default for sessions in a project, set `agent` in `.claude/settings.json`. The CLI flag
  overrides the setting if both are present.
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)

  ```json
  {
    "agent": "code-reviewer"
  }
  ```

- The `agent` setting runs the main thread as a named subagent, so Claude Code applies that subagent's system prompt,
  tool restrictions and model to your session. It takes any file's scope, is a string naming a built-in or custom
  agent, and defaults to unset. The same key sets the default agent for sessions you dispatch from `claude agents`.
  [settings-reference › `agent`](https://code.claude.com/docs/en/settings-reference#agent)
- A resumed session that was running a custom agent, started with `--agent` or the `agent` setting, looks for an agent
  by that name: first in the session's original directory, when you have trusted that workspace, then in the directory
  you resume from. If it doesn't find one, the session resumes with the default tools, so the agent's tool restrictions
  no longer apply. Resume with `--agent <name>` to run the session as a different agent.
  [errors › Session agent no longer available](https://code.claude.com/docs/en/errors#session-agent-no-longer-available)

## Subagent names

- If you start a session with agent teams enabled, Claude can give a subagent a name by passing a `name` parameter
  on the Agent tool call, and may do so on its own, without asking you first. The name makes the subagent
  addressable: Claude can message or resume it by name after it finishes.
  [sub-agents › Subagent names](https://code.claude.com/docs/en/sub-agents#subagent-names)
- In an interactive session with agent teams enabled, a subagent that Claude spawns from the main conversation with a
  `name` launches as a teammate instead, unless the call is a fork or passes `isolation` on the call itself. An
  `isolation` value in the subagent's frontmatter doesn't prevent it, and the teammate then runs in the main
  session's working directory.
  [sub-agents › Subagent names](https://code.claude.com/docs/en/sub-agents#subagent-names)
- Agent teams are enabled by setting `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` to `1`, either in your shell environment or
  through settings.json under `env`. In non-interactive mode with the `-p` flag, including Agent SDK sessions, Claude
  doesn't spawn teammates, and a subagent that Claude names runs as an ordinary subagent even with agent teams
  enabled.
  [agent-teams › Enable agent teams](https://code.claude.com/docs/en/agent-teams#enable-agent-teams)
- Claude Code doesn't ask you to confirm a teammate launch.
  [agent-teams › How Claude starts agent teams](https://code.claude.com/docs/en/agent-teams#how-claude-starts-agent-teams)

## Agent team teammates

- When spawning a teammate in either display mode, you can reference a subagent type from the project, user, managed
  or plugin subagent scope, to define a role once and reuse it both as a delegated subagent and as a teammate. Name
  the subagent type when you ask Claude to spawn the teammate.
  [agent-teams › Use subagent definitions for teammates](https://code.claude.com/docs/en/agent-teams#use-subagent-definitions-for-teammates)

  ```text
  Spawn a teammate using the security-reviewer agent type to audit the auth module.
  ```

- Claude Code applies these parts of the named definition to the teammate, though not its `skills`, depending on
  display mode where stated:
  [agent-teams › Use subagent definitions for teammates](https://code.claude.com/docs/en/agent-teams#use-subagent-definitions-for-teammates)
  - **`tools`**: the teammate is limited to the tools in the definition's `tools` list, plus Read, Write, and Edit when
    the definition has persistent memory enabled. For an in-process teammate, Claude Code adds `SendMessage` to that
    list, and in a session that has the Task tools it adds `TaskCreate`, `TaskGet`, `TaskList` and `TaskUpdate` too.
  - **`model`**: the definition's `model` is used in either display mode when your spawn prompt doesn't name one.
  - **`disallowedTools`**: for an in-process teammate, Claude Code removes the tools in the definition's
    `disallowedTools` from the teammate's set. `SendMessage` and the Task tools it adds stay available even when the
    list names them.
  - **`effort`**: for an in-process teammate, Claude Code applies the definition's `effort` under the frontmatter
    effort rules.
  - **`autoCompactWindow`**: for an in-process teammate, Claude Code applies the definition's `autoCompactWindow`
    under that field's rules. A split-pane teammate ignores the field.
  - **Body**: for an in-process teammate, Claude Code appends the definition's body to its default system prompt as
    additional instructions. For a split-pane teammate, it uses the body in place of its default system prompt.
  - **`mcpServers`**: for a split-pane teammate, Claude Code applies the definition's `mcpServers` under the rules
    for that field, which cover a session started with `--agent` as well. An in-process teammate ignores the field
    and loads MCP servers from your project and user settings.
- When Claude messages an in-process teammate that is no longer running, Claude Code brings it back in the same
  session. The teammate gets any conversation saved for it, with the message as its next prompt.
  [agent-teams › Use subagent definitions for teammates](https://code.claude.com/docs/en/agent-teams#use-subagent-definitions-for-teammates)
- Exiting and resuming a session leaves in-process teammates stopped. If the lead can't reach one afterward, tell it to
  spawn a new one.
  [agent-teams › Limitations](https://code.claude.com/docs/en/agent-teams#limitations)
- For a teammate it brings back, Claude Code re-applies a definition that came from a project's `.claude/agents/`
  directory or an `--add-dir` directory only if you've trusted the folder the agent file is in. Trusting a parent
  folder doesn't count. Until then, the teammate comes back with none of the definition's tools or instructions,
  keeping only the tools Claude Code adds to every in-process teammate.
  [agent-teams › Use subagent definitions for teammates](https://code.claude.com/docs/en/agent-teams#use-subagent-definitions-for-teammates)

## Resumed sessions

- By default, Claude Code builds the system prompt once, on a conversation's first request, and records it in the
  session. Until the conversation is compacted, every later request uses that recorded prompt, including after
  `--resume` or `--continue`; different system prompt flag text, or none, on a later launch takes effect once the
  conversation is compacted or when you start a new conversation. Outside cloud sessions, in bare mode (`--bare` or
  `CLAUDE_CODE_SIMPLE=1`), recording stays off unless you pass `--system-prompt-snapshot on`. To rebuild the prompt on
  every request instead, pass `--system-prompt-snapshot off`.
  [cli-reference › System prompt flags in resumed conversations](https://code.claude.com/docs/en/cli-reference#system-prompt-flags-in-resumed-conversations)

## Not stated by the documentation

- Whether a resumed `--agent` session builds a new system prompt when you pass a different `--agent`; the documentation
  states the recorded-prompt rule for system prompt flag text.
  [cli-reference › System prompt flags in resumed conversations](https://code.claude.com/docs/en/cli-reference#system-prompt-flags-in-resumed-conversations)
- Whether a resumed `--agent` session keeps the agent definition's model; the documentation states which model a resumed
  session uses, without naming agents.
  [sessions › What a resumed session restores](https://code.claude.com/docs/en/sessions#what-a-resumed-session-restores)
