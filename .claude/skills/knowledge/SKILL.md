---
name: knowledge
description: Builds the agent-setup plugin's knowledge files from local copies of Claude Code's documentation and the Anthropic pages it links to, either the reference for one Claude tool type, such as rules or hooks, or the guidance, and refreshes them all when that documentation changes. Use when adding, rebuilding or refreshing reference or guidance.
argument-hint: build <type> | build guidance | refresh
disable-model-invocation: true
allowed-tools: Read, Grep, Write, Edit, Bash(scripts/docs-toc.sh *), Bash(scripts/docs-fingerprint.sh *), Bash(scripts/fetch-sources.sh *), Bash(scripts/docs-snapshot.sh *), Bash(scripts/docs-packets.sh *), Bash(cat upstream/claude-code/toc.tsv upstream/anthropic/toc.tsv *), Bash(scripts/docs-find.sh *), Bash(scripts/check-knowledge.sh *), Bash(scripts/check-links.sh *), Bash(mkdir -p maintenance/ledger maintenance/topics), Bash(sed -n *), Bash(scripts/knowledge-index.sh *)
---

# Build reference or guidance

`build <type>` follows the steps below. `build guidance` follows them with the changes under "Build guidance".
`refresh` brings everything already built up to date with the current documentation, by the steps under "Refresh".

## Build reference for a tool type

Writes `plugins/agent-setup/reference/<type>/`, `maintenance/topics/<type>.md` and `maintenance/ledger/<type>.tsv`
by the rules in `format.md`, in this skill's directory. Read `format.md` first; its order of priorities settles any
conflict between instructions.

1. **Check the inputs.** The argument must be `build <type>`, where `<type>` is a lowercase tool type such as
   `rules`, and `upstream/claude-code/llms-full.txt` must exist. If either is missing, stop and say what is needed.
2. **Map the documentation.** Run `scripts/docs-toc.sh upstream/claude-code/llms-full.txt` and save the output as
   `upstream/claude-code/toc.tsv`. Its columns are page, level, heading, the line a section starts on, the last
   line of its own text, and the last line including its subsections. Read sections by line range, with the Read
   tool or `sed -n '<start>,<end>p'`. Then run `scripts/docs-fingerprint.sh upstream/claude-code/llms-full.txt
   upstream/claude-code/toc.tsv` and save the output as `upstream/claude-code/fingerprints.tsv`, so that the next
   snapshot can be compared with this one.
3. **Find candidate sections.** Run `scripts/docs-find.sh upstream/claude-code/llms-full.txt
   upstream/claude-code/toc.tsv '<pattern>'` for the type's directory and file names, then for every field,
   setting, command, event, environment variable and concept (such as frontmatter) its own sections name. Add a
   fourth argument that matches only this type, such as its directory and file names and the phrases its pages
   use for it, so that only sections about it are listed; the type's bare name may also mean something else.
   Repeat with what those sections name, until a round finds nothing new, and read every section each search
   lists before setting it aside. Run each command directly rather than building it in a shell variable. Matches
   where a word means something else are not candidates.
   - A candidate is a section that states how this type behaves, or how to configure or observe it, in at least
     one sentence that names it. A subsection of a candidate is a candidate with it.
   - Exclude sections about the Agent SDK, the web or the desktop app, sections whose point is comparing tool
     types or recommending one (they belong to guidance), release notes, sections that only repeat an included
     one, and sections that belong to another tool type: the section's subject is another tool type, and it
     states nothing about this type that an included section doesn't. Each excluded row's reason names one of
     these grounds. The last ground never drops a fact about this type: take that sentence or clause by name.
   - Read `maintenance/ledger/*.tsv` for the other types. A section another type owns whole is excluded here; one
     it takes in part leaves its other parts free. Where one sentence lists several types, take this type's
     clause by name.
   - Take the most specific section. From a broad table, take one row only when no other section states its fact,
     and name the row.
   - Where a candidate's sentence leaves its detail to a link, the linked section's detail is a candidate too, by
     `format.md`'s rule on linked detail, whatever the linked section's type.
