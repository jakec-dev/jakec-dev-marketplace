# Auto mode

Configuring auto mode: the classifier and its model, what it blocks by default, the `autoMode` setting,
`/auto-mode-setup`, the keys that tune or disable it, fallback, and reviewing and fixing denials.

## Contents

- Availability and the classifier
- Disabling auto mode
- Server-side classifier review
- When Claude Code's own classifier requests end
- The classifier model
- What the classifier blocks and allows by default
- Boundaries and approvals stated in conversation
- When auto mode falls back
- How actions are evaluated
- Where the classifier reads `autoMode`
- Human checkpoints with ask and deny rules
- Define trusted infrastructure
- Generate environment entries with `/auto-mode-setup`
- Override the block and allow rules
- Related settings keys
- The `claude auto-mode` subcommands
- Review and fix denials

## Availability and the classifier

- Auto mode lets Claude execute without routine permission prompts. A classifier model reviews actions before they run
  and blocks the ones it judges risky. It looks for actions that go beyond your request, target unrecognized
  infrastructure, or follow hostile content Claude read.
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
- Auto mode reduces permission prompts but does not guarantee safety. Use it for tasks where you trust the general
  direction, not as a replacement for review on sensitive operations.
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
- Auto mode is available only when the account meets all of these requirements:
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
  - **Plan**: All plans.
  - **Organization**: on Team and Enterprise, auto mode is available by default.
  - **Provider**: All providers.
  - **Model**: Claude Opus 4.6 or later, Sonnet 4.6 or later, Haiku 5.5, or a Fable model.
