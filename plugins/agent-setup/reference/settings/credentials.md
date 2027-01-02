# Credentials

Protecting credentials from sandboxed commands with `sandbox.credentials`: the locations hidden by default, `deny`,
masking, AWS re-signing and plaintext injection.

## Contents

- Declaring credentials
- Credentials hidden by default
- Scope and trust
- Masking requirements
- Environment variables
- Credential files
- AWS re-signing
- Plaintext injection
- Invalid entries in managed settings

## Declaring credentials

- `sandbox.credentials` declares credential files and environment variables to protect from sandboxed commands. Each entry names a file `path` or a variable `name`, plus a `mode`. `deny` hides a file's contents, or removes a variable from the environment Claude Code starts sandboxed commands with. `mask` replaces the value with a placeholder while the sandbox proxy substitutes the real value on outbound requests. The type is an object with `preset`, `files`, `envVars`, `allowPlaintextInject`, `awsPairs` and `sigv4`; the default is unset, so only the locations hidden by default are protected. [settings-reference › `sandbox.credentials`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials)
- Claude Code also hides common credential locations by default. The `preset` key controls that list. [settings-reference › `sandbox.credentials`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials)
- Sandboxed commands can read your other credential files and see secrets you exported as environment variables. To limit that access, deny each file, folder and variable in the `sandbox.credentials` setting in `~/.claude/settings.json`. To block Claude's Read tool too, add a `Read` deny rule. [sandbox-setup › Deny access to your credentials](https://code.claude.com/docs/en/sandbox-setup#protect-credentials)
- Example: denies two credential locations and one variable. [sandbox-setup › Deny access to your credentials](https://code.claude.com/docs/en/sandbox-setup#protect-credentials)

```json
{
  "sandbox": {
    "credentials": {
      "files": [
        {"path": "~/.npmrc", "mode": "deny"},
        {"path": "~/.kube", "mode": "deny"}
      ],
      "envVars": [{"name": "GITHUB_TOKEN", "mode": "deny"}]
    }
  }
}
```

- `sandbox.credentials.files` protects credential files or directories. With `"mode": "deny"`, Claude Code blocks reads of the path inside the sandbox, unless filesystem isolation is disabled. The type is an array of objects, each with `path` and a `mode` of `"deny"` or `"mask"`, plus the optional mask fields for files; the default is unset. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)
- File paths use the same prefixes as the `sandbox.filesystem.*` settings. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)
- `sandbox.credentials.envVars` denies or masks environment variables for sandboxed commands. With `"mode": "deny"`, Claude Code removes the variable from the environment it starts sandboxed commands with. The type is an array of objects, each with `name` and a `mode` of `"deny"` or `"mask"`, plus the optional mask fields for environment variables; the default is unset, so no environment variables are protected. The `name` must start with a letter or underscore and contain only letters, digits and underscores. [settings-reference › `sandbox.credentials.envVars`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars)
- Claude Code accepts but ignores the `mask` fields on a `deny` entry. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files), [settings-reference › `sandbox.credentials.envVars`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars)

## Credentials hidden by default

- On macOS, Linux and WSL2, the sandbox hides these credential locations from sandboxed commands by default. This includes sandboxed commands on self-hosted runners. Some Claude Desktop sessions leave these locations readable. [sandbox-reference › Credentials hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default)

| Credentials | Hidden location |
| :- | :- |
| SSH | `~/.ssh` except `known_hosts`, `allowed_signers`, and up to 100 `*.pub` files |
| AWS | `~/.aws` |
| Google Cloud | `~/.config/gcloud` |
| Azure | `~/.azure` |
| Okta | `~/.okta` |
| Vault | `~/.vault-token` |
| Terraform | `~/.terraform.d/credentials.tfrc.json` and `~/.terraformrc` |
| GnuPG | `~/.gnupg` |
| Claude Code | Its sign-in token files |

