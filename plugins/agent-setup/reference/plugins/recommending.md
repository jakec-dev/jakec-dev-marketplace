# Recommending a plugin

Suggesting a plugin to people who don't have it: a `relevance` block in a marketplace entry, and a
`<claude-code-hint />` tag that a command line tool writes.

## Contents

- How relevance suggestions work
- Writing a `relevance` block
- Signal matching
- Validating a `relevance` block
- Enabling suggestions in managed settings
- What the user sees from relevance
- Hints from a command line tool
- Hint format
- When the hint prompt appears
- The hint dialog

## How relevance suggestions work

- Each plugin entry in `marketplace.json` can include a `relevance` object, which names a topic and one or more
  signals. A signal is a pattern that Claude Code tests against the current session, such as the working directory or
  files Claude has read.
  [plugins/relevance › Understand how plugin relevance works](https://code.claude.com/docs/en/plugins/relevance#understand-how-plugin-relevance-works)
- A marketplace operator writes the `relevance` entries. An administrator then allowlists the marketplace in managed
  settings. In the terminal, users see no suggestions from a marketplace until it's allowlisted.
  [plugins/relevance › Recommend plugins for your org](https://code.claude.com/docs/en/plugins/relevance#page-title)
- Signal matching happens locally on the user's machine and adds no network traffic. Claude Code doesn't report which
  signals matched or their values to Anthropic or to the marketplace operator.
  [plugins/relevance › Understand how plugin relevance works](https://code.claude.com/docs/en/plugins/relevance#understand-how-plugin-relevance-works)
- When a signal matches and the plugin isn't already installed, Claude Code suggests the plugin in these places. It
  doesn't install the plugin automatically.
  [plugins/relevance › Understand how plugin relevance works](https://code.claude.com/docs/en/plugins/relevance#understand-how-plugin-relevance-works)
  - **Spinner tip**: a message with the `/plugin install` command appears below the spinner while Claude is responding.
  - **Session-start notification**: if a `cwd` signal matches the working directory, a one-line notification appears
    before the user sends a first message.
  - **`/plugin` Discover tab**: the plugin is pinned to the top of the Discover list.
- The spinner tip and the session-start notification both stop appearing when the user or project sets
  [`spinnerTipsEnabled`](https://code.claude.com/docs/en/settings-reference#spinnertipsenabled) to `false`, or when a
  [`spinnerTipsOverride`](https://code.claude.com/docs/en/settings-reference#spinnertipsoverride) with `excludeDefault`
  replaces the built-in tips. The Discover-tab pin isn't affected by either setting.
  [plugins/relevance › Understand how plugin relevance works](https://code.claude.com/docs/en/plugins/relevance#understand-how-plugin-relevance-works)

## Writing a `relevance` block

- Add a `relevance` object to the plugin's entry in your `marketplace.json`. This example declares that the
  `terraform-helpers` plugin is relevant when Claude reads a `.tf` file or runs `terraform`:
  [plugins/relevance › Add relevance to a plugin entry](https://code.claude.com/docs/en/plugins/relevance#add-relevance-to-a-plugin-entry)

  ```json
  {
    "name": "your-marketplace",
    "owner": { "name": "Your Org" },
    "plugins": [
      {
        "name": "terraform-helpers",
        "source": "./plugins/terraform-helpers",
        "description": "Your organization's Terraform conventions and helpers",
        "relevance": {
          "topic": "Terraform",
          "signals": {
            "cli": ["terraform"],
            "filesRead": ["**/*.tf"]
          }
        }
      }
    ]
  }
  ```

- While none of its signals match, the plugin keeps its normal position in the Discover list and doesn't appear as a
  spinner tip.
  [plugins/relevance › Add relevance to a plugin entry](https://code.claude.com/docs/en/plugins/relevance#add-relevance-to-a-plugin-entry)
- The `relevance` object accepts these fields:
  [plugins/relevance › `relevance`](https://code.claude.com/docs/en/plugins/relevance#relevance)

  | Field | Type | Description |
  | :- | :- | :- |
  | `topic` | string | Optional. The phrase that fills "Working with *topic*?" in the spinner tip. Defaults to the plugin name with each hyphen segment capitalized. Maximum 64 characters. |
  | `signals` | object | Matchers that determine when the plugin is relevant. Claude Code suggests the plugin only if at least one signal is set. See [`relevance.signals`](https://code.claude.com/docs/en/plugins/relevance#relevance-signals). |

- The `topic` is often the product name, for example `Terraform`. Use a domain such as `design` when the plugin name
  doesn't sound natural as a topic.
  [plugins/relevance › `relevance`](https://code.claude.com/docs/en/plugins/relevance#relevance)
- The `signals` object accepts these fields:
  [plugins/relevance › `relevance.signals`](https://code.claude.com/docs/en/plugins/relevance#relevance-signals)

  | Field | Type | Description | Limit |
  | :- | :- | :- | :- |
  | `cwd` | array of strings | Glob patterns matched against the session's working directory. See [working directory matching](https://code.claude.com/docs/en/plugins/relevance#working-directory-matching). | 10 patterns of 256 characters each |
  | `cli` | array of strings | Command names from shell commands Claude has run this session, for example `["terraform"]`. Exact match. See [command name matching](https://code.claude.com/docs/en/plugins/relevance#command-name-matching). | 10 entries of 64 characters each |
  | `hosts` | array of strings | Hostnames seen in `http://` or `https://` URLs in Bash commands this session, for example `["registry.terraform.io"]`. Bare lowercase hostname only: no scheme, port, or path. Exact case-insensitive match. | 20 entries of 128 characters each |
  | `filesRead` | array of strings | Glob patterns matched against the paths of files Claude has read this session, for example `["**/*.tf"]`. Forward-slash normalized and case-insensitive. | 10 patterns of 256 characters each |
  | `manifestDeps` | array of objects | Dependencies declared in package manifests Claude has read this session. Each entry is `{ "file": "...", "pattern": "..." }`, where both values are regular expressions. See [manifest dependency matching](https://code.claude.com/docs/en/plugins/relevance#manifest-dependency-matching). | 10 entries, each value at most 256 characters. Manifest files larger than 512 KB are skipped |

- The `filesRead` and `manifestDeps` signals also match against files Claude has written or edited this session and
  against the project's auto-loaded `CLAUDE.md` memory files.
  [plugins/relevance › `relevance.signals`](https://code.claude.com/docs/en/plugins/relevance#relevance-signals)
- Unknown fields under `relevance` and `relevance.signals` are ignored at load time, so older clients still load a
  marketplace that uses `relevance` fields they don't recognise.
  [plugins/relevance › Field reference](https://code.claude.com/docs/en/plugins/relevance#field-reference)
- A recognised field whose value exceeds its limit in the tables above invalidates the whole plugin entry, and users
  can't install that plugin from the marketplace until you fix it. `claude plugin validate` reports the same limits.
  [plugins/relevance › Field reference](https://code.claude.com/docs/en/plugins/relevance#field-reference)

## Signal matching

- `cwd` is the only signal that can match at session start, before the user sends a first message.
  [plugins/relevance › Working directory matching](https://code.claude.com/docs/en/plugins/relevance#working-directory-matching)
- Claude Code matches each `cwd` pattern as follows:
  [plugins/relevance › Working directory matching](https://code.claude.com/docs/en/plugins/relevance#working-directory-matching)
  - The pattern is matched against the working directory as an absolute path. When the session is inside a git
    repository, it's also matched against the working directory's path relative to the repository root.
  - Matching is forward-slash normalized and case-insensitive.
  - Every pattern matches the directory itself and everything under it, so `infra`, `infra/`, and `infra/**` behave
    identically.
- For `cli`, Claude Code records one command name for each shell command Claude runs: the first token after any leading
  environment variable assignments and `sudo`. Compound commands contribute only their leading command, so
  `cd infra && terraform plan` records `cd`, not `terraform`.
  [plugins/relevance › Command name matching](https://code.claude.com/docs/en/plugins/relevance#command-name-matching)
- Each `manifestDeps` entry pairs two JavaScript `RegExp` source strings:
  [plugins/relevance › Manifest dependency matching](https://code.claude.com/docs/en/plugins/relevance#manifest-dependency-matching)
  - `file`: matched case-insensitively against the manifest file's path. The path is typically absolute, so anchor the
    pattern at the end rather than the start. Paths aren't separator-normalized for this signal, so Windows paths use
    backslashes.
  - `pattern`: matched case-sensitively against that file's contents.
- This entry suggests the plugin once Claude has read a `package.json` that depends on an npm package, named
  `<SDK_PACKAGE>` here. The `file` pattern uses `[/\\\\]` so it matches both forward-slash and backslash path
  separators, and `\\.` so the dot is literal. In JSON, each backslash in the regular expression is written twice.
  [plugins/relevance › Manifest dependency matching](https://code.claude.com/docs/en/plugins/relevance#manifest-dependency-matching)

  ```json
  {
    "name": "your-plugin",
    "source": "./plugins/your-plugin",
    "relevance": {
      "signals": {
        "manifestDeps": [
          {
            "file": "[/\\\\]package\\.json$",
            "pattern": "\"<SDK_PACKAGE>\"\\s*:"
          }
        ]
      }
    }
  }
  ```

## Validating a `relevance` block

- To check the `relevance` block before publishing, run `claude plugin validate` against your marketplace directory,
  such as `claude plugin validate ./my-marketplace`.
  [plugins/relevance › Validate your marketplace](https://code.claude.com/docs/en/plugins/relevance#validate-your-marketplace)
- The validator reports errors and warnings on the `relevance` block, including these:
  [plugins/relevance › Validate your marketplace](https://code.claude.com/docs/en/plugins/relevance#validate-your-marketplace)
  - Reports unknown keys under `relevance` and `relevance.signals` as warnings
  - Flags a `relevance` value that isn't an object
  - Rejects a `signals.hosts` entry that includes a scheme, port, or path
- Each finding prints with the path of the field it concerns, and the output ends with `Validation passed`,
  `Validation passed with warnings`, or `Validation failed`.
  [plugins/relevance › Validate your marketplace](https://code.claude.com/docs/en/plugins/relevance#validate-your-marketplace)

## Enabling suggestions in managed settings

- In the terminal, users see no suggestions from a marketplace until an administrator allowlists it in managed
  settings, even when its `marketplace.json` declares `relevance`.
  [plugins/relevance › Enable suggestions in managed settings](https://code.claude.com/docs/en/plugins/relevance#enable-suggestions-in-managed-settings)
- To allowlist a marketplace, edit your managed settings as follows:
  [plugins/relevance › Enable suggestions in managed settings](https://code.claude.com/docs/en/plugins/relevance#enable-suggestions-in-managed-settings)
  - Add the marketplace name to `pluginSuggestionMarketplaces`.
  - For any marketplace other than the official Anthropic marketplace, also declare the marketplace source, either as
    that name's entry in
    [`extraKnownMarketplaces`](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins) or as
    an entry in
    [`strictKnownMarketplaces`](https://code.claude.com/docs/en/plugins/org#allowlist-with-strictknownmarketplaces).
- Suggestions from a marketplace appear only when it's registered on the user's machine, you list its name in
  `pluginSuggestionMarketplaces` in managed settings, and you declare its source in the same policy.
  [plugins/org › Recommend plugins](https://code.claude.com/docs/en/plugins/org#recommend-plugins)
- On a machine where the marketplace isn't registered, or is registered under the allowlisted name from a different
  source, no suggestions from it appear. The source check stops an unrelated source from registering under an
  allowlisted name to get its plugins suggested across your org.
  [plugins/relevance › Enable suggestions in managed settings](https://code.claude.com/docs/en/plugins/relevance#enable-suggestions-in-managed-settings)
- This `managed-settings.json` registers an org marketplace from a GitHub repository and enables its suggestions:
  [plugins/relevance › Enable suggestions in managed settings](https://code.claude.com/docs/en/plugins/relevance#enable-suggestions-in-managed-settings)

  ```json
  {
    "extraKnownMarketplaces": {
      "your-marketplace": {
        "source": {
          "source": "github",
          "repo": "your-org/your-marketplace"
        }
      }
    },
    "pluginSuggestionMarketplaces": ["your-marketplace"]
  }
  ```

- The official marketplace's name can only register from the official Anthropic source, so it needs no source
  declaration. Allowlist the name alone:
  [plugins/relevance › Enable suggestions in managed settings](https://code.claude.com/docs/en/plugins/relevance#enable-suggestions-in-managed-settings)

  ```json
  {
    "pluginSuggestionMarketplaces": ["claude-plugins-official"]
  }
  ```

## What the user sees from relevance

- When a plugin's `relevance` signal matches during a session, the tip below the spinner reads:
  [plugins/relevance › Preview what the user sees](https://code.claude.com/docs/en/plugins/relevance#preview-what-the-user-sees)

  ```text
  Working with Terraform? Install the terraform-helpers plugin:
  /plugin install terraform-helpers@your-marketplace
  ```

- When a `cwd` signal matches at session start, the one-line notification reads:
  [plugins/relevance › Preview what the user sees](https://code.claude.com/docs/en/plugins/relevance#preview-what-the-user-sees)

  ```text
  plugin suggestion: terraform-helpers@your-marketplace · /plugin
  ```

- In the `/plugin` Discover tab, the plugin is pinned above the other results with an annotation that names the
  matching signal, such as `suggested for this directory` or `suggested for terraform commands`.
  [plugins/relevance › Preview what the user sees](https://code.claude.com/docs/en/plugins/relevance#preview-what-the-user-sees)
- Claude Code limits how often it suggests a given plugin:
  [plugins/relevance › Preview what the user sees](https://code.claude.com/docs/en/plugins/relevance#preview-what-the-user-sees)
  - The suggestion appears at most once every three sessions across the spinner tip and the session-start notification
    combined.
  - The session-start notification stops appearing once the spinner tip and the notification have shown the plugin a
    combined total of two times.
  - Neither the spinner tip nor the session-start notification repeats once the plugin is installed.
  - The Discover tab pins the plugin the first time the user opens the tab while the plugin's signals match. Claude
    Code records that in `~/.claude.json`, so every later time the user opens `/plugin` on that machine, the plugin
    appears in normal order.

## Hints from a command line tool

- If you maintain a CLI or SDK, your tool can prompt Claude Code users to install your plugin: when it detects that it's
  running inside Claude Code, it writes a one-line `<claude-code-hint />` tag to stderr. Claude Code removes the line
  from Bash and PowerShell tool output before the model sees the output, then shows the user a one-time install prompt.
  [plugins/cli-hints › Recommend your plugin from your CLI](https://code.claude.com/docs/en/plugins/cli-hints#page-title)
- This applies only if your plugin is listed in `claude-plugins-official` or another marketplace with one of
  Anthropic's
  [official marketplace names](https://code.claude.com/docs/en/plugins/security#official-marketplace-names). The
  community marketplace, `claude-community`, isn't one of them.
  [plugins/cli-hints › Recommend your plugin from your CLI](https://code.claude.com/docs/en/plugins/cli-hints#page-title)
- Emit the tag only when `CLAUDECODE` or `CLAUDE_CODE_CHILD_SESSION` is set, so it doesn't appear when a person runs
  your CLI directly. Claude Code sets `CLAUDECODE=1` and `CLAUDE_CODE_CHILD_SESSION=1` in the commands it runs through
  the Bash and PowerShell tools and in hook commands.
  [plugins/cli-hints › Emit the hint](https://code.claude.com/docs/en/plugins/cli-hints#emit-the-hint)
  - `CLAUDECODE` is set by every Claude Code version. IDE extensions also set it in their integrated terminals, so a
    gate on `CLAUDECODE` alone also emits the tag when a person runs your CLI themselves in one of those terminals.
  - `CLAUDE_CODE_CHILD_SESSION` is set only in subprocesses Claude Code itself starts. Older Claude Code versions don't
    set it, so gate on it alone only when you can require the version that the linked section gives.
- This shell example gates on `CLAUDECODE`, which the documentation's examples use for the widest reach, and emits a
  hint for a plugin named `example-cli` in the official marketplace. Replace `example-cli` with your plugin's name in
  the official marketplace.
  [plugins/cli-hints › Emit the hint](https://code.claude.com/docs/en/plugins/cli-hints#emit-the-hint)

  ```shell
  if [ -n "$CLAUDECODE" ]; then
    printf '%s\n' '<claude-code-hint v="1" type="plugin" value="example-cli@claude-plugins-official" />' >&2
  fi
  ```

- You can emit the hint on every invocation, because Claude Code prompts for each plugin once.
  [plugins/cli-hints › Emit the hint](https://code.claude.com/docs/en/plugins/cli-hints#emit-the-hint)
- To check the emitter, run `CLAUDECODE=1 example-cli` in a terminal and confirm the tag line appears on stderr, then
  run `example-cli` without the variable and confirm nothing extra prints.
  [plugins/cli-hints › Emit the hint](https://code.claude.com/docs/en/plugins/cli-hints#emit-the-hint)

## Hint format

- The tag must occupy its own line. Claude Code ignores a tag embedded mid-line.
  [plugins/cli-hints › Hint format](https://code.claude.com/docs/en/plugins/cli-hints#hint-format)
- The tag takes three attributes, all required:
  [plugins/cli-hints › Hint format](https://code.claude.com/docs/en/plugins/cli-hints#hint-format)

  | Attribute | Description |
  | :- | :- |
  | `v` | Protocol version. `1` is the only supported value |
  | `type` | Hint kind. `plugin` is the only supported value |
  | `value` | Plugin identifier in `name@marketplace` form |

- Values may be double-quoted or unquoted. An unquoted value can't contain whitespace.
  [plugins/cli-hints › Hint format](https://code.claude.com/docs/en/plugins/cli-hints#hint-format)
- Claude Code removes the line from the output even when `v` or `type` is unrecognized.
  [plugins/cli-hints › Hint format](https://code.claude.com/docs/en/plugins/cli-hints#hint-format)

## When the hint prompt appears

- The prompt appears only in interactive terminal sessions. In `claude -p` runs, in subagent runs, and in hook command
  output, the tag is stripped and no prompt is shown.
  [plugins/cli-hints › Check when the prompt appears](https://code.claude.com/docs/en/plugins/cli-hints#check-when-the-prompt-appears)
- All of these checks must also pass:
  [plugins/cli-hints › Check when the prompt appears](https://code.claude.com/docs/en/plugins/cli-hints#check-when-the-prompt-appears)
  - **Official and installable**: `value` names a plugin that Claude Code finds in its local copy of an official
    marketplace, that isn't already installed, and that no policy blocks
  - **Analytics on**: a session where Claude Code's analytics are off never prompts, for example one with
    `DISABLE_TELEMETRY`, `DO_NOT_TRACK`, or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` set, or one on a third-party
    provider such as Amazon Bedrock, where the
    [automatic telemetry opt-out](https://code.claude.com/docs/en/data-usage#default-behaviors-by-api-provider) applies
  - **Frequency limits**: one prompt per session, one prompt ever per plugin regardless of the user's answer, and none
    once 100 plugins have been prompted for on that machine
  - **Not turned off**: the user hasn't chosen **No, and don't show plugin installation hints again**
  - **Local, attended session**: the session's workspace is local rather than on a cloud or remote machine, and the
    session isn't running unattended. For example, a session started with `--cloud`, one serving Remote Control, or an
    agent-team teammate never prompts

## The hint dialog

- When the checks pass, Claude Code shows a **Plugin recommendation** dialog like this:
  [plugins/cli-hints › Preview what the user sees](https://code.claude.com/docs/en/plugins/cli-hints#preview-what-the-user-sees)

  ```text
  ─────────────────────────────────────────────────────────────
    Plugin recommendation

      The example-cli command suggests installing a plugin.

      Plugin: example-cli
      Marketplace: claude-plugins-official
      Description: Official integration for example-cli deployments

      Would you like to install it?
      ❯ 1. Yes, install
        2. No
        3. No, and don't show plugin installation hints again

  ─────────────────────────────────────────────────────────────
  ```

- The dialog names the first word of the shell command Claude ran, so users can spot a mismatch.
  [plugins/cli-hints › Preview what the user sees](https://code.claude.com/docs/en/plugins/cli-hints#preview-what-the-user-sees)
- Each answer has one effect:
  [plugins/cli-hints › Preview what the user sees](https://code.claude.com/docs/en/plugins/cli-hints#preview-what-the-user-sees)
  - **Yes, install**: installs the plugin at
    [user scope](https://code.claude.com/docs/en/plugins/install#choose-an-install-scope)
  - **No, and don't show plugin installation hints again**: turns off future hint prompts for that user
  - **No answer for 30 seconds**: counts as **No**
