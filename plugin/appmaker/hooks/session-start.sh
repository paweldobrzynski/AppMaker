#!/usr/bin/env bash
# AppMaker session-start hook.
# Prints a one-line status when a session opens in an AppMaker project.
# Silent when there is no appmaker/ folder. Never blocks the session.

set +e

[ -d appmaker ] || exit 0

VERSION="$(cat appmaker/.appmaker-version 2>/dev/null || echo '?')"

OPEN=0
HIGH=0
for f in appmaker/backlog/*.md; do
  [ -f "$f" ] || continue
  grep -q "^status: done" "$f" 2>/dev/null && continue
  OPEN=$((OPEN + 1))
  grep -q "^risk: high" "$f" 2>/dev/null && HIGH=$((HIGH + 1))
done

# Newest active feature folder (names are zero-padded, so reverse sort = newest).
FEATURE=""
for d in $(ls -1d appmaker/features/*/ 2>/dev/null | sort -r); do
  name="$(basename "$d")"
  [ "$name" = "archive" ] && continue
  FEATURE="$name"
  break
done

LINE="▸ AppMaker v$VERSION │ $OPEN open"
[ "$HIGH" -gt 0 ] && LINE="$LINE ($HIGH high-risk)"
[ -n "$FEATURE" ] && LINE="$LINE │ feature $FEATURE"
echo "$LINE"
exit 0
