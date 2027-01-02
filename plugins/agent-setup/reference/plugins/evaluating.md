# Evaluating plugins

Testing a plugin with `claude plugin eval`: cases, graders, fixtures, mocks, tool grants, isolation, CI, results, and
the command's messages.

## Contents

- What the command does and needs
- Runs, scores and the baseline
- `claude plugin eval init`
- Suite layout
- `prompt.md`
- `case.yaml`, fixtures and history
- Graders
- MCP mocks
- Targets and command options
- Tool grants
- Trust and what a run can access
- Isolation
- CI and exit codes
- Results
- Messages and symptoms
- Not stated by the documentation

## What the command does and needs

- The `claude plugin eval` shell command runs your plugin against a suite of test cases and scores the results. Each
  case is a realistic prompt plus one or more graders. A grader is a pass/fail check on what Claude produced, such as
  a regex over the reply, whether a particular tool was called, or a rubric that a second model judges the reply
  against.
  [plugin-evals › Test plugins with evals](https://code.claude.com/docs/en/plugin-evals)
- The command tests a plugin's behaviour. To check a plugin's files for syntax and schema errors, use
  `claude plugin validate`.
  [plugin-evals › Test plugins with evals](https://code.claude.com/docs/en/plugin-evals)
- The skill-creator plugin runs a similar comparison with its own `evals/evals.json` format, and neither tool reads
  the other's case files.
  [plugin-evals › Test plugins with evals](https://code.claude.com/docs/en/plugin-evals)
- Every eval run and every judge grader is a real model call on your account, counted against your plan's usage or
  your API bill.
  [plugin-evals › Test plugins with evals](https://code.claude.com/docs/en/plugin-evals)
- To run plugin evals you need:
  [plugin-evals › Requirements](https://code.claude.com/docs/en/plugin-evals#requirements)
  - Git 2.31 or later, if git is installed. With an older git, `claude plugin eval` stops before running any case.
    Without git, it runs normally.
  - A plugin directory with a `plugin.json` or `.claude-plugin/plugin.json` manifest, or a skills-directory plugin.
  - The same authentication and model provider your normal Claude Code sessions use. Eval runs, judge-scored graders,
    and `claude plugin eval init` call the model with your credentials.
- When the command reports a cost, the figure is a list-price estimate of those calls.
  [plugin-evals › Requirements](https://code.claude.com/docs/en/plugin-evals#requirements)
- If you run Claude Code on Amazon Bedrock, Google Cloud's Agent Platform, or Microsoft Foundry, run the suite from a
  shell that exports the same provider variables as your normal sessions, because each run inherits them from that
  shell.
  [plugin-evals › Requirements](https://code.claude.com/docs/en/plugin-evals#requirements)
- With `require_loaded_settings: true` set on a Claude apps gateway, so that it rejects most programs other than
  Claude Code, `claude plugin eval` stops working.
  [claude-apps-gateway-config › Reject most programs other than Claude Code](https://code.claude.com/docs/en/claude-apps-gateway-config#reject-most-programs-other-than-claude-code)

## Runs, scores and the baseline

- For each run of a case, Claude Code starts a fresh, isolated non-interactive session with your plugin loaded. It
  sends the prompt and lets Claude work until Claude finishes or hits the case's turn or time limit. Each grader then
  checks the final reply, the transcript, or a file Claude created, and passes or fails.
  [plugin-evals › What happens in a run](https://code.claude.com/docs/en/plugin-evals#what-happens-in-a-run)
- Each case runs three times by default. A run's score is the fraction of its graders that passed, weighted if you
  set weights, and the case's score is the mean across its runs. A case passes when its score meets the `--threshold`,
  `1.0` by default.
  [plugin-evals › How a case is scored](https://code.claude.com/docs/en/plugin-evals#how-a-case-is-scored)
- In model calls, a suite makes roughly cases × runs agent runs with the plugin and the same number again for the
  no-plugin baseline, plus three short judge calls per `llm` or `baseline` grader per run.
  [plugin-evals › How a case is scored](https://code.claude.com/docs/en/plugin-evals#how-a-case-is-scored)
- A case's runs are repeated without the plugin, which produces two scores, `WITH` and `W/OUT`. Their difference,
  `Δ`, is what the plugin contributed. If a case scores 1.0 both with and without the plugin, the plugin isn't what
  made it pass.
  [plugin-evals › The no-plugin baseline](https://code.claude.com/docs/en/plugin-evals#the-no-plugin-baseline)
- When a plugin is under test, a case normally runs in two arms. The with-arm is its runs with the plugin loaded, and
  the without-arm is the same number of runs without it. `Δ` is the with-arm score minus the without-arm score.
  [plugin-evals › Score against the no-plugin baseline](https://code.claude.com/docs/en/plugin-evals#compare-against-a-no-plugin-baseline)
- In these situations a case runs the with-arm only, so it gets no `W/OUT` score or `Δ`:
  [plugin-evals › Score against the no-plugin baseline](https://code.claude.com/docs/en/plugin-evals#compare-against-a-no-plugin-baseline)
  - **You pass `--ablation none`**: every case runs one arm, which halves the cost when you don't need the comparison,
    such as while iterating on graders.
  - **The case resumes a transcript and the target is a path**: with a target such as `.` rather than an installed
    plugin's name, a `context.history_file` case runs one arm by default, on the assumption that the recorded
    conversation already reflects the plugin. The run prints a `single-arm (no Δ)` notice on stderr naming these
    cases. To compare the resumed turn with and without the plugin, pass `--ablation with-without`.
  - **No plugin was found for the case**: when the target is a path, a case whose plugin Claude Code couldn't locate
    also runs one arm by default.
- A progress line prints as each run finishes, with that run's score and each grader's verdict. When the suite
  finishes you see a summary table, followed by where the report went:
  [plugin-evals › Create your first eval suite](https://code.claude.com/docs/en/plugin-evals#create-your-first-eval-suite)

  ```text
  CASE        WITH  W/OUT Δ      RUNS COST    NOTES
  first-case  1.00  0.33  +0.67  6    $0.41

  1 case(s) · mean Δ +0.67 · 74s · $0.41
  Report: /Users/you/my-plugin/evals/results/2026-09-10T17-02-11-482Z/report.html
  Published: https://claude.ai/... · keep local next time with --no-publish
  ```

- `WITH` is the case's score with your plugin loaded, `W/OUT` is the score without it, and a positive `Δ` means the
  plugin raised the score. `COST` is a list-price estimate of the model calls, and `NOTES` shows the highest-weight
  failing grader's explanation, or the run's error, from the with-arm.
  [plugin-evals › Create your first eval suite](https://code.claude.com/docs/en/plugin-evals#create-your-first-eval-suite)
- To iterate on one case with fewer runs, run a single arm once:
  `claude plugin eval . --case <case-name> --runs 1 --ablation none`, where `<case-name>` is one of the directory
  names under `evals/`. A single run is noisy, so confirm any change at the default three runs before you trust it.
  With one arm the table shows `SCORE` and `PASS%` columns instead of `WITH`, `W/OUT`, and `Δ`.
  [plugin-evals › Create your first eval suite](https://code.claude.com/docs/en/plugin-evals#create-your-first-eval-suite)

## `claude plugin eval init`

- `claude plugin eval init [name] [options]` creates an eval suite for the plugin in the current directory. Run it
  from the plugin's root folder, the directory that holds `.claude-plugin/plugin.json` or the skill's `SKILL.md`. To
  scaffold the suite in another directory on purpose, pass `--eval-dir`.
  [plugins/cli-reference › plugin eval init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-eval-init)
- In a terminal, the command opens an interactive Claude Code session for an authoring interview, in which Claude:
  [plugins/cli-reference › plugin eval init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-eval-init)
  1. Reads the plugin
  2. Asks you what it should do well
  3. Proposes cases and graders
  4. Writes the case files
  5. Runs the cases and reviews the grades with you to check that the graders score the way you would
- In that session, Claude proposes prompts that should and shouldn't trigger the plugin, runs the graders once as a
  trial, and writes one case directory per prompt under `evals/`, each named after its prompt. When Claude tells you
  the suite is ready, exit that session with `/exit` or Ctrl+D.
  [plugin-evals › Create your first eval suite](https://code.claude.com/docs/en/plugin-evals#create-your-first-eval-suite)
- If Claude Code doesn't already trust the directory, `claude plugin eval init` first asks
  `Trust this plugin directory?`.
  [plugin-evals › Create your first eval suite](https://code.claude.com/docs/en/plugin-evals#create-your-first-eval-suite)
- With `--bare`, or without a terminal, the command writes a blank single-case template instead. When Claude runs the
  command from inside a Claude Code session, the command prints the interview instructions for that session to follow
  rather than writing a template.
  [plugins/cli-reference › plugin eval init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-eval-init)
- If you already have a Claude Code session open at the plugin root, you can ask Claude there to run
  `claude plugin eval init`. Claude runs the command and then asks you the same questions in that conversation.
  [plugin-evals › Create your first eval suite](https://code.claude.com/docs/en/plugin-evals#create-your-first-eval-suite)
- The optional `name` is a case name. It's required with `--bare` or without a terminal, because the command writes
  the blank template for that case. A case name starts with a letter or digit and contains only letters, digits, `.`,
  `_`, and `-`. On every platform, the command also refuses names that Windows can't store, such as `con` or a name
  ending in `.`.
  [plugins/cli-reference › plugin eval init](https://code.claude.com/docs/en/plugins/cli-reference#plugin-eval-init)

  | Option | Description | Default |
  | :- | :- | :- |
  | `--bare` | Write a blank `prompt.md` and `graders/criteria.md` for `<name>` instead of running the interview | |
  | `-i, --interactive` | Require the interview. Fails without a terminal instead of writing a template | |
  | `--eval-dir <dir>` | Directory below the current directory to write cases into | The manifest's `experimental.evals`, else `evals` |

- `claude plugin eval init --bare first-case` writes a case named `first-case` with a placeholder `prompt.md` and one
  placeholder grader, `graders/criteria.md`, and runs nothing.
  [plugin-evals › Write a case manually](https://code.claude.com/docs/en/plugin-evals#write-a-case-manually)

## Suite layout

- An eval suite lives in a directory called `evals/` inside your plugin. Each case is its own subdirectory with a
  prompt and one or more graders. The prompt is something a person using your plugin might type.
  [plugin-evals › How an eval run works](https://code.claude.com/docs/en/plugin-evals#how-an-eval-run-works)
- A case is a directory under the plugin's eval directory that contains a `prompt.md`, a `case.yaml`, or both. To
  group cases, nest them under a directory that isn't itself a case; anything inside a case directory, such as
  `graders/` and fixture files, belongs to that case.
  [plugin-evals › Write and refine cases](https://code.claude.com/docs/en/plugin-evals#write-and-refine-cases)
- Give each case at least one grader, as a `graders/<name>.md` file or a `graders:` entry in `case.yaml`. A case
  without one fails to load with an `invalid case.yaml` error that names `graders`.
  [plugin-evals › Eval suite reference](https://code.claude.com/docs/en/plugin-evals#eval-suite-reference)
- This tree shows every file `claude plugin eval` reads or writes in the eval directory:
  [plugin-evals › Eval suite reference](https://code.claude.com/docs/en/plugin-evals#eval-suite-reference)

  ```text
  evals/
  ├── <case>/                        # one directory per case; nest under a non-case directory to group
  │   ├── prompt.md                  # frontmatter: case and run fields; body: the prompt
  │   ├── case.yaml                  # optional: context.* fields, or the whole case in one file
  │   ├── graders/
  │   │   └── <name>.md              # one grader per file; frontmatter: type and options; body: rubric
  │   ├── mocks/                     # optional: mocks for this case only, same layout as below
  │   └── <fixtures, scripts, transcripts referenced by case.yaml>
  ├── mocks/                         # optional: suite-wide MCP mocks
  │   ├── <server>/
  │   │   ├── <tool>.md              # one mocked tool; body: the tool result
  │   │   ├── _server.md             # optional: one agent that answers several tools
  │   │   ├── _tools.json            # optional: saved tools/list response for real descriptions and schemas
  │   │   └── fixtures/              # files inserted with {{file:fixtures/...}}
  │   └── .replay/<server>/          # adopted agent-mock recordings, answered without a model call
  └── results/<timestamp>/           # written by each run; add results/ to .gitignore
      ├── aggregate-result.json
      ├── report.html
      └── mock-recordings/           # agent-mock answers from clean runs, with ADOPT.txt
  ```

- To keep the suite in a directory other than `evals/`, such as when another tool already uses that name:
  [plugin-evals › Use a different eval directory](https://code.claude.com/docs/en/plugin-evals#use-a-different-eval-directory)
  - **In `plugin.json`**: add `"experimental": { "evals": "quality/evals" }`, so every run and every collaborator
    uses it.
  - **On the command line**: pass `--eval-dir quality/evals` to both `claude plugin eval` and
    `claude plugin eval init`, for a single run.
- If you set both, the flag's directory is used. Give a relative path of plain directory names such as `qa` or
  `quality/evals`. An absolute path or one containing `..` isn't accepted: as a flag value it's an error, while an
  unusable manifest value prints a `Warning:` line and the run uses `evals/` instead. Cases, results, and `init`
  output all move to that directory.
  [plugin-evals › Use a different eval directory](https://code.claude.com/docs/en/plugin-evals#use-a-different-eval-directory)

## `prompt.md`

- In `prompt.md` you write the message Claude receives in each run, and set the run's limits and the tools the case
  may use in its frontmatter.
  [plugin-evals › Write a case manually](https://code.claude.com/docs/en/plugin-evals#write-a-case-manually)
- Claude receives the body exactly as you wrote it. `@path` mentions in it aren't expanded into file attachments, so
  if Claude needs to read a file, grant a tool for it in `allowed_tools`.
  [plugin-evals › Set run limits and tools in prompt.md](https://code.claude.com/docs/en/plugin-evals#set-run-limits-and-tools-in-prompt-md)
- Each run starts in an empty working directory, so put whatever the task needs in the prompt itself, or set up the
  workspace with a `case.yaml` first.
  [plugin-evals › Write a case manually](https://code.claude.com/docs/en/plugin-evals#write-a-case-manually)
- `prompt.md` frontmatter accepts these fields. An unknown key is an error:
  [plugin-evals › prompt.md frontmatter](https://code.claude.com/docs/en/plugin-evals#prompt-md-fields)

  | Field | Default | Purpose |
  | :- | :- | :- |
  | `schema_version` | `"1.1"`, set for you | Case format version. Cases written as `prompt.md` get it automatically, so you rarely set it |
  | `name` | The directory name | Case name. `--case` globs match it and the report keys on it |
  | `description` | | For humans. Not used at run time |
  | `tags` | `[]` | Labels for `--tag` filtering. A case runs if any of its tags matches |
  | `plugins` | The nearest enclosing plugin | Plugin directories under test, relative to the case directory. Set `plugins: ["../.."]` when auto-detection doesn't find your plugin; see [the plugin didn't load](https://code.claude.com/docs/en/plugin-evals#the-baseline-arm-shows-no-plugin-or-delta-is-zero) |
  | `runs` | `3` | Runs per arm, 1 to 50. `--runs` overrides it |
  | `expected_outcome` | | For humans. Not used at run time |
  | `model` | The child session's default | Model for the agent under test. `--model` overrides it |
  | `max_turns` | `10` | Turn cap, up to 200. Hitting it is recorded as a run error and usually lowers the score, so set it generously |
  | `timeout_seconds` | `300` | Wall-clock cap per run, up to 3600 |
  | `allowed_tools` | `[]` | Tools the case wants, such as `[Read, Glob, Grep, Skill]`. See [Grant tools](https://code.claude.com/docs/en/plugin-evals#grant-tools) |
  | `disallowed_tools` | | Exact built-in tool names to [remove from this case](https://code.claude.com/docs/en/plugin-evals#disallow-tools), such as `[Agent, TaskStop]` |
  | `append_system_prompt` | | Text appended to the child session's system prompt |
  | `env` | `{}` | Extra environment variables for the child session. Keys must match `EVAL_[A-Z0-9_]*`; any other key fails the run. The run inherits only an allowlist from your shell: basics such as `PATH` and locale, proxy and certificate settings, the variables that select and authenticate your model provider, most `ANTHROPIC_*` and `CLAUDE_CODE_*` configuration, and `EVAL_*`. To pass the plugin anything else, such as a toolchain setting, export it as an `EVAL_*` variable |

## `case.yaml`, fixtures and history

- `case.yaml` is an alternative or companion to `prompt.md`: it describes a case in YAML and adds the fields that
  point at other files. It requires `schema_version: "1.1"` and `name`.
  [plugin-evals › case.yaml fields](https://code.claude.com/docs/en/plugin-evals#case-yaml-fields)
- In `case.yaml`, the `prompt.md` fields `description`, `tags`, `plugins`, `runs`, and `expected_outcome` go at the
  top level; `model`, `max_turns`, `timeout_seconds`, `allowed_tools`, `disallowed_tools`, `append_system_prompt`, and
  `env` go under `execution:`.
  [plugin-evals › case.yaml fields](https://code.claude.com/docs/en/plugin-evals#case-yaml-fields)
- When both files exist, `prompt.md` frontmatter overrides the matching `case.yaml` fields other than
  `disallowed_tools`, where the two lists combine. The `prompt.md` body is the prompt, and `graders/*.md` are added
  after any graders listed in `case.yaml`.
  [plugin-evals › case.yaml fields](https://code.claude.com/docs/en/plugin-evals#case-yaml-fields)
- These fields exist only in `case.yaml`:
  [plugin-evals › case.yaml fields](https://code.claude.com/docs/en/plugin-evals#case-yaml-fields)

  | Field | Purpose |
  | :- | :- |
  | `context.scaffold_script` | A Bash script in the case directory that runs in the empty workspace before Claude starts, to create fixture files or a git repository. It runs only when you pass [`--scaffold`](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml), with a minimal environment and a 120-second limit, and a non-zero exit fails the run |
  | `context.history_file` | A `.jsonl` transcript in the case directory to resume. The case's prompt becomes the next user turn |
  | `context.add_dirs` | Directories inside the case directory that Claude may read during the run, granted read-only |
  | `execution.prompt` | The prompt, when you keep the whole case in `case.yaml` and omit `prompt.md` |
  | `graders` | A list of graders, each with a `name` plus the same keys a `graders/*.md` file takes in frontmatter. For `llm` graders, put the rubric in `criteria` |

- This `case.yaml` seeds a workspace from a script and lets Claude read fixtures from a `resources/` directory:
  [plugin-evals › Seed the workspace or conversation](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml)

  ```yaml
  schema_version: "1.1"
  name: changelog-from-diff
  tags: [smoke]
  context:
    scaffold_script: fixture.sh
    add_dirs: [resources]
  ```

- A scaffold script runs as you, outside the agent's sandbox, and only when you pass `--scaffold`, so pass that flag
  only for suites you or your organization wrote.
  [plugin-evals › Seed the workspace or conversation](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml)
- A scaffold script starts in the empty workspace with a small fixed environment: your shell's `PATH`, `HOME` set to
  the run's temporary home directory, `TMPDIR`, and a few constants such as `TERM=dumb`. Nothing else from your shell
  reaches it, and neither do the case's `EVAL_*` variables.
  [plugin-evals › Seed the workspace or conversation](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml)
- If the script exits non-zero or runs longer than 120 seconds, that run scores 0 with a `scaffold failed` error. Use
  the script for files and git state only, since project configuration it writes isn't loaded.
  [plugin-evals › Seed the workspace or conversation](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml)
- When the target is a path, a `context.history_file` case runs without a baseline arm by default.
  [plugin-evals › Seed the workspace or conversation](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml)

## Graders

- Each file under `graders/` is one check applied after the run. Every grader file takes these keys in frontmatter,
  plus the options for its type. The grader's name is the filename without `.md`:
  [plugin-evals › Grader frontmatter](https://code.claude.com/docs/en/plugin-evals#grader-frontmatter)

  | Key | Default | Purpose |
  | :- | :- | :- |
  | `type` | required | One of the [grader types](https://code.claude.com/docs/en/plugin-evals#grader-types) |
  | `weight` | `1` | Relative weight in the run's score. Any positive number |
  | `arm` | unset | `with-only` excludes the grader from scoring in a [two-arm run](https://code.claude.com/docs/en/plugin-evals#compare-against-a-no-plugin-baseline); `both` forces a grader Claude Code would otherwise exclude to be scored in both arms |

- Of the six types, `regex`, `tool_used`, `tool_order`, and `file_exists` are computed from the transcript and files
  and cost nothing, while `llm` and `baseline` call a judge model and add to the run's cost. There are no custom-code
  graders.
  [plugin-evals › Choose and weight graders](https://code.claude.com/docs/en/plugin-evals#grade-the-result)
- Each grader type lists its options and when it passes:
  [plugin-evals › Grader types](https://code.claude.com/docs/en/plugin-evals#grader-types)

  | Type | Options | Passes when |
  | :- | :- | :- |
  | `regex` | `pattern`, `flags`, `match`, `target` | The JavaScript regex `pattern` is found in the target. Set `match: not_contains` to require absence or `match: "count:N"` to require exactly N matches. Put case-insensitivity in `flags: i`; inline `(?i)` isn't supported |
  | `tool_used` | `tool`, `input_match`, `min`, `max` | The number of calls to `tool` whose JSON-encoded input matches the optional `input_match` regex is between `min`, default 1, and `max`, default unlimited. To assert a tool was never called, set both `min: 0` and `max: 0` |
  | `tool_order` | `before`, `after` | Both tools were called and the first matching `before` call precedes the first matching `after` call. Each is a tool name or `{ tool, input_match }` |
  | `file_exists` | `path`, `exists` | A file that Claude created matches the `path` glob, or none does with `exists: false`. Only files created during the run count |
  | `llm` | `criteria`, `focus` | A judge model votes PASS on the rubric in at least two of three votes. In the `.md` layout the file body is the criteria |
  | `baseline` | `baseline_file`, `criteria` | A judge finds the run satisfies the criteria at least as well as the reference transcript at `baseline_file`, a `.jsonl` in the case directory |

- `regex` graders take a `target` and `llm` graders take a `focus`. Both accept the same values:
  [plugin-evals › What a grader can look at](https://code.claude.com/docs/en/plugin-evals#what-a-grader-can-look-at)

  | Value | What the grader sees |
  | :- | :- |
  | `last_message` | Claude's final response text. This is the default |
  | `trace` | The session as JSON, one message per line. A `regex` grader sees every message; an `llm` judge sees the first 12 and the last 12. Quotes and newlines inside it are JSON-escaped, so a regex matches `\"` rather than `"` |
  | `files` | The list of paths Claude created during the run, one per line. Not their contents, and not files that a scaffold created or that Claude only modified |
  | `{ source: file, path: <path> }` | The contents of one file in the workspace after the run. Use this to grade what the plugin produced. A PNG, JPEG, GIF, or WebP file is shown to an `llm` judge as an image. An `llm` judge refuses other binary files such as `.pptx` or PDF; render them to an image or write them out as text and grade that |
  | `mock_calls` | Each call Claude made to a [mocked MCP tool](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers), with its input and the mock's answer |

- For an `llm` grader, write the rubric for the judge model as concrete PASS and FAIL conditions:
  [plugin-evals › Write a case manually](https://code.claude.com/docs/en/plugin-evals#write-a-case-manually)

  ```markdown
  ---
  type: llm
  ---

  PASS if <what a correct response contains>.
  FAIL if <what a wrong or missing response looks like>.
  ```

- By default, the judge for `llm` and `baseline` graders is the model Claude Code uses for background tasks. Pass
  `--judge-model sonnet` or a full model ID to choose the judge yourself.
  [plugin-evals › Choose and weight graders](https://code.claude.com/docs/en/plugin-evals#grade-the-result)
- An `llm` grader asks a model for a verdict, so its answer can differ between runs, and it differs more the longer
  the text it has to read. These habits keep a suite's scores steady enough to trust:
  [plugin-evals › Choose graders that give a stable signal](https://code.claude.com/docs/en/plugin-evals#choose-graders-that-give-a-stable-signal)
  - For long output such as a generated file, grade it with a `regex` grader over the file's contents, which checks
    the whole file the same way every time. Keep `llm` graders for short outputs.
  - Give each case one grader on the result, such as the final message or a produced file, and one on the steps Claude
    took to produce it, such as `tool_used` or `tool_order`. Together they tell you both whether the answer was right
    and whether your plugin produced it.
  - To check that a build or test passed inside the run, have the prompt ask Claude to run it and write the outcome to
    a file, grade that file, and assert the command ran with a `tool_used` grader whose `input_match` names the
    command.
- A grader that is excluded from the score by design in a two-arm run has a `scored` field of `false`, and can show
  `passed: false` under a run that scored 1.0.
  [plugin-evals › A grader shows passed: false under a run that scored 1.0](https://code.claude.com/docs/en/plugin-evals#a-grader-shows-passed-false-under-a-run-that-scored-1-0)

## MCP mocks

- You can evaluate a plugin whose skills call MCP tools without the real service behind them. Put one Markdown file
  per tool under `evals/mocks/<server>/<tool>.md` for the whole suite, or under a case's own `mocks/` directory for
  one case, where `<server>` is the server's name in your plugin's MCP configuration.
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
- By default, Claude Code registers substitute servers under your plugin's server names. On a substitute, tools with a
  mock file answer from it and are allowed without an `--allow-tools` grant, and a tool with no mock file isn't
  available to Claude. Substitutes don't sandbox the plugin, which runs as you.
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
- A substitute with no mocks appears in the case's `mocked:` progress line as
  `plugin_<plugin>_<server>[not started: no mock]`.
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
- The file's body is what the tool returns to Claude. This mock substitutes for a `create_issue` tool on a server
  named `tracker`, checks the input Claude sends, and echoes the title back, saved as
  `evals/mocks/tracker/create_issue.md`:
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)

  ```markdown
  ---
  expect:
    title: string
    priority: [low, medium, high]
  ---

  Created issue #4821: {{input.title}}
  ```

- In the body, insert fields from the call's input with `{{input.<field>}}`, and the contents of a fixture file beside
  the mock with `{{file:fixtures/{input.<field>}.json}}`.
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
- A mock file's frontmatter accepts these keys:
  [plugin-evals › Mock files](https://code.claude.com/docs/en/plugin-evals#mock-files)

  | Key | Default | Purpose |
  | :- | :- | :- |
  | `type` | `fixed` | `fixed` returns the body as written. `agent` treats the body as instructions for the [judge model](https://code.claude.com/docs/en/plugin-evals#command-options), which acts as the server for the run and sees earlier calls as history |
  | `expect` | unset | A map from dotted input paths to a type name such as `string`, `number`, `boolean`, `array`, or `object`, a [`/regex/`](https://code.claude.com/docs/en/plugin-evals#expect-patterns), a literal, or a list of allowed literals. A call that violates it aborts the run with score 0 and is reported as `aborted` with the server, tool, and reason |
  | `error` | `false` | `fixed` only. Return the body as a tool error |
  | `abort_when` | unset | `agent` only. Prose listing the only conditions under which the agent may abort the run |

- Because a call that violates `expect:` aborts the run with score 0 and records why, a case can assert what your
  plugin asked the server to do.
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
- Two optional files sit beside the tool files in a server's directory:
  [plugin-evals › Mock files](https://code.claude.com/docs/en/plugin-evals#mock-files)
  - **`_server.md`**: a single `type: agent` mock that answers several tools, listed in its `tools:` frontmatter key.
    A `<tool>.md` for the same tool takes precedence. An `expect:` guard here is a load error unless `tools:` lists a
    single tool, so put the guard on the individual `<tool>.md` instead.
  - **`_tools.json`**: a saved `tools/list` response from the real server, so mocked tools carry their real
    descriptions and input schemas instead of a permissive placeholder.
- A case's own `mocks/` directory uses the same layout and overrides the suite's mocks file by file.
  [plugin-evals › Mock files](https://code.claude.com/docs/en/plugin-evals#mock-files)
- A `/regex/` value in `expect:` uses a small dialect that Claude Code checks when it loads the suite:
  [plugin-evals › Regex patterns in expect](https://code.claude.com/docs/en/plugin-evals#expect-patterns)
  - Literal characters, `.`, escapes such as `\d`, and character classes such as `[a-z]`
  - The quantifiers `*`, `+`, `?`, and the `{m,n}` forms, each on a single character, escape, or class
  - An optional `^` at the start and `$` at the end
  - The flags `i` and `s` only
- A pattern outside the dialect, such as one with a group, alternation, a backreference, lookaround, or another flag,
  stops the case from loading: the case scores 0 and its error names the pattern. To allow several exact values, write
  a list of literals instead of an alternation.
  [plugin-evals › Regex patterns in expect](https://code.claude.com/docs/en/plugin-evals#expect-patterns)
- Each `expect:` pattern checks values only up to a maximum length, and a longer value counts as a violation.
  Quantifiers can lower that length, and a leading `^` raises it, so anchor patterns with `^` and keep quantifiers few.
  [plugin-evals › Regex patterns in expect](https://code.claude.com/docs/en/plugin-evals#expect-patterns)
- To grade the calls themselves, point a grader at `target: mock_calls`.
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
- Every `type: agent` mock in a run draws on one call budget of four times the case's `max_turns`, which is 40 calls
  at the default of 10. Calls answered from `.replay/` recordings count too, and the case's `mock budget` progress
  line prints the budget. A call past it aborts the run with score 0 and the reason `mock call budget exceeded`, so
  raise `max_turns` in the case for a skill that makes many calls to agent mocks.
  [plugin-evals › "mock call budget exceeded"](https://code.claude.com/docs/en/plugin-evals#mock-call-budget-exceeded)
- A `type: agent` mock answers with a call to the `--judge-model`, so its output varies between runs and changes if
  you change the judge. When a run completes without an error or abort, Claude Code saves each answer an agent mock
  gave under the results directory in `mock-recordings/`.
  [plugin-evals › Replay agent mock answers](https://code.claude.com/docs/en/plugin-evals#replay-agent-mock-answers)
- Open `ADOPT.txt` there to see each recording and the `.replay/<server>/` directory to copy it into, beside the mock
  that produced it. After you copy a recording there, later runs answer the identical call from it with no model call.
  Commit `mocks/.replay/` with the rest of `mocks/` so CI runs are repeatable.
  [plugin-evals › Replay agent mock answers](https://code.claude.com/docs/en/plugin-evals#replay-agent-mock-answers)
- To run against the plugin's real MCP servers instead, pass one of these flags. Either way those processes run as
  you, outside the run's sandbox, and their tools need an `--allow-tools` grant:
  [plugin-evals › Mock MCP servers](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers)
  - **`--allow-real-servers`**: start the real process for each server you haven't mocked, and keep answering mocked
    tools from their files
  - **`--mocks off`**: ignore `mocks/` entirely and start every server the plugin declares

## Targets and command options

- `claude plugin eval [target] [options]` takes one optional target:
  [plugin-evals › Choose what to evaluate](https://code.claude.com/docs/en/plugin-evals#choose-what-to-evaluate)

  | Target | What runs |
  | :- | :- |
  | A plugin's root directory, such as `.` | Every case under its eval directory, with that plugin loaded |
  | A single `prompt.md` or `case.yaml` file | That case, with its enclosing plugin loaded |
  | An installed plugin by name, `name` or `name@marketplace` | The plugin and the cases in its eval directory, read [in place or from the installed copy](https://code.claude.com/docs/en/plugins/loading#in-place-and-copied-plugins). Results are written under `./evals/results/` in your current directory, or `./<dir>/results/` with `--eval-dir` |
  | `name@skills-dir` | The same, for a [skills-directory plugin](https://code.claude.com/docs/en/plugins/loading#plugins-shared-through-a-repository) |
  | `name@inline` | Every case of a plugin folder that you load with [`--plugin-dir`](https://code.claude.com/docs/en/cli-reference#cli-flags). Use the name in the plugin's `plugin.json`, as in `claude --plugin-dir ./src plugin eval my-plugin@inline` |
  | Omitted | The current directory as a path |

- Add `--case <glob>` to filter by case name and `--tag <tag>` to keep cases with any of the given tags.
  [plugin-evals › Choose what to evaluate](https://code.claude.com/docs/en/plugin-evals#choose-what-to-evaluate)
- Put the target before `--tag`, `--allow-tools`, `--disallow-tools`, and `--json`. The first three take a list and
  `--json` takes an optional path, so each of them reads a target that follows as its own value: a tag, a tool name, or
  the JSON output path.
  [plugins/cli-reference › plugin eval](https://code.claude.com/docs/en/plugins/cli-reference#plugin-eval)
- This table covers the options for run count, models, scoring, cost, tool grants, mocks, and output. Run
  `claude plugin eval --help` for the complete list, which also includes `--case`, `--tag`, `--eval-dir`,
  `--no-scaffold`, `--report`, and `--verbose`.
  [plugin-evals › Command options](https://code.claude.com/docs/en/plugin-evals#command-options)

  | Option | Default | Effect |
  | :- | :- | :- |
  | `--runs <n>` | Each case's `runs`, else 3 | Runs per case per arm |
  | `-j`, `--concurrency <n>` | `1` | Run up to this many agent runs at once, from 1 to 8. They share your account's rate limit, so this shortens wall-clock time rather than raising throughput past that limit. Results keep case order |
  | `--model <model>` | Each case's `model`, else `ANTHROPIC_MODEL` if set, else Claude Code's default | Model for the agent under test. Pin it in CI so a model rollout isn't mistaken for a plugin regression |
  | `--judge-model <model>` | The model for [background tasks](https://code.claude.com/docs/en/plugin-evals#grade-the-result) | Model for `llm` and `baseline` graders |
  | `--ablation <mode>` | Decided per case; see [Score against the no-plugin baseline](https://code.claude.com/docs/en/plugin-evals#compare-against-a-no-plugin-baseline) | Whether to also run each case without the plugin to measure what it adds. `none` runs one arm; `with-without` adds the no-plugin baseline |
  | `--threshold <0..1>` | `1.0` | A case passes when its with-arm score is at least this. Any case below it makes the command exit 1 |
  | `--max-cost-usd <usd>` | No ceiling | A ceiling on the run's list-price cost estimate, not on plan usage. Checked before each run starts. Once spent, nothing further starts; runs that already started finish, so spend can pass the ceiling by those runs. If any run is left unstarted, the command exits 2 with partial results |
  | `--allow-tools <tools...>` | None | Grant tools beyond the read-only set. See [Grant tools](https://code.claude.com/docs/en/plugin-evals#grant-tools) |
  | `--disallow-tools <tools...>` | None | Remove built-in tools from every case. See [Remove a built-in tool from runs](https://code.claude.com/docs/en/plugin-evals#disallow-tools) |
  | `--scaffold` | Off | Run each case's [`scaffold_script`](https://code.claude.com/docs/en/plugin-evals#add-setup-or-history-with-case-yaml) |
  | `--trust-plugin` | Off | Skip the first-run trust prompt for a plugin whose code and suite you'd run yourself. Pass it in CI so the job is never refused by or left waiting at the prompt. See [What a run can access](https://code.claude.com/docs/en/plugin-evals#security) |
  | `--mocks <mode>` | `record` | `record` answers MCP tool calls from [mocks](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers) and saves agent-mock answers for replay. `off` ignores mocks and starts the plugin's real MCP servers |
  | `--allow-real-servers` | Off | With `--mocks record`, also start the plugin's real MCP servers for servers that have no mock |
  | `--json [path]` | Off | Print the [result document](https://code.claude.com/docs/en/plugin-evals#json-result) to stdout, or write it to a path ending in `.json`. The run is quiet: no progress lines or summary table |
  | `--output-dir <dir>` | `<eval dir>/results/<timestamp>/` | Where `aggregate-result.json` and `report.html` go |
  | `--no-publish` | | Keep the HTML report local. See [HTML report](https://code.claude.com/docs/en/plugin-evals#html-report) |
  | `--publish-report` | | Publish the report even where it would stay local by default, such as a run a Claude Code session started |
  | `--keep-temp` | Off | Keep every run's sandbox directory and print its path, for debugging what Claude produced |

- `--eval-dir <dir>` names the directory below the plugin that holds the cases. Its default is the manifest's
  `experimental.evals`, else `evals`.
  [plugins/cli-reference › plugin eval](https://code.claude.com/docs/en/plugins/cli-reference#plugin-eval)

## Tool grants

- Runs don't stop to ask for permission. If a built-in tool needs a grant you didn't give, Claude Code removes it from
  the session. When a case asked for a tool you didn't grant, the progress output lists it as `not granted`.
  [plugin-evals › Grant tools](https://code.claude.com/docs/en/plugin-evals#grant-tools)
- Claude Code pre-approves these tools without a grant:
  [plugin-evals › Grant tools](https://code.claude.com/docs/en/plugin-evals#grant-tools)
  - The read-only tools the case lists in its `allowed_tools` field, from `Read`, `Glob`, `Grep`, `Skill`, `Agent`,
    `TodoWrite`, and the task tools `TaskCreate`, `TaskGet`, `TaskList`, `TaskUpdate`, and `TaskStop`
  - Mocked MCP tools
- To let cases use `Bash`, `Write`, `Edit`, `WebFetch`, or `WebSearch`, grant them with `--allow-tools`, which applies
  to every case in the run. This example grants `Write`, `Edit`, and shell commands that start with `npm test`:
  [plugin-evals › Grant tools](https://code.claude.com/docs/en/plugin-evals#grant-tools)

  ```bash
  claude plugin eval . --allow-tools Write Edit "Bash(npm test *)"
  ```

- A case's `scaffold_script` runs only when you pass `--scaffold` for that run. A case's `allowed_tools` field can't
  widen that, or the tools you grant with `--allow-tools`.
  [plugin-evals › Opt in to scaffold scripts and extra tools](https://code.claude.com/docs/en/plugin-evals#opt-in-to-scaffold-scripts-and-extra-tools)
- To let Claude call your plugin's real MCP servers, do both of these:
  [plugin-evals › Grant tools](https://code.claude.com/docs/en/plugin-evals#grant-tools)
  - Pass `--allow-real-servers` to start the servers that have no mock files, or `--mocks off` to start all of them.
  - Grant their tools by name, in the form `mcp__plugin_<plugin>_<server>__<tool>`, such as
    `--allow-tools "mcp__plugin_my-plugin_github__*"`.
- To pre-approve reads under a folder such as `/data`, grant a `Read` rule with a leading `//`, as in
  `--allow-tools "Read(//data/**)"`. On native Windows, the same grant for `C:\data` is `Read(//c/data/**)`. Listing
  `Read`, `Glob`, or `Grep` alone doesn't pre-approve every path on your machine.
  [plugin-evals › Pre-approve reads from another path](https://code.claude.com/docs/en/plugin-evals#pre-approve-reads-from-another-path)
- When you grant `Bash` in any form, every command runs under Claude Code's OS-level sandbox. Writes are confined to
  the run's workspace, your home directory and Claude Code configuration are unreadable, and network access is limited
  to domains you grant with `--allow-tools "WebFetch(domain:example.com)"`.
  [plugin-evals › Shell grants need a sandbox](https://code.claude.com/docs/en/plugin-evals#shell-grants-need-a-sandbox)
- If you grant Bash or PowerShell on a machine with no sandbox backend, Claude Code refuses each run rather than
  running it unconfined, and the case shows a run error and usually scores 0. Native Windows has no backend, so run
  shell-granting suites under WSL2; on Linux, install `bubblewrap` and `socat` first.
  [plugin-evals › Shell grants need a sandbox](https://code.claude.com/docs/en/plugin-evals#shell-grants-need-a-sandbox)
- When shell-granting runs are refused on a machine your organization manages, a `sandbox` key in its managed settings
  can be the cause. The error begins:
  [plugin-evals › Shell grants refused on a managed machine](https://code.claude.com/docs/en/plugin-evals#shell-grants-refused-on-a-managed-machine)

  ```text
  A shell tool (Bash or PowerShell) was granted but this machine cannot confine it (no sandbox backend on this platform, or it is not installed)
  ```

- When a managed key is the cause, the message ends with `this machine's managed settings:` and the key, which the
  per-run progress line cuts off. Ask your administrator whether that setting can change for your machine, or drop the
  shell grant from that run.
  [plugin-evals › Shell grants refused on a managed machine](https://code.claude.com/docs/en/plugin-evals#shell-grants-refused-on-a-managed-machine)
  - **Without `--json`**: read it from the summary table's `NOTES` column, as in `sandbox.enabled is false`
  - **Under `--json`**: read it from the JSON result, in the run's `error` field
- To remove a built-in tool from every case, pass its exact name to `--disallow-tools`. For one case, list the name in
  that case's `disallowed_tools` field. If you only omit `Agent` from `allowed_tools`, Claude can still call it.
  [plugin-evals › Remove a built-in tool from runs](https://code.claude.com/docs/en/plugin-evals#disallow-tools)
- `claude plugin eval . --disallow-tools Agent TaskStop` removes `Agent` and `TaskStop` from every case. The output
  lists both tools after `Removed from Claude's tools in every case`.
  [plugin-evals › Remove a built-in tool from runs](https://code.claude.com/docs/en/plugin-evals#disallow-tools)

## Trust and what a run can access

- `claude plugin eval` loads the target plugin's skills, hooks, and agents and runs its eval suite on your machine, as
  you. Pointing it at a plugin is the same trust decision as `claude --plugin-dir`, so only evaluate plugins you trust.
  [plugin-evals › What a run can access](https://code.claude.com/docs/en/plugin-evals#security)
- The isolation of a run limits what the agent under test can reach; it isn't a boundary against the plugin's own
  code, and a suite that passes says nothing about whether the plugin is safe.
  [plugin-evals › What a run can access](https://code.claude.com/docs/en/plugin-evals#security)
- When you run `claude plugin eval` against a directory you haven't trusted yet, Claude Code asks
  `Trust this plugin directory?` before it loads anything from it. If you answer yes inside a git repository, you
  trust the whole repository, for interactive sessions too.
  [plugin-evals › Trust the plugin directory](https://code.claude.com/docs/en/plugin-evals#trust-the-plugin-directory)
- Claude Code skips the trust prompt in these cases:
  [plugin-evals › Trust the plugin directory](https://code.claude.com/docs/en/plugin-evals#trust-the-plugin-directory)
  - You already trusted the directory, at this prompt or in an interactive `claude` session
  - You pass the name of an installed plugin or a skills-directory plugin as the target
  - You pass `--trust-plugin`, which is only for a plugin you'd run on your own machine
- Otherwise, when stdin or stdout isn't a terminal, or under `--json`, Claude Code can't ask and the command exits 1.
  [plugin-evals › Trust the plugin directory](https://code.claude.com/docs/en/plugin-evals#trust-the-plugin-directory)
- If someone else wrote any part of the plugin, or you start its real MCP servers, treat its scores as advisory. Hooks
  and servers run outside the agent's sandbox and could modify the files the graders read.
  [plugin-evals › Trust the plugin directory](https://code.claude.com/docs/en/plugin-evals#trust-the-plugin-directory)

## Isolation

- Each run gets a temporary home directory, working directory, and Claude Code configuration, and the agent under test
  runs there as a `claude -p` child process with your plugin loaded.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
- **Personal and project Claude Code configuration files don't load.** Ship any skills, agents, hooks, or MCP servers a
  case depends on in the plugin under test, since a `scaffold_script` can supply only files and git state.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
  - **Personal**: your hooks, MCP servers, other installed plugins, memory, and skills are absent, as are your user
    settings file and `CLAUDE.md` files.
  - **Project**: no `.mcp.json` loads from above the workspace or inside it, even one a `scaffold_script` wrote, and
    the same holds for a `.claude/` directory or `CLAUDE.md`. Directories in `add_dirs` grant read access only.
- **Most of your shell environment is withheld.** Only the allowlist in the `env` row of the `prompt.md` frontmatter
  table and `EVAL_*` variables reach the run.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
- **Managed policy can still restrict a run.** Restrictions in managed settings an administrator deployed to the
  machine apply inside a run, so results on a managed machine can differ from an unmanaged one by that policy.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
- **The Artifact tool is off.** A skill that publishes an artifact can be graded only on what it produces before that
  step.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
- **The case definitions are hidden from the agent.** A run can't read the eval directory, so Claude can't see the
  case's prompt, its graders, or sibling cases.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
- **No network sandbox outside shell commands.** Shell commands you grant run under the sandbox's network rules. A
  `WebFetch(domain:…)` grant reaches that domain directly, and the plugin's own hooks and real MCP servers can reach
  any host.
  [plugin-evals › How runs are isolated](https://code.claude.com/docs/en/plugin-evals#how-runs-are-isolated)
- For each run, Claude Code switches off git hooks, credential helpers, and other programs a repository's git
  configuration can start. It does so through environment configuration that git reads only from version 2.31.
  [plugin-evals › "is too old for claude plugin eval"](https://code.claude.com/docs/en/plugin-evals#git-is-too-old-for-claude-plugin-eval)

## CI and exit codes

- In your CI job, run the suite with `--json` to write the result for archiving, and fail the build on the exit code.
  Pass `--trust-plugin` so the job never waits at the first-run trust prompt, pin both models so scores are comparable
  over time, keep the report local, and set a cost ceiling as an upper limit:
  [plugin-evals › Run evals in CI](https://code.claude.com/docs/en/plugin-evals#run-evals-in-ci)

  ```bash
  claude plugin eval . \
    --trust-plugin \
    --json results.json \
    --threshold 0.8 \
    --model claude-sonnet-5 \
    --judge-model claude-haiku-4-5 \
    --no-publish \
    --max-cost-usd 20
  ```

- The job's exit code tells you what happened:
  [plugin-evals › Run evals in CI](https://code.claude.com/docs/en/plugin-evals#run-evals-in-ci)

  | Exit code | Meaning |
  | :- | :- |
  | 0 | The suite passed: every case scored at or above `--threshold` and nothing else failed the run |
  | 1 | The suite failed. For example, a case scored below the threshold, a case file failed to load, or a run failed to start or [ended on an API error](https://code.claude.com/docs/en/plugin-evals#runs-ended-on-an-api-error). Other causes include no cases found, no way to ask you to trust the plugin directory, an invalid option, and a failed `--json` write |
  | 2 | Partial run: the `--max-cost-usd` ceiling was hit, or your credential was rejected before or at the first run. `results.json` is still written with `partial: true` and the reason |
  | 130 | Interrupted. Partial results are written |
  | 143 | Terminated, such as by a CI timeout |

- The with-minus-without delta is reported but never changes the exit code, and neither do problems writing or
  publishing the HTML report.
  [plugin-evals › Run evals in CI](https://code.claude.com/docs/en/plugin-evals#run-evals-in-ci)
- To see why a case scored low, run it locally without `--json` so the per-run progress and grader lines print.
  [plugin-evals › Run evals in CI](https://code.claude.com/docs/en/plugin-evals#run-evals-in-ci)
- A CI runner also needs these in place:
  [plugin-evals › Run evals in CI](https://code.claude.com/docs/en/plugin-evals#run-evals-in-ci)
  - **Install and credentials**: a Claude Code install and credentials in the environment such as `ANTHROPIC_API_KEY`
    or your cloud provider's variables.
  - **Trust**: without `--trust-plugin`, a job whose checkout directory Claude Code doesn't already trust needs the
    first-run trust prompt, and a run that can't ask is refused with exit 1.
  - **`init` in CI**: `claude plugin eval init` needs a terminal to ask you its questions; in CI, run
    `claude plugin eval init --bare <name>` to get the blank template.
- To keep costs predictable, give quick every-change suites only graders that don't call a judge, use
  `--ablation none` where you don't need `Δ`, and leave `partial: true` documents and runs with `skippedPaidGraders`
  out of any trend you chart.
  [plugin-evals › Run evals in CI](https://code.claude.com/docs/en/plugin-evals#run-evals-in-ci)

## Results

- Every run with at least one case writes a `results/<timestamp>/` directory inside the eval directory, containing
  `aggregate-result.json` and `report.html`. For a path target that's under the plugin; for a plugin you named, it's
  under your current directory. The summary table, the JSON, and the report all render the same result data.
  [plugin-evals › Read the results](https://code.claude.com/docs/en/plugin-evals#read-the-results)
- `report.html` is a single self-contained file that makes no external requests, so you can attach it to a CI job or
  open it from disk. [plugin-evals › HTML report](https://code.claude.com/docs/en/plugin-evals#html-report)
- In the report:
  [plugin-evals › HTML report](https://code.claude.com/docs/en/plugin-evals#html-report)
  - **The verdict line and tiles**: Suite score is the mean of the per-case with-plugin scores, Ablation Δ is how far
    that is above or below the baseline score, and Cases counts how many met the threshold. Perfect runs is the share
    of with-plugin runs where every grader passed.
  - **Each case card** shows the case's own `Δ` and with-plugin score, with a tick on the bar at the threshold. A case
    whose `Δ` is negative gets a red left edge.
  - **Inside a case**, the with-plugin runs come first and the baseline runs after. Each run lists its graders with a
    pass or fail chip. A failed grader is already expanded with its explanation, and an `llm` grader also shows the
    judge's votes and the evidence it was shown. Graders that don't count toward the score, such as
    `tool_used: Skill`, carry a `plugin-fired indicator` badge.
  - **Prompt and Graders**, below the runs, show the case's prompt and each grader's rubric or pattern.
- If you're signed in with a claude.ai subscription and artifacts are available for your account, Claude Code also
  publishes the report as a private artifact and prints `Published: <url>`. Pass `--no-publish` to keep it local. If
  no `Published:` line appears, such as with API-key authentication, the local file is the report.
  [plugin-evals › HTML report](https://code.claude.com/docs/en/plugin-evals#html-report)
- A run that a Claude Code session started, such as when you ask Claude to run the suite for you, also stays local,
  and its `Report:` line says `kept local`. Add `--publish-report` to that command to publish it.
  [plugin-evals › HTML report](https://code.claude.com/docs/en/plugin-evals#html-report)
- To check results from a CI script, parse `aggregate-result.json` or the `--json` output. Both are the same document,
  with `schemaVersion: 1`. Later Claude Code versions can add fields, so write your script to ignore any it doesn't
  recognize.
  [plugin-evals › JSON result](https://code.claude.com/docs/en/plugin-evals#json-result)
- These are the fields a gating script usually reads. The document also carries the suite configuration, every grader
  definition, and per-run grader results with explanations and evidence:
  [plugin-evals › JSON result](https://code.claude.com/docs/en/plugin-evals#json-result)

  | Field | Meaning |
  | :- | :- |
  | `partial`, `partialReason` | `true` with `cost_ceiling`, `interrupted`, or `auth_failed` when the suite didn't finish. Leave partial results out of trend charts |
  | `aggregates.overallScore` | Mean case score across the suite |
  | `aggregates.casesPassed`, `aggregates.casesTotal` | Cases at or above `--threshold`, and the total |
  | `aggregates.meanDelta` | Mean `Δ` across cases, under the two-arm mode |
  | `cases[].name` | Case name |
  | `cases[].aggregates.score` | Mean with-arm run score for the case |
  | `cases[].aggregates.delta` | With-arm score minus without-arm score. Omitted when the case ran one arm or the arms aren't comparable |
  | `cases[].arms.with[].error` | `null`, or why a run ended abnormally, such as `timed out after 300s`. Some of these runs are still graded on what they produced. A run that [ended on an API error](https://code.claude.com/docs/en/plugin-evals#runs-ended-on-an-api-error) scores 0 without grading |
  | `cases[].arms.with[].aborted` | Present when a [mock](https://code.claude.com/docs/en/plugin-evals#mock-mcp-servers) stopped the run through `expect:`, `abort_when`, or the [agent-mock call budget](https://code.claude.com/docs/en/plugin-evals#mock-call-budget-exceeded), with `server`, `tool`, and `reason`. The run scores 0 and `error` stays `null` |
  | `cases[].arms.with[].skippedPaidGraders` | `true` when the cost ceiling skipped this run's judge graders, so its score isn't comparable |
  | `costUsd`, `durationSeconds`, `claudeVersion` | Estimated cost at list price including judge calls, wall-clock seconds, and the Claude Code version that ran the suite |

- In the JSON result, the baseline runs are under `cases[].arms.without`.
  [plugin-evals › "Agent type '...' not found" for one of your plugin's agents](https://code.claude.com/docs/en/plugin-evals#”agent-type-’…’-not-found”-for-one-of-your-plugin’s-agents)

## Messages and symptoms

- **`plugin eval is currently in early access`**: run `claude update`, then run the command again in a fresh session.
  [plugin-evals › "plugin eval is currently in early access"](https://code.claude.com/docs/en/plugin-evals#”plugin-eval-is-currently-in-early-access”)
- **`plugin eval is currently unavailable`**: Anthropic has switched the command off server-side. Nothing on your
  machine turns it back on; run `claude update` and try again in a fresh session later.
  [plugin-evals › "plugin eval is currently unavailable"](https://code.claude.com/docs/en/plugin-evals#”plugin-eval-is-currently-unavailable”)
- **`is not a trusted plugin directory, and this run cannot stop to ask you about it`**: this is the first run against
  a directory Claude Code doesn't trust yet, and it can't ask you because stdin or stdout isn't a terminal or you
  passed `--json`. Run `claude plugin eval <dir>` once in a terminal and answer the prompt, or pass `--trust-plugin`
  if you trust the plugin's code and suite.
  [plugin-evals › "is not a trusted plugin directory, and this run cannot stop to ask you about it"](https://code.claude.com/docs/en/plugin-evals#”is-not-a-trusted-plugin-directory-and-this-run-cannot-stop-to-ask-you-about-it”)
- **`is too old for claude plugin eval`**: the `git` on your `PATH` is older than 2.31, so `claude plugin eval`
  stopped before running any case and exited 1 with a message naming your version. An older git ignores the
  configuration that switches off the repository's git hooks and helper programs, so the suite stops rather than
  scoring runs where those programs could execute. Install git 2.31 or later and run the suite again.
  [plugin-evals › "is too old for claude plugin eval"](https://code.claude.com/docs/en/plugin-evals#git-is-too-old-for-claude-plugin-eval)

  ```text
  git 2.30 is too old for claude plugin eval: it ignores the environment configuration (GIT_CONFIG_COUNT, added in git 2.31) that switches off the repository's git hooks and helper programs for the run. Install git 2.31 or newer.
  ```

- **`cannot be evaluated where sessions load it`**: you ran `claude plugin eval` in your shell with the name of a
  plugin installed from a marketplace you added from a local path. No session could load the plugin from that
  marketplace now, so the command refuses with this message and exits with code 1. The sentence after
  `no session could load it now.` names what failed.
  [plugin-evals › "cannot be evaluated where sessions load it"](https://code.claude.com/docs/en/plugin-evals#cannot-be-evaluated-where-sessions-load-it)

  ```text
  Error: formatter@my-marketplace cannot be evaluated where sessions load it: no session could load it now. Its marketplace is a folder whose catalog could not be read, or lists it no more. Check the marketplace with `claude plugin marketplace list`, or pass ./<dir> to evaluate a directory.
  ```

  - Run `claude plugin marketplace list` in your shell and fix what the message names. For example, restore the
    marketplace directory or put the plugin's entry back in its catalog.
  - To evaluate the plugin's source without the marketplace, pass its directory as the target, such as
    `claude plugin eval ./plugins/formatter`.
- **`No eval cases found`**: no `<case>/prompt.md` or `<case>/case.yaml` exists beneath the eval directory in effect,
  or your `--case` and `--tag` filters matched no case. Run from the plugin root, or run `claude plugin eval init` to
  create a suite.
  [plugin-evals › "No eval cases found"](https://code.claude.com/docs/en/plugin-evals#”no-eval-cases-found”)
- **The summary has no `W/OUT` column, or a case fails with "ablation requested but no plugin resolved"**: the usual
  cause is that no plugin was found for the case. Add `plugins: ["../.."]` to the case, giving the path from the case
  directory to the plugin directory. If every case resumes a transcript through `context.history_file`, the missing
  column is expected instead, because those cases run one arm by default.
  [plugin-evals › The baseline arm shows no plugin, or delta is zero](https://code.claude.com/docs/en/plugin-evals#the-baseline-arm-shows-no-plugin-or-delta-is-zero)
- **The plugin did load and `Δ` is still near zero with your `tool_used: Skill` grader failing**: that's usually a
  real finding, meaning the skill's `description` doesn't trigger on the prompt's phrasing. Adjust the description and
  re-run the same suite.
  [plugin-evals › The baseline arm shows no plugin, or delta is zero](https://code.claude.com/docs/en/plugin-evals#the-baseline-arm-shows-no-plugin-or-delta-is-zero)
- **`Agent type '<plugin>:<agent-name>' not found. Available agents: ...`**: when Claude dispatches one of your
  plugin's agents in a baseline run, the Agent tool call fails with this message. The list names only agents that
  exist without the plugin, such as the built-in subagents. The error is expected, since `Δ` compares your plugin's
  runs against the baseline. To skip the baseline runs, pass `--ablation none`.
  [plugin-evals › "Agent type '...' not found" for one of your plugin's agents](https://code.claude.com/docs/en/plugin-evals#”agent-type-’…’-not-found”-for-one-of-your-plugin’s-agents)
- In runs with your plugin loaded, Claude can dispatch one of your plugin's agents by its namespaced name, such as
  `my-plugin:code-reviewer` for the `code-reviewer` agent in a plugin named `my-plugin`.
  [plugin-evals › "Agent type '...' not found" for one of your plugin's agents](https://code.claude.com/docs/en/plugin-evals#”agent-type-’…’-not-found”-for-one-of-your-plugin’s-agents)
- **Everything scores zero although the right files were produced**: your graders target `files`, the list of created
  paths, when you meant the file's contents. Use `{ source: file, path: <path> }` as the `target` or `focus`.
  [plugin-evals › Everything scores zero although the right files were produced](https://code.claude.com/docs/en/plugin-evals#everything-scores-zero-although-the-right-files-were-produced)
- `file_exists` counts only files created during the run, so a file the scaffold created or that Claude only edited is
  invisible to it; grade its contents, or use `tool_used` on `Edit`.
  [plugin-evals › Everything scores zero although the right files were produced](https://code.claude.com/docs/en/plugin-evals#everything-scores-zero-although-the-right-files-were-produced)
- **A regex over the trace doesn't match text you can see**:
  [plugin-evals › A regex over the trace doesn't match text I can see](https://code.claude.com/docs/en/plugin-evals#a-regex-over-the-trace-doesn’t-match-text-i-can-see)
  - **Wrong target**: the default `target` is `last_message`, not the trace.
  - **JSON escaping**: when you do target `trace`, it's JSON per line, so quotes appear as `\"`.
  - **Regex syntax**: regexes use JavaScript syntax, so put `i` in `flags` rather than writing `(?i)`.
- **Tools are denied**: built-in tools beyond the read-only set need your grant, such as `--allow-tools Bash Write`.
  [plugin-evals › Tools are denied, MCP tools are missing, or Bash won't run](https://code.claude.com/docs/en/plugin-evals#tools-are-denied-mcp-tools-are-missing-or-bash-won’t-run)
- **MCP tools are missing**: your personal MCP servers don't load in a run. Runs use mocks by default, so add a mock
  file for a plugin MCP tool that's missing. Mocked cases fail on a machine with a
  [`managed-mcp.json`](https://code.claude.com/docs/en/managed-mcp#exclusive-control-with-managed-mcp-json) file, so
  run the suite on a machine without one.
  [plugin-evals › Tools are denied, MCP tools are missing, or Bash won't run](https://code.claude.com/docs/en/plugin-evals#tools-are-denied-mcp-tools-are-missing-or-bash-won’t-run)
- **You granted Bash and the runs are still refused**: read the full error, which the per-run progress line cuts
  short. It is in the summary table's `NOTES` column, or in the run's `error` field under `--json`. When the full
  error names a managed setting, the managed `sandbox` key applies; when it doesn't, the missing sandbox backend does.
  [plugin-evals › Tools are denied, MCP tools are missing, or Bash won't run](https://code.claude.com/docs/en/plugin-evals#tools-are-denied-mcp-tools-are-missing-or-bash-won’t-run)
- **The run exits 1 but the results look fine**: when every case scored at or above `--threshold` and the command
  still exits 1, a line on stderr names the cause, even under `--json`. For example, a case file failed to load, or
  runs ended on an API error.
  [plugin-evals › The run exits 1 but the results look fine](https://code.claude.com/docs/en/plugin-evals#the-run-exits-1-but-the-results-look-fine)
- The default `--threshold` is 1.0, so the command exits 1 when any case scores below perfect. Set a threshold that
  matches the score you require.
  [plugin-evals › The run exits 1 but the results look fine](https://code.claude.com/docs/en/plugin-evals#the-run-exits-1-but-the-results-look-fine)
- **`--json output path must end in .json`**: you put the target after `--json`, so it was read as the output path.
  Put the target first, as in `claude plugin eval . --json`, or give `--json` an explicit `.json` path.
  [plugin-evals › `--json output path must end in .json`](https://code.claude.com/docs/en/plugin-evals#json-output-path-must-end-in-json)
- **`ended on an API error and scored 0 without grading`**: this stderr warning means the API answered at least one
  run's last request with an HTTP error, such as a rate limit or a plan usage limit. Such a run scores 0 with no grader
  results, and the command exits non-zero whatever the scores and `--threshold` are.
  [plugin-evals › "ended on an API error and scored 0 without grading"](https://code.claude.com/docs/en/plugin-evals#runs-ended-on-an-api-error)
  - To fix it, find each affected run's error and resolve the cause it reports, then run the suite again.
  - **Without `--json`**: the error is at the end of the run's progress line, after `error:`
  - **Under `--json`**: the error is in the JSON result, at `cases[].arms.with[].error` or
    `cases[].arms.without[].error`
- The count in that warning includes baseline runs too. Their scores never decide whether a case passes, so every case
  can pass while the command still fails. In a two-arm run, the affected case's `W/OUT` and `Δ` print as `—`.
  [plugin-evals › "ended on an API error and scored 0 without grading"](https://code.claude.com/docs/en/plugin-evals#runs-ended-on-an-api-error)
- **Runs fail with a usage-limit or rate-limit error partway through**: those runs score 0 without grading, and the
  command exits non-zero. The suite still finishes and isn't marked `partial`. Re-run after the limit resets, with
  `--runs 1` or a `--case` filter if you need to stay under it.
  [plugin-evals › Runs fail with a usage-limit or rate-limit error partway through](https://code.claude.com/docs/en/plugin-evals#runs-fail-with-a-usage-limit-or-rate-limit-error-partway-through)
- **Runs time out or hit the turn cap**: the defaults are 10 turns and 300 seconds. Raise `max_turns` and
  `timeout_seconds` in the case for tasks that need more, and use `--max-cost-usd` as the cost ceiling rather than
  tight per-run limits.
  [plugin-evals › Runs time out or hit the turn cap](https://code.claude.com/docs/en/plugin-evals#runs-time-out-or-hit-the-turn-cap)

## Not stated by the documentation

- The maximum value length an `expect:` regex pattern checks. The documentation says only that quantifiers can lower
  it and a leading `^` raises it.
  [plugin-evals › Regex patterns in expect](https://code.claude.com/docs/en/plugin-evals#expect-patterns)
