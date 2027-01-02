#!/usr/bin/env bash
# Prints the `## Topics` section of a tool type's knowledge index: every topic file, in the order the type's topic
# list gives, with the task it serves and, under it, each of its `##` sections with its first and last line. An agent
# reads the index, then only the lines its task needs. It needs the line numbers because a session can lack the Grep
# tool, and a search through Bash in a plugin's directory needs the user's permission.
#
# Usage: knowledge-index.sh <type-dir> <topics.md>
#   <type-dir>   a tool type's knowledge directory, such as plugins/agent-setup/reference/instructions
#   <topics.md>  its topic list, such as maintenance/topics/instructions.md
# Exit status: 0 on success, 1 when a listed topic file is missing, 2 on a usage error.

set -euo pipefail

if [ $# -ne 2 ] || [ ! -d "$1" ] || [ ! -f "$2" ]; then
  echo 'usage: knowledge-index.sh <type-dir> <topics.md>' >&2
  exit 2
fi
dir=${1%/}

# Wraps each list item at 120 characters, continuing on lines indented two spaces deeper than its marker.
wrap() {
  awk '
    {
      match($0, /^ */); lead = substr($0, 1, RLENGTH)
      line = ""; n = split(substr($0, RLENGTH + 1), words, " ")
      for (i = 1; i <= n; i++) {
        if (line != "" && length(line) + 1 + length(words[i]) > 120) { print line; line = lead "  " words[i] }
        else line = (line == "" ? lead words[i] : line " " words[i])
      }
      print line
    }
  '
}

printf '## Topics\n'
# Each topic line reads "- `name.md`: task", possibly wrapped onto indented lines.
# shellcheck disable=SC2016 # The backticks are literal Markdown, not command substitution.
awk '
  /^- `[a-z0-9-]+\.md`:/ {
    if (name) print name "\t" task
    match($0, /`[^`]+`/); name = substr($0, RSTART + 1, RLENGTH - 2)
    sub(/^- `[^`]+`: */, ""); task = $0
    next
  }
  name && /^  / { sub(/^ +/, ""); task = task " " $0; next }
  { if (name) print name "\t" task; name = "" }
  END { if (name) print name "\t" task }
' "$2" | while IFS=$'\t' read -r name task; do
  if [ ! -f "$dir/$name" ]; then
    echo "knowledge-index: $2 lists $name, which does not exist" >&2
    exit 1
  fi
  printf '\n- [%s](%s): %s\n' "$name" "$name" "$task" | wrap
  awk '
    function entry() { if (heading != "") printf "  - %s (%d-%d)\n", heading, start, last }
    /^[ \t]*(```|~~~)/ {
      mark = $0; sub(/^[ \t]*/, "", mark)
      tick = substr(mark, 1, 1); size = 0
      while (substr(mark, size + 1, 1) == tick) size++
      # A fence closes only on its own character, at least as many of them, and nothing after
      if (!fence) { fence = size; opener = tick }
      else if (tick == opener && size >= fence && substr(mark, size + 1) ~ /^[ \t]*$/) fence = 0
    }
    !fence && /^## / {
      entry()
      heading = $0 == "## Contents" ? "" : substr($0, 4)
      start = NR
    }
    /[^ \t]/ { last = NR }
    END { entry() }
  ' "$dir/$name" | wrap
done
