# Writing the plugin manifest

Writing `plugin.json`: every field, component paths, `userConfig`, the path variables and where each resolves, and how
the manifest combines with a marketplace entry.

## Contents

- The manifest file
- Unrecognised fields and validation
- Fields
- Metadata fields
- Component path forms
- `commands`
- `lspServers`
- `experimental.monitors`
- Path rules
- How a key combines with its default location
- User configuration
- Referencing a saved value
- Path variables
- Standard layout
- Marketplace entries and the manifest
- Not stated by the documentation

## The manifest file

- A plugin manifest is the `plugin.json` file in a plugin's `.claude-plugin/` directory. It carries the plugin's
  metadata and the `userConfig` values that Claude Code prompts the user for. It also declares any component that you
  define inline or keep outside its default location.
  [plugins/manifest-reference › Plugin manifest reference](https://code.claude.com/docs/en/plugins/manifest-reference)
- The manifest is optional. Without it, Claude Code loads the components it finds in the standard layout. The plugin
  name then comes from the marketplace entry, or from the directory name when you load the plugin with `--plugin-dir`.
  [plugins/manifest-reference › Manifest file](https://code.claude.com/docs/en/plugins/manifest-reference#manifest-file)
- Write a manifest when you want metadata, a component outside its default directory, `userConfig`, or an inline
  component definition.
  [plugins/manifest-reference › Manifest file](https://code.claude.com/docs/en/plugins/manifest-reference#manifest-file)
- Save the manifest at `.claude-plugin/plugin.json` under the plugin root. Put every other plugin file at the plugin
  root, not inside `.claude-plugin/`. That includes `skills/`, `commands/`, and `hooks/`.
  [plugins/manifest-reference › Manifest file](https://code.claude.com/docs/en/plugins/manifest-reference#manifest-file)
- This example sets most of the keys in the Fields table. It passes validation in a plugin directory that contains
  each referenced path.
  [plugins/manifest-reference › Manifest file](https://code.claude.com/docs/en/plugins/manifest-reference#manifest-file)

  ```json
  {
    "name": "deploy-tools",
    "displayName": "Deploy Tools",
    "version": "1.2.0",
    "description": "Deployment commands, a review agent, and a status monitor",
    "author": {
      "name": "Example Team",
      "email": "dev@example.com",
      "url": "https://example.com"
    },
    "homepage": "https://example.com/docs/deploy-tools",
    "repository": "https://github.com/example/deploy-tools",
    "license": "MIT",
    "keywords": ["deployment", "ci"],
    "defaultEnabled": true,
    "dependencies": ["secrets-vault"],
    "metadata": { "catalogId": "cat-123" },
    "skills": ["./extra-skills/"],
    "commands": {
      "status": {
        "source": "./commands/status.md",
        "description": "Show the current deployment status"
      },
      "about": {
        "content": "Explain what the deploy-tools plugin provides.",
        "description": "Describe this plugin"
      }
    },
    "agents": ["./agents/reviewer.md"],
    "hooks": "./config/extra-hooks.json",
    "mcpServers": {
      "deploy-api": {
        "command": "node",
        "args": ["${CLAUDE_PLUGIN_ROOT}/server.js"]
      }
    },
    "lspServers": "./.lsp.json",
    "outputStyles": "./styles/",
    "experimental": {
      "themes": "./themes/",
      "monitors": "./config/monitors.json"
    },
    "userConfig": {
      "api_token": {
        "type": "string",
        "title": "API token",
        "description": "Token for the deployment API",
        "sensitive": true
      }
    }
  }
  ```

## Unrecognised fields and validation

- An unrecognised top-level field is stripped and the plugin loads. `claude plugin validate` reports each unrecognised
  top-level field as a warning.
  [plugins/manifest-reference › Unrecognized fields](https://code.claude.com/docs/en/plugins/manifest-reference#unrecognized-fields)
- `userConfig` options, `channels` entries, `lspServers` configs, and `monitors` entries are strict. An unknown key
  inside one is an error, and the plugin doesn't load.
  [plugins/manifest-reference › Unrecognized fields](https://code.claude.com/docs/en/plugins/manifest-reference#unrecognized-fields)
- `claude plugin validate` is the authoritative check for a manifest, and it also checks each MCP server entry the
  plugin declares. Run it from your shell against the plugin directory: `claude plugin validate ./my-plugin`.
  [plugins/manifest-reference › Validate the manifest](https://code.claude.com/docs/en/plugins/manifest-reference#validate-the-manifest)
- The command reports one of these results:
  [plugins/manifest-reference › Validate the manifest](https://code.claude.com/docs/en/plugins/manifest-reference#validate-the-manifest)
  - `Validation passed`: the manifest loads.
  - `Validation passed with warnings`: the manifest loads, but the validator found something to fix, such as an
    unknown top-level field that Claude Code strips, a `name` that isn't kebab-case, or a missing `version`,
    `description`, or `author`. Pass `--strict` to turn warnings into failures in CI.
  - `Validation failed`: the manifest has a type mismatch, a path that is missing or escapes the plugin root, or an
    unknown key inside a `userConfig` option, `channels` entry, `lspServers` config, or `monitors` entry. Claude Code
    reports the same problem when it loads the plugin.

## Fields

- The table lists top-level keys in `plugin.json`. `name` is the only required key. Where a field name is a link, the
  linked section has its full rules. In the Type column, a path is a string relative to the plugin root, such as
  `"./custom/commands"`. The table here leaves out three rows: `skills`, `types` and `channels`.
  [plugins/manifest-reference › Fields](https://code.claude.com/docs/en/plugins/manifest-reference#fields)

  | Field | Type | Description |
  | :- | :- | :- |
  | `$schema` | String | JSON Schema URL for editor autocomplete. Claude Code ignores it at load time |
  | [`name`](https://code.claude.com/docs/en/plugins/manifest-reference#name) | String | Plugin identifier, required. Use kebab-case. Every component is namespaced under it |
  | [`displayName`](https://code.claude.com/docs/en/plugins/manifest-reference#displayname) | String | Name shown in UI in place of `name` |
  | [`version`](https://code.claude.com/docs/en/plugins/manifest-reference#version) | String | Version string. Setting it keeps users on that version until you change it |
  | `description` | String | Short explanation of what the plugin provides |
  | `author` | Object | `name`, which is required, plus optional `email` and `url` |
  | `homepage` | String | Documentation URL. Must parse as a URL |
  | `repository` | String | Source repository URL. Not validated |
  | `license` | String | SPDX identifier such as `MIT` or `Apache-2.0` |
  | `keywords` | Array of strings | Discovery tags |
  | [`metadata`](https://code.claude.com/docs/en/plugins/manifest-reference#metadata) | Object | Free-form object for your own data. Claude Code doesn't read it |
  | [`icon`](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields) | String | Icon for the plugin's listing in Anthropic's directory |
  | [`documentationUrl`](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields) | String | Documentation link for the plugin's listing in Anthropic's directory |
  | [`supportUrl`](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields) | String | Support link for the plugin's listing in Anthropic's directory |
  | [`privacyPolicyUrl`](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields) | String | Privacy policy link for the plugin's listing in Anthropic's directory |
  | [`termsOfServiceUrl`](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields) | String | Terms of service link for the plugin's listing in Anthropic's directory |
  | [`defaultEnabled`](https://code.claude.com/docs/en/plugins/manifest-reference#defaultenabled) | Boolean | Whether the plugin starts enabled when the user hasn't set it. Defaults to `true` |
  | `engines` | Object | The Claude Code versions that the plugin works on, as a [semver range](https://github.com/npm/node-semver) under the `claude-code` key, such as `"engines": { "claude-code": ">=2.1.400" }` |
  | [`dependencies`](https://code.claude.com/docs/en/plugins/manifest-reference#dependencies) | Array of strings or objects | Plugins that must be enabled for this one to work |
  | `network` | Object | The hosts your plugin reaches, such as `"network": { "hosts": ["api.example.com"] }`, in [`sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains) syntax. `claude plugin validate` lists them. The field doesn't allow or block any host |
  | [`userConfig`](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration) | Object | Values Claude Code prompts the user for when the plugin is enabled |
  | [`commands`](https://code.claude.com/docs/en/plugins/manifest-reference#commands) | Path, array of paths, or object | Flat `.md` command files, directories of them, or an object map of command name to `source` or `content`. Replaces the default `commands/` scan |
  | `agents` | Path, or array of paths | Agent `.md` files. Directories aren't accepted. Replaces the default `agents/` scan |
  | [`hooks`](https://code.claude.com/docs/en/plugins/manifest-reference#hooks) | Path, object, or array of either | `.json` hook files or inline hook config. Loaded together with `hooks/hooks.json` |
  | [`mcpServers`](https://code.claude.com/docs/en/plugins/manifest-reference#mcpservers) | Path, object, or array of either | `.json` MCP config files, `.mcpb` or `.dxt` bundles, or inline server configs keyed by name. Loaded together with `.mcp.json`; a server name declared later replaces an earlier one |
  | [`lspServers`](https://code.claude.com/docs/en/plugins/manifest-reference#lspservers) | Path, object, or array of either | `.json` LSP config files or inline server configs keyed by name. Loaded together with `.lsp.json` |
  | `outputStyles` | Path, or array of paths | Output style files or directories. Replaces the default `output-styles/` scan |
  | `workflows` | Path, or array of paths | [Workflow](https://code.claude.com/docs/en/workflows#distribute-a-workflow-in-a-plugin) `.js` files or directories. Replaces the default `workflows/` scan |
  | `experimental` | Object | Container for `themes`, `monitors`, and `evals`, whose manifest shape may still change |
  | `experimental.themes` | Path, or array of paths | Theme files or directories. Replaces the default `themes/` scan. A top-level `themes` key still loads, with a `claude plugin validate` warning |
  | [`experimental.monitors`](https://code.claude.com/docs/en/plugins/manifest-reference#monitors) | Path, or inline array | A `.json` file holding the monitors array, or the array itself. Defaults to `monitors/monitors.json`. A top-level `monitors` key still loads, with a `claude plugin validate` warning. Monitors [don't start with the `-p` flag](https://code.claude.com/docs/en/plugins/components#monitors) |
  | `experimental.evals` | Path, or array of paths | Directory that holds the plugin's [eval cases](https://code.claude.com/docs/en/plugin-evals#use-a-different-eval-directory) when it isn't the default `evals/`. `claude plugin eval --eval-dir` overrides it |

## Metadata fields

- `name` must be non-empty, with no spaces, `@`, `:`, path separators, control characters, or bidirectional-formatting
  characters; use kebab-case.
  [plugins/manifest-reference › `name`](https://code.claude.com/docs/en/plugins/manifest-reference#name)
- Claude Code namespaces every component under `name`, so an agent `reviewer` in plugin `deploy-tools` appears as
  `deploy-tools:reviewer`.
  [plugins/manifest-reference › `name`](https://code.claude.com/docs/en/plugins/manifest-reference#name)
- `claude plugin validate` also checks that the name doesn't pass as one of Anthropic's own plugins. The check ignores
  case and treats any run of separators as one:
  [plugins/manifest-reference › `name`](https://code.claude.com/docs/en/plugins/manifest-reference#name)

  | Name | Result |
  | :- | :- |
  | Starts with `claude-`, `anthropic-`, `anthropics-`, or `cc-plugin-` | Error |
  | Is `claude`, `anthropic`, `anthropics`, `claude-code`, or `claude-mods` | Error |
  | Puts `official` beside `claude` or `anthropic`, such as `official-claude-tools` | Error |
  | Has `claude`, `anthropic`, or `anthropics` as a whole word anywhere else, such as `mcp-for-claude` | Warning |

- The error reads `Plugin name "<name>" is reserved: it passes as one of Anthropic's own`, and the warning reads
  `Plugin name "<name>" reads as one of Anthropic's own`. `claude plugin init` and `claude plugin tag` refuse a name
  that draws the error. Claude Code still installs and loads a plugin whose name they refuse.
  [plugins/manifest-reference › `name`](https://code.claude.com/docs/en/plugins/manifest-reference#name)
- `displayName` is the name shown in UI in place of `name`. It may contain spaces and any casing, and it isn't used
  for namespacing or lookup. For a marketplace-installed plugin, a `displayName` on the marketplace entry takes
  precedence over this value.
  [plugins/manifest-reference › `displayName`](https://code.claude.com/docs/en/plugins/manifest-reference#displayname)
- `version` is a version string, not checked against semver. Setting it pins the plugin to that version until you
  change it. A plugin with a `command` source, a plugin from a marketplace hosted on claude.ai, and a plugin loaded in
  place from a marketplace added from a local path aren't pinned by this field.
  [plugins/manifest-reference › `version`](https://code.claude.com/docs/en/plugins/manifest-reference#version)
- `metadata` is a free-form object for your own data, such as catalog or entitlement fields. Claude Code doesn't read
  it. [plugins/manifest-reference › `metadata`](https://code.claude.com/docs/en/plugins/manifest-reference#metadata)
- Anthropic's directory reads the `icon`, `documentationUrl`, `supportUrl`, `privacyPolicyUrl`, and
  `termsOfServiceUrl` fields from `plugin.json` for your plugin's listing when you submit the plugin. Claude Code
  ignores them at load time.
  [plugins/manifest-reference › Directory listing fields](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields)
- Set the directory listing fields only in `plugin.json`. In a marketplace entry, `claude plugin validate` reports
  each one as an unknown field. In `plugin.json`, it doesn't report them as unknown.
  [plugins/manifest-reference › Directory listing fields](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields)
- Set `icon` to the path of an image file inside the plugin, such as `./logo.png`, and each of the four URL fields to
  an `https://` URL.
  [plugins/manifest-reference › Directory listing fields](https://code.claude.com/docs/en/plugins/manifest-reference#directory-listing-fields)
- `defaultEnabled` sets whether the plugin starts enabled when the user hasn't set it in `enabledPlugins`. It defaults
  to `true`. The same field in the marketplace entry overrides this one.
  [plugins/manifest-reference › `defaultEnabled`](https://code.claude.com/docs/en/plugins/manifest-reference#defaultenabled)
- When a user installs a marketplace plugin and it starts enabled, the marketplace plugins it depends on also start
  enabled, even when those plugins set `defaultEnabled` to `false`.
  [plugins/manifest-reference › `defaultEnabled`](https://code.claude.com/docs/en/plugins/manifest-reference#defaultenabled)
- Once a user's `enabledPlugins` entry is written, it persists across plugin updates, so changing `defaultEnabled` in
  a later release doesn't change the setting for an existing user.
  [plugins/manifest-reference › `defaultEnabled`](https://code.claude.com/docs/en/plugins/manifest-reference#defaultenabled)
- `dependencies` lists plugins that must be enabled for this one to work. Each entry is `"name"`,
  `"name@marketplace"`, or `{ "name": "...", "marketplace": "...", "version": "..." }`. Bare names resolve against
  this plugin's own marketplace.
  [plugins/manifest-reference › `dependencies`](https://code.claude.com/docs/en/plugins/manifest-reference#dependencies)

## Component path forms

- Every component key accepts a path relative to the plugin root. `hooks`, `mcpServers`, `lspServers`, and
  `experimental.monitors` also accept inline configuration, `commands` also accepts an object map, and `mcpServers`
  also accepts MCP bundle paths and URLs.
  [plugins/manifest-reference › Component path forms](https://code.claude.com/docs/en/plugins/manifest-reference#component-path-forms)
- `agents`, `skills`, `outputStyles`, `workflows`, and `experimental.themes` take one path or an array of paths.
  `outputStyles`, `workflows`, and `experimental.themes` accept a directory or a file, while `agents` and `skills` each
  accept one kind of entry only.
  [plugins/manifest-reference › Path-only fields](https://code.claude.com/docs/en/plugins/manifest-reference#path-only-fields)

  ```json
  { "outputStyles": "./styles/" }
  ```

## `commands`

- `commands` takes a path, an array of paths, or an object map. A path names a flat `.md` command file or a directory.
  [plugins/manifest-reference › `commands`](https://code.claude.com/docs/en/plugins/manifest-reference#commands)
- In the object map, each key becomes the command name after the plugin prefix. For example, `"about"` in plugin
  `deploy-tools` runs as `/deploy-tools:about`.
  [plugins/manifest-reference › `commands`](https://code.claude.com/docs/en/plugins/manifest-reference#commands)
- Each value in the map sets exactly one of `source` or `content`, and an entry that sets both or neither fails
  validation. The other fields in this table are optional:
  [plugins/manifest-reference › `commands`](https://code.claude.com/docs/en/plugins/manifest-reference#commands)

  | Field | Type | Description |
  | :- | :- | :- |
  | `source` | string | Path to the command's Markdown file, relative to the plugin root |
  | `content` | string | Inline Markdown for the command body, instead of `source` |
  | `description` | string | Description shown for the command |
  | `argumentHint` | string | Argument hint shown after the command name, such as `[file]` |
  | `model` | string | Default model for the command |
  | `allowedTools` | array of strings | Tools the command may use without prompting |

  This map declares one command from a file and one from inline content:

  ```json
  {
    "commands": {
      "status": { "source": "./commands/status.md", "argumentHint": "[env]" },
      "about": { "content": "Explain what this plugin provides." }
    }
  }
  ```

## `lspServers`

- `lspServers` takes a `.json` file path, an inline map of server name to config, or an array of either.
  [plugins/manifest-reference › `lspServers`](https://code.claude.com/docs/en/plugins/manifest-reference#lspservers)
- Claude Code loads `.lsp.json` at the plugin root first, then each declared config in order. A server name declared
  later replaces an earlier one.
  [plugins/manifest-reference › `lspServers`](https://code.claude.com/docs/en/plugins/manifest-reference#lspservers)
- Each server config is a strict object with these fields. An unknown key fails validation.
  [plugins/manifest-reference › `lspServers`](https://code.claude.com/docs/en/plugins/manifest-reference#lspservers)

  | Field | Required | Description |
  | :- | :- | :- |
  | `command` | Yes | Language server binary. No spaces unless the value starts with `/`; put arguments in `args` |
  | `extensionToLanguage` | Yes | Map of file extension to LSP language ID, at least one entry. Keys start with a dot, such as `".go"` |
  | `args` | No | Arguments passed to the server |
  | `transport` | No | Communication transport: `stdio` (default) or `socket`. Claude Code accepts `socket` but runs every server over stdio, so the stdout protocol rules apply to all servers |
  | `env` | No | Environment variables for the server process |
  | `initializationOptions` | No | Options sent in the initialize request |
  | `settings` | No | Settings sent by `workspace/didChangeConfiguration` |
  | `workspaceFolder` | No | Workspace folder path for the server |
  | `startupTimeout` | No | Milliseconds to wait for the server to answer the initialize request, a positive integer. When set, Claude Code stops a server that exceeds it. When unset, Claude Code waits until the server answers. See [Configure a slow language server](https://code.claude.com/docs/en/plugins/components#configure-a-slow-language-server) |
  | `shutdownTimeout` | No | Milliseconds to wait for a graceful shutdown, a positive integer. When the timeout elapses, Claude Code terminates the server process. Defaults to `60000` |
  | `requestTimeout` | No | Milliseconds to wait for the server to answer a request, a positive integer. Defaults to `60000`, so a request the server never answers fails after 60 seconds |
  | `restartOnCrash` | No | Whether to restart the server after it crashes. Defaults to `true`. Set to `false` to leave a crashed server stopped instead of restarting it. Also controls whether the server restarts after a [startup timeout](https://code.claude.com/docs/en/plugins/components#configure-a-slow-language-server) |
  | `maxRestarts` | No | Restart attempts before giving up, zero or more |
  | `diagnostics` | No | Whether to push diagnostics into context after edits. Defaults to `true` |

  This inline config runs `gopls` for `.go` files:

  ```json
  {
    "lspServers": {
      "go": {
        "command": "gopls",
        "args": ["serve"],
        "extensionToLanguage": { ".go": "go" }
      }
    }
  }
  ```

## `experimental.monitors`

- `experimental.monitors` takes a `.json` file path or the inline array. When you omit the key, Claude Code loads
  `monitors/monitors.json` if it exists.
  [plugins/manifest-reference › `monitors`](https://code.claude.com/docs/en/plugins/manifest-reference#monitors)
- Each entry is a strict object with these fields, and one more optional field, `when`, that sets when the monitor
  starts.
  [plugins/manifest-reference › `monitors`](https://code.claude.com/docs/en/plugins/manifest-reference#monitors)

  | Field | Required | Description |
  | :- | :- | :- |
  | `name` | Yes | Identifier unique within the plugin |
  | `command` | Yes | Shell command Claude Code runs as a persistent background process in the session working directory |
  | `description` | Yes | Short summary shown in the task panel and notification summaries |

  This inline array declares one monitor that starts the first time the `deploy` skill runs:

  ```json
  {
    "experimental": {
      "monitors": [
        {
          "name": "deploy-status",
          "command": "\"${CLAUDE_PLUGIN_ROOT}\"/scripts/poll-deploy.sh",
          "description": "Deployment status changes",
          "when": "on-skill-invoke:deploy"
        }
      ]
    }
  }
  ```

- A monitor `command` can't reference `${user_config.*}`.
  [plugins/manifest-reference › `monitors`](https://code.claude.com/docs/en/plugins/manifest-reference#monitors)

## Path rules

- Every component path in a manifest is relative to the plugin root and must start with `./`. A path such as
  `commands/foo.md` fails validation. Two keys each accept one form outside that rule: `skills` also accepts `"."`,
  and `mcpServers` also accepts an `https://` bundle URL.
  [plugins/manifest-reference › Path rules](https://code.claude.com/docs/en/plugins/manifest-reference#path-rules)
- `experimental.evals` isn't a component path, so the path rules don't cover it, and `claude plugin eval` checks the
  value when it runs instead. It names a directory below the plugin root, such as `"quality/evals"`, with or without
  the `./` prefix. With an array, only the first entry is used.
  [plugins/manifest-reference › Path rules](https://code.claude.com/docs/en/plugins/manifest-reference#path-rules)
- Every component path must resolve inside the plugin root and must exist. `claude plugin validate` checks the paths
  under every component key.
  [plugins/manifest-reference › Containment and existence](https://code.claude.com/docs/en/plugins/manifest-reference#containment-and-existence)
- Containment: a path that resolves outside the plugin root doesn't load, and the `/plugin` **Errors** tab shows
  `<component> path escapes plugin directory: <path>`. A path containing `..` is the usual case, and
  `claude plugin validate` reports the error `Path contains ".." which could be a path traversal attempt`.
  [plugins/manifest-reference › Containment and existence](https://code.claude.com/docs/en/plugins/manifest-reference#containment-and-existence)
- For an `mcpServers` or `lspServers` file, a
  [`path not read`](https://code.claude.com/docs/en/errors#server-file-path-not-read) message means the path is
  absolute or contains `..`.
  [plugins/manifest-reference › Containment and existence](https://code.claude.com/docs/en/plugins/manifest-reference#containment-and-existence)
- Existence: a path that doesn't exist doesn't load, and the `/plugin` **Errors** tab shows
  `<component> path not found: <path>`. `claude plugin validate` reports the error `Path not found`.
  [plugins/manifest-reference › Containment and existence](https://code.claude.com/docs/en/plugins/manifest-reference#containment-and-existence)

## How a key combines with its default location

- Each component key either replaces its default location, adds to it, or merges with it:
  [plugins/manifest-reference › How each key combines with its default location](https://code.claude.com/docs/en/plugins/manifest-reference#how-each-key-combines-with-its-default-location)
  - Replaces the default: `commands`, `agents`, `outputStyles`, `workflows`, `experimental.themes`,
    `experimental.monitors`. When you set `commands`, the default `commands/` directory isn't scanned. To keep the
    default and add more, list it explicitly: `"commands": ["./commands/", "./extras/"]`.
  - Adds to the default: `skills`. The `skills/` directory is still scanned, and the listed directories load alongside
    it.
  - Merges: `hooks`, `mcpServers`, `lspServers`. The default file loads first, and what the manifest declares merges
    into it, as each key's own section describes.
- If a plugin has a default folder such as `commands/` and also sets the manifest key that replaces it, Claude Code
  loads the manifest paths and not the folder. `claude plugin list` and the `/plugin` interface then show the warning
  `Default <folder>/ folder is ignored because the manifest sets "<key>"`.
  [plugins/manifest-reference › How each key combines with its default location](https://code.claude.com/docs/en/plugins/manifest-reference#how-each-key-combines-with-its-default-location)
- To avoid the warning, set the key to a path inside that folder: `"commands": ["./commands/deploy.md"]` names a file
  in the default folder and produces no warning.
  [plugins/manifest-reference › How each key combines with its default location](https://code.claude.com/docs/en/plugins/manifest-reference#how-each-key-combines-with-its-default-location)

## User configuration

- `userConfig` declares values Claude Code prompts the user for when the plugin is enabled, so users don't edit
  `settings.json` themselves.
  [plugins/manifest-reference › User configuration](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration)
- Keys are identifiers made of letters, digits, and underscores, and can't start with a digit.
  [plugins/manifest-reference › User configuration](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration)
- Each value is a strict object with these fields. An unknown key fails validation.
  [plugins/manifest-reference › User configuration](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration)

  | Field | Required | Description |
  | :- | :- | :- |
  | `type` | Yes | One of `string`, `number`, `boolean`, `directory`, or `file` |
  | `title` | Yes | Label shown in the configuration dialog |
  | `description` | Yes | Help text shown beneath the field |
  | `required` | No | If `true`, the configuration dialog doesn't accept an empty value |
  | `default` | No | Value used when the user provides nothing: a string, number, boolean, or array of strings |
  | `options` | No | For `string`, the values the field accepts, shown as a picker in `/config`. See [Limit a field to fixed options](https://code.claude.com/docs/en/plugins/manifest-reference#limit-a-field-to-fixed-options) |
  | `multiple` | No | For `string`, allows an array of strings |
  | `sensitive` | No | If `true`, masks input and stores the value in [Claude Code's credential store](https://code.claude.com/docs/en/settings-reference#pluginconfigs) instead of `settings.json` |
  | `min` / `max` | No | Bounds for `number` |

  This `userConfig` declares an endpoint and a masked token:

  ```json
  {
    "userConfig": {
      "api_endpoint": {
        "type": "string",
        "title": "API endpoint",
        "description": "Your team's API endpoint"
      },
      "api_token": {
        "type": "string",
        "title": "API token",
        "description": "API authentication token",
        "sensitive": true
      }
    }
  }
  ```

- Each option of each enabled plugin also appears as a row in the `/config` panel, except `sensitive` options and
  `multiple` lists.
  [plugins/manifest-reference › User configuration](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration)
- Set `options` on a `userConfig` field to make users pick its value from a fixed list. `options` applies to a `string`
  field that isn't `multiple` or `sensitive`.
  [plugins/manifest-reference › Limit a field to fixed options](https://code.claude.com/docs/en/plugins/manifest-reference#limit-a-field-to-fixed-options)
- On a field with `options`, set `default` to one of the listed values, or set `required: true` so the user must pick
  one. Each option is a plain label of 1 to 64 characters, and `claude plugin validate`, which you run in your shell,
  reports anything else it rejects. A plugin whose `options` break these rules fails to load.
  [plugins/manifest-reference › Limit a field to fixed options](https://code.claude.com/docs/en/plugins/manifest-reference#limit-a-field-to-fixed-options)

  ```json
  {
    "userConfig": {
      "tone": {
        "type": "string",
        "title": "Tone",
        "description": "Voice for generated replies",
        "options": ["neutral", "warm", "formal"],
        "default": "neutral"
      }
    }
  }
  ```

- Non-sensitive values are saved under `pluginConfigs` in the user's `settings.json`. Sensitive values go to Claude
  Code's credential store instead.
  [plugins/manifest-reference › Where values are stored](https://code.claude.com/docs/en/plugins/manifest-reference#where-values-are-stored)
- Claude Code stores sensitive options in the macOS Keychain, falling back to `~/.claude/.credentials.json` when the
  Keychain rejects the write; on platforms without a supported keychain, it stores them in
  `~/.claude/.credentials.json`.
  [settings-reference › `pluginConfigs`](https://code.claude.com/docs/en/settings-reference#pluginconfigs)
- `pluginConfigs` works in user and managed settings, and maps a plugin ID to an object whose `options` field maps each
  option name to a string, number, Boolean, or array of strings. Claude Code ignores project and local entries, because
  a cloned repository must not be able to supply values that go into hook, MCP, and LSP configurations.
  [settings-reference › `pluginConfigs`](https://code.claude.com/docs/en/settings-reference#pluginconfigs)

## Referencing a saved value

- `${user_config.KEY}` is substituted in LSP server config, as it is in MCP server config, exec-form hook `args`, and
  skill and agent content. In skill and agent content only, sensitive values are not substituted.
  [plugins/manifest-reference › Reference a saved value](https://code.claude.com/docs/en/plugins/manifest-reference#reference-a-saved-value)
- Shell-form hook commands, monitor commands, and MCP
  [`headersHelper`](https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication) reject
  `${user_config.*}`. A component that references it in one of these fields fails with an
  [error](https://code.claude.com/docs/en/errors#plugin-command-references-user-config) instead of running, because
  the field's value is passed to a shell that would re-parse the substituted value.
  [plugins/manifest-reference › Fields that run through a shell](https://code.claude.com/docs/en/plugins/manifest-reference#fields-that-run-through-a-shell)
- The table shows how the value can reach each of these fields instead. It leaves out the row for shell-form hook
  commands, which have two ways to get the value.
  [plugins/manifest-reference › Fields that run through a shell](https://code.claude.com/docs/en/plugins/manifest-reference#fields-that-run-through-a-shell)

  | Field | How the value can reach it |
  | :- | :- |
  | Monitor commands | Not through Claude Code. Monitor processes don't receive `CLAUDE_PLUGIN_OPTION_<KEY>`, so the monitor script has to obtain the value on its own |
  | MCP `headersHelper` | Not through Claude Code. The helper's environment carries `CLAUDE_PLUGIN_ROOT`, `CLAUDE_CODE_MCP_SERVER_NAME`, and `CLAUDE_CODE_MCP_SERVER_URL` but no option values, so the helper script has to obtain the value on its own |

## Path variables

- To refer to a plugin's files, its data, or the project, use these path variables in the fields that resolve them:
  [plugins/manifest-reference › Environment variables](https://code.claude.com/docs/en/plugins/manifest-reference#environment-variables)

  | Variable | Resolves to | Use it for |
  | :- | :- | :- |
  | `${CLAUDE_PLUGIN_ROOT}` | Absolute path of the plugin's installed version | Scripts, binaries, and config files bundled with the plugin |
  | `${CLAUDE_PLUGIN_DATA}` | `~/.claude/plugins/data/<id>/`, created on first reference and kept across plugin updates. `<id>` is the plugin identifier with every character other than a letter, digit, `_`, or `-` replaced by `-` | Installed dependencies such as `node_modules`, generated code, and caches |
  | `${CLAUDE_PROJECT_DIR}` | The project root | Project-local scripts and config files |

- To keep files across updates, write them to the `${CLAUDE_PLUGIN_DATA}` directory, because the
  `${CLAUDE_PLUGIN_ROOT}` path changes when the plugin updates.
  [plugins/manifest-reference › Environment variables](https://code.claude.com/docs/en/plugins/manifest-reference#environment-variables)
- By default, Claude Code deletes the `${CLAUDE_PLUGIN_DATA}` directory when you uninstall the plugin's only remaining
  installation. `claude plugin uninstall` has a `--keep-data` flag, and there are other cases where it's kept.
  [plugins/manifest-reference › Environment variables](https://code.claude.com/docs/en/plugins/manifest-reference#environment-variables)
- In each plugin component, `${...}` references resolve inline in specific fields, and some components also receive
  the variables in their process environment. The table here leaves out the row for hook commands, which resolve the
  references and also receive the variables.
  [plugins/manifest-reference › Where each variable resolves](https://code.claude.com/docs/en/plugins/manifest-reference#where-each-variable-resolves)

  | Plugin component | Fields where `${...}` resolves | Exported to the process |
  | :- | :- | :- |
  | Monitor commands | Anywhere in `command` | Not exported |
  | MCP `stdio` servers | `command`, `args`, `env` | `CLAUDE_PLUGIN_ROOT`, `CLAUDE_PLUGIN_DATA`, `CLAUDE_PROJECT_DIR` |
  | MCP `http`, `sse`, `ws` servers | `url`, `headers`, `headersHelper` | Not applicable |
  | LSP servers | `command`, `args`, `env`, `workspaceFolder` | `CLAUDE_PLUGIN_ROOT`, `CLAUDE_PLUGIN_DATA`, `CLAUDE_PROJECT_DIR` |
  | Skill, command, and agent content | Anywhere in the Markdown body | Not applicable |

- Keep each substituted path a single argument. In a monitor command, wrap the variable in double quotes so a path
  with spaces stays one word, as shell-form hooks do.
  [plugins/manifest-reference › Quoting and path separators](https://code.claude.com/docs/en/plugins/manifest-reference#quoting-and-path-separators)
- On Windows, most substituted paths use forward slashes, as in `C:/Users/you/...`. Two kinds of hook keep native
  backslashes.
  [plugins/manifest-reference › Quoting and path separators](https://code.claude.com/docs/en/plugins/manifest-reference#quoting-and-path-separators)

## Standard layout

- Each component type has a default location under the plugin root, used when the manifest doesn't point elsewhere.
  [plugins/manifest-reference › Standard layout](https://code.claude.com/docs/en/plugins/manifest-reference#standard-layout)

  | Component | Default location | Contents |
  | :- | :- | :- |
  | Manifest | `.claude-plugin/plugin.json` | Plugin metadata and configuration. Optional |
  | Skills | `skills/` | One `<name>/SKILL.md` per skill. A plugin with `SKILL.md` at its root, no `skills/`, and no `skills` key loads as a single skill |
  | Commands | `commands/` | Flat Markdown command files. Prefer `skills/` for new plugins |
  | Agents | `agents/` | Agent Markdown files. Subfolders are part of the [agent name](https://code.claude.com/docs/en/plugins/components#agents) |
  | Hooks | `hooks/hooks.json` | Hook configuration |
  | MCP servers | `.mcp.json` | MCP server definitions |
  | LSP servers | `.lsp.json` | LSP server configurations |
  | Output styles | `output-styles/` | Output style Markdown files |
  | Workflows | `workflows/` | Workflow `.js` files |
  | Themes | `themes/` | Theme JSON files |
  | Monitors | `monitors/monitors.json` | The monitors array |
  | Executables | `bin/` | Files here are on the Bash tool's `PATH` while the plugin is enabled, so Claude runs them as bare commands. claude.ai and Cowork don't install a plugin that has this directory, including one you [distribute through claude.ai organization settings](https://claude.com/docs/plugins/org-sync#keep-executables-out-of-the-top-level-bin-directory) |

- A `CLAUDE.md` at the plugin root isn't loaded as context, and `claude plugin validate` warns when it finds one. To
  include instructions that load into Claude's context, put them in a skill.
  [plugins/manifest-reference › Standard layout](https://code.claude.com/docs/en/plugins/manifest-reference#standard-layout)

## Marketplace entries and the manifest

- A marketplace entry accepts its own fields, including `strict`, and every field of `plugin.json` except the
  directory listing fields.
  [plugins/manifest-reference › Marketplace entries and the manifest](https://code.claude.com/docs/en/plugins/manifest-reference#marketplace-entries-and-the-manifest)
- The `strict` field decides whether the entry may add components to a plugin that has its own `plugin.json`. It
  defaults to `true`.
  [plugins/manifest-reference › Marketplace entries and the manifest](https://code.claude.com/docs/en/plugins/manifest-reference#marketplace-entries-and-the-manifest)
- The entry either serves as the manifest, adds components to it, or conflicts with it:
  [plugins/manifest-reference › How entry fields combine with `plugin.json`](https://code.claude.com/docs/en/plugins/manifest-reference#how-entry-fields-combine-with-plugin-json)
  - No `plugin.json`: the entry is the manifest, regardless of the `strict` field.
  - `plugin.json` present, `strict` unset or `true`: Claude Code loads the manifest and appends the entry's
    `commands`, `agents`, `skills`, `outputStyles`, and `themes` to it. For `hooks`, the entry's matchers for an event
    replace the manifest's matchers for that event instead.
  - `plugin.json` present, `strict: false`: an entry that declares any of `commands`, `agents`, `skills`, `hooks`,
    `outputStyles`, or `themes` is a conflict, and the plugin fails to load with
    `Plugin <name> has conflicting manifests`.
- Some metadata fields have a fixed precedence regardless of `strict`:
  [plugins/manifest-reference › Metadata precedence](https://code.claude.com/docs/en/plugins/manifest-reference#metadata-precedence)
  - `defaultEnabled` and display fields: the entry's `defaultEnabled` and its
    [display fields](https://code.claude.com/docs/en/plugins/marketplace-reference#entry-and-plugin-json) such as
    `displayName` override the manifest's.
  - `version`: the manifest's `version` overrides the entry's.
  - `name`: when the entry lists the plugin under a different `name` than the manifest, `enabledPlugins` uses the
    entry name, and components are namespaced under the manifest name.

## Not stated by the documentation

- What a `directory` or `file` option accepts beyond its type name, and whether Claude Code checks that the path
  exists.
  [plugins/manifest-reference › User configuration](https://code.claude.com/docs/en/plugins/manifest-reference#user-configuration)
- Whether `${user_config.KEY}` substitutes a sensitive value in LSP server config: the limit to non-sensitive values
  is stated for skill and agent content only.
  [plugins/manifest-reference › Reference a saved value](https://code.claude.com/docs/en/plugins/manifest-reference#reference-a-saved-value)
