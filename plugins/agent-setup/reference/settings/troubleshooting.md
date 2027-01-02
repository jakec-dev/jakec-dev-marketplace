# Troubleshooting settings

Checking why a setting doesn't apply: what loaded, broken files, ignored values, lost changes, dropped entries,
and the warnings, errors and sandbox failures that name a fix.

## Contents

- Confirm what loaded
- Settings file errors and warnings
- A value you set is ignored
- A change is lost or doesn't reach others
- Permission rule warnings and errors
- Managed settings: dropped entries and errors
- Auto mode denials
- Sandbox failures
- Sandbox refusals, locks and leftover files

## Confirm what loaded

- Run `/status` inside Claude Code to see which settings sources are active. The **Status** tab includes a
  `Setting sources` line that lists the sources in use, such as `User settings` or `Project local settings`, and skips
  empty files. Settings you pass with the `--settings` flag show as `Command line arguments`. With managed settings in
  effect, their entry shows in parentheses how they reached your machine.
  [settings › Confirm what loaded](https://code.claude.com/docs/en/settings#confirm-what-loaded)
- To list settings entries Claude Code rejected, run `claude doctor`.
  [settings › Confirm what loaded](https://code.claude.com/docs/en/settings#confirm-what-loaded)
- `claude doctor` prints read-only installation and settings diagnostics from the terminal without starting a
  session, including settings-file validation errors. For a full checkup that also proposes fixes and asks before
  applying them, run `/doctor` inside a session.
  [cli-reference › CLI commands](https://code.claude.com/docs/en/cli-reference#cli-commands),
  [debug-your-config › Check resolved settings](https://code.claude.com/docs/en/debug-your-config#check-resolved-settings)
- When a setting doesn't seem to apply, the value you set is usually being overridden by another scope or an
  environment variable.
  [debug-your-config › Check resolved settings](https://code.claude.com/docs/en/debug-your-config#check-resolved-settings)
- `--safe-mode` starts with your customizations disabled, and permissions work normally. Some managed configuration
  stays on, including the policy in managed settings.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags),
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)
- If the problem persists in safe mode, or your settings themselves are suspect, run
  `CLAUDE_CONFIG_DIR=~/claude-clean/config claude --setting-sources user` from an empty directory. Managed settings
  still apply.
  [debug-your-config › Test against a clean configuration](https://code.claude.com/docs/en/debug-your-config#test-against-a-clean-configuration)
- Most configuration surprises trace back to a small set of location and syntax rules. Check these before assuming a
  bug:
  [debug-your-config › Check common causes](https://code.claude.com/docs/en/debug-your-config#check-common-causes)

  | Symptom | Cause | Fix |
  | :- | :- | :- |
  | Permissions or hooks set globally are ignored | Configuration was added to `~/.claude.json` | `~/.claude.json` holds app state and UI toggles. `permissions`, `hooks`, and `env` belong in `~/.claude/settings.json`. These are two different files. |
  | A `settings.json` value seems ignored | The same key is set in `settings.local.json` | `settings.local.json` overrides `settings.json`, and both override `~/.claude/settings.json`. See [settings precedence](https://code.claude.com/docs/en/settings#settings-precedence). |
  | `Bash(rm *)` deny rule doesn't block `/bin/rm` or `find -delete` | Bash rules match the literal command string, not the underlying executable; see [what a Bash rule doesn't match](https://code.claude.com/docs/en/permissions#bash-rule-limits) | Use a [PreToolUse hook](https://code.claude.com/docs/en/hooks-guide). |

- `settings.json` does not read an `mcpServers` key, so servers added under `mcpServers` there never appear.
  [debug-your-config › Check common causes](https://code.claude.com/docs/en/debug-your-config#check-common-causes)

## Settings file errors and warnings

- Claude Code reports broken JSON and some invalid values at the start of an interactive session:
  [settings › Fix a broken settings file](https://code.claude.com/docs/en/settings#fix-a-broken-settings-file)
  - **Settings Error**: a user, project, or local file has invalid JSON or a value the schema rejects. At the start of
    an interactive session Claude Code shows a dialog that lets you fix the file with Claude's help, exit, or continue
    without the broken settings.
  - **Settings Warning**: only individual entries fail, such as a malformed permission rule. Claude Code skips those
    values and keeps the rest of the file in effect.
  - **Configuration error**: `~/.claude.json` can't be parsed. Claude Code copies the broken file to
    `~/.claude/backups/.claude.json.corrupted.<timestamp>`, and in an interactive session asks whether to exit and fix
    it or reset to the default configuration. To restore an earlier copy, see the bullet on `Configuration error in
    ~/.claude.json` below.
- After you continue, run `/status` to see the affected files and `claude doctor` for the details of
  each error.
  [settings › Fix a broken settings file](https://code.claude.com/docs/en/settings#fix-a-broken-settings-file)
- A `-p` run shows no dialog. Unless a managed settings document can't be parsed, Claude Code skips a broken user,
  project, or local file or its broken values and continues with the rest. After a `-p` run that ignores a setting,
  run `claude doctor` from your terminal to see what it dropped.
  [settings › Broken settings in a `-p` run](https://code.claude.com/docs/en/settings#broken-settings-in-a-p-run)
- With the default `text` output format, a `-p` run lists on stderr what didn't load or was skipped, such as:
  [settings › Broken settings in a `-p` run](https://code.claude.com/docs/en/settings#broken-settings-in-a-p-run)

  ```text
  These settings did not load, so nothing in them is in effect, including hooks, permission rules and sandbox settings, though environment variables they already set can stay:
    /home/you/.claude/settings.json (cleanupPeriodDays): Expected number, but received string
  ```

  Entries that fail alone are listed under `These settings entries were skipped; the rest of each source is in effect:`.
- In the VS Code extension, for `Couldn't set the model: Settings file is not valid JSON` or
  `Failed to set model: Settings file is not valid JSON`, fix the broken settings file.
  [vs-code-troubleshooting › Look up an error message](https://code.claude.com/docs/en/vs-code-troubleshooting)
- To read the full text of a short-form warning that appeared below the prompt, such as
  `this model isn't recognized`, run `/notifications` if your session has that command. If it omits a warning you saw
  in an earlier session, run `/status` and look in the **System diagnostics** section.
  [errors › Configuration warnings](https://code.claude.com/docs/en/errors#configuration-warnings)
- To find a warning that Claude Code gave at startup in an interactive session, look below the startup banner first,
  then in the debug log. The row below the banner shows some warnings about permission rules, such as
  `⚠ Deny rule Bsh matches no tool · check for typos`. Claude Code keeps the debug log only in debug mode: start it
  with `claude --debug-file <path>`, then open the file at that path. In non-interactive mode with text output,
  outside a background session, look for startup warnings on stderr.
  [errors › Configuration warnings](https://code.claude.com/docs/en/errors#configuration-warnings)
- The file you pass to `--settings` must be a regular JSON settings file under 2 MiB. A larger file makes `claude`
  exit with code 1 at startup instead of loading it:
  [errors › Settings file exceeds the 2MiB limit](https://code.claude.com/docs/en/errors#settings-file-exceeds-the-2mib-limit)

  ```text
  Error: Settings file exceeds the 2MiB limit: /path/to/settings.json
  ```

  Claude Code rejects a `--settings` path that isn't a regular file the same way: a device, FIFO, or socket reports
  `Error: Cannot use settings file (Not a regular file (device, FIFO, or socket))` followed by the path, and a
  directory reports an `EISDIR` reason.
- For `claude agents --settings`, a file path must point to an existing file; Claude Code exits with a
  `Settings file not found` error if it doesn't.
  [agent-view › Settings, plugins, and MCP servers](https://code.claude.com/docs/en/agent-view#settings-plugins-and-mcp-servers)
- `claude import` exits with code 1 when Claude Code can't parse `~/.claude.json`, the file where it stores your
  account details and per-project state, because the subcommand doesn't show the recovery dialog the interactive
  session shows. It prints
  ``Could not read Claude Code config — run `claude` with no arguments to recover it.``
  Run `claude` with no arguments: Claude Code detects the invalid file and offers to reset it. To keep manual edits,
  fix the JSON syntax in `~/.claude.json` in an editor instead. Either way, rerun `claude import` afterwards.
  [errors › Could not read Claude Code config](https://code.claude.com/docs/en/errors#could-not-read-claude-code-config)
- `/output-style <style>` and `/config outputStyle=<style>` save the style to `.claude/settings.local.json`. In a
  session whose setting sources exclude `local`, such as a CLI session started with a `--setting-sources` value that
  leaves out `local`, Claude Code refuses instead of writing a setting that would have no effect:
  `Output styles are saved to local settings (.claude/settings.local.json), which this session doesn't load, so the
  style can't be changed here.` Add `local` to the session's setting sources and switch again, or set the
  `outputStyle` key in a settings file the session does load, such as `.claude/settings.json` in the project or
  `~/.claude/settings.json`.
  [errors › Output styles are saved to local settings which this session doesn't load](https://code.claude.com/docs/en/errors#output-styles-are-saved-to-local-settings-which-this-session-doesnt-load)
- `~/.claude.json`, the file that holds your account details, MCP servers, and per-project state, can't be parsed. A
  non-interactive start such as `claude -p` exits with code 1 by default. When Claude Code finds a backup, the output
  names it and prints a `cp` line that copies it back:
  [errors › Configuration error in ~/.claude.json](https://code.claude.com/docs/en/errors#configuration-error-in-claude-json)

  ```text
  Claude configuration file at /home/user/.claude.json is corrupted: <JSON parser's message>
  The corrupted file has been backed up to: /home/user/.claude/backups/.claude.json.corrupted.1793664000000
  A backup file exists at: /home/user/.claude/backups/.claude.json.backup.1793660400000
  You can manually restore it by running: cp -f "/home/user/.claude/backups/.claude.json.backup.1793660400000" "/home/user/.claude.json"

  Configuration error in /home/user/.claude.json: <JSON parser's message>
  ```

  - **The output has a `cp` line**: run that line in your terminal. On Windows, run it in PowerShell.
  - **The output has no `cp` line, or the error returns after you run it**: if `~/.claude.json` still has your
    configuration, fix its JSON. If you can't, copy another `.claude.json.backup.<timestamp>` file from
    `~/.claude/backups/` over it if there is one, or rename it. With no file at `~/.claude.json`, Claude Code starts
    with default settings and none of what the file held.
  - **`~/.claude.json` no longer has your configuration**: find a `.claude.json.corrupted.<timestamp>` file that still
    has it, in `~/.claude/backups/` or your home directory. Fix its JSON, then copy it over `~/.claude.json`. If you
    can't find or fix one, try the same steps with a `.claude.json.backup.<timestamp>` file that has your
    configuration. If none does, rename `~/.claude.json` and add your MCP servers again with `claude mcp add`.
- To have `claude -p` restore a damaged `~/.claude.json` from a backup and keep running, set
  `CLAUDE_CODE_RESTORE_CONFIG_FROM_BACKUP` to `1`. Changes made since that backup are lost. Claude Code ignores the
  variable in a settings file's `env` block.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- The startup message `Claude configuration file at /home/user/.claude.json was empty and no backup holds anything:
  starting with defaults.` means the file it names was blank and none of the file's `.backup` copies holds anything.
  Claude Code started with defaults for what that file holds, and your `settings.json` files and `.mcp.json` are
  separate files. Set up again what you had configured in that file, such as your `user` and `local` scope MCP servers
  with `claude mcp add` from your terminal, and sign in again if Claude Code asks you to.
  [errors › Claude configuration file was empty and no backup holds anything](https://code.claude.com/docs/en/errors#claude-configuration-file-was-empty)
- The message `Two Claude Code config files exist` means Claude Code is using the first file it names, so what's in
  the second file isn't in effect. The first is `.config.json`, an older name for `.claude.json`. The message includes
  a check for which file holds your setup:
  [errors › Two Claude Code config files exist](https://code.claude.com/docs/en/errors#two-claude-code-config-files-exist)

  ```text
  Two Claude Code config files exist: this run uses /home/you/.claude/.config.json, not /home/you/.claude.json. The file with the higher count here is usually yours, and this prints nothing else from them: grep -c -E '"(hasCompletedOnboarding|mcpServers)"' "/home/you/.claude/.config.json" "/home/you/.claude.json". To end this: if several hosts share this home, first get every host to version 2.1.319 or later, since an older one can write a moved .config.json back. Then stop your Claude processes on every host, move aside the one you do not want, and start none until no host lists it.
  ```

  - On Windows, `The one with hasCompletedOnboarding or mcpServers in it is usually yours.` replaces the sentence with
    the `grep` command.
  - Find the file that holds your setup. On Windows, open both files and see which one has `hasCompletedOnboarding` or
    `mcpServers` in it. On other platforms, run the `grep` command from the message in your shell and see which file
    has the higher count.
  - If several hosts share this home directory, first update Claude Code on every host to the version the message
    names or later. Then stop your Claude Code processes on every host.
  - Move the file you don't want out of its folder. Move it rather than delete it, so you can put it back.
  - Don't start Claude Code on any host until no host still lists the moved file at its old path. The message stops
    once one of the two files is gone.
- The notice `Make this change again later: /home/user/.claude.json could not be updated, so it applies to this
  session only.` on stderr means a change to `~/.claude.json`, such as a sign-in or an answer to a trust prompt, wasn't
  saved to the file. Make the change again in a later session, for example by running `/login` again or answering the
  trust prompt again.
  [errors › Make this change again later](https://code.claude.com/docs/en/errors#make-this-change-again-later)
- When the file you passed to `claude remote-control --settings` has a problem, Claude Code prints
  `Error: Remote Control did not start, because sessions would skip part or all of the --settings file
  ./rc-settings.json: Invalid or malformed JSON`. Fix the problem the message names, then run your
  `claude remote-control` command again.
  [errors › Remote Control did not start because of the `--settings` file](https://code.claude.com/docs/en/errors#remote-control-did-not-start-because-of-the-settings-file)
- This message in the terminal running `claude remote-control` means that sessions won't start from the file you
  passed to `--settings` as it is now: `Session failed: Error: The settings file /path/to/settings.json has changed
  since Remote Control started, so this session did not start. Restart `claude remote-control` to use it as it is
  now.` To use the file as it is now, stop `claude remote-control` and run the same command again. To keep the settings
  Remote Control started with, put the file's contents back as they were, then run the command again if
  `claude remote-control` has exited.
  [errors › The settings file has changed since Remote Control started](https://code.claude.com/docs/en/errors#settings-file-changed-since-remote-control-started)
- After `claude plugin install`, `enable`, `disable`, or `claude plugin marketplace add` succeeds in your shell, the
  warning `<path> does not load (<cause>), so Claude Code ignores the whole file, including anything this command wrote
  there` means the command worked but the settings file the warning names has an error, so Claude Code ignores the
  whole file until you fix it. Fix the error the warning names, then run the command again if its change is no longer
  in the file. The cause in parentheses is one of two:
  [plugins/troubleshooting › `does not load (...), so Claude Code ignores the whole file`](https://code.claude.com/docs/en/plugins/troubleshooting#does-not-load-so-claude-code-ignores-the-whole-file)
  - **`its "<key>" is not valid`**: the quoted setting holds a value Claude Code doesn't accept. When more than one
    value fails, the text names the first setting and counts the others, as in
    `its "permissions" and 1 other value are not valid`.
  - **`it is not a JSON object`**: the file's top level isn't a JSON object, such as a file whose top level is an array.

## A value you set is ignored

- When you set a key and Claude Code doesn't behave as if you had, start with `/status` to see which files it
  loaded, then find your symptom. Something else is setting the same key, the file can't set that value, or the file
  didn't load.
  [settings › Troubleshoot a setting that doesn't apply](https://code.claude.com/docs/en/settings#troubleshoot-a-setting-that-doesn’t-apply)
- **A higher level sets it.** Another settings file, a `--settings` flag, or a managed source sets the key above
  yours; the settings precedence stack says which. A flag or environment variable can also override the key on its
  own, decided key by key; the key's entry on the settings reference says which one Claude Code uses, and the `env`
  entry covers a managed `env` value versus a shell export.
  [settings › A value you set is ignored](https://code.claude.com/docs/en/settings#a-value-you-set-is-ignored)
- **The file can't set that value.** `permissions.defaultMode` values `auto` and `bypassPermissions` don't take effect
  from project or local settings; set them in user or managed settings instead, or pass `--permission-mode` for one
  session.
  [settings › A value you set is ignored](https://code.claude.com/docs/en/settings#a-value-you-set-is-ignored)
- **The file is broken.** Invalid JSON or a rejected value makes Claude Code skip the file or the entry; see
  "Settings file errors and warnings" above.
  [settings › A value you set is ignored](https://code.claude.com/docs/en/settings#a-value-you-set-is-ignored)
- When a project or local settings file sets one of the OpenTelemetry exporter variables that Claude Code ignores
  there, a local interactive session shows a notice at startup. Run `/status` or `claude doctor` to see which ones
  Claude Code ignored and which turned telemetry off; both list names, never values.
  A non-interactive run with `-p` or an Agent SDK session shows no notice, so check that your collector still receives
  data after you upgrade. If it doesn't, set the variables in your user settings, managed settings, the job's
  environment, or a file you pass with `--settings`.
  [settings-reference › Variables Claude Code ignores in `env`](https://code.claude.com/docs/en/settings-reference#variables-claude-code-ignores-in-env)

## A change is lost or doesn't reach others

- When you save a choice for new sessions from inside Claude Code, such as a default model with `/model`, Claude Code
  writes it to your user settings file, `~/.claude/settings.json`. If you can't write to that file, for example
  because another tool generates it or links it to a read-only copy, the change applies to the current session and is
  gone in the next one. Set the key in the tool that generates the file, or replace the file with one you can write
  to. If you can write to the file and the change still doesn't last, check whether the change was for one session
  only or a higher level sets the same key. For the `model` key, the model-config page lists more causes. When the
  `~/.claude/settings.json` write for a model you picked fails, the switch applies to the current session but your
  default is unchanged, and the notice ends `couldn't save it as your default: ~/.claude/settings.json` followed by
  the reason: `can't be written (<code>)`, with the operating system error code, such as `EROFS`, or `isn't valid
  JSON`, where Claude Code leaves the file untouched rather than overwrite content it can't read back. A notice ending
  `couldn't confirm it was saved as your default (~/.claude/settings.json is still being written)` means the write
  hadn't finished after three seconds; it continues in the background, so check which model your next session starts
  on, or run `/model <name>` again. After a failed write, make the file writable or fix its syntax error, then switch
  again.
  [settings › A change you made in Claude Code is lost in new sessions](https://code.claude.com/docs/en/settings#a-change-you-made-in-claude-code-is-lost-in-new-sessions),
  [errors › Couldn't save it as your default](https://code.claude.com/docs/en/errors#couldnt-save-it-as-your-default)
- When your organization's default model doesn't override user selection, the first interactive launch after the admin
  changes it clears the `model` key from your user settings once, so the new default applies. It changes nothing else
  in the file, and a model you save with `/model` after that launch is kept.
  [model-config › Organization default model](https://code.claude.com/docs/en/model-config#organization-default-model)
- Managed sources reach a running session on the schedule in the managed-settings delivery table, so restart the
  session first. If `/status` then names a different source than the one your administrator changed, a
  higher-priority source applies; the managed-settings page gives the order.
  [settings › A managed change hasn't reached you](https://code.claude.com/docs/en/settings#a-managed-change-hasn’t-reached-you)
- Two things keep a key in `.claude/settings.json` from applying for everyone who clones it:
  [settings › A committed key doesn't reach teammates](https://code.claude.com/docs/en/settings#a-committed-key-doesn’t-reach-teammates)
  - **Claude Code ignores the key in a repository file.** Look for `User, local, or managed`, `User or managed`,
    `User`, `Managed`, or `Global config` in the Scope column of the settings index. Those keys never apply from the
    shared file, apart from a few that a repository file can still switch off. Each of those entries says so on its
    Scope line. `Global config` keys apply only from `~/.claude.json`.
  - **The key waits for trust.** `permissions.allow` rules, `permissions.additionalDirectories`,
    `extraKnownMarketplaces`, and most `env` values apply only after each teammate trusts the folder.
- **You chose "Yes, and don't ask again" on a permission prompt but still get prompted for the same tool.** That
  choice saved an `allow` rule to your local file, and an `allow` rule there doesn't outrank an `ask` rule from a
  project or managed file. In the VS Code extension the approval card lets you pick the destination file, including
  the project's shared file, which changes the rule for everyone; in the CLI, Claude Code writes only to your local
  file.
  [settings › Permission rules combine differently than you expected](https://code.claude.com/docs/en/settings#permission-rules-combine-differently-than-you-expected)
- **Your organization's allow rules still apply alongside yours.** That's expected: Claude Code merges
  `permissions.allow` across scopes. If your organization sets `allowManagedPermissionRulesOnly`, the key limits which
  of your own rules apply.
  [settings › Permission rules combine differently than you expected](https://code.claude.com/docs/en/settings#permission-rules-combine-differently-than-you-expected)

## Permission rule warnings and errors

- A permission rule in one of your settings files that doesn't have the shape `Tool` or `Tool(content)`, for example
  because text follows the closing parenthesis or one of the parentheses is missing, is skipped. Claude Code lists it
  in the invalid-settings dialog when an interactive session starts, and in `claude doctor` output:
  [errors › Malformed Tool(content) rule](https://code.claude.com/docs/en/errors#malformed-tool-content-rule)

  ```text
  Invalid permission rule "Bash(ls) x" was skipped: Malformed Tool(content) rule. Rules take the form Tool or Tool(content) and must end at the closing ")"; parentheses inside the content are literal
  ```

  In the settings file listed with the message, rewrite the rule so it ends at its closing parenthesis, for example
  `Bash(ls *)` in place of `Bash(ls) x`. Leave parentheses inside the content unescaped; they are literal.
- The row `⚠ Deny rule Bsh matches no tool · check for typos` below the startup banner names a deny or ask permission
  rule whose tool name Claude Code doesn't recognize, so the rule doesn't apply to the tool you meant. A deny rule
  written as `Bsh` isn't applied to Bash, and neither is one that uses the label a tool shows in the transcript
  instead of its canonical name. The row repeats the rule as you wrote it. In non-interactive mode with text output,
  Claude Code prints the warning on stderr in its longer form instead:
  `Permission deny rule "Bsh" matches no known tool — check for typos.`
  [errors › Matches no tool · check for typos](https://code.claude.com/docs/en/errors#matches-no-tool)
  - Correct the tool name in the rule, for example `Bash` in place of `Bsh`. Look up canonical names in the tools
    reference.
  - To find where the rule is defined, run `/permissions` in the session and select the rule. Its details say where
    it comes from, such as `From project local settings`, or `From CLI argument` for a `--disallowedTools` value.
  - If the details read `From enterprise managed settings`, forward the row to whoever maintains your managed
    settings, since you can't change that rule yourself.
  - In a background session or with `--output-format json` or `stream-json`, Claude Code writes the warning to the
    debug log instead of stderr. Run with `--debug` to capture it at `~/.claude/debug/<session-id>.txt`.
- Tool names containing `_` or `*` are exempt from that check, and so are the names of tools Claude Code has removed,
  such as `TaskOutput`, so a mistyped rule of either kind gets no warning.
  [permissions › Tool name wildcards](https://code.claude.com/docs/en/permissions#tool-name-wildcards)
- Claude Code found a `Write`, `NotebookEdit`, `MultiEdit`, or `Glob` permission rule with a path in one of your
  settings files, in managed settings, or in a `--allowedTools`, `--disallowedTools`, or `--settings` flag value. It
  keeps the rule and changes nothing else.
  [errors › Is not matched by file permission checks](https://code.claude.com/docs/en/errors#is-not-matched-by-file-permission-checks)
  - **Interactive session**: the full warning goes to the debug log, and a deny or ask rule of this shape also shows
    as the row `⚠ Deny rule Write(docs/**) never matches · use Edit(docs/**)` below the startup banner. An allow rule
    of this shape gets no row. To find where the rule is defined, run `/permissions` in the session and select the
    rule.
  - **Non-interactive mode with text output**: the full warning on stderr names the rule, its source in parentheses,
    and the replacement to write: `Permission deny rule (.claude/settings.json): Write(docs/**) is not matched by
    file permission checks — only Edit(path) rules are. Use Edit(docs/**) instead (Edit rules cover all file-editing
    tools).`
  - **Background session, or `--output-format json` or `stream-json`**: the full warning goes to the debug log
    instead of stderr, so machine-read output stays clean. Run with `--debug` to capture it at
    `~/.claude/debug/<session-id>.txt`.
  - Replace `Write(path)`, `NotebookEdit(path)`, and legacy `MultiEdit(path)` rules with `Edit(path)`. `Edit` rules
    cover all file-editing tools.
  - Except in `--allowedTools`, where Claude Code accepts a `Glob` rule without warning, replace `Glob(path)` rules
    with `Read(path)`.
  - Fix the rule at its source, which the full warning names in parentheses: a settings file path, or the flag itself
    for `--allowed-tools` and `--disallowed-tools`. A `claude-settings-<hash>.json` path that doesn't exist on disk
    stands for an inline `--settings` value. Fix the JSON you pass to that flag.
  - Leave bare tool-name rules such as `Write` or `Glob` alone. Claude Code matches them at the tool level and doesn't
    warn about them.
  - For a rule from managed settings, the full warning's parentheses read `managed policy settings` and the rule's
    details in `/permissions` read `From enterprise managed settings`. Forward that warning to whoever maintains your
    managed settings, since you can't clear it yourself.
- Claude Code found a `Bash` allow rule whose `*` comes before a later word that determines which command it is, such
  as `Bash(git * main)` or `Bash(git -C * status *)`, in one of your settings files, in managed settings, or in an
  `--allowedTools` or `--settings` flag value. The warning exists so you can narrow a rule whose wildcard is broader
  than you intended. Claude Code keeps the rule and changes nothing about how it matches. In non-interactive mode with
  text output, the warning on stderr names the rule and its source in parentheses; in an interactive session, the
  full warning goes to the debug log and the rule shows as the row
  `⚠ Allow rule Bash(git -C * status *) allows any option at its * · use an exact value` below the startup banner.
  To find where the rule is defined, run `/permissions` in the session and select the rule.
  [errors › Has a wildcard before the rest of the command](https://code.claude.com/docs/en/errors#has-a-wildcard-before-the-rest-of-the-command)
  - Replace the `*` before the subcommand with the exact value you mean: `Bash(git checkout main)` in place of
    `Bash(git * main)`.
  - Move every `*` after the subcommand: `Bash(git status *)` in place of `Bash(git -C * status *)`. Write one rule
    per subcommand you want to allow.
  - Fix the rule at its source, which the full warning names in parentheses: a settings file path, or the
    `--allowed-tools` flag itself. A `claude-settings-<hash>.json` path that doesn't exist on disk stands for an
    inline `--settings` value. Fix the JSON you pass to that flag.
  - For a rule from managed settings, the full warning's parentheses read `managed policy settings` and the rule's
    details in `/permissions` read `From enterprise managed settings`. Forward that warning to whoever maintains your
    managed settings, since you can't clear it yourself.
  - In a background session or with `--output-format json` or `stream-json`, Claude Code writes the warning to the
    debug log instead of stderr, so machine-read output stays clean. Run with `--debug` to capture it at
    `~/.claude/debug/<session-id>.txt`.
- You removed the whole Bash tool, for example with `--disallowedTools Bash` or with a bare `Bash` or `Bash(*)` deny
  rule in one of your settings files, on Windows with Git Bash installed, where denying Bash also turns the
  PowerShell tool off. In non-interactive mode with text output, Claude Code prints this warning on
  stderr at startup, and an interactive session writes it only to the debug log: `Denying Bash also turns off the
  PowerShell tool, so Claude has neither. To use PowerShell, set CLAUDE_CODE_USE_POWERSHELL_TOOL=1.` In a background
  session or with `--output-format json` or `stream-json`, Claude Code writes the warning to the debug log instead of
  stderr. Run with `--debug` to capture it at `~/.claude/debug/<session-id>.txt`.
  [errors › Denying Bash also turns off the PowerShell tool](https://code.claude.com/docs/en/errors#denying-bash-also-turns-off-the-powershell-tool)
  - To have Claude use PowerShell, set `CLAUDE_CODE_USE_POWERSHELL_TOOL` to `1` in your environment or in the `env`
    block of a settings file. The PowerShell tool then stays on alongside your Bash deny rule.
  - To block particular commands instead of the whole tool, replace the bare `Bash` entry with scoped rules such as
    `Bash(git push *)` in the same settings file or flag. Claude keeps the Bash tool, and the PowerShell tool stays
    off until you also set the variable or add a scoped `PowerShell` permission rule.
- The Edit or Write tool was called on a path matched by a `Read` deny rule, including creating a new file at that
  path. Both tools change content Claude has to be able to read back, so Claude Code refuses the call before any file
  access with `File is covered by a Read deny rule in your permission settings and cannot be edited.` When Claude Code
  refuses the Write tool, the message ends `and cannot be written` instead. If Claude should be able to change the
  file, remove or narrow the `Read` deny rule in `/permissions` or in settings. If the file must stay untouched, keep
  the rule and add an `Edit` deny rule for the same path to block the NotebookEdit tool too.
  [errors › File is covered by a Read deny rule](https://code.claude.com/docs/en/errors#file-is-covered-by-a-read-deny-rule)
- Claude Code found `permissions.allow` rules or `permissions.additionalDirectories` entries in the project's
  `.claude/settings.json` or `.claude/settings.local.json` and didn't apply them, because the workspace has not been
  trusted; `deny` and `ask` rules aren't affected. The message reads `Ignoring 2 permissions.allow entries from
  .claude/settings.local.json: this workspace has not been trusted. Run Claude Code interactively here once and accept
  the trust dialog, or set projects["/Users/you/project"].hasTrustDialogAccepted: true in /Users/you/.claude.json.`
  The count, the setting name, and the file named in the message vary with your configuration. Run `claude` in the
  directory and accept the trust dialog (in non-interactive mode with `-p` no dialog is shown, so set the
  `hasTrustDialogAccepted` entry in `~/.claude.json` using the exact `projects` key the message prints).
  [errors › Workspace has not been trusted](https://code.claude.com/docs/en/errors#workspace-has-not-been-trusted)
- When you start or restart a background session in a directory you haven't trusted and the trust dialog can't appear,
  Claude Code doesn't start the session: `Workspace not trusted. Run `claude` in /path/to/project once and accept the
  trust prompt, then retry.` Two variants name a different cause. `The home directory is trusted one session at a
  time` means the session's directory is your home directory, where Claude Code never saves trust, so accepting the
  dialog there in an earlier session doesn't count; run the command from a terminal in your home directory so the
  dialog can appear, or start the session from a project directory instead. `<path> could not be resolved on disk`
  means Claude Code couldn't find the session's directory on disk; recreate the directory, or start a new session from
  a directory that exists. For the main message, run `claude` in the directory it names, accept the trust dialog, and
  run the command again.
  [errors › Workspace not trusted when dispatching a background session](https://code.claude.com/docs/en/errors#workspace-not-trusted-when-dispatching-a-background-session)
- Claude Code checks a path against the permission rules, then confirms the resolution again when the tool opens the
  file or starts the search, and refuses with a message in the tool result when it can't confirm it. Two refusals
  concern `Read` deny rules. `a path one of its Read deny rules is written through changed while the search was being
  prepared. Retry.` means a `Read` deny rule for the search names a path that passes through a symlink and that link
  changed while Claude Code prepared the search. `ripgrep was found only by name on PATH, and a search outside the
  working directory cannot apply your Read deny rules in that configuration` means Claude Code couldn't resolve the
  `rg` binary to an absolute path, so it refuses searches outside the working directory rather than run one your deny
  rules don't cover; install ripgrep with your package manager so `rg` resolves to an absolute path on `PATH`, or keep
  searches under the working directory. Usually the refused operation needs nothing from you: it doesn't run, and
  Claude receives the message. If a symlink refusal repeats on one path, find what keeps rewriting the link, such as a
  build tool or file watcher, or ask Claude to use the file's resolved path.
  [errors › Refusing to read, write, or search a path](https://code.claude.com/docs/en/errors#refusing-after-a-symlink-changed)
- Each of the other path refusals names its reason:
  [errors › Refusing to read, write, or search a path](https://code.claude.com/docs/en/errors#refusing-after-a-symlink-changed)
  - `its symlink resolution changed after permission was checked`: a symlink along the path, or at a Grep or Glob
    search root, was replaced between the permission check and the operation. In a read refusal, the parenthesized
    phrase names which comparison failed.
  - `its parent-directory symlink resolution changed after permission was checked`: a directory the write path passes
    through no longer resolves to the approved location.
  - `where it leads on disk could not be determined (a link on the way could not be examined, or the links do not
    resolve)`: Claude Code couldn't follow the path to a final location on disk, for example because symlinks on it
    form a loop.
  - `Refusing to write through symlink: <path>. Resolve the symlink and pass the real target path explicitly.`: a
    symbolic link sits at the requested write location, caught when another writer opens the file, such as a write to
    a symlinked `.mcp.json`.
  - `it could not be opened (EACCES) — it is unreadable, or is being replaced concurrently.`: the search root exists
    but couldn't be opened; the parenthesized code is the operating system error.
  - `its permission check expired before it ran (too many concurrent file operations). Retry.`: Claude Code evicted
    the approval record under many simultaneous file operations before the tool used it; retrying runs a fresh
    permission check.
- When `permissions.blockWritesOutsideWorkingDirectories` is on and the path Claude tries to write is outside the
  session's working directories, Claude Code refuses the write in every permission mode:
  [errors › Setting blocks writes outside the working directories](https://code.claude.com/docs/en/errors#setting-blocks-writes-outside-the-working-directories)

  ```text
  <path> is outside <dirs>; the permissions.blockWritesOutsideWorkingDirectories setting blocks writes outside the working directories. Ask the user to add the directory with /add-dir, or to remove that setting and restart Claude Code.
  ```

  - The refusal can also read: `<path>: Writes outside the working directories are blocked
    (permissions.blockWritesOutsideWorkingDirectories). Add the directory with /add-dir, or remove that setting and
    restart Claude Code.`
  - If Claude shouldn't write there, do nothing.
  - To let Claude write to an existing directory that contains the path, run `/add-dir <directory>` at the Claude Code
    prompt, or pass `--add-dir <directory>` when you start Claude Code. To keep a directory writable in every session,
    list it under `permissions.additionalDirectories` in your user or managed settings.
  - If the path is a Claude Code settings file, such as `~/.claude/settings.json`, edit it yourself. Adding its
    directory with `/add-dir` doesn't help, because Claude Code then refuses the write as a settings file.
  - To turn `permissions.blockWritesOutsideWorkingDirectories` off, remove it from every settings file that sets it,
    then restart Claude Code.
  - If none of your settings files has `permissions.blockWritesOutsideWorkingDirectories`, it can come from
    `--settings` or from a host application. Claude Code also refuses these writes while it can't read `permissions` in
    your managed settings. Ask whoever launches or manages the session.
- When `permissions.blockWritesOutsideWorkingDirectories` is on and Claude Code treats the file Claude tries to write
  as one of its settings files, the tool call fails:
  [errors › Writes to Claude Code settings files are blocked](https://code.claude.com/docs/en/errors#writes-to-claude-code-settings-files-are-blocked)

  ```text
  <path>: Writes to Claude Code settings files are blocked while permissions.blockWritesOutsideWorkingDirectories is on, because a settings file can lift that block. While a managed settings folder cannot be resolved, any .json file counts as one.
  ```

  - To change a setting, edit the settings file yourself.
  - To let Claude edit settings files again, remove `permissions.blockWritesOutsideWorkingDirectories` from every
    settings file that sets it, then restart Claude Code.
  - If the file isn't one of your settings files, find it among the other files Claude Code treats as settings files.
    For a file you passed to `--agents` or `--mcp-config`, edit it yourself.
  - For the stored copy of server-managed settings and the files kept with it, ask an Owner to change the setting in
    server-managed settings.
  - For any `.json` file, while Claude Code can't work out where the `managed-settings.d/` folder leads, ask your
    administrator to check that folder.
- If Claude has no `EnterWorktree` or `ExitWorktree` tool when you ask it to work in a worktree, check whether
  `permissions.blockWritesOutsideWorkingDirectories` is on. Once the key is on, Claude Code removes both worktree tools
  or refuses calls to them.
  [worktrees › Claude has no `EnterWorktree` tool](https://code.claude.com/docs/en/worktrees#claude-has-no-enterworktree-tool)
  - You can keep working in worktrees while the key is on. In an interactive session, start the session in a worktree
    with `claude --worktree`.
  - Claude Code refuses a background session's edits in your main checkout until the session calls `EnterWorktree`,
    which it doesn't have. Any of these lets the session edit: start it with `claude --bg --worktree`; set
    `worktree.bgIsolation` to `"none"`; or have Claude edit in a worktree made with `git worktree add` under the
    directory the session started in.
  - To get the tools back, run `/status` in the session to list the setting sources it loaded, and remove the key from
    every file that sets it. Then restart Claude Code. If managed settings set the key, ask your administrator whether
    the policy should change.
- The tool you passed to `--permission-prompt-tool` returned an answer Claude Code couldn't read, so the tool call
  waiting on it didn't run, even if the answer allowed the call: `Permission prompt tool returned an invalid result.
  Expected a single text block param with type="text" and a string text value.`
  [errors › Permission prompt tool returned an invalid result](https://code.claude.com/docs/en/errors#permission-prompt-tool-returned-an-invalid-result)
  - Return one text block whose text is `{"behavior": "allow"}` or `{"behavior": "deny", "message": "<reason>"}`. To
    change the input, add `updatedInput` to the `allow` object.
  - Return no `structuredContent`, which your MCP SDK may add on its own. For example, register the tool with
    `structured_output=False` for `FastMCP` or `MCPServer` from `mcp.server`; with `output_schema=None` and return a
    string for `FastMCP` from `fastmcp`; without `outputSchema` in the MCP TypeScript SDK.
  - If the error comes only with inputs of about 40 KB or more, don't copy the input into `updatedInput` or a deny's
    `message`. To change an input that large, raise your prompt tool's output limit.

- If Claude can't fetch any page, run `/status` in a terminal or VS Code session. If `Organization configuration` lists
  `HIPAA`, WebFetch is off. If `Organization policy` says that the policy didn't load and names web fetch, follow any
  fix the line names: WebFetch becomes available again without a restart once a policy that allows it loads. If neither
  shows, look for `WebFetch` under `deny` in a settings file, or `CLAUDE_CODE_DISABLE_WEB_FETCH` set to `1`.
  [tools-reference › Find out why WebFetch is unavailable](https://code.claude.com/docs/en/tools-reference#webfetch-availability)
- For a `WebFetch` fetch that's blocked or denied, or a permission prompt you didn't expect or didn't get:
  [tools-reference › Fix unexpected WebFetch prompts and denials](https://code.claude.com/docs/en/tools-reference#fix-unexpected-webfetch-prompts-and-denials)

  | Symptom | Fix |
  | :- | :- |
  | A fetch fails for a domain you allowed | The URL also has to pass the [WebFetch domain safety check](https://code.claude.com/docs/en/data-usage#webfetch-domain-safety-check), unless you turn the check off with [`skipWebFetchPreflight`](https://code.claude.com/docs/en/settings-reference#skipwebfetchpreflight). See [WebFetch domain safety check failed](https://code.claude.com/docs/en/errors#webfetch-domain-safety-check-failed). |
  | In auto mode, a fetch is blocked and you see no prompt | Add an allow rule for the domain. If the classifier blocked the fetch, you can also open `/permissions` in the terminal and [approve the fetch](https://code.claude.com/docs/en/auto-mode-config#review-denials) under the **Recently blocked** tab so Claude can retry. |
  | In `claude -p` or the Agent SDK, a fetch is denied | These runs [start in Manual mode](https://code.claude.com/docs/en/permission-modes#which-mode-a-non-interactive-run-starts-in), and a call that needs approval is denied. Add an allow rule or start in auto mode. |
  | A rule in your own settings file has no effect | If your organization sets [`allowManagedPermissionRulesOnly`](https://code.claude.com/docs/en/settings-reference#allowmanagedpermissionrulesonly), Claude Code ignores the rule for `WebFetch` calls. Ask your administrator to add it to managed settings. |
  | Permission prompts continue after you add the domain to the sandbox's [`allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains) | That list doesn't approve fetches, so add a WebFetch allow rule |
  | No prompt for a domain you didn't allow | Claude Code skips the prompt for a built-in set of preapproved documentation domains, and in `auto` and `bypassPermissions` modes. To require the prompt anyway, add an `ask` rule for the domain. Sandboxed Bash commands don't inherit the preapproved set. |

## Managed settings: dropped entries and errors

- If your managed settings file, MDM profile, registry value, or server-managed payload fails schema validation,
  Claude Code first skips each individual entry it can repair, such as one invalid permission rule, and warns about
  each one. Claude Code then drops any value that still fails, unless the value belongs to one of the keys that fail
  closed.
  [managed-settings › Find entries Claude Code dropped](https://code.claude.com/docs/en/managed-settings#find-entries-claude-code-dropped)
- Claude Code is stricter with the `managedSettings` a `policyHelper` emits: it makes the same entry repairs, but any
  schema violation that survives fails the whole helper run, and at startup Claude Code refuses to start, the same as
  for a helper that exits non-zero.
  [managed-settings › Find entries Claude Code dropped](https://code.claude.com/docs/en/managed-settings#find-entries-claude-code-dropped)
- When a managed settings file, drop-in file, MDM plist, or HKLM registry value is present but can't be parsed as a
  JSON object, Claude Code exits with code 1 at startup instead of running without the policy the document carries,
  even when another admin source delivers a valid policy. The line names the failed source before the message:
  [managed-settings › Find entries Claude Code dropped](https://code.claude.com/docs/en/managed-settings#find-entries-claude-code-dropped),
  [errors › Managed settings document could not be parsed](https://code.claude.com/docs/en/errors#managed-settings-document-could-not-be-parsed)

  ```text
  /Library/Application Support/ClaudeCode/managed-settings.json: Managed settings document could not be parsed as a JSON object; none of its settings are in effect. Fix or remove it.
  ```

  The source named is the path of the `managed-settings.json` file or a drop-in file under `managed-settings.d`, the
  macOS managed preferences profile (`per-user managed preferences` or `device-level managed preferences`), or the
  Windows registry value `Registry: HKLM\SOFTWARE\Policies\ClaudeCode\Settings`. Each source fails this way when:

  - **Managed settings file or drop-in file**: the file isn't valid JSON, or its top level isn't an object
  - **MDM plist**: macOS's `plutil` reports the plist malformed, or its converted content isn't a JSON object
  - **HKLM registry value**: the `Settings` value isn't a string, is empty, or doesn't hold a JSON object

  You see this error in interactive sessions, `claude -p`, Agent SDK sessions, background sessions, and most
  subcommands, `claude doctor` included. The refusal fails closed on purpose: settings in a document Claude Code can't
  parse can't be enforced, and starting anyway would run sessions without the organization's controls. A schema
  problem in a parseable document doesn't produce this error. If you administer the machine, fix the named document so
  it parses as a JSON object, or remove the file, profile, or registry value. If you don't, ask your administrator to
  fix the deployed document. Nothing in your own settings files causes or clears this error. When a
  `managed-settings.d/` directory exists but can't be listed, Claude Code reports
  `Managed settings drop-in directory could not be read:` followed by the underlying error instead.
- Three source states don't cause that refusal: an absent file, profile, or registry value isn't a failure (Claude
  Code runs without that source); an empty managed settings file counts as `{}`; a malformed value in the
  user-writable HKCU registry key never blocks launch, and Claude Code reports it as a notice in `/status` and
  `claude doctor` instead.
  [managed-settings › Find entries Claude Code dropped](https://code.claude.com/docs/en/managed-settings#find-entries-claude-code-dropped)
- If a managed settings file, drop-in file, `managed-settings.d/` directory, or MDM profile exists but can't be read and
  no admin source supplies a policy, sessions exit unless access was denied. If the operating system denied the read,
  for example on a root-only file, every session starts without that source's policies; `/status` and `claude doctor`
  record the failure, and a run with `-p` also prints it to stderr. For any other read failure, such as an I/O error,
  every session exits at startup with a message to contact an administrator:
  [managed-settings › Find entries Claude Code dropped](https://code.claude.com/docs/en/managed-settings#find-entries-claude-code-dropped),
  [errors › Unable to read managed policy settings](https://code.claude.com/docs/en/errors#unable-to-read-managed-policy-settings)

  ```text
  Unable to read managed policy settings.
  This machine may require organization login enforcement, but the policy file failed to load.
  Contact your administrator.

  Detail: <source>: <reason>
  ```

  In the same state, sign-in flows, API requests from a session that is already running, and the `claude gateway`
  server are refused with a variant of the first line that names `allowedProviders`. For a source that can't be
  parsed, Claude Code exits with a different message naming the source.
  - If the message says `Reading them timed out` or `The read did not finish`, try again, and contact your
    administrator if it keeps happening. On macOS, you can see a timeout such as `plutil timed out after 5 seconds`
    with a valid managed preferences profile.
  - Otherwise, if you administer the machine, fix the problem the `Detail:` line names so the deployed source can be
    read, or remove the source. If you don't, send the message to your administrator.
- To find a dropped entry, look in one of three places: interactive sessions show a dialog at startup listing the
  invalid entries; non-interactive runs with `-p` print a summary to stderr; `claude doctor` lists each invalid entry
  with its source and field.
  [managed-settings › Find entries Claude Code dropped](https://code.claude.com/docs/en/managed-settings#find-entries-claude-code-dropped)
- When a managed source sets a top-level key that has a single restrictive value, such as
  `allowManagedPermissionRulesOnly`, `disableAutoMode`, or `skipDangerousModePermissionPrompt`, to something Claude
  Code can't read, the key reads as that value until you fix it. The report says the key `was present but invalid`
  and names the value Claude Code treats it as. For a key inside `sandbox`, see the `sandbox` bullets below.
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)
  - These cases don't fail closed:
    - A `null` removes the key.
    - For every other Boolean key the rule covers (`disableAllHooks` being the exception), the string `"true"` or
      `"false"` reads as that Boolean, with a notice in `/status` asking you to drop the quotes.
- Claude Code repairs the `permissions`, `autoMode`, `worktree`, and `attribution` blocks per field instead of
  dropping them whole:
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)
  - A lock inside one, such as `permissions.disableBypassPermissionsMode`, reads as its restrictive value.
  - An invalid `permissions.defaultMode` reads as `default`.
  - While a `deny` or `ask` list in `permissions` can't be read at all, Claude Code withholds `allow` and
    `additionalDirectories`, so the grants never apply without the restrictions written beside them. The report names
    each withheld grant and the list that couldn't be read.
  - In `autoMode`, a `soft_deny` or `hard_deny` list that can't be read, or that lost an invalid entry, withholds
    `allow` and `environment` the same way.
- These keys have their own fallback:
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)

  | Field | Behavior when present but invalid |
  | :- | :- |
  | `allowedMcpServers` | Enforced as an empty allowlist until the value is fixed, so no MCP servers that users add are admitted. Servers your organization delivers through [`managedMcpServers`](https://code.claude.com/docs/en/settings-reference#managedmcpservers) still load, and `managed-mcp.json` servers load per [Servers that skip the allowlist check](https://code.claude.com/docs/en/managed-mcp#servers-that-skip-the-allowlist-check). An individual invalid entry is stripped and the valid subset is enforced. |
  | [`allowedProviders`](https://code.claude.com/docs/en/settings-reference#allowedproviders) | Enforced as an empty allowlist until the value is fixed, so every API provider is refused and Claude Code doesn't start on the machine. If only an individual entry isn't a known provider name, Claude Code drops and reports that entry and enforces the rest. |
  | `allowedChannelPlugins` | Claude Code enforces an empty allowlist until you fix the value, so no channel plugin passed to `--channels` is admitted. If only an individual entry is invalid, it strips that entry and enforces the rest. |
  | `strictKnownMarketplaces` | Enforced as an empty allowlist until the value is fixed, so no [marketplace source](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install) is admitted. An individual entry that is invalid or can't be enforced, such as a `hostPattern` regex that doesn't compile, is stripped and the valid subset is enforced. |
  | `availableModels` | Enforced as an empty allowlist until fixed, so only the Default model is available; a non-string entry is stripped and the valid subset enforced. |
  | [`availableModelsMatch`](https://code.claude.com/docs/en/settings-reference#availablemodelsmatch) | Treated as `exact` until the value is fixed. |
  | [`allowedAdminConsoleOrgUUIDs`](https://code.claude.com/docs/en/settings-reference#allowedadminconsoleorguuids) | Treated as an empty list until the value is fixed. |
  | `forceLoginOrgUUID` | No organization is permitted to log in until the value is fixed. |
  | `gatewayInternalNetworks` | When the invalid value comes from the highest managed source on the machine, `/login` refuses new [cloud gateway](https://code.claude.com/docs/en/claude-apps-gateway#allow-a-gateway-on-public-address-space-you-own) sign-ins on that machine until the value is fixed. |
  | `crossSessionInbound` | Treated as `refuse`, the most restrictive value, so inbound [cross-session messages](https://code.claude.com/docs/en/cross-session-messaging#control-inbound-messages) are refused until the value is fixed. The developer sees [a warning](https://code.claude.com/docs/en/errors#crosssessioninbound-must-be-one-of-accept-hold-refuse). |
  | `deniedMcpServers` | An individual invalid entry is stripped and the valid subset is enforced. A wholly invalid value is dropped with a warning, since denying every server would block servers the policy never named. |
  | [`deniedModels`](https://code.claude.com/docs/en/settings-reference#deniedmodels) | A non-string entry is stripped and the rest of the list is enforced. A wholly invalid value is dropped with a warning and blocks no models until it is fixed. |
  | `blockedMarketplaces` | An individual invalid entry is stripped and the valid subset is enforced. An entry that parses but can never match, such as a `hostPattern` regex that doesn't compile, is kept with a warning. It blocks nothing until fixed, but [marketplace restrictions](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install) stay active. A wholly invalid value is dropped with a warning, since blocking every marketplace would block sources the policy never named. |
  | `enabledPlugins` | An invalid entry is dropped with a warning and the other entries stay enforced. A value that isn't a map of plugin IDs, or whose every entry is invalid, is dropped whole with a warning. |

- Outside managed settings, an unrecognised `crossSessionInbound` value in a user, project, local, or `--settings` file
  makes Claude Code hold inbound messages while the value is present, even when a source that takes precedence sets
  `accept`; a `refuse` that another source sets still applies. Fix or remove the value to clear the hold.
  [settings-reference › `crossSessionInbound`](https://code.claude.com/docs/en/settings-reference#crosssessioninbound)
- `requiredMinimumVersion` and `requiredMaximumVersion` fail open by design: an invalid value is dropped rather than
  enforced.
  [managed-settings › Keys that fail closed](https://code.claude.com/docs/en/managed-settings#keys-that-fail-closed)
- When one value in your managed `sandbox` block is invalid, Claude Code doesn't drop the whole block, because it
  validates each field on its own. The warning for an invalid field names the field and tells you what happens to it,
  which depends on what the field controls:
  [managed-settings › Invalid values inside `sandbox`](https://code.claude.com/docs/en/managed-settings#invalid-values-inside-sandbox)
  - If you set a Boolean key to a quoted `"true"` or `"false"`, the value counts as that Boolean. Instead of a warning,
    `/status` shows a notice asking you to remove the quotes.
  - If `failIfUnavailable` is invalid, Claude Code drops the value rather than treating it as `true`, so an unreadable
    value never stops sessions from starting across your fleet.
  - Claude Code treats every other invalid Boolean as the value that keeps the sandbox strictest until you fix it. A
    key that turns the sandbox or one of its restrictions on, such as `enabled` or
    `network.allowManagedDomainsOnly`, counts as `true`. A key that loosens it, such as `allowUnsandboxedCommands`,
    counts as `false`.
  - In a list outside `credentials`, such as `excludedCommands` or `network.allowedDomains`, Claude Code drops an
    invalid entry and keeps the rest of the list. A list that isn't an array, or that has no valid entry, doesn't
    apply at all.
  - While `network.deniedDomains` or any entry in it is invalid, Claude Code also withholds `network.allowedDomains`,
    so the managed allowlist grants nothing until you fix the deny list.
  - While `filesystem.denyRead`, `filesystem.denyWrite`, or any entry in either is invalid, Claude Code also withholds
    both `filesystem.allowRead` and `filesystem.allowWrite` until you fix the deny list.
- For server-managed settings, when part of a payload fails schema validation, Claude Code surfaces a validation
  error and applies every remaining valid setting. Server-managed delivery adds these behaviors:
  [server-managed-settings › Invalid entries in delivered settings](https://code.claude.com/docs/en/server-managed-settings#invalid-entries-in-delivered-settings)
  - A startup that runs on the cache at `~/.claude/remote-settings.json` treats invalid entries the way the fetch that
    wrote the cache did: entries that failed validation stay dropped, keys that fail closed keep their stricter
    values, and an invalid `cleanupPeriodDays` or `desktopSessionCleanupPeriodDays` value stays in the cached copy and
    is never applied.
  - Claude Code applies nothing from a payload and leaves the cache unchanged when every setting in the payload fails
    validation, none of them falls back to a stricter value, and the payload holds a key other than those two
    retention keys. The startup notice, `/status`, and `claude doctor` then report the failed load with the cause
    `no setting in the server response could be applied as written`, which means the server answered but none of the
    settings it returned passed validation; ask your administrator to correct the settings on the server. That entry
    says which policy the session runs on. Clients that enforce fail-closed startup exit at startup instead. If startup
    stops with a message that your organization requires its settings `before a session can start`, see the
    `Claude Code couldn't load your organization's settings` bullet below.
    [errors › Remote managed settings failed to load](https://code.claude.com/docs/en/errors#remote-managed-settings-failed-to-load),
    [server-managed-settings › Invalid entries in delivered settings](https://code.claude.com/docs/en/server-managed-settings#invalid-entries-in-delivered-settings)
  - The security approval dialog evaluates the salvaged payload, so a stripped invalid entry is never presented for
    approval and never executes.
- To debug server-managed delivery issues, run `claude --debug-file <path>` and search the log for `Remote settings`.
  Validate a payload change with `claude doctor` on a test machine before rolling it out to the organization.
  [server-managed-settings › Invalid entries in delivered settings](https://code.claude.com/docs/en/server-managed-settings#invalid-entries-in-delivered-settings)
- `cleanupPeriodDays` is a whole number of days with a minimum of `1` and a default of `30`; setting `0` fails
  validation, so pick a large value such as `3650` for long retention.
  [settings-reference › `cleanupPeriodDays`](https://code.claude.com/docs/en/settings-reference#cleanupperioddays)
- When `forceRemoteSettingsRefresh` is `true` and the server-managed settings fetch fails, the session's last output
  includes `Your organization requires remote managed settings to load, but they could not be loaded.`
  [self-hosted-environments-configuration › Stop sessions that fail to fetch server-managed settings](https://code.claude.com/docs/en/self-hosted-environments-configuration#stop-sessions-that-fail-to-fetch-server-managed-settings)
- Claude Code shows `Remote managed settings failed to load` in interactive sessions and in Claude Desktop's Code tab
  when your session is eligible for server-managed settings but Claude Code couldn't fetch them or couldn't apply
  what the server returned. The parenthesized cause names what failed, such as `network error`,
  `request timed out`, or `authentication rejected (401)`. The rest of the line says which policy the
  session runs on: with settings cached from an earlier successful fetch, Claude Code runs the session on that cached
  policy, except the withheld environment variables, and the line reads `using cached policy`; with no cached settings
  to apply, Claude Code runs the session without server-managed settings, and the line reads
  `no remote policy applied`, for example when the machine hasn't fetched settings yet, or last fetched them more than
  24 hours ago.
  [errors › Remote managed settings failed to load](https://code.claude.com/docs/en/errors#remote-managed-settings-failed-to-load)
  - Act on the cause the message names: for a network cause, check that this machine can reach `api.anthropic.com`;
    for an authentication cause, check your sign-in with `/status`.
  - Run `/status` or `claude doctor` for the full diagnostic.
  - In Claude Desktop's Code tab, the warning appears as a line in the conversation when you send a message, and a new
    line appears when the state of the fetch changes. Three related messages appear the same way:
    - `Remote managed settings are still loading`: the fetch was still running when the session went ahead.
    - `Remote managed settings did not load`: the fetch ended without an answer.
    - `Remote managed settings have now loaded`: the settings loaded after one of these warnings, and the rest of the
      line says whether a remote policy applies.
- Claude Code shows this in place of a session when your organization's settings, including its server-managed
  settings, have to load first and Claude Code couldn't load them. For example:
  [errors › Claude Code couldn't load your organization's settings](https://code.claude.com/docs/en/errors#couldnt-load-your-organizations-settings)

  ```text
  Claude Code couldn't reach Anthropic to load your organization's settings (could not connect). <Organization name> requires them before a session can start.
  ```

  - If the message is in a dialog titled `Claude Code can't start this session yet`, the dialog closes and the session
    starts as soon as the settings load. In non-interactive mode and in background sessions, Claude Code prints the
    message and exits with status 1 instead.
  - **`could not connect`, or `the reply came from a network proxy, not Anthropic`**: check your network connection,
    and on a corporate network ask IT to allow HTTPS to `api.anthropic.com/api/claude_code/policy_limits` and
    `api.anthropic.com/api/claude_code/settings`. Then select **Retry now**, or run your command again.
  - **`timed out`, `Anthropic returned an error`, or `Anthropic asked it to retry shortly`**: let the dialog retry, or
    run your command again later. Check status.anthropic.com if it keeps happening.
  - **`still loading`, or `couldn't verify your sign-in with Anthropic yet`**: let the dialog retry, or run your
    command again. If the sign-in message keeps coming back, sign in again by running `claude auth login` in your
    shell.
  - **`Your Claude session has expired`**: the sign-in stored on this machine is no longer valid, so retrying won't
    help. In the dialog, select **Sign in again** to close Claude Code; then, in your shell, run `claude auth login`,
    which works even while sessions can't start.
  - **`none of the settings the server returned could be applied as written`**: ask your administrator to correct the
    organization's server-managed settings, then retry.
- Declining the security approval dialog for server-managed settings that need your approval makes Claude Code exit
  without applying them, with `Managed settings were not approved; exiting without applying them.` Start Claude Code
  again and approve the dialog to continue under your organization's settings. A declined dialog isn't remembered, so
  it appears again at the next start. If you're unsure about a setting the dialog lists, ask whoever maintains your
  organization's managed settings before approving.
  [errors › Managed settings were not approved](https://code.claude.com/docs/en/errors#managed-settings-were-not-approved)
- A `claude plugin` command can't show the security approval dialog when it can't read from the keyboard, which
  happens when you pipe or redirect its input and, on macOS and Linux, it also can't open `/dev/tty`. The command stops
  before making any changes and prints `Your organization's managed settings need your approval, which couldn't be
  asked for here. Run `claude` in a terminal and approve them, then run this command again.` Run `claude` in a
  terminal and approve the settings if the dialog appears, then run the same `claude plugin` command again. Claude
  Code keeps the approval and the approved settings in your configuration directory. If the command that stopped ran as
  another user or with `CLAUDE_CONFIG_DIR` set, run `claude` the same way so that both use the same directory.
  [errors › Managed settings need your approval](https://code.claude.com/docs/en/errors#managed-settings-need-your-approval)
- When your organization's managed settings block the model the Default option resolves to and every model it could
  step down to, a session that would start on the Default option exits at startup instead of running a blocked model.
  Which message you see depends on the setting that blocks it. When a `deniedModels` list blocks it:
  [errors › Managed settings block the default model](https://code.claude.com/docs/en/errors#managed-settings-block-the-default-model)

  ```text
  Claude Code can't start: your organization's managed settings block the default model (claude-opus-5-5) in "deniedModels", and none of the models they allow can be used as the default instead. Ask your administrator to update "deniedModels" or "availableModels".
  ```

  When an `availableModels` list with `availableModelsMatch` set to `"exact"` omits it:

  ```text
  Claude Code can't start: your organization allows only the models listed in "availableModels", and none of them can be used as the default model (claude-opus-5-5 isn't listed). Ask your administrator to update "availableModels".
  ```

  If you administer the settings, add a model your users can run to `availableModels`, or narrow the `deniedModels`
  entries that block every fallback. If you don't administer them, send the message to your administrator. Your own
  settings files can't widen a managed `availableModels` or `deniedModels` list.
- When managed settings exclude the model that `--model`, `ANTHROPIC_MODEL`, or the `model` setting named, or your
  organization admin disabled it in the claude.ai admin console, startup shows `Model "<name>" is restricted by your
  organization's settings. Using <model> instead.` The same notice can appear mid-session after an admin disables the
  model the session is running on. Typing `/model <name>` for a restricted model is rejected and the session keeps its
  model: `Model '<name>' is restricted by your organization's settings. Run /model to choose a different model.` for
  an admin-console restriction, or `Model '<name>' is not available. Your organization restricts model selection.` for
  one managed settings set through `availableModels` or `deniedModels`. A family alias (`opus`, `sonnet`, `haiku`,
  `fable`) asks for the family: on the Anthropic API and on Claude Platform on AWS, a restricted alias resolves to the
  newest version your organization permits, and `/model <alias>` is rejected only when every version is restricted.
  Run `/model` to pick an allowed model (restricted models are hidden from the picker), remove or update the
  restricted value from the `--model` flag, `ANTHROPIC_MODEL` or the `model` field of a settings file so the notice
  doesn't recur, or ask your administrator to enable the model.
  [errors › Model is restricted by your organization's settings](https://code.claude.com/docs/en/errors#model-is-restricted-by-your-organizations-settings)
- Choosing the Default model, in the `/model` picker or with `/model default`, is refused when managed settings block
  it, and the session keeps its current model: `Can't switch to the default model: your organization's managed
  settings block it (<model>) in "deniedModels", and none of the models they allow can be used as the default
  instead.` The wording after the colon names the cause: a managed `deniedModels` list blocks the model the Default
  option resolves to; a managed `availableModels` allowlist with `availableModelsMatch` set to `"exact"` leaves it out
  (`your organization allows only the models listed in "availableModels"`); or Claude Code couldn't read the managed
  settings to check, which it refuses rather than apply unchecked. For the first two, run `/model` and pick an allowed
  model by name, or ask your administrator to update the managed setting the message names. For the `couldn't read`
  wording, restart Claude Code and, if it persists, ask your administrator to check the managed settings.
  [errors › Can't switch to the default model](https://code.claude.com/docs/en/errors#cant-switch-to-the-default-model)
- When managed settings set an `allowedProviders` list and the session's API provider isn't on it, or the session uses
  an endpoint that isn't pinned the way that entry requires, Claude Code refuses at startup, before a login, or when
  the session next contacts the API. The message begins `Your organization's managed settings allow Claude Code to
  use:` followed by the permitted providers. An empty list reads `allow Claude Code to use no API provider at all
  (allowedProviders is an empty list), so it cannot start on this machine`, and a list of only unrecognized entries
  reads `(allowedProviders lists only unrecognized entries)` instead. Follow the message's `To continue:` steps; if
  you administer the settings, its `Admins:` lines name the entry to add or the value to pin, and the
  `allowedProviders` entry says which source's `env` block can pin it.
  [errors › Managed settings don't allow this API provider](https://code.claude.com/docs/en/errors#managed-settings-dont-allow-this-api-provider)
- When a managed source sets `forceLoginMethod` to `"gateway"` or sets `forceLoginGatewayUrl`, Claude Code accepts only
  the Claude apps gateway sign-in unless you select a cloud provider through a variable such as
  `CLAUDE_CODE_USE_BEDROCK`. Model requests then fail with `Not signed in to the Cloud gateway — run /login.` when the
  session has no gateway sign-in; run `/login` and complete the sign-in on the **Cloud gateway** screen. If the machine
  also holds an Anthropic-issued credential (an `ANTHROPIC_API_KEY` or `ANTHROPIC_AUTH_TOKEN` variable, an
  `apiKeyHelper` setting, or an API key saved by an earlier Claude Console login) and the managed settings set
  `forceLoginMethod` or `forceLoginOrgUUID`, Claude Code exits at startup with `Administrator policy requires a Cloud
  gateway sign-in on this machine`, naming the credential, where it's set, and the step that removes it. Follow that
  step. If the machine shouldn't require the gateway, ask the administrator to remove `forceLoginMethod` and
  `forceLoginGatewayUrl` from its managed settings.
  [errors › Administrator policy requires a Cloud gateway sign-in](https://code.claude.com/docs/en/errors#administrator-policy-requires-a-cloud-gateway-sign-in)
- Under a managed `allowManagedReadPathsOnly` or `allowManagedDomainsOnly`, the warning `sandbox.filesystem.allowRead
  is ignored — managed settings set allowManagedReadPathsOnly, so only allowRead paths from managed settings are
  honored. The 3 entries in /home/you/.claude/settings.json will NOT apply` appears in `/status` and `claude doctor`:
  the `allowRead` or `allowedDomains` entries in the file it names don't apply. For the network lock, the warning names
  `sandbox.network.allowedDomains` and `allowManagedDomainsOnly`, and says `only allowed domains (and WebFetch domain
  rules) from managed settings are honored`. You don't have to act on it. If you need those paths or domains, ask your
  administrator to add them to managed settings; the warning stays until you also remove the entries from the named
  file. For a file you share, such as a project's `.claude/settings.json`, you can leave the entries in for teammates
  without the lock and leave the warning showing.
  [errors › Sandbox allow entries are ignored under a managed lock](https://code.claude.com/docs/en/errors#sandbox-allow-entries-are-ignored-under-a-managed-lock)

## Auto mode denials

- When the model that auto mode uses to classify actions couldn't produce a decision, auto mode doesn't approve the
  action automatically. When the classifier model is unavailable, the message is `<model> is temporarily unavailable, so
  auto mode cannot determine the safety of <tool> right now. Wait a moment and then try this action again.`
  [errors › Auto mode cannot determine the safety of an action](https://code.claude.com/docs/en/errors#auto-mode-cannot-determine-the-safety-of-an-action)
  - In an interactive session, a dim `Not run · auto mode's check had no usable answer` row appears under the tool
    call instead. Press `Ctrl+O` to read the message in the transcript viewer. The row can also replace a message
    saying the server gave no verdict or, outside a remote session, one starting `Auto mode could not evaluate`.
  - When Claude Code can determine the failure category, it names the category in parentheses after
    `temporarily unavailable`: `(rate-limited)`, `(overloaded)`, `(server error)`, `(timed out)`, or
    `(connection failed)`. If `(timed out)` or `(connection failed)` repeats, check your connection.
  - Retry after a few seconds; Claude sees the same message and usually retries on its own. A transient failure is
    unrelated to auto mode eligibility; you don't need to change settings. If retries keep failing, continue with
    read-only tasks and come back to the blocked action later.
  - On Amazon Bedrock, if the message returns on every retry, check that your account can invoke the model it names:
    for standard Amazon Bedrock models, confirm your IAM policy allows invoking it; for Mantle model IDs, contact
    your AWS account team.
  - If the message returns on every retry and names the model you set in `CLAUDE_CODE_AUTO_MODE_MODEL`, check that the
    API or cloud provider your session runs on serves that model ID. If it doesn't, set one it serves, or unset the
    variable.
  - When a classifier request fails because your OAuth token expired or was rotated by another session, Claude Code
    refreshes the token and retries the request once, so a routine token expiry doesn't surface as this message.
- When the classifier returned an unparseable response, the message is `Auto mode could not evaluate this action and
  is blocking it for safety — run with --debug for details`. Retry the action, which usually succeeds on the next
  attempt, or run `claude --debug` and repeat the action for details in the debug log.
  [errors › Auto mode cannot determine the safety of an action](https://code.claude.com/docs/en/errors#auto-mode-cannot-determine-the-safety-of-an-action)
- When a separate API safety check blocked the classifier request because of earlier conversation content, the
  message is `Auto mode could not evaluate this action and is blocking it for safety — a safety check separate from
  auto mode blocked this request because of earlier conversation content — it isn't about the action itself — run
  with --debug for details`. Claude Code denies the action but tells Claude this isn't a judgment that the action is
  unsafe, and to continue with other tasks rather than retry. These denials don't count toward auto mode's pause
  thresholds. Claude Code returns that denial to Claude in interactive sessions and in the main conversation of a
  `-p` run.
  [errors › Auto mode cannot determine the safety of an action](https://code.claude.com/docs/en/errors#auto-mode-cannot-determine-the-safety-of-an-action)
  - This is not a decision about your action. Content already in your conversation triggered a safety filter on the API
    when auto mode sent the conversation to the classifier. Retrying will not help; the same conversation content will
    trigger the filter again.
  - In an interactive session, switch to a different permission mode so you can approve the action when prompted, or
    start a fresh conversation without the triggering content.
- When the conversation is too long for Claude Code's classifier request and Claude Code can't compact it on its own,
  the message is `Auto mode classifier transcript exceeded context window — falling back to manual approval (try
  /compact to reduce conversation size)`. In an interactive session, auto mode falls back to a normal permission prompt
  for that action: approve or deny it, and run `/compact` so that later actions fit within the classifier window. If
  your `-p` run has no permission host to answer prompts, allow the action with a PermissionRequest hook, or it doesn't
  run.
  [errors › Auto mode cannot determine the safety of an action](https://code.claude.com/docs/en/errors#auto-mode-cannot-determine-the-safety-of-an-action)
- Under server-side classifier review, auto mode denies an action when the server gives no verdict for it. The denial
  names a category in parentheses when Claude Code can determine one, such as `(timed out)`: `The server-side auto
  mode classifier gave no verdict (timed out), so auto mode cannot determine the safety of <tool>.` The rest of the
  message tells Claude whether one retry can help. Before some of these denials, Claude Code waits so that Claude's
  next attempt doesn't follow at once. During the wait in an interactive session, the spinner shows
  `Auto mode check unavailable` with a countdown, and pressing `Esc` interrupts the turn.
  [errors › The server returned no safety verdict](https://code.claude.com/docs/en/errors#the-server-returned-no-safety-verdict)
- After ten responses in a row with no verdict, auto mode stops the turn with `Auto mode is unavailable — the server
  returned no safety verdict for the last 10 responses, so Claude stopped. Send a message to try again, or switch out
  of auto mode.` In an interactive session, the message appears as a warning in the transcript and the turn ends. In a
  non-interactive `-p` run, the run ends and reports an execution error; with the default text output, the message
  prints on stderr.
  [errors › The server returned no safety verdict](https://code.claude.com/docs/en/errors#the-server-returned-no-safety-verdict)
  - In an interactive session, press `Ctrl+O` to read the denial text in the transcript viewer.
  - If the denial names `(the conversation is too long for the check)`, run `/compact` at the Claude Code prompt to
    shorten the conversation. Until the conversation is shorter, sending another message gets the same denial. If you
    turned auto-compact off, turn it back on so Claude Code compacts on its own next time.
  - Send another message to have Claude try again. The count of responses starts over.
  - If the stop repeats and your requests go through an LLM gateway or proxy, check whether it cuts streaming
    responses short or rewrites them.
  - To approve the actions yourself instead, switch out of auto mode. For `-p` runs, see
    [Auto-approve tools](https://code.claude.com/docs/en/headless#auto-approve-tools).
  - On a direct connection to the Anthropic API, Claude Code compacts a conversation that has grown too long for the
    server's check.
- Some denials don't count toward the ten responses in a row with no verdict, such as one from a hook or mod's
  change.
  [errors › The server returned no safety verdict](https://code.claude.com/docs/en/errors#the-server-returned-no-safety-verdict)
- A `was not reviewed and did not run` denial means the conversation is too long for the auto mode classifier to check
  the action, so the action didn't run. Claude Code returns `<tool> was not reviewed and did not run: the conversation
  is too long for auto mode's classifier. Claude Code will try to compact the conversation before the next request; if
  this action is still needed after that, issue it again and it will be reviewed normally.` to Claude. If the
  compaction fails, later actions the classifier can't check get a `gave no verdict (the conversation is too long for
  the check)` denial or the `Auto mode classifier transcript exceeded context window` message. If the compaction
  succeeds, you don't need to do anything; if you see either of those messages, run `/compact` at the Claude Code
  prompt to shorten the conversation yourself, and if you turned auto-compact off, turn it back on.
  [errors › Was not reviewed and did not run](https://code.claude.com/docs/en/errors#was-not-reviewed-and-did-not-run)

- `API Error: 400 Auto mode needs a newer version of Claude Code` means the API refused the auto mode request because
  your Claude Code version is below the minimum it accepts, or because the request is missing auto mode's server-side
  check. Update Claude Code, then restart it or rerun your `claude -p` command. A gateway can also be removing the
  check: follow [Debug auto mode checks](https://code.claude.com/docs/en/llm-gateway-protocol#debug-auto-mode-checks).
  [errors › Auto mode needs a newer version of Claude Code](https://code.claude.com/docs/en/errors#auto-mode-needs-a-newer-version-of-claude-code)

## Sandbox failures

- To read a failed command's error, press `Ctrl+O` to open the transcript viewer. If your organization requires Bash
  sandboxing, save fixes in `~/.claude/settings.json`, because Claude Code can ignore changes saved in a project's
  `.claude` settings files. An admin, who edits managed settings, needs to change any setting that managed settings
  lock.
  [sandbox-troubleshooting › Find your error](https://code.claude.com/docs/en/sandbox-troubleshooting#find-your-error)
- Commands matching an `excludedCommands` pattern can run unsandboxed, with your access to files and hosts, so keep
  the patterns below narrow.
  [sandbox-troubleshooting › Troubleshoot Bash sandboxing](https://code.claude.com/docs/en/sandbox-troubleshooting)
- **`CONNECT tunnel failed, response 403` or `Connection blocked by network allowlist`**: add the host to
  `sandbox.network.allowedDomains`. If the request still fails, ask Claude why the sandbox network proxy refused it:
  [sandbox-troubleshooting › `response 403` or `Connection blocked by network allowlist`](https://code.claude.com/docs/en/sandbox-troubleshooting#connection-blocked-by-network-allowlist)

  | Reason | Fix |
  | :- | :- |
  | `host is on the deny list` | Remove the host from the [`sandbox.network.deniedDomains` list](https://code.claude.com/docs/en/settings-reference#sandbox-network-denieddomains) or remove the `WebFetch(domain:...)` deny rule for the host |
  | `not in this command's allowed_domains` | In the auto permission mode, ask Claude to [rerun the command with the host in the command's `allowed_domains` parameter](https://code.claude.com/docs/en/sandbox-reference#per-command-allowed-domains-in-auto-mode) |
  | `only managed settings can add it` | An admin needs to add the host to managed settings |
  | `For AWS STS and IAM the sandbox signs only GetCallerIdentity, because other calls can return credentials it cannot mask` | To allow [other STS and IAM calls](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-awspairs), add the STS or IAM host named in the message to the `injectHosts` list on the access key ID's [`sandbox.credentials.envVars` entry](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars). The list replaces the default of every allowed host, so include the other hosts the access key needs, such as `*.amazonaws.com`. If managed settings mask the access key ID, an admin needs to add the host |

- **Sandboxed Git commands fail over SSH**, or `Permission denied (publickey)`, check:
  [sandbox-troubleshooting › Sandboxed Git commands fail over SSH](https://code.claude.com/docs/en/sandbox-troubleshooting#git-over-ssh-fails)
  - The Git host is in `sandbox.network.allowedDomains` with no port, since an entry such as `github.com:443` excludes
    port 22. A Bitbucket Cloud remote on `ssh.bitbucket.org` needs that host too.
  - Your corporate proxy permits port 22.
  - The key file is readable. Most of `~/.ssh` is hidden by default, so add your key file and any `~/.ssh/config` to
    `sandbox.filesystem.allowRead` in `~/.claude/settings.json`, which lets any sandboxed command read that key. Then
    check that your `sandbox.credentials` and `sandbox.filesystem.denyRead` entries leave the key readable.
  - Use a key file, not the SSH agent, whose socket is blocked by default.
  - If Git still fails, remove those `allowRead` entries. Then switch to an HTTPS remote in a terminal outside Claude
    Code, or add `git fetch *`, `git pull *`, and `git push *` to `sandbox.excludedCommands`. Excluded Git commands can
    reach any host, and `cd` or `git -C` can keep them sandboxed.
- **`Network is unreachable`, `Could not resolve host`, or `Operation not permitted`** from plain `ssh`, `dig`, or a
  database client, even for an allowed host: these programs ignore the sandbox network proxy. Add a pattern that
  matches the command to `sandbox.excludedCommands`.
  [sandbox-troubleshooting › A database client, `ssh`, or `dig` can't reach an allowed host](https://code.claude.com/docs/en/sandbox-troubleshooting#tools-that-ignore-the-proxy)
- **A sandboxed command can't reach a server on localhost**: on macOS, set `sandbox.network.allowLocalBinding` to
  `true`, which opens every localhost port to sandboxed commands. On Linux and WSL2, each sandboxed command gets a
  localhost separate from your computer's, so add a pattern for the command to `sandbox.excludedCommands`.
  [sandbox-troubleshooting › A sandboxed command can't reach a server on localhost](https://code.claude.com/docs/en/sandbox-troubleshooting#a-command-fails-to-reach-a-server-on-localhost)
- **`resolved to a loopback address`**: the proxy refused an allowed hostname that points to your own computer. Add
  the hostname's IP address and port beside the hostname in `sandbox.network.allowedDomains`, such as
  `["myapp.test:3000", "127.0.0.1:3000"]`.
  [sandbox-troubleshooting › `resolved to a loopback address`](https://code.claude.com/docs/en/sandbox-troubleshooting#hostnames-that-resolve-to-local-addresses)
- **`jest` hangs or fails**: `watchman` is incompatible with the sandbox. Run `jest --no-watchman` instead.
  [sandbox-troubleshooting › Find your error](https://code.claude.com/docs/en/sandbox-troubleshooting#find-your-error)
- **`gh`, `gcloud`, or `terraform` fails TLS verification on macOS**: the sandbox blocks the macOS service that
  verifies TLS certificates by default. Add a pattern such as `gh *` to `sandbox.excludedCommands`. With a custom TLS
  proxy and certificate authority, see `sandbox.enableWeakerNetworkIsolation`, which can let data leave through that
  service.
  [sandbox-troubleshooting › `gh`, `gcloud`, or `terraform` fails TLS verification on macOS](https://code.claude.com/docs/en/sandbox-troubleshooting#go-based-clis-fail-tls-verification-on-macos)
- **`open` or `osascript` fails with error `-600` on macOS**: sandboxed commands can't send Apple Events unless
  `sandbox.allowAppleEvents` is `true` in user or managed settings, which lets them launch other
  applications unsandboxed. To run one such tool outside the sandbox instead, add a pattern such as `open *` to
  `excludedCommands`.
  [settings-reference › `sandbox.allowAppleEvents`](https://code.claude.com/docs/en/settings-reference#sandbox-allowappleevents)
- **`aws`, `gcloud`, `az`, or `vault` reports missing credentials** while you're logged in, or `gcloud failed to load`
  on macOS: the sandbox hides their saved credentials by default, so logging in again doesn't help. For tools such as
  `aws` and `vault`, add the tool's credential location to `filesystem.allowRead` in your user settings, which lets
  any sandboxed command read it. If your organization restricts `allowRead` to managed settings, ask your
  administrator.
  [sandbox-troubleshooting › A command says you aren't logged in](https://code.claude.com/docs/en/sandbox-troubleshooting#a-command-says-you-arent-logged-in)
  - `gcloud` and `az`: add the commands you need, such as `az account show`, to `excludedCommands`, which runs them
    with your full access. Don't allow writes to `~/.config/gcloud` or `~/.azure`, because a sandboxed command could
    leave code there that the tool later runs outside the sandbox.
  - AWS profiles that assume a role or use SSO: also create `~/.aws/cli/cache` and add it to `filesystem.allowWrite`,
    and for SSO `~/.aws/sso/cache` too. Any sandboxed command can then replace the cached credentials, or leave a
    symlink there that later makes `aws` write a file outside the sandbox.
  - Commits signed with an SSH key file fail with `No private key found`: add the private key file to
    `filesystem.allowRead`.
  - An `aws` command with `--profile` or an `AWS_PROFILE=` prefix stays sandboxed under an `aws *` pattern, so use
    `allowRead` and `allowWrite` for it.
  - On Linux and WSL2, a file that a sandboxed command writes into a hidden folder can be discarded without an error,
    so run login commands outside the sandbox. If a Git repository tracks files in that folder, sandboxed `git` shows
    them as deleted, and `git commit -a` commits the deletion.
- When this credential failure happens in a `claude -p` run, a retry outside the sandbox that needs approval is denied
  if nobody is there to give it. Apply the credential fix on the machine that runs the script.
  [headless › If a sandboxed command can't find your credentials](https://code.claude.com/docs/en/headless#if-a-sandboxed-command-can’t-find-your-credentials)
- **`gpg: signing failed: No secret key`**: `~/.gnupg` is hidden by default. Run `git commit` in your own terminal, or
  approve an unsandboxed retry if Claude offers one.
  [sandbox-troubleshooting › A GPG-signed commit fails with `No secret key`](https://code.claude.com/docs/en/sandbox-troubleshooting#gpg-no-secret-key)
- **`docker` commands fail**: add a pattern that matches only the `docker` commands you need, such as
  `docker compose *`, to `sandbox.excludedCommands`. `cd` can keep the command sandboxed.
  [sandbox-troubleshooting › `docker` commands fail](https://code.claude.com/docs/en/sandbox-troubleshooting#docker-commands-fail)
- **Chromium or rootless Podman fails on Linux or WSL2**, because programs that create user namespaces can fail in the
  sandbox:
  [sandbox-troubleshooting › Chromium or rootless Podman fails on Linux](https://code.claude.com/docs/en/sandbox-troubleshooting#chromium-or-rootless-podman-fails-inside-the-sandbox-on-linux)

  | Error | Fix |
  | :- | :- |
  | Chromium: `No usable sandbox!` | Pass the `--no-sandbox` flag, which turns off Chromium's sandbox for web content |
  | Podman: `cannot clone: Operation not permitted` | Add a pattern that matches only the Podman commands you need, such as `podman build *`, to the [`sandbox.excludedCommands` list](https://code.claude.com/docs/en/sandbox-setup#run-commands-outside-the-sandbox-with-excludedcommands) |
  | `unshare: unshare failed: Operation not permitted` | See the [`sandbox.allowNestedUserNamespaces` setting](https://code.claude.com/docs/en/settings-reference#sandbox-allownestedusernamespaces). That setting can let code escape the sandbox |

- **`pbcopy`, `xclip`, or `wl-copy` leaves your clipboard unchanged**: these utilities can fail to reach the system
  clipboard from inside a sandboxed command. Ask Claude to print the content in its response, then run `/copy`. Adding
  `pbcopy *`, `wl-copy *`, or `xclip *` to `excludedCommands` doesn't take that piped call out of the sandbox on its
  own.
  [troubleshooting › Clipboard commands such as `pbcopy` fail inside the sandbox](https://code.claude.com/docs/en/troubleshooting#clipboard-commands-such-as-pbcopy-fail-inside-the-sandbox)
- **`Read-only file system`, `Device or resource busy`, or `Operation not permitted` when writing a file**: find the
  path the command tried to write. For a hidden credential folder such as `~/.aws`, run the command outside Claude
  Code. For another folder outside the writable folders, add it to `sandbox.filesystem.allowWrite` (on Linux and WSL2
  the folder must exist). Edit a protected path outside Claude Code.
  [sandbox-troubleshooting › `Read-only file system`, `Device or resource busy`, or `Operation not permitted` when writing a file](https://code.claude.com/docs/en/sandbox-troubleshooting#read-only-file-system)
- **Writes to allowed `~/` paths fail when your home directory is behind a symlink**: the CLI warns
  `Sandboxed commands can't write through your symlinked home folder`, and `/status` lists the affected paths. Keep
  your `~/` entries and add their real paths, deny entries first. If an administrator manages your sandbox settings,
  ask them to do this.
  [sandbox-troubleshooting › Writes to an allowed path fail when your home directory is behind a symlink](https://code.claude.com/docs/en/sandbox-troubleshooting#symlinked-home-directory)
  1. Run `cd ~ && /bin/pwd -P` to find your home directory's real path, such as `/data/you`.
  2. For each deny entry that matches, contains, or is inside an allowed path, add its real path beside it, or the
     sandbox may not enforce it. Check `denyRead`, `denyWrite`, `credentials.files`, and `Read` and `Edit` deny rules
     in each settings file. In a permission rule, start the real path with `//`, as in
     `Read(//data/you/work/secrets/**)`.
  3. Add the real path of each allowed `~/` path, such as `/data/you/work` beside `~/work` in `allowWrite`, or
     `Edit(//data/you/work/**)` beside `Edit(~/work/**)`. Do the same for `allowRead` entries inside those paths.
- **`unable to unlink old`**: the sandbox blocked Git from replacing a file during a merge or checkout, and Git can
  switch branches and leave that file unchanged. In a terminal outside Claude Code, check `git status` for partially
  updated files and `git stash list` for stashed changes, then finish the merge or checkout there.
  [sandbox-troubleshooting › `unable to unlink old`](https://code.claude.com/docs/en/sandbox-troubleshooting#a-git-command-fails-with-unable-to-unlink-old)
- **`could not lock config file .git/config`**: `.git/config` is a protected path. Run `git config`,
  `git remote add`, and similar commands in a terminal outside Claude Code.
  [sandbox-troubleshooting › `could not lock config file .git/config`](https://code.claude.com/docs/en/sandbox-troubleshooting#could-not-lock-config-file)
- **`Unable to create '…/index.lock'`**: if you started Claude Code in a subfolder of a Git repository, `.git` can be
  outside the writable folders. Restart Claude Code at the root of the repository or worktree.
  [sandbox-troubleshooting › `Unable to create '…/index.lock'`](https://code.claude.com/docs/en/sandbox-troubleshooting#git-index-lock)
- **`HEAD`, `objects`, or `refs` renamed or deleted after a sandboxed command ends**: Claude Code can rename or delete
  a new entry of these names, including one you created, because they can make a folder look like a bare git
  repository.
  [sandbox-troubleshooting › `HEAD`, `objects`, or `refs` renamed or deleted after a sandboxed command ends](https://code.claude.com/docs/en/sandbox-troubleshooting#a-folder-named-objects-or-refs-disappears-after-a-command)
  - A file, link, or empty folder, or a new `.git` file or empty `.git` folder: close Claude Code sessions in the
    folder that held the entry, then recreate it.
  - An `objects` or `refs` folder with contents can be renamed to `<name>.claude-sandbox-quarantine-<hex>`. Close
    sessions in the parent folder, move the `HEAD` file or symlink out of it, and rename the folder back to `<name>`.
  - To keep a new `objects` or `refs` folder, start sessions with no `HEAD` file or symlink beside it, and leave
    something in the folder.

## Sandbox refusals, locks and leftover files

- `/sandbox` shows only the **Dependencies** tab, or `/status` lists `Sandbox not running`: Bash sandboxing failed to
  start, and Claude's shell commands can run unsandboxed. Fix the reason `/sandbox` or `/status` shows, then restart
  Claude Code. On Linux and WSL2, install the `bubblewrap` and `socat` packages first.
  [sandbox-troubleshooting › Commands run unsandboxed with Bash sandboxing on](https://code.claude.com/docs/en/sandbox-troubleshooting#commands-run-unsandboxed)
- **`Ubuntu's AppArmor restriction on user namespaces stops bubblewrap here`**, `setting up uid map: Permission
  denied`, or `loopback: Failed RTM_NEWADDR: Operation not permitted`: the restriction is on if
  `sysctl kernel.apparmor_restrict_unprivileged_userns` returns `1`. While it stops bubblewrap, commands run
  unsandboxed unless `sandbox.failIfUnavailable` is on.
  [sandbox-troubleshooting › `Ubuntu's AppArmor restriction on user namespaces stops bubblewrap here`](https://code.claude.com/docs/en/sandbox-troubleshooting#apparmor-restriction-stops-bubblewrap)
  - Add an AppArmor profile for bubblewrap, then run `sudo systemctl reload apparmor` and restart Claude Code. Skip this
    if managed settings set `sandbox.bwrapPath` to a path other than `/usr/bin/bwrap`.
    [sandbox-troubleshooting › Add an AppArmor profile for bubblewrap](https://code.claude.com/docs/en/sandbox-troubleshooting#add-an-apparmor-profile-for-bubblewrap)

    ```bash
    sudo tee /etc/apparmor.d/bwrap > /dev/null <<'EOF'
    abi <abi/4.0>,
    include <tunables/global>

    profile bwrap /usr/bin/bwrap flags=(unconfined) {
      userns,
      include if exists <local/bwrap>
    }
    EOF
    ```

  - If the restriction still stops bubblewrap, run `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0`,
    which disables it for every program until you restart your computer, and restart Claude Code.
- **`Can't mount proc on /newroot/proc`** in an unprivileged container: see `sandbox.enableWeakerNestedSandbox`, which
  exposes process information that the sandbox would otherwise hide.
  [sandbox-troubleshooting › `Can't mount proc on /newroot/proc`](https://code.claude.com/docs/en/sandbox-troubleshooting#bubblewrap-fails-to-start-inside-a-container)
- **`Sandboxing needs WSL2`** or `Sandboxing requires WSL2`: move your Linux distribution from WSL1 to WSL2. In
  PowerShell, run `wsl -l -v` to find your distribution's name, then run `wsl --set-version <distribution> 2`.
  [sandbox-troubleshooting › `Sandboxing needs WSL2`](https://code.claude.com/docs/en/sandbox-troubleshooting#sandboxing-needs-wsl2),
  [sandbox-troubleshooting › Find your error](https://code.claude.com/docs/en/sandbox-troubleshooting#find-your-error)
- **`sandbox required but unavailable`**: Claude Code exits at startup because Bash sandboxing is unavailable and
  `sandbox.failIfUnavailable` is on. Fix the reason the message gives, such as a missing `bubblewrap` or `socat`
  package. On native Windows or WSL1, run Claude Code in WSL2.
  [sandbox-troubleshooting › `sandbox required but unavailable`](https://code.claude.com/docs/en/sandbox-troubleshooting#sandbox-required-but-unavailable)
- **Commands refused with `Sandbox is required`**: Bash sandboxing failed in a session that requires it, such as with
  `sandbox.failIfUnavailable` on. Fix the reason that follows `but failed to initialize:` or
  `stopped being available in this session:` in the message, then restart Claude Code.
  [sandbox-troubleshooting › Commands refused with `Sandbox is required`](https://code.claude.com/docs/en/sandbox-troubleshooting#commands-refused-with-sandbox-is-required)
- **`Sandboxing is disabled for the rest of this session`**: Bash sandboxing failed to initialize, so Claude Code
  refused the command and turned sandboxing off, and later commands in the session run unsandboxed. Restart to retry.
  To have Claude Code refuse sandboxed commands the next time, turn on `sandbox.failIfUnavailable`.
  [sandbox-troubleshooting › `Sandboxing is disabled for the rest of this session`](https://code.claude.com/docs/en/sandbox-troubleshooting#sandbox-is-enabled-but-failed-to-initialize)
- **`/sandbox` stops with `Sandbox settings can't be changed here`** (or
  `Sandbox settings are overridden by a higher-priority configuration`): `sandbox.enabled`,
  `sandbox.autoAllowBashIfSandboxed`, or `sandbox.allowUnsandboxedCommands` is set in managed settings or with
  `--settings`. Run `/status` and read the `Setting sources` line.
  [sandbox-troubleshooting › `Sandbox settings can't be changed here`](https://code.claude.com/docs/en/sandbox-troubleshooting#sandbox-settings-overridden),
  [sandbox-troubleshooting › Find your error](https://code.claude.com/docs/en/sandbox-troubleshooting#find-your-error)
  - `Command line arguments`: remove those keys from the `--settings` flag, then restart Claude Code.
  - `Enterprise managed settings`: an admin needs to change those keys.
- **`Sandbox settings not changed`**: `/sandbox` couldn't save your change to `.claude/settings.local.json`.
  [sandbox-troubleshooting › `Sandbox settings not changed`](https://code.claude.com/docs/en/sandbox-troubleshooting#sandbox-settings-not-changed)
  - A reason starting `Invalid JSON syntax in settings file`: fix the JSON in that file.
  - Another reason: restart Claude Code in a folder you can write to, or set the `sandbox` keys in
    `~/.claude/settings.json`.
- The sandbox mask files warning in `claude doctor` and `/status` lists mask files: 0-byte read-only placeholder files
  at paths the sandbox denies writes to. It appears on Linux and WSL2 when sandboxing is enabled with filesystem
  isolation on.
  [errors › Sandbox mask files left behind at write-deny paths](https://code.claude.com/docs/en/errors#stale-sandbox-mask-files-left-by-a-killed-session)
  - In `claude doctor`, the warning reads: `- Sandbox mask files left behind at write-deny paths:
    /home/you/project/.claude/settings.local.json`, with a `Fix:` line saying a 0-byte read-only file where a settings
    file belongs makes "Yes, and don't ask again" fail to save, and the sandbox binds it read-only again on every
    start.
  - Quit every Claude Code session that can write where the listed files are. Check sessions in the project that holds
    them, in a worktree of that project, or with that project added as a working directory, including background
    sessions and any session where `/status` showed the warning.
  - Wait for any command they left running to finish. A placeholder that a sandbox is still using is a live part of
    its write protection.
  - In your shell, delete each listed file with `rm`, and confirm if `rm` asks about a write-protected file. The warning
    names up to three files and counts the rest, so after deleting, run `claude doctor` again in the folder where you
    saw the warning to list the next ones.
- A placeholder can stay behind, such as when you move the session to the background while a sandboxed background
  command is still running. Until you delete it, creating a file or folder with the same name can fail, even in a later
  session. Run `claude doctor` in the folder where the session started.
  [sandbox-troubleshooting › Empty read-only files appear in your project](https://code.claude.com/docs/en/sandbox-troubleshooting#empty-read-only-files)