4. **Propose, and wait for confirmation.** If `maintenance/topics/<type>.md` exists, keep its topics and propose a
   change only where a candidate fits none, with the reason. If `maintenance/ledger/<type>.tsv` exists, every
   section in it appears in the new list, included or excluded, so nothing drops out unseen. Otherwise propose
   topic files, one line each on its task. Then list every candidate, one line each, as
   `page › heading (lines) → owning file` or `→ excluded: reason`. Read each included section for sentences or
   clauses that serve another file's task, including a current fact carried inside a history sentence, and for
   facts that two sections both state, which go to one file only. Add `, the sentence on <subject> → <file>` (or
   `the clause on …`) for each, so the user agrees every hand-over before writing. Summarise in one line the
   matches that meant something else. Use plain lists, not tables. Change the list as the user asks, and write
   nothing until the user confirms.
5. **Write.** Create `maintenance/ledger/` and `maintenance/topics/` if they are missing, and write the confirmed
   topics. Start one `knowledge-writer` per topic file, in parallel, giving each: the type; its file and task; the
   other files and their tasks; and the sections it owns, as page, heading, start and end lines, naming any row or
   sentence taken alone and any sentence handed to another file.
6. **Ledger and index.** Write the ledger: one `included` row per owned section, with an empty reason; one per
   sentence, clause or row handed to another file, naming it; and an `excluded` row with its agreed reason for
   every other candidate. Before writing an `excluded` reason that says a section, or the rest of one, repeats
   another or is not about this type, check whether step 3's `scripts/docs-find.sh` searches for the type's names,
   fields, settings and commands list that section, and read each match in it; a `repeats` reason names a part that
   some file states. Write `index.md`: a title and a sentence, the key facts as `format.md` describes them, then
   the output of `scripts/knowledge-index.sh plugins/agent-setup/reference/<type> maintenance/topics/<type>.md`.
7. **Check.** Run `scripts/check-knowledge.sh plugins/agent-setup/reference maintenance
   upstream/claude-code/toc.tsv` and `scripts/check-links.sh` on every file of the type, and fix until both exit 0.
8. **Review.** Start one `knowledge-reviewer` per topic file, in parallel, with the file, its ledger rows, the
   other files and the exclusion grounds of step 3, and one more with the `excluded` rows and those grounds.
   - Fix each finding the documentation supports, by `format.md`'s order of priorities. Moving a fact to the file
     that owns its section is a fix; changing the topics needs the user's agreement.
   - Ask the user before using a section that was excluded or is not in the ledger, before a new hand-over,
     before widening what a row takes, and before excluding a section the user agreed to include. Recording a
     newly found section as excluded on an agreed ground needs no question.
   - After fixing, give each changed file to a fresh reviewer with the changed bullets marked, the other files and
     the `excluded` rows. Repeat until a round changes no stated fact. A finding that only rewords a `Not stated`
     bullet, without showing it wrong or incomplete, is not applied.
   - Regenerate the Topics section of `index.md`, check each key fact still matches the bullet it summarises, and
     run step 7 again.
9. **Report.** Give each file's line count, each excluded section with its reason, each finding with what was done,
   anything left open for the user, and the final exit status of both checks. List the documentation's gaps
   separately: facts stated only on excluded pages, and questions about the type the documentation leaves open.

## Build guidance

Writes `plugins/agent-setup/guidance/`, `maintenance/topics/guidance.md` and `maintenance/ledger/guidance.tsv` by
`format.md`'s Guidance section. The steps above apply, with these changes.

1. **Check the inputs.** `maintenance/sources.tsv` must exist. Ask the user for any eval results to draw on; without
   them, only Anthropic's statements can support a guideline.
2. **Map the sources.** Run step 2, then `scripts/fetch-sources.sh maintenance/sources.tsv
   upstream/anthropic/pages.txt` and `scripts/docs-toc.sh upstream/anthropic/pages.txt`, saving the output as
   `upstream/anthropic/toc.tsv`, and `scripts/docs-fingerprint.sh upstream/anthropic/pages.txt
   upstream/anthropic/toc.tsv`, saving the output as `upstream/anthropic/fingerprints.tsv`. Then run
   `cat upstream/claude-code/toc.tsv upstream/anthropic/toc.tsv > upstream/guidance-toc.tsv` for the checker. Read a
   page in `pages.txt` by the line ranges in its own table of contents.
3. **Find candidates.** They are every section a reference ledger excludes on the guidance ground (`compares` or
   `recommends` in its reason), every section of the pages in `sources.tsv`, every section `guidance.tsv` already
   lists, and the eval cases the user supplies. Read each in full. Leave out what any capable model does unprompted,
   and a source's statement that Claude Code's documentation contradicts or that applies only to another surface,
   such as the API's code execution environment.
