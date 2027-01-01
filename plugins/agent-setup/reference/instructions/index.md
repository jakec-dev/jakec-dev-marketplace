# Instructions

Instruction files are the markdown files Claude Code loads as instructions: CLAUDE.md, `.claude/CLAUDE.md`,
`CLAUDE.local.md`, `AGENTS.md`, the files they import, and rules in `.claude/rules/` or `~/.claude/rules/`. Read the
key facts first; they are what models most often get wrong. Then read only the sections your task needs.

## Contents

- [Key facts](#key-facts)
- [Topics](#topics)

## Key facts

- By default a `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` in the working directory or above it stops Claude
  reading `AGENTS.md` directly; a `CLAUDE.md` that imports `@AGENTS.md` still brings it in. `~/.claude/CLAUDE.md`, the
  managed CLAUDE.md and `.claude/rules/` don't count.
  See [agents-md.md › When Claude reads AGENTS.md](agents-md.md).
- **Project instructions** set under `pluginConfigs` in project or local settings files is ignored; it belongs in
  `~/.claude/settings.json`, a `--settings` file or managed settings.
  See [agents-md.md › Project instructions setting](agents-md.md).
- `claudeMd` is honoured in managed and policy settings only; setting it in user, project or local settings has no
  effect.
  See [placing.md › Organization-wide instructions](placing.md).
- An import path containing spaces needs a backslash before each space; a path wrapped in quotes isn't imported. On
  Windows, separate folders with forward slashes; with backslashes the file isn't loaded.
  See [writing.md › Imports](writing.md).
- Editing a project-root or user-level CLAUDE.md mid-session doesn't apply until the next `/clear`, `/compact` or
  restart.
  See [loading.md › Mid-session edits](loading.md).
- A personal rule for every project goes in `~/.claude/rules/`, or `$CLAUDE_CONFIG_DIR/rules/` if you set
  `CLAUDE_CONFIG_DIR`, not the project's `.claude/rules/`.
  See [placing.md › User-level rules](placing.md).
- A `.claude/rules/` symlink whose target is outside the working directory is treated like an external import: its
  rules don't load until external imports are approved, and then only the ones without `paths` load.
  See [sharing.md › Symlinks](sharing.md).
- A literal `[` in a `paths` pattern must be escaped, inside single quotes, as in `'photos \[2024/**'`; a `[` that can't
  be read as a bracket expression makes the pattern invalid, so it matches nothing.
  See [scoping.md › Invalid patterns](scoping.md).
- A `paths` pattern is relative to the rule's base directory: `*.md` matches `.md` files anywhere under it, `/*.md`
  only those directly in it, and `src/components/*.tsx` only files directly in that folder, not in subfolders.
  See [scoping.md › Glob patterns](scoping.md).
- `paths` is the only frontmatter field a rule reads, and any other field is ignored without an error. The opening
  `---` must be the file's first line; if the YAML doesn't parse, the rule loads as if it had no `paths`.
  See [scoping.md › The frontmatter](scoping.md).
- A rule without `paths` in the project's `.claude/rules/` loads at launch, with the same priority as
  `.claude/CLAUDE.md`; a path-scoped rule loads when Claude uses the Read, Write or Edit tool on a matching file, or
  views it with a Bash command that counts as a read, such as `cat` or `head` on a single file. A shell command that
  changes a matching file, such as `sed -i`, doesn't load it.
  See [loading.md › At launch and on file access](loading.md).
- A subdirectory CLAUDE.md or a rule that loads on demand, over its per-file limit (40,000 characters on a 200K
  context window), reaches Claude only as its start, with a note to read the rest; until Claude does, the later
  instructions aren't in its context.
  See [writing.md › Size](writing.md).
- If you or anyone who clones the repository works on Windows, a `CLAUDE.md` symlinked to `AGENTS.md` can check out
  as a one-line text file unless `core.symlinks` is enabled, leaving no instructions; use the `@AGENTS.md` import.
  See [agents-md.md › Import or symlink](agents-md.md).
- User-level rules load before project rules, and neither overrides the other: if they conflict, Claude may follow
  either.
  See [loading.md › At launch and on file access](loading.md).
- A `paths` list has one brace-expansion budget of 1,000 expanded patterns and 4 MiB; a pattern over it is used
  unexpanded and matches no files.
  See [scoping.md › Brace expansion budget](scoping.md).
- The auto mode classifier reads the CLAUDE.md content that loads at launch, not files that load on demand, so put a
  rule it must follow in the project-root CLAUDE.md.
  See [loading.md › In the auto mode classifier](loading.md).
- Compaction can summarise path-scoped rules and nested CLAUDE.md files away with the rest of the conversation; to keep
  a rule, put it in the project root's `.claude/rules/` without `paths`, or in the project-root CLAUDE.md.
  See [loading.md › After compaction](loading.md).
- A non-fork subagent starts with every level of CLAUDE.md files and project rules the main conversation loads; the
  built-in Explore, Plan and `web-fetch` agents skip them, and a subagent with `omitClaudeMd` loads only managed policy
  files, or none when its definition comes from managed settings; `omitClaudeMd` is ignored for an agent run with
  `--agent`.
  See [loading.md › In subagents](loading.md).
- A subagent in its own worktree in the default location under `.claude/worktrees/` doesn't load the `CLAUDE.md` file or
  `.claude/rules/` directory at the worktree's root as it reads files there, even if those differ on the worktree's
  branch.
  See [loading.md › In subagents](loading.md).
- CLAUDE.md files and rules in a directory added with `--add-dir` load only with
  `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD` set, and even then the directory's rules that set `paths` don't
  load; the `additionalDirectories` setting never loads them.
  See [sharing.md › Additional directories](sharing.md).
- Root-level directories are not checked out in a sparse worktree, so include `.claude` in `worktree.sparsePaths` if
  you want the repository root's `.claude/settings.json` or `.claude/rules/` available inside the worktree.
  See [sharing.md › Sparse worktree checkouts](sharing.md).
- `claudeMdExcludes` patterns match absolute paths, so start a relative-style pattern with `**/`; they can exclude
  rules files as well as CLAUDE.md files, but not a managed policy CLAUDE.md.
  See [excluding.md › `claudeMdExcludes`](excluding.md).
- Project rules are skipped if `project` is excluded from `--setting-sources`, including rules that load on demand,
  such as path-scoped rules and rules in nested `.claude/rules/` directories.
  See [excluding.md › `--setting-sources`](excluding.md).
- With **Project instructions** set to `managed-only`, a subdirectory's `CLAUDE.md` and `.claude/rules/` files, and
  path-scoped rules, still load on demand.
  See [excluding.md › `managed-only`](excluding.md).
- In a `claude plugin eval` run your user settings and `CLAUDE.md` files are absent, and no `.claude/` directory or
  `CLAUDE.md` loads from above the workspace or inside it, even one a `scaffold_script` wrote.
  See [loading.md › In plugin eval runs](loading.md).

## Topics

- [placing.md](placing.md): deciding where an instruction file or rule goes and what it is called (managed, user,
  project `./CLAUDE.md` or `./.claude/CLAUDE.md`, per-directory files, `CLAUDE.local.md`, the managed `claudeMd`
  setting, project and user `.claude/rules/`)
  - Locations
  - Project CLAUDE.md
  - CLAUDE.local.md
  - Per-directory CLAUDE.md files
  - Organization-wide instructions
  - Project rules
  - User-level rules
  - Scope and committing
  - Not stated by the documentation

- [writing.md](writing.md): writing the body of a CLAUDE.md, `AGENTS.md` or rule file (`@path` imports, HTML comments,
  size and the 4 MiB limit, contradicting instructions, compaction instructions)
  - Imports
  - HTML comments
  - Size
  - Contradicting instructions
  - Compaction instructions
  - Reasoning instructions
  - Not stated by the documentation

- [scoping.md](scoping.md): limiting a rule to matching files with frontmatter: `paths`, glob patterns, brace expansion
  and its budget, invalid patterns
  - The frontmatter
  - Scoping with `paths`
  - Base directory
  - Glob patterns
  - Brace expansion budget
  - Invalid patterns
  - Not stated by the documentation

- [loading.md](loading.md): knowing when each instruction file enters Claude's context and in what order: at launch, on
  file access, after compaction, after mid-session edits, and in subagents, worktrees, agent teams and the auto mode
  classifier
  - At launch and on file access
  - After compaction
  - Mid-session edits
  - In subagents
  - In agent teams
  - In the auto mode classifier
  - In plugin eval runs
  - Not stated by the documentation

- [agents-md.md](agents-md.md): having Claude read `AGENTS.md`: which files stop it, the **Project instructions**
  values, when support is unavailable, how it differs from CLAUDE.md, earlier workarounds, and the import versus the
  symlink
  - When Claude reads AGENTS.md
  - Project instructions setting
  - When AGENTS.md support is unavailable
  - Where AGENTS.md differs from CLAUDE.md
  - Earlier workarounds
  - Import or symlink
  - Not stated by the documentation

- [sharing.md](sharing.md): making instructions reach more projects or directories (symlinks, home-directory imports and
  external-import approval, `--add-dir` and additional directories, sparse worktree checkouts)
  - Symlinks
  - Imports
  - Additional directories
  - Sparse worktree checkouts
  - Not stated by the documentation

- [excluding.md](excluding.md): stopping instruction files from loading (`claudeMdExcludes`, `--setting-sources`, the
  `managed-only` value, `--bare`, `CLAUDE_CODE_SIMPLE`, `CLAUDE_CODE_DISABLE_CLAUDE_MDS`)
  - `claudeMdExcludes`
  - `--setting-sources`
  - `managed-only`
  - `--bare`
  - `CLAUDE_CODE_DISABLE_CLAUDE_MDS`
  - Not stated by the documentation

- [creating.md](creating.md): starting or editing instruction files with Claude Code's commands (`/init`,
  `CLAUDE_CODE_NEW_INIT`, migrating from other tools, `/import`, `/memory`, the VS Code command menu)
  - Commands
  - Generate a CLAUDE.md with `/init`
  - The interactive flow: `CLAUDE_CODE_NEW_INIT`
  - Migrate from other tools
  - View and edit with `/memory`
  - When `/import` or `claude import` is unavailable
  - Edit in VS Code
  - Not stated by the documentation

- [troubleshooting.md](troubleshooting.md): checking an instruction file that isn't taking effect, or whose content
  makes a request fail (a refusal for Claude's reasoning, a model fallback): whether it loaded (`/context`,
  `InstructionsLoaded`), why it is ignored, and whether its content is sound (`/doctor`, `prompt-audit`, length
  warnings)
  - Check whether it loaded
  - Check an `Instruction file not loaded` notice
  - Check why `AGENTS.md` isn't read
  - Log loads with the `InstructionsLoaded` hook
  - Why a loaded instruction is ignored
  - Check a refused request for Claude's reasoning
  - Check a fallback triggered by workspace context
  - Check a file over its per-file limit
  - Test against a clean configuration
  - Audit and length warnings
  - Not stated by the documentation
