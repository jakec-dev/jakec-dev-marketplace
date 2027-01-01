# Combining tools

Making several tools work together, and keeping the whole setup within Claude's context.

## Each tool does what it is best at

- "Each extension solves a different problem: CLAUDE.md handles always-on context, skills handle on-demand knowledge
  and workflows, MCP handles external connections, subagents handle isolation, and hooks handle automation."

  | Pattern | How it works | Example |
  | - | - | - |
  | **Skill + MCP** | MCP provides the connection; a skill teaches Claude how to use it well | MCP connects to your database, a skill documents your schema and query patterns |
  | **Skill + Subagent** | A skill spawns subagents for parallel work | `/audit` skill kicks off security, performance, and style subagents that work in isolated context |
  | **CLAUDE.md + Skills** | CLAUDE.md holds always-on rules; skills hold reference material loaded on demand | CLAUDE.md says "follow our API conventions," a skill contains the full API style guide |
  | **Hook + MCP** | A hook triggers external actions through MCP | Post-edit hook sends a Slack notification when Claude modifies critical files |

  [features-overview › Combine features](https://code.claude.com/docs/en/features-overview#combine-features)
- "Pair a hook with a skill. Use a `PostToolUse` hook to run your linter and send the errors to Claude. To give Claude
  your own rules for fixing the errors, write a skill such as `/fix-lint`."
  [features-overview › Compare similar features](https://code.claude.com/docs/en/features-overview#compare-similar-features)
- Check: where a hook reports problems Claude must fix, does Claude have the knowledge to fix them?

## Instructions at several levels add up

- Where CLAUDE.md files exist in two places, such as a personal one and a project one, "all of them apply. When
  CLAUDE.md instructions conflict, Claude may follow either one, so keep them consistent."
  [features-overview › Precedence among personal, project, and organization features](https://code.claude.com/docs/en/features-overview#understand-how-features-layer)
- Check: is each new instruction placed at one level, with no repeat or contradiction of one at another level?

## The whole setup has a context budget

- "Every feature you add consumes some of Claude's context. Too much can fill up your context window, but it can
  also add noise that makes Claude less effective; skills may not trigger correctly, or Claude may lose track of
  your conventions."

  | Feature | When it loads | What loads | Context cost |
  | - | - | - | - |
  | **CLAUDE.md** | Session start | Content of each file that loads at session start | Every request |
  | **Output styles** | Session start, and again when you switch styles | The active style's full instructions; nothing for the Default style | Every request |
  | **Skills** | Session start + when used | Descriptions at start, full content when used | Low (descriptions every request)\* |
  | **MCP servers** | Session start | Tool names; full schemas on demand | Low until a tool is used |
  | **Code intelligence** | After file edits and on demand | Diagnostics after edits; symbol locations on lookup | Low; reduces file reads elsewhere |
  | **Subagents** | When spawned | Fresh context with specified skills, or the parent conversation for a fork | Isolated from main session |
  | **Hooks** | On trigger | Nothing (runs externally) | Zero, unless hook returns additional context |

  \*Setting `disable-model-invocation: true` in a skill's frontmatter keeps its description out of Claude's context. For
  a skill you didn't write, set `skillOverrides` in settings to do the same without editing its file.
  [features-overview › Understand context costs](https://code.claude.com/docs/en/features-overview#understand-context-costs)
  [features-overview › Context cost by feature](https://code.claude.com/docs/en/features-overview#context-cost-by-feature)
- Check: does each proposal say what it adds to every request, and prefer the tool that loads only when needed?

## Skill descriptions do not overlap

- For skills Claude can invoke: "Claude matches your task against skill descriptions to decide which are relevant. If
  descriptions are vague or overlap, Claude may load the wrong skill or miss one that would help. To tell Claude to
  use a specific skill, invoke it with `/<name>`." User-only skills (`disable-model-invocation: true`) load nothing
  until invoked.
  [features-overview › Understand how features load](https://code.claude.com/docs/en/features-overview#understand-how-features-load)
- Check: is every `description` among the skills Claude can invoke specific, and distinct from the others?
