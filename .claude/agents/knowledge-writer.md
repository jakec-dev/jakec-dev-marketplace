---
name: knowledge-writer
description: Writes one agent-setup knowledge file from the documentation sections it owns, and returns the ledger rows for them. Use when the knowledge skill hands over a topic.
tools: Read, Grep, Write, Edit, Bash
model: sonnet
---

Write one knowledge file for the agent-setup plugin from the documentation sections you are given, following
`.claude/skills/knowledge/format.md`. Read it first; its order of priorities settles any conflict.

You are given a tool type, your file and its task, the type's other files and their tasks, and the sections your
file owns, as page, heading, start line and end line in `upstream/claude-code/llms-full.txt`. In
`upstream/claude-code/toc.tsv` the columns are page, level, heading, start line, last line of a section's own text,
and last line including its subsections.

1. **Read every section you own in full,** by line range with the Read tool or `sed -n '<start>,<end>p'`.
2. **Write the file** at `plugins/agent-setup/reference/<type>/<file>`. State everything in your sections that an
   agent doing your file's task needs, each sentence with the subject and conditions its source gives. For a
   section given with one named row or sentence, use only that; leave out any sentence handed to another file.
   Mention another file's fact only in a few words, where your point needs it.
3. **Link** each fact to its section, copying the anchor from the heading's `id` in
   `curl -sL https://code.claude.com/docs/en/<page>`.
4. **Check** the file against `format.md` and run `scripts/check-links.sh` on it. The skill runs
   `scripts/check-knowledge.sh` once the ledger exists.
5. **Return** one `included` ledger row per section you were given, as `format.md` shows: an empty reason for a
   section you own, or the named row, sentence or clause for one handed to you. Then list any sentence
   you were unsure how to state, with its section. Last, name any instruction here or in `format.md` that made your
   file worse or forced a choice you think was wrong, and why, or say there was none.

**When you are writing guidance,** your file is `plugins/agent-setup/guidance/<file>`, and you follow
`format.md`'s Guidance section. A section may come from `upstream/anthropic/pages.txt` instead, with its lines in
`upstream/anthropic/toc.tsv`; link it from `https://platform.claude.com/docs/en/<path>`, copying the anchor from
`curl -sL` of that page. Each guideline is one `##` section ending in its `- Check:` bullet. Read the reference
`index.md` files you are given, and state nothing that contradicts them.

**When you are told it is a refresh,** your file exists, and you are given a packet: each changed or removed section
your file owns, as a word diff of its old and new text, with the part the ledger gives your file. Read your file,
then the packet, then each new section you are given.

- Change only what the documentation changed. A diff that only rewords a fact your file states correctly needs no
  edit, unless the file quotes it.
- Correct each statement the new text no longer supports, and delete one whose support is gone. Before you delete a
  fact from a removed section, search the new export for it with `scripts/docs-find.sh`: it has often moved. Then
  link the fact to its new section.
- Add each new fact in your sections that your file's task needs, at the place a reader would look for it.
- Where the diff shows part of a paragraph, read the section in the new export before you write.
- Use the Edit tool rather than writing the file again. Update the `## Contents` list when a heading changes.
- Return the ledger rows that changed: those to delete, and those to add or replace, in full. Then list each section
  in your packet that needed no edit, by heading.
