#!/usr/bin/env bash
# Starts a refresh: keeps the documentation copy the knowledge was written from, then fetches the current one, so
# that scripts/docs-packets.sh can show what changed between them.
#
# Usage: docs-snapshot.sh <upstream-dir>
#   <upstream-dir>/claude-code/  holds llms-full.txt, toc.tsv and fingerprints.tsv, and gets the new ones
#   <upstream-dir>/refresh/old/  gets the old ones; it must not exist, since it marks a refresh in progress
# The old table of contents and fingerprints are made again from the old export with the current scripts, so that a
# change to the scripts does not show as a change to the documentation. The run stops, and changes nothing, when that
# export is not the one the committed fingerprints describe, or when the fetch fails.
# DOCS_URL overrides the source, for tests.
# Exit status: 0 on success, 1 when the run stops, 2 on a usage error.

set -euo pipefail

if [ $# -ne 1 ] || [ ! -f "$1/claude-code/llms-full.txt" ] || [ ! -f "$1/claude-code/fingerprints.tsv" ]; then
  echo 'usage: docs-snapshot.sh <upstream-dir>, which holds claude-code/llms-full.txt and fingerprints.tsv' >&2
  exit 2
fi
here=$(cd "$(dirname "$0")" && pwd)
current=$1/claude-code
old=$1/refresh/old
if [ -e "$old" ]; then
  echo "$old exists: a refresh is in progress. Finish it, then delete the directory to start another." >&2
  exit 1
fi

mkdir -p "$1/refresh"
work=$(mktemp -d "$1/refresh/start.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/old" "$work/new"

map() {
  "$BASH" "$here/docs-toc.sh" "$1/llms-full.txt" >"$1/toc.tsv"
  "$BASH" "$here/docs-fingerprint.sh" "$1/llms-full.txt" "$1/toc.tsv" >"$1/fingerprints.tsv"
}

cp "$current/llms-full.txt" "$work/old/llms-full.txt"
map "$work/old"
# Rows only the committed file has are sections the scripts no longer list; any other difference is another export.
if ! awk -F '\t' 'NR == FNR { hash[$1 FS $2] = $3; next } hash[$1 FS $2] != $3 { exit 1 }' \
  "$current/fingerprints.tsv" "$work/old/fingerprints.tsv"; then
  echo "$current/llms-full.txt is not the export fingerprints.tsv describes, so changes cannot be shown" >&2
  exit 1
fi

"$BASH" "$here/fetch-docs.sh" "$work/new/llms-full.txt" || exit 1
map "$work/new"
mv "$work/old" "$old"
mv "$work/new/"* "$current/"
