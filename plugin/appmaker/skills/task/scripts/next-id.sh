#!/usr/bin/env bash
# Prints the next free backlog id (zero-padded to 3 digits), run from the project root.
# Looks at open items (NNN-slug.md) and closed ones, which are named either
# NNN-slug.md or YYYY-MM-DD-NNN-slug.md in appmaker/backlog/done/.
set -u

max=0
for f in appmaker/backlog/*.md appmaker/backlog/done/*.md; do
  [ -f "$f" ] || continue
  name=$(basename "$f")
  # Drop a leading date prefix, then take the leading number.
  name=$(printf '%s' "$name" | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}-//')
  num=$(printf '%s' "$name" | sed -nE 's/^([0-9]+)[-.].*/\1/p')
  [ -n "$num" ] || continue
  num=$((10#$num))
  [ "$num" -gt "$max" ] && max=$num
done

printf '%03d\n' $((max + 1))
