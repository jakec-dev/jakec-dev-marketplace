#!/usr/bin/env bash
# Runs docs-snapshot.sh on a small upstream directory, fetching a local file through DOCS_URL, and checks that it
# keeps the old copy, writes the new one, and changes nothing when it stops.
# BASH_UNDER_TEST picks the shell that runs the script, such as macOS's /bin/bash 3.2.

set -euo pipefail

scripts="$(cd "$(dirname "$0")" && pwd)"
shell=${BASH_UNDER_TEST:-bash}
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

failures=0
cases=0

check() {
  local name=$1 ok=$2
  cases=$((cases + 1))
  if [ "$ok" = yes ]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s\n' "$name"
    failures=$((failures + 1))
  fi
}

printf '# Page\nSource: https://code.claude.com/docs/en/page\n\nOld text.\n' >"$root/old.txt"
printf '# Page\nSource: https://code.claude.com/docs/en/page\n\nNew text.\n' >"$root/new.txt"

# Makes an upstream directory holding the old export, as a finished refresh leaves it.
fresh() {
  rm -rf "$root/up"
  mkdir -p "$root/up/claude-code"
  cp "$root/old.txt" "$root/up/claude-code/llms-full.txt"
  "$shell" "$scripts/docs-toc.sh" "$root/old.txt" >"$root/up/claude-code/toc.tsv"
  "$shell" "$scripts/docs-fingerprint.sh" "$root/old.txt" "$root/up/claude-code/toc.tsv" \
    >"$root/up/claude-code/fingerprints.tsv"
}
run() {
  status=0
  DOCS_URL="file://$1" "$shell" "$scripts/docs-snapshot.sh" "$root/up" 2>/dev/null || status=$?
}
# Whether the run stopped with status 1, left the current export as it was, and left nothing of its own behind.
stopped() { [ "$status" = 1 ] && cmp -s "$root/old.txt" "$root/up/claude-code/llms-full.txt" &&
  ! ls "$root/up/refresh"/start.* >/dev/null 2>&1 && echo yes || echo no; }

fresh
cp "$root/up/claude-code/fingerprints.tsv" "$root/committed.tsv"
run "$root/new.txt"
[ "$status" = 0 ] && cmp -s "$root/old.txt" "$root/up/refresh/old/llms-full.txt" &&
  cmp -s "$root/committed.tsv" "$root/up/refresh/old/fingerprints.tsv" && ok=yes || ok=no
check 'the old copy is kept' "$ok"
cmp -s "$root/new.txt" "$root/up/claude-code/llms-full.txt" &&
  ! cmp -s "$root/committed.tsv" "$root/up/claude-code/fingerprints.tsv" && ok=yes || ok=no
check 'the new copy is written, with its own fingerprints' "$ok"

cp "$root/old.txt" "$root/up/claude-code/llms-full.txt"
run "$root/new.txt"
check 'a refresh in progress is not started again' "$(stopped)"

fresh
printf 'page\tPage\tother\n' >"$root/up/claude-code/fingerprints.tsv"
run "$root/new.txt"
check 'an export the fingerprints do not describe stops the run' "$(stopped)"

fresh
printf 'page\tPage (2)\tother\n' >>"$root/up/claude-code/fingerprints.tsv"
run "$root/new.txt"
[ "$status" = 0 ] && ok=yes || ok=no
check 'a fingerprint for a section the scripts no longer list is ignored' "$ok"

fresh
run "$root/missing.txt"
check 'a failed fetch changes nothing' "$(stopped)"
[ ! -e "$root/up/refresh/old" ] && ok=yes || ok=no
check 'a failed fetch does not mark a refresh as started' "$ok"

status=0
"$shell" "$scripts/docs-snapshot.sh" "$root/none" 2>/dev/null || status=$?
[ "$status" = 2 ] && ok=yes || ok=no
check 'a directory without an export is a usage error' "$ok"

printf '%s of %s cases passed\n' "$((cases - failures))" "$cases"
[ "$failures" -eq 0 ]
