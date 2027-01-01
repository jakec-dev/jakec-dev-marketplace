# Loading instruction files

When each CLAUDE.md file and rule enters Claude's context and in what order: at launch, on file access, after
compaction, after mid-session edits, and in subagents, worktrees, agent teams and the auto mode classifier.

## Contents

- [At launch and on file access](#at-launch-and-on-file-access)
- [After compaction](#after-compaction)
- [Mid-session edits](#mid-session-edits)
- [In subagents](#in-subagents)
- [In agent teams](#in-agent-teams)
- [In the auto mode classifier](#in-the-auto-mode-classifier)
- [In plugin eval runs](#in-plugin-eval-runs)
- [Not stated by the documentation](#not-stated-by-the-documentation)

## At launch and on file access

- Claude Code loads `CLAUDE.md` and `CLAUDE.local.md` from your current working directory and the directories above
  it. Those files in the directory hierarchy above the working directory are loaded at launch.
  [memory › How CLAUDE.md files load](https://code.claude.com/docs/en/memory#how-claude-md-files-load),
  [memory › Choose where to put CLAUDE.md files](https://code.claude.com/docs/en/memory#choose-where-to-put-claude-md-files),
  [large-codebases › Layer CLAUDE.md files by directory](https://code.claude.com/docs/en/large-codebases#layer-claude-md-files-by-directory)
- Claude Code skips the filesystem root when it checks parent directories: if you start in `/app`, put your
  instructions in `/app/CLAUDE.md` instead of `/CLAUDE.md`.
  [memory › How CLAUDE.md files load](https://code.claude.com/docs/en/memory#how-claude-md-files-load)
- The `CLAUDE_CODE_AUTOMOUNT_ROOTS` environment variable names automount root folders for Claude Code to skip when it
  looks in the folders above your working directory for files such as `CLAUDE.md`. Set it when those lookups wait on
  your automounter: absolute paths with no symlink in them, separated with `:` on Unix or `;` on Windows.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- CLAUDE.md scopes load from broadest scope to most specific (managed policy, user, project, local), so a project
  instruction appears in context after a user instruction.
  [memory › Choose where to put CLAUDE.md files](https://code.claude.com/docs/en/memory#choose-where-to-put-claude-md-files)
- All discovered files are concatenated into context rather than overriding each other. Across the directory tree,
  content is ordered from the highest directory down to your working directory, so instructions
  closer to where you launched Claude are read last. Within each directory,
  `CLAUDE.local.md` is appended after `CLAUDE.md`, so it is the last thing Claude reads at that level.
  [memory › How CLAUDE.md files load](https://code.claude.com/docs/en/memory#how-claude-md-files-load)
- Claude also discovers `CLAUDE.md` and `CLAUDE.local.md` files in subdirectories under your current working
  directory. Instead of loading them at launch, Claude Code loads each one once Claude reads, writes, or edits another
  file in that subdirectory. Reading includes viewing the file with a Bash command that counts as a read.
  `claudeMdExcludes` can skip other teams' files in a large monorepo.
  [memory › How CLAUDE.md files load](https://code.claude.com/docs/en/memory#how-claude-md-files-load),
  [memory › Choose where to put CLAUDE.md files](https://code.claude.com/docs/en/memory#choose-where-to-put-claude-md-files),
  [large-codebases › Layer CLAUDE.md files by directory](https://code.claude.com/docs/en/large-codebases#layer-claude-md-files-by-directory)
- The Bash commands that count as a read are `cat`, `nl`, `bat`, `batcat`, `head`, `tail`, `sed -n 'X,Yp'`, `grep`,
  `egrep`, `fgrep`, and `rg`, each run on one file with no pipes or redirects. When Claude views a file this way,
  Claude Code also loads any subdirectory `CLAUDE.md` and path-scoped rules that apply to that file.
  [tools-reference › Edit tool behavior](https://code.claude.com/docs/en/tools-reference#edit-tool-behavior)
- When Claude enters a path outside the repository's `.claude/worktrees/` directory, the move takes project
  configuration such as `CLAUDE.md` to that location.
  [worktrees › Ask Claude to create a worktree](https://code.claude.com/docs/en/worktrees#ask-claude-to-create-a-worktree)
- In a worktree session you start from the desktop app, Claude Code reads project configuration such as settings from
  the main checkout's root, but `CLAUDE.md` files and `.claude/rules/` still load from the worktree. Some of these
  sessions, such as an SSH session opened on a subfolder of the repository, read project configuration in the worktree
  instead.
  [worktrees › Worktree sessions from the desktop app](https://code.claude.com/docs/en/worktrees#worktree-sessions-from-the-desktop-app)
- In a prompt, @ file references add `CLAUDE.md` in the file's directory and parent directories to context.
  [common-workflows › Reference files and directories](https://code.claude.com/docs/en/common-workflows#reference-files-and-directories)
- When you run `/cd <path>` to move the session to a different primary working directory, Claude Code keeps the
  conversation and loads the new directory's `CLAUDE.md`.
  [permissions › Move the session to another directory](https://code.claude.com/docs/en/permissions#move-the-session-to-another-directory)
- Rules without `paths` frontmatter in the project's `.claude/rules/` are loaded at launch with the same priority as
  `.claude/CLAUDE.md`. Rules without it in `~/.claude/rules/` load at session start.
  [memory › Set up rules](https://code.claude.com/docs/en/memory#set-up-rules),
  [claude-directory › Explore the directory](https://code.claude.com/docs/en/claude-directory#explore-the-directory)
- A subdirectory's `.claude/rules/` files load on demand, like that subdirectory's CLAUDE.md.
  [memory › Set up rules](https://code.claude.com/docs/en/memory#set-up-rules)
- A path-scoped rule loads when Claude uses the Read, Write, or Edit tool on a matching file. It also loads when
  Claude views a matching file with a Bash command that counts as a read.
  [memory › Path-specific rules](https://code.claude.com/docs/en/memory#path-specific-rules)
- If Claude changes a matching file with a shell command such as `sed -i`, the path-scoped rule doesn't load. To give
  Claude the rule's instructions for those changes too, put them in a rule that loads when a session starts.
  [memory › Path-specific rules](https://code.claude.com/docs/en/memory#path-specific-rules)
- Claude Code loads user-level rules (`~/.claude/rules/`) before project rules, so a project rule appears later in
  Claude's context than a user rule. Neither set overrides the other: if a user rule and a project rule conflict,
  Claude may follow either one, so keep the two consistent.
  [memory › User-level rules](https://code.claude.com/docs/en/memory#user-level-rules)
- Claude Code orders each request so content that rarely changes between turns comes first. CLAUDE.md and unscoped
  rules sit in the project context layer, after the system prompt and before the conversation. The third column
  gives common triggers rather than an exhaustive list.
  [prompt-caching › How the cache is organized](https://code.claude.com/docs/en/prompt-caching#how-the-cache-is-organized)

  | Layer | Content | Changes when |
  | - | - | - |
  | Project context | CLAUDE.md, auto memory, unscoped rules | Session starts, or after `/clear` or `/compact` |

## After compaction

- When a long session compacts, Claude Code summarizes the conversation history to fit the context window.
  [context-window › What survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction)

  | Mechanism | After compaction |
  | :- | :- |
  | Project-root CLAUDE.md and unscoped rules | Reloaded from disk |
  | Rules with `paths:` frontmatter | Claude Code reloads them [on demand](https://code.claude.com/docs/en/memory#path-specific-rules) |
  | A subdirectory's CLAUDE.md and `.claude/rules/` files | Claude Code reloads them [on demand](https://code.claude.com/docs/en/memory#how-claude-md-files-load) |

- Path-scoped rules and nested CLAUDE.md files load into the conversation history on demand, so compaction can
  summarize them away with everything else. To keep a rule across compaction, put it in the project-root
  `.claude/rules/` without `paths:` frontmatter, or move it to the project-root CLAUDE.md.
  [context-window › What survives compaction](https://code.claude.com/docs/en/context-window#what-survives-compaction)

## Mid-session edits

- Project-root and user-level CLAUDE.md files are read once at session start and held in memory. Editing them
  mid-session does not invalidate the cache, but the edit also doesn't apply: Claude keeps working with the version
  loaded at session start, and the new content loads on the next `/clear`, `/compact`, or restart.
  [prompt-caching › Editing CLAUDE.md mid-session](https://code.claude.com/docs/en/prompt-caching#editing-claude-md-mid-session)
- Nested CLAUDE.md files in subdirectories and rules with `paths:` frontmatter load later, on demand. Editing one
  before it loads does take effect. After it loads, the content is part of the conversation history, so a mid-session
  edit doesn't retroactively change it.
  [prompt-caching › Editing CLAUDE.md mid-session](https://code.claude.com/docs/en/prompt-caching#editing-claude-md-mid-session)

## In subagents

- A non-fork subagent's initial context contains every level of the CLAUDE.md hierarchy the main conversation loads,
  including `~/.claude/CLAUDE.md`, project rules, `CLAUDE.local.md`, managed policy files, and any `AGENTS.md` files
  loaded as project instructions. The built-in Explore, Plan, and `web-fetch` agents skip this. A fork inherits the
  parent conversation instead.
  [sub-agents › What loads at startup](https://code.claude.com/docs/en/sub-agents#what-loads-at-startup)
- The `web-fetch` subagent starts without your CLAUDE.md files, including your organization's managed one, so
  instructions there about which pages to fetch don't reach it: restrict fetches with `WebFetch` permission rules.
  [tools-reference › Rules, hooks, and CLAUDE.md with the web-fetch subagent](https://code.claude.com/docs/en/tools-reference#rules-hooks-and-claude-md-with-the-web-fetch-subagent)
- A subagent whose definition sets `omitClaudeMd` loads only the managed policy files, or none at all when the
  definition comes from managed settings. For Explore, Plan, and subagents with `omitClaudeMd`, a subdirectory's
  `CLAUDE.md` and matching path-scoped rules still load when the subagent works with files there. To launch one of
  your own subagents without the user, project, and local CLAUDE.md files, set `omitClaudeMd: true` in its
  frontmatter or `--agents` JSON. `omitClaudeMd` is ignored when the agent runs as the main session agent via
  `--agent` or the `agent` setting: `CLAUDE.md` files and project memory then still load through the normal message
  flow.
  [sub-agents › What loads at startup](https://code.claude.com/docs/en/sub-agents#what-loads-at-startup),
  [sub-agents › Frontmatter reference](https://code.claude.com/docs/en/sub-agents#supported-frontmatter-fields),
  [sub-agents › Invoke subagents explicitly](https://code.claude.com/docs/en/sub-agents#invoke-subagents-explicitly)
- The main conversation still has your CLAUDE.md when it reads these subagents' results, so most rules don't
  need to reach the subagent itself. If a rule must, such as "ignore the `vendor/` directory," restate it in the
  prompt you give Claude when delegating.
  [sub-agents › What loads at startup](https://code.claude.com/docs/en/sub-agents#what-loads-at-startup)
- A subagent in its own worktree takes the instruction files it starts with from your main conversation, not from
  its worktree. When that worktree is in the default location under `.claude/worktrees/`, the subagent also doesn't load
  the `CLAUDE.md` file or `.claude/rules/` directory at the worktree's root as it reads files there, even if those
  differ on the worktree's branch.
  [worktrees › Isolate subagents with worktrees](https://code.claude.com/docs/en/worktrees#isolate-subagents-with-worktrees)

## In agent teams

- Each teammate has its own context window. When spawned, a teammate loads the same project context as a regular
  session, including CLAUDE.md.
  [agent-teams › Context and communication](https://code.claude.com/docs/en/agent-teams#context-and-communication)
- If you start the lead with `--setting-sources`, teammates load from the same restricted list of sources.
  [agent-teams › Context and communication](https://code.claude.com/docs/en/agent-teams#context-and-communication)

## In the auto mode classifier

- The classifier reads the CLAUDE.md content that loads at launch. Files that load on demand, such as a CLAUDE.md in
  a subdirectory of your working directory or a path-scoped rule, aren't added to that content when they load. Put an
  instruction like "never force push" in your project-root CLAUDE.md to steer both Claude and the classifier.
  [auto-mode-config › Where the classifier reads configuration](https://code.claude.com/docs/en/auto-mode-config#where-the-classifier-reads-configuration)

## In plugin eval runs

- In a `claude plugin eval` run, the agent under test runs as a `claude -p` child process with only the plugin loaded.
  Your user settings and `CLAUDE.md` files are absent, and no `.claude/` directory or `CLAUDE.md` loads from above the
  workspace or inside it, even one a `scaffold_script` wrote.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)

## Not stated by the documentation

- @ file references in a prompt are stated to add `CLAUDE.md`; the documentation does not say whether they also add
  `CLAUDE.local.md` or path-scoped rules that match the file.
  [common-workflows › Reference files and directories](https://code.claude.com/docs/en/common-workflows#reference-files-and-directories)
- `/cd` is stated to load the new directory's `CLAUDE.md`; the documentation does not say whether it also loads that
  directory's `CLAUDE.local.md`, rules or parent directories' files, or whether the previous directory's CLAUDE.md
  stays in context.
  [permissions › Move the session to another directory](https://code.claude.com/docs/en/permissions#move-the-session-to-another-directory)
- The scope order (managed, user, project, local) puts local last, while within each directory `CLAUDE.local.md`
  follows that directory's `CLAUDE.md` with the tree ordered from the highest
  directory down. The documentation does not reconcile the two
  orders or say where `~/.claude/CLAUDE.md` falls relative to the directory tree.
  [memory › Choose where to put CLAUDE.md files](https://code.claude.com/docs/en/memory#choose-where-to-put-claude-md-files)
- The documentation does not say where `.claude/CLAUDE.md` comes in a directory's order relative to `CLAUDE.md` and
  `CLAUDE.local.md`, or what happens when a directory has both `CLAUDE.md` and `.claude/CLAUDE.md`.
  [memory › How CLAUDE.md files load](https://code.claude.com/docs/en/memory#how-claude-md-files-load)
- Mid-session edits are described for CLAUDE.md files and path-scoped rules; for unscoped rules the documentation
  gives only the project context layer's common triggers (session start, `/clear`, `/compact`), and does not say
  outright that an edit to an unscoped rule waits for one of them. It also does not say whether an edit to a
  `CLAUDE.local.md` above the working directory waits the same way.
  [prompt-caching › Editing CLAUDE.md mid-session](https://code.claude.com/docs/en/prompt-caching#editing-claude-md-mid-session)
- The documentation does not say whether a path-scoped rule or a subdirectory's CLAUDE.md loads when a subagent in a
  worktree outside the default location reads a matching file.
  [sub-agents › What loads at startup](https://code.claude.com/docs/en/sub-agents#what-loads-at-startup),
  [worktrees › Isolate subagents with worktrees](https://code.claude.com/docs/en/worktrees#isolate-subagents-with-worktrees)
- The documentation does not say whether, or when, `.claude/rules/` directories above the working directory load.
  The `claudeMdExcludes` example excludes a rules directory from a parent folder, and an Agent SDK page lists
  `.claude/rules/*.md` in every parent directory for its own surface.
  [memory › Set up rules](https://code.claude.com/docs/en/memory#set-up-rules)
- The documentation does not say in what order the files in `.claude/rules/` load, or whether unscoped rules come
  before or after `.claude/CLAUDE.md`, which they share a priority with.
  [memory › Set up rules](https://code.claude.com/docs/en/memory#set-up-rules)
- A Bash command that counts as a read loads a matching path-scoped rule or subdirectory CLAUDE.md; the
  documentation does not say whether one that printed none of the file's text, as when a search matches nothing,
  still loads them. It says such a command still leaves the read-before-edit check in place.
  [tools-reference › Edit tool behavior](https://code.claude.com/docs/en/tools-reference#edit-tool-behavior)
- The documentation does not say how deep below the working directory `.claude/rules/` directories in subdirectories
  are found, whether a `paths` field in such a rule must also match, or when a mid-session edit to one takes effect,
  which it states for path-scoped rules and nested CLAUDE.md files.
  [memory › Set up rules](https://code.claude.com/docs/en/memory#set-up-rules),
  [prompt-caching › Editing CLAUDE.md mid-session](https://code.claude.com/docs/en/prompt-caching#editing-claude-md-mid-session)
