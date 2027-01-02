# Models

Choosing a subagent's model, effort and prompt cache lifetime.

## Contents

- Choosing the model
- Running every subagent on one model
- Effort
- Thinking and the advisor
- Model switches
- Prompt cache lifetime

## Choosing the model

- A subagent you define runs by default on the same model as the conversation that starts it. [`model`](https://code.claude.com/docs/en/sub-agents#supported-frontmatter-fields) in its definition takes a model alias (`sonnet`, `opus`, `haiku` or `fable`), a full model ID that the `--model` flag accepts, such as `claude-opus-5-5` or `claude-sonnet-5`, or `inherit` for the main conversation's model, or the spawning subagent's model for a nested subagent. [sub-agents › Choose a model](https://code.claude.com/docs/en/sub-agents#choose-a-model)
- When more than one source sets a model, Claude Code uses the first in this order. [sub-agents › Choose a model](https://code.claude.com/docs/en/sub-agents#choose-a-model)
  1. The per-invocation `model` parameter, which Claude can pass when it starts the subagent. On an Agent tool call,
     the parameter takes a model alias, not a full model ID or `inherit`.
  2. The `model` field in the subagent's definition, including `inherit`
  3. The [`CLAUDE_CODE_SUBAGENT_MODEL`](https://code.claude.com/docs/en/model-config#environment-variables) environment variable
  4. The main conversation's model, or the spawning subagent's model for a nested subagent
- If Claude passed an alias, the subagent keeps that alias when it resumes or receives a follow-up message. [sub-agents › Choose a model](https://code.claude.com/docs/en/sub-agents#choose-a-model)
- If an installed [mod](https://code.claude.com/docs/en/plugins/mods/overview) sets a model in its [`agent.spawn`](https://code.claude.com/docs/en/plugins/mods/reference#subagents) hook, Claude Code uses that model in place of the per-invocation parameter. [sub-agents › Choose a model](https://code.claude.com/docs/en/sub-agents#choose-a-model)
- `CLAUDE_CODE_SUBAGENT_MODEL` is the default for a subagent, [teammate](https://code.claude.com/docs/en/agent-teams#specify-teammates-and-models) or [workflow](https://code.claude.com/docs/en/workflows) agent that isn't assigned a model another way. It accepts an alias such as `haiku` or a full model name, and setting it to `inherit` is the same as leaving it unset. [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Setting `CLAUDE_CODE_SUBAGENT_MODEL` by itself doesn't change the model the built-in Explore and Plan subagents run on. [sub-agents › Choose a model](https://code.claude.com/docs/en/sub-agents#choose-a-model)
- A nested subagent you define runs by default on the model of its parent, the subagent that spawned it; to run it on another model, set its `model` field to that model. A subagent with `model: inherit` or no `model` field, the built-in Explore, Plan and general-purpose subagents and a fork all default to the parent's model in this way. [sub-agents › Which model a nested subagent runs on](https://code.claude.com/docs/en/sub-agents#which-model-a-nested-subagent-runs-on)
- A subagent with a model alias runs by default on the [version the alias points to](https://code.claude.com/docs/en/model-config#model-aliases). With a family alias such as `opus` in the `model` field or the per-invocation parameter, it runs on its parent conversation's model in two cases. [sub-agents › Which version a model alias selects](https://code.claude.com/docs/en/sub-agents#which-version-a-model-alias-selects)
  - **Same family**: for example, if your main conversation runs on `claude-opus-4-7`, a subagent with `model: opus`
    runs on that version too. To run another version, set a full model ID in the `model` field.
  - **Unknown family**: Claude Code can't tell the parent model's family, such as with an Amazon Bedrock ARN it [can't look up](https://code.claude.com/docs/en/amazon-bedrock#iam-configuration). This case applies only to the `opus` alias on [a provider other than the Anthropic API](https://code.claude.com/docs/en/third-party-integrations). To choose the Opus version, set [`ANTHROPIC_DEFAULT_OPUS_MODEL`](https://code.claude.com/docs/en/model-config#environment-variables).
- If an [`availableModels`](https://code.claude.com/docs/en/model-config#restrict-model-selection) allowlist in your settings blocks the model set for a subagent other than `web-fetch`, the subagent runs on the first of these that applies. [sub-agents › When an allowlist blocks a subagent model](https://code.claude.com/docs/en/sub-agents#when-an-allowlist-blocks-a-subagent-model)
  1. For a blocked family alias, the newest permitted version in that family, on [providers that support this substitution](https://code.claude.com/docs/en/model-config#restrict-model-selection)
  2. The model in `CLAUDE_CODE_SUBAGENT_MODEL`, if you set it, under these same rules
  3. The main conversation's model, or the spawning subagent's model for a nested subagent
- For a top-level subagent in an interactive session, a warning names the requested model and its replacement. To run a particular model, change the blocked value to one the allowlist permits. [sub-agents › When an allowlist blocks a subagent model](https://code.claude.com/docs/en/sub-agents#when-an-allowlist-blocks-a-subagent-model)
- If a restricted-model notice starts with a subagent name, only that subagent runs on the replacement model, and your session keeps its model. If the restricted model was set in the subagent's `model` frontmatter, remove or update that value so the notice doesn't recur. [errors › Model is restricted by your organization's settings](https://code.claude.com/docs/en/errors#model-is-restricted-by-your-organizations-settings)
- The built-in `web-fetch` subagent runs by default on the model that the `haiku` alias points to. If it can't use that model, such as when your `availableModels` allowlist leaves it out, it runs on the same model as the conversation that started it. To choose the model yourself, run every subagent on one model. [tools-reference › Which model the web-fetch subagent runs on](https://code.claude.com/docs/en/tools-reference#which-model-the-web-fetch-subagent-runs-on)
- To check which model a subagent is running on, run [`/tasks`](https://code.claude.com/docs/en/commands). Claude Code names the model on the subagent's row, and adds the [effort level](https://code.claude.com/docs/en/model-config#adjust-effort-level) set for that subagent, if any. [sub-agents › Check a subagent's model](https://code.claude.com/docs/en/sub-agents#check-a-subagent’s-model)
- When a subagent makes a git commit, the default `Co-Authored-By` trailer names the subagent's model. [settings-reference › `attribution.commit`](https://code.claude.com/docs/en/settings-reference#attribution-commit)

## Running every subagent on one model

- To apply one model to every subagent, [teammate](https://code.claude.com/docs/en/agent-teams#specify-teammates-and-models) and [workflow agent](https://code.claude.com/docs/en/workflows), set `CLAUDE_CODE_SUBAGENT_MODEL` to that model and `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` to `1`. [sub-agents › Run every subagent on one model](https://code.claude.com/docs/en/sub-agents#run-every-subagent-on-one-model)
- If you set only `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`, subagents run on the main conversation's model, except that the built-in Explore subagent runs on the [model listed for it under Built-in subagents](https://code.claude.com/docs/en/sub-agents#built-in-subagents). [sub-agents › Run every subagent on one model](https://code.claude.com/docs/en/sub-agents#run-every-subagent-on-one-model)
- While `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` is [on](https://code.claude.com/docs/en/env-vars), Claude Code ignores the `model` field in subagent definitions, and Claude can't pass a model when it starts a subagent. A [fork](https://code.claude.com/docs/en/sub-agents#fork-the-current-conversation) still runs on its parent conversation's model. [sub-agents › Run every subagent on one model](https://code.claude.com/docs/en/sub-agents#run-every-subagent-on-one-model)
- To run every subagent on Haiku, set both variables in the `env` block of a [settings file](https://code.claude.com/docs/en/settings). [sub-agents › Run every subagent on one model](https://code.claude.com/docs/en/sub-agents#run-every-subagent-on-one-model)

  ```json
  {
    "env": {
      "CLAUDE_CODE_SUBAGENT_MODEL": "haiku",
      "CLAUDE_CODE_SUBAGENT_MODEL_FORCE": "1"
    }
  }
  ```

## Effort

- To run a subagent at its own [effort level](https://code.claude.com/docs/en/model-config#adjust-effort-level), set the `effort` field in its definition. [sub-agents › Choose an effort level](https://code.claude.com/docs/en/sub-agents#choose-an-effort-level)
- When you ask Claude to run a non-fork subagent at a specific effort level, it can also pass an `effort` parameter for that invocation. The parameter overrides the `effort` field and stays in effect when the subagent is resumed. The [`CLAUDE_CODE_EFFORT_LEVEL`](https://code.claude.com/docs/en/env-vars#variables) environment variable takes precedence over both. [sub-agents › Choose an effort level](https://code.claude.com/docs/en/sub-agents#choose-an-effort-level)
- A subagent with no `effort` field or parameter, other than a fork, forked skill or [teammate](https://code.claude.com/docs/en/sub-agents#subagent-names), runs at the first of these that applies to it. [sub-agents › When a subagent has no `effort` field or parameter](https://code.claude.com/docs/en/sub-agents#when-a-subagent-has-no-effort-field-or-parameter)
  1. The level in `CLAUDE_CODE_EFFORT_LEVEL`, if you set it
  2. The `effort` set for the [subagent that spawned it](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents), or a level set only for the current turn, such as a [skill's `effort`](https://code.claude.com/docs/en/skills#frontmatter-reference)
  3. The level in [`CLAUDE_CODE_SUBAGENT_EFFORT`](https://code.claude.com/docs/en/env-vars#variables), if you set it
- With none of these, a subagent on the main conversation's model runs at the level you pick in the session, such as with `/effort`, or set with `--effort`. On another model, that level doesn't apply; to choose its level, set the `effort` field. [sub-agents › When a subagent has no `effort` field or parameter](https://code.claude.com/docs/en/sub-agents#when-a-subagent-has-no-effort-field-or-parameter)
- `CLAUDE_CODE_SUBAGENT_EFFORT` is the default effort level for subagents and workflow agents: `low`, `medium`, `high`, `xhigh` or `max`. It doesn't apply to forks, forked skills or teammates. [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- The `maxEffortLevel` setting caps the effort level, including one from a subagent's `effort` frontmatter. Claude Code applies the cap on the client, so some requests can run above it; apart from those, a request for a higher level runs at the cap on every provider. When your organization also sets an effort limit for a model, the lower of the two caps applies. [settings-reference › `maxEffortLevel`](https://code.claude.com/docs/en/settings-reference#maxeffortlevel)

## Thinking and the advisor

- Subagents inherit the main conversation's [extended thinking](https://code.claude.com/docs/en/model-config#extended-thinking) configuration. There is no per-subagent thinking setting. [sub-agents › Extended thinking in subagents](https://code.claude.com/docs/en/sub-agents#extended-thinking-in-subagents)
- Setting `CLAUDE_CODE_DISABLE_THINKING` to `1` omits the `thinking` parameter from the API requests for subagent turns, as for the main conversation's turns. On models that think by default, the model may still think. [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- The advisor is deprecated and turns off on 5 January 2027 UTC for Claude subscriptions and Anthropic Console
  accounts, and on 20 January 2027 UTC for Enterprise organizations billed through AWS Marketplace, Claude Platform on
  AWS and Claude Models on Google Cloud (Anthropic managed). To keep using it after that, set
  `CLAUDE_CODE_ENABLE_DEPRECATED_ADVISOR` to `1` and restart Claude Code.
  [advisor › Escalate hard decisions with the advisor tool](https://code.claude.com/docs/en/advisor)
- Subagents inherit the configured advisor and apply the same pairing check against their own model: an advisor must rank at or above the model it advises. [advisor › Choose an advisor model](https://code.claude.com/docs/en/advisor#choose-an-advisor-model)
- For an advisor that ranks below the main model, Claude Code doesn't attach it to the main model's requests, but subagents whose own model satisfies the pairing may still use the advisor. [advisor › Choose an advisor model](https://code.claude.com/docs/en/advisor#choose-an-advisor-model)

## Model switches

- When you turn fast mode off with `/fast` while Claude is working, running subagents use standard speed from their next
  request to the model.
  [fast-mode › Toggle fast mode while Claude is working](https://code.claude.com/docs/en/fast-mode#toggle-fast-mode-while-claude-is-working)
- If you switch models with `/model`, the switch also reaches [subagents that inherit the main conversation's model](https://code.claude.com/docs/en/sub-agents#choose-a-model), because Claude Code resolves their model from the one your session is using when Claude starts them. To keep a custom subagent on a smaller model, set `model` in its definition. [model-config › Setting your model](https://code.claude.com/docs/en/model-config#setting-your-model)
- In a built-in or custom subagent that Claude starts with the [Agent tool](https://code.claude.com/docs/en/tools-reference#agent-tool-behavior), Claude Code doesn't pause to ask at a flagged request. If a fallback model is available, the request re-runs on it or the subagent fails, according to your **Switch models when a message is flagged** choice in `/config`. [model-config › Subagents switch or fail without asking](https://code.claude.com/docs/en/model-config#subagents-switch-or-fail-without-asking)
  - **Switch automatically**, or no choice yet: the request re-runs on the fallback model, and your session's model
    is unchanged.
  - **Ask each time**, or `switchModelsOnFlag` set to `false`: the subagent fails with [`Agent terminated early due to an API error`](https://code.claude.com/docs/en/errors#agent-terminated-early-due-to-an-api-error) and the refusal message. Claude receives that error and decides what to do about the unfinished task. To let subagents switch models, choose **Switch automatically**; your main conversation then switches without asking too. [model-config › Subagents switch or fail without asking](https://code.claude.com/docs/en/model-config#subagents-switch-or-fail-without-asking), [model-config › Ask before switching](https://code.claude.com/docs/en/model-config#ask-before-switching)
  - When no fallback model is available, the subagent fails the same way with either choice.

## Prompt cache lifetime

- Claude Code decides the cache TTL per request, and every request falls in one of two fixed buckets. Subagents are in **Everything else**: the requests Claude Code makes outside the main conversation, such as subagents, workflows, in-process teammates, forks, compaction and session titles. [prompt-caching › Which TTL each request gets](https://code.claude.com/docs/en/prompt-caching#which-ttl-each-request-gets)
- This table gives the default TTL for the Everything else bucket under both kinds of billing. [prompt-caching › Which TTL each request gets](https://code.claude.com/docs/en/prompt-caching#which-ttl-each-request-gets)

  | Request bucket | Claude subscription, within plan usage | Usage credits past your plan's limit, API key, or cloud provider |
  | - | - | - |
  | Everything else | Five minutes, except the server-controlled helper requests, which get one hour | Five minutes |

- Subagents start their own conversation with their own system prompt and tool set. Their first request doesn't read the parent's cache, because the two prefixes differ, and they warm a cache of their own across their turns. The parent's cache is unaffected. [prompt-caching › Subagents and the cache](https://code.claude.com/docs/en/prompt-caching#subagents-and-the-cache)
- A fork inherits the parent's system prompt, tools and conversation history exactly, so its first request reads the parent's cache. [prompt-caching › Subagents and the cache](https://code.claude.com/docs/en/prompt-caching#subagents-and-the-cache)
- When Claude resumes a subagent, the resumed run's first request can read the cache the original run warmed. [prompt-caching › Subagents and the cache](https://code.claude.com/docs/en/prompt-caching#subagents-and-the-cache)
- The `subagentPromptCacheTtl` setting or the `CLAUDE_CODE_SUBAGENT_PROMPT_CACHE_TTL` environment variable sets the TTL for that bucket. Each control takes `5m` or `1h`, and Claude Code ignores any other value. [prompt-caching › Choose the TTL yourself](https://code.claude.com/docs/en/prompt-caching#choose-the-ttl-yourself)
- For `subagentPromptCacheTtl`, the first value holds the cache for five minutes and the second for an hour; the one-hour lifetime keeps the cache warm across longer breaks, and the API [bills each cache write at a higher rate](https://platform.claude.com/docs/en/build-with-claude/prompt-caching#pricing) than at the five-minute lifetime. It accepts any settings file scope and is unset by default, so each request gets its default lifetime. [settings-reference › `subagentPromptCacheTtl`](https://code.claude.com/docs/en/settings-reference#subagentpromptcachettl)
- The `subagentPromptCacheTtl` key covers the requests [`promptCacheTtl`](https://code.claude.com/docs/en/settings-reference#promptcachettl) doesn't, so set both to choose a lifetime for every request Claude Code makes. [settings-reference › `subagentPromptCacheTtl`](https://code.claude.com/docs/en/settings-reference#subagentpromptcachettl)
- When more than one control applies, Claude Code takes the first match in this order. [prompt-caching › Choose the TTL yourself](https://code.claude.com/docs/en/prompt-caching#choose-the-ttl-yourself)
  1. `FORCE_PROMPT_CACHING_5M=1`, which forces five minutes for both buckets
  2. The bucket's environment variable
  3. The bucket's setting
  4. For a subagent's requests, the `cacheTtl` value in the subagent's [`experimental` frontmatter field](https://code.claude.com/docs/en/sub-agents#supported-frontmatter-fields). Claude Code ignores a `1h` there while your Claude subscription is using usage credits
  5. `ENABLE_PROMPT_CACHING_1H=1`, which requests one hour for both buckets
  6. The [default for the request's bucket](https://code.claude.com/docs/en/prompt-caching#which-ttl-each-request-gets)