4. **Propose, and wait for confirmation.** Keep the topics in `maintenance/topics/guidance.md`; propose a change only
   where a guideline fits none. List each guideline on one line as `## <heading> → <file>, support: <page> ›
   <heading> or eval case <case>, Check: <question>`, then each candidate left out with its reason. Write nothing
   until the user confirms.
5. **Write.** Start one `knowledge-writer` per guidance file that gains or changes a guideline, in parallel, saying
   it is writing guidance, and giving each: its file and decision, the other files and their decisions, its
   guidelines with their support as page, heading, file (`llms-full.txt` or `pages.txt`) and lines, and the
   `index.md` of each reference type a guideline touches.
6. **Ledger and index.** Write the ledger rows the writers return, and an `excluded` row with its reason for each
   candidate source section left out. Write `index.md` with `## Key principles`, then the generated Topics.
7. **Check.** Run `scripts/check-knowledge.sh plugins/agent-setup/guidance maintenance upstream/guidance-toc.tsv` and
   `scripts/check-links.sh` on every guidance file, and fix until both exit 0.
8. **Review.** Start one `knowledge-reviewer` per changed file, saying it is reviewing guidance, with the file, its
   ledger rows and the other files; one more with the `excluded` rows; and one more that compares every changed
   guideline with the reference files of the types it touches and reports any guideline that contradicts a
   reference fact. Fix and repeat as in step 8 above.
9. **Report** as in step 9 above, listing separately each source statement left out because Claude Code's
   documentation contradicts it.

## Refresh

Updates every reference type and the guidance from the sections that changed, in one change: the ledgers share one
table of contents, so a ledger left behind would name sections that no longer exist and fail the check.

1. **Take the snapshot.** Run `scripts/docs-snapshot.sh upstream`. It keeps the old copy in `upstream/refresh/old/`
   and fetches the new one; never fetch over `llms-full.txt` any other way, since the old text is then lost. If it
   stops because a refresh is in progress, continue that one from its packets.
2. **Write the packets.** Run `scripts/docs-packets.sh upstream/refresh/old upstream/claude-code maintenance/ledger
   upstream/refresh/packets`. For the guidance's Anthropic pages, run step 2 of "Build guidance" and compare the old
   and new `upstream/anthropic/fingerprints.tsv` with `scripts/docs-diff.sh`.
3. **Sort the new and the left-out sections.** Give `added.tsv`, `unlisted.md` and each type's `excluded.md`, divided
   by page, to `general-purpose` subagents, with step 3's definition of a candidate and its exclusion grounds. Each returns, per
   section, the types it states a fact about, with the fact quoted, or the ground that excludes it. Check every
   proposed inclusion, and a sample of every ground, against the source yourself. Renamed and split sections keep
   their owner: match each removed section with the new sections that took its facts.
4. **Settle the ownership** by steps 3 and 4 of the build: one owner per section, hand-overs by name. Apply it
   without asking. Ask the user only before changing a topic list.
5. **Update the files.** Start one `knowledge-writer` per topic file with something to do, in parallel, saying it is a
   refresh, and giving each its packet, its new sections, and the type's other files. A file whose packet is empty
   and that gains no section is not touched. The guidance files follow once the reference is done, since they rest on
   it. Tell each subagent to keep its temporary files in a folder of its own: subagents share the session's scratchpad,
   and one can overwrite another's script.
6. **Ledgers and indexes.** Apply the rows the writers return, delete each row of `gone.tsv`, and add an `excluded` row
   for each new candidate left out. Check each key fact against its changed bullet, then regenerate the Topics.
7. **Check and review** as in steps 7 and 8 of the build, giving each reviewer the file's packet and diff as files,
   since a reviewer has no shell. A refresh makes three faults that the checks don't find, thus name them to the
   reviewers:
   - a guidance `- Check:` bullet that asks more than its source, drops a condition, or still tests removed wording,
     on unchanged lines too
   - an `excluded` reason that names a section the new documentation no longer has
   - a fact that two files now both state, because the documentation split its section
8. **Rerun the evals:** `claude plugin eval plugins/agent-setup --judge-model sonnet --keep-temp`. The default judge,
   Haiku, splits its votes on long answers such as an audit. Where a case gets worse, read the answer in its trace and
   check its grader against the new documentation before blaming the plugin.
9. **Report** as in step 9 of the build, then delete `upstream/refresh/old` and `upstream/refresh/packets`. If the
   `Documentation drift` workflow has an open issue, give the pull request a `Closes #<number>` footer for it.
