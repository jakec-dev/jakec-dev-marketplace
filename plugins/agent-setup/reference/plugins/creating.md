# Creating a plugin

Starting a plugin and working on it without a marketplace: the directory layout, a minimal plugin, loading it for one
session or for every session, `claude plugin init`, `claude plugin validate`, `claude plugin test`, the checks while
you develop, converting a `.claude/` setup, and handing the plugin to a few people.

## Contents

- What a plugin is
- Plugin layout
- A minimal plugin
- Load a plugin for one session
- Session-only plugins
- Load a plugin in every session
- `claude plugin init`
- `claude plugin validate`
- The JSON validation report
- Advice on the README
- `claude plugin test`
- Check a plugin while you develop it
- Convert an existing `.claude/` setup
- Share a plugin without a marketplace

## What a plugin is

- A plugin is a directory of skills, agents, hooks, and MCP servers, plus a `plugin.json` file, called the manifest,
  that names the plugin. Claude Code loads the directory as one unit, so you can share it with others, install it in
  several projects, or publish it to a marketplace.
  [plugins/create › Create a Claude Code plugin](https://code.claude.com/docs/en/plugins/create#page-title)
- A plugin can hold any mix of [components](https://code.claude.com/docs/en/plugins/components), such as skills,
  agents, hooks, and MCP servers, and none is required.
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)
- When you move standalone skills, agents, hooks, and MCP config into a plugin, their location and names change:
  [plugins/create › Decide when to use a plugin](https://code.claude.com/docs/en/plugins/create#decide-when-to-use-a-plugin)
  - **Where the files go**: under the plugin's own directory, called the plugin root, as `skills/`, `agents/`,
    `hooks/hooks.json`, and `.mcp.json`.
  - **How they're named**: plugin skills and agents get the plugin name as a prefix, such as `/my-plugin:hello`, so
    two plugins can each provide a `hello` skill without colliding.

## Plugin layout

- Each kind of component goes in a fixed directory under the plugin root, which is the directory you pass to
  `--plugin-dir`. Add only the directories you use. The table lists the directories most plugins start with, and the
  [full layout](https://code.claude.com/docs/en/plugins/manifest-reference#standard-layout) lists the rest.
  [plugins/create › Plugin layout](https://code.claude.com/docs/en/plugins/create#plugin-layout)

  | Location | Contents |
  | :- | :- |
  | `.claude-plugin/plugin.json` | The manifest. When you load a plugin with `--plugin-dir` and it has no manifest, Claude Code names the plugin after its directory |
  | `skills/` | One `<name>/SKILL.md` directory per skill |
  | `commands/` | Flat Markdown files, the older form of skills. Use `skills/` for new plugins |
  | `agents/` | One Markdown file per subagent |
  | `hooks/hooks.json` | Hook configuration: a top-level `"hooks"` key whose value has the same shape as `hooks` in a settings file |
  | `.mcp.json` | MCP server definitions |

- Only `plugin.json` goes inside `.claude-plugin/`. Components saved there don't load.
  [plugins/create › Plugin layout](https://code.claude.com/docs/en/plugins/create#plugin-layout)
- The plugin root is the plugin's own directory, not `~/.claude/` itself. A `.mcp.json` saved at `~/.claude/.mcp.json`
  doesn't load.
  [plugins/create › Plugin layout](https://code.claude.com/docs/en/plugins/create#plugin-layout)
- You can keep a plugin anywhere, because you pass its path to Claude Code when you start a session.
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)

## A minimal plugin

- The manifest is a JSON file named `plugin.json` that tells Claude Code the plugin's name and describes it, saved as
  `<plugin>/.claude-plugin/plugin.json`:
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)

  ```json
  {
    "name": "my-first-plugin",
    "description": "A greeting plugin to learn the basics",
    "version": "1.0.0",
    "author": {
      "name": "Your Name"
    }
  }
  ```

  - **`name`**: required. It identifies the plugin and becomes the prefix on every skill and agent the plugin
    provides. Don't put spaces in it.
  - **`description`**: the text users see for the plugin in `/plugin`.
  - **`version`**: optional. Setting it keeps users on that version until you change it.
  - **`author`**: who to credit. `name` is required inside it; `email` and `url` are optional.
- Each skill is a directory under `skills/` that contains a `SKILL.md` file, such as
  `my-first-plugin/skills/hello/SKILL.md`. The skill's command combines the plugin name and the skill's name, so you
  run that one as `/my-first-plugin:hello`.
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)
- Check the manifest and the skill's frontmatter before you run anything, with
  `claude plugin validate ./my-first-plugin`. The command prints the manifest path it checked and
  `✔ Validation passed`. If it prints `✘ Validation failed` instead, fix the errors it lists and run it again.
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)
- `claude --plugin-dir ./my-first-plugin` starts a session with the plugin loaded. The plugin loads only in sessions
  you start with `--plugin-dir`.
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)
- Anthropic's `plugin-dev` plugin, from the `claude-plugins-official` marketplace, adds skills and agents for writing
  components such as skills, hooks, and MCP servers and for validating the finished plugin. Once it's installed, run
  `/plugin-dev:create-plugin` followed by a description of the plugin you want, and Claude walks you through
  designing, creating, and validating it.
  [plugins/create › Create your first plugin](https://code.claude.com/docs/en/plugins/create#create-your-first-plugin)

## Load a plugin for one session

- You don't need a marketplace to run a plugin you're writing. Load it directly from disk or a URL instead:
  [plugins/create › Develop without a marketplace](https://code.claude.com/docs/en/plugins/create#develop-without-a-marketplace)
  - `--plugin-dir`: loads a directory or `.zip` archive for one session.
  - `--plugin-url`: fetches a `.zip` archive from a URL for one session.
  - `claude plugin init`: scaffolds a plugin under `~/.claude/skills/` that loads across sessions.
- If two plugins loaded in different ways share a name, see
  [Name conflicts](https://code.claude.com/docs/en/plugins/loading#name-conflicts) for which one Claude Code keeps.
  [plugins/create › Develop without a marketplace](https://code.claude.com/docs/en/plugins/create#develop-without-a-marketplace)
- You can load a plugin for a single session from a directory or `.zip` archive on disk with `--plugin-dir`, from a
  URL with `--plugin-url`, or from an environment variable when you can't add a flag. When you edit the plugin's files
  during the session, run `/reload-plugins` to load the changes.
  [plugins/create › Load a plugin for one session](https://code.claude.com/docs/en/plugins/create#load-a-directory-or-archive-for-one-session)
- Both flags load a plugin for one session only, without installing it, and both are repeatable:
  [plugins/cli-reference › Flags that load a plugin for one session](https://code.claude.com/docs/en/plugins/cli-reference#flags-that-load-a-plugin-for-one-session)

  | Flag | Description | Example |
  | :- | :- | :- |
  | `--plugin-dir <path>` | Load a plugin from a directory or `.zip` archive, or several from a [folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins). Each flag takes one path | `claude --plugin-dir ./my-plugin --plugin-dir ./other.zip` |
  | `--plugin-url <url>` | Fetch a plugin `.zip` archive from a URL. Repeat the flag, or pass several URLs space-separated in one quoted value | `claude --plugin-url "https://example.com/a.zip https://example.com/b.zip"` |

- When you start `claude` from your shell, pass `--plugin-dir` with the plugin's root directory or a `.zip` archive of
  it. Repeat the flag to load several plugins.
  [plugins/create › Load a plugin from a directory or `.zip`](https://code.claude.com/docs/en/plugins/create#load-a-plugin-from-a-directory-or-zip)
- `--plugin-dir` takes the plugin's root directory, the one that contains `.claude-plugin/plugin.json` and the
  component directories such as `skills/`. If you point it at a marketplace root instead, Claude Code doesn't read
  `marketplace.json`, so a plugin under `plugins/` doesn't load, and you see no error. Point the flag at one plugin's
  folder, or add the marketplace.
  [plugins/create › `--plugin-dir` at a marketplace root doesn't load the plugins under `plugins/`](https://code.claude.com/docs/en/plugins/create#plugin-dir-at-a-marketplace-root-doesn’t-load-the-plugins-under-plugins/)

### A folder of plugins

- To load several plugins from one place, pass a folder that holds them, such as `--plugin-dir ./plugins`.
  [plugins/create › Load a folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins)
- If the folder has no `.claude-plugin/` directory and no plugin components at its top level, Claude Code treats it as
  a folder of plugins. Each immediate subfolder that has a `.claude-plugin/plugin.json` manifest and no leading `.` in
  its name then loads as a separate plugin. Everything else in the folder is skipped without an error.
  [plugins/create › Load a folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins)
- If a plugin in the folder doesn't load, check its subfolder's name and manifest.
  [plugins/create › Load a folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins)
- You can also pass a folder that keeps a `.claude-plugin/marketplace.json` beside its plugin folders. As long as that
  `.claude-plugin/` directory holds no `plugin.json`, the plugin folders still load. Nothing is installed or enabled
  from the marketplace file, because Claude Code doesn't read it.
  [plugins/create › Load a folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins)
- In an interactive session, you can also add and remove plugins in the folder after startup. A subfolder you add
  loads as a new plugin once its manifest exists, unless its name starts with `.`. When you remove a subfolder, its
  plugin unloads. A message appears in the session for each of these changes.
  [plugins/create › Load a folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins)
- If loading or unloading a plugin of the folder mid-conversation would
  [invalidate the prompt cache](https://code.claude.com/docs/en/prompt-caching#enabling-or-disabling-a-plugin), the
  change is held instead, and the message tells you to run `/reload-plugins` to apply it.
  [plugins/create › Load a folder of plugins](https://code.claude.com/docs/en/plugins/create#load-a-folder-of-plugins)

### A URL

- When you start `claude` from your shell, pass `--plugin-url` with the address of a `.zip` archive, such as a build
  artifact your CI publishes: `claude --plugin-url https://example.com/my-first-plugin.zip`. Claude Code downloads the
  archive at startup. To load several, repeat the flag or pass the URLs space-separated in one quoted argument.
  [plugins/create › Load a plugin from a URL](https://code.claude.com/docs/en/plugins/create#load-a-plugin-from-a-url)
- Point `--plugin-url` only at archives you control or trust.
  [plugins/create › Load a plugin from a URL](https://code.claude.com/docs/en/plugins/create#load-a-plugin-from-a-url)
- If Claude Code can't fetch the archive, or the archive is invalid, it starts without the plugin and records a plugin
  load error that you can review in the `/plugin` manager's **Errors** tab.
  [plugins/create › Load a plugin from a URL](https://code.claude.com/docs/en/plugins/create#load-a-plugin-from-a-url)

### An environment variable

- To load plugins in a session where you can't add the `--plugin-dir` flag, list their absolute paths in the
  `CLAUDE_CODE_PLUGIN_DIRS` environment variable instead. Claude Code loads each path as it loads a `--plugin-dir`
  path. These plugins load in addition to any you pass with `--plugin-dir`. Project and local settings can't set the
  variable.
  [plugins/create › Load plugins from an environment variable](https://code.claude.com/docs/en/plugins/create#load-plugins-from-an-environment-variable)
- In `CLAUDE_CODE_PLUGIN_DIRS`, separate multiple paths with `:` on Unix or `;` on Windows. Give each path as an
  absolute path or start it with `~`, because Claude Code skips relative paths.
  [env-vars › Variables](https://code.claude.com/docs/en/env-vars#variables)
- Managed settings can turn off `--plugin-dir` and `CLAUDE_CODE_PLUGIN_DIRS`.
  [plugins/create › Load plugins from an environment variable](https://code.claude.com/docs/en/plugins/create#load-plugins-from-an-environment-variable)

## Session-only plugins

- A plugin that `--plugin-dir` or `--plugin-url` loads is a session-only plugin.
  [`claude plugin list`](https://code.claude.com/docs/en/plugins/cli-reference#plugin-list) shows it only when the
  same flag precedes the subcommand, as in `claude --plugin-dir ./my-plugin plugin list`. The plugin appears as
  `<name>@inline` under a heading that begins `Session-only plugins`, and `--json` reports its `scope` as `session`.
  [plugins/cli-reference › Flags that load a plugin for one session](https://code.claude.com/docs/en/plugins/cli-reference#flags-that-load-a-plugin-for-one-session)
- When a session-only plugin shares a name with an installed plugin, Claude Code loads the session-only copy for that
  session and skips the installed one. The installed copy loads instead if you disabled the session-only copy with
  `claude plugin disable <name>@inline`, or if managed settings lock that plugin name.
  [plugins/cli-reference › Flags that load a plugin for one session](https://code.claude.com/docs/en/plugins/cli-reference#flags-that-load-a-plugin-for-one-session)
- An administrator can reject both flags, and folders named in the `CLAUDE_CODE_PLUGIN_DIRS` variable, with the
  managed [`disableSideloadFlags`](https://code.claude.com/docs/en/settings-reference#disablesideloadflags) setting.
  Claude Code then prints that the flag is disabled by your organization's managed settings and exits `1` without
  starting.
  [plugins/cli-reference › Flags that load a plugin for one session](https://code.claude.com/docs/en/plugins/cli-reference#flags-that-load-a-plugin-for-one-session)
- When you load your plugin with `--plugin-dir` or run `claude plugin install` in the shell, the dialog for its
  [`userConfig`](https://code.claude.com/docs/en/plugins/components#user-configuration) options doesn't open. With the
  plugin loaded, run `/plugin configure <plugin-name>` in the session to open the dialog.
  [plugins/create › The `userConfig` dialog never appears](https://code.claude.com/docs/en/plugins/create#the-userconfig-dialog-never-appears)

## Load a plugin in every session

- Your personal skills directory is `~/.claude/skills/`, and a folder there that contains a
  `.claude-plugin/plugin.json` is a skills-directory plugin. Unless your administrator has
  [blocked skills-directory plugins](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings),
  Claude Code loads each one when a session starts, with no flag and no install step. `claude plugin init` scaffolds
  one for you.
  [plugins/create › Make a plugin load in every session](https://code.claude.com/docs/en/plugins/create#scaffold-a-plugin-that-loads-every-session)
- `claude plugin init my-tool` creates `~/.claude/skills/my-tool/` with a `.claude-plugin/plugin.json` and a root
  `SKILL.md`. It prints `✔ Created plugin "my-tool" at ~/.claude/skills/my-tool` followed by
  `It will auto-load next session as my-tool@skills-dir. Run /reload-plugins to load it now.`
  [plugins/create › Scaffold the plugin with `claude plugin init`](https://code.claude.com/docs/en/plugins/create#scaffold-the-plugin-with-claude-plugin-init)
- Pass `--with skills` to have `claude plugin init` scaffold a skill under `skills/` for you.
  [plugins/create › Scaffold the plugin with `claude plugin init`](https://code.claude.com/docs/en/plugins/create#scaffold-the-plugin-with-claude-plugin-init)
- To stop loading a scaffolded plugin, delete its directory, or run `claude plugin disable my-tool@skills-dir` in your
  shell with the `my-tool@skills-dir` name that `claude plugin init` printed. In the ID `my-tool@skills-dir`,
  `skills-dir` stands where a marketplace name would, because the plugin loads from your skills directory rather than
  from a marketplace.
  [plugins/create › Stop loading the plugin](https://code.claude.com/docs/en/plugins/create#stop-loading-the-plugin)
- `claude plugin init` writes the plugin to your personal skills directory at `~/.claude/skills/`, which all your
  projects on this machine share. To make a plugin load for everyone in one repository, create the same layout
  yourself at `<project>/.claude/skills/<name>/`, including its `.claude-plugin/plugin.json`.
  [Plugins shared through a repository](https://code.claude.com/docs/en/plugins/loading#plugins-shared-through-a-repository)
  gives the conditions under which Claude Code loads it.
  [plugins/create › Share the plugin through a repository](https://code.claude.com/docs/en/plugins/create#load-a-plugin-for-everyone-in-one-repository)

## `claude plugin init`

- `claude plugin init <name> [options]` scaffolds a new plugin at `~/.claude/skills/<name>/`. Unless your
  administrator has
  [blocked skills-directory plugins](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings),
  it loads in your next session as `<name>@skills-dir`. `new` is an alias for `init`.
  [plugins/cli-reference › plugin init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-init)
- `<name>` becomes the directory name under `~/.claude/skills/` and the plugin's `name` in its manifest. The command
  has no flag for another location.
  [plugins/cli-reference › plugin init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-init)

  | Flag | Description |
  | :- | :- |
  | `--description <text>` | Manifest description |
  | `--author <name>` | Author name. Defaults to `git config user.name` |
  | `--author-email <email>` | Author email. Defaults to `git config user.email` |
  | `--with <components...>` | Also scaffold starter files for `skills`, `agents`, `hooks`, `mcp`, `lsp`, `output-style`, or `channel` |
  | `-f, --force` | Overwrite an existing `.claude-plugin/` at the target |

- `claude plugin init my-helper --with skills hooks` scaffolds a plugin with starter skill and hook files. Claude Code
  validates what it wrote and prints `Created plugin "my-helper" at ~/.claude/skills/my-helper`, followed by the id it
  loads as and the `claude plugin disable` command that turns it off.
  [plugins/cli-reference › plugin init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-init)
- Claude Code exits `1` without writing when it can't scaffold safely, and the message names the reason. These are
  common reasons:
  [plugins/cli-reference › plugin init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-init)
  - An unknown `--with` value
  - An existing scaffold at the target without `--force`
  - A managed marketplace allowlist without the `skills-dir` source, or a blocklist that names it. The message is
    [`Plugins from ~/.claude/skills/ are blocked by your organization's managed settings`](https://code.claude.com/docs/en/plugins/troubleshooting#plugins-from-claude-skills-are-blocked-by-your-organizations-managed-s).

## `claude plugin validate`

- `claude plugin validate <path> [options]` validates a plugin manifest, a marketplace manifest, or the skills,
  agents, and commands in a directory, and exits with a code a CI job can act on.
  [plugins/cli-reference › plugin validate](https://code.claude.com/docs/en/plugins/cli-reference#plugin-validate)

  | Flag | Description |
  | :- | :- |
  | `--strict` | Treat warnings as errors, so unrecognized fields and missing metadata that the runtime tolerates fail the run |
  | `--json` | Output the validation report as one JSON object with the same exit codes |
  | `--profile directory` | Fail the run when the [checks against Anthropic's directory](https://code.claude.com/docs/en/plugins/cli-reference#check-a-plugin-against-anthropics-directory) find a problem that would get a submission refused |

- The `<path>` is a manifest file or a directory. Given a directory, Claude Code picks what to validate by what it
  finds there: `.claude-plugin/marketplace.json`, when it exists; otherwise `.claude-plugin/plugin.json`; otherwise
  the component files, chosen by the directory's name.
  [plugins/cli-reference › Validate a directory](https://code.claude.com/docs/en/plugins/cli-reference#validate-a-directory)
- When the file you name isn't named `plugin.json` or `marketplace.json` and isn't in a `.claude-plugin` directory,
  Claude Code decides what it is by its fields. It validates the file as a marketplace in these cases, and otherwise
  as a plugin manifest:
  [plugins/cli-reference › Validate a manifest file](https://code.claude.com/docs/en/plugins/cli-reference#validate-a-manifest-file)
  - `plugins` is an array
  - `plugins` and `owner` are both present
  - The file has a field that only `marketplace.json` defines, such as `owner`, and none that only `plugin.json`
    defines, such as `author`
- To choose the checks yourself, name the file `plugin.json` or `marketplace.json`. Claude Code validates any other
  file in a `.claude-plugin` directory as a plugin manifest.
  [plugins/cli-reference › Validate a manifest file](https://code.claude.com/docs/en/plugins/cli-reference#validate-a-manifest-file)
- In the output of `claude plugin validate`, the section that starts `Plugin directory checks for` lists findings,
  such as a missing README. The findings change the verdict line and the exit code only when you pass
  `--profile directory`. They come from a subset of the checks that
  [Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory) runs on a
  submitted plugin.
  [plugins/cli-reference › Check a plugin against Anthropic's directory](https://code.claude.com/docs/en/plugins/cli-reference#check-a-plugin-against-anthropics-directory)
- To fail the run on the problems that would get a submission refused, run
  `claude plugin validate ./my-plugin --profile directory`.
  [plugins/cli-reference › Check a plugin against Anthropic's directory](https://code.claude.com/docs/en/plugins/cli-reference#check-a-plugin-against-anthropics-directory)

## The JSON validation report

- With `--json`, `claude plugin validate` writes its report to stdout as one JSON object with these top-level fields:
  [plugins/cli-reference › JSON validation report](https://code.claude.com/docs/en/plugins/cli-reference#json-validation-report)
  - `success`: the same verdict the exit code gives
  - `strict`: whether the run treated warnings as errors
  - `target`: the resolved path Claude Code validated
  - `directory`: the results of the
    [checks against Anthropic's directory](https://code.claude.com/docs/en/plugins/cli-reference#check-a-plugin-against-anthropics-directory),
    or `null` when there was no plugin to check and you didn't pass `--profile directory`
  - `manifest`: the manifest's own result, or `null` for a run without a manifest. For a directory with both a
    marketplace file and a plugin manifest, this field has the marketplace result, and the plugin's results go in
    `contents`
  - `contents`: results for files with an error, warning, or note, each naming its `file` and carrying `errors`,
    `warnings`, and `notes` arrays. Under it, `gatingHooks`, `modules` and `wasm` describe a mod's hooks modules
  - `provides`: the plugin's components by kind, or `null` when the run can't list them
  - `advice`: the advice of the run. Each entry has `file`, `message`, and `installLine` fields: the README, the
    advice, and the line to paste
  - `hosts`: `named` hosts, plus `unread` plugin parts that could reach others. `null` when the run can't list them.
    A plugin can reach unlisted hosts
- On exit `2`, the command writes nothing to stdout. The error message goes to stderr.
  [plugins/cli-reference › JSON validation report](https://code.claude.com/docs/en/plugins/cli-reference#json-validation-report)

## Advice on the README

- An `Advice` block in the output of `claude plugin validate` means a plugin's README has no line that installs the
  plugin from a marketplace, and it gives you a line to add. Advice isn't an error or a warning.
  [plugins/cli-reference › Advice on the README](https://code.claude.com/docs/en/plugins/cli-reference#advice-on-the-readme)
- The block starts `ℹ Advice (does not change the verdict):`, then names the README and gives the line, such as
  `/plugin install deploy-helper --marketplace acme/tools` for the `deploy-helper` plugin when you validate the
  `acme-tools` marketplace's directory.
  [plugins/cli-reference › Advice on the README](https://code.claude.com/docs/en/plugins/cli-reference#advice-on-the-readme)
- To clear the advice, paste the suggested line into the README it names, then run `claude plugin validate` again.
  [plugins/cli-reference › Advice on the README](https://code.claude.com/docs/en/plugins/cli-reference#advice-on-the-readme)
- If the suggested line holds the placeholder `<owner>/<repo>`, pasting it unchanged doesn't clear the advice. Get the
  real source first:
  [plugins/cli-reference › Advice on the README](https://code.claude.com/docs/en/plugins/cli-reference#advice-on-the-readme)
  - **You validated the plugin's own directory**: when the marketplace lists the plugin from a directory inside its
    own, validate that directory instead. When it lists the plugin from somewhere else, such as a GitHub repository,
    fill in `<owner>/<repo>` yourself
  - **You validated the marketplace's directory**: Claude Code fills in the source from the `origin` remote of the
    `.git` directory at the top of that directory. When it can't use that remote, such as when there is none, replace
    `<owner>/<repo>` with your marketplace's source yourself
- An install line you already wrote counts when `plugin install`, or its short form `plugin i`, is followed on the
  same line by either of these. The `/plugin` and `claude plugin` spellings both count:
  [plugins/cli-reference › Advice on the README](https://code.claude.com/docs/en/plugins/cli-reference#advice-on-the-readme)
  - `<plugin>@<marketplace>`, such as `/plugin install deploy-helper@acme-tools`
  - The plugin's name and `--marketplace <source>`, such as `/plugin install deploy-helper --marketplace acme/tools`

## `claude plugin test`

- `claude plugin test [directory]` runs the tests for a [mod](https://code.claude.com/docs/en/plugins/mods/overview),
  a plugin whose code registers event handlers. The command needs no session, sign-in, or network.
  [plugins/cli-reference › plugin test](https://code.claude.com/docs/en/plugins/cli-reference#plugin-test)
- The `[directory]` is the mod's directory, defaulting to the current directory. The command runs every file under it
  whose name ends in `.test.ts` or `.test.tsx`, and exits with status 1 when a test fails.
  [plugins/cli-reference › plugin test](https://code.claude.com/docs/en/plugins/cli-reference#plugin-test)

## Check a plugin while you develop it

- When a change to your plugin doesn't show up, work through these checks in order. Each one tells you what Claude
  Code did with the plugin:
  [plugins/create › Test and debug](https://code.claude.com/docs/en/plugins/create#test-and-debug)
  1. In your shell, run `claude plugin validate <path>`. It checks the manifest and the frontmatter of every skill,
     agent, and command file, and exits `0` on `Validation passed`. Add `--strict` to fail on warnings too.
  2. In the running session, run `/reload-plugins` to apply edits you made on disk. It prints one `Reloaded:` line
     with counts. Then confirm a skill loaded by typing its `/plugin-name:skill` command, or by finding the plugin in
     the `/plugin` **Installed** tab.
  3. In the same session, run `/plugin`. The **Installed** tab lists your plugin and, in the plugin's details, the
     components Claude Code found. The **Errors** tab lists what failed to load and why, such as a path in your
     manifest that doesn't exist.
  4. Back in your shell, run `claude plugin list`. It prints session-only and skills-directory plugins in their own
     sections with `Status: ✔ loaded` or the load error. To include the plugin you're developing, pass `--plugin-dir`
     with its path before `plugin list`.
  5. If your plugin is in a skills directory and `claude plugin list` doesn't print it, with no error there or in
     `/plugin`, see
     [Skills-directory plugins blocked by managed settings](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings).
- To check a plugin's MCP server, run `/mcp` in the session to see the server's status. When the server is healthy,
  `/mcp` lists it as connected.
  [plugins/create › Test and debug](https://code.claude.com/docs/en/plugins/create#test-and-debug)
- The **Errors** tab of `/plugin` shows `<component> path not found: <path>`, for example `commands path not found`,
  when a component path in your manifest, such as `commands`, `skills`, `agents`, or `hooks`, points at nothing. Fix
  the path or create the directory, then run `/reload-plugins` in the session.
  [plugins/create › A component path isn't found](https://code.claude.com/docs/en/plugins/create#a-component-path-isn’t-found)
- When the plugin loads but its skills are missing, the `skills/` directory is inside `.claude-plugin/`, or a `skills`
  entry in the manifest points at a file. Move `skills/` to the plugin root, point each `skills` entry at a directory
  that contains `SKILL.md`, and run `/reload-plugins` in the session.
  [plugins/create › The plugin loads but its skills are missing](https://code.claude.com/docs/en/plugins/create#the-plugin-loads-but-its-skills-are-missing)
- A plugin that loads without errors can still fail to steer Claude the way you intend. `claude plugin eval`, which
  you run in your shell, runs your test cases with and without the plugin and scores the difference.
  [plugins/create › Check that the plugin changes Claude's behavior](https://code.claude.com/docs/en/plugins/create#check-that-the-plugin-changes-claude’s-behavior)

## Convert an existing `.claude/` setup

- If you already have skills, agents, or hooks under a project's `.claude/` directory, you can move them into a plugin
  without rewriting them.
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)
- Create the plugin directory and its `.claude-plugin/` folder alongside `.claude/`, with a
  `my-plugin/.claude-plugin/plugin.json`. You can move the plugin anywhere afterwards.
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)

  ```json
  {
    "name": "my-plugin",
    "description": "Migrated from standalone configuration",
    "version": "1.0.0"
  }
  ```

- Copy each configuration directory you have to the plugin root, from the project root:
  `cp -r .claude/commands my-plugin/`, `cp -r .claude/agents my-plugin/` and `cp -r .claude/skills my-plugin/`. Run
  `ls -a my-plugin` to confirm that each directory you copied appears next to `.claude-plugin`. Hooks in a settings
  file move to `my-plugin/hooks/hooks.json`.
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)
- Load the migrated plugin with `claude --plugin-dir ./my-plugin` and check each component under its new name:
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)
  - **Skills**: run `/my-plugin:deploy` for a skill that was `/deploy`.
  - **Subagents**: ask Claude to use the `my-plugin:reviewer` agent for an agent that was `reviewer`.
  - **Hooks**: trigger the event each hook matches.
- While the originals are still under `.claude/`, the plugin's skills and agents carry the `my-plugin:` prefix, and
  `/deploy` and `/my-plugin:deploy` both work.
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)
- To remove these duplicates, which include a hook that runs twice, wait until the plugin loads
  [without the `--plugin-dir` flag](https://code.claude.com/docs/en/plugins/create#load-a-plugin-for-everyone-in-one-repository),
  then clean up the originals:
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)
  - **Keep**: agent files in `.claude/agents/` that set `permissionMode`, `hooks`, `mcpServers`, or `initialPrompt`,
    because
    [plugin agents ignore those fields](https://code.claude.com/docs/en/plugins/components#frontmatter-fields-in-plugin-agents)
  - **Delete**: the other skill, agent, and command files in `.claude/` that you copied into the plugin, and the
    `hooks` object in your settings file
- Skip the cleanup if you also work where
  [a repository plugin doesn't load](https://code.claude.com/docs/en/plugins/loading#check-why-a-repository-plugin-didnt-load),
  such as a `claude -p` run in a CI checkout that was never trusted.
  [plugins/create › Convert an existing `.claude/` setup](https://code.claude.com/docs/en/plugins/create#convert-an-existing-claude-setup)

## Share a plugin without a marketplace

- A plugin you built as in the minimal plugin above exists only on your machine. There are three ways to get it to
  other people:
  [plugins/create › Share your plugin](https://code.claude.com/docs/en/plugins/create#share-the-plugin)
  - **Send it to a few people directly**: give them the plugin's directory or a `.zip` of it, and nothing needs to be
    published.
  - **List it in your own marketplace**: teammates add your marketplace once and install the plugin by name, and they
    receive your updates.
  - **Submit it to Anthropic's directory**: after it passes review, it reaches Claude Code through people's accounts.
- If the plugin is in a git repository, people can clone it and load the checkout, or start Claude Code from their
  shell with `--plugin-url` pointed at a `.zip` you attach to a release. To get your next version they pull or
  download again. If it isn't in a repository, send them the directory or a `.zip` of it.
  [plugins/publish › Share a plugin without a marketplace](https://code.claude.com/docs/en/plugins/publish#share-a-plugin-without-a-marketplace)
- They load it in one of two ways:
  [plugins/publish › Share a plugin without a marketplace](https://code.claude.com/docs/en/plugins/publish#share-a-plugin-without-a-marketplace)
  - **For one session**: they start Claude Code from their shell with `claude --plugin-dir ./deploy-helper`, where the
    path is the clone, the unzipped folder, or the `.zip` itself.
  - **For every session**: they move the plugin directory, with its `.claude-plugin/plugin.json`, under
    `~/.claude/skills/`. From then on Claude Code loads it at startup, unless their administrator has
    [blocked skills-directory plugins](https://code.claude.com/docs/en/plugins/loading#skills-directory-plugins-blocked-by-managed-settings).
- If you maintain a CLI or SDK, publish the plugin in a marketplace and have your installer or post-install message
  run or print the two commands a user needs: `claude plugin marketplace add <source>`, then
  `claude plugin install <name>@<marketplace>`.
  [plugins/publish › Ship a plugin with your own tool](https://code.claude.com/docs/en/plugins/publish#ship-a-plugin-with-your-own-tool)
