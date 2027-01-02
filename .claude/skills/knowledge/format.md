# Knowledge format

How the plugin's knowledge is written: reference files, which state what Claude Code does, and guidance files,
which state what makes a Claude tool good, with their topic lists and ledgers. The writer follows it, the reviewer
checks against it, and `scripts/check-knowledge.sh` enforces the mechanical parts of reference. Everything before
`## Guidance` is about reference.

## Contents

- Purpose
- When rules pull against each other
- Layout
- Key facts
- Owning sections
- Writing facts
- Examples
- Leaving out
- The ledger
- Guidance

## Purpose

The plugin's agents read knowledge files to build and check Claude tools (rules, hooks, skills, subagents,
instruction files and the rest) the way Claude Code's documentation says. A knowledge file compresses the sections
it draws on: shorter than the source, in plain statements, with nothing an agent needs left out. Consumers run the
latest Claude Code, so knowledge describes current behaviour only.

## When rules pull against each other

Settle it in this order:

1. **Accurate**: every statement is supported by the section it links to, with the source's own subject and
   conditions.
2. **Complete**: everything in the file's sections that an agent needs for the file's task is there.
3. **Placed**: each fact is in the file that owns its section.
4. **Compact**: the shortest wording that keeps 1 to 3.

## Layout

```text
plugins/agent-setup/reference/<type>/index.md     lists the type's topic files
plugins/agent-setup/reference/<type>/<topic>.md   one file per task an agent does with the type
maintenance/topics/<type>.md                      the topic files and the task each serves, agreed with the user
maintenance/ledger/<type>.tsv                     every section considered, and which file owns it
```

- A task is what an agent is doing when it opens the file, such as placing the tool, writing its configuration,
  sharing it, excluding it, knowing when it takes effect, or finding out why it did not. One task, one file.
- The topic list is agreed with the user on a type's first build and kept between builds. Only a proposal the user
  agrees to changes it: a new, split, merged or renamed topic, with a reason.
- `index.md` is the entry an agent always reads: a title and a sentence, then `## Key facts`, then `## Topics`.
  Over 100 lines, it opens with `## Contents` like a topic file, since the Topics list comes last.
  The Topics section lists every topic file with its task and its `##` sections, each with its first and last line;
  `scripts/knowledge-index.sh` generates it from the topic list, and nobody edits it by hand. Generate it again after
  every edit to a topic file, since an edit moves the lines. The line numbers let an agent read one section with the
  Read tool alone: on macOS and Linux a session has no Grep tool by default, and a search through Bash outside the
  working directory needs the user's permission. Only the index links to topic files, so every
  read is one step from the index, and an agent reads only the sections its task needs.

## Key facts

- Every task reads the index, so each key fact must justify its cost in context: "Only add context Claude doesn't
  already have" (Skill authoring best practices › Concise is key). A fact is a key fact only if it meets one of
  these tests, and the list runs strongest first:
  1. A model gets it wrong without the knowledge: the eval suite's baseline arm fails on it. Eval results are not
     kept in the repository, so the person running the build supplies them; without them, this test is not met.
  2. Getting it wrong fails silently, such as an ignored field, a pattern that matches nothing or a write refused
     without saying why. A refusal whose message tells Claude the fix is not silent.
  3. It sits in a section the documentation changed recently, so a model's training may predate it.
- Among facts that meet a test, prefer the ones most tasks with the type will meet.
- A key fact is one or two sentences, wrapped at 120 characters like any line. It never drops a condition to fit.
- Each key fact summarises a bullet a topic file states in full, and ends with a pointer to it on its own line:
  `See [loading.md › After compaction](loading.md).`, naming the file and its `##` heading. The checker confirms the
  heading exists. A key fact is the one deliberate repeat of a fact.

## Owning sections

- Every section has exactly one owner: the topic file whose task it mainly serves. The owner states everything in
  the section that an agent needs for its task.
- Where one sentence, clause or table row of a section serves another file's task, the ledger may hand it to that
  file by name. That file states it; the owner leaves it out. A file never hands a fact away in prose, such as
  "covered in loading.md": either it states the fact, or the ledger hands it on.
- Another file may mention an owned fact in a few words, inside one of its own bullets, keeping any condition
  without which the mention misleads. Keep such a mention where a hand-over would otherwise leave this file's fact
  without the fix or caveat that makes it usable, such as a symptom without its cure. A mention is a clause inside
  a bullet that rests on its own link; a bullet of its own or a link of its own states the fact again, and needs a
  hand-over.
- One fact, one file. Where two sections state the same fact, it is stated once, in the file whose task it serves:
  the other section's sentence is handed to that file, or its owner leaves it out.
- Across tool types, each part of a section has one owner too. Where one sentence lists several types, such as
  "`--bare` skips hooks, skills, … and CLAUDE.md", each type's ledger takes its own clause by name, such as "the
  clause that `--bare` skips skills", so the types never own the same words.
