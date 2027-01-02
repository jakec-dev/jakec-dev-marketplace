#!/usr/bin/env bash
# Writes the work of a refresh as packets, one Markdown file per knowledge file, so that whoever updates a file reads
# only what changed in the sections it owns.
#
#   <out-dir>/<type>/<topic>.md   every changed or removed section the topic file owns, whole or in part
#   <out-dir>/<type>/excluded.md  every changed section the type leaves out, to check that its reason still holds
#   <out-dir>/unlisted.md         every changed section no ledger has a row for, which may now say something a type needs
#   <out-dir>/gone.tsv            type, page and heading of each excluded row whose section was removed
#   <out-dir>/added.tsv           each new section: page, level, heading, start, end, and the removed section with the
#                                 same text, when there is one
#
# Each section in a packet gives its ledger reason, its lines in the new export, and its changes as a word diff with
# [-old-] and {+new+} text. A removed section gives its old text. Headings are `## <status>: <page> › <heading>`.
#
# A long diff is mostly a table whose rows belong to many files. Over 8000 characters, a file that takes named parts
# gets only the changes holding a `name` its reasons give, and an excluded or unlisted section gets none; the packet
# says so. The changelog is left out, since it is never a source.
#
# Usage: docs-packets.sh <old-dir> <new-dir> <ledger-dir> <out-dir>
#   <old-dir>, <new-dir>  each hold llms-full.txt, toc.tsv and fingerprints.tsv
#   <ledger-dir>          holds <type>.tsv files
#   <out-dir>             must not exist
# Exit status: 0 on success, 2 on a usage error.

set -euo pipefail

