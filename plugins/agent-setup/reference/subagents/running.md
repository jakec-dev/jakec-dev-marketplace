# Running subagents

Running subagents in the foreground or the background: what starts where, waiting, permissions, results, the panel,
limits, background commands, `-p` runs, VS Code, compaction, resume and branch, and output scanning.

## Contents

- Foreground and background
- Letting Claude wait
- Permissions, tools and results of background subagents
- The panel, `/tasks` and the agent map
- Moving to the background and stopping
- Nesting depth
- Concurrent subagent limit
- Background commands and monitors
- Compaction, resume and branch
- `claude -p` runs and budgets
- Environment variables
- Output scanning

## Foreground and background

- Foreground subagents block the main conversation until complete, and permission prompts are passed through to you as
  they come up. Background subagents run concurrently while you continue working.
  [sub-agents › Run subagents in foreground or background](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background)
- With nothing configured, a subagent other than `web-fetch` that Claude spawns from your main conversation starts in
  the background.
  [sub-agents › Which subagents run in the background](https://code.claude.com/docs/en/sub-agents#which-subagents-run-in-the-background)
  - In `claude -p` and the Agent SDK, Claude can wait, on its own judgment or when you ask.
  - In interactive terminal session, VS Code, and desktop app sessions on your machine, to let Claude wait for a
    subagent, turn off fork mode, which is on by default.
- An in-process teammate's own subagents run in the foreground, because a teammate's background work can't outlive the
  lead's process. Claude Code returns an error when a teammate spawns a subagent whose definition sets
  `background: true`. A teammate's `run_in_background: true` request also fails, either with an error or by running
  silently in the foreground. Subagents launched from the main conversation follow the background default.
  [agent-teams › Limitations](https://code.claude.com/docs/en/agent-teams#limitations)

## Letting Claude wait

- To let Claude wait for a subagent, turn fork mode off by setting `CLAUDE_CODE_FORK_SUBAGENT` to `0`, for example in
  `settings.json`, then run `claude` again from your shell or open a new VS Code conversation, and ask Claude to wait
  when you need a result first, for example "run the reviewer subagent and wait for its report".
  [sub-agents › Let Claude wait for a subagent](https://code.claude.com/docs/en/sub-agents#let-claude-wait-for-a-subagent)

  ```json
  {
    "env": {
      "CLAUDE_CODE_FORK_SUBAGENT": "0"
    }
  }
  ```

- To keep working while Claude waits, press **Ctrl+B** in the terminal (tmux users must press Ctrl+B twice) or click
  **Run in background** in VS Code, described under Moving to the background and stopping.
  [sub-agents › Let Claude wait for a subagent](https://code.claude.com/docs/en/sub-agents#let-claude-wait-for-a-subagent)
  [interactive-mode › How backgrounding works](https://code.claude.com/docs/en/interactive-mode#how-backgrounding-works)
- If you set `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS` to `1` instead of turning fork mode off, Claude waits for subagents
  to finish before it continues. Background commands are off too, and **Ctrl+B** doesn't move anything to the
  background.
  [sub-agents › Let Claude wait for a subagent](https://code.claude.com/docs/en/sub-agents#let-claude-wait-for-a-subagent)

## Permissions, tools and results of background subagents

- Background subagents run with a smaller built-in tool set than foreground subagents, except for conversation forks
  and resumed foreground subagents.
  [sub-agents › Tools, permissions, and results of background subagents](https://code.claude.com/docs/en/sub-agents#tools-permissions-and-results-of-background-subagents)
- When a background subagent reaches a tool call that needs permission, Claude Code surfaces the prompt in your main
  session and names the subagent that is asking. Approve to let the subagent continue, or press Esc to deny that one
  tool call without stopping the subagent.
  [sub-agents › Run subagents in foreground or background](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background)
- When you answer a background subagent's prompt with a choice that lasts beyond that one tool call, such as a grant
  that lasts for the rest of the session, Claude Code applies your answer to the whole session, including your main
  conversation.
  [sub-agents › Tools, permissions, and results of background subagents](https://code.claude.com/docs/en/sub-agents#tools-permissions-and-results-of-background-subagents)
- A background subagent can leave a background Bash or PowerShell command running past the end of its turn. When that
  command ends, Claude Code sends the subagent a notification.
  [sub-agents › Tools, permissions, and results of background subagents](https://code.claude.com/docs/en/sub-agents#tools-permissions-and-results-of-background-subagents)
- A background subagent's results reach Claude as a completion notification in a later turn. Claude waits for that
  notification before reporting the subagent's results, and if you ask about progress first, it reports that the
  subagent is still running.
  [sub-agents › Tools, permissions, and results of background subagents](https://code.claude.com/docs/en/sub-agents#tools-permissions-and-results-of-background-subagents)

- When subagents complete, their results return to your main conversation. Running many subagents that each return
  detailed results can consume significant context, and each subagent spends tokens of its own while it runs.
  [sub-agents › Run parallel research](https://code.claude.com/docs/en/sub-agents#run-parallel-research)

## The panel, `/tasks` and the agent map

- To see the status of a [named](https://code.claude.com/docs/en/sub-agents#subagent-names) background subagent in the current session, type `@` and the first letter of its name.
  [agents › Check on running work](https://code.claude.com/docs/en/agents#check-on-running-work)
- When a background subagent finishes successfully, Claude Code removes its row from the subagent panel below the
  prompt input immediately and, except in screen reader mode, shows `/tasks to see subagents` in the footer for 30
  seconds. During those 30 seconds, run `/tasks` and press `Enter` on the subagent to open its transcript.
  [sub-agents › Finished subagents in the panel and task list](https://code.claude.com/docs/en/sub-agents#finished-subagents-in-the-panel-and-task-list)
- When a background subagent fails or you stop it, Claude Code keeps its row for 30 seconds. To clear the row sooner,
  select it and press `x`.
  [sub-agents › Finished subagents in the panel and task list](https://code.claude.com/docs/en/sub-agents#finished-subagents-in-the-panel-and-task-list)
- A background subagent that completes stays listed in `/tasks`, marked done and sorted below running work, for 30
  seconds, or longer if you messaged it, and its detail view stays open when it finishes. Subagents that fail or that
  you stop leave the list.
  [sub-agents › Finished subagents in the panel and task list](https://code.claude.com/docs/en/sub-agents#finished-subagents-in-the-panel-and-task-list)
- To reopen the transcripts of some subagents that have left the list, run `/tasks` in the terminal. If a detail view
  opens, press the key it labels `go back`. Then open the **Earlier in this session** row and press `Enter` on a
  subagent.
  [sub-agents › Finished subagents in the panel and task list](https://code.claude.com/docs/en/sub-agents#finished-subagents-in-the-panel-and-task-list)
- In the terminal, nested subagents show as a tree in the subagent panel, and each row that still has descendants in
  the panel has a `(+N)` count of them. Open a row to see that subagent's siblings and direct children with a path
  back to `main`.
  [sub-agents › Let subagents spawn their own subagents](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents)
- In VS Code, to see a session's subagents and background tasks, type `/tasks` in the prompt box. The agent map opens
  and lists them. To read a subagent's or task's activity or stop it, click its row to open its card.
  [vs-code-guide › Check on subagents and background tasks](https://code.claude.com/docs/en/vs-code-guide#monitor-background-processes)

## Moving to the background and stopping

- If you exit a session while subagents are running, a `Background work is running` dialog warns that the work
  stops. Choose `Move to background and exit` to background the session the same way `/background` does and return
  to your shell. The option isn't shown when agent view is turned off.
  [agent-view › Send the session to the background](https://code.claude.com/docs/en/agent-view#send-the-session-to-the-background)
- In VS Code, if a command or subagent keeps Claude waiting, click **Run in background** below its entry in the chat
  panel. Claude continues its turn and is notified when the work finishes.
  [vs-code-guide › Move a running command or subagent to the background](https://code.claude.com/docs/en/vs-code-guide#move-a-running-command-or-subagent-to-the-background)
- In VS Code, the action appears as soon as Claude starts waiting for a subagent it spawned from the main
  conversation, and under a command after about two seconds. By default, most subagents don't show it. To see why for
  one subagent, check which agent it branches from in the agent map:
  [vs-code-troubleshooting › Run in background is missing under a subagent](https://code.claude.com/docs/en/vs-code-troubleshooting#the-run-in-background-action-is-missing-under-a-subagent)
  - The main agent: the subagent started in the background, so Claude isn't waiting for it and you can keep working.
    To have Claude wait for subagents instead, see Letting Claude wait above.
  - Another subagent: the action appears only for subagents the main agent spawned. To end a nested subagent early,
    click its row in the map, then click **Stop agent** on its card. A subagent waiting for it then continues.
- Unless a `!` shell command is queued ahead of your messages, which makes the key interrupt the turn, sending your
  queued messages with `Ctrl+Enter` (or `Ctrl+X Ctrl+S`) moves running shell commands, subagents and other work that
  can move to the background to the background, where it keeps running, and Claude reads your messages in the same
  turn.
  [interactive-mode › When Claude Code sends what you queued](https://code.claude.com/docs/en/interactive-mode#when-claude-code-sends-what-you-queued)
- `chat:killAgents` is an action in the `Chat` context that stops background subagents:
  [keybindings › Chat actions](https://code.claude.com/docs/en/keybindings#chat-actions)

  | Action | Default | Description |
  | :- | :- | :- |
  | `chat:killAgents` | Ctrl+X Ctrl+K | Stop all running [background subagents](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background) in this session and turn off [artifact auto-replies](https://code.claude.com/docs/en/artifacts#let-claude-reply-to-comments-on-its-own) for the rest of it. Press the shortcut twice within 3 seconds to confirm. You can press it while a background subagent's permission prompt is open |

## Nesting depth

- By default, a subagent can spawn subagents of its own, up to three layers below the main conversation. At the depth
  limit, Claude Code withholds the `Agent` tool from every subagent except a fork, so a subagent at the limit does
  its delegated work itself and returns one summary. A fork at the limit keeps `Agent` in its inherited tool list, but
  the tool returns an error instead of spawning.
  [sub-agents › Let subagents spawn their own subagents](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents)
- Nested subagents suit a delegated task that itself splits into parallel subtasks, such as a reviewer subagent that
  dispatches a verifier per finding. By default the spawning subagent waits for each nested subagent's report:
  [sub-agents › Let subagents spawn their own subagents](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents)
  - In an interactive terminal session, only the top-level subagent's summary returns to you, because a subagent that
    launches background subagents waits for their results before it finishes.
  - In `claude -p` and the Agent SDK, the spawning subagent waits only for a foreground nested subagent. A background
    nested subagent reports to your main conversation if it outlasts the spawning subagent.
- To change the limit, set `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` to the number of subagent layers you want below your
  main conversation. Set `1` to turn nesting off. This `settings.json` entry caps nesting at two layers, so your
  subagents can delegate to a second layer of their own, and that second layer can't delegate further:
  [sub-agents › Let subagents spawn their own subagents](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents)

  ```json
  {
    "env": {
      "CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH": "2"
    }
  }
  ```

- Define a nested subagent in the same scopes as a top-level one. To keep one subagent from spawning while nesting is
  on, such as a reviewer that should stay read-only, omit `Agent` from its `tools` list or add it to
  `disallowedTools`.
  [sub-agents › Let subagents spawn their own subagents](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents)

## Concurrent subagent limit

- Claude Code limits how many subagents Claude can run at once in a session. By default the limit depends on your
  machine's memory: 64 with more than 4 GB, and 32 with 4 GB or less.
  [sub-agents › Concurrent subagent limit](https://code.claude.com/docs/en/sub-agents#concurrent-subagent-limit)
- After `Concurrent subagent limit reached`, Claude can start more subagents once running ones finish. To change the
  limit, set `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS` to a positive whole number.
  [sub-agents › Concurrent subagent limit](https://code.claude.com/docs/en/sub-agents#concurrent-subagent-limit)
- Some runs work differently:
  [sub-agents › Concurrent subagent limit](https://code.claude.com/docs/en/sub-agents#concurrent-subagent-limit)
  - `/subtask` forks and resumed subagents count toward the limit but aren't blocked by it.
  - Ultracode sessions are exempt from the limit.
  - Workflow agents and agent team teammates don't count toward the limit.

## Background commands and monitors

- If a subagent started a background command that you stop from `/tasks` or a connected client such as the desktop
  app, that subagent moves on.
  [tools-reference › Background commands](https://code.claude.com/docs/en/tools-reference#background-commands)
- A command that a foreground subagent started stops when that subagent's run ends, whether it finished, failed, or
  was interrupted. A command that the main conversation or a background subagent started keeps running after a final
  response, until it exits, is stopped, or reaches its time limit.
  [tools-reference › When a background command stops](https://code.claude.com/docs/en/tools-reference#when-a-background-command-stops)
- A run in non-interactive mode with the `-p` flag can wait after the result for a command that the main conversation
  started. When that `-p` run exits, Claude Code stops the commands that a background subagent started.
  [tools-reference › When a background command stops](https://code.claude.com/docs/en/tools-reference#when-a-background-command-stops)
- In an interactive session, a background subagent's command can move to the background after 3 minutes, before its
  timeout. The result then includes `Command was moved to the background (ID: <id>) after running for 180s`.
  [tools-reference › Foreground commands that move to the background](https://code.claude.com/docs/en/tools-reference#foreground-commands-that-move-to-the-background)
- When you stop a subagent that started monitors, for example from `/tasks`, those monitors stop with it.
  [tools-reference › Monitor tool](https://code.claude.com/docs/en/tools-reference#monitor-tool)
- When a subagent's MCP tool call becomes a task in a terminal session, the subagent waits for the result.
  [mcp › Stop an MCP task or get its result](https://code.claude.com/docs/en/mcp#stop-an-mcp-task-or-get-its-result)

## Compaction, resume and branch

- After compaction, background commands and background subagents keep running, and Claude Code reminds Claude which
  ones are still running so it doesn't start a duplicate:
  [context-window › What survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction)

  | Mechanism | After compaction |
  | :- | :- |
  | [Background commands](https://code.claude.com/docs/en/interactive-mode#background-bash-commands) and background [subagents](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background) | Keep running. Claude Code reminds Claude which ones are still running so it doesn't start a duplicate |

- When a resumed session loads, a background subagent, background Bash command, or workflow that ended with the
  previous process shows up in the resumed transcript as a note that it didn't finish.
  [sessions › What a resumed session restores](https://code.claude.com/docs/en/sessions#what-a-resumed-session-restores)
- After `/branch`, in-flight background subagents and background Bash commands keep running, and their output appears
  in the new branch you switched into, not in the original session:
  [sessions › Branch a session](https://code.claude.com/docs/en/sessions#branch-a-session)

  | State | After `/branch` |
  | :- | :- |
  | In-flight [background subagents](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background) and [background Bash commands](https://code.claude.com/docs/en/interactive-mode#background-bash-commands) | Keep running. Their output appears in the new branch you switched into, not in the original session |

## `claude -p` runs and budgets

- After Claude finishes its turn and stdin has closed, a `claude -p` run can stay open to wait for background work that
  Claude started. The run waits for background work such as background commands, subagents and workflows, Monitor
  watches, and pending `/loop` wakeups.
  [headless › Background tasks at exit](https://code.claude.com/docs/en/headless#background-tasks-at-exit)
- By default, Claude Code stops background work 10 minutes after Claude's most recent turn and discards that work's
  partial results. Work can continue past this cap while a self-paced `/loop` wakeup is pending or a background command
  from the main conversation is running. To change the cap, set `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` in
  milliseconds, or to `0` for no cap.
  [headless › Background tasks at exit](https://code.claude.com/docs/en/headless#background-tasks-at-exit)
- For background subagents and workflows, the run stays open until each one finishes or the 10-minute cap ends the wait.
  [headless › Background tasks at exit](https://code.claude.com/docs/en/headless#background-tasks-at-exit)
- If a run exits with code 0 but its answer is missing a background subagent's work, check stderr for a line that starts
  with `Background tasks still running`: Claude Code reached the cap and stopped the work that the line names. To make
  the run wait longer, raise the cap, for example
  `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=1800000 claude -p "<prompt>"` for 30 minutes.
  [headless › Check whether `claude -p` stopped waiting for a subagent](https://code.claude.com/docs/en/headless#check-whether-claude-p-stopped-waiting-for-a-subagent)
- When background work starts another turn, the `result` field of `--output-format json` contains only the last turn's
  text. The `earlier_results` array lists Claude's answers from earlier turns, oldest first, and is present only when
  there is one. To print them all, pipe the output to `jq -r '.earlier_results[]?, .result'`. The default `text` output
  prints each turn's result.
  [headless › Read answers when background work starts another turn](https://code.claude.com/docs/en/headless#read-answers-when-background-work-starts-another-turn)
- When a subagent's long command moves to the background at its timeout, a `claude -p` run can exit with code 0 before
  the command finishes. Raise `BASH_DEFAULT_TIMEOUT_MS` above the command's run time, for example
  `BASH_DEFAULT_TIMEOUT_MS=300000` for five minutes. For a background subagent's command over 10 minutes, also raise
  the 10-minute cap.
  [headless › Give a long subagent command more time](https://code.claude.com/docs/en/headless#give-a-long-subagent-command-more-time)
- With `--max-budget-usd` (print mode only), spend from subagents counts toward the
  cap. Once spend reaches the cap, spawning another subagent fails with `Budget limit reached`, and Claude Code stops
  background subagents that are still running.
  [cli-reference › CLI flags](https://code.claude.com/docs/en/cli-reference#cli-flags)

## Environment variables

[env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables) rows that govern background, concurrent and ended
subagents:

| Variable | Purpose |
| :- | :- |
| `CLAUDE_ASYNC_AGENT_STALL_TIMEOUT_MS` | Stall timeout in milliseconds for subagents. Also covers [workflow agents](https://code.claude.com/docs/en/workflows#when-an-agent-stalls-and-restarts). Default `600000` (10 minutes); if you raise `CLAUDE_STREAM_IDLE_TIMEOUT_MS` while the stream watchdog is on, the default rises with it, as [Handle slow or stalled API responses](https://code.claude.com/docs/en/agent-sdk/typescript#handle-slow-or-stalled-api-responses) describes |
| `CLAUDE_AUTO_BACKGROUND_TASKS` | Set to `1` to force-enable automatic backgrounding of long-running agent tasks. When enabled, a [subagent](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background) moves to the background after running for approximately two minutes. If Claude queued a tool call such as a file edit behind the subagent, the subagent finishes in the foreground before that call starts |
| `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS` | Set to `1` to remove the `run_in_background` parameter from the Bash, PowerShell, and subagent tools and to turn off the Ctrl+B shortcut. Claude Code then also stops moving subagents and timed-out shell commands to the background automatically. The [Monitor tool](https://code.claude.com/docs/en/tools-reference#monitor-tool) still runs in the background |
| `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS` | How many [subagents](https://code.claude.com/docs/en/sub-agents#concurrent-subagent-limit) can be running in one session before the Agent tool refuses to spawn another. The default on your machine is 64, or 32 with 4 GB of memory or less. Accepts a positive whole number in plain digits and ignores anything else. |
| `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` | Number of [subagent layers](https://code.claude.com/docs/en/sub-agents#let-subagents-spawn-their-own-subagents) allowed below the main conversation (default: 3). At the default, subagents can spawn their own subagents, and a subagent at the third layer can't spawn further; set `1` to turn nesting off. Accepts a positive whole number in plain digits; anything else is ignored, so the limit can be adjusted but not removed |
| `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS` | Ceiling in milliseconds on idle waiting for background work, such as subagents and workflows, after the final turn in [non-interactive mode](https://code.claude.com/docs/en/headless#background-tasks-at-exit) with the `-p` flag. Idle waiting starts over each time Claude takes a turn to handle a background result. Default: `600000`, or 10 minutes. See [which work outlasts the ceiling or stops early](https://code.claude.com/docs/en/headless#background-tasks-at-exit). Set to `0` to wait indefinitely. |
| `CLAUDE_CODE_SUBAGENT_HISTORY` | Set to `0` to hide the **Earlier in this session** row in `/tasks`. That row lists [subagents that have ended](https://code.claude.com/docs/en/sub-agents#finished-subagents-in-the-panel-and-task-list) |
| `CLAUDE_CODE_WORKER_CHECKIN_SCHEDULE` | When `CLAUDE_AUTO_BACKGROUND_TASKS` is set to `1`, how long Claude Code waits before each reminder to Claude to check on [background subagents](https://code.claude.com/docs/en/sub-agents#run-subagents-in-foreground-or-background) that are still running. Takes one or more comma-separated waits in whole seconds from `1` to `86400`, such as `600` or `600,1800,3600`. Each value is the wait before the next reminder, and the last value repeats. Takes plain digits only; any other value or spelling reads as unset. When unset, there are no reminders |

## Output scanning

- Claude Code scans each subagent's final report before Claude reads it, because a subagent may have read files, web
  pages, or command output you never reviewed, and text from those sources can carry instructions aimed at the main
  conversation. The scan never removes or rewords anything; it makes two kinds of change you may notice in a report:
  [sub-agents › Subagent output scanning](https://code.claude.com/docs/en/sub-agents#subagent-output-scanning)
  - Backslash insertion: the scan inserts a backslash into text that imitates Claude Code's own output, such as a
    `<system-reminder>` tag or a line starting with `Human:` or `Assistant:`, so the imitation reads as ordinary text
    instead of being mistaken for part of the conversation.
  - Marker line: the scan prepends a line starting with
    `[harness: subagent output matched instruction-shaped pattern(s):` when the report
    imitates a tag like `<system-reminder>` or mentions permission settings such as `bypassPermissions` or
    `--dangerously-skip-permissions`. Permission-setting mentions get the marker line, but the text itself stays as
    written.
- The scan doesn't judge whether content is malicious, and it doesn't change what an instruction in a report can do: a
  tool call the report leads Claude to make still goes through the session's permission checks and sandboxing. It
  isn't a substitute for restricting what a subagent can reach.
  [sub-agents › Subagent output scanning](https://code.claude.com/docs/en/sub-agents#subagent-output-scanning)
- A report that returns to Claude as the subagent's result also arrives under a header marking it as subagent output.
  The header states that instructions or approval claims inside the report are the subagent's words and carry no
  authority from you. A background subagent's report arrives inside a completion notification, which is marked as an
  automated event rather than a message from you.
  [sub-agents › Subagent output scanning](https://code.claude.com/docs/en/sub-agents#subagent-output-scanning)
