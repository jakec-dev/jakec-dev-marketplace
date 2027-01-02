# Plugin and marketplace sources

Where a plugin or a marketplace is fetched from: each source type and its fields, pins, access to private hosts, and
`headers` and `headersHelper` for archive downloads.

## Contents

- Plugin source types
- `ref` and `sha` pins
- Relative paths and bare names
- Git submodules in the marketplace repository
- `github`, `url` and `git-subdir` sources
- `npm` sources
- `archive` sources
- `command` sources
- Marketplace source types
- Marketplace source fields
- Sources in settings and policy lists
- Private git access
- Users without a git-host account
- Background auto-update and credentials
- Headers for archive downloads
- Writing a `headersHelper` command
- When a command is skipped or headers are dropped
- Acceptance of an entry's command
- When a marketplace `url` source's command runs
- Not stated by the documentation

## Plugin source types

- Each plugin entry in `marketplace.json` has a `source` that tells Claude Code where to fetch that one plugin. It is
  either a relative path string or an object whose own `source` key names the type, such as
  `"source": { "source": "github", "repo": "your-org/formatter" }`.
  [plugins/marketplace-reference › Plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources)

  | Type | Fields | Notes |
  | :- | :- | :- |
  | Relative path | the string itself | A directory inside the marketplace, resolved from the marketplace root. Must start with `./`, unless you write a [bare name under `metadata.pluginRoot`](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source). `"."` on its own means the root itself |
  | `github` | `repo`, `ref`, `sha` | GitHub repository in `owner/repo` form |
  | `url` | `url`, `ref`, `sha` | Any git repository by URL |
  | `git-subdir` | `url`, `path`, `ref`, `sha` | One subdirectory of a git repository, fetched with a sparse checkout |
  | `npm` | `package`, `version`, `registry` | npm registry package or tarball link, fetched with your npm client and unpacked without running install scripts |
  | `archive` | `url`, `sha256` | Zip archive over HTTPS |
  | `command` | `command`, `timeout`, `mode` | Directory printed by a command Claude Code runs on the user's machine |

