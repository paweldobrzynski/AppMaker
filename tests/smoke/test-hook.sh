#!/usr/bin/env bash
# session-start hook: silent outside AppMaker projects; one status line inside.

set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

HOOK="$(cd "$SCRIPT_DIR/../.." && pwd)/plugin/appmaker/hooks/session-start.sh"

echo "=== session-start hook smoke tests ==="

T=$(setup_temp_dir)
OUT=$(cd "$T" && bash "$HOOK" 2>&1); RC=$?
assert_eq "no appmaker/: exit 0" "0" "$RC"
assert_eq "no appmaker/: silent" "" "$OUT"
rm -rf "$T"

T=$(setup_temp_dir)
mkdir -p "$T/appmaker"
echo "0.3.0" > "$T/appmaker/.appmaker-version"
OUT=$(cd "$T" && bash "$HOOK" 2>&1)
assert_eq "empty project" "▸ AppMaker v0.3.0 │ 0 open" "$OUT"
rm -rf "$T"

T=$(setup_temp_dir)
mkdir -p "$T/appmaker/backlog/done" "$T/appmaker/features/001-old" "$T/appmaker/features/003-newest" "$T/appmaker/features/archive/2026-01-01-002-x"
echo "0.3.0" > "$T/appmaker/.appmaker-version"
printf 'status: open\nrisk: low\n'  > "$T/appmaker/backlog/010-a.md"
printf 'status: open\nrisk: high\n' > "$T/appmaker/backlog/011-b.md"
printf 'status: in_progress\n'      > "$T/appmaker/backlog/012-c.md"
printf 'status: done\n'             > "$T/appmaker/backlog/013-d.md"
printf 'status: done\n'             > "$T/appmaker/backlog/done/2026-01-01-009-e.md"
OUT=$(cd "$T" && bash "$HOOK" 2>&1)
assert_eq "counts open, high-risk, newest feature" "▸ AppMaker v0.3.0 │ 3 open (1 high-risk) │ feature 003-newest" "$OUT"
assert_eq "one line only" "1" "$(printf '%s\n' "$OUT" | wc -l | tr -d ' ')"
rm -rf "$T"

print_summary