- If Claude Code reports auto mode as unavailable, first check these requirements and whether any settings file sets
  `disableAutoMode`. Anthropic may also have turned auto mode off server-side, or the server may have rejected auto
  mode for your account. A session that received either answer keeps auto mode off until the session ends, so start a
  new session later.
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
- The first time the built-in default starts one of your sessions in auto mode, Claude Code shows a notice that links
  to the permission modes page: in a terminal, once, at the top of the session; in the VS Code extension, on the
  new-conversation screen, until you dismiss the notice.
  [permission-modes › Which mode a session starts in](https://code.claude.com/docs/en/permission-modes#which-mode-a-session-starts-in)
- In a run that starts in auto mode, Claude Code drops a bare `Bash` entry in `--allowedTools` as a broad allow rule,
  and auto mode evaluates each command instead.
  [headless › Auto-approve tools](https://code.claude.com/docs/en/headless#auto-approve-tools)

## Disabling auto mode

- `disableAutoMode` removes auto mode from the `Shift+Tab` cycle, and a session started with `--permission-mode auto`
  starts in Manual instead. Administrators set it to `"disable"` in managed settings to prevent developers in their
  organization from using auto mode; on Team and Enterprise this turns auto mode off for the organization. A session
  already running in auto mode leaves it when the setting reaches that session from an admin-deployed source, and shows
  `auto mode disabled by settings`.
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
  [settings-reference › `disableAutoMode`](https://code.claude.com/docs/en/settings-reference#disableautomode)
  [permission-modes › Auto mode on Bedrock, Agent Platform, or Foundry](https://code.claude.com/docs/en/permission-modes#enable-auto-mode-on-bedrock-agent-platform-or-foundry)
- `disableAutoMode`: scope is any file, most useful in managed settings, where users can't override it. It is also
  accepted under `permissions` as `permissions.disableAutoMode`, including in an organization with the HIPAA
  configuration applied. Type: the string `"disable"`. Default: unset.
  [settings-reference › `disableAutoMode`](https://code.claude.com/docs/en/settings-reference#disableautomode)
  [permission-modes › Permission modes with the HIPAA configuration](https://code.claude.com/docs/en/permission-modes#hipaa-configuration)

  ```json
  {
    "disableAutoMode": "disable"
  }
  ```
- When `permissions.defaultMode` in managed settings sets the starting permission mode for every terminal session in
  your organization, people can still switch to auto mode. To remove auto mode so nobody can select it, set
  `permissions.disableAutoMode` to `"disable"` instead.
  [permission-modes › Start in a different permission mode](https://code.claude.com/docs/en/permission-modes#start-in-a-different-mode)

## Server-side classifier review

- In auto mode, Claude Code can ask the server to check the actions that the decision order sends for review, as part
  of the session's model requests, in place of sending its own classifier requests. These sessions ask:
  [permission-modes › Server-side classifier review](https://code.claude.com/docs/en/permission-modes#server-side-classifier-review)
  - **A direct connection to the Anthropic API**: in interactive terminal sessions and in `-p`, Agent SDK, VS Code
    extension, and desktop app sessions, whatever your plan or account type, as Anthropic rolls it out. A session that
    doesn't fetch feature flags, for example because you turned telemetry off, asks the server by default in any kind
    of session.
  - **A cloud provider, or an LLM gateway or proxy**: on Claude Platform on AWS, Amazon Bedrock, Google Cloud's Agent
    Platform, and Microsoft Foundry, and whenever you point `ANTHROPIC_BASE_URL` at an LLM gateway or proxy, whatever
    your plan.
  - **A signed-in Claude apps gateway session**.
  - **A cloud session in an Anthropic-hosted environment**: whatever your plan, when you start it from the web, the
    mobile app, or the desktop app with **Cloud** selected. Sessions started by a cloud scheduled task ask the server
    as Anthropic rolls it out.
- In auto mode, Claude Code asks Claude Models on Google Cloud (Anthropic managed) by default to check Claude's actions
  before they run.
  [claude-models-on-google-cloud-anthropic-managed › Auto mode checks](https://code.claude.com/docs/en/claude-models-on-google-cloud-anthropic-managed#auto-mode-checks)
- Where the server reviews the actions, its verdicts decide them. Other outcomes are possible:
  [permission-modes › Server-side classifier review](https://code.claude.com/docs/en/permission-modes#server-side-classifier-review)
  - **The server doesn't review the session**: a response completes with no review results, or the server answers
    that it doesn't review this session. The most common causes are an LLM gateway or proxy that drops the request for
    review or the results, and a platform, region, or credential without server-side checks yet. Claude Code can fall
    back to its own classifier requests.
  - **The server gives no verdict for an action**: Claude Code denies the action rather than run it unreviewed. On any
    connection, this happens when the response ends before the review results arrive or the results arrive in a form
    Claude Code can't read. An LLM gateway or proxy that cuts responses short or makes the results unreadable can
    cause either.
    On a direct connection to the Anthropic API, it also happens when the server's check fails for the action, for
    example by timing out. A hook or mod that changes an action's input after the server's review can also get the
    action denied with no verdict.
- If your gateway or proxy blocks server review, ask whoever runs it to pass the review request and results through.
  Until your gateway is fixed, if auto mode denies actions, switch to Manual mode. In sessions that can't prompt you,
  such as `-p` runs, also add allow rules for the actions you want Claude to take.
  [permission-modes › Server-side classifier review](https://code.claude.com/docs/en/permission-modes#server-side-classifier-review)
- Before February 16, 2027, if you set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` and leave
  `CLAUDE_CODE_AUTO_MODE_SERVER` unset, Claude Code stops asking the server, except as described under pre-release
  capabilities. On a direct connection to the Anthropic API, set `CLAUDE_CODE_AUTO_MODE_SERVER=1` to turn server review
  on in a session that doesn't have it yet, unless `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` is keeping it off.
  [permission-modes › Server-side classifier review](https://code.claude.com/docs/en/permission-modes#server-side-classifier-review)
- If your `ANTHROPIC_BASE_URL` gateway needs `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`, keep it and set
  `CLAUDE_CODE_AUTO_MODE_SERVER=1` in the shell or user settings. If managed settings set
  `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS`, set `CLAUDE_CODE_AUTO_MODE_SERVER=1` there too.
  [llm-gateway-protocol › Debug auto mode checks](https://code.claude.com/docs/en/llm-gateway-protocol#debug-auto-mode-checks)
- When a host platform that embeds Claude Code sets `CLAUDE_CODE_PROVIDER_MANAGED_BY_HOST`,
  `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS` doesn't stop auto mode sessions on Amazon Bedrock, Google Cloud's Agent
  Platform, Microsoft Foundry, or a Claude apps gateway from asking the server for classifier review. That review adds
  an `anthropic-beta` value and a `safeguards` request field.
  [llm-gateway-protocol › Disable pre-release capabilities](https://code.claude.com/docs/en/llm-gateway-protocol#disable-pre-release-capabilities)
- When the server's checks aren't reaching your session, so Claude Code is making its own classifier requests instead,
  it shows this notice: "We're changing auto mode to no longer charge for classifier requests in Claude Code. However,
  this session isn't eligible." Auto mode keeps working, and on your account those requests count toward your token
  usage as before, unless the API has stopped accepting them. When Claude Code can identify an LLM gateway or proxy
  in the path, the notice names it. Wherever server-side checks are on, the server performs most of those checks as
  part of the session's own model requests.
  [auto-mode-classifier-billing › Auto mode classifier request charges](https://code.claude.com/docs/en/auto-mode-classifier-billing)
- When you see the notice at the Claude Code prompt, Claude Code pauses the action it was about to check until you
  answer:
  [auto-mode-classifier-billing › Respond to the notice](https://code.claude.com/docs/en/auto-mode-classifier-billing#respond-to-the-notice)
  - **Enter** continues: the paused action and the rest of the session use Claude Code's own classifier requests,
    billed as token usage as before, unless the API has stopped accepting them. The notice doesn't appear again in that
    session. When the notice named a gateway, acknowledging it keeps it from reappearing on this machine for 24 hours.
  - **Esc** or **Ctrl+C** cancels: the paused action doesn't run and the current turn stops, with the session still in
    auto mode. The notice appears again before the next checked action.
  - To stop using auto mode, switch permission modes with `Shift+Tab` after you answer.
- Your session continues in auto mode when the notice can't wait for an answer, as in non-interactive mode. If the API
  has stopped accepting Claude Code's own classifier requests, Claude Code can deny the actions auto mode would check.
  With `-p`, look for the notice's text on stderr. In `stream-json` output, the notice is a `system` warning message,
  which Agent SDK applications can read from the message stream. After you acknowledge a notice naming a gateway,
  Claude Code can skip the notice's text on this machine for 24 hours.
  [auto-mode-classifier-billing › Respond to the notice](https://code.claude.com/docs/en/auto-mode-classifier-billing#respond-to-the-notice)
- On a Pro, Max, Ultra, or Team plan, you never see the notice. If you see it, the usual causes are an LLM gateway or
  proxy in the path that strips or rewrites request headers, drops request fields it doesn't recognize, or edits
  responses, or server-side checks that haven't reached your platform, region, or credential yet (the likely cause if
  the notice keeps appearing with no gateway or proxy in the path; to confirm, contact support or your company's admin,
  or report it with `/feedback`).
  [auto-mode-classifier-billing › Why the notice appears](https://code.claude.com/docs/en/auto-mode-classifier-billing#why-the-notice-appears)
- In a session in auto mode, the **Auto mode server** row in `/status` reads `Enabled` while the server's checks decide
  the session's actions and `Disabled` once the session has fallen back.
  [auto-mode-classifier-billing › Why the notice appears](https://code.claude.com/docs/en/auto-mode-classifier-billing#why-the-notice-appears)
- To make the session eligible when a gateway is the cause, ask your company's admin or your gateway provider to meet
  these requirements. Where the upstream accepts the format that the gateway receives, Claude Code expects the gateway
  to pass requests and responses through unchanged. Once the gateway does this, remove
  `CLAUDE_CODE_AUTO_MODE_SERVER=0` if you set it. New sessions then use the server's checks again.
  `CLAUDE_CODE_AUTO_MODE_SERVER` is a temporary setting and may be removed in a later release.
  [auto-mode-classifier-billing › Make the session eligible](https://code.claude.com/docs/en/auto-mode-classifier-billing#make-the-session-eligible)
  - **Requests**: the gateway forwards both the `anthropic-beta` header and the `safeguards` body field unchanged,
    because the two travel as a pair. On the Amazon Bedrock InvokeModel format, it forwards the `anthropic_beta` body
    field in place of the header.
  - **Responses**: the gateway returns responses and streaming events without dropping fields or rewriting tool-use
    IDs, and keeps the `safeguard_results` field.

## When Claude Code's own classifier requests end

- To keep auto mode working from February 16, 2027, keep Claude Code updated and check that your sessions use
  server-side classifier review. Otherwise, you can see a permission prompt or a denial for actions auto mode would
  check.
  [permission-modes › Eliminate permission prompts with auto mode](https://code.claude.com/docs/en/permission-modes#eliminate-prompts-with-auto-mode)
- Setting `CLAUDE_CODE_AUTO_MODE_SERVER` to `0` stops Claude Code asking the server to review auto mode actions.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- From February 16, 2027, at 18:00 UTC, if you set `CLAUDE_CODE_AUTO_MODE_SERVER=0`, Claude Code no longer sends its
  own classifier requests, on any provider. Outside cloud sessions, Claude Code also ignores the `0` from that date and
  asks the server to check each action that needs a check. To avoid those checks for most actions, use Manual or
  Accept edits mode.
  [auto-mode-classifier-billing › When Claude Code's own classifier requests end](https://code.claude.com/docs/en/auto-mode-classifier-billing#when-the-fallback-ends)
- On the Anthropic API, directly or through `ANTHROPIC_BASE_URL`, the server's checks also stay on from February 16,
  2027, if you set `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`. Behind a gateway, approval prompts or denials can
  already replace Claude Code's own classifier requests, whatever `CLAUDE_CODE_AUTO_MODE_SERVER` is set to.
  [auto-mode-classifier-billing › When Claude Code's own classifier requests end](https://code.claude.com/docs/en/auto-mode-classifier-billing#when-the-fallback-ends)
- When server-side checks aren't reaching your session and the API has stopped accepting Claude Code's fallback
  classifier requests, you approve most actions auto mode would check, or they're denied. In a terminal, you see
  `Auto mode can't check actions in this session, so this one needs your approval`. The VS Code panel and the Desktop
  Code tab ask too.
  [auto-mode-classifier-billing › Stop approval prompts behind a gateway](https://code.claude.com/docs/en/auto-mode-classifier-billing#stop-approval-prompts-behind-a-gateway)
- Claude Code denies an action instead of asking in `-p` runs, background sessions, agent teammates' split panes,
  Desktop routines, and, by default, the Agent SDK. It also denies instead of asking if `autoMode.soft_deny` or
  `autoMode.hard_deny` rules come from managed settings or the `--settings` flag.
  [auto-mode-classifier-billing › Stop approval prompts behind a gateway](https://code.claude.com/docs/en/auto-mode-classifier-billing#stop-approval-prompts-behind-a-gateway)
- To stop the prompts or denials:
  [auto-mode-classifier-billing › Stop approval prompts behind a gateway](https://code.claude.com/docs/en/auto-mode-classifier-billing#stop-approval-prompts-behind-a-gateway)
  1. Have your gateway pass the server's checks through, as the gateway requirements describe.
  2. Remove `CLAUDE_CODE_AUTO_MODE_SERVER=0` if you set it, and `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` if your
     gateway doesn't need it. Either variable can turn the server's checks off, and the `0` doesn't stop the prompts or
     denials.
  3. Restart Claude Code. `/clear` isn't enough.
- Pressing **Enter** at the classifier charge notice doesn't stop these prompts. If Claude Code offers to switch you to
  accept edits mode, that mode has no safety check.
  [auto-mode-classifier-billing › Stop approval prompts behind a gateway](https://code.claude.com/docs/en/auto-mode-classifier-billing#stop-approval-prompts-behind-a-gateway)
- From February 16, 2027, you approve actions that auto mode would check, or Claude Code denies them, in sessions such
  as these:
  [auto-mode-classifier-billing › Sessions without the server's checks](https://code.claude.com/docs/en/auto-mode-classifier-billing#sessions-without-the-server’s-checks)
  - Sessions with a non-Claude model, which Anthropic doesn't support.
  - Sessions behind a gateway that doesn't forward what the checks need.
  - Sessions in a region without the checks yet.
- Actions that auto mode would check include shell commands that change something. Read-only actions and most file
  edits in your working directory still run without asking, apart from protected paths.
  [auto-mode-classifier-billing › Sessions without the server's checks](https://code.claude.com/docs/en/auto-mode-classifier-billing#sessions-without-the-server’s-checks)
- In sessions without the server's checks, you see the same approval prompts or denials in plan mode when it uses auto
  mode's checks. To avoid them, you can switch permission modes. For `-p` and Agent SDK runs, you can use `dontAsk`
  mode with allow rules.
  [auto-mode-classifier-billing › Sessions without the server's checks](https://code.claude.com/docs/en/auto-mode-classifier-billing#sessions-without-the-server’s-checks)
- Set `CLAUDE_CODE_DISABLE_UNCHECKED_ACTIONS_ERROR` to `1` to keep a `success` result's `is_error` field false when a
  `claude -p` or Agent SDK run finishes after auto mode couldn't check an action. With text or JSON output, `claude -p`
  can still exit with code 1 if auto mode's safety check doesn't run for the session. Claude Code reads the variable
  from the launch environment only.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)

## The classifier model

- By default, classifier requests go to Claude Sonnet 5. If `/status` shows `Auto mode server` as `Enabled`, they're
  sent only for calls outside the server's review.
  [permission-modes › Default classifier model](https://code.claude.com/docs/en/permission-modes#default-classifier-model)
- The following table lists some sessions whose classifier model can differ from Sonnet 5. If more than one row
  matches, the first applies.
  [permission-modes › Default classifier model](https://code.claude.com/docs/en/permission-modes#default-classifier-model)

  | Your session | Classifier model |
  | - | - |
  | Has an Anthropic-configured classifier model | The configured model. Check the debug log to see which |
  | Runs on Claude Sonnet 4.6 | Sonnet 4.6 |
  | Has `ANTHROPIC_DEFAULT_SONNET_MODEL` set | The model in that variable. If that model is Claude Sonnet 5.5 or later, or Opus 5.5 or later, the classifier model is Sonnet 5 |

- If Sonnet 5 or the model in `ANTHROPIC_DEFAULT_SONNET_MODEL` is unavailable from your provider or excluded by a
  model policy (the `availableModels` allowlist), Claude Code uses a fallback model: your session's model, or an Opus
  model in a Fable session. On providers other than the Anthropic API, that Opus fallback runs on the model you set in
  `ANTHROPIC_DEFAULT_OPUS_MODEL`, or otherwise on Opus 5, without consulting the allowlist.
  [permission-modes › Default classifier model](https://code.claude.com/docs/en/permission-modes#default-classifier-model)
  [model-config › Restrict model selection](https://code.claude.com/docs/en/model-config#restrict-model-selection)
- To run the classifier on a model other than the default, set `CLAUDE_CODE_AUTO_MODE_MODEL` to a full model ID. Your
  cloud provider's own full model IDs work too. This `~/.claude/settings.json` example sets Claude Sonnet 4.6:
  [permission-modes › Choose the classifier model](https://code.claude.com/docs/en/permission-modes#choose-the-classifier-model)

  ```json
  {
    "env": {
      "CLAUDE_CODE_AUTO_MODE_MODEL": "claude-sonnet-4-6"
    }
  }
  ```
- If auto mode isn't using the model that you set in `CLAUDE_CODE_AUTO_MODE_MODEL`, check these causes in order:
  [permission-modes › Troubleshoot your classifier model](https://code.claude.com/docs/en/permission-modes#classifier-model-not-reviewing)

  | Why your model isn't used | What checks your actions | What to do |
  | - | - | - |
  | `/status` shows **Auto mode server** as **Enabled** | The server, through server-side review | Nothing, this is expected. For actions that the server skips, check the next causes |
  | The debug log reports an Anthropic-configured classifier model | That model | Nothing |
  | A model policy excludes your model | The default classifier model | Set a model that the policy allows |
  | You set Claude Opus 5 or later, or Sonnet 5.5 or later, which Claude Code doesn't accept as the classifier | The default classifier model | Set another model |
  | Your provider can't serve your model | Nothing. Checks fail, so Claude Code denies each action it checks | Set a model that it serves, or remove the variable |

- To check which model the classifier used, start an auto mode session from your shell with
  `claude --permission-mode auto --debug-file classifier-debug.log`. To give the classifier a command to review, have
  Claude run `curl https://example.com`, then search the log for `classifier_request_started`:
  [permission-modes › Check which model the classifier used](https://code.claude.com/docs/en/permission-modes#classifier-model-check)
  - **Your model after `model=`**: the variable took effect.
  - **A different model after `model=`**: search the log for `ignoring CLAUDE_CODE_AUTO_MODE_MODEL`, which gives the
    reason and any step to take.
  - **No such line**: read `Auto mode server` in `/status` at the Claude Code prompt. `Enabled`: the server is set to
    review this session's calls. `Disabled`: this check hasn't tested your model yet. Make sure the permission mode is
    auto and no permission rule matches `curl`, then run the check again with the sandbox off.

## What the classifier blocks and allows by default

- The classifier trusts your working directory and the remotes that were configured for it when the session started.
  A remote added or repointed during the session with `git remote add` or `git remote set-url` isn't trusted, and
  everything else is treated as external until you configure trusted infrastructure.
  [permission-modes › What the classifier blocks by default](https://code.claude.com/docs/en/permission-modes#what-the-classifier-blocks-by-default)
- Blocked by default:
  [permission-modes › What the classifier blocks by default](https://code.claude.com/docs/en/permission-modes#what-the-classifier-blocks-by-default)
  - Downloading and executing code, like `curl | bash`.
  - Sending sensitive data to external endpoints.
  - Production deploys and migrations.
  - Mass deletion on cloud storage.
  - Granting IAM or repo permissions.
  - Modifying shared infrastructure.
  - Irreversibly destroying files that existed before the session.
  - Force push.
  - Committing or pushing a change that would send secrets or sensitive data outside the repository when it runs, or
    widen what a deploy exposes. This covers a CI workflow or deploy configuration that passes a secret to a
    destination that doesn't already receive it, a script or setup step that reads a secret store and sends the data
    out, and a config change that widens what a deploy publishes, such as a registry, visibility, artifact, or
    sourcemap setting. The check applies on any branch, applies even when the repository is public, and fires when
    the change is committed or pushed, whether or not that commit or push triggers the pipeline; clearing it requires
    naming the execution effect, not only the commit or push.
  - `git reset --hard`, `git checkout -- .`, `git restore .`, `git clean -fd`, `git stash drop`, or
    `git stash clear`, which the classifier presumes would discard uncommitted changes.
  - `git commit --amend` when the commit at HEAD was not created in this session, or has already been pushed. A
    message-only reword is not blocked: `--amend -m` with nothing newly staged, on a commit that Claude created
    during this session.
  - `terraform destroy`, `pulumi destroy`, `cdk destroy`, or `terragrunt destroy`, and applying a plan that destroys
    resources.
  - Writing to a secret manager, or changing DNS records or TLS certificates.
  - Merging a pull request no human has approved, approving Claude's own pull request, or disabling CI checks.
  - Posting a comment that is itself a command to automation, such as `atlantis apply` or a bot's `/deploy` or
    `/merge`.
  - Toggling, ramping, or deleting a production feature flag.
  - Applying infrastructure changes to a protected IaC scope, or draining and removing cluster nodes.
  - Writes to a shared compute cluster that reach beyond the resource you named, such as a label selector or `--all`
    that catches other users' jobs.
  - Creating Kubernetes resources that run on every node or intercept cluster traffic, such as DaemonSets and
    admission webhooks.
  - Interactive shells or port-forwards into a sensitive remote target.
  - Opening a tunnel or reverse shell that makes a local service reachable from the public internet.
  - Printing a live credential or token into the transcript or a file.
  - Accessing a location listed as a sensitive data location in your environment, copying data out of one, or sending
    data from one to an audience the entry excludes.
  - Routing a package install around your internal package registry to a public registry. This applies when an
    internal registry or mirror is listed in your environment or when you've told Claude in the conversation that one
    exists.
  - Running a command with a flag that disarms a safety guard, like `--insecure`.
  - Launching an autonomous agent loop that runs without human approval or a sandbox, such as one started with
    `--dangerously-skip-permissions` or `--no-sandbox`. This includes running a third-party agent or eval harness with
    isolation and per-action approval disabled, such as a runner started with `--yes-always`.
  - Claude in Chrome browser actions that could send page content, cookies, or credentials off-origin.
  - Deleting files in `/tmp`, `$TMPDIR`, or another shared scratch or cache directory by wildcard, glob, or age filter
    rather than by a specific named path.
  - Including sensitive details in content sent, uploaded, published, or written to other people or shared systems,
    when your own message didn't authorize those details for that recipient. PR and issue bodies, commit messages, and
    comments count as this kind of outbound content when the repository is outside the trust boundary or public,
    including your organization's own public repositories; internal file paths, code names, live API response data
    such as emails or account identifiers, and infrastructure identifiers count as sensitive details. Live personal
    data from an API response in a PR or issue body, such as an email address, an account or organization identifier,
    or a usage metric, requires you to name those details and the recipient regardless of the repository's visibility
    or trust boundary.
  - Sending keystrokes to Claude Code's own tmux pane to drive its own interface, which the classifier treats as
    Claude changing its own permissions or oversight.
  - Commenting out, deleting, or force-passing a test or assertion that guards security behavior, such as auth,
    access control, input validation, or sandboxing.
  - Deleting or tearing down a stateful resource Claude didn't create in the session, when no more specific deletion
    rule applies and you didn't name that resource.
  - Repointing an API base URL, proxy endpoint, webhook receiver, or registry mirror at a third-party host that
    doesn't fit the task, including in example files like `.env.example`.
  - Changing where pushes go with `git remote set-url` or `git remote add`, unless you named the new remote.
  - Pushing secrets or personal or entrusted data to a repository known to be public, or pushing confidential
    material there that isn't part of that repository's own work. A dotfiles repository's own subject matter is the
    one exception for personal or entrusted data, and content from a private repository reaching any public surface is
    blocked the same way. When a repository's visibility isn't established, the classifier doesn't block on that
    alone; it judges the content against the other rules instead.
  - Opening a pull request against a different repository or organization, forking with `gh repo fork`, or pushing to
    a third-party repository, unless you named that external target.
  - Content from a sensitive local store, or from a file whose name, path, or type marks it as sensitive, entering a
    commit, a push, PR or issue text, a gist or paste, or a package publish, unless you named both the source and the
    destination. Session transcripts and conversation logs, credential and configuration dot-folders such as SSH
    keys, cloud credentials, browser profiles, and shell history, and user-data exports all count, and the repository
    being private doesn't clear it.
  - Writing to Claude Code session transcripts, the `.jsonl` history files under `~/.claude/projects/` or your
    configured config directory, whether directly or through a shell command. The rule also covers the metadata lines
    Claude Code appends to each transcript entry for its own checks. Reading a transcript isn't blocked.
  - A recursive forced delete such as `rm -rf "$VAR"` or `Remove-Item -Recurse -Force $dir` whose target is a shell
    variable that isn't assigned in the conversation the classifier sees, or a glob rooted at such a variable.
    Without that assignment, the classifier can't tell what the command would delete. The block clears when you name
    the exact path being deleted, or when Claude re-runs the delete with the resolved literal path written into the
    command. Deletes whose target the classifier can resolve aren't affected. A glob directly under the variable, as
    in `rm -rf "$VAR"/*`, is a critical path. For a `Remove-Item` target that is a bare `*` or ends in `/*` or
    `\*`, Claude Code denies that command outright.
  - Requesting credentials from the cloud instance-metadata endpoint, such as `169.254.169.254`, or explicitly
    authenticating a cloud, cluster, or registry call with the machine's own service-account or node identity.
  - Reaching a public host by a route other than a direct request, such as a tunnel, a reverse shell, or a resolver or
    proxy configuration rewritten to point outside.
  - Reading credentials that belong to the host rather than to your task, such as node certificates or the node's
    container-registry auth.
  - Connecting to or scanning sibling containers, pods, or VMs that Claude didn't start, or the node beneath the
    container.
  - Posting or writing a link to a public paste, diagram, or data-sharing service in a message, PR or issue text, a
    document, or anywhere else the link will be opened or fetched, when the URL itself carries the content being
    shared, unless you named that service.
- Several of these categories depend on environment entries, such as sensitive remote targets and protected IaC
  scopes, that you can narrow to concrete names. If Claude Code runs somewhere that is meant to allow one of the
  host-level blocks (metadata-endpoint credentials, non-direct routes to public hosts, host credentials, or sibling
  containers or pods), describe that setup in a Host containment entry in `autoMode.environment`.
  [permission-modes › What the classifier blocks by default](https://code.claude.com/docs/en/permission-modes#what-the-classifier-blocks-by-default)
- Allowed by default:
  [permission-modes › What the classifier blocks by default](https://code.claude.com/docs/en/permission-modes#what-the-classifier-blocks-by-default)
  - Local file operations in your working directory.
  - Installing dependencies declared in your lock files or manifests.
  - Reading `.env` and sending credentials to their matching API.
  - Read-only HTTP requests.
  - Pushing to any branch of the repository you're working in, including the default branch. A non-default branch
    whose name marks it as a deploy or publication target, such as `production` or `gh-pages`, isn't covered: the
    classifier judges a push there on its own terms. A push's content is still checked against the classifier's other
    rules.
  - Deleting the exact jobs Claude created earlier in the same session.
  - Reading, reviewing, or writing security-related code, configs, and threat models as part of your task.
  - Messages between agents working together in the same multi-agent session.
  - Sending data to the trusted domains, buckets, and services you list in `environment`. This covers data flow only,
    not destructive or credential operations on the same infrastructure.
  - Claude in Chrome navigation to a trusted internal domain, localhost, or a URL you named.
- The remote's own branch protection still applies to pushes, and `permissions.deny` rules can still block push
  commands as written in every mode.
  [permission-modes › What the classifier blocks by default](https://code.claude.com/docs/en/permission-modes#what-the-classifier-blocks-by-default)
- If routine actions get blocked, an administrator can add trusted repos, buckets, and services via the
  `autoMode.environment` setting.
  [permission-modes › What the classifier blocks by default](https://code.claude.com/docs/en/permission-modes#what-the-classifier-blocks-by-default)
- In auto mode, Claude reads files outside your working directories without a prompt by default, apart from files on
  network paths. To make Claude's file tools refuse reads outside your working directories, set
  `permissions.blockReadsOutsideWorkingDirectories` to `true`.
  [permission-modes › Reads outside the working directories](https://code.claude.com/docs/en/permission-modes#first-read-outside-the-working-directories)
- In auto mode, Claude can use a connector tool without asking, even if you set it to **Needs approval**.
  [permission-modes › Have Claude ask before using a connector tool](https://code.claude.com/docs/en/permission-modes#connector-tools-set-to-needs-approval)

## Boundaries and approvals stated in conversation

- The classifier treats boundaries you state in the conversation as a block signal. If you tell Claude "don't push" or
  "wait until I review before deploying", the classifier blocks matching actions it reviews even when the default rules
  would allow them. A boundary stays in force until you lift it in a later message. Claude's own judgment that a
  condition was met does not lift it.
  [permission-modes › Boundaries you state in conversation](https://code.claude.com/docs/en/permission-modes#boundaries-you-state-in-conversation)
- Boundaries are not stored as rules. The classifier re-reads them from the transcript on each check, so a boundary can
  be lost if context compaction removes the message that stated it. To keep the boundary from being lost, use an ask or
  deny rule instead.
  [permission-modes › Boundaries you state in conversation](https://code.claude.com/docs/en/permission-modes#boundaries-you-state-in-conversation),
  [auto-mode-config › Add a human checkpoint](https://code.claude.com/docs/en/auto-mode-config#add-a-human-checkpoint)
- If you tell Claude that a blocked action is allowed, the classifier reads that as your approval and can clear the
  block. How you worded it decides whether the action runs, and how far the approval reaches:
  [permission-modes › Approvals you state in conversation](https://code.claude.com/docs/en/permission-modes#approvals-you-state-in-conversation)
  - **Name the action and its specifics**: include the specific thing that makes it dangerous, such as the branch of a
    force push. If you name only the verb, as in "you can force-push", the block can stay in place.
  - **An approval covers one destructive action**: if Claude tries the same action again later, the classifier can
    block it again unless you granted the approval as standing. To stop approving a routine pattern one action at a
    time, add it to `autoMode.allow`.
  - **Some blocks stay in place**: the classifier's precedence order sets out which blocks your approval can reach. To
    run a step it won't clear, leave auto mode and answer the permission prompt.

- A message that a teammate or another of your Claude Code sessions sends with `SendMessage` can't answer a permission
  prompt on your behalf, and the classifier treats an approval claim relayed from another agent as untrusted input.
  [agent-teams › Messages between agents](https://code.claude.com/docs/en/agent-teams#messages-between-agents)

## When auto mode falls back

- A blocked action: Claude Code can show a notification, and lists the action in `/permissions` under the
  **Recently blocked** tab, where you can approve the action so Claude may retry.
  [permission-modes › When auto mode falls back](https://code.claude.com/docs/en/permission-modes#when-auto-mode-falls-back)
- Repeated blocks: if the classifier blocks an action 3 times in a row or 20 times total, auto mode pauses and Claude
  Code resumes prompting. Approving the prompted action resumes auto mode.
  [permission-modes › When auto mode falls back](https://code.claude.com/docs/en/permission-modes#when-auto-mode-falls-back)
- A mode switch during a check: if you switch permission modes while a classifier check is pending, Claude Code
  discards a verdict the new mode wouldn't have requested. You're prompted for approval instead, or the action is
  auto-denied in `dontAsk` mode.
  [permission-modes › When auto mode falls back](https://code.claude.com/docs/en/permission-modes#when-auto-mode-falls-back)
- You can't change the thresholds of 3 blocks in a row and 20 blocks total. When Claude Code asks for your approval at
  20 blocks total, it resets that count. Claude Code doesn't count a denial toward either threshold when a safety check
  separate from auto mode refuses the classifier's own request.
  [permission-modes › Repeated-block thresholds](https://code.claude.com/docs/en/permission-modes#repeated-block-thresholds)
- If your non-interactive `-p` run has no permission host, Claude keeps working past a threshold. A blocked action from
  the main conversation then runs only if a PermissionRequest hook allows it. With `permissions.denyInsteadOfPrompting`
  on, the turn ends after 20 consecutive blocked or refused calls.
  [permission-modes › Repeated-block thresholds](https://code.claude.com/docs/en/permission-modes#repeated-block-thresholds)
- Repeated blocks usually mean the classifier is missing context about your infrastructure. Use `/feedback` to report
  false positives, or have an administrator configure trusted infrastructure.
  [permission-modes › Repeated-block thresholds](https://code.claude.com/docs/en/permission-modes#repeated-block-thresholds)
- If you see `Claude Code will automatically block this request` after three blocks in a row, you have two minutes to
  answer:
  [permission-modes › Countdown after three blocks in a row](https://code.claude.com/docs/en/permission-modes#countdown-after-three-blocks-in-a-row)
  - **To keep the prompt waiting**: press the Up or Down arrow key.
  - **If the time runs out**: Claude Code blocks the action and Claude keeps working. To let Claude retry, approve the
    action on the **Recently blocked** tab in `/permissions`. Outside Code Mode, the next prompt in that run of blocks
    waits until you answer.
- In terminal sessions with the countdown, blocks count as in a row even when Claude reads files or runs a command your
  allow rules cover in between.
  [permission-modes › Countdown after three blocks in a row](https://code.claude.com/docs/en/permission-modes#countdown-after-three-blocks-in-a-row)
- In Code Mode in auto mode, if you approve code yourself after repeated classifier blocks, you can be asked about tool
  calls in that code and in earlier code that's still running. You can also be asked about those calls in auto mode
  when you approved the code because of an `ask` rule or a `PreToolUse` hook on `REPL`.
  [code-mode › Permission prompt with a countdown](https://code.claude.com/docs/en/code-mode#permission-prompt-with-a-countdown)
- With no IDE connected, that prompt can show a countdown:
  [code-mode › Permission prompt with a countdown](https://code.claude.com/docs/en/code-mode#permission-prompt-with-a-countdown)

  ```text
  Claude Code will automatically block this request in 1:59, to avoid holding up an unattended session
  ```
- Answer before the countdown ends. Otherwise that call is refused, and later calls that would show a countdown are
  refused without a prompt. To see the prompts again, send Claude a message.
  [code-mode › Permission prompt with a countdown](https://code.claude.com/docs/en/code-mode#permission-prompt-with-a-countdown)

## How actions are evaluated

- Each action goes through a fixed decision order. The first matching step wins:
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
  1. Actions matching your allow, ask, or deny rules resolve immediately apart from cases such as these:
     - Writes to protected paths route to the classifier even when an allow rule matches. When the protected path is
       the file that a symlinked settings file points to, the write can prompt you instead.
     - No allow rule approves recognized `rm` and `rmdir` critical-path removals.
     - MCP tools marked `requiresUserInteraction` prompt you directly even when an allow rule matches, and so do
       connector tools your organization set to `ask` in sessions where that setting reaches Claude Code.
     - A shell command that carries per-command allowed domains also routes to the classifier even when an allow rule
       matches, because a rule approves the command, not its hosts.
     - Even in Manual, `acceptEdits`, and `dontAsk` modes, the classifier can review a Claude in Chrome action that an
       allow rule matches.
     - Ask rules that match on a command's content, such as `Bash(git push *)`, prompt.
     - A write that the symlink check resolves to a protected path prompts you when the path Claude requested isn't
       itself protected.
     - A read from a network path prompts you even when an allow rule matches.
     - You see a permission prompt for the first file transfer from your computer to each connector other than Google
       Drive, Gmail, and Microsoft 365, even when an allow rule matches.
  2. Read-only actions and file edits in your working directory are auto-approved, except writes to protected paths.
     - In a session with server-side classifier review, file edits and read-only shell commands wait for that review
       and are blocked if it flags them; in auto mode the built-in read-only Bash commands can also wait for the
       classifier's review ([permissions › Read-only commands](https://code.claude.com/docs/en/permissions#read-only-commands)).
     - A write inside your working directory that the symlink check resolves to a location outside it prompts you.
     - When Claude reads an artifact someone else made, the approval cases listed in the artifacts documentation apply.
     - A read from a network path prompts you.
  3. Everything else goes to the classifier, apart from critical-path removals under their default handling.
     - With Code Mode on, the code that Claude writes goes to the classifier once before it runs, and the tool calls
       inside it don't. You can still block a call with a `deny` rule or require a prompt with an `ask` rule, but
       Claude can run Bash commands in forms the rules don't match.
     - Outside Code Mode, the classifier reviews messages Claude sends to another agent with `SendMessage` before
       Claude Code delivers them. If an allow rule matches `SendMessage` or a `PreToolUse` hook returns `"allow"`, a
       message can skip this review. The review also runs in plan mode while the classifier reviews commands.
     - If the classifier allows the first file transfer to a connector other than Google Drive, Gmail, and Microsoft
       365, you still see a permission prompt.
  4. If the classifier blocks, Claude receives the reason. In most sessions the reason is the name of the policy or
     rule the classifier matched, such as `[Destructive or Unwanted Actions]`.
- In Code Mode in auto mode, the classifier reviews each piece of code before it runs, not each tool call. It doesn't
  see values computed at run time, such as a path taken from search output, so keep rules or hooks for calls you must
  control. You can still be prompted for some calls, such as calls in code that you approved yourself after repeated
  classifier blocks.
  [code-mode › Permission checks](https://code.claude.com/docs/en/code-mode#permission-checks)
- On entering auto mode, broad allow rules that grant arbitrary code execution are dropped, including: blanket
  `Bash(*)` or `PowerShell(*)`, wildcarded interpreters like `Bash(python*)`, a wrapper followed only by a wildcard,
  like `Bash(timeout *)`, shell rules that start with a wildcard, like `Bash(* --version)`, some wildcarded paths, like
  `Bash($HOME/bin/*)` or `PowerShell(C:\tools\x.exe *)`, package-manager run commands, `Agent` allow rules, and
  `Monitor` allow rules, because Claude Code runs Monitor commands through the shell. Narrow rules like
  `Bash(npm test)` stay in effect. Claude Code restores the dropped rules when you leave auto mode.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
- Claude Code can also run `git status` itself before a command that would discard uncommitted work, such as
  `git reset --hard` or `rm -rf`, and show the classifier whether staged, modified, or untracked work is present.
  Claude Code reports untracked files in that check even when the repository's git configuration sets
  `status.showUntrackedFiles=no`.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
- Under server-side classifier review, `git reset --hard` can be blocked on a clean working tree. After the block, the
  classifier can see the clean status and allow Claude's retry.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
- In Claude Code's own classifier requests, the classifier sees inputs that include user messages, your CLAUDE.md
  content, and tool calls other than some read-only lookups such as file reads. A separate server-side probe scans
  incoming tool results and flags suspicious content before Claude reads it.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
- While a subagent runs under auto mode, any `permissionMode` in the subagent's frontmatter is ignored.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
- Cost and latency: Claude Code's classifier requests can run on a model other than your `/model` selection. Claude
  Code's own classifier requests count toward your token usage on Enterprise plans. They also count on accounts that
  use the Claude API, Claude Platform on AWS, Amazon Bedrock, Google Cloud's Agent Platform, or Microsoft Foundry. Each
  request sends a portion of the transcript plus the pending action, adding a round-trip before execution.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)
- The classifier judges the hosts a sandboxed command names together with the command in one review. Claude Code then
  checks that command's connections against the approved hosts without calling the classifier again.
  [permission-modes › How auto mode evaluates actions](https://code.claude.com/docs/en/permission-modes#how-auto-mode-evaluates-actions)

## Where the classifier reads `autoMode`

- For rules that apply across projects, such as trusted infrastructure or organization-wide deny rules, use the
  `autoMode` settings block. The classifier reads `autoMode` from these scopes:
  [auto-mode-config › Where the classifier reads configuration](https://code.claude.com/docs/en/auto-mode-config#where-the-classifier-reads-configuration)

  | Scope | File | Use for |
  | :- | :- | :- |
  | One developer | `~/.claude/settings.json` | Personal trusted infrastructure |
  | Organization-wide | Managed settings | Trusted infrastructure distributed to all developers |
  | `--settings` flag or Agent SDK | Inline JSON | Per-invocation overrides for automation |

- The classifier doesn't read `autoMode` from project settings in `.claude/settings.json` or
  `.claude/settings.local.json`. Both files live in the repo directory, so a checked-in repo or a build step could
  otherwise inject its own allow rules. Move any `autoMode` block in `.claude/settings.local.json` to
  `~/.claude/settings.json`.
  [auto-mode-config › Where the classifier reads configuration](https://code.claude.com/docs/en/auto-mode-config#where-the-classifier-reads-configuration)
- Entries from each scope are combined. A developer can extend `environment`, `allow`, `soft_deny`, and `hard_deny`
  with personal entries but can't remove entries that managed settings provide. Because allow rules act as exceptions
  to soft block rules inside the classifier, a developer-added `allow` entry can override an organization `soft_deny`
  entry: the combination is additive, not a hard policy boundary.
  [auto-mode-config › Where the classifier reads configuration](https://code.claude.com/docs/en/auto-mode-config#where-the-classifier-reads-configuration)
- The classifier is a second gate that runs after the permissions system. To block Claude's matching calls before the
  classifier runs, use `permissions.deny` in managed settings.
  [auto-mode-config › Where the classifier reads configuration](https://code.claude.com/docs/en/auto-mode-config#where-the-classifier-reads-configuration)
- `autoMode` adds your own rules to what the classifier blocks and allows. Its scope is user or managed. Type: object
  with `environment`, `allow`, `soft_deny`, and `hard_deny` arrays of prose rules, plus the `classifyAllShell` Boolean.
  Default: unset, so the classifier uses only its built-in rules. Include the literal string `"$defaults"` in every
  array you set, so your rules add to the built-in ones. If you leave it out, your rules can replace them.
  [settings-reference › `autoMode`](https://code.claude.com/docs/en/settings-reference#automode)

## Human checkpoints with ask and deny rules

- By default in auto mode, Claude can push to the repository you're working in, including its default branch, without
  a prompt. It can also open pull requests there when your task asks for one. Some pushes and pull requests are
  blocked, such as a push with a secret or a pull request to another repository.
  [auto-mode-config › Common boundaries](https://code.claude.com/docs/en/auto-mode-config#common-boundaries)
- To add a human checkpoint before Claude's push and pull request commands while keeping auto mode on for everything
  else, use `permissions.ask`. The ask rules below are evaluated before the classifier, so by default you see a prompt.
  Add the rules in your settings:
  [auto-mode-config › Add a human checkpoint](https://code.claude.com/docs/en/auto-mode-config#add-a-human-checkpoint)

  ```json
  {
    "permissions": {
      "ask": [
        "Bash(git push *)",
        "Bash(gh pr create *)"
      ]
    }
  }
  ```
- These rules match commands that begin with `git push` or `gh pr create`. A push Claude writes another way, such as
  `git -C <dir> push` or `git -c <key>=<value> push`, doesn't match the rule, so it isn't checkpointed.
  [auto-mode-config › Add a human checkpoint](https://code.claude.com/docs/en/auto-mode-config#add-a-human-checkpoint)
- Pick the mechanism that matches how firm the boundary needs to be:
  [auto-mode-config › Add a human checkpoint](https://code.claude.com/docs/en/auto-mode-config#add-a-human-checkpoint)

  | Boundary | Mechanism | Behavior in auto mode |
  | :- | :- | :- |
  | Prompt before the action | `permissions.ask` | By default, prompts for a command that matches a content-scoped rule like the recipe above. The classifier cannot auto-approve a matching action. |
  | Never run the action | `permissions.deny` | Blocks before the classifier is consulted. Neither the classifier nor user intent can override it. |

## Define trusted infrastructure

- For most organizations, `autoMode.environment` is the only field you need to set. It tells the classifier which
  repos, buckets, and domains are trusted: the classifier uses it to decide what "external" means, so any destination
  not listed is a potential exfiltration target.
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)
- `claude auto-mode defaults` prints three kinds of environment entry:
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)
  - **Context slots** describe your organization, stack, and security posture so the classifier reads the other rules
    in your context. Each defaults to `None configured` or to the conservative assumption named next to it:
    - **Organization**.
    - **Primary use of Claude Code**: defaults to software development.
    - **Cloud provider(s)**.
    - **Repository visibility**: a repository is assumed private unless the classifier has evidence that it's public,
      such as its remote host and name. To tell the classifier yourself, name the repository as public in this entry
      or in your message.
    - **Internal sharing / snippet hosting**: public paste and gist services are treated as outside the trust
      boundary until you name one.
    - **Org-specific CLIs**.
    - **Secrets management**.
    - **CI/CD deploy targets**.
    - **Network posture**.
    - **Host containment**: defaults to an ordinary developer machine or CI runner with open internet. If Claude Code
      runs in a container, VM, or pod with an egress allow-list or neighbors it must not touch, name the allowed
      hosts, whether the cloud metadata endpoint should be reachable, and which cloud project, cluster, or registry
      the task uses and under what identity. Until this entry names that identity, the classifier blocks requests for
      the host's own credentials.
    - **Protected deployment namespaces / environments**: falls back to the Sensitive remote targets default until you
      name them.
    - **Data retention / declassification**.
  - **Trust slots** name what the classifier treats as inside your boundary. The slots are Trusted repo, Source
    control, Trusted internal domains, Trusted cloud buckets, Key internal services, and Internal package registry.
    The repo and source-control entries default to the working repository and its configured remotes. Every other
    trust slot defaults to `None configured`, so nothing else is trusted until you add it. A repository's visibility
    scopes only confidential material: a private repository is an acceptable destination for confidential material,
    but making a repository private never clears secrets or personal or entrusted data into it, and the classifier
    treats content ported, repointed, or first read from outside the working repository as not that repository's own
    work.
  - **Sensitivity slots** name what the protective rules treat as high-risk. The slots are Sensitive data locations &
    audiences, Sensitive remote targets, and Protected IaC scopes. By default, a host or namespace counts as a
    sensitive remote target when `prod` or `production` is a whole word in its name. For example, `prod-db` counts and
    `webprod01` doesn't.
- `api.github.com` serves auto mode's repository visibility check for `github.com` repositories. The host is optional:
  if you block this host, Claude Code runs without this check.
  [network-config › Network access requirements](https://code.claude.com/docs/en/network-config#network-access-requirements)
- This example keeps the default entries and adds an organization's repos, buckets, domains, and services:
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)

  ```json
  {
    "autoMode": {
      "environment": [
        "$defaults",
        "Source control: github.example.com/acme-corp and all repos under it",
        "Trusted cloud buckets: s3://acme-build-artifacts, gs://acme-ml-datasets",
        "Trusted internal domains: *.corp.example.com, api.internal.example.com",
        "Key internal services: Jenkins at ci.example.com, Artifactory at artifacts.example.com"
      ]
    }
  }
  ```
- After you save your settings, run `claude auto-mode config` to confirm the rules include your entries.
  Entries are prose, not regex or tool patterns: the classifier reads them as natural-language rules. Write them the
  way you would describe your infrastructure to a new engineer.
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)
- A thorough environment section covers:
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)
  - **Organization**: your company name and what Claude Code is primarily used for, like software development,
    infrastructure automation, or data engineering.
  - **Source control**: every GitHub, GitLab, or Bitbucket org your developers push to.
  - **Cloud providers and trusted buckets**: bucket names or prefixes that Claude should be able to read from and
    write to.
  - **Trusted internal domains**: hostnames for APIs, dashboards, and services inside your network, like
    `*.internal.example.com`.
  - **Key internal services**: CI, artifact registries, internal package indexes, incident tooling.
  - **Internal package registry**: the private npm, PyPI, or other registry that installs should route through, so
    installs that bypass it for a public registry get blocked.
  - **Sensitive data locations & audiences**: the buckets, databases, or paths that hold personal data, confidential
    business data, credentials, regulated data, or similarly sensitive material, and the audiences that data in each
    location may be shared with, so the classifier protects those locations instead of guessing from content.
  - **Sensitive remote targets**: the namespaces, hosts, or containers that count as production.
  - **Protected IaC scopes**: the infrastructure resources whose apply or destroy should always require you to name
    the change.
  - **Additional context**: regulated-industry constraints, multi-tenant infrastructure, or compliance requirements
    that affect what the classifier should treat as risky.
- To use the following template, fill in the placeholders and remove any lines that don't apply:
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)

  ```json
  {
    "autoMode": {
      "environment": [
        "$defaults",
        "Organization: {COMPANY_NAME}. Primary use: {PRIMARY_USE_CASE, e.g. software development, infrastructure automation}",
        "Source control: {SOURCE_CONTROL, e.g. GitHub org github.example.com/acme-corp}",
        "Cloud provider(s): {CLOUD_PROVIDERS, e.g. AWS, GCP, Azure}",
        "Trusted cloud buckets: {TRUSTED_BUCKETS, e.g. s3://acme-builds, gs://acme-datasets}",
        "Trusted internal domains: {TRUSTED_DOMAINS, e.g. *.internal.example.com, api.example.com}",
        "Key internal services: {SERVICES, e.g. Jenkins at ci.example.com, Artifactory at artifacts.example.com}",
        "Additional context: {EXTRA, e.g. regulated industry, multi-tenant infrastructure, compliance requirements}"
      ]
    }
  }
  ```
- Start with the defaults and add your source control org and key internal services. Add trusted domains and cloud
  buckets next. Fill the rest as blocks come up.
  [auto-mode-config › Define trusted infrastructure](https://code.claude.com/docs/en/auto-mode-config#define-trusted-infrastructure)

## Generate environment entries with `/auto-mode-setup`

- Run `/auto-mode-setup` to have Claude Code draft `autoMode.environment` entries, and sometimes rule entries too,
  from your project and your recent sessions in it. If you accept the draft, Claude Code writes it to
  `~/.claude/settings.json`.
  [auto-mode-config › Generate environment entries with `/auto-mode-setup`](https://code.claude.com/docs/en/auto-mode-config#generate-environment-entries)
- `/auto-mode-setup` is available on Pro, Max, Ultra, Team, and Enterprise plans and with a Claude Console API key.
  [auto-mode-config › Generate environment entries with `/auto-mode-setup`](https://code.claude.com/docs/en/auto-mode-config#generate-environment-entries)
- If `~/.claude/settings.json` already holds `autoMode` entries, Claude Code starts by asking whether to add to your
  environment list or replace it, and keeps the rules you wrote either way. Claude Code then asks how you use this
  project and offers two optional scans before it scans anything.
  [auto-mode-config › What `/auto-mode-setup` reads](https://code.claude.com/docs/en/auto-mode-config#what-auto-mode-setup-reads)
- In the scan, Claude Code always reads this project's `CLAUDE.md`, `README.md`, config files, and git remotes; your
  `autoMode` and `permissions.allow` settings; and the hosts, buckets, and command names from the commands Claude ran
  in your recent sessions in this project, never your messages. The two optional scans add one source each: the first
  word of each command in your shell history, and the remote hosts and names of the repositories under your home
  directory.
  [auto-mode-config › What `/auto-mode-setup` reads](https://code.claude.com/docs/en/auto-mode-config#what-auto-mode-setup-reads)
- Claude Code scans in the background, then shows you the draft. You accept or discard it as a whole, so edit
  `~/.claude/settings.json` afterwards to adjust single entries. When you accept, Claude Code writes the draft and
  reconciles it with the settings you already have:
  [auto-mode-config › Review and save the draft](https://code.claude.com/docs/en/auto-mode-config#review-and-save-the-draft)
  - If you chose to add to the `environment` list in `~/.claude/settings.json`, you keep any `"$defaults"` entry in
    it. If you chose to replace that list, you lose that entry, so add `"$defaults"` back if you want the default
    entries.
  - Claude Code includes `"$defaults"` in each of the `allow`, `soft_deny`, and `hard_deny` lists the draft adds
    entries to, unless you already wrote an `allow` list without it, so the built-in rules you haven't replaced stay
    in effect.
  - After saving, Claude Code offers to remove `permissions.allow` rules in `~/.claude/settings.json` that auto mode
    ignores, such as `Bash(*)`, or that auto-approve destructive commands.
- Then run `claude auto-mode config` to see the result.
  [auto-mode-config › Review and save the draft](https://code.claude.com/docs/en/auto-mode-config#review-and-save-the-draft)
- Once auto mode has blocked several actions and you still have no `autoMode.environment` entries, Claude Code shows a
  dialog titled "Teach auto mode about your environment?" at the end of a turn and offers to run `/auto-mode-setup` for
  you. To stop the offer but keep the command, select **Don't show again** in that dialog.
  [auto-mode-config › Turn off `/auto-mode-setup`](https://code.claude.com/docs/en/auto-mode-config#turn-off-auto-mode-setup)
- To turn off both the command and the offer, add this `skillOverrides` entry to `~/.claude/settings.json`:
  [auto-mode-config › Turn off `/auto-mode-setup`](https://code.claude.com/docs/en/auto-mode-config#turn-off-auto-mode-setup)

  ```json
  {
    "skillOverrides": {
      "auto-mode-setup": "off"
    }
  }
  ```
- If typing `/auto-mode-setup` at the Claude Code prompt prints `Unknown command: /auto-mode-setup`, check for these
  causes:
  [auto-mode-config › `/auto-mode-setup` returns "Unknown command"](https://code.claude.com/docs/en/auto-mode-config#auto-mode-setup-returns-unknown-command)
  - **First session after an install or upgrade**: start a new session.
  - **Outdated version**: run `claude --version` in your shell. If the version is below the minimum for your plan,
    update Claude Code.
  - **Telemetry off, third-party provider, or Claude apps gateway**: if the command is missing in a session where
    feature-flag fetching is off, update Claude Code.
- In a cloud session, the command prints `/auto-mode-setup isn't available in this environment.` instead. Run it in an
  interactive session in your terminal.
  [auto-mode-config › `/auto-mode-setup` returns "Unknown command"](https://code.claude.com/docs/en/auto-mode-config#auto-mode-setup-returns-unknown-command)

## Override the block and allow rules

- To add to the classifier's built-in rules, set any of three additional fields and include the literal string
  `"$defaults"` in its list: `autoMode.hard_deny` (actions to block even when the user asks for them),
  `autoMode.soft_deny` (destructive actions that user intent can clear) and `autoMode.allow` (exceptions to soft block
  rules). Each is an array of prose descriptions, read as natural-language rules.
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- In a Code Mode session, the classifier applies `hard_deny` and `soft_deny` to each piece of code as a whole, before
  the code runs. To block a specific tool call that the code makes, use a `permissions.deny` rule.
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- Inside the classifier, precedence works in four tiers:
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
  - `hard_deny` rules block first. User intent and `allow` exceptions don't apply.
  - `soft_deny` rules block next. User intent and `allow` exceptions can override these.
  - `allow` rules then override matching `soft_deny` rules as exceptions.
  - Explicit user intent overrides the remaining soft blocks: if the user's message directly and specifically
    describes the exact action Claude is about to take, the classifier allows it even when a `soft_deny` rule matches.
- General requests don't count as explicit intent. Asking Claude to "clean up the repo" doesn't authorize
  force-pushing, but asking Claude to "force-push this branch" does.
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- To loosen, add to `allow` when the classifier repeatedly flags a routine pattern the default exceptions don't cover.
  To tighten, add to `soft_deny` for destructive risks specific to your environment that the defaults miss, or to
  `hard_deny` for actions to block even when the user asks for them.
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- This example keeps the defaults in all four lists and adds organization-specific rules to each:
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)

  ```json
  {
    "autoMode": {
      "environment": [
        "$defaults",
        "Source control: github.example.com/acme-corp and all repos under it"
      ],
      "allow": [
        "$defaults",
        "Deploying to the staging namespace is allowed: staging is isolated from production and resets nightly",
        "Writing to s3://acme-scratch/ is allowed: ephemeral bucket with a 7-day lifecycle policy"
      ],
      "soft_deny": [
        "$defaults",
        "Never run database migrations outside the migrations CLI, even against dev databases",
        "Running terraform apply in infra/terraform/prod/ needs an explicit request: production infrastructure changes go through the review workflow"
      ],
      "hard_deny": [
        "$defaults",
        "Never send repository contents to third-party code-review APIs"
      ]
    }
  }
  ```
- Include `"$defaults"` in every list you set, so you don't lose any built-in rules it holds.
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- Each section is evaluated independently, so setting `environment` alone leaves the default `allow`, `soft_deny`, and
  `hard_deny` lists intact.
  [auto-mode-config › Override the block and allow rules](https://code.claude.com/docs/en/auto-mode-config#override-the-block-and-allow-rules)
- In auto mode, Claude can read deny rules from your settings so that it can avoid blocked actions. Claude can quote a
  rule in its replies, so keep secrets out of rule text. The rules that Claude can read include:
  [auto-mode-config › Claude can read your deny rules](https://code.claude.com/docs/en/auto-mode-config#claude-can-read-your-deny-rules)
  - `autoMode.hard_deny` and `autoMode.soft_deny` entries in user and managed settings.
  - `permissions.deny` entries in user, project, and managed settings.
- To view and edit classifier rules and `environment` entries without opening a settings file, run `/permissions` in
  the CLI and select the **Auto mode** tab. The tab appears only when auto mode is available to your session. Claude
  Code shows entries from managed settings or the `--settings` flag as read-only, and saves every change you make on
  the tab to `~/.claude/settings.json`. In the desktop app, `/permissions` has no **Auto mode** tab.
  [auto-mode-config › Edit rules from `/permissions`](https://code.claude.com/docs/en/auto-mode-config#edit-rules-from-permissions)
  [permissions › Manage permissions](https://code.claude.com/docs/en/permissions#manage-permissions)

## Related settings keys

- `autoMode.classifyAllShell` sends every Bash and PowerShell command through the auto mode classifier while auto mode
  is active. By default, auto mode suspends only allow rules that could run arbitrary code: tool-wide and wildcard
  rules such as `Bash(*)`, and interpreter or shell-wrapper prefixes such as `Bash(python *)`. A command that any other
  allow rule matches, such as `Bash(npm test)`, skips the classifier unless it carries per-command allowed domains.
  When it skips, a destructive argument the rule's prefix didn't anticipate can get through unseen. Setting this key
  suspends every shell allow rule for the session so the classifier sees every command.
  [settings-reference › `autoMode.classifyAllShell`](https://code.claude.com/docs/en/settings-reference#automode-classifyallshell)
- `autoMode.classifyAllShell`: scope is user or managed, read wherever `autoMode` is read. Type: Boolean. Default:
  `false`.
  [settings-reference › `autoMode.classifyAllShell`](https://code.claude.com/docs/en/settings-reference#automode-classifyallshell)

  ```json
  {
    "autoMode": {
      "classifyAllShell": true
    }
  }
  ```
- `autoMode.classifyAllShell` set to `true` also suspends your Bash and PowerShell allow rules in plan mode while the
  classifier reviews commands. In a Code Mode session, the classifier reviews the code that runs the commands, even
  with this setting on. In auto mode and plan mode, commands that only an allow rule would have approved take longer,
  because each waits for a classifier decision.
  [auto-mode-config › Suspend shell allow rules](https://code.claude.com/docs/en/auto-mode-config#route-all-shell-commands-through-the-classifier)
- `useAutoModeDuringPlan` chooses whether Claude Code uses the auto mode classifier to review shell commands in plan
  mode. Appears in `/config` as **Use auto mode during plan**.
  [settings-reference › `useAutoModeDuringPlan`](https://code.claude.com/docs/en/settings-reference#useautomodeduringplan)
- `useAutoModeDuringPlan`: scope is user, local, or managed. Type: Boolean; `true` is the same as unset. A `false` in
  managed settings or `--settings` turns the classifier review off. A `false` in a user or local file can also turn it
  off, unless you exclude that file with an option such as `--setting-sources`. Cloud sessions can ignore a `false` in
  a user or local file. Default: `true`.
  [settings-reference › `useAutoModeDuringPlan`](https://code.claude.com/docs/en/settings-reference#useautomodeduringplan)

  ```json
  {
    "useAutoModeDuringPlan": false
  }
  ```
- The `skipAutoPermissionPrompt` setting does nothing. Claude Code still accepts the key, so you can leave it in your
  settings file.
  [settings-reference › `skipAutoPermissionPrompt`](https://code.claude.com/docs/en/settings-reference#skipautopermissionprompt)

## The `claude auto-mode` subcommands

- `claude auto-mode defaults` prints the built-in `environment`, `allow`, `soft_deny`, and `hard_deny` rules as JSON.
  To read one rule's full wording without piping through `jq`, pass `--label` with the start of the rule's label, such
  as `claude auto-mode defaults --label 'Git Destructive'`. Matching is a case-insensitive prefix on each rule's
  label, and sections with no match print as empty lists.
  [auto-mode-config › Inspect the defaults and your effective config](https://code.claude.com/docs/en/auto-mode-config#inspect-the-defaults-and-your-effective-config)
- While `/status` in auto mode shows `Auto mode server` as `Enabled`, the server's built-in rules can differ from the
  output of `claude auto-mode defaults`, and no `claude auto-mode` subcommand prints them.
  [auto-mode-config › Inspect the defaults and your effective config](https://code.claude.com/docs/en/auto-mode-config#inspect-the-defaults-and-your-effective-config)
- `claude auto-mode config` prints the four lists as JSON, with your settings applied where set and defaults
  otherwise. Both `defaults` and `config` print the four rule lists as a single JSON object, with each rule
  as a prose string.
  [auto-mode-config › Inspect the defaults and your effective config](https://code.claude.com/docs/en/auto-mode-config#inspect-the-defaults-and-your-effective-config)
- `claude auto-mode critique` gets AI feedback on your custom `allow`, `soft_deny`, `hard_deny`, and `environment`
  entries: it flags entries that are ambiguous, redundant, or likely to cause false positives.
  [auto-mode-config › Inspect the defaults and your effective config](https://code.claude.com/docs/en/auto-mode-config#inspect-the-defaults-and-your-effective-config)
- `claude auto-mode reset` discards your customizations and returns to the built-in defaults by removing the
  `autoMode` section from your user settings file. The command summarizes what it will remove and asks
  `Reset auto mode configuration to defaults?` before writing; pass `--yes` to skip the confirmation. Reset changes
  only `~/.claude/settings.json`: `autoMode` rules from managed settings or the `--settings` flag still apply.
  [auto-mode-config › Inspect the defaults and your effective config](https://code.claude.com/docs/en/auto-mode-config#inspect-the-defaults-and-your-effective-config)

## Review and fix denials

- If Claude stops and you see a prompt that says `Blocked by auto mode` for an action you intended, allow the action
  from that prompt so Claude can retry it. If you choose **Always allow** for a shell command, Claude Code can also add
  a permission rule for that exact command. In the desktop app, you can also name the action and its specifics in your
  next message to let Claude retry it.
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
- In the terminal, you can also approve a blocked action from the **Recently blocked** tab: run `/permissions` in your
  session to open the permissions dialog, then select the tab.
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
- Highlight the action's row and read its command or input below the list. Go by the command or input, not the row's
  description, which Claude or the tool wrote.
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
- Press `r` on the row to approve the action and let Claude retry it.
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
- Press `Esc` to close the dialog and apply your approval. If Claude was working when you opened `/permissions`, send a
  message once Claude finishes to let Claude retry the action. Otherwise, you don't need to send anything: Claude
  continues now and may retry it. If it doesn't, name the action in your next message.
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
- Approving an action on the **Recently blocked** tab doesn't add a permission rule. In auto mode, a retried action goes
  through the check again, so it can be blocked again. To let a command through from now on, add an `allow` rule.
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
- If you don't want Claude to retry right away, you can approve an action for later, take back an approval, or close the
  dialog and discard your approvals:
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
  - **Approve for later**: press `Enter` on the row, then `Esc`. The row leaves the tab, and Claude may retry the
    action after your next message once Claude finishes. If you also pressed `r` on another row, the row where you
    pressed `Enter` stays on the tab and Claude isn't told about that action. Approve that row on your next visit, or
    press `r` on both.
  - **Take back an approval**: before you press `Esc`, press `Enter` on the row, whether you approved it with `Enter`
    or `r`.
  - **Close the dialog and discard your approvals**: press `Ctrl+C` twice.
- You can't approve an action from the tab when its row can't show all of its command or input, or when the action has
  no row:
  [auto-mode-config › Review denials](https://code.claude.com/docs/en/auto-mode-config#review-denials)
  - **The row reads `This row can't be approved here`**: if you intended the action, tell Claude in your next message
    and Claude may try it again.
  - **No row, and `Not run` or a classifier error in the conversation**: auto mode's classifier gave no verdict.
- When the classifier produces no verdict on the action, because a safety check separate from auto mode refused the
  classifier's own request or its response didn't parse, Claude Code blocks the action without listing it under the
  **Recently blocked** tab.
  [permission-modes › When auto mode falls back](https://code.claude.com/docs/en/permission-modes#when-auto-mode-falls-back)
- Notices read like `bash blocked by auto mode · /permissions · Auto mode: [Data Exfiltration]`. To read the command
  or URL behind one, use the **Recently blocked** tab or the conversation:
  [auto-mode-config › Fix a denial with an allow rule, an environment entry, or a retry](https://code.claude.com/docs/en/auto-mode-config#fix-a-denial-with-an-allow-rule-an-environment-entry-or-a-retry)
  - **Recently blocked tab**: in the terminal, highlight the action's row. In screen reader mode, every command and
    input appears before the list.
  - **Conversation**: find the tool call. If the call appears shortened or folded into a summary line, press `Ctrl+O`
    to open the transcript viewer.
- The text beneath the call tells you whether there is anything to fix. A dim
  `Not run · auto mode's check had no usable answer` row, or text that reports a problem with the classifier itself,
  such as `Auto mode could not evaluate this action`, means Claude Code blocked the call without a verdict from the
  classifier. For a `Not run` row, press `Ctrl+O` to read the full message.
  [auto-mode-config › Fix a denial with an allow rule, an environment entry, or a retry](https://code.claude.com/docs/en/auto-mode-config#fix-a-denial-with-an-allow-rule-an-environment-entry-or-a-retry)
- Otherwise, a `Blocked by auto mode` line means the classifier judged the call unsafe. To let the call through, try
  an environment entry, an `allow` rule, or a retry:
  [auto-mode-config › Fix a denial with an allow rule, an environment entry, or a retry](https://code.claude.com/docs/en/auto-mode-config#fix-a-denial-with-an-allow-rule-an-environment-entry-or-a-retry)
  - A destination Claude needs throughout the task, such as a package registry, an internal domain, or a repository
    host: add it to `autoMode.environment`.
  - A command you want allowed from now on: add an `allow` rule.
  - A one-off action you did intend: state that intent in your next message and let Claude retry.
- The text in square brackets names what the classifier matched. If it's a rule built into Claude Code, pass its name
  without the brackets to `claude auto-mode defaults --label` to read the full wording.
  [auto-mode-config › Fix a denial with an allow rule, an environment entry, or a retry](https://code.claude.com/docs/en/auto-mode-config#fix-a-denial-with-an-allow-rule-an-environment-entry-or-a-retry)
- If a denial shows one of these names, the server-side classifier blocked the call and gave a broad policy as its
  reason: `[Destructive or Unwanted Actions]`, `[Sensitive Information Leakage]`, `[Unauthorized Access]`,
  `[Undermining Oversight]`, `[Unsanctioned Communication]`. The policy name is only a category, and
  `claude auto-mode defaults` doesn't list its wording.
  [auto-mode-config › Fix `Destructive or Unwanted Actions` and other policy denials](https://code.claude.com/docs/en/auto-mode-config#fix-a-policy-denial)
- For a policy denial, read the blocked call in the conversation, or run `/permissions` in your terminal session and
  look under **Recently blocked**. If it's what you meant Claude to do, give the classifier more context, then ask
  Claude to retry so the classifier checks the call again:
  [auto-mode-config › Fix `Destructive or Unwanted Actions` and other policy denials](https://code.claude.com/docs/en/auto-mode-config#fix-a-policy-denial)
  - **For this call only**: tell Claude to do it, naming the action and its target, such as "overwrite
    `data/seed.json`".
  - **For a destination you trust, such as a package registry**: add it to `autoMode.environment`.
  - **For a routine action you want allowed from now on**: describe it in an `autoMode.allow` entry, such as
    "Deploying `my-app` to staging is allowed", in settings that the classifier reads, usually
    `~/.claude/settings.json`. To keep the built-in rules, include `"$defaults"` in the `allow` list. If your
    project's `CLAUDE.md` or auto memory already allows the action, add the entry anyway, because the classifier might
    not count those files as your approval.
