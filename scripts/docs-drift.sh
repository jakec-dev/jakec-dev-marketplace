#!/usr/bin/env bash
# Writes a Markdown report of the knowledge files whose sections changed in Claude Code's documentation since the
# committed fingerprints were made: what a refresh would have to read again. It prints nothing when no section that a
# knowledge file states has changed or gone.
#
# The Anthropic pages that only the guidance uses are not fetched, and the changelog is never a source, so neither
# appears in the report.
#
# Usage: docs-drift.sh <fingerprints.tsv> <ledger-dir>
#   <fingerprints.tsv>  the committed fingerprints of the documentation the knowledge was written from
#   <ledger-dir>        holds <type>.tsv files
# DOCS_URL overrides the source, for tests.
# Exit status: 0 on success, 1 when the fetch fails, 2 on a usage error.

set -euo pipefail

if [ $# -ne 2 ] || [ ! -f "$1" ] || ! ls "$2"/*.tsv >/dev/null 2>&1; then
  echo 'usage: docs-drift.sh <fingerprints.tsv> <ledger-dir>, which holds <type>.tsv files' >&2
  exit 2
fi
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

"$BASH" "$here/fetch-docs.sh" "$work/llms-full.txt" || exit 1
"$BASH" "$here/docs-toc.sh" "$work/llms-full.txt" >"$work/toc.tsv"
"$BASH" "$here/docs-fingerprint.sh" "$work/llms-full.txt" "$work/toc.tsv" >"$work/fingerprints.tsv"
"$BASH" "$here/docs-diff.sh" "$1" "$work/fingerprints.tsv" "$2"/*.tsv >"$work/diff.tsv"

# A section a file states in two parts has two ledger rows for it, and counts once.
awk -F '\t' '
  $2 == "changelog" { next }
  $1 == "added" { if (!(($2, $3) in seen)) { seen[$2, $3]; added++ }; next }
  $5 == "included" && !(($2, $3, $4, $6) in seen) {
    seen[$2, $3, $4, $6]
    name = $4 "/" $6
    if (!(name in total)) names[++files] = name
    total[name]++
    count[name, $1]++
  }
  END {
    if (!files) exit
    for (i = 2; i <= files; i++)
      for (j = i; j > 1 && (total[names[j]] > total[names[j - 1]] ||
        total[names[j]] == total[names[j - 1]] && names[j] < names[j - 1]); j--) {
        name = names[j]; names[j] = names[j - 1]; names[j - 1] = name
      }
    print "Claude Code'\''s documentation has changed since the knowledge files were written. This table counts,"
    print "for each file, the sections it states that changed or were removed."
    print ""
    print "| File | Changed | Removed |"
    print "| --- | --- | --- |"
    for (i = 1; i <= files; i++)
      print "| `" names[i] "` | " count[names[i], "changed"] + 0 " | " count[names[i], "removed"] + 0 " |"
    print ""
    print "New sections that no file covers yet: " added + 0 "."
    print ""
    print "To bring the files up to date, run `/knowledge refresh` in this repository."
  }
' "$work/diff.tsv"
