#!/usr/bin/env bash
# next-id.sh: next free backlog id across open and closed items, old and new file naming.

set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

NEXT="$(cd "$SCRIPT_DIR/../.." && pwd)/plugin/appmaker/skills/task/scripts/next-id.sh"

echo "=== next-id smoke tests ==="

T=$(setup_temp_dir)
assert_eq "no appmaker/ at all" "001" "$(cd "$T" && bash "$NEXT")"
mkdir -p "$T/appmaker/backlog/done"
assert_eq "empty backlog" "001" "$(cd "$T" && bash "$NEXT")"

touch "$T/appmaker/backlog/007-a.md" "$T/appmaker/backlog/008-b.md"
assert_eq "open items only" "009" "$(cd "$T" && bash "$NEXT")"

touch "$T/appmaker/backlog/done/2026-10-23-391-upload.md"
assert_eq "dated done item wins; date is not read as an id" "392" "$(cd "$T" && bash "$NEXT")"

touch "$T/appmaker/backlog/done/394-undated.md"
assert_eq "undated done item" "395" "$(cd "$T" && bash "$NEXT")"

touch "$T/appmaker/backlog/README.md" "$T/appmaker/backlog/done/2026-11-01-notes.md"
assert_eq "files without an id are ignored" "395" "$(cd "$T" && bash "$NEXT")"

touch "$T/appmaker/backlog/1002-big.md"
assert_eq "four-digit ids" "1003" "$(cd "$T" && bash "$NEXT")"
rm -rf "$T"

print_summary
