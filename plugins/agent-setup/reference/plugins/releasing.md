# Releasing plugins

Publishing a plugin and keeping it current: hosting a marketplace, versions, tags, release channels, renames and
removals, and Anthropic's directory.

## Contents

- Distribution routes
- Before a release
- Publishing from the plugin's own repository
- Hosting a marketplace
- Download and extraction limits
- Files in a hosted marketplace
- Organisation settings and company rollout
- How updates reach users
- Versions
- Holding users on one version
- Release channels
- `claude plugin tag`
- Earlier compatible releases
- Changing a command source
- Renames
- Removals
- What a marketplace cannot do
- Anthropic's directory

## Distribution routes

- Publishing a Claude Code plugin means listing it in a marketplace, a JSON catalog that lists plugins and where to
  fetch each one, so that other people can install it by name and receive your updates. To share a plugin without
  publishing it, send people the plugin's directory or a `.zip` of it to load themselves.
  [plugins/publish › Publish and distribute a plugin](https://code.claude.com/docs/en/plugins/publish#page-title)
- Choose a distribution option based on who needs to install the plugin. Auto-update is a per-marketplace setting on
  the user's side that fetches new versions in the background.
  [plugins/publish › Choose how to distribute](https://code.claude.com/docs/en/plugins/publish#choose-how-to-distribute)

  | Route | Who can install | What you need | Do users get your updates automatically? |
  | - | - | - | - |
  | [No marketplace](https://code.claude.com/docs/en/plugins/publish#share-a-plugin-without-a-marketplace) | The people you send the plugin folder or a `.zip` of it | The plugin's folder | None. They load the copy you sent |
  | [Your own marketplace](https://code.claude.com/docs/en/plugins/publish#publish-through-your-own-marketplace) | Anyone who can reach the repository, which can be a private one your team can clone | A git repository or other host with a `.claude-plugin/marketplace.json` that lists your plugin | Off |
  | [Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory) | People who add it on claude.ai or in Cowork. It also loads in their Claude Code sessions through [account sync](https://code.claude.com/docs/en/plugins/loading#synced-plugins) | A GitHub repository holding the plugin and a paid claude.ai plan to submit from | Yes, after the version you push is published |

- Your own marketplace is a `.claude-plugin/marketplace.json` file that lists your plugin, added to a git repository.
  Once the file is in the repository, the plugin is published, with no submission form. You can keep the file in the
  plugin's own repository or in a separate one.
  [plugins/publish › Publish through your own marketplace](https://code.claude.com/docs/en/plugins/publish#publish-through-your-own-marketplace)
- Anyone who can clone the repository can install from it, so if the repository is private, the marketplace is
  private too.
  [plugins/publish › Control who can install](https://code.claude.com/docs/en/plugins/publish#control-who-can-install)

## Before a release

- The steps below come before a first release. Before each later release, check the version, validate the plugin, and
  confirm the new version loads.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
- Name: choose a kebab-case name such as `deploy-helper`, because `claude plugin validate` warns on other forms.
  Treat it as permanent, because users install, enable, and configure your plugin by `name@marketplace`. Set
  `displayName` in `plugin.json` for the label users see.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
- Versioning: either increment `version` in `plugin.json` on every release, or omit it in a git-hosted marketplace so
  Claude Code uses the commit SHA instead.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
- If you set `version` and later push commits without changing it, `claude plugin update` prints
  `<name> is already at the latest version (1.0.0).` and users keep the old copy.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
- Validate: in your shell, run `claude plugin validate --strict ./your-plugin`. A clean run prints
  `✔ Validation passed`.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
  - In CI, keep `--strict`, which also fails the run with exit code 1 on warnings such as an unknown manifest field
    or a missing `version`. Drop `--strict` if you chose to omit `version`.
  - Validation reports component paths that don't start with `./`. Inside hook commands and MCP server configs, refer
    to files as `${CLAUDE_PLUGIN_ROOT}/...`.
- Install it from a local marketplace: create a local marketplace that lists the plugin. In your shell, add it with
  `claude plugin marketplace add ./path-to-marketplace`, install the plugin from it, and start a session to confirm
  it loads.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
- Metadata: set `description`, `author`, `homepage`, and `repository` in `plugin.json`, and add a `README.md` at the
  plugin root. `homepage` must parse as a URL.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)
- If you have an eval suite, run `claude plugin eval` in your shell to catch regressions when you change the plugin.
  [plugins/publish › Prepare your plugin for release](https://code.claude.com/docs/en/plugins/publish#prepare-your-plugin-for-release)

## Publishing from the plugin's own repository

- To publish from the plugin's own repository, save the marketplace file beside `plugin.json` in `.claude-plugin/`,
  with one entry whose `source` is `"./"`, the repository root. Give the entry the same `name` as `plugin.json`.
  [plugins/publish › Add the marketplace file to your repository](https://code.claude.com/docs/en/plugins/publish#add-the-marketplace-file-to-your-repository)

  ```json
  {
    "name": "your-marketplace",
    "owner": { "name": "Your Name" },
    "plugins": [
      { "name": "deploy-helper", "source": "./" }
    ]
  }
  ```

- Replace `your-marketplace` with a name that other authors are unlikely to pick, because a user can't have two
  marketplaces with the same name.
  [plugins/publish › Add the marketplace file to your repository](https://code.claude.com/docs/en/plugins/publish#add-the-marketplace-file-to-your-repository)
- In your shell, run `claude plugin validate .` in the repository before you push.
  [plugins/publish › Add the marketplace file to your repository](https://code.claude.com/docs/en/plugins/publish#add-the-marketplace-file-to-your-repository)

## Hosting a marketplace

- Hosting a marketplace means putting your `marketplace.json` catalog where other people can add it with
  `/plugin marketplace add`, install its plugins, and keep receiving your changes after you push.
  [plugins/host-marketplace › Host and maintain a marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#page-title)
- You can host the marketplace on GitHub, on another git host, as a hosted `marketplace.json` URL, or in a directory
  on a shared filesystem. Send your users the add command for your host and tell them what they need on their
  machine.
  [plugins/host-marketplace › Host your marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#host-your-marketplace)

  | Host | Users run, in a Claude Code session | What users need |
  | - | - | - |
  | GitHub | `/plugin marketplace add your-org/your-marketplace` | `git`, and for a private repository the access described under [Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace) |
  | GitLab, Bitbucket, GitHub Enterprise Server, or another git host | `/plugin marketplace add https://gitlab.example.com/team/plugins.git` | `git`, and access to the host from their machine. Send the full URL, because `owner/repo` shorthand always means github.com |
  | A hosted `marketplace.json` URL | `/plugin marketplace add https://plugins.example.com/marketplace.json` | HTTPS access to the URL. Users don't need `git` for the catalog itself |
  | A directory on a shared filesystem | `/plugin marketplace add /Volumes/shared/claude-plugins` | Read access to the path |

- To pin a branch or tag of a GitHub or git-URL marketplace, tell users to append `#<ref>`, as in
  `your-org/your-marketplace#stable`.
  [plugins/host-marketplace › Host your marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#host-your-marketplace)
- Users install a plugin by its entry's `name` and the top-level `name` in your `marketplace.json`, as in
  `/plugin install code-formatter@your-marketplace`.
  [plugins/host-marketplace › Host your marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#host-your-marketplace)
- Tell your users to add the marketplace and then install the plugin from their shell, replacing the source and names
  with yours.
  [plugins/publish › Tell users how to install](https://code.claude.com/docs/en/plugins/publish#tell-users-how-to-install)
  - Add the marketplace once: `claude plugin marketplace add your-org/your-marketplace`, where the argument is a
    GitHub `owner/repo` shorthand, a URL, or a path.
  - Install the plugin: `claude plugin install deploy-helper@your-marketplace`.
  - Or do both from inside a session: `/plugin install deploy-helper --marketplace your-org/your-marketplace`.
  - Or do both from the shell in one command:
    `claude plugin install deploy-helper --marketplace your-org/your-marketplace`.
- To share the marketplace with everyone who works in one repository, run
  `claude plugin marketplace add your-org/your-marketplace --scope project` there once from your shell and commit the
  `.claude/settings.json` it writes. Claude Code then registers the marketplace for each teammate who trusts the
  folder.
  [plugins/host-marketplace › Register the marketplace for everyone in a repository](https://code.claude.com/docs/en/plugins/host-marketplace#register-the-marketplace-for-everyone-in-a-repository)
- When users add your marketplace as a bare `marketplace.json` URL, Claude Code downloads only that file. An entry in
  your `plugins` array whose `source` is a relative path such as `./plugins/formatter` then fails at install with
  `its marketplace entry path does not stay inside the marketplace directory`. Give every entry a source that can be
  fetched on its own, such as a `github` repository or an `archive` URL, or host the marketplace in a git repository
  so Claude Code clones the whole tree.
  [plugins/host-marketplace › Avoid relative-path entries in a URL-hosted marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#avoid-relative-path-entries-in-a-url-hosted-marketplace)

## Download and extraction limits

- When users add your marketplace as a `marketplace.json` URL, or install an entry with an `archive` source, Claude
  Code downloads the file from your server. The download fails past the limits in this table.
  [plugins/host-marketplace › Stay within the download limits for hosted files](https://code.claude.com/docs/en/plugins/host-marketplace#stay-within-the-download-limits-for-hosted-files)

  | File | Largest download | Time for your server to respond | Redirects |
  | - | - | - | - |
  | `marketplace.json` from a `url` marketplace source | 5 MiB | 10 seconds | A redirect to a different origin must use `https://` and can't point at a loopback, link-local, or cloud-metadata host, so a redirect from `https://` to `http://` fails |
  | Zip from an `archive` plugin source | 256 MiB | 120 seconds | At most five. Every redirect target must use `https://` and can't point at a loopback, link-local, or cloud-metadata host |

- A request that a redirect sends to a different origin carries none of the headers you configured on the marketplace
  source or the plugin entry.
  [plugins/host-marketplace › Stay within the download limits for hosted files](https://code.claude.com/docs/en/plugins/host-marketplace#stay-within-the-download-limits-for-hosted-files)
- After an archive downloads, the install fails when the zip exceeds any of these extraction limits:
  [plugins/host-marketplace › Stay within the download limits for hosted files](https://code.claude.com/docs/en/plugins/host-marketplace#stay-within-the-download-limits-for-hosted-files)
  - Entries: 100,000 files and directories
  - File size: 512 MiB for any one file, uncompressed
  - Total size: 1 GiB uncompressed
  - Compression ratio: uncompressed content 50 times the size of the zip

## Files in a hosted marketplace

- When users add your marketplace from a shared directory, Claude Code reads plugins with relative-path sources
  directly from that directory instead of copying them. Users see your edits when they next start a session or run
  `/reload-plugins`, without an update step or a version bump.
  [plugins/host-marketplace › Edit plugins in place on a shared directory](https://code.claude.com/docs/en/plugins/host-marketplace#edit-plugins-in-place-on-a-shared-directory)
- Keep the files your plugins need out of Git LFS. When users add a marketplace hosted in a git repository, or install
  a git-based plugin it lists, Claude Code clones that marketplace or plugin repository onto their machine. The clone
  never downloads LFS content, so LFS-tracked files arrive as pointer files.
  [plugins/host-marketplace › Keep plugin files out of Git LFS](https://code.claude.com/docs/en/plugins/host-marketplace#keep-plugin-files-out-of-git-lfs)
- To share files between your plugin and other parts of the same marketplace, create symbolic links inside your plugin
  directory. What the cache copy does with each link depends on where its target resolves. This command creates a
  link from inside a marketplace plugin to a shared skill defined by a sibling plugin. On Windows, use `mklink /D`
  from an elevated Command Prompt or enable Developer Mode.
  [plugins/host-marketplace › Share files within a marketplace with symlinks](https://code.claude.com/docs/en/plugins/host-marketplace#share-files-within-a-marketplace-with-symlinks)

  ```bash
  ln -s ../../shared-plugin/skills/foo ./skills/foo
  ```

## Organisation settings and company rollout

- On a Team or Enterprise plan, you can also distribute the marketplace through the **Marketplaces** tab or page in
  **Organization settings**. Organization sync reads the repository through your organization's GitHub or GitLab
  connection on claude.ai, so your users' git credentials aren't involved.
  [plugins/host-marketplace › Distribute through organization settings](https://code.claude.com/docs/en/plugins/host-marketplace#distribute-through-organization-settings)
- Organization sync is stricter about the repository than `/plugin marketplace add` is.
  [plugins/host-marketplace › Distribute through organization settings](https://code.claude.com/docs/en/plugins/host-marketplace#distribute-through-organization-settings)
  - Marketplace repository: on github.com and gitlab.com, it must be private or internal.
  - Plugin sources: organization sync accepts only some source types.
  - Top-level `bin/` directory: claude.ai rejects a plugin that has one and syncs the rest of the marketplace. The
    error message starts with `Plugin contains a top-level bin/ directory`. Keep executables in another directory,
    such as `scripts/`, and reference them as `${CLAUDE_PLUGIN_ROOT}/scripts/<name>` from your hooks or MCP server
    configs.
- Rolling a plugin out to a company involves you as the marketplace owner, an administrator who controls managed
  settings, and each person who uses Claude Code. You can run the rollout without the administrator, in which case
  each person adds the marketplace and installs the plugin themselves.
  [plugins/host-marketplace › Roll out to a whole company](https://code.claude.com/docs/en/plugins/host-marketplace#roll-out-to-a-whole-company)

  | Who | What they do | Where it's covered |
  | - | - | - |
  | You, the marketplace owner | Keep the catalog in a repository only the company can read, send the add command for your host, and say what each person needs on their machine | [Host your marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#host-your-marketplace) and [Grant access to a private marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#grant-access-to-a-private-marketplace) |
  | An administrator | Registers the marketplace and turns its plugins on for everyone with `extraKnownMarketplaces` and `enabledPlugins` in managed settings, and sets `autoUpdate` there | [Require a marketplace and its plugins](https://code.claude.com/docs/en/plugins/org#require-a-marketplace-and-its-plugins) and [Set update policy](https://code.claude.com/docs/en/plugins/org#set-update-policy) |
  | Each person | Needs read access to a private git repository, with credentials already stored on their machine. Without an administrator, they also run the add and install commands | [Add a private marketplace](https://code.claude.com/docs/en/plugins/install#add-a-private-marketplace) |

- For users who have no git-host account, there are three ways to reach them: entry sources that need no git
  account, a pre-populated plugins directory, and claude.ai organization settings, where your users' git credentials
  aren't involved.
  [plugins/host-marketplace › Roll out to a whole company](https://code.claude.com/docs/en/plugins/host-marketplace#roll-out-to-a-whole-company)

## How updates reach users

- Your changes reach users through background auto-update, once it's turned on for your marketplace, or when users
  update the plugin themselves. In both cases a user gets a new copy of a plugin only when its computed version
  changes.
  [plugins/host-marketplace › Keep users up to date](https://code.claude.com/docs/en/plugins/host-marketplace#keep-users-up-to-date)
- Background auto-update is off for your marketplace by default, and `marketplace.json` has no field to turn it on. A
  user or an admin turns it on.
  [plugins/host-marketplace › Turn on auto-update](https://code.claude.com/docs/en/plugins/host-marketplace#turn-on-auto-update)
  - Each user goes to **Marketplaces** in `/plugin`, selects your marketplace, and turns on auto-update.
  - If an admin sets `"autoUpdate": true` on your marketplace's `extraKnownMarketplaces` entry in managed settings,
    it's on for everyone who receives those settings.
- Without auto-update, users receive your changes when they run `/plugin marketplace update <name>` in a session or
  `claude plugin update <plugin>@<name>` in the shell.
  [plugins/host-marketplace › Turn on auto-update](https://code.claude.com/docs/en/plugins/host-marketplace#turn-on-auto-update)
- `claude plugin update deploy-helper@your-marketplace` in the user's shell refreshes the marketplace and installs the
  new copy when your plugin's version has changed. Once auto-update is on, it does the same as `claude plugin update`
  on a delay after the session starts.
  [plugins/publish › Ship updates to users](https://code.claude.com/docs/en/plugins/publish#ship-updates-to-users)

## Versions

- To release a new version to users, change the plugin's `version`. Users get a new copy only when the plugin's
  computed version differs from the one they have. That version comes from `plugin.json` first, then from the
  marketplace entry.
  [plugins/host-marketplace › Release a new version](https://code.claude.com/docs/en/plugins/host-marketplace#release-a-new-version)
- A plugin that users load in place from a marketplace they added from a local path isn't controlled by `version`. It
  loads your current files at every session start, whatever its version string says.
  [plugins/host-marketplace › Release a new version](https://code.claude.com/docs/en/plugins/host-marketplace#release-a-new-version)
- For every install other than an in-place load or one from a `command` source, either increase `version` on each
  release or omit it.
  [plugins/host-marketplace › Release a new version](https://code.claude.com/docs/en/plugins/host-marketplace#release-a-new-version)
  - Bump `version` on each release: users stay on their cached copy until the string changes. If you set
    `"version": "1.0.0"` and push new commits without changing it, users don't receive them.
  - Omit `version`: users track your commits instead. Leave `version` out of both `plugin.json` and the marketplace
    entry.
- Don't set `version` in both `plugin.json` and the marketplace entry. If you do, Claude Code uses the `plugin.json`
  value without warning, and `claude plugin validate` reports the mismatch as
  `Entry declares version "<a>" but <path>/plugin.json says "<b>"`.
  [plugins/host-marketplace › Release a new version](https://code.claude.com/docs/en/plugins/host-marketplace#release-a-new-version)
- If you publish through your own marketplace and your `plugin.json` sets `version`, increment it and push. Users who
  run `claude plugin update` or have auto-update on then receive the new version.
  [plugins/publish › Release a new version](https://code.claude.com/docs/en/plugins/publish#release-a-new-version)

## Holding users on one version

- To hold users on a version, choose which ref, commit, or tag they get:
  [plugins/host-marketplace › Hold users on one version](https://code.claude.com/docs/en/plugins/host-marketplace#hold-users-on-one-version)
  - `ref` and `sha` on the plugin entry: `ref` names a branch or tag and `sha` names a commit for a `github`, `url`,
    or `git-subdir` source.
  - `#<ref>` on the add command: users who add `your-org/your-marketplace#stable` get that branch or tag of the
    catalog.
  - `<plugin>--v<version>` tags: a dependency's version range resolves against these tags.
- A changed entry reaches users as any release does: only when the computed version changes.
  [plugins/host-marketplace › Hold users on one version](https://code.claude.com/docs/en/plugins/host-marketplace#hold-users-on-one-version)

## Release channels

- To offer stable and early-access tracks, host two marketplaces whose entries point at different refs of the same
  plugin, and let each user add the one they want.
  [plugins/host-marketplace › Run release channels](https://code.claude.com/docs/en/plugins/host-marketplace#run-release-channels)
- Give the two `marketplace.json` files different `name` values. Claude Code identifies a marketplace by its `name`,
  so a user can't have two marketplaces with the same name registered at once.
  [plugins/host-marketplace › Run release channels](https://code.claude.com/docs/en/plugins/host-marketplace#run-release-channels)
- With these two catalogs, users who add `stable-tools` install `code-formatter` from the `stable` branch, and users
  who add `latest-tools` install it from `latest`:
  [plugins/host-marketplace › Run release channels](https://code.claude.com/docs/en/plugins/host-marketplace#run-release-channels)

  ```json
  {
    "name": "stable-tools",
    "owner": { "name": "Your Org" },
    "plugins": [
      { "name": "code-formatter", "source": { "source": "github", "repo": "your-org/code-formatter", "ref": "stable" } }
    ]
  }
  ```

  ```json
  {
    "name": "latest-tools",
    "owner": { "name": "Your Org" },
    "plugins": [
      { "name": "code-formatter", "source": { "source": "github", "repo": "your-org/code-formatter", "ref": "latest" } }
    ]
  }
  ```

- Give the two refs different `plugin.json` versions, or omit `version` so the commit SHA distinguishes them. Updates
  are detected by comparing versions, so a ref that moves without a version change leaves users on the cached copy.
  [plugins/host-marketplace › Run release channels](https://code.claude.com/docs/en/plugins/host-marketplace#run-release-channels)
- To assign the channels to user groups instead of letting users choose, an admin gives each group the matching
  `extraKnownMarketplaces` entry.
  [plugins/host-marketplace › Run release channels](https://code.claude.com/docs/en/plugins/host-marketplace#run-release-channels)

## `claude plugin tag`

- Tag the release in git when other plugins declare a version range on yours, because those ranges resolve against
  tags. To tag, run `claude plugin tag` in your shell from the plugin directory. It creates a `{name}--v{version}`
  tag. Add `--push` to send the tag to `origin`.
  [plugins/publish › Tag a release](https://code.claude.com/docs/en/plugins/publish#tag-a-release)
- `claude plugin tag [path] [options]` creates an annotated git tag named `<name>--v<version>` for a plugin release.
  Before tagging, the command checks that the plugin's `plugin.json` and any marketplace entry that lists it agree on
  the version.
  [plugins/cli-reference › plugin tag](https://code.claude.com/docs/en/plugins/cli-reference#plugin-tag)
- The `[path]` is the plugin directory, defaulting to the current directory. The command finds the marketplace entry
  by walking up from that directory to a `.claude-plugin/marketplace.json` that lists the plugin.
  [plugins/cli-reference › plugin tag](https://code.claude.com/docs/en/plugins/cli-reference#plugin-tag)

  | Flag | Description |
  | - | - |
  | `--push` | Push the tag to `--remote` after creating it |
  | `--dry-run` | Print what would be tagged without creating the tag |
  | `-f, --force` | Skip the dirty-working-tree and tag-already-exists checks |
  | `-m, --message <msg>` | Tag annotation message. `%s` stands for the version. Defaults to `<name> <version>` |
  | `--remote <name>` | Remote to push to with `--push`. Defaults to `origin` |

- With `--dry-run`, as in `claude plugin tag plugins/formatter --dry-run`, Claude Code prints the plan: the plugin
  name, the version and which file it came from, the matching marketplace entry when there is one, the tag name, and
  the `git tag` and `git push` commands it would run.
  [plugins/cli-reference › plugin tag](https://code.claude.com/docs/en/plugins/cli-reference#plugin-tag)
- Without `--dry-run`, Claude Code prints `Created tag formatter--v1.0.0` and either `Pushed to origin` or the push
  command to run yourself. If the push fails, the tag is still created locally and the command exits with an error.
  [plugins/cli-reference › plugin tag](https://code.claude.com/docs/en/plugins/cli-reference#plugin-tag)
- The command exits `1` and prints the reason when it can't tag safely. Common reasons are: no `version` in
  `plugin.json` or the marketplace entry, the tag already exists, and the working tree is dirty.
  [plugins/cli-reference › plugin tag](https://code.claude.com/docs/en/plugins/cli-reference#plugin-tag)

## Earlier compatible releases

- To keep serving users whose Claude Code version is outside your newest release's `engines` range, tag an earlier
  release that supports their version. Those users can then get that release when they install from your marketplace
  or update from a lower version.
  [plugins/publish › Offer an earlier compatible release](https://code.claude.com/docs/en/plugins/publish#offer-an-earlier-compatible-release)
- For a `github`, `url`, `git-subdir`, or relative-path source, set up your tags and marketplace entry so that Claude
  Code can find the release:
  [plugins/publish › Offer an earlier compatible release](https://code.claude.com/docs/en/plugins/publish#offer-an-earlier-compatible-release)
  - Tag each release: set `version` in `plugin.json`, then create and push a tag in the repository that hosts the
    plugin. To tag a past release, check out its commit first.
  - Keep a compatible release among your five highest tags: Claude Code tries up to five, highest first. It skips
    pre-release versions and tags at or above the out-of-range release's version, so increment `version` when you
    change the range.
  - Match the names: give the entry the same `name` as `plugin.json`, because Claude Code looks up tags by the
    entry's name.
  - Leave `engines` out of the entry: set the range in `plugin.json`. Claude Code applies the entry's range to an
    earlier release that sets none, which can exclude those users.
  - Leave the source unpinned: omit `ref` and `sha` from the source. For a relative path, tell users to add your
    marketplace's git repository without a ref such as `#stable`.
  - Plan for users with no GitHub SSH key: for a source written as `owner/repo`, or a relative path in a marketplace
    added that way, tell them to set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` so that the tag lookup uses HTTPS.
- To test the setup:
  [plugins/publish › Offer an earlier compatible release](https://code.claude.com/docs/en/plugins/publish#offer-an-earlier-compatible-release)
  1. Install a Claude Code version that the earlier release supports and the newest doesn't.
  2. Add the marketplace from its git host.
  3. With the plugin not yet installed, run `claude plugin install deploy-helper@your-marketplace` in your shell.
  4. Look for text such as `Installed 1.4.0, the newest that works on your version`.

## Changing a command source

- If you change the `command` of a `command` source, or switch its `mode`, Claude Code runs the new command only after
  a user installs or updates the plugin again.
  [plugins/host-marketplace › Change the command of a command source](https://code.claude.com/docs/en/plugins/host-marketplace#change-the-command-of-a-command-source)
- After a user's copy of your marketplace picks up the change, that user sees the following:
  [plugins/host-marketplace › Change the command of a command source](https://code.claude.com/docs/en/plugins/host-marketplace#change-the-command-of-a-command-source)
  - No more background runs: the once-per-session run of the command stops for that user, so the tool's new output
    doesn't reach them.
  - An entry in the `/plugin` Errors tab: the entry shows the new command and the `claude plugin update` command to
    run.
- Tell users to run the `claude plugin update` command that entry shows, in a terminal. Claude Code shows them the new
  command and asks them to accept it.
  [plugins/host-marketplace › Change the command of a command source](https://code.claude.com/docs/en/plugins/host-marketplace#change-the-command-of-a-command-source)

## Renames

- A plugin's `name` is its identifier. Users reference it in the `enabledPlugins` and `pluginConfigs` settings keys
  and in `/plugin install`, so changing it breaks every existing install.
  [plugins/host-marketplace › Rename or remove a plugin](https://code.claude.com/docs/en/plugins/host-marketplace#rename-or-remove-a-plugin)
- To change the label users see in `/plugin` without breaking anything, set `displayName` in `plugin.json` and keep
  `name` unchanged.
  [plugins/host-marketplace › Rename or remove a plugin](https://code.claude.com/docs/en/plugins/host-marketplace#rename-or-remove-a-plugin)
- Never change a published plugin's `name`. After a rename, users who already installed it lose the plugin, because
  their install is recorded under the old name. A `renames` entry in your marketplace file migrates them instead.
  [plugins/publish › Rename or remove a plugin](https://code.claude.com/docs/en/plugins/publish#rename-or-remove-a-plugin)
- When you must change a `name`, add a top-level `renames` map to `marketplace.json` so Claude Code migrates existing
  users instead of reporting `Plugin "<name>" not found in marketplace`. Do the same when you remove an entry from
  `plugins`.
  [plugins/host-marketplace › Migrate users with a renames map](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map)
- Map each former name to its current name, or to `null` when the plugin is gone. This marketplace renames `formatter`
  to `code-formatter` and records that `legacy-linter` was removed:
  [plugins/host-marketplace › Migrate users with a renames map](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map)

  ```json
  {
    "name": "your-marketplace",
    "owner": { "name": "Your Org" },
    "plugins": [
      { "name": "code-formatter", "source": "./plugins/code-formatter" }
    ],
    "renames": {
      "formatter": "code-formatter",
      "legacy-linter": null
    }
  }
  ```

- After you push, a user who still has the old name enabled sees one of these results:
  [plugins/host-marketplace › Migrate users with a renames map](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map)
  - Renamed entry: the plugin loads under its new name. `claude plugin list` and the plugin's details under `/plugin`
    show `Renamed to "code-formatter" in the "your-marketplace" marketplace` once, and Claude Code rewrites the old
    key to the new one in `enabledPlugins` and `pluginConfigs` in the user, project, and local settings scopes.
  - `null` entry: the old key is dropped from those scopes and the user sees
    `Removed from the "your-marketplace" marketplace`.
  - Enabled in managed settings: the plugin still loads under its new name, but Claude Code can't rewrite managed
    settings, so the notice recurs until an admin updates `enabledPlugins` there.
- If users see `Plugin "<name>" not cached at <path>` for a renamed plugin, have them run `/reload-plugins` in a
  Claude Code session.
  [plugins/host-marketplace › Migrate users with a renames map](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map)
- Treat `renames` as append-only history. Keep old entries after everyone has migrated. When you rename again, add a
  second entry rather than editing the first, because Claude Code follows the chain from the oldest name.
  [plugins/host-marketplace › Migrate users with a renames map](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map)
- In your shell, run `claude plugin validate .` after editing the map. It rejects a chain that cycles or that ends
  anywhere other than `null` or a name in `plugins`, with `renames.<name>: chain does not resolve`.
  [plugins/host-marketplace › Migrate users with a renames map](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map)

## Removals

- To uninstall a removed plugin from users' machines rather than leave a copy behind, set
  `"forceRemoveDeletedPlugins": true` at the top level of `marketplace.json`. After a user's copy of your marketplace
  picks up your changes, Claude Code does the following when it starts a session on that user's machine:
  [plugins/host-marketplace › Uninstall removed plugins from users' machines](https://code.claude.com/docs/en/plugins/host-marketplace#uninstall-removed-plugins-from-users’-machines)
  1. Compares what users installed from your marketplace against the entries and the `renames` map, and treats any
     plugin that is neither listed nor renamed as removed.
  2. Uninstalls newly removed plugins at user scope, and at project and local scope for the folder that the session
     started in. Plugins installed only through managed settings stay in place.
  3. Lists each uninstalled plugin under **Needs attention** on the **Installed** tab in `/plugin`.
- Removed plugins stay installed for users whose `github` or `git` marketplace source has a `path` field other than
  `.claude-plugin/marketplace.json`.
  [plugins/host-marketplace › Uninstall removed plugins from users' machines](https://code.claude.com/docs/en/plugins/host-marketplace#uninstall-removed-plugins-from-users’-machines)

## What a marketplace cannot do

- Some things owners ask for have no field in `marketplace.json`. Here is the nearest option for each:
  [plugins/host-marketplace › Work around what a marketplace can't do](https://code.claude.com/docs/en/plugins/host-marketplace#work-around-what-a-marketplace-can’t-do)
  - Restrict what else users install: the marketplace allowlist is a managed setting, `strictKnownMarketplaces`.
  - Install or enable a plugin without the user asking: no entry field installs a plugin. Managed `enabledPlugins`
    does that for a fleet.
  - Show different entries to different users: entries carry no audience field, and every user who adds the
    marketplace sees the whole catalog. Host separate marketplaces for separate audiences.
  - Mark a plugin deprecated: there is no deprecation state. The option is to remove the entry, map its name to
    `null` in `renames`, and optionally set `forceRemoveDeletedPlugins`.
  - Turn on auto-update for your users: each user turns it on under **Marketplaces** in `/plugin`, or an admin sets
    `autoUpdate` in managed settings.
  - Carry git credentials: no marketplace field holds a git token. Access to a git-hosted marketplace or plugin
    follows the user's git setup. For `archive` sources, an entry can set `headers` or `headersHelper` instead.

## Anthropic's directory

- Anthropic's directory is the catalog that users browse on claude.ai and in Cowork to add plugins and connectors.
  Your listing also reaches Claude Code users. You submit from the developer portal at `claude.ai/directory/manage`.
  [plugins/publish › Submit to Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory)
- Anthropic's official marketplace, `claude-plugins-official`, doesn't take submissions through the directory portal.
  [plugins/publish › Submit to Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory)
- Submitting requires a paid claude.ai plan. On Team and Enterprise, you also need a role that can submit, such as
  Owner.
  [plugins/publish › Submit to Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory)
- If your organization isn't Verified, the directory refuses a plugin that includes certain components, such as a
  hook or a local MCP server. Remove these components before you submit, or publish through your own marketplace
  instead.
  [plugins/publish › Submit to Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory)
- To find problems that would get a submission refused, run this command in your shell, replacing `./your-plugin`
  with the path to your plugin directory:
  [plugins/publish › Submit to Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory)

  ```bash
  claude plugin validate ./your-plugin --profile directory --strict
  ```

- The `claude plugin validate` command runs a subset of Anthropic's directory checks, so also work through the
  [plugin pre-submission checklist](https://claude.com/docs/plugins/pre-submission-checklist#run-the-checks-before-you-submit)
  on claude.com.
  [plugins/publish › Submit to Anthropic's directory](https://code.claude.com/docs/en/plugins/publish#submit-to-anthropics-directory)
- A person who installs your plugin from the directory on claude.ai has it on their account, and Claude Code loads it
  as `<name>@synced`.
  [plugins/publish › How a listed plugin reaches Claude Code users](https://code.claude.com/docs/en/plugins/publish#how-a-listed-plugin-reaches-claude-code-users)
