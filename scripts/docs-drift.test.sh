#!/usr/bin/env bash
# Runs docs-drift.sh on a small export, fetched from a local file through DOCS_URL, and compares the whole report.
# BASH_UNDER_TEST picks the shell that runs the script, such as macOS's /bin/bash 3.2.

set -euo pipefail

scripts="$(cd "$(dirname "$0")" && pwd)"
shell=${BASH_UNDER_TEST:-bash}
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

failures=0
cases=0

# Runs the script on an export and the ledgers, and compares its exit status and its report.
expect() {
  local name=$1 want_status=$2 want_output=$3 export=$4 status=0
  cases=$((cases + 1))
  DOCS_URL="file://$export" "$shell" "$scripts/docs-drift.sh" "$root/fingerprints.tsv" "$root/ledger" \
    >"$root/out" 2>/dev/null || status=$?
  if [ "$status" -ne "$want_status" ]; then
    printf 'FAIL %s: want exit %s, got %s\n' "$name" "$want_status" "$status"
    failures=$((failures + 1))
  elif [ "$(cat "$root/out")" != "$want_output" ]; then
    printf 'FAIL %s: unexpected report\n' "$name"
    diff <(printf '%s\n' "$want_output") "$root/out" | sed 's/^/  /'
    failures=$((failures + 1))
  else
    printf 'ok   %s\n' "$name"
  fi
}

# Writes an export with the page `hooks`, whose sections are given as `heading=text`.
export_docs() {
  local out=$1 section
  shift
  printf '# Hooks\nSource: https://code.claude.com/docs/en/hooks\n\nIntro.\n' >"$out"
  for section in "$@"; do printf '\n## %s\n\n%s\n' "${section%%=*}" "${section#*=}" >>"$out"; done
}

export_docs "$root/old.txt" 'Stop=old' 'Setup=old' 'Gone=old' 'Left out=old'
"$shell" "$scripts/docs-toc.sh" "$root/old.txt" >"$root/toc.tsv"
"$shell" "$scripts/docs-fingerprint.sh" "$root/old.txt" "$root/toc.tsv" >"$root/fingerprints.tsv"
mkdir "$root/ledger"
printf '%s\n' $'page\theading\tdecision\tfile\treason' $'hooks\tStop\tincluded\tevents.md\tthe first sentence' \
  $'hooks\tStop\tincluded\tevents.md\tthe table' $'hooks\tSetup\tincluded\tplacing.md\t' \
  $'hooks\tGone\tincluded\tplacing.md\t' $'hooks\tLeft out\texcluded\t\tonly links' >"$root/ledger/hooks.tsv"
printf '%s\n' $'page\theading\tdecision\tfile\treason' $'hooks\tStop\tincluded\twrite-hooks.md\t' \
  $'hooks\tFresh\tincluded\twrite-hooks.md\ta row written too early' $'hooks\tFresh\tincluded\tchoose.md\t' \
  >"$root/ledger/guidance.tsv"

export_docs "$root/new.txt" 'Stop=new' 'Setup=new' 'Left out=new' 'Fresh=new'
cat >"$root/report.md" <<'MD'
Claude Code's documentation has changed since the knowledge files were written. This table counts,
for each file, the sections it states that changed or were removed.

| File | Changed | Removed |
| --- | --- | --- |
| `hooks/placing.md` | 1 | 1 |
| `guidance/write-hooks.md` | 1 | 0 |
| `hooks/events.md` | 1 | 0 |

New sections that no file covers yet: 1.

To bring the files up to date, run `/knowledge refresh` in this repository.
MD
expect 'changed and removed sections are counted by file, a section in two parts or ledgers once' 0 \
  "$(cat "$root/report.md")" "$root/new.txt"

expect 'the same documentation reports nothing' 0 '' "$root/old.txt"

export_docs "$root/other.txt" 'Stop=old' 'Setup=old' 'Gone=old' 'Left out=new' 'Fresh=new'
expect 'a change no file states reports nothing' 0 '' "$root/other.txt"

expect 'a failed fetch stops the run' 1 '' "$root/none.txt"

mv "$root/ledger" "$root/moved"
expect 'a missing ledger directory is a usage error' 2 '' "$root/old.txt"

printf '%s of %s cases passed\n' "$((cases - failures))" "$cases"
[ "$failures" -eq 0 ]
