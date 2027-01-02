# Injecting dynamic context into a skill

Running shell commands when a skill is invoked and putting their output into its content: the `` !`<command>` ``
and ```` ```! ```` forms, the `shell` field, how the commands run, failures, permission checks, and
`disableSkillShellExecution`.

## Contents

- [Syntax](#syntax)
- [How commands run](#how-commands-run)
- [Failures](#failures)
- [Permission checks](#permission-checks)
- [Turning it off](#turning-it-off)
- [Not stated by the documentation](#not-stated-by-the-documentation)

## Syntax

- The `` !`<command>` `` syntax runs shell commands before the skill content is sent to Claude. The command output
  replaces the placeholder, so Claude receives actual data, not the command itself.
  [skills › Inject dynamic context](https://code.claude.com/docs/en/skills#inject-dynamic-context)

  ```yaml
  ---
  name: pr-summary
  description: Summarize changes in a pull request
  context: fork
  agent: Explore
  allowed-tools: Bash(gh *)
  ---

  ## Pull request context
  - PR diff: !`gh pr diff`
  - Changed files: !`gh pr diff --name-only`
  ```

- Substitution runs once over the original file. Command output is inserted as plain text and is not re-scanned for
  further `` !`<command>` `` placeholders, so a command cannot emit a placeholder for a later pass to expand.
  [skills › Inject dynamic context](https://code.claude.com/docs/en/skills#inject-dynamic-context)
- The inline form is only recognized when `!` appears at the start of a line or immediately after whitespace. If `!`
  follows another character, as in `` KEY=!`cmd` ``, the placeholder is left as literal text and the command does
  not run. [skills › Inject dynamic context](https://code.claude.com/docs/en/skills#inject-dynamic-context)
- For multi-line commands, use a fenced code block opened with ```` ```! ```` instead of the inline form.
  [skills › Inject dynamic context](https://code.claude.com/docs/en/skills#inject-dynamic-context)

  ````markdown
  ## Environment
  ```!
  node --version
  git status --short
  ```
  ````

## How commands run

- Claude Code picks the tool that runs a skill's injected commands from the `shell` key in the skill's frontmatter
  and your environment:
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
  - `shell: powershell`, with the [PowerShell tool](https://code.claude.com/docs/en/tools-reference#powershell-tool)
    enabled: the commands run through the PowerShell tool.
  - `shell: bash` when bash isn't available: the invocation fails before any command runs. This happens on Windows
    without Git Bash. Claude Code shows ``Skill <name> requires bash (`shell: bash` in frontmatter) but Git Bash was
    not found``. To fix it, install Git for Windows or change the frontmatter to `shell: powershell`.
    [errors › /security-review fails without origin/HEAD](https://code.claude.com/docs/en/errors#security-review-fails-without-origin-head)
  - Any other combination: the commands run through the Bash tool when bash is available. When it isn't, they run
    through the PowerShell tool.
- Either tool runs the commands the same way it runs Claude's own shell commands, sharing the working directory,
  timeout, and output handling.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- **Working directory**: Claude Code runs each command in the session shell's current working directory. That
  directory moves when Claude runs `cd`. Use `${CLAUDE_SKILL_DIR}` or `${CLAUDE_PROJECT_DIR}` in paths that must
  resolve the same way every time.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- **stderr**: with the default `bash` shell, Claude Code merges stderr into stdout. Anything the command writes to
  stderr appears in the injected text.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- **Timeout**: each command runs under the Bash tool's default 2-minute timeout.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
  - Two environment variables, in milliseconds, set a foreground command's timeout. `BASH_DEFAULT_TIMEOUT_MS` is
    the default when Claude passes no timeout, two minutes by default. `BASH_MAX_TIMEOUT_MS` sets the ceiling that
    caps whatever Claude requests: the effective ceiling is the larger of the two, ten minutes by default.
    [tools-reference › Timeout and output limits](https://code.claude.com/docs/en/tools-reference#timeout-and-output-limits)
  - When a foreground command reaches its timeout, Claude Code can move it to the background. With
    `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1` set or in bare mode, a command that reaches its timeout stops instead.
    [tools-reference › Foreground commands that move to the background](https://code.claude.com/docs/en/tools-reference#foreground-commands-that-move-to-the-background)
  - When the Bash tool moves a timed-out command to the background, the skill still renders; the injected text
    reports the move and names the background task and the file collecting the command's output. When the command
    is one the Bash tool never auto-backgrounds, Claude Code kills it at the timeout, and that failure aborts the
    invocation.
    [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- **Output size**: output past the Bash tool's inline ceiling arrives as a file path plus a short preview, not
  truncated text.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
  - A valid result arrives inline up to roughly 30,000 characters by default; past that, Claude gets the path of a
    file saved to the session directory, truncated past 64 MiB, plus a preview of up to 2,000 characters. A failure
    arrives inline up to roughly 10,000 characters; past that, a head-and-tail excerpt of that size with no file path.
    [tools-reference › Output limits](https://code.claude.com/docs/en/tools-reference#output-limits)
  - For a valid result, the `bashOutputMaxChars` setting sets the number of characters Claude receives inline, up to
    128,000. [tools-reference › Output limits](https://code.claude.com/docs/en/tools-reference#output-limits)
  - For a failure, outside cloud sessions, raise the `BASH_MAX_OUTPUT_LENGTH` variable, up to 150,000: the excerpt
    comes from that many characters at the start of the output, 30,000 by default. If you set both,
    `bashOutputMaxChars` overrides the variable.
    [tools-reference › Output limits](https://code.claude.com/docs/en/tools-reference#output-limits)
- The PowerShell tool applies the same timeout, backgrounding, and output-ceiling behavior to the commands it runs.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- `shell: powershell` requires the PowerShell tool to be enabled.
  [tools-reference › Shell selection in settings, hooks, and skills](https://code.claude.com/docs/en/tools-reference#shell-selection-in-settings-hooks-and-skills)
  - Set `CLAUDE_CODE_USE_POWERSHELL_TOOL=1` in your environment or in `settings.json`.
    [tools-reference › Enable the PowerShell tool](https://code.claude.com/docs/en/tools-reference#enable-the-powershell-tool)

    ```json
    {
      "env": {
        "CLAUDE_CODE_USE_POWERSHELL_TOOL": "1"
      }
    }
    ```

  - On Linux, macOS, and WSL the tool needs PowerShell 7 or later: install `pwsh` and ensure it is on your `PATH`.
    [tools-reference › Enable the PowerShell tool](https://code.claude.com/docs/en/tools-reference#enable-the-powershell-tool)

## Failures

- A failed command aborts the entire skill invocation, not just its own placeholder. Claude never sees the skill
  content for that invocation. The abort shows `Shell command failed for pattern "..."`. The error message includes
  the command's output.
  [skills › When an injected command fails](https://code.claude.com/docs/en/skills#when-an-injected-command-fails)
- With the default `bash` shell, any non-zero exit code counts as a failure. One carveout applies: Claude Code treats
  exit code 1 from search and comparison commands as a normal result and injects their output. Exit codes of 2 or
  higher fail even for those commands.
  [skills › When an injected command fails](https://code.claude.com/docs/en/skills#when-an-injected-command-fails)
- Which commands get the carveout depends on the shell: the commands listed under Output limits for the default
  `bash` shell, and with `shell: powershell`, when the PowerShell tool is enabled, a different set that includes
  `grep` and `git diff` but not `find` or `diff`.
  [skills › When an injected command fails](https://code.claude.com/docs/en/skills#when-an-injected-command-fails)
  - In the Bash tool, exit code 1 can count as valid only for `grep`, `rg`, `egrep`, `fgrep`, `git grep`, `find`,
    `diff`, `git diff`, `test`, and `[`.
    [tools-reference › Output limits](https://code.claude.com/docs/en/tools-reference#output-limits)
  - In the PowerShell tool, a `grep` or `rg` search that matches nothing can show `Error: Exit code 1` though the
    search didn't fail. The error can appear when the search is part of a longer command: when `rg` exits with
    code 1, `rg foo | Out-Null` shows the error and `rg foo` doesn't. The PowerShell tool can count exit code 1 as a
    normal result from `grep`, `rg`, `egrep`, `fgrep`, `findstr`, `git grep`, and `git diff`. The searches use exit
    code 1 to report no matches. From `git diff`, exit code 1 means the files differ. A command that shows the error
    when Claude runs it counts as failed in a skill with `shell: powershell`.
    [tools-reference › Exit code 1 from searches and `git diff` in PowerShell](https://code.claude.com/docs/en/tools-reference#exit-code-1-from-searches-and-git-diff-in-powershell)
  - In the PowerShell tool, `where.exe` can show `Error: Exit code 1` when it finds no match, and `fc.exe` and
    `diff.exe` when the files differ, though the command didn't fail. A command that shows the error when Claude runs
    it counts as failed in a skill with `shell: powershell`.
    [tools-reference › Windows encoding and exit codes](https://code.claude.com/docs/en/tools-reference#windows-encoding-and-exit-codes)
    [tools-reference › Exit code 1 from searches and `git diff` in PowerShell](https://code.claude.com/docs/en/tools-reference#exit-code-1-from-searches-and-git-diff-in-powershell)
  - In the PowerShell tool, a `robocopy` exit code from 1 through 7 can show as an error though the command didn't
    fail: it reports a result such as files copied, and a failed copy exits with 8 or higher. A command that shows the
    error when Claude runs it counts as failed in a skill with `shell: powershell`.
    [tools-reference › Windows encoding and exit codes](https://code.claude.com/docs/en/tools-reference#windows-encoding-and-exit-codes)
    [tools-reference › Exit code 1 from searches and `git diff` in PowerShell](https://code.claude.com/docs/en/tools-reference#exit-code-1-from-searches-and-git-diff-in-powershell)
- With the default `bash` shell, append `|| true` to any other command you expect to exit non-zero, such as a check
  script that exits 1 when it finds problems.
  [skills › When an injected command fails](https://code.claude.com/docs/en/skills#when-an-injected-command-fails)
- `No shell command in <name> was run` means a `` !`<command>` `` command in that skill or command file contains a
  character that the Bash or PowerShell tool refuses: for either tool, a raw control character other than a tab or
  newline; for the PowerShell tool, also U+FEFF or U+180E. The message ends with the refused command, showing each
  refused character as `�`. To fix it, remove the character each `�` stands for from the skill or command file, or
  from the arguments or options substituted into it.
  [errors › No shell command in a skill or command was run](https://code.claude.com/docs/en/errors#no-shell-command-was-run)

  ```text
  No shell command in /my-skill was run, because the Bash tool does not accept one of them: command contains control characters that would be hidden in the approval dialog. Unprintable characters are shown as � below: remove them from the skill or command file, or from the arguments or options substituted into it.
  build.sh --target�dist
  ```

## Permission checks

- Injected commands never prompt for permission while the skill renders. Claude Code checks each one against your
  [permission rules](https://code.claude.com/docs/en/permissions) first. A command a deny rule matches aborts the
  invocation with `Shell command permission check failed for pattern "..."`, and that error fires before the
  command runs at all.
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
  [errors › /security-review fails without origin/HEAD](https://code.claude.com/docs/en/errors#security-review-fails-without-origin-head)
- Outside auto mode, when a command's permission check returns anything other than allow, Claude Code aborts the
  invocation. To keep an unmatched command from aborting, pre-approve it with `allowed-tools`; a command that a deny
  or ask rule matches still aborts.
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
- A folder looks bare when it holds a `HEAD` file directly beside `refs` or `commondir`. When the closest repository
  at or above the working directory looks bare, Claude Code ignores `allowed-tools` for a Bash command that contains
  `git` or that Claude Code can't parse. If you trust that folder, allow the command with `/permissions` in the
  session.
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
- When your organization sets `allowManagedPermissionRulesOnly` in managed settings, Claude Code ignores
  `allowed-tools` in project and personal skills and in other sources the setting lists, so `allowed-tools` doesn't
  pre-approve the command there. An injected command in the skill that no managed rule allows follows
  [Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands).
  [skills › When only managed permission rules apply](https://code.claude.com/docs/en/skills#when-only-managed-permission-rules-apply)
- With managed-only permission rules, `/status` in the session lists an affected skill under
  `allowed-tools ignored this session`.
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
- In auto mode, a command that would otherwise need your approval doesn't abort the invocation. The skill loads with
  an instruction telling Claude to run the command first, and Claude's own call then goes through auto mode's usual
  checks. The invocation still aborts in a forked skill that sets `agent`, and in a session where Claude doesn't
  have the shell tool that runs injected commands.
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)
- `PreToolUse` hooks don't fire for injected commands that run as the skill loads. To log or block the ones that pass
  the permission check, use a [`PreSkillShellCommand` hook](https://code.claude.com/docs/en/hooks#preskillshellcommand).
  [skills › Permission checks on injected commands](https://code.claude.com/docs/en/skills#permission-checks-on-injected-commands)

## Turning it off

- `disableSkillShellExecution` turns off inline shell execution for `` !`...` `` and ```` ```! ```` blocks in skills
  and custom commands from user, project, plugin, synced, or additional-directory sources. Claude Code replaces each
  command with `[shell command execution disabled by policy]` instead of running it.
  [settings-reference › `disableSkillShellExecution`](https://code.claude.com/docs/en/settings-reference#disableskillshellexecution)
  - **Scope**: Any file. A `true` in managed settings can't be overridden by `false` elsewhere.
  - **Type**: Boolean. `true` replaces each inline shell command; `false`: inline shell can run.
  - **Default**: unset, so inline shell can run.

  ```json
  {
    "disableSkillShellExecution": true
  }
  ```

- Bundled skills and skills deployed through managed settings are unaffected by `disableSkillShellExecution`.
  [settings-reference › `disableSkillShellExecution`](https://code.claude.com/docs/en/settings-reference#disableskillshellexecution)

## Not stated by the documentation

- What `shell: powershell` does when the PowerShell tool isn't enabled: the tools reference says the setting requires
  the tool, and the skills page's list of combinations names no such case, so whether it falls under "Any other
  combination" (the Bash tool when bash is available) or fails is not stated.
  [tools-reference › Shell selection in settings, hooks, and skills](https://code.claude.com/docs/en/tools-reference#shell-selection-in-settings-hooks-and-skills),
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- Whether stderr is merged into the injected text when a skill sets `shell: powershell`: the merge is stated for the
  default `bash` shell only.
  [skills › How injected commands run](https://code.claude.com/docs/en/skills#how-injected-commands-run)
- Whether every other non-zero exit code fails with `shell: powershell`, and what plays the part of `|| true`
  there: both are stated for the default `bash` shell only.
  [skills › When an injected command fails](https://code.claude.com/docs/en/skills#when-an-injected-command-fails)
- Whether `where.exe`, `fc.exe`, `diff.exe` or `robocopy` show the error when a skill injects them: the
  documentation says a command that shows the error counts as failed in a skill with `shell: powershell`, but
  states the error only for Claude's own runs.
  [tools-reference › Windows encoding and exit codes](https://code.claude.com/docs/en/tools-reference#windows-encoding-and-exit-codes)
