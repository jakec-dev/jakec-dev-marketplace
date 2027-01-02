# Plugin dependencies

A plugin that needs another plugin: declaring the dependency, version constraints, how they resolve and install, and
removing dependencies nothing needs.

## Contents

- Declaring a dependency
- Bundles
- Dependencies in another marketplace
- Testing with a local dependency
- Tagging releases that others constrain
- Dependencies with a non-git source
- When a dependency installs
- How a constraint resolves
- Constraints from several plugins
- A plugin loaded from claude.ai
- Removing unneeded dependencies
- Not stated by the documentation

## Declaring a dependency

- A plugin dependency is another plugin that your plugin relies on, such as one whose MCP server or skill it calls. For
  each dependency, you can declare a version constraint, a semantic-version range such as `^2.0` or `~2.1.0`.
  [plugins/dependencies › Plugin dependencies](https://code.claude.com/docs/en/plugins/dependencies)
- The npm and Bun packages that a plugin's own code needs are a separate subject, Node.js package dependencies.
  [plugins/dependencies › Plugin dependencies](https://code.claude.com/docs/en/plugins/dependencies)
- List dependencies in the `dependencies` array of the plugin's `.claude-plugin/plugin.json`. This manifest declares one
  unversioned dependency and one constrained dependency:
  [plugins/dependencies › Declare a dependency with a version constraint](https://code.claude.com/docs/en/plugins/dependencies#declare-a-dependency-with-a-version-constraint)

  ```json
  {
    "name": "deploy-kit",
    "version": "3.1.0",
    "dependencies": [
      "audit-logger",
      { "name": "secrets-vault", "version": "~2.1.0" }
    ]
  }
  ```

- An entry can be a string: the plugin name alone, such as `"audit-logger"`, or `"name@marketplace"` to resolve it in
  another marketplace. With a bare string, your plugin accepts any version of the dependency.
  [plugins/dependencies › Declare a dependency with a version constraint](https://code.claude.com/docs/en/plugins/dependencies#declare-a-dependency-with-a-version-constraint)
- To set a version constraint, use an object with these fields, each a string:
  [plugins/dependencies › Declare a dependency with a version constraint](https://code.claude.com/docs/en/plugins/dependencies#declare-a-dependency-with-a-version-constraint)

  | Field | Description |
  | :- | :- |
  | `name` | The dependency's plugin name, as it appears in its marketplace entry. Claude Code looks it up in the same marketplace as the declaring plugin unless you set `marketplace`. Required. |
  | `version` | A [semantic-version range](https://github.com/npm/node-semver) such as `~2.1.0`, `^2.0`, `>=1.4`, or `=2.1.0`. For a git-backed dependency, check that its maintainer [tags releases](https://code.claude.com/docs/en/plugins/dependencies#tag-plugin-releases-for-version-resolution), and see [how a constraint resolves against tags](https://code.claude.com/docs/en/plugins/dependencies#how-a-constraint-resolves-against-tags). |
  | `marketplace` | A different marketplace to resolve `name` in. An allowlist controls cross-marketplace dependencies, described in [Depend on a plugin from another marketplace](https://code.claude.com/docs/en/plugins/dependencies#depend-on-a-plugin-from-another-marketplace). |

- A range doesn't match pre-release versions such as `2.0.0-beta.1` unless you opt in with a pre-release suffix such as
  `^2.0.0-0`.
  [plugins/dependencies › Declare a dependency with a version constraint](https://code.claude.com/docs/en/plugins/dependencies#declare-a-dependency-with-a-version-constraint)
- Without a version constraint, your plugin accepts any new release of a dependency. If that release renames an MCP tool
  your plugin calls, your plugin breaks for everyone who updates.
  [plugins/dependencies › Declare dependencies](https://code.claude.com/docs/en/plugins/dependencies#declare-dependencies)
- With a constraint such as `~2.1.0` on a dependency from a git-backed source, users who have your plugin installed keep
  receiving `2.1.x` patches of the dependency and never move to `2.2`. To upgrade, test against a newer release and then
  publish a new version of your plugin with a wider constraint.
  [plugins/dependencies › Declare dependencies](https://code.claude.com/docs/en/plugins/dependencies#declare-dependencies)
- For a dependency from the same marketplace listed in `plugin.json`, when a user installs your plugin, Claude Code
  installs and enables the dependency too.
  [plugins/publish › Declare dependencies](https://code.claude.com/docs/en/plugins/publish#declare-dependencies)

## Bundles

- To let users install a curated set of plugins with one command, publish a plugin whose manifest contains a `name` and
  a `dependencies` array. A plugin manifest needs only `name`, so this is a valid plugin.
  [plugins/dependencies › Bundle plugins for a team](https://code.claude.com/docs/en/plugins/dependencies#bundle-plugins-for-a-team)

  ```json
  {
    "name": "backend-standard",
    "version": "1.0.0",
    "description": "Standard plugin set for backend engineers",
    "dependencies": [
      "secrets-vault",
      "deploy-kit",
      { "name": "db-migrate", "version": "^3.0" },
      "oncall-runbook"
    ]
  }
  ```

- To add a plugin to the set later, publish a new version of the bundle with the extra dependency. When the marketplace
  doesn't auto-update by default, users either turn on auto-update for the marketplace or update manually:
  [plugins/dependencies › Bundle plugins for a team](https://code.claude.com/docs/en/plugins/dependencies#bundle-plugins-for-a-team)
  - With auto-update on for the marketplace, the next auto-update moves the bundle to the new version and installs the
    added dependency.
  - To update manually, run `claude plugin update backend-standard` in a shell, then `/reload-plugins` in an open
    session to install the newly added dependencies.
- To deploy a bundle to everyone in an organisation, an administrator adds it to `enabledPlugins` in managed settings.
  [plugins/dependencies › Bundle plugins for a team](https://code.claude.com/docs/en/plugins/dependencies#bundle-plugins-for-a-team)

## Dependencies in another marketplace

- By default, Claude Code doesn't install a dependency from a different marketplace than the declaring plugin's own,
  unless the user already has that dependency installed and enabled at the same scope. This default prevents one
  marketplace from silently installing plugins from a source the user hasn't reviewed.
  [plugins/dependencies › Depend on a plugin from another marketplace](https://code.claude.com/docs/en/plugins/dependencies#depend-on-a-plugin-from-another-marketplace)
- To allow the install, add the target marketplace's name to the `allowCrossMarketplaceDependenciesOn` allowlist in the
  root marketplace's `marketplace.json`. The root marketplace is the one that hosts the plugin the user is installing.
  This `marketplace.json` allows `deploy-kit` to depend on a plugin from `your-shared-marketplace`:
  [plugins/dependencies › Depend on a plugin from another marketplace](https://code.claude.com/docs/en/plugins/dependencies#depend-on-a-plugin-from-another-marketplace)

  ```json
  {
    "name": "your-marketplace",
    "owner": { "name": "Your Org" },
    "allowCrossMarketplaceDependenciesOn": ["your-shared-marketplace"],
    "plugins": [
      {
        "name": "deploy-kit",
        "source": "./deploy-kit",
        "dependencies": [
          { "name": "audit-logger", "marketplace": "your-shared-marketplace" }
        ]
      }
    ]
  }
  ```

- If `your-shared-marketplace` is off this allowlist and a user installs `deploy-kit`, Claude Code doesn't install
  `audit-logger` for it. What happens depends on where the dependency is declared:
  [plugins/dependencies › Depend on a plugin from another marketplace](https://code.claude.com/docs/en/plugins/dependencies#depend-on-a-plugin-from-another-marketplace)
  - Declared in the marketplace entry: `claude plugin install` refuses the install with a message that names the field
    to set and contains this text:

    ```text
    Dependency "audit-logger@your-shared-marketplace" (required by deploy-kit@your-marketplace) is in marketplace "your-shared-marketplace", which is not in the allowlist
    ```

  - Declared in `plugin.json`: the install completes without `audit-logger`, and `deploy-kit` then fails to load.
- The allowlist check doesn't apply to a dependency that is already enabled. If a user installs `audit-logger` from
  `your-shared-marketplace` themselves first, at the same scope, `deploy-kit` then installs without any change to the
  allowlist.
  [plugins/dependencies › Depend on a plugin from another marketplace](https://code.claude.com/docs/en/plugins/dependencies#depend-on-a-plugin-from-another-marketplace)

## Testing with a local dependency

- To develop a plugin and the plugin it depends on at the same time, start Claude Code from your shell and load both
  with `--plugin-dir`. The local copy of the dependency satisfies your plugin's dependency entry, so you don't need to
  install the dependency from its marketplace.
  [plugins/dependencies › Test a plugin and its dependency locally](https://code.claude.com/docs/en/plugins/dependencies#test-a-plugin-and-its-dependency-locally)

  ```bash
  claude --plugin-dir ./my-dependency --plugin-dir ./my-plugin
  ```

- A version constraint isn't checked against a local copy, so the local `plugin.json` doesn't need a `version`.
  [plugins/dependencies › Test a plugin and its dependency locally](https://code.claude.com/docs/en/plugins/dependencies#test-a-plugin-and-its-dependency-locally)
- An entry that names a marketplace also matches the local copy.
  [plugins/dependencies › Test a plugin and its dependency locally](https://code.claude.com/docs/en/plugins/dependencies#test-a-plugin-and-its-dependency-locally)
- Until you install the dependency from its marketplace, your plugin stops loading whenever the local copy is disabled
  or absent:
  [plugins/dependencies › Test a plugin and its dependency locally](https://code.claude.com/docs/en/plugins/dependencies#test-a-plugin-and-its-dependency-locally)
  - You disabled the local copy: your plugin is disabled at the next plugin load, with an error that ends
    `is disabled — enable it or remove the dependency`. When the error names the dependency as `<name>@inline`, that
    identifier refers to the `--plugin-dir` copy.
  - You started a session without the dependency's `--plugin-dir` flag: the error reports the dependency as not
    installed. Pass the flag again, or install the dependency from its marketplace.
- When both plugins are in one parent folder, you can pass that folder to `--plugin-dir` once. If the folder isn't
  itself a plugin, Claude Code loads it as a folder of plugins.
  [plugins/dependencies › Test a plugin and its dependency locally](https://code.claude.com/docs/en/plugins/dependencies#test-a-plugin-and-its-dependency-locally)

## Tagging releases that others constrain

- If you maintain a plugin that other plugins depend on with a version constraint, tag its releases so those constraints
  can resolve. A constraint resolves against git tags on the repository that hosts the plugin.
  [plugins/dependencies › Release a plugin that others depend on](https://code.claude.com/docs/en/plugins/dependencies#tag-plugin-releases-for-version-resolution)
- Tag the repository that the plugin's plugin source in `marketplace.json` points at:
  [plugins/dependencies › Release a plugin that others depend on](https://code.claude.com/docs/en/plugins/dependencies#tag-plugin-releases-for-version-resolution)
  - `github`, `url`, or `git-subdir` source: the plugin's own repository, so the plugin's author creates the tags.
  - Relative path such as `./plugins/secrets-vault`: the marketplace repository, so the marketplace maintainer creates
    the tags.
- Tag each release as `<plugin-name>--v<version>`, where `<version>` matches the `version` field in that commit's
  `plugin.json`. The plugin-name prefix lets one marketplace repository host several plugins with independent version
  histories.
  [plugins/dependencies › Create a release tag](https://code.claude.com/docs/en/plugins/dependencies#create-a-release-tag)
- Create the tag with `claude plugin tag --push`, run from the plugin directory, with an `origin` remote configured to
  receive the pushed tag. The command builds the tag name from the plugin's manifest.
  [plugins/dependencies › Create a release tag](https://code.claude.com/docs/en/plugins/dependencies#create-a-release-tag)
- Before creating the tag, `claude plugin tag` runs these checks:
  [plugins/dependencies › Create a release tag](https://code.claude.com/docs/en/plugins/dependencies#create-a-release-tag)
  - Validates the plugin
  - Checks that `plugin.json` and the marketplace entry agree on the version, when the plugin directory is inside a
    marketplace checkout
  - Requires a clean working tree under the plugin directory
  - Refuses if the tag already exists
- A successful run prints `Created tag secrets-vault--v2.1.0`. With `--push`, it also prints `Pushed to origin`. Without
  `--push`, it prints the `git push` command to run yourself.
  [plugins/dependencies › Create a release tag](https://code.claude.com/docs/en/plugins/dependencies#create-a-release-tag)
- Pass `--dry-run` to `claude plugin tag` to see the plan without creating anything.
  [plugins/dependencies › Create a release tag](https://code.claude.com/docs/en/plugins/dependencies#create-a-release-tag)
- You can also run `git tag secrets-vault--v2.1.0` directly, as long as you keep the `version` in `plugin.json` and in
  the marketplace entry in sync yourself.
  [plugins/dependencies › Create a release tag](https://code.claude.com/docs/en/plugins/dependencies#create-a-release-tag)

## Dependencies with a non-git source

- Tag-based resolution applies only to git-backed sources. For a dependency with an `npm`, `archive`, or `command`
  plugin source, your users can get a version outside the constraint. The constraint is still checked when the plugin
  loads, and the dependent plugin is disabled if the installed version doesn't satisfy it.
  [plugins/dependencies › Constrain a dependency that has a non-git source](https://code.claude.com/docs/en/plugins/dependencies#constrain-a-dependency-that-has-a-non-git-source)
- For `npm`, `archive`, and `command` sources, the version checked is the `version` in the dependency's `plugin.json`.
  Set one there before you constrain that dependency, because a `plugin.json` that sets no version satisfies no
  constraint.
  [plugins/dependencies › Constrain a dependency that has a non-git source](https://code.claude.com/docs/en/plugins/dependencies#constrain-a-dependency-that-has-a-non-git-source)
- Claude Code never installs a dependency with a `command` source itself, so users install it first.
  [plugins/dependencies › Constrain a dependency that has a non-git source](https://code.claude.com/docs/en/plugins/dependencies#constrain-a-dependency-that-has-a-non-git-source)
- Claude Code never runs a dependency's `headersHelper`, so users also install a dependency whose marketplace entry sets
  one before they install your plugin.
  [plugins/dependencies › Constrain a dependency that has a non-git source](https://code.claude.com/docs/en/plugins/dependencies#constrain-a-dependency-that-has-a-non-git-source)

## When a dependency installs

- Besides `claude plugin install`, these operations also install a missing declared dependency, and the `command` and
  `headersHelper` limits apply to them too:
  [plugins/dependencies › When a dependency installs automatically](https://code.claude.com/docs/en/plugins/dependencies#when-a-dependency-installs-automatically)
  - `/reload-plugins`
  - Auto-update of the dependent plugin's marketplace
  - Re-running `claude plugin install` on the dependent plugin
  - Updating the dependent plugin with `claude plugin update` or **Update now** in `/plugin`, unless
    [non-essential traffic is turned off](https://code.claude.com/docs/en/plugins/troubleshooting#dependency-errors)
  - `claude plugin marketplace add`

## How a constraint resolves

- To resolve `{ "name": "secrets-vault", "version": "~2.1.0" }` against tags, Claude Code looks up the highest
  `secrets-vault--v` tag that satisfies `~2.1.0` on the repository that hosts `secrets-vault`.
  [plugins/dependencies › How a constraint resolves against tags](https://code.claude.com/docs/en/plugins/dependencies#how-a-constraint-resolves-against-tags)
- If that release doesn't support a user's Claude Code version, the user can get
  [an earlier release](https://code.claude.com/docs/en/plugins/publish#offer-an-earlier-compatible-release) that
  satisfies `~2.1.0`.
  [plugins/dependencies › How a constraint resolves against tags](https://code.claude.com/docs/en/plugins/dependencies#how-a-constraint-resolves-against-tags)
- When no tag satisfies `~2.1.0`, the install either fails or uses the marketplace's current copy:
  [plugins/dependencies › How a constraint resolves against tags](https://code.claude.com/docs/en/plugins/dependencies#how-a-constraint-resolves-against-tags)
  - Plugin with its own repository: the install fails with a message containing
    `Dependency "secrets-vault@your-marketplace" has no git tag satisfying`.
  - Plugin referenced by a relative path: the install uses the marketplace's current copy instead, and the constraint is
    checked when the plugin loads. If that copy is outside the range, the dependent plugin stays disabled and
    `claude plugin list` shows `Requires "secrets-vault@your-marketplace" ~2.1.0, installed 3.0.0`.
- For a plugin the marketplace references by a relative path, a marketplace you added as a local folder path also
  resolves constraints against that folder's git tags, when the folder is a git repository. A local folder that isn't a
  git repository has no tags, so Claude Code installs the dependency from the folder's current contents instead.
  [plugins/dependencies › How a constraint resolves against tags](https://code.claude.com/docs/en/plugins/dependencies#how-a-constraint-resolves-against-tags)
- To confirm which version a constraint resolved to, run `claude plugin list` in your shell. A tag-resolved dependency
  shows its version with a 12-character commit suffix, such as `2.1.0-8713c5b11005`.
  [plugins/dependencies › Confirm the resolved version](https://code.claude.com/docs/en/plugins/dependencies#confirm-the-resolved-version)
- Constraint checks use the tag's version rather than the `version` in `plugin.json`, even if `plugin.json` at that
  commit lags behind.
  [plugins/dependencies › Confirm the resolved version](https://code.claude.com/docs/en/plugins/dependencies#confirm-the-resolved-version)
- If you force-move a tag to a different commit, the next install fetches that commit's content instead of reusing a
  stale cached copy.
  [plugins/dependencies › Confirm the resolved version](https://code.claude.com/docs/en/plugins/dependencies#confirm-the-resolved-version)

## Constraints from several plugins

- When several installed plugins constrain the same dependency and Claude Code installs or updates it from tags, it
  looks up the highest tag that satisfies all of their ranges. Common combinations resolve like this:
  [plugins/dependencies › Combine constraints from several plugins](https://code.claude.com/docs/en/plugins/dependencies#combine-constraints-from-several-plugins)

  | Plugin A requires | Plugin B requires | Result |
  | :- | :- | :- |
  | `^2.0` | `>=2.1` | A `2.x` version at or above `2.1.0` satisfies both plugins. |
  | `~2.1` | `~3.0` | Installing plugin B fails with a `has conflicting version requirements` message. Plugin A and the dependency stay as they were. |
  | `=2.1.0` | none | The dependency stays at `2.1.0`. Auto-update skips newer versions while plugin A is installed. |

- If the installed plugins' ranges don't overlap, auto-update leaves that dependency at its current version, and the
  `/plugin` **Errors** tab shows an entry naming the constraining plugin.
  [plugins/dependencies › Combine constraints from several plugins](https://code.claude.com/docs/en/plugins/dependencies#combine-constraints-from-several-plugins)
- If the ranges overlap but no tag falls in the range, auto-update falls back to the marketplace's current copy. It
  skips the update when that copy's `version` falls outside any installed plugin's range.
  [plugins/dependencies › Combine constraints from several plugins](https://code.claude.com/docs/en/plugins/dependencies#combine-constraints-from-several-plugins)
- When a user uninstalls the last plugin that constrains a dependency, the dependency is no longer constrained to a
  version range and resumes tracking its marketplace entry on the next update.
  [plugins/dependencies › Combine constraints from several plugins](https://code.claude.com/docs/en/plugins/dependencies#combine-constraints-from-several-plugins)

## A plugin loaded from claude.ai

- When a user turns your plugin on for their claude.ai account, Claude Code loads it as `<name>@synced`, with no
  marketplace. For that copy of your plugin, Claude Code counts a dependency entry that names a marketplace as met when
  the user has either of these:
  [plugins/dependencies › Dependencies when your plugin loads from claude.ai](https://code.claude.com/docs/en/plugins/dependencies#dependencies-when-your-plugin-loads-from-claude-ai)
  - The dependency from its marketplace: installed from the marketplace your entry names, and enabled. Claude Code
    checks a `version` range in your entry against the installed copy's version.
  - A claude.ai plugin of the same name: enabled from their claude.ai account. Claude Code checks a `version` range in
    your entry against that plugin's `version`, and a plugin that states no `version` passes the check.
- A claude.ai plugin meets the entry only when your plugin also loads from claude.ai.
  [plugins/dependencies › Dependencies when your plugin loads from claude.ai](https://code.claude.com/docs/en/plugins/dependencies#dependencies-when-your-plugin-loads-from-claude-ai)
- If you tell users to turn your plugin on from claude.ai, tell them to turn the dependency on there too, or to install
  it from its marketplace.
  [plugins/dependencies › Dependencies when your plugin loads from claude.ai](https://code.claude.com/docs/en/plugins/dependencies#dependencies-when-your-plugin-loads-from-claude-ai)

## Removing unneeded dependencies

- `claude plugin prune [options]` removes auto-installed dependencies that no installed plugin needs anymore. The
  command never removes a plugin you installed yourself. `autoremove` is an alias for `prune`.
  [plugins/cli-reference › plugin prune](https://code.claude.com/docs/en/plugins/cli-reference#plugin-prune)

  | Flag | Description |
  | :- | :- |
  | `-s, --scope <scope>` | Prune at scope: `user`, `project`, or `local`. Defaults to `user` |
  | `--dry-run` | List what would be removed without removing it |
  | `-y, --yes` | Skip the confirmation prompt. Required when stdin or stdout isn't a TTY |

- With `--dry-run`, Claude Code lists the orphaned dependencies and ends with `(dry run — nothing removed)`. With none
  to remove, it prints a line that starts `Nothing to prune`.
  [plugins/cli-reference › plugin prune](https://code.claude.com/docs/en/plugins/cli-reference#plugin-prune)
- Without `--dry-run`, the command removes the orphaned dependencies only after you confirm at the prompt or pass `-y`.
  The exit code is `0` whatever you answer at the prompt.
  [plugins/cli-reference › plugin prune](https://code.claude.com/docs/en/plugins/cli-reference#plugin-prune)
- What `prune` does depends on whether a terminal is attached and whether you pass `-y`:
  [plugins/cli-reference › plugin prune](https://code.claude.com/docs/en/plugins/cli-reference#plugin-prune)

  | Terminal and flags | What happens |
  | :- | :- |
  | Interactive terminal, no `-y` | Lists the orphaned dependencies and asks `Remove? [y/N]` |
  | Any terminal, `-y` | Removes them and prints `Removed N auto-installed plugins: <names>` |
  | Non-TTY stdin or stdout, no `-y` | Prints the list and ``Not a TTY — run `claude plugin prune -y` to remove.``, removing nothing |

## Not stated by the documentation

- Whether Claude Code also installs the dependencies that a dependency itself declares. The documentation states only
  that it installs a plugin's declared dependencies.
  [plugins/dependencies › When a dependency installs automatically](https://code.claude.com/docs/en/plugins/dependencies#when-a-dependency-installs-automatically)