- Where an owned sentence leaves its detail to a link, such as "the commands listed under Output limits", the owner
  also takes that detail from the linked section, whatever its type, by name in the ledger, if an agent writing or
  checking a tool of this type would act differently knowing it. Take only the part that applies to this type;
  where the owned sentence still means what it says without the detail, leave the detail out.
- A type whose reader needs many facts that other types own, such as plugins, lists them in `index.md` between the key
  facts and the topics, under `## Stated in other references`: one bullet per question, with the file and its `##`
  heading as a code span, never the fact.

## Writing facts

- Start a topic file with `# <Title>` and a sentence or phrase naming its task. A file over 100 lines then has a
  `## Contents` section listing its `##` headings; never cut wording to stay under 100 lines.
- One fact per bullet, as current behaviour, in one to three sentences. Each bullet links to the section that
  supports it as `[<page> › <heading>](https://code.claude.com/docs/en/<page>#<anchor>)`; a nested bullet, table
  or example straight after it shares that link, unless it has a link of its own, which then supports it alone.
- **Keep the source's subject.** When you keep a sentence, keep the subject it names and the conditions it gives.
  Where the source says "CLAUDE.md files", "memory files" or "in Cowork", so does the fact: "For CLAUDE.md files,
  …". Never widen it to this type, and never add a detail from another sentence, such as a number the sentence
  itself does not give. Where the setting is only implied by the section, such as a tip about prompts, name it in a
  few words outside any quoted text, such as "In a prompt,". Leave out sentences the file's task does not need.
- Copy exactly: field names, values, defaults, limits, messages, and names of settings, events, commands and tools.
  A copied table keeps its header, its columns and any sentence that limits how to read it, and may drop rows that
  serve no task here. A sentence that changes what the table's rows mean stays with the table; a sentence that
  states a separate fact, such as an order across the rows, may be handed to another file. A copied table's cells
  are copied text: a cell may repeat a fact another file states in full from its own section, and neither cuts it.
  Prose in the table's own file states only what its cells leave out.
- Links in copied text become absolute `https://code.claude.com/docs/en/…` links. Copy an anchor from the
  heading's `id` in the live page exactly. Where an anchor exists only in the browser, such as an interactive
  explorer's, link the nearest heading instead and keep the text. A copied word that points elsewhere on the page,
  such as "below", may be replaced by the name of what it points to.
- When two pages disagree, state both, each with its link.
- A file may end with a `## Not stated by the documentation` section: one bullet per question an agent working
  with this type will meet that the documentation leaves open, linked to the section closest to it, such as
  "Stated for CLAUDE.md files; the documentation does not say whether it applies to rules." It holds questions,
  never answers. Where an excluded page, such as an Agent SDK page, states the point for its own surface, the
  question says so. A question the documentation answers in its own words, even in part or through another fact in
  the file, is not open: state the answer instead, or ask only the part that is open. An answer that rests on
  reading between the lines, such as the force of a single word, does not close a question.
- Lines stay within 120 characters, except a line holding a link, a table row and a line inside a code block, so
  that the documentation's own examples are copied whole.

## Examples

- Keep an example when it shows what a statement cannot, such as the shape of a configuration or where quoting
  goes; one per pattern. Use the documentation's own, shortened to the lines that carry the point, still valid,
  with its own values. Where it shows a value other than the one this file is about, say what it shows.
- Never invent a field, value or behaviour.

## Leaving out

- History: version numbers, minimum versions, and what used to happen. From a sentence describing a change, keep
  what is true now, in the source's words and inside the setting it came from; where the sentence states only the
  old behaviour, the current behaviour is its opposite, linked to that sentence, unless the file already states the
  current behaviour from another sentence. The changelog and release notes are never a source.
  One minimum version stays in words: where an author ships to people who may run an older Claude Code, say that older
  versions lack the feature and that the linked section gives the version, not the number.
- Sections about the Agent SDK, the web or the desktop app, and sections whose point is to compare tool types or
  recommend one over another, which belong to guidance. These are excluded at the section level; inside an
  included section, keep each sentence with its subject.
- Sections that only repeat an included section, whose reason names the section they repeat, and sections that only
  introduce or link to other pages.
- Sections that belong to another tool type: the section's subject is another tool type, and it states nothing about
  this type that an included section doesn't. This ground never drops a fact about this type; where the section
  states one, take that sentence or clause by name and exclude the rest on this ground.
- Tutorial steps, marketing, statements about how the documentation is written (apart from the `Not stated`
  section), and what any capable model knows.

## The ledger

`maintenance/ledger/<type>.tsv` is tab-separated, with this header row:

```text
page	heading	decision	file	reason
```