usage() {
  echo 'usage: docs-packets.sh <old-dir> <new-dir> <ledger-dir> <out-dir>, where <out-dir> does not exist' >&2
  exit 2
}
[ $# -eq 4 ] && [ -d "$3" ] && [ ! -e "$4" ] || usage
for dir in "$1" "$2"; do
  for file in llms-full.txt toc.tsv fingerprints.tsv; do [ -f "$dir/$file" ] || usage; done
done
old=$1 new=$2 ledgers=$3 out=$4

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/old" "$work/new" "$work/sections"

# One row per section that differs: status, row in the old table of contents, row in the new one, page, heading,
# start, end. A number that does not apply is 0.
awk -F '\t' -v OFS='\t' '
  FNR == 1 { file++ }
  $1 == "changelog" { next }
  file == 1 { old_hash[$1 FS $2] = $3; next }
  file == 2 { old_row[$1 FS $3] = FNR; order[++olds] = $1 FS $3; next }
  file == 3 { new_hash[$1 FS $2] = $3; next }
  {
    key = $1 FS $3; seen[key] = 1
    if (!(key in old_row)) print "added", 0, FNR, $1, $3, $4, $5
    else if (old_hash[key] != new_hash[key]) print "changed", old_row[key], FNR, $1, $3, $4, $5
  }
  END {
    for (i = 1; i <= olds; i++) if (!(order[i] in seen)) print "removed", old_row[order[i]], 0, order[i], 0, 0
  }
' "$old/fingerprints.tsv" "$old/toc.tsv" "$new/fingerprints.tsv" "$new/toc.tsv" >"$work/changes.tsv"

# Writes the text, without its heading, of each section that changed or was removed to <out>/<old row>. Both versions
# of a section get the same name, so that one git diff of the two directories compares them all.
split_sections() {
  awk -F '\t' -v column="$2" -v dir="$3" '
    FNR == 1 { file++ }
    file == 1 { if ($1 != "added" && $column) name[$column] = $2; next }
    file == 2 { if (FNR in name) { n++; path[n] = dir "/" name[FNR]; start[n] = $4; end[n] = $5 }; next }
    {
      while (i <= n && (i == 0 || FNR > end[i])) { if (i) close(path[i]); i++ }
      if (i <= n && FNR > start[i]) print > path[i]
    }
    END { for (j = 1; j <= n; j++) { printf "" >> path[j]; close(path[j]) } }
  ' "$work/changes.tsv" "$1/toc.tsv" "$1/llms-full.txt"
}
split_sections "$old" 2 "$work/old" &
split_sections "$new" 3 "$work/new" &
wait

# git diff exits 1 when the directories differ. A file's diff starts with a line naming both paths, and its own text
# starts at the first hunk. The random directory name keeps a documentation line from looking like that first line.
{ git -C "$work" diff --no-index --no-renames --no-color --no-ext-diff --word-diff=plain -U0 old new || true; } |
  awk -v dir="$work/sections" '
    /^diff --git a\/old\/[0-9]+ b\/(new|old)\/[0-9]+$/ {
      if (path) close(path)
      path = $3; sub(/.*\//, "", path); path = dir "/" path; body = 0; next
    }
    /^@@ -[0-9,]+ \+[0-9,]+ @@/ { body = 1; print "---" > path; next }
    body { print > path }
  '

mkdir -p "$out"
: >"$out/gone.tsv"
# The sections no ledger has a row for get rows of their own, as if an `unlisted` type left them out.
mkdir "$work/ledgers"
cp "$ledgers"/*.tsv "$work/ledgers/"
awk -F '\t' -v OFS='\t' '
  FILENAME != ARGV[ARGC - 1] { listed[$1 FS $2] = 1; next }
  FNR == 1 { print "page", "heading", "decision", "file", "reason" }
  $1 == "changed" && !(($4 FS $5) in listed) { print $4, $5, "excluded", "", "no row" }
' "$ledgers"/*.tsv "$work/changes.tsv" >"$work/ledgers/unlisted.tsv"
for ledger in "$work/ledgers"/*.tsv; do
  type=$(basename "$ledger" .tsv)
  mkdir "$out/$type"
  awk -F '\t' -v OFS='\t' -v type="$type" -v out="$out" -v sections="$work/sections" -v removed="$work/old" '
    NR == FNR {
      if ($1 != "added") { status[$4 FS $5] = $1; row[$4 FS $5] = $2; lines[$4 FS $5] = "Lines " $6 " to " $7 }
      next
    }
    FNR == 1 || !(($1 FS $2) in status) { next }
    {
      key = $1 FS $2
      if ($3 == "excluded" && status[key] == "removed") { print type, $1, $2 >> (out "/gone.tsv"); next }
      packet = out "/" type "/" ($3 == "included" ? $4 : "excluded.md")
      if (!((packet, key) in reasons)) { order[packet, ++count[packet]] = key; packets[packet] = 1 }
      if ($5 == "") whole[packet, key] = 1
      reasons[packet, key] = reasons[packet, key] "- Ledger: " ($5 != "" ? $5 : "the whole section") "\n"
    }
    # Fills hunk[1..hunks] with the section of a diff between its --- lines, and returns the length of them all.
    function read_hunks(path,    line, size) {
      hunks = 0
      while ((getline line < path) > 0) {
        if (line == "---") hunk[++hunks] = ""
        else { hunk[hunks] = hunk[hunks] line "\n"; size += length(line) }
      }
      close(path)
      return size
    }
    # Whether a text holds one of the `names` that a ledger reason gives.
    function names_one(text, reason,    name) {
      while (match(reason, /`[^`]+`/)) {
        name = substr(reason, RSTART + 1, RLENGTH - 2); reason = substr(reason, RSTART + RLENGTH)
        if (index(text, name)) return 1
      }
      return 0
    }
    function write_changes(packet, key,    size, excluded, h, left) {
      print lines[key] " of the new export.\n" >> packet
      size = read_hunks(sections "/" row[key])
      excluded = packet ~ /\/excluded\.md$/
      if (size > 8000 && excluded) {
        print "The diff is long, and is not shown. Read the section.\n" >> packet
        return
      }
      for (h = 1; h <= hunks; h++) {
        if (size > 8000 && !((packet, key) in whole) && !names_one(hunk[h], reasons[packet, key])) left++
        else printf "---\n%s", hunk[h] >> packet
      }
      if (left) print "---\n" left " more changes hold no name the ledger gives. Read the section for those." >> packet
      print "" >> packet
    }
    END {
      for (packet in packets) for (i = 1; i <= count[packet]; i++) {
        key = order[packet, i]; split(key, part, FS)
        printf "## %s: %s › %s\n\n%s\n", status[key], part[1], part[2], reasons[packet, key] >> packet
        if (status[key] == "changed") { write_changes(packet, key); continue }
        print "Removed. The old text was:\n" >> packet
        while ((getline line < (removed "/" row[key])) > 0) print line >> packet
        close(removed "/" row[key]); print "" >> packet
      }
    }
  ' "$work/changes.tsv" "$ledger" &
done
wait
if [ -f "$out/unlisted/excluded.md" ]; then mv "$out/unlisted/excluded.md" "$out/unlisted.md"; else : >"$out/unlisted.md"; fi
rmdir "$out/unlisted"

awk -F '\t' -v OFS='\t' '
  FNR == 1 { file++ }
  file == 1 { status[$4 FS $5] = $1; next }
  file == 2 { if (status[$1 FS $2] == "removed") moved[$3] = $1 " › " $2; next }
  file == 3 { hash[$1 FS $2] = $3; next }
  status[$1 FS $3] == "added" { h = hash[$1 FS $3]; print $1, $2, $3, $4, $5, (h in moved ? moved[h] : "") }
' "$work/changes.tsv" "$old/fingerprints.tsv" "$new/fingerprints.tsv" "$new/toc.tsv" >"$out/added.tsv"