- The list applies only to sandboxed commands. Claude's Read tool, unsandboxed retries and other things that run outside the sandbox can still read these locations. To block the Read tool, add a deny rule such as `Read(~/.aws/**)`. [sandbox-reference › Credentials hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default)
- The list doesn't apply if you disable filesystem isolation, or on Linux and WSL2 if you set `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB`. A location is also readable if you start Claude Code inside it or grant write access to it, such as with `filesystem.allowWrite` or `--add-dir`. On Linux and WSL2, a command can read a location that's created or replaced after the command started. [sandbox-reference › Credentials hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default), [env-vars › What the subprocess environment scrub removes](https://code.claude.com/docs/en/env-vars#what-the-subprocess-environment-scrub-removes)
- Credentials for npm, the GitHub CLI, Git over HTTPS, Docker and Kubernetes stay readable, because everyday commands use them. Environment variables, the macOS Keychain, API keys saved in `~/.claude.json` and credentials stored in other locations aren't covered. On WSL2, credentials in your Windows profile also aren't covered. To protect another file or an environment variable, add your own entry. [sandbox-reference › Credentials hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default)
- To let sandboxed commands read one location again, add its exact path to `filesystem.allowRead` in your user settings. To turn the whole list off, set `sandbox.credentials.preset` to `"none"` in the same file. If your organization restricts `allowRead` to managed settings with `allowManagedReadPathsOnly`, ask your administrator to make the change. [sandbox-reference › Credentials hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default)
- A repository you trust can still read these locations through hooks, MCP servers and anything else that runs outside the sandbox. [sandbox-reference › Credentials hidden by default](https://code.claude.com/docs/en/sandbox-reference#credentials-hidden-by-default)
- `sandbox.credentials.preset` chooses whether sandboxed commands can read the common credential locations. It is a string: `"standard"` hides the locations, and `filesystem.allowRead` can open one again; `"none"` leaves them readable, including Claude Code's sign-in token files. The default is `"standard"`; some Claude Desktop sessions leave the locations readable even if you set `"standard"`. Scope: `User or managed`. [settings-reference › `sandbox.credentials.preset`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-preset)

```json
{
  "sandbox": {
    "credentials": {
      "preset": "none"
    }
  }
}
```

- When managed settings set `preset` to `"standard"`, only managed settings can set `filesystem.disabled`. When the `filesystem.allowManagedReadPathsOnly` setting is on, Claude Code honors `"none"` only from managed settings. [settings-reference › `sandbox.credentials.preset`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-preset)

## Scope and trust

- Claude Code merges the `files` and `envVars` arrays from every settings scope the session loads, and applies `deny` when the same variable appears with both modes. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files), [settings-reference › `sandbox.credentials.envVars`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars)
- Scope of `sandbox.credentials`, `files` and `envVars` is any settings file, but Claude Code drops `mask` entries from project `.claude/settings.json` and local `.claude/settings.local.json`. It honors `mask` entries, `preset`, `allowPlaintextInject`, `awsPairs` and `sigv4` only from user settings, managed settings and the `--settings` flag. [settings-reference › `sandbox.credentials`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials), [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)
- If you exclude project or local settings as a settings source with `--setting-sources`, none of their entries apply. [settings-reference › `sandbox.credentials`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials)
- If you exclude user settings as a source, their `deny` entries still apply and file masks become read blocks, but variable masks are dropped, so commands see the real value. [settings-reference › `sandbox.credentials`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials)
- Valid `mask` entries and `envVars` entries don't lock the `filesystem.disabled` key, which a managed `files` entry with `"mode": "deny"` does. [settings-reference › `sandbox.filesystem.disabled`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled)

## Masking requirements

- `mask` substitution runs only through the sandbox proxy, so set `sandbox.network.tlsTerminate`, or `allowPlaintextInject` for plain-HTTP test networks. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files), [settings-reference › `sandbox.credentials.envVars`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars)
- Each `injectHosts` host must be a host that `sandbox.network.allowedDomains` also allows. Set `injectHosts` on each entry: for a file entry without it, the real value can go to any allowed host, and for most variables with no `injectHosts`, the proxy can substitute the real value on requests to any allowed host. Matching ignores ports. [settings-reference › Mask fields for files](https://code.claude.com/docs/en/settings-reference#mask-fields-for-files), [settings-reference › Mask fields for environment variables](https://code.claude.com/docs/en/settings-reference#mask-fields-for-environment-variables)

## Environment variables

- With `"mode": "mask"` on a `credentials.envVars` entry, Claude Code sets the variable to a per-session sentinel value in the environment it starts sandboxed commands with. The sandbox proxy substitutes the real value on outbound requests, so tools such as `gh` and `npm` keep authenticating. [settings-reference › `sandbox.credentials.envVars`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars)
- Example: denies the `NPM_TOKEN` variable and masks `GITHUB_TOKEN`, substituting the real value on requests to `api.github.com`. [settings-reference › `sandbox.credentials.envVars`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-envvars)

```json
{
  "sandbox": {
    "credentials": {
      "envVars": [
        { "name": "NPM_TOKEN", "mode": "deny" },
        { "name": "GITHUB_TOKEN", "mode": "mask", "injectHosts": ["api.github.com"] }
      ]
    },
    "network": {
      "tlsTerminate": {},
      "allowedDomains": ["api.github.com"]
    }
  }
}
```

- A `mask` entry for an environment variable accepts these optional fields. Without `extract` or `decode`, Claude Code replaces the entire value with one sentinel. `extract` and `decode` can't be combined on the same entry. [settings-reference › Mask fields for environment variables](https://code.claude.com/docs/en/settings-reference#mask-fields-for-environment-variables)

| Field | Type | What it does |
| :- | :- | :- |
| `extract` | string, a regular expression with at least one capturing group | Mask only the text captured by group 1 of each match, such as the password inside a `DATABASE_URL` connection string, so the rest of the value stays parseable |
| `onExtractNoMatch` | `"warn"`, `"deny"`, or `"error"`; default `"warn"`. On an entry with `decode`, only `"warn"` is accepted | What happens when `extract` matches nothing. `warn` passes the variable through unmasked, `deny` removes it from the environment sandboxed commands start with, and `error` stops sandbox setup until you fix the configuration |
| `decode` | the string `"jwt"` | Verify the whole value is a JWT and replace it with a structurally valid fake token that code can still decode. The proxy substitutes the whole real token on egress. A value that doesn't verify passes through unmasked with a warning |
| `maskClaims` | array of strings, at least one claim name; requires `decode` | Mask only the named top-level payload claims inside the decoded JWT and rebuild the token around the modified payload, so the other claims stay readable. When no named claim matches, the variable passes through unmasked with a warning |
| `injectHosts` | array of strings, each a host that [`sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains) also allows | List the hosts where the sandbox proxy substitutes the real value. For most variables with no `injectHosts`, the proxy can substitute the real value on requests to any allowed host, so set it on each entry. Matching ignores ports. Write an IPv6 destination as the bare compressed address, such as `"::1"`, without brackets |

- Example: masks only the password inside `DATABASE_URL`, unsets the variable if the pattern matches nothing, and masks a JWT in `SERVICE_JWT` while leaving every claim except `api_key` readable. [settings-reference › Mask fields for environment variables](https://code.claude.com/docs/en/settings-reference#mask-fields-for-environment-variables)

```json
{
  "sandbox": {
    "credentials": {
      "envVars": [
        {
          "name": "DATABASE_URL",
          "mode": "mask",
          "extract": "://[^:]+:([^@]+)@",
          "onExtractNoMatch": "deny"
        },
        {
          "name": "SERVICE_JWT",
          "mode": "mask",
          "decode": "jwt",
          "maskClaims": ["api_key"]
        }
      ]
    }
  }
}
```

## Credential files

- With `"mode": "mask"` on a `credentials.files` entry, sandboxed commands on Linux and WSL2 read a sentinel copy of the file, and the sandbox proxy substitutes the real value on outbound requests. On macOS the file is unreadable inside the sandbox instead. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)
- On Linux and WSL2, if you mask a file in a directory that's hidden by default, the rest of that directory can become readable. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)
- List each credential file individually: a `mask` entry falls back to `deny` for paths such as a glob, a file over 8 MiB, or a non-UTF-8 file. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)
- Example: hides your PostgreSQL password file and masks the `gh` hosts file, substituting the real value on requests to `api.github.com`. [settings-reference › `sandbox.credentials.files`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-files)

```json
{
  "sandbox": {
    "credentials": {
      "files": [
        { "path": "~/.pgpass", "mode": "deny" },
        { "path": "~/.config/gh/hosts.yml", "mode": "mask", "injectHosts": ["api.github.com"] }
      ]
    },
    "network": {
      "tlsTerminate": {},
      "allowedDomains": ["api.github.com"]
    }
  }
}
```

- A `mask` entry for a file accepts these optional fields. Without `extract` or `decode`, Claude Code replaces the entire file content with one sentinel. On macOS with filesystem isolation on, Claude Code applies a `mask` entry as `deny` before `extract` or `decode` runs. [settings-reference › Mask fields for files](https://code.claude.com/docs/en/settings-reference#mask-fields-for-files)

| Field | Type | What it does |
| :- | :- | :- |
| `extract` | string, a regular expression with at least one capturing group | Mask only the text captured by group 1 of each match, so the rest of the file stays parseable. With `decode` also set, Claude Code checks each capture as a possible JWT instead of replacing it outright |
| `onExtractNoMatch` | `"warn"`, `"deny"`, or `"error"`; default `"warn"` | What happens when `extract` or `decode` finds nothing to mask. `warn` leaves the real file readable inside the sandbox, so set `deny` if the pattern might miss. `deny` makes the file unreadable, and `error` stops sandbox setup until you fix the configuration. Claude Code treats `deny` as `error` when the read block wouldn't be enforced, because you [disable filesystem isolation](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-disabled) or a [`sandbox.filesystem.allowRead`](https://code.claude.com/docs/en/settings-reference#sandbox-filesystem-allowread) entry re-opens the path |
| `decode` | the string `"jwt"` | Find JSON Web Tokens (JWTs) in the file with a built-in pattern or `extract`, and replace each verified one with a structurally valid fake token that code can still decode. When no candidate verifies, `onExtractNoMatch` governs the outcome |
| `maskClaims` | array of strings, at least one claim name; requires `decode` | Mask only the named top-level payload claims inside each verified JWT and rebuild the token around the modified payload, so the other claims stay readable. When no named claim matches, `onExtractNoMatch` governs the outcome |
| `maskDuplicates` | Boolean, default `false` | Also replace verbatim copies of each masked value elsewhere in the file, such as a secret pasted into a comment. Claude Code matches raw substrings, so reserve it for long, high-entropy secrets. Consulted only when `extract` or `decode` is set |
| `injectHosts` | array of strings, each a host that [`sandbox.network.allowedDomains`](https://code.claude.com/docs/en/settings-reference#sandbox-network-alloweddomains) also allows | Narrow the hosts where the sandbox proxy substitutes the real value. Set it on each entry, because otherwise the real value can go to any allowed host. Matching ignores ports |

- Example: masks the `oauth_token` value and its copies in the `gh` hosts file, and makes the file unreadable if the pattern matches nothing. [settings-reference › Mask fields for files](https://code.claude.com/docs/en/settings-reference#mask-fields-for-files)

```json
{
  "sandbox": {
    "credentials": {
      "files": [
        {
          "path": "~/.config/gh/hosts.yml",
          "mode": "mask",
          "extract": "oauth_token:\\s*(\\S+)",
          "maskDuplicates": true,
          "onExtractNoMatch": "deny",
          "injectHosts": ["api.github.com"]
        }
      ]
    }
  }
}
```

## AWS re-signing

- `sandbox.credentials.awsPairs` groups masked environment variables that form one AWS credential, so the sandbox proxy can re-sign SigV4 requests. If you mask only the secret key, requests fail at AWS. Claude Code links the conventional `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` and `AWS_SESSION_TOKEN` trio automatically when you mask their whole values, so you need this key only for other names. The type is an array of objects, each with `accessKeyIdVar`, `secretAccessKeyVar` and optionally `sessionTokenVar`, naming `sandbox.credentials.envVars` entries. The default is unset, so only the conventional trio is paired. [settings-reference › `sandbox.credentials.awsPairs`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-awspairs)
  This example shows only the `awsPairs` entry; the three variables it names must also be declared as `mask` entries
  in `sandbox.credentials.envVars`.

```json
{
  "sandbox": {
    "credentials": {
      "awsPairs": [
        {
          "accessKeyIdVar": "MY_KEY_ID",
          "secretAccessKeyVar": "MY_SECRET_KEY",
          "sessionTokenVar": "MY_SESSION_TOKEN"
        }
      ]
    }
  }
}
```

- Each variable named in `awsPairs` must be a whole-value `mask` entry in `sandbox.credentials.envVars`, without `extract` or `decode`, and can fill only one slot across all pairs. The proxy can re-sign requests on the hosts listed in the access key ID entry's `injectHosts`. When `sessionTokenVar` is set, the proxy sends the real token as `x-amz-security-token` on re-signed requests. Naming any of the conventional variables in a pair replaces the automatic pairing. [settings-reference › `sandbox.credentials.awsPairs`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-awspairs)
- For AWS STS and IAM, the proxy re-signs only `GetCallerIdentity` calls unless the access key ID entry's `injectHosts` list has the host's exact name, such as `sts.us-east-1.amazonaws.com`. Other calls can return credentials the sandbox can't mask. Setting the list replaces the default, so keep the key's other hosts in it. [settings-reference › `sandbox.credentials.awsPairs`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-awspairs)
- `sandbox.credentials.sigv4` chooses what the sandbox proxy does with three AWS request forms it can't re-sign: `streaming` for aws-chunked streaming uploads, `presigned` for presigned URLs and `sigv4a` for SigV4A asymmetric signatures. It applies only to requests signed with a masked pair's placeholder access key ID. The type is an object with `streaming`, `presigned` and `sigv4a`, each `"deny"` (the proxy fails the request) or `"passthrough"` (the proxy forwards the request signed with the masked placeholder, so the tool receives AWS's own rejection). The default is unset, so every form is `"deny"`. [settings-reference › `sandbox.credentials.sigv4`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-sigv4)

```json
{
  "sandbox": {
    "credentials": {
      "sigv4": {
        "streaming": "passthrough"
      }
    }
  }
}
```

## Plaintext injection

- `sandbox.credentials.allowPlaintextInject` is a Boolean, default `false`: `true` allows `mask` substitution on plain HTTP requests as well as TLS-terminated HTTPS; `false` allows it only on TLS-terminated HTTPS. On plain HTTP the upstream identity is unverified and the credential travels in cleartext, so leave it off outside trusted test networks. [settings-reference › `sandbox.credentials.allowPlaintextInject`](https://code.claude.com/docs/en/settings-reference#sandbox-credentials-allowplaintextinject)

```json
{
  "sandbox": {
    "credentials": {
      "allowPlaintextInject": true
    }
  }
}
```

## Invalid entries in managed settings

- When a managed `sandbox.credentials` entry fails validation, Claude Code keeps protecting the credential where it can. An entry in `files` or `envVars` that still has a valid `path` or `name` and a `mode` of `mask` or `deny` is degraded to `deny` until you fix it; an `extract` pattern with no capturing group is one example. [settings-reference › Invalid credential entries in managed settings](https://code.claude.com/docs/en/settings-reference#invalid-credential-entries-in-managed-settings)
- A degraded `files` entry locks `filesystem.disabled` like an explicit `deny` entry, and isn't enforced if managed settings turn filesystem isolation off. [settings-reference › Invalid credential entries in managed settings](https://code.claude.com/docs/en/settings-reference#invalid-credential-entries-in-managed-settings)
- An entry with an unknown `mode` or an invalid `path` or `name` is stripped. Each case warns; whether an entry is degraded or stripped, the remaining valid entries are still enforced. [settings-reference › Invalid credential entries in managed settings](https://code.claude.com/docs/en/settings-reference#invalid-credential-entries-in-managed-settings)