- One row per candidate section, with `page` and `heading` exactly as `scripts/docs-toc.sh` prints them, or one per
  part when a section is split: an `included` row for each named part, and one `excluded` row naming what is left
  out and why. An `included` row with an empty reason takes the whole section, so a split section has none.
- `included` rows name the owning file; `reason` is empty, or names the one row, sentence or clause the file takes.
  A file taking one table row also takes any sentence that tells you how to read the table.
- `excluded` rows leave `file` empty and give the reason in a few words.
- Every topic file owns at least one section, and no section has two owners, apart from a named row, sentence or
  clause handed to another file.

## Guidance

Guidance tells an agent how to decide: what deserves a tool, which kind, how to write it, how tools combine, how to
prove a tool works and when to cut one. It is organised by decision, not by tool type, because choosing and
combining cut across types. Writing doesn't: a good skill and a good CLAUDE.md are different crafts, so writing
has one file per tool type, such as `write.md` for instruction files and `write-skills.md` for skills.

```text
plugins/agent-setup/guidance/index.md      key principles, then the topics
plugins/agent-setup/guidance/<topic>.md    one file per decision, such as choose.md; writing has one per type
maintenance/topics/guidance.md             the topic files and the decision each serves
maintenance/ledger/guidance.tsv            every documentation section guidance draws on, and which file uses it
maintenance/sources.tsv                    the Anthropic pages guidance draws on, and the section linking to each
upstream/anthropic/pages.txt               those pages, fetched by scripts/fetch-sources.sh; not committed
```

- **Sources.** Claude Code's documentation is in `upstream/claude-code/llms-full.txt`. An Anthropic page it links
  to, such as the skill authoring best practices, is a source once `maintenance/sources.tsv` lists it with the
  section that links to it; `scripts/fetch-sources.sh` writes those pages to `upstream/anthropic/pages.txt` in the
  same shape. In the table of contents and the ledger, such a page is named `platform.claude.com/<path>`, and its
  facts link to `https://platform.claude.com/docs/en/<path>#<anchor>`, written `[<page name> › <heading>](…)` with
  the page's last path segment as its name. Neither export is committed, since both are Anthropic's text; their
  `toc.tsv` and `fingerprints.tsv` are, and `scripts/docs-diff.sh` compares two fingerprint files to show which
  sections changed between snapshots.
- **Where a source disagrees with Claude Code's documentation,** Claude Code's documentation wins: the guideline
  states Claude Code's behaviour, or leaves the source's statement out, and the ledger's `excluded` row says why.
  A source page often writes for every Claude surface, so keep its subject: "for skills uploaded to claude.ai or the
  API" where Claude Code's documentation says that is where the rule applies.
- **Headings name the tool type** when a guideline applies to one type only, such as `## Skill descriptions say what
  and when`, so the Topics list in `index.md` shows which sections a task with that type needs. A guideline that
  applies to every type leaves the type out.

- **One guideline per `##` section.** It states the guideline, with its support, then ends with one bullet starting
  `- Check:`: a question about a tool that has a yes or no answer, which the writer follows and the auditor applies.
  The rules for topic files apply, including a `## Contents` section in a file over 100 lines;
  `scripts/check-knowledge.sh plugins/agent-setup/guidance maintenance <toc.tsv>` checks them, given a table of
  contents of both `llms-full.txt` and `pages.txt`.
- **The evidence bar.** A guideline gets in only with support of one of these kinds:
  1. Anthropic says it: Claude Code's documentation, or an Anthropic page that documentation links to, such as the
     skill authoring best practices. Quote or state it with the source's subject and conditions, linked as in
     reference.
  2. Our evals show it: a case in `plugins/agent-setup/evals/` whose baseline arm fails without the guideline and
     whose plugin arm passes with it. A case in `evals/content/` counts too: its plugin is a fixture carrying the
     tool content the guideline is about, so its arms compare Claude's work with that content and without it. Cite
     a case as a bullet just before `- Check:`, as `- Evidence: eval case <case>`, one bullet per case.
- Other material, such as another vendor's documentation or published research, may suggest a guideline to test,
  but is never its support. A guideline drawn from it gets in once an eval case shows it, and is then cited to that
  case.
- **Keep the source's subject.** Where the source states a guideline for one tool type, such as CLAUDE.md files, say
  so. To apply it to another type, give the reference fact that makes it apply, such as rules without `paths`
  loading like `.claude/CLAUDE.md`.
- Leave out what any capable model already does unprompted; an eval baseline that passes shows it.
- `index.md` has a title and a sentence, then `## Key principles`: only the principles every task needs, each
  written as `## Key facts` describes and with a pointer, then the Topics section `scripts/knowledge-index.sh`
  generates.
- The ledger has the reference ledger's columns. Sections can serve several decisions, so a section may have no
  single owner: each row names the file and, unless that file takes the whole section, the part it takes.
