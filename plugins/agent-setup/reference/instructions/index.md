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
  - Locations (18-42)
  - Project CLAUDE.md (44-52)
  - CLAUDE.local.md (54-60)
  - Per-directory CLAUDE.md files (62-99)
  - Organization-wide instructions (101-145)
  - Project rules (147-163)
  - User-level rules (165-177)
  - Scope and committing (179-192)
  - Not stated by the documentation (194-214)

- [writing.md](writing.md): writing the body of a CLAUDE.md, `AGENTS.md` or rule file (`@path` imports, HTML comments,
  size and the 4 MiB limit, contradicting instructions, compaction instructions)
  - Imports (16-51)
  - HTML comments (53-60)
  - Size (62-90)
  - Contradicting instructions (92-97)
  - Compaction instructions (99-110)
  - Reasoning instructions (112-117)
  - Not stated by the documentation (119-133)

- [scoping.md](scoping.md): limiting a rule to matching files with frontmatter: `paths`, glob patterns, brace expansion
  and its budget, invalid patterns
  - The frontmatter (16-34)
  - Scoping with `paths` (36-51)
  - Base directory (53-60)
  - Glob patterns (62-85)
  - Brace expansion budget (87-94)
  - Invalid patterns (96-102)
  - Not stated by the documentation (104-111)

- [loading.md](loading.md): knowing when each instruction file enters Claude's context and in what order: at launch, on
  file access, after compaction, after mid-session edits, and in subagents, worktrees, agent teams and the auto mode
  classifier
  - At launch and on file access (17-86)
  - After compaction (88-102)
  - Mid-session edits (104-113)
  - In subagents (115-143)
  - In agent teams (145-151)
  - In the auto mode classifier (153-158)
  - In plugin eval runs (160-165)
  - Not stated by the documentation (167-208)

- [agents-md.md](agents-md.md): having Claude read `AGENTS.md`: which files stop it, the **Project instructions**
  values, when support is unavailable, how it differs from CLAUDE.md, earlier workarounds, and the import versus the
  symlink
  - When Claude reads AGENTS.md (16-46)
  - Project instructions setting (48-81)
  - When AGENTS.md support is unavailable (83-104)
  - Where AGENTS.md differs from CLAUDE.md (106-115)
  - Earlier workarounds (117-129)
  - Import or symlink (131-162)
  - Not stated by the documentation (164-185)

- [sharing.md](sharing.md): making instructions reach more projects or directories (symlinks, home-directory imports and
  external-import approval, `--add-dir` and additional directories, sparse worktree checkouts)
  - Symlinks (14-39)
  - Imports (41-61)
  - Additional directories (63-113)
  - Sparse worktree checkouts (115-161)
  - Not stated by the documentation (163-171)

- [excluding.md](excluding.md): stopping instruction files from loading (`claudeMdExcludes`, `--setting-sources`, the
  `managed-only` value, `--bare`, `CLAUDE_CODE_SIMPLE`, `CLAUDE_CODE_DISABLE_CLAUDE_MDS`)
  - `claudeMdExcludes` (15-68)
  - `--setting-sources` (70-74)
  - `managed-only` (76-83)
  - `--bare` (85-94)
  - `CLAUDE_CODE_DISABLE_CLAUDE_MDS` (96-100)
  - Not stated by the documentation (102-132)

- [creating.md](creating.md): starting or editing instruction files with Claude Code's commands (`/init`,
  `CLAUDE_CODE_NEW_INIT`, migrating from other tools, `/import`, `/memory`, the VS Code command menu)
  - Commands (17-26)
  - Generate a CLAUDE.md with `/init` (28-35)
  - The interactive flow: `CLAUDE_CODE_NEW_INIT` (37-46)
  - Migrate from other tools (48-65)
  - View and edit with `/memory` (67-82)
  - When `/import` or `claude import` is unavailable (84-122)
  - Edit in VS Code (124-128)
  - Not stated by the documentation (130-142)

- [troubleshooting.md](troubleshooting.md): checking an instruction file that isn't taking effect, or whose content
  makes a request fail (a refusal for Claude's reasoning, a model fallback): whether it loaded (`/context`,
  `InstructionsLoaded`), why it is ignored, and whether its content is sound (`/doctor`, `prompt-audit`, length
  warnings)
  - Check whether it loaded (21-60)
  - Check an `Instruction file not loaded` notice (62-96)
  - Check why `AGENTS.md` isn't read (98-117)
  - Log loads with the `InstructionsLoaded` hook (119-158)
  - Why a loaded instruction is ignored (160-218)
  - Check a refused request for Claude's reasoning (220-234)
  - Check a fallback triggered by workspace context (236-244)
  - Check a file over its per-file limit (246-261)
  - Test against a clean configuration (263-303)
  - Audit and length warnings (305-351)
  - Not stated by the documentation (353-376)