- Pick the source by where the plugin's files are stored. The table lists the sources most marketplace owners use.
  [plugins/create-marketplace › Choose a plugin source](https://code.claude.com/docs/en/plugins/create-marketplace#choose-a-plugin-source)

  | Source | Use it when | Minimal `source` value |
  | :- | :- | :- |
  | Relative path | The plugin's files are inside the marketplace directory itself | `"./plugins/my-first-plugin"` |
  | `github` | The plugin is a GitHub repository of its own | `{ "source": "github", "repo": "your-org/my-first-plugin" }` |
  | `git-subdir` | The plugin is a subdirectory of some other repository, such as a monorepo | `{ "source": "git-subdir", "url": "your-org/monorepo", "path": "tools/my-first-plugin" }` |

- The names `url` and `github` are also marketplace source types, where `url` means a direct link to a
  `marketplace.json` file rather than a git repository. `git` exists only as a marketplace source, and `npm` exists as
  both. `git-subdir`, `archive`, and `command` exist only as plugin sources.
  [plugins/marketplace-reference › Plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources)

## `ref` and `sha` pins

- `github`, `url`, and `git-subdir` plugin sources share the `ref` and `sha` fields. `ref` is a branch or tag, and
  defaults to the repository's default branch. `sha` is a full 40-character lowercase commit SHA.
  [plugins/marketplace-reference › Plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources)
- When you set both `ref` and `sha`, Claude Code checks out `sha`. On most git hosts, including GitHub, GitLab, and
  Bitbucket, installation then succeeds even if the branch or tag named by `ref` has since been deleted upstream, as
  long as the commit is still reachable from the repository.
  [plugins/marketplace-reference › Plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources)
- Some servers, such as AWS CodeCommit, don't support fetching commits by SHA. On those servers the `ref` must still
  exist and the pinned commit must be reachable from it.
  [plugins/marketplace-reference › Plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources)
- To keep refreshes and auto-updates from moving a `github` or `git` marketplace off a commit you've reviewed, set the
  marketplace source's `ref` to that commit's full SHA. A plugin entry with its own remote source can still update, so
  pin that entry too, such as with `sha` on a `github`, `url`, or `git-subdir` source.
  [plugins/marketplace-reference › Fields by type](https://code.claude.com/docs/en/plugins/marketplace-reference#fields-by-type)

  ```json
  { "source": "github", "repo": "acme-corp/plugins", "ref": "a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0" }
  ```

## Relative paths and bare names

- A relative path resolves from the marketplace root: `./plugins/formatter` is `<root>/plugins/formatter` even though
  the marketplace file is in `<root>/.claude-plugin/`.
  [plugins/marketplace-reference › Relative path plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source)

  ```json
  { "name": "formatter", "source": "./plugins/formatter" }
  ```

- A path containing `..` fails validation. On macOS and Linux, Claude Code refuses an entry path that contains a
  backslash anywhere after the leading `./`, so write the path with forward slashes.
  [plugins/marketplace-reference › Relative path plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source)
- A relative path resolves only when Claude Code has the marketplace's files, which depends on the marketplace source
  type:
  [plugins/marketplace-reference › Relative path plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source)
  - `github`, `git`, `file`, and `directory`: Claude Code has the marketplace's files.
  - `url`: Claude Code fetches only `marketplace.json`, so relative paths can't resolve. Give each plugin an object
    source instead, such as `github` or `git-subdir`.
  - `settings`: relative paths are rejected outright.
- A bare name is a single directory name with no `/`, such as `"formatter"`. To write bare names instead of `./` paths,
  set `metadata.pluginRoot` to the directory they resolve under. With `"pluginRoot": "./plugins"`,
  `"source": "formatter"` resolves to `./plugins/formatter`.
  [plugins/marketplace-reference › Bare names under pluginRoot](https://code.claude.com/docs/en/plugins/marketplace-reference#bare-names-under-pluginroot)
- `metadata.pluginRoot` has these limits:
  [plugins/marketplace-reference › Bare names under pluginRoot](https://code.claude.com/docs/en/plugins/marketplace-reference#bare-names-under-pluginroot)
  - It must itself be a relative path inside the marketplace.
  - It has no effect on a source that already starts with `./`.
  - A source that contains a `/`, such as `team-a/formatter`, isn't a bare name and still needs the `./` prefix.

## Git submodules in the marketplace repository

- When Claude Code clones a marketplace repository, it fetches only the git submodules that hold plugin files.
  [plugins/marketplace-reference › Git submodules in the marketplace repository](https://code.claude.com/docs/en/plugins/marketplace-reference#git-submodules-in-the-marketplace-repository)
- For a plugin in a subdirectory, such as `./plugins/formatter`, Claude Code fetches a submodule in these cases:
  [plugins/marketplace-reference › Git submodules in the marketplace repository](https://code.claude.com/docs/en/plugins/marketplace-reference#git-submodules-in-the-marketplace-repository)
  - The plugin is inside the submodule: the submodule is the plugin's directory or a directory above it.
  - The submodule is inside the plugin: the submodule is anywhere under the plugin's directory.
  - A symbolic link points into the submodule: a link committed to the repository has its target in the submodule.
- A plugin at the marketplace root, with `"source": "./"`, gets every submodule in the repository or none of them.
  Claude Code fetches every submodule when one of these points into any submodule, and no submodule for that plugin
  when none does:
  [plugins/marketplace-reference › Git submodules in the marketplace repository](https://code.claude.com/docs/en/plugins/marketplace-reference#git-submodules-in-the-marketplace-repository)
  - A component directory: a directory at the root that holds plugin components, such as `skills/`, `hooks/`, or `bin/`.
  - A path in the plugin's configuration: a path in the plugin's marketplace entry, in its `plugin.json`, or in a
    config file such as `.mcp.json` or `hooks/hooks.json`.
  - A symbolic link: a link committed to the repository.
  - Text in the plugin's files: a submodule's path, such as `vendor/tool`, written in a config file or in a file under
    a component directory.
- A repository that is both a project and a plugin often has submodules that only the project's build uses, and the
  root-plugin rule leaves them out.
  [plugins/marketplace-reference › Git submodules in the marketplace repository](https://code.claude.com/docs/en/plugins/marketplace-reference#git-submodules-in-the-marketplace-repository)
- Claude Code also fetches every submodule where it can't tell which ones hold plugin files, such as:
  [plugins/marketplace-reference › Git submodules in the marketplace repository](https://code.claude.com/docs/en/plugins/marketplace-reference#git-submodules-in-the-marketplace-repository)
  - A `SKILL.md` at the root: the whole repository is then one skill's directory.
  - A file Claude Code can't read: the marketplace file, one of the plugin's config files, or `.gitmodules`.
- If you add a marketplace with `--sparse`, or its source sets `sparsePaths`, Claude Code checks out only the
  directories named there and fetches no submodule.
  [plugins/marketplace-reference › Git submodules in the marketplace repository](https://code.claude.com/docs/en/plugins/marketplace-reference#git-submodules-in-the-marketplace-repository)

## `github`, `url` and `git-subdir` sources

- In a `github` plugin source, `repo` takes `owner/repo`. `ref` and `sha` are optional.
  [plugins/marketplace-reference › github plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#github-plugin-source)

  ```json
  {
    "name": "formatter",
    "source": {
      "source": "github",
      "repo": "your-org/formatter",
      "ref": "v2.0.0",
      "sha": "a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0"
    }
  }
  ```

- In a `url` plugin source, `url` is a full git URL: `https://`, `http://`, `file://`, or `git@`. A `.git` suffix isn't
  required, so Azure DevOps and AWS CodeCommit URLs work as written. This type doesn't take `owner/repo` shorthand.
  [plugins/marketplace-reference › url plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#url-plugin-source)

  ```json
  {
    "name": "formatter",
    "source": {
      "source": "url",
      "url": "https://gitlab.example.com/your-group/formatter.git",
      "ref": "main"
    }
  }
  ```

- In a `git-subdir` plugin source, the `url` field accepts a full git URL or GitHub `owner/repo` shorthand. The `path`
  field is the subdirectory that contains the plugin, and Claude Code installs only that subdirectory.
  [plugins/marketplace-reference › git-subdir plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#git-subdir-plugin-source)

  ```json
  {
    "name": "formatter",
    "source": {
      "source": "git-subdir",
      "url": "https://github.com/your-org/monorepo.git",
      "path": "tools/formatter"
    }
  }
  ```

- With an `https` or SSH URL and a host that supports [partial clones](https://git-scm.com/docs/partial-clone), a
  `git-subdir` plugin in a large monorepo can install without downloading most of the repository's other files.
  [plugins/marketplace-reference › git-subdir plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#git-subdir-plugin-source)

## `npm` sources

- An `npm` source takes these fields:
  [plugins/marketplace-reference › npm plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#npm-plugin-source)
  - `package`: a registry package name such as `@<SCOPE>/<NAME>`, a name with a version appended such as
    `@<SCOPE>/<NAME>@2.0.0`, or an `https` link to the package's tarball file.
  - `version`: a version, a semver range, or a dist-tag, used when `package` is a package name with no version
    appended. Omit it to fetch `latest`.
  - `registry`: a registry URL for a package that isn't on the default registry.

  ```json
  {
    "name": "formatter",
    "source": {
      "source": "npm",
      "package": "@<SCOPE>/<NAME>",
      "version": "^2.0.0",
      "registry": "https://npm.example.com"
    }
  }
  ```

- Claude Code fetches the package with your npm client. The package's install scripts, such as `preinstall` or
  `postinstall`, never run, and its dependencies aren't installed during the fetch.
  [plugins/marketplace-reference › npm plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#npm-plugin-source)
- If the package has a supported lockfile beside its `package.json`, Claude Code installs those
  [Node.js package dependencies](https://code.claude.com/docs/en/plugins/loading#node-js-package-dependencies) in a
  separate step, also with scripts disabled.
  [plugins/marketplace-reference › npm plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#npm-plugin-source)
- Claude Code checks the `package` value before fetching anything. A refused value fails the install with a message
  that names the value and the reason. The refused values include:
  [plugins/marketplace-reference › npm plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#npm-plugin-source)
  - A git address, a folder or `file:` path, or an `npm:` alias. Use a `github`, `url`, or `git-subdir` source for a
    git repository, a relative path for a folder in the marketplace, and the package's own name for an alias.
  - A tarball link on github.com, gist.github.com, gitlab.com, bitbucket.org, or git.sr.ht. It is refused even when
    the link is a GitHub release download, unless it's a GitLab npm registry link under `gitlab.com/api/v4/`.
  - A tarball link over `http`, unless it points at the installing user's own default npm registry.
- The `registry` URL must use `https` unless it is the installing user's own default npm registry. With any other
  `http` registry, the install fails before npm contacts it.
  [plugins/marketplace-reference › npm plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#npm-plugin-source)

## `archive` sources

- In an `archive` source, `url` must use `https://` and can't point at a loopback, link-local, or cloud-metadata host.
  The plugin root may be at the top of the zip or one directory down.
  [plugins/marketplace-reference › archive plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#archive-plugin-source)
- `sha256` is the archive's digest as 64 hex characters, uppercase or lowercase. When you set it, Claude Code refuses
  a download that doesn't match.
  [plugins/marketplace-reference › archive plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#archive-plugin-source)

  ```json
  {
    "name": "formatter",
    "source": {
      "source": "archive",
      "url": "https://artifacts.example.com/formatter-2.0.0.zip",
      "sha256": "6bfa50e3d2e00c052b46abe51fff89346ac803e45771f76dcf6df1ab74cca5e1"
    }
  }
  ```

## `command` sources

- Use a `command` source when a tool installed on the user's machine produces the plugin directory, such as an IDE that
  renders its plugin for the toolchain the user has selected. Claude Code runs the command when the user installs or
  updates the plugin, and
  [again once per session](https://code.claude.com/docs/en/plugins/loading#when-a-command-source-re-runs).
  [plugins/marketplace-reference › command plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#command-plugin-source)
- A `command` source takes these fields:
  [plugins/marketplace-reference › command plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#command-plugin-source)
  - `command`: a shell command that prints the plugin directory's absolute path as one line and exits 0. Write it as
    printable ASCII, at most 500 characters, with no run of four or more spaces.
  - `timeout`: a whole number of seconds from 1 to 600. Defaults to 60.
  - `mode`: `copy`, the default, or `link`.

  ```json
  {
    "name": "formatter",
    "source": {
      "source": "command",
      "command": "my-tool claude-plugin-path",
      "timeout": 120
    }
  }
  ```

- Administrators turn command sources off with `disableCommandPluginSources`.
  [plugins/marketplace-reference › command plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#command-plugin-source)
- The command must meet these requirements:
  [plugins/marketplace-reference › What the command must do](https://code.claude.com/docs/en/plugins/marketplace-reference#what-the-command-must-do)
  - Shell and working directory: Claude Code runs the command through `sh`, or through `cmd.exe` on Windows, from the
    user's home directory. Give an absolute path or a command on `PATH`.
  - Output: print exactly one line on stdout, the absolute path of the plugin directory, and exit 0 within `timeout`
    seconds.
  - Directory contents: the directory holds the complete plugin by the time the command exits. The path can differ
    from one run to the next.
- The install or update fails when the command exits non-zero, runs longer than `timeout`, or prints anything other
  than one absolute path. It also fails when the printed directory is one of these:
  [plugins/marketplace-reference › Output that fails the install or update](https://code.claude.com/docs/en/plugins/marketplace-reference#output-that-fails-the-install-or-update)
  - No plugin content: the printed directory has no plugin content at its top level, such as a `.claude-plugin/`
    directory or a `skills/`, `commands/`, `agents/`, or `hooks/` directory.
  - The session's own directory: the printed directory is the one Claude Code was started in, or one of its parents.
  - A network path: on Windows, the printed path is a UNC path.
  - Too large to copy: in copy mode, the directory is larger than 256 MiB or has more than 20,000 entries.
- With `"mode": "copy"`, Claude Code copies the printed directory into the plugin cache and derives the
  [plugin version](https://code.claude.com/docs/en/plugins/loading#how-claude-code-computes-the-version) from a hash of
  the copied files. Your tool can delete or rewrite the directory after the command exits. A re-run that produces
  identical files counts as up to date.
  [plugins/marketplace-reference › Copy mode and link mode](https://code.claude.com/docs/en/plugins/marketplace-reference#copy-mode-and-link-mode)
- With `"mode": "link"`, Claude Code fills the plugin's cache entry with a link to each top-level entry of the printed
  directory and loads the files in place. Nothing is copied, file contents aren't hashed, and the size limits don't
  apply. Use it for a directory too large to copy, such as a rendered SDK export.
  [plugins/marketplace-reference › Copy mode and link mode](https://code.claude.com/docs/en/plugins/marketplace-reference#copy-mode-and-link-mode)
- A link-mode plugin has these requirements:
  [plugins/marketplace-reference › Copy mode and link mode](https://code.claude.com/docs/en/plugins/marketplace-reference#copy-mode-and-link-mode)
  - Keep the directory in place: Claude Code loads the plugin through the links at every startup, so the printed
    directory must stay where it is for as long as the plugin stays installed.
  - Print a different path to signal new content: the version comes from the printed directory's real path and its
    top-level entries, not from the files inside them.
  - Keep top-level symlinks inside the directory: the install fails if a top-level entry is a symlink that points
    outside the printed directory.
  - Include `node_modules`: Claude Code skips the
    [Node.js package dependency install](https://code.claude.com/docs/en/plugins/loading#node-js-package-dependencies)
    for a link-mode plugin, so print a directory that already contains the packages the plugin needs.
  - Sessions started inside the directory: a session started in the printed directory or anywhere below it doesn't
    load the plugin.
  - Not on Windows: Claude Code refuses to install a link-mode plugin on Windows. Declare `"mode": "copy"` there.

## Marketplace source types

- A marketplace source says where Claude Code fetches a `marketplace.json` from. The CLI builds one for you when you
  add a marketplace, and you write one yourself in settings:
  [plugins/marketplace-reference › Marketplace sources](https://code.claude.com/docs/en/plugins/marketplace-reference#marketplace-sources)
  - [`claude plugin marketplace add`](https://code.claude.com/docs/en/plugins/cli-reference): Claude Code builds the
    source from the string you pass.
  - [`extraKnownMarketplaces`](https://code.claude.com/docs/en/settings-reference#extraknownmarketplaces): you write
    the source yourself as the `source` object.
  - [`strictKnownMarketplaces`](https://code.claude.com/docs/en/settings-reference#strictknownmarketplaces) and
    [`blockedMarketplaces`](https://code.claude.com/docs/en/plugins/org#restrict-what-users-can-install):
    administrators write sources in these two policy lists. `strictKnownMarketplaces` is the allowlist and
    `blockedMarketplaces` is the blocklist.
- The type names `url`, `git`, and `github` mean something different in a marketplace source than in a plugin source:
  [plugins/marketplace-reference › Marketplace sources](https://code.claude.com/docs/en/plugins/marketplace-reference#marketplace-sources)

  | Type name | As a marketplace source | As a plugin source |
  | :- | :- | :- |
  | `url` | A direct link to a `marketplace.json` file, with fields `url`, `headers`, and `headersHelper` | A git repository to clone, with fields `url`, `ref`, and `sha` |
  | `git` | A git repository to clone, with fields `url`, `ref`, `path`, and `sparsePaths` | Doesn't exist |
  | `github` | A GitHub repository, with fields `repo`, `ref`, `path`, and `sparsePaths` | A GitHub repository, with fields `repo`, `ref`, and `sha`, and no `path` |

- The table lists every marketplace source type with its fields, the `claude plugin marketplace add` input that
  produces it, and what it does in each of the three settings keys.
  [plugins/marketplace-reference › Marketplace sources](https://code.claude.com/docs/en/plugins/marketplace-reference#marketplace-sources)

  | Type | Fields | `marketplace add` input | `extraKnownMarketplaces` | `strictKnownMarketplaces` | `blockedMarketplaces` |
  | :- | :- | :- | :- | :- | :- |
  | `url` | `url`, `headers`, `headersHelper` | An `http://` or `https://` URL that doesn't match a git form | Loads | Allows the same URL | Blocks the same URL |
  | `github` | `repo`, `ref`, `path`, `sparsePaths` | `owner/repo`, `owner/repo@ref`, or `owner/repo#ref` | Loads | Allows the same `repo`, `ref`, and `path`. `repo` may be `owner/*` | Blocks the same, and a `git` URL to the same repository |
  | `git` | `url`, `ref`, `path`, `sparsePaths` | A `user@host:path` URL, or an `http://` or `https://` URL that ends in `.git`, contains `/_git/`, or names a github.com or gitlab.com repository. `#ref` pins a ref | Loads | Allows the same URL, `ref`, and `path` | Blocks the same, and other spellings of the same github.com repository |
  | `npm` | `package` | Not produced | Fails to load: `NPM marketplace sources not yet implemented` | Parses but matches nothing, because nothing registers an `npm` marketplace | Parses but matches nothing |
  | `file` | `path` | A path to a `.json` file | Loads | Allows the same path | Blocks the same path |
  | `directory` | `path` | A path to a directory | Loads | Allows the same path | Blocks the same path |
  | `settings` | `name`, `plugins`, `owner` | Not produced | Loads | Allows an entry with the same `name` and identical `plugins` | Blocks the same `name` |
  | `skills-dir` | none | Not produced | Fails to load: `Unsupported marketplace source type` | Allows [skills-directory plugins](https://code.claude.com/docs/en/plugins/org#keep-skills-directory-plugins-loading). See [Source values valid only in policy lists](https://code.claude.com/docs/en/plugins/marketplace-reference#source-values-valid-only-in-policy-lists) | Stops skills-directory plugins from loading |
  | `hostPattern` | `hostPattern` | Not produced | Fails to load: `Unsupported marketplace source type` | Allows `github`, `git`, and `url` sources whose host matches | Blocks those sources |
  | `pathPattern` | `pathPattern` | Not produced | Fails to load: `Unsupported marketplace source type` | Allows `file` and `directory` sources whose `path` matches | Blocks those sources |

## Marketplace source fields

- The table lists each marketplace source field that has a default, a constraint, or a meaning specific to its type.
  [plugins/marketplace-reference › Fields by type](https://code.claude.com/docs/en/plugins/marketplace-reference#fields-by-type)

  | Field | Types | Description |
  | :- | :- | :- |
  | `url` | `url` | Link to the `marketplace.json` file. Claude Code downloads only that file, so the marketplace's plugins can't use [relative-path sources](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source). See [Stay within the download limits for hosted files](https://code.claude.com/docs/en/plugins/host-marketplace#stay-within-the-download-limits-for-hosted-files) for the size, timeout, and redirect limits |
  | `url` | `git` | The git repository to clone |
  | `headers` | `url` | Map of HTTP headers Claude Code sends with the fetch, for authenticated hosts |
  | `headersHelper` | `url` | Command that prints headers whose values are too short-lived to list in `headers`. See [Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads) |
  | `repo` | `github` | In `marketplace add` and `extraKnownMarketplaces`, `repo` must name one repository. `marketplace add` rejects `owner/*` as not a valid `owner/repo` shorthand; in `extraKnownMarketplaces` Claude Code takes it literally and the clone fails |
  | `ref` | `github`, `git` | Branch, tag, or the full lowercase SHA of a commit on a branch or tag. Defaults to the repository's default branch. A SHA is refused for a marketplace with a [reserved name](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names), such as `claude-plugins-official` |
  | `path` | `github`, `git` | The marketplace file's path inside the repository. Defaults to `.claude-plugin/marketplace.json` |
  | `path` | `file` | The marketplace file itself. Claude Code reads it in place and takes the directory two levels up as the marketplace root, so keep the file at `<root>/.claude-plugin/marketplace.json` |
  | `path` | `directory` | The marketplace root, the directory that contains `.claude-plugin/marketplace.json` |
  | `sparsePaths` | `github`, `git` | Array of directories for a sparse checkout, such as `[".claude-plugin", "plugins"]`. `claude plugin marketplace add --sparse` sets it |
  | `skipLfs` | `github`, `git` | Accepted and has no effect. See [Keep plugin files out of Git LFS](https://code.claude.com/docs/en/plugins/host-marketplace#keep-plugin-files-out-of-git-lfs) |
  | `name` | `settings` | Must equal the `extraKnownMarketplaces` key and can't be a [reserved name](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names) |
  | `plugins` | `settings` | The inline catalog, with no hosted file. Each item takes `name`, `source`, `description`, `version`, `strict`, [`engines`](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-entries), `headers`, and `headersHelper`. Write each item's `source` as an object type, because a relative path has no repository to resolve against |

## Sources in settings and policy lists

- An `extraKnownMarketplaces` value is a map from marketplace name to an object with `source`. This entry registers a
  marketplace from a git repository at its `main` branch:
  [plugins/marketplace-reference › Source objects in settings](https://code.claude.com/docs/en/plugins/marketplace-reference#source-objects-in-settings)

  ```json
  {
    "extraKnownMarketplaces": {
      "your-marketplace": {
        "source": {
          "source": "git",
          "url": "https://git.example.com/your-org/your-marketplace.git",
          "ref": "main"
        }
      }
    }
  }
  ```

- `strictKnownMarketplaces` and `blockedMarketplaces` are arrays of source objects. This allowlist admits one GitHub
  owner and one internal host:
  [plugins/marketplace-reference › Source objects in settings](https://code.claude.com/docs/en/plugins/marketplace-reference#source-objects-in-settings)

  ```json
  {
    "strictKnownMarketplaces": [
      { "source": "github", "repo": "your-org/*" },
      { "source": "hostPattern", "hostPattern": "^git\\.example\\.com$" }
    ]
  }
  ```

- `hostPattern`, `pathPattern`, `skills-dir`, and the `owner/*` form of `repo` are valid only in the two policy lists,
  `strictKnownMarketplaces` and `blockedMarketplaces`:
  [plugins/marketplace-reference › Source values valid only in policy lists](https://code.claude.com/docs/en/plugins/marketplace-reference#source-values-valid-only-in-policy-lists)
  - `hostPattern` and `pathPattern`: regular expressions Claude Code tests against a source before it fetches from it.
  - `skills-dir`: not a source. If you set `strictKnownMarketplaces` without a `{"source": "skills-dir"}` entry,
    skills-directory plugins stop loading. If you lock any customization type with `strictPluginOnlyCustomization`,
    they stop loading whether or not the entry is present.
  - `owner/*`: as a `github` `repo` value, matches every repository under exactly that GitHub owner.

## Private git access

- When a user adds, installs from, or updates your marketplace, Claude Code runs `git` on their machine with
  interactive prompts turned off and relies on whatever credentials that machine already holds. Claude Code has no git
  token of its own, and `marketplace.json` has no field for one.
  [plugins/host-marketplace › Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace)
- The form of the add command decides whether the clone runs over SSH or HTTPS:
  [plugins/host-marketplace › Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace)
  - GitHub `owner/repo`: Claude Code probes `ssh -T git@github.com` and clones over SSH when the probe succeeds. If the
    probe fails, or the SSH clone itself fails, it usually clones over HTTPS. Users on machines without a GitHub SSH
    key can set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` to skip the probe and clone over HTTPS.
  - `git@host:path.git`: SSH.
  - `https://example.com/repo.git`: HTTPS.
- Each protocol needs this on the user's machine:
  [plugins/host-marketplace › Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace)
  - SSH: the key must work without a passphrase prompt, for example because it's loaded in `ssh-agent`. The host must
    already be in `known_hosts`.
  - HTTPS: Claude Code leaves the user's git credential helper enabled but forbids it from prompting, and doesn't run
    askpass programs such as one set in `GIT_ASKPASS`. A credential the helper already stores works; one it would have
    to ask for fails. On GitHub, `gh auth login` followed by `gh auth setup-git` stores one.
- For a GitHub Enterprise Server host, users need git access to that host from their machine.
  [plugins/host-marketplace › Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace)
- If you distribute through organization settings on claude.ai instead, your users' git credentials aren't involved.
  [plugins/host-marketplace › Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace)
- Plugin marketplace requests don't carry the headers that a `customHeadersHelper` command in settings generates.
  [settings-reference › `customHeadersHelper`](https://code.claude.com/docs/en/settings-reference#customheadershelper)

## Users without a git-host account

- Users without a git-host account can add a marketplace you serve as a `marketplace.json` URL or from a shared
  directory, but they can install only the plugins whose entry sources they can also reach. An entry that points at a
  private `github` repository still fails at install for them, because Claude Code fetches it with the same
  non-interactive `git` it uses for a git-hosted marketplace.
  [plugins/host-marketplace › Serve users who have no git-host account](https://code.claude.com/docs/en/plugins/host-marketplace#serve-users-who-have-no-git-host-account)
- These entry sources need no git account:
  [plugins/host-marketplace › Serve users who have no git-host account](https://code.claude.com/docs/en/plugins/host-marketplace#serve-users-who-have-no-git-host-account)
  - `archive`: a zip downloaded over HTTPS. Users need neither `git` nor an account, only network access to the URL.
    Pin each archive with `sha256` so Claude Code refuses a changed download.
  - A public git repository: Claude Code clones a public `url` or `git-subdir` source over HTTPS without credentials
    when the entry gives an `https://` URL. For a `github` source, or a `git-subdir` source written as `owner/repo`,
    tell users without a GitHub SSH key to set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`.
- Keep `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` in your instructions even if `claude plugin install` succeeds without it
  from the shell on a machine with no SSH key. For a `github` source, that command can fall back to HTTPS on its own,
  printing `SSH not configured, cloning via HTTPS`. Installs and updates from `/plugin` inside a session don't fall
  back, so without the variable they fail for users who have no GitHub SSH key.
  [plugins/host-marketplace › Serve users who have no git-host account](https://code.claude.com/docs/en/plugins/host-marketplace#serve-users-who-have-no-git-host-account)
- For a team on one network, a `directory` marketplace on a shared filesystem also works without git accounts. Users
  need only read access to the path.
  [plugins/host-marketplace › Serve users who have no git-host account](https://code.claude.com/docs/en/plugins/host-marketplace#serve-users-who-have-no-git-host-account)

## Background auto-update and credentials

- Background auto-update is Claude Code's unattended refresh of marketplaces and installed plugins after a session
  starts. It's off for your marketplace until a user or admin turns it on.
  [plugins/host-marketplace › What background auto-update does with credentials](https://code.claude.com/docs/en/plugins/host-marketplace#what-background-auto-update-does-with-credentials)
- When it's on for a private marketplace, the background check for new commits uses the user's configured git
  credential helpers and never prompts:
  [plugins/host-marketplace › What background auto-update does with credentials](https://code.claude.com/docs/en/plugins/host-marketplace#what-background-auto-update-does-with-credentials)
  - SSH remotes: a key loaded in `ssh-agent` authenticates the check.
  - HTTPS remotes with a stored credential: a helper that can supply a stored credential without prompting
    authenticates the check. Git Credential Manager, the macOS Keychain helper, and `git-credential-store` work this
    way once they hold a credential for the host.
  - HTTPS remotes with a helper that needs to prompt: the helper can't answer in the background. The update fails
    quietly and the existing checkout stays in place, so the user's plugins keep working from the last synced state.
- After the check, Claude Code does one of the following:
  [plugins/host-marketplace › What background auto-update does with credentials](https://code.claude.com/docs/en/plugins/host-marketplace#what-background-auto-update-does-with-credentials)
  - The checkout is up to date: Claude Code leaves it as it is.
  - The check finds new commits, or fails because it can't reach or authenticate to the remote: Claude Code clones the
    marketplace again and replaces the existing checkout with the new clone. If that clone fails, the existing checkout
    stays in place. The re-clone can
    [time out on large repositories](https://code.claude.com/docs/en/plugins/troubleshooting#git-clone-timed-out-after-120s).
- To keep a private marketplace current, a user can do either of the following:
  [plugins/host-marketplace › What background auto-update does with credentials](https://code.claude.com/docs/en/plugins/host-marketplace#what-background-auto-update-does-with-credentials)
  - Store a credential: sign in to the credential helper first so it holds a credential for the host. For GitHub, run
    `gh auth login`, then `gh auth setup-git`.
  - Keep the checkout on failure: if the user sets `CLAUDE_CODE_PLUGIN_KEEP_MARKETPLACE_ON_FAILURE=1`, Claude Code
    keeps the existing checkout without attempting the re-clone when the background check can't reach or authenticate
    to the remote. Plugins keep working from the last synced state.
- If a user sets `GITHUB_TOKEN` or another provider token in the environment, that alone doesn't authenticate the
  background check. A token takes effect through a credential helper, such as the `gh` CLI's helper, which reads
  `GH_TOKEN` and `GITHUB_TOKEN`.
  [plugins/host-marketplace › What background auto-update does with credentials](https://code.claude.com/docs/en/plugins/host-marketplace#what-background-auto-update-does-with-credentials)

## Headers for archive downloads

- To authenticate an `archive` download, such as a download from a private registry, set the HTTP headers Claude Code
  sends with it. You can set `headers` in either of these places:
  [plugins/host-marketplace › Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads)
  - The marketplace's `url` source: the `url` source you registered the marketplace from, such as an
    `extraKnownMarketplaces` entry.
  - The plugin's entry: on the plugin's `marketplace.json` entry, beside `source`.
- In either place, set a `headersHelper` command instead of `headers` when the value is short-lived, such as a token
  your registry generates on request. Claude Code runs the command and sends the JSON object it prints as that place's
  headers.
  [plugins/host-marketplace › Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads)
- The place you choose decides which downloads get the headers and when Claude Code runs the command:
  [plugins/host-marketplace › Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads)

  | Place | Downloads that get the headers | When Claude Code runs a `headersHelper` set there |
  | :- | :- | :- |
  | Marketplace `url` source | Archive downloads on the marketplace URL's origin, meaning the same scheme, host, and port | Before each fetch of the marketplace's `marketplace.json` and before each archive download on that origin. Claude Code reuses one run's output for up to 60 seconds |
  | Plugin entry | That entry's download only | Only when a user [installs or updates that one plugin by itself](https://code.claude.com/docs/en/plugins/host-marketplace#how-users-accept-a-headershelper-command) |

- Where both places set a header of the same name, Claude Code sends the entry's value. Within one place, a header the
  command prints overrides a header of the same name listed in `headers`.
  [plugins/host-marketplace › Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads)
- Claude Code requires `"strict": false` of a `marketplace.json` entry that sets `headersHelper`. This entry sets
  `headersHelper` beside `source`:
  [plugins/host-marketplace › Add a headersHelper to a plugin entry](https://code.claude.com/docs/en/plugins/host-marketplace#add-a-headershelper-to-a-plugin-entry)

  ```json
  {
    "name": "my-plugin",
    "description": "Formatting commands for internal services",
    "strict": false,
    "source": {
      "source": "archive",
      "url": "https://registry.example.com/plugins/my-plugin-2.1.0.zip"
    },
    "headersHelper": "/opt/bin/mint-registry-token.sh"
  }
  ```

- Unlike an entry in a marketplace's `marketplace.json`, an inline plugin entry in settings, under a `settings`
  marketplace source, doesn't need `"strict": false`, because a settings file carries no manifest fields to inline.
  [settings-reference › Marketplace source types](https://code.claude.com/docs/en/settings-reference#marketplace-source-types)
- To check the entry, run `claude plugin install my-plugin@your-marketplace` in your shell. Claude Code shows you the
  command and the archive URL, and downloads the zip after you accept.
  [plugins/host-marketplace › Add a headersHelper to a plugin entry](https://code.claude.com/docs/en/plugins/host-marketplace#add-a-headershelper-to-a-plugin-entry)

## Writing a `headersHelper` command

- Whether you set `headersHelper` on a marketplace's `url` source or on a plugin entry, write the command to meet these
  requirements:
  [plugins/host-marketplace › Write the headersHelper command](https://code.claude.com/docs/en/plugins/host-marketplace#write-the-headershelper-command)
  - Command text: at most 500 characters of printable ASCII, with no run of four or more spaces.
  - Output: print one JSON object of header names and string values on stdout, then exit 0 within 10 seconds.
  - Shell and working directory: Claude Code runs the command through `sh`, or through `cmd.exe` on Windows. The
    working directory is the configuration directory, which is `~/.claude` or `CLAUDE_CONFIG_DIR`. Give an absolute
    path or a command on `PATH`, because a relative path resolves against that directory, not the user's project.
  - Variables Claude Code removes: when the command is set in a `marketplace.json` entry, or in a project's
    `.claude/settings.json` or `.claude/settings.local.json`, Claude Code removes from the environment every variable
    whose name looks like a credential, by the
    [same rule it applies to an MCP `headersHelper`](https://code.claude.com/docs/en/mcp#which-variables-a-helper-can-read).
    `ANTHROPIC_API_KEY` and `MY_REGISTRY_TOKEN` are both removed, so have the command read its credential from a file
    or a credential store. This removal doesn't apply to a command set in user settings, a `--settings` file, or
    managed settings.
  - Variables Claude Code sets: `CLAUDE_CODE_MARKETPLACE_URL` and `CLAUDE_CODE_MARKETPLACE_NAME` for a `url` source's
    command, and `CLAUDE_CODE_PLUGIN_NAME` and `CLAUDE_CODE_PLUGIN_ARCHIVE_URL` for an entry's command.
    `CLAUDE_CODE_MARKETPLACE_NAME` is unset on the first fetch after a user adds a marketplace by URL, because that
    fetch is what supplies the name.
- A command that mints a bearer token prints an object like this one:
  [plugins/host-marketplace › Write the headersHelper command](https://code.claude.com/docs/en/plugins/host-marketplace#write-the-headershelper-command)

  ```json
  {"Authorization": "Bearer eyJhbGciOiJSUzI1NiJ9"}
  ```

## When a command is skipped or headers are dropped

- A `headersHelper` command doesn't run, or headers from `headers` or from the command's output are dropped, when one
  of the following applies:
  [plugins/host-marketplace › When Claude Code skips a headersHelper command or drops its output](https://code.claude.com/docs/en/plugins/host-marketplace#when-claude-code-skips-a-headershelper-command-or-drops-its-output)
  - Command fails: if the command exits non-zero, runs past 10 seconds, or prints anything other than a JSON object of
    string values, the fetch or download the command was run for doesn't happen.
  - Marketplace URL doesn't start with `https://`: that `url` source's command doesn't run, and requests carry only the
    headers listed in its `headers` field.
  - Redirect leaves the origin: when a download is redirected off the archive URL's origin, the redirected request
    carries no `headers` values or command output from either the marketplace `url` source or the plugin entry.
  - Entry sets a routing or identity header: Claude Code drops request-routing and client-identity names such as
    `Host`, `Cookie`, and `X-Forwarded-*` from an entry's `headers` and command output, and keeps authentication names
    such as `Authorization`. Every `marketplace.json` entry is filtered this way.
  - Command set in an `--add-dir` directory's settings: the command is ignored, on a `url` source and on an inline
    plugin entry alike, and only that file's `headers` are sent.
  - Managed settings block the command: setting `disableCommandPluginSources` to `true` blocks `headersHelper`
    commands, and `allowManagedHooksOnly` blocks them too unless `disableCommandPluginSources` is explicitly `false`.
    Under either block, Claude Code still runs the command for a marketplace that managed settings themselves declare.
- For an inline plugin entry in settings, Claude Code drops request-routing and client-identity header names from an
  entry in a project's `.claude/settings.json` or `.claude/settings.local.json`, because a repository can supply those
  files. It applies the same filter to an entry in an `--add-dir` directory's settings, and no filter to an entry in
  your user settings, a `--settings` file, or managed settings.
  [settings-reference › Marketplace source types](https://code.claude.com/docs/en/settings-reference#marketplace-source-types)

## Acceptance of an entry's command

- Each time a user installs or updates a single plugin in these places, they see the entry's `headersHelper` command
  and archive URL, and the command runs only after they accept:
  [plugins/host-marketplace › How users accept a headersHelper command](https://code.claude.com/docs/en/plugins/host-marketplace#how-users-accept-a-headershelper-command)
  - Terminal session: from the plugin's own view in `/plugin`.
  - Shell: with `claude plugin install` or `claude plugin update`.
- In a non-interactive shell, pass `--yes` to accept the command. To accept only the command that a previous `--json`
  run displayed, pass `--accept-command` with the `sha256` the run reported.
  [plugins/host-marketplace › How users accept a headersHelper command](https://code.claude.com/docs/en/plugins/host-marketplace#how-users-accept-a-headershelper-command)
- In these places, Claude Code runs only the command it showed, for the archive URL it showed. If the entry's command
  or archive URL changed in between, Claude Code refuses the install or update. A change in the query string alone
  doesn't count, except with `--accept-command`.
  [plugins/host-marketplace › How users accept a headersHelper command](https://code.claude.com/docs/en/plugins/host-marketplace#how-users-accept-a-headershelper-command)
- If a user types `/plugin install` in these forms, the `headersHelper` command or `command` source runs without a
  prompt, and they see it afterward:
  [plugins/host-marketplace › How users accept a headersHelper command](https://code.claude.com/docs/en/plugins/host-marketplace#how-users-accept-a-headershelper-command)
  - `<plugin>@<marketplace>`, typed or picked from the command's suggestion list, for the official marketplace or one
    declared in user settings, a `--settings` file, or managed settings.
  - A git address such as `owner/repo`, alone or after `--marketplace`.
- On any operation other than a single-plugin install or update, Claude Code neither runs an entry's `headersHelper`
  command nor downloads its archive. The plugin stays at its installed version or stays uninstalled, and the user sees
  one of these results:
  [plugins/host-marketplace › Installs and updates that refuse a command instead of asking](https://code.claude.com/docs/en/plugins/host-marketplace#installs-and-updates-that-refuse-the-command-instead-of-asking)
  - Installing several plugins at once, from a plugin suggestion, or as another plugin's dependency: Claude Code
    refuses the plugin that has the command and directs the user to that plugin's own view in `/plugin`. The other
    plugins in a bulk install still install. A plugin that depends on the refused plugin fails to install until the
    user installs the refused plugin by itself.
  - Background auto-update, or session start for a plugin whose archive was never downloaded: Claude Code lists the
    plugin in the `/plugin` Errors tab so the user knows to install or update it themselves.

## When a marketplace `url` source's command runs

- You declare a marketplace `url` source's `headersHelper` in a settings file, such as an `extraKnownMarketplaces`
  entry, rather than in the catalog the marketplace publishes. Claude Code therefore doesn't ask the user to accept it
  on each install or update. Instead, the settings file that declares it decides when Claude Code runs it:
  [plugins/host-marketplace › When a marketplace `url` source's command runs](https://code.claude.com/docs/en/plugins/host-marketplace#when-a-marketplace-url-sources-command-runs)

  | Settings file | When Claude Code runs the command |
  | :- | :- |
  | User settings, a `--settings` file, or a managed settings file on the machine | Without asking, including during a background marketplace refresh |
  | A project's `.claude/settings.json` or `.claude/settings.local.json` | Only after the user accepts the [workspace trust dialog](https://code.claude.com/docs/en/permissions#what-runs-before-you-trust-a-folder) for that folder itself. A `-p` or SDK session doesn't count as accepting it, and neither does trust granted to a parent folder |
  | Server-managed settings | In an interactive session where Claude Code [asks for approval](https://code.claude.com/docs/en/server-managed-settings#security-approval-dialogs), only after the user approves the delivered settings. In one where Claude Code skips the dialog, without asking |

- For an inline plugin entry in one of these files, Claude Code requires the same folder trust or settings approval as
  for a marketplace-level command in that file. Each install or update also follows the acceptance rules for an
  entry's `headersHelper` command.
  [plugins/host-marketplace › When a marketplace `url` source's command runs](https://code.claude.com/docs/en/plugins/host-marketplace#when-a-marketplace-url-sources-command-runs)

## Not stated by the documentation

- How Claude Code authenticates to a private npm registry for an `npm` source. The documentation says only that it
  fetches the package with your npm client.
  [plugins/marketplace-reference › npm plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#npm-plugin-source)
- Whether a plugin entry's `headers` and `headersHelper` apply to any source type other than `archive`. The
  documentation describes them for archive downloads only.
  [plugins/host-marketplace › Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads)
