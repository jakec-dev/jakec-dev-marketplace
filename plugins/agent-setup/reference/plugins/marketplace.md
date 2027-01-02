# Writing marketplace.json

What `marketplace.json` may contain and what `claude plugin validate` reports about it: the file's place, top-level
fields, reserved names, plugin entries, strict mode, and the messages.

## Contents

- The marketplace file
- Top-level fields
- Reserved marketplace names
- Plugin entries
- Entry name and manifest name
- How an entry combines with plugin.json
- Strict mode
- Relative paths and submodules
- Validating
- Validation messages
- Problems validation does not report
- Testing locally and hosting
- Not stated by the documentation

## The marketplace file

- A plugin marketplace is a directory or repository with a `.claude-plugin/marketplace.json` file that lists your
  plugins and where to fetch each one. The repository can be private, and it can list as many plugins as you like.
  [plugins/create-marketplace › Create a marketplace](https://code.claude.com/docs/en/plugins/create-marketplace)
- Save the marketplace file at `.claude-plugin/marketplace.json` in your marketplace's directory. The directory that
  contains `.claude-plugin/` is called the marketplace root, and every relative plugin source resolves from it, not
  from `.claude-plugin/`.
  [plugins/marketplace-reference › Marketplace file](https://code.claude.com/docs/en/plugins/marketplace-reference#marketplace-file)
- The file requires a `name`, an `owner`, and a `plugins` array. Each object in `plugins` is a plugin entry and needs a
  `name` and a `source`. The documentation's example, at `my-marketplace/.claude-plugin/marketplace.json` with the
  plugin's files in `my-marketplace/plugins/my-first-plugin`:
  [plugins/create-marketplace › Create a marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#create-a-marketplace)

  ```json
  {
    "name": "my-marketplace",
    "description": "Plugins for my team",
    "owner": {
      "name": "Your Name"
    },
    "plugins": [
      {
        "name": "my-first-plugin",
        "source": "./plugins/my-first-plugin",
        "description": "A greeting plugin to learn the basics"
      }
    ]
  }
  ```

- Each user registers one marketplace per `name`, so a user can't have two marketplaces with the same name registered
  at once.
  [plugins/marketplace-reference › Marketplace file](https://code.claude.com/docs/en/plugins/marketplace-reference#marketplace-file)
- Claude Code ignores an unknown top-level key or plugin-entry key rather than rejecting it, so a typo loads silently.
  `claude plugin validate` reports each unknown key as a warning.
  [plugins/marketplace-reference › Marketplace file](https://code.claude.com/docs/en/plugins/marketplace-reference#marketplace-file)
- Each entry's plugin source says where Claude Code fetches that plugin from. A marketplace source is a separate object
  that says where Claude Code fetches the marketplace file itself. You write one in settings, or Claude Code builds one
  when you run `claude plugin marketplace add`.
  [plugins/marketplace-reference › Marketplace reference](https://code.claude.com/docs/en/plugins/marketplace-reference)

## Top-level fields

- The table lists every key Claude Code reads from `marketplace.json`. `name`, `owner`, and `plugins` are required.
  [plugins/marketplace-reference › Top-level fields](https://code.claude.com/docs/en/plugins/marketplace-reference#top-level-fields)

| Field | Type | Description |
| :- | :- | :- |
| `name` | string | Marketplace identifier: letters, digits, `.`, `_`, and `-`, starting with a letter or digit, and no `..`. `claude plugin validate` fails any other name, because Claude Code [can't install plugins from a marketplace that uses one](https://code.claude.com/docs/en/plugins/troubleshooting#cannot-install-plugins-from-a-marketplace-with-this-name). Users type the name after `@` in a [plugin id](https://code.claude.com/docs/en/plugins/loading#find-where-a-plugin-came-from) such as `my-plugin@my-marketplace` when they install a plugin. See [Reserved names](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names) |
| `owner` | object | Maintainer information. `name` is required; `email` and `url` are optional |
| `plugins` | array | [Plugin entries](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-entries). Each entry is validated on its own, so one invalid entry doesn't fail the marketplace |
| `$schema` | string | JSON Schema URL for editor autocomplete. Ignored at load time |
| `description` | string | Marketplace description shown to users. `claude plugin validate` warns when it's missing |
| `version` | string | Marketplace manifest version |
| `metadata.description`, `metadata.version` | string | Alternate location for `description` and `version` |
| `metadata.pluginRoot` | string | Directory that bare plugin source names resolve under. See [Relative path plugin source](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source) |
| `forceRemoveDeletedPlugins` | boolean | When `true`, a plugin you remove from `plugins` is uninstalled on users' machines, with exceptions. See [Host and maintain a marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#rename-or-remove-a-plugin) |
| `allowCrossMarketplaceDependenciesOn` | array of strings | Marketplace names whose plugins may be installed as dependencies. See [Depend on a plugin from another marketplace](https://code.claude.com/docs/en/plugins/dependencies#depend-on-a-plugin-from-another-marketplace) |
| `renames` | object | Map from a former plugin `name` to its current name, or to `null` for a plugin you removed. See [Host and maintain a marketplace](https://code.claude.com/docs/en/plugins/host-marketplace#migrate-users-with-a-renames-map) |

## Reserved marketplace names

- You can't give your marketplace any of the following names:
  [plugins/marketplace-reference › Reserved names](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names)
  - **Official marketplace names**: `claude-code-marketplace`, `claude-code-plugins`, `claude-plugins-official`,
    `anthropic-marketplace`, `anthropic-plugins`, `agent-skills`, `anthropic-agent-skills`, `life-sciences`,
    `knowledge-work-plugins`, `claude-for-legal`, `claude-for-financial-services`, `financial-services-plugins`,
    `first-party-plugins`, and `claude-tag-plugins`. Reserved unless the marketplace comes from a `github` or `git`
    marketplace source under `github.com/anthropics/`.
  - **Community marketplace names**: `claude-community`, `claude-plugins-community`, and `healthcare`. Reserved under
    the same rule as the official names.
  - **Plugin directory names**: `anthropic-plugin-directory` and `claude-plugin-directory`. Reserved under the same
    rule as the official names.
  - **Names that impersonate an official marketplace**: names such as `official-claude-plugins` or
    `claude-plugins-v2`, and any name containing a non-ASCII character. The error is
    `Marketplace name impersonates an official Anthropic/Claude marketplace`. A control or bidirectional-formatting
    character in a name also reports
    `Marketplace name cannot contain control or bidirectional-formatting characters`. A marketplace already
    registered under such a name stops loading, along with its plugins.
  - **Another spelling of a reserved name**: a name that differs from a reserved name only by a trailing dot, or by a
    symbol other than an underscore in place of a hyphen, so `claude.code.plugins` counts as `claude-code-plugins`.
    Adding the marketplace fails with
    [`is another spelling of "<reserved>", a reserved marketplace name`](https://code.claude.com/docs/en/errors#marketplace-name-is-another-spelling-of-a-reserved-name),
    and a marketplace already registered under one stops loading.
  - **Names Claude Code uses for plugins that don't come from a marketplace**: `inline` for plugins loaded with
    `--plugin-dir`, `builtin` for built-in plugins, `skills-dir` for plugins auto-loaded from `.claude/skills/`, and
    `synced` for plugins synced from your claude.ai account. `claude-plugin-test` is also reserved.
  - **Member names that every JavaScript object has**: `constructor`, `hasOwnProperty`, `isPrototypeOf`,
    `propertyIsEnumerable`, `toLocaleString`, `toString`, and `valueOf`. `claude plugin marketplace add` refuses a
    marketplace that uses one with
    [`Claude Code reserves this name and cannot register a marketplace under it`](https://code.claude.com/docs/en/plugins/troubleshooting#claude-code-reserves-this-name).
  - **Names starting with `claudeai-`**: reserved for marketplaces hosted on claude.ai.
    `claude plugin marketplace add` refuses any other marketplace that uses one, with this message:
    `Cannot add marketplace "<name>": names starting with "claudeai-" are reserved for marketplaces hosted on claude.ai`
  - **The download folder of a registered GitHub marketplace, `<owner>-<repo>`**: Claude Code downloads a marketplace
    added from a `github` source such as `acme/x-tools` through a folder named `acme-x-tools`, whatever that
    marketplace's own `name` is. While that marketplace is registered under a name other than `acme-x-tools`,
    `claude plugin marketplace add` refuses a different marketplace named `acme-x-tools` after downloading it, and
    reports `Can't use the marketplace name "acme-x-tools"`.
- The exact official marketplace names, such as `claude-plugins-official`, pass validation. When you add a marketplace
  with one of those names, Claude Code refuses it with a message that starts
  `The name '<name>' is reserved for official Anthropic marketplaces`.
  [plugins/create-marketplace › Problems that surface when you add or install](https://code.claude.com/docs/en/plugins/create-marketplace#problems-that-surface-when-you-add-or-install)
- When a registered marketplace stops loading because its name imitates an official one, `claude plugin list` and
  `/plugin` report `Claude Code refuses the marketplace name "<name>"`. The message tells you to remove the
  marketplace. Removing it also uninstalls its plugins and deletes their data, options, and secrets
  [where it can](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-remove).
  [plugins/marketplace-reference › Reserved names](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names)
- If a settings file declares the marketplace inline, the message tells you to rename its entry before you remove the
  old name, and lists the steps. See
  [Claude Code refuses the marketplace name](https://code.claude.com/docs/en/errors#claude-code-refuses-the-marketplace-name).
  [plugins/marketplace-reference › Reserved names](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names)

## Plugin entries

- Each object in the top-level `plugins` array of `marketplace.json` names a plugin and says where to fetch it. `name`
  and `source` are required.
  [plugins/marketplace-reference › Plugin entries](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-entries)
- Apart from the
  [directory listing fields](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields), an
  entry also accepts every `plugin.json` field, such as `description`, `version`, `author`, `commands`, and `hooks`.
  [plugins/marketplace-reference › Plugin entries](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-entries)
- The table lists the entry's own fields and the manifest fields whose meaning changes in an entry.
  [plugins/marketplace-reference › Plugin entries](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-entries)

| Field | Type | Description |
| :- | :- | :- |
| `name` | string | Plugin identifier: letters, digits, `.`, `_`, and `-`, starting with a letter or digit. `claude plugin validate` fails other names, which Claude Code can't install. Users type it before `@` when they install, even when the plugin's own `plugin.json` sets a different `name` |
| `source` | string or object | Where to fetch the plugin. See [Plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources) |
| `description` | string | Shown in [`/plugin`](https://code.claude.com/docs/en/plugins/install) listings and details |
| `version` | string | Version string for the plugin. When `plugin.json` also sets `version`, `plugin.json` takes precedence and `claude plugin validate` warns. See [Plugin loading reference](https://code.claude.com/docs/en/plugins/loading) |
| `category` | string | Free-form category for organizing the catalog |
| `tags` | array of strings | Free-form tags for search |
| `strict` | boolean | Default `true`. Whether `plugin.json` is the definitive source for the plugin's components. See [Strict mode](https://code.claude.com/docs/en/plugins/marketplace-reference#strict-mode) |
| `relevance` | object | Signals that tell Claude Code when to suggest the plugin. See [Recommend plugins for your org](https://code.claude.com/docs/en/plugins/relevance) |
| `dependencies` | array | Plugins that must be enabled for this one to work. Each item is `"name"`, `"name@marketplace"`, or an object. See [Plugin dependencies](https://code.claude.com/docs/en/plugins/dependencies) |
| `engines` | object | The Claude Code versions that the plugin works on, as a [semver range](https://github.com/npm/node-semver) under the `claude-code` key, such as `"engines": { "claude-code": ">=2.1.400" }` |
| `defaultEnabled` | boolean | Default `true`. Whether the plugin starts enabled when the user hasn't set it in [`enabledPlugins`](https://code.claude.com/docs/en/settings-reference#enabledplugins). The entry value takes precedence over `plugin.json` |
| `displayName` | string | Human-readable name shown in the UI. When neither the entry nor the plugin's `plugin.json` sets one, users see the plugin's `name` |
| `metadata` | object | Free-form object for your own fields. Claude Code doesn't read it |
| `headers` | object | HTTP headers Claude Code sends when it downloads this entry's [archive](https://code.claude.com/docs/en/plugins/marketplace-reference#archive-plugin-source). A header set here replaces a header of the same name from the marketplace source's [`headers`](https://code.claude.com/docs/en/plugins/marketplace-reference#fields-by-type) |
| `headersHelper` | string | Command that prints this entry's archive-download headers as one JSON object, for a credential that expires. The entry must also set [`"strict": false`](https://code.claude.com/docs/en/plugins/marketplace-reference#strict-mode). See [Authenticate archive downloads](https://code.claude.com/docs/en/plugins/host-marketplace#authenticate-archive-downloads) |

- For the `source` field, write a relative path string for a plugin inside the marketplace directory, or a source
  object for a plugin outside it.
  [plugins/create-marketplace › Add plugin entries](https://code.claude.com/docs/en/plugins/create-marketplace#add-plugin-entries)
- The entry's `description` is the line that your users see next to the plugin when they browse your marketplace in
  `/plugin`.
  [plugins/create-marketplace › Add plugin entries](https://code.claude.com/docs/en/plugins/create-marketplace#add-plugin-entries)
- Most failed installs from a new marketplace come from a relative path written from the wrong directory, or from an
  entry name that differs from the `name` in the plugin's `plugin.json`.
  [plugins/create-marketplace › Rules for plugin entries](https://code.claude.com/docs/en/plugins/create-marketplace#rules-for-plugin-entries)

## Entry name and manifest name

- A marketplace plugin has an entry `name` in `marketplace.json` and a `name` in its own `plugin.json`, called the
  manifest name. Keep the two names the same.
  [plugins/create-marketplace › Keep the entry name and the manifest name the same](https://code.claude.com/docs/en/plugins/create-marketplace#keep-the-entry-name-and-the-manifest-name-the-same)
  - **Entry name**: the install id, `<entry-name>@<marketplace>`. It's what your users type to install, what
    `claude plugin list` shows, and the key that Claude Code writes under
    [`enabledPlugins`](https://code.claude.com/docs/en/settings-reference#enabledplugins) in their settings file.
  - **Manifest name**: the prefix on the plugin's skills, and the name `claude plugin details` takes.
- When the two names differ and someone installs by the manifest name, Claude Code reports
  `Plugin "<manifest-name>" not found in marketplace "<marketplace>"`.
  [plugins/create-marketplace › Keep the entry name and the manifest name the same](https://code.claude.com/docs/en/plugins/create-marketplace#keep-the-entry-name-and-the-manifest-name-the-same)
- The install id is the entry's `name`, an `@`, and the marketplace `name`, as in
  `claude plugin install my-first-plugin@my-marketplace`.
  [plugins/create-marketplace › Create a marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#create-a-marketplace)

## How an entry combines with plugin.json

- The entry's fields apply differently to a fetched plugin that has its own `.claude-plugin/plugin.json` and to one
  that doesn't.
  [plugins/marketplace-reference › How an entry combines with plugin.json](https://code.claude.com/docs/en/plugins/marketplace-reference#entry-and-plugin-json)
  - **No `plugin.json`**: the entry is the manifest regardless of `strict`. Entry fields such as `lspServers` and
    `userConfig` apply, as `mcpServers` does.
  - **`plugin.json` present**: `plugin.json` is the manifest. Strict mode decides whether the entry's six component
    fields, `commands`, `agents`, `skills`, `hooks`, `outputStyles`, and `themes`, are combined with it or rejected as
    a conflict. Entry `lspServers` and `userConfig` don't apply, and neither does `mcpServers`. Declare them in
    `plugin.json`.
- Both the entry and the plugin's own `plugin.json` can set the display fields `displayName`, `description`, `author`,
  `homepage`, `repository`, `license`, and `keywords`. Users see these values in plugin listings and details, before
  and after install:
  [plugins/marketplace-reference › Display fields](https://code.claude.com/docs/en/plugins/marketplace-reference#display-fields)
  - For a field you set on the entry, users see the entry's value, even when `plugin.json` sets a different one.
  - For a field the entry leaves unset, users see the `plugin.json` value.
- Before install, Claude Code can read `plugin.json` only for entries with a relative-path source, whose plugin files
  are inside the marketplace itself. For an entry with any other source type, users see only the entry's own fields
  until they install the plugin.
  [plugins/marketplace-reference › Display fields](https://code.claude.com/docs/en/plugins/marketplace-reference#display-fields)

## Strict mode

- `strict` decides what happens when the fetched plugin has its own `plugin.json` and the entry also declares any of
  the component fields: `commands`, `agents`, `skills`, `hooks`, `outputStyles`, or `themes`. The table shows each
  combination of `strict`, `plugin.json`, and the entry's component fields.
  [plugins/marketplace-reference › Strict mode](https://code.claude.com/docs/en/plugins/marketplace-reference#strict-mode)

| `strict` | `plugin.json` | Entry component fields | Result |
| :- | :- | :- | :- |
| any | absent | any | The entry is the manifest |
| `true`, the default | present | any | `plugin.json` is the authority. Claude Code appends the entry's component fields to it, except `hooks`, whose matchers [replace the manifest's per event](https://code.claude.com/docs/en/plugins/manifest-reference#how-entry-fields-combine-with-plugin-json) |
| `false` | present | none | `plugin.json` is the manifest, as with `true` |
| `false` | present | one or more | Conflict. The plugin fails to load with `Plugin <name> has conflicting manifests: both plugin.json and marketplace entry specify components` |

## Relative paths and submodules

- The marketplace root is the directory that contains `.claude-plugin/`. A relative `source` path doesn't start inside
  `.claude-plugin/`, so don't use `..` to leave it. With the root `my-marketplace/`, the entry's `source` is
  `"./plugins/my-first-plugin"`.
  [plugins/create-marketplace › Write relative paths from the marketplace root](https://code.claude.com/docs/en/plugins/create-marketplace#write-relative-paths-from-the-marketplace-root)
- A path with `..` and a path to a missing directory fail at different commands:
  [plugins/create-marketplace › Write relative paths from the marketplace root](https://code.claude.com/docs/en/plugins/create-marketplace#write-relative-paths-from-the-marketplace-root)
  - **A path with `..`**: `claude plugin validate` reports the entry as invalid. The message begins
    `Path contains "..": ./../plugins/my-first-plugin`.
  - **A path to a directory that doesn't exist**: `claude plugin validate` passes. `claude plugin install` fails with
    `Source path does not exist: <path>`, and `<path>` is the absolute location Claude Code checked.
- Claude Code fetches only the git submodules that hold plugin files when it clones a marketplace. You decide which
  submodules it fetches by where you put each plugin:
  [plugins/create-marketplace › Keep unused submodules out of the clone](https://code.claude.com/docs/en/plugins/create-marketplace#keep-unused-submodules-out-of-the-clone)
  - **A plugin in a subdirectory**: Claude Code fetches the submodules inside the plugin's directory and a submodule
    that contains it. Put a submodule your plugin needs inside the plugin's directory, and keep one it doesn't need
    outside.
  - **A plugin at the marketplace root**: Claude Code fetches every submodule in the repository as soon as one of the
    plugin's files refers to a path inside any of them. If your repository has a large submodule that only your build
    uses, move the plugin into a subdirectory.

## Validating

- Run `claude plugin validate` on the marketplace directory to check the JSON syntax, the required fields, and each
  plugin entry in its `.claude-plugin/marketplace.json`, as in `claude plugin validate ./my-marketplace`. For the
  documentation's example file, the last line of the output reads `✔ Validation passed`.
  [plugins/create-marketplace › Create a marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#create-a-marketplace)
- `claude plugin validate <path>` takes the marketplace root or the marketplace file itself. To have that file
  [validated as a marketplace](https://code.claude.com/docs/en/plugins/cli-reference#validate-a-manifest-file) rather
  than a plugin manifest, name it `marketplace.json`.
  [plugins/marketplace-reference › Validation messages](https://code.claude.com/docs/en/plugins/marketplace-reference#validation-messages)
- As you add plugins, run `claude plugin validate ./my-marketplace` after every edit, and install from the marketplace
  on your own machine before you share it. Validation and installation catch different problems.
  [plugins/create-marketplace › Validate and test](https://code.claude.com/docs/en/plugins/create-marketplace#validate-and-test)
- Before you list a plugin, run `claude plugin validate` on the plugin's own directory, so that any later error is
  about the marketplace and not the plugin.
  [plugins/create-marketplace › Create a marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#create-a-marketplace)
- `claude plugin validate` reads only files inside the marketplace directory. It reports:
  [plugins/create-marketplace › Problems that validation reports](https://code.claude.com/docs/en/plugins/create-marketplace#problems-that-validation-reports)
  - JSON syntax errors, as `json: Invalid JSON syntax: <reason>`
  - Missing required fields, such as `owner: Invalid input`
  - A marketplace or plugin name that breaks the naming rules
  - A relative `source` that contains `..`
  - Unknown fields at the top level or in a plugin entry, as warnings
  - Problems in the `plugin.json` of each relative-path plugin, as `plugins[N] plugin.json → <field>: <message>`

## Validation messages

- A message names a plugin entry by its index, written as `plugins.1.source` or `plugins[1].source`. A message
  prefixed with an entry index and `plugin.json →`, such as `plugins[2] plugin.json →`, is about that plugin's
  files.
  [plugins/marketplace-reference › Validation messages](https://code.claude.com/docs/en/plugins/marketplace-reference#validation-messages)
- Warnings that mention Claude Desktop flag names that Claude Desktop rejects.
  [plugins/marketplace-reference › Validation messages](https://code.claude.com/docs/en/plugins/marketplace-reference#validation-messages)
- The table maps marketplace-level messages to the field each is about.
  [plugins/marketplace-reference › Validation messages](https://code.claude.com/docs/en/plugins/marketplace-reference#validation-messages)

| Message | Level | Field |
| :- | :- | :- |
| `Marketplace must have a name` | Error | `name` is empty |
| `Marketplace name cannot contain spaces. Use kebab-case (e.g., "my-marketplace")` | Error | `name` |
| `Marketplace name cannot contain path separators (/ or \), ".." sequences, or be "."` | Error | `name` |
| `Marketplace name impersonates an official Anthropic/Claude marketplace` | Error | `name`. See [Reserved names](https://code.claude.com/docs/en/plugins/marketplace-reference#reserved-names) |
| `Marketplace name cannot contain control or bidirectional-formatting characters` | Error | `name` contains a control character, such as an escape or a newline, or a Unicode bidirectional-formatting character |
| `Marketplace name "inline" is reserved for --plugin-dir session plugins`, and the `builtin`, `skills-dir`, `synced`, and `claude-plugin-test` variants | Error | `name` |
| `Author name cannot be empty` | Error | `owner.name` |
| `Plugin name cannot contain spaces. Use kebab-case (e.g., "my-plugin")` | Error | `plugins[i].name` |
| `Plugin name cannot contain control or bidirectional-formatting characters` | Error | `plugins[i].name` |
| `Plugin name "x" is reserved: it passes as one of Anthropic's own` | Error | `plugins[i].name`. See the manifest's [`name`](https://code.claude.com/docs/en/plugins/manifest-reference#name) for the reserved names |
| `Plugin name "x" reads as one of Anthropic's own` | Warning | `plugins[i].name` |
| `Claude Code cannot install plugins from marketplace "x". Each part of a plugin id (plugin@marketplace) may use only the letters a-z and A-Z, digits, ".", "_" and "-", and must start with a letter or digit. Change the marketplace's "name".` | Error | `name` |
| `Claude Code cannot install plugin "x". Each part of a plugin id (plugin@marketplace) may use only the letters a-z and A-Z, digits, ".", "_" and "-", and must start with a letter or digit. Change this entry's "name".` | Error | `plugins[i].name` |
| `Duplicate plugin name "x" found in marketplace` | Error | Two entries share a `name` |
| `Must be a version range such as ">=2.1.0"; got "<value>". It will be ignored at load time.` | Error | `plugins[i].engines.claude-code` |
| `plugins.i.source: Invalid input` | Error | The entry's `source` matches no type. See [Invalid input on a source](https://code.claude.com/docs/en/plugins/marketplace-reference#invalid-input-on-a-source) |
| `plugins.i.source: Invalid string: must start with "./"` | Error | A relative-path `source` without the leading `./` |
| `plugins[i].source: Path contains "..": <path>` | Error | A relative `source` that escapes the marketplace root |
| `source.source: 'unsupported' is a parse-time placeholder and cannot be authored` | Error | `plugins[i].source` |
| `Plugin "x" sets headersHelper but is not "strict": false` | Error | `plugins[i].headersHelper`, on an `archive` entry |
| `chain does not resolve (<reason>) — target must be a name in plugins[], a key in renames, or null` | Error | `renames.<old>` |
| `target "x" is not a valid plugin name (PluginIdSchema)` | Error | `renames.<old>` |
| `<path> is a link. Claude Code may unpack the plugin's MCP bundles through it and write outside the plugin. Delete it.` | Error | `plugins[i].source`, when the plugin ships a link at or inside a `.mcpb-cache` folder |
| `Unknown field 'x'. Claude Code ignores it at load time.` | Warning | The named key at the top level, under `metadata`, in an entry, or under an entry's `relevance` |
| `'engines' must be an object such as { "claude-code": ">=2.1.0" }; got <type>. It will be ignored at load time.` | Warning | `plugins[i].engines` |
| `The file-path and array forms are not yet supported in a marketplace entry` | Warning, or Error when the message says the plugin won't load | `plugins[i].hooks`. See [Hooks in an entry](https://code.claude.com/docs/en/plugins/marketplace-reference#hooks-in-an-entry) |
| `Marketplace has no plugins defined` | Warning | `plugins` is empty |
| `Plugin "x" sets headers/headersHelper, which only apply to "archive" sources; they have no effect on this entry.` | Warning | `plugins[i].headers` or `plugins[i].headersHelper`, on an entry whose `source` isn't `archive` |
| `Plugin "x" fetches its archive with a headersHelper but sets no sha256 pin` | Warning | `plugins[i].source.sha256` |
| `Header "x" is a request-routing/identity header that catalog entries may not set; Claude Code drops it at download time.` | Warning | `plugins[i].headers.<name>` |
| `Local source "x" is or traverses a symlink, so <path> was not read` | Warning | `plugins[i].source` |
| `No marketplace description provided. Adding a description helps users understand what this marketplace offers` | Warning | `description` |
| `Entry declares version "x" but <path>/plugin.json says "y". At install time, plugin.json wins` | Warning | `plugins[i].version`, on a relative-path entry |
| `'relevance' must be an object containing topic and signals; got <type>. It will be ignored at load time.` | Warning | `plugins[i].relevance` |
| `'metadata' must be a free-form object; got <type>. It will be ignored at load time.` | Warning | `plugins[i].metadata` |
| `'experimental' must be an object containing component declarations; got <type>. It will be ignored at load time.` | Warning | `plugins[i].experimental` |
| `Marketplace name "x" is reserved in Claude Desktop` | Warning | `name` is `org`, `org-provisioned`, or `unknown`. Claude Desktop rejects the marketplace |
| `Marketplace name "x" is not accepted by Claude Desktop (letters, digits, ".", "_", "-"; must start alphanumeric; max 128 chars)` | Warning | `name`. Claude Desktop rejects the marketplace |
| `Plugin name "x" is not accepted by Claude Desktop (letters, digits, ".", "_", "-"; must start alphanumeric; max 128 chars)` | Warning | `plugins[i].name`. Claude Desktop drops the entry |

- `Invalid input` on a `source` means the object matched no source type. Check for these causes:
  [plugins/marketplace-reference › Invalid input on a source](https://code.claude.com/docs/en/plugins/marketplace-reference#invalid-input-on-a-source)
  - An `npm` `package` containing `..`
  - A `source` type that isn't one of the
    [plugin sources](https://code.claude.com/docs/en/plugins/marketplace-reference#plugin-sources)
  - A known type with a required field missing or of the wrong type, such as `github` without `repo`
- A relative path that doesn't start with `./`, other than `"."` or a
  [bare name under `metadata.pluginRoot`](https://code.claude.com/docs/en/plugins/marketplace-reference#relative-path-plugin-source),
  fails with `Invalid string: must start with "./"`.
  [plugins/marketplace-reference › Invalid input on a source](https://code.claude.com/docs/en/plugins/marketplace-reference#invalid-input-on-a-source)

## Problems validation does not report

- Problems that `claude plugin validate` doesn't report appear when you add the marketplace or install from it. When
  you install a plugin:
  [plugins/create-marketplace › Problems that surface when you add or install](https://code.claude.com/docs/en/plugins/create-marketplace#problems-that-surface-when-you-add-or-install)
  - Claude Code first fetches a `github`, `git-subdir`, or other remote source when you install the plugin, so a wrong
    `repo` or `path` appears then.
  - A relative `source` whose directory doesn't exist also fails at install, with
    `Source path does not exist: <path>`.
- After `claude plugin validate` passes, you can still see errors when you install or load a plugin, such as a failure
  to fetch its `source`. `claude plugin list` shows a plugin that failed to load with its error.
  [plugins/marketplace-reference › Failures that validation doesn't catch](https://code.claude.com/docs/en/plugins/marketplace-reference#failures-that-validation-doesn’t-catch)

## Testing locally and hosting

- `claude plugin marketplace add ./my-marketplace` registers a local directory as a marketplace. In a terminal, the
  command prints `✔ Added marketplace: my-marketplace (declared in user settings)`, which means the marketplace is
  recorded in your user settings file.
  [plugins/create-marketplace › Create a marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#create-a-marketplace)
- With a marketplace added from a local directory and a relative-path `source`, Claude Code reads the plugin's files
  directly from the marketplace's directory. Your edits take effect at the next session start or when you run
  `/reload-plugins` in a session, with no change to the plugin's `version`.
  [plugins/create-marketplace › Test an edit to a plugin](https://code.claude.com/docs/en/plugins/create-marketplace#test-an-edit-to-a-plugin)
- If you host your marketplace in a git repository or at a URL, users who install from it get a copy in the plugin
  cache.
  [plugins/create-marketplace › Test an edit to a plugin](https://code.claude.com/docs/en/plugins/create-marketplace#test-an-edit-to-a-plugin)
- To remove everything and start over, run `claude plugin marketplace remove my-marketplace` in your shell. The
  command removes the marketplace and uninstalls its plugins.
  [plugins/create-marketplace › Remove the marketplace to start over](https://code.claude.com/docs/en/plugins/create-marketplace#remove-the-marketplace-to-start-over)
- Once you can install a plugin from the marketplace on your own machine, push the marketplace directory to a git
  host. Before you push, give the marketplace a top-level `name` that other authors are unlikely to pick, because a
  user can't have two marketplaces with the same name.
  [plugins/create-marketplace › Host your marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#host-your-marketplace)
- Your teammates then run `claude plugin marketplace add <owner>/<repo>` in their shell for a GitHub repository, or
  the same command with the repository URL, and install a plugin by name.
  [plugins/create-marketplace › Host your marketplace](https://code.claude.com/docs/en/plugins/create-marketplace#host-your-marketplace)

## Not stated by the documentation

- The table gives `metadata.description` and `metadata.version` as an alternate location for `description` and
  `version`. The documentation does not say which value Claude Code uses when a file sets both locations.
  [plugins/marketplace-reference › Top-level fields](https://code.claude.com/docs/en/plugins/marketplace-reference#top-level-fields)
- The top-level `version` is described only as "Marketplace manifest version". The documentation does not say whether
  Claude Code acts on it.
  [plugins/marketplace-reference › Top-level fields](https://code.claude.com/docs/en/plugins/marketplace-reference#top-level-fields)
