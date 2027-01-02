#!/usr/bin/env bash
# Runs docs-packets.sh on two small exports and two ledgers, and compares each packet with the expected one.
# BASH_UNDER_TEST picks the shell that runs the script, such as macOS's /bin/bash 3.2.

# shellcheck disable=SC2016  # Backticks in the expected text are Markdown.

set -euo pipefail

scripts="$(cd "$(dirname "$0")" && pwd)"
shell=${BASH_UNDER_TEST:-bash}
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

failures=0
cases=0

# Compares a file with the expected text.
expect() {
  cases=$((cases + 1))
  if [ -f "$2" ] && [ "$(cat "$2")" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s\n' "$1"
    diff <(printf '%s\n' "$3") "$2" | sed 's/^/  /' || true
    failures=$((failures + 1))
  fi
}

mkdir "$root/old" "$root/new" "$root/ledger"
cat >"$root/old/llms-full.txt" <<'EOF'
# Hooks
Source: https://code.claude.com/docs/en/hooks

Intro.
## Stop
It runs once.
Same line.
## Gone
Old fact.
## Renamed
Moved text.
## Left out
One.
## Dropped
Two.
## No row
Five.
EOF
cat >"$root/new/llms-full.txt" <<'EOF'
# Hooks
Source: https://code.claude.com/docs/en/hooks

Intro.
## Stop
It runs twice.
Same line.
## New name
Moved text.
## Left out
Three.
## Brand new
Four.
## No row
Six.
EOF
for side in old new; do
  "$shell" "$scripts/docs-toc.sh" "$root/$side/llms-full.txt" >"$root/$side/toc.tsv"
  "$shell" "$scripts/docs-fingerprint.sh" "$root/$side/llms-full.txt" "$root/$side/toc.tsv" \
    >"$root/$side/fingerprints.tsv"
done
{
  printf 'page\theading\tdecision\tfile\treason\n'
  printf 'hooks\tHooks\tincluded\tevents.md\t\n'
  printf 'hooks\tStop\tincluded\tevents.md\tthe first sentence\n'
  printf 'hooks\tStop\tincluded\tevents.md\tthe second sentence\n'
  printf 'hooks\tStop\texcluded\t\tthe rest\n'
  printf 'hooks\tGone\tincluded\tevents.md\t\n'
  printf 'hooks\tLeft out\texcluded\t\trepeats Stop\n'
  printf 'hooks\tDropped\texcluded\t\trepeats Stop\n'
} >"$root/ledger/hooks.tsv"
printf 'page\theading\tdecision\tfile\treason\nhooks\tStop\tincluded\twrite.md\t\n' >"$root/ledger/guidance.tsv"

"$shell" "$scripts/docs-packets.sh" "$root/old" "$root/new" "$root/ledger" "$root/out"

expect 'a topic file gets its changed and removed sections, each once' "$root/out/hooks/events.md" \
  '## changed: hooks › Stop

- Ledger: the first sentence
- Ledger: the second sentence

Lines 5 to 7 of the new export.

---
It runs [-once.-]{+twice.+}

## removed: hooks › Gone

- Ledger: the whole section

Removed. The old text was:

Old fact.'
expect 'the excluded packet gives each reason' "$root/out/hooks/excluded.md" \
  '## changed: hooks › Stop

- Ledger: the rest

Lines 5 to 7 of the new export.

---
It runs [-once.-]{+twice.+}

## changed: hooks › Left out

- Ledger: repeats Stop

Lines 10 to 11 of the new export.

---
[-One.-]{+Three.+}'
expect 'a section two types own is in both' "$root/out/guidance/write.md" \
  '## changed: hooks › Stop

- Ledger: the whole section

Lines 5 to 7 of the new export.

---
It runs [-once.-]{+twice.+}'
expect 'a changed section no ledger lists has a packet of its own' "$root/out/unlisted.md" \
  '## changed: hooks › No row

- Ledger: no row

Lines 14 to 15 of the new export.

---
[-Five.-]{+Six.+}'
expect 'an excluded section that was removed is listed' "$root/out/gone.tsv" $'hooks\thooks\tDropped'
expect 'new sections are listed, with where the same text was' "$root/out/added.tsv" \
  $'hooks\t2\tNew name\t8\t9\thooks › Renamed\nhooks\t2\tBrand new\t12\t13\t'

# A table of 100 rows, every one changed: 11 KB of changes, of which each file gets the rows it names.
for side in old new; do
  mkdir "$root/long-$side"
  {
    printf '# Variables\nSource: https://code.claude.com/docs/en/env-vars\n\n'
    for i in $(seq 1 100); do printf '| `VAR_%s_X` | The %s value of this variable, which a long row describes in full here |\n\n' "$i" "$side"; done
  } >"$root/long-$side/llms-full.txt"
  "$shell" "$scripts/docs-toc.sh" "$root/long-$side/llms-full.txt" >"$root/long-$side/toc.tsv"
  "$shell" "$scripts/docs-fingerprint.sh" "$root/long-$side/llms-full.txt" "$root/long-$side/toc.tsv" \
    >"$root/long-$side/fingerprints.tsv"
done
mkdir "$root/long-ledger"
{
  printf 'page\theading\tdecision\tfile\treason\n'
  printf 'env-vars\tVariables\tincluded\tkeys.md\tthe `VAR_7_X` row\n'
  printf 'env-vars\tVariables\tincluded\tall.md\t\n'
  printf 'env-vars\tVariables\texcluded\t\tthe rest\n'
} >"$root/long-ledger/settings.tsv"
"$shell" "$scripts/docs-packets.sh" "$root/long-old" "$root/long-new" "$root/long-ledger" "$root/long"
expect 'of a long diff, a file gets the changes its ledger names' "$root/long/settings/keys.md" \
  '## changed: env-vars › Variables

- Ledger: the `VAR_7_X` row

Lines 1 to 203 of the new export.

---
| `VAR_7_X` | The [-old-]{+new+} value of this variable, which a long row describes in full here |
---
99 more changes hold no name the ledger gives. Read the section for those.'
expect 'of a long diff, an excluded row gets none' "$root/long/settings/excluded.md" \
  '## changed: env-vars › Variables

- Ledger: the rest

Lines 1 to 203 of the new export.

The diff is long, and is not shown. Read the section.'
cases=$((cases + 1))
if [ "$(grep -c '{+new+}' "$root/long/settings/all.md")" = 100 ]; then
  printf 'ok   a file that owns the whole section gets its long diff in full\n'
else
  printf 'FAIL a file that owns the whole section gets its long diff in full\n'
  failures=$((failures + 1))
fi

status=0
"$shell" "$scripts/docs-packets.sh" "$root/old" "$root/new" "$root/ledger" "$root/out" 2>/dev/null || status=$?
cases=$((cases + 1))
if [ "$status" = 2 ]; then
  printf 'ok   an existing output directory is a usage error\n'
else
  printf 'FAIL an existing output directory: want exit 2, got %s\n' "$status"
  failures=$((failures + 1))
fi

printf '%s of %s cases passed\n' "$((cases - failures))" "$cases"
[ "$failures" -eq 0 ]
