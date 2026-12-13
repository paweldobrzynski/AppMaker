#!/usr/bin/env bash
# init-materialize.sh: fresh setup, re-run, and upgrade of a 0.2.x project.

set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

PLUGIN_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)/plugin/appmaker"
INIT="$PLUGIN_DIR/scripts/init-materialize.sh"
VERSION=$(jq -r '.version' "$PLUGIN_DIR/.claude-plugin/plugin.json")

echo "=== init-materialize smoke tests ==="

# Fresh project
T=$(setup_temp_dir)
echo '{"scripts":{"test":"x","lint":"y"}}' > "$T/package.json"
OUT=$(cd "$T" && bash "$INIT" 2>&1); RC=$?
assert_eq "fresh: exit 0" "0" "$RC"
assert_contains "fresh: reports setup" "$OUT" "set up"
for f in config.yaml constitution.md glossary.md memory/lessons.md memory/decisions.md hooks/session-start.sh .appmaker-version; do
  assert_file_exists "fresh: appmaker/$f" "$T/appmaker/$f"
done
assert_eq "fresh: version marker" "$VERSION" "$(cat "$T/appmaker/.appmaker-version")"
assert_contains "fresh: test command detected" "$(cat "$T/appmaker/config.yaml")" 'test_command: "npm test"'
assert_contains "fresh: lint command detected" "$(cat "$T/appmaker/config.yaml")" 'lint_command: "npm run lint"'
assert_eq "fresh: no typecheck without tsconfig" "typecheck_command:" "$(grep "^typecheck_command" "$T/appmaker/config.yaml")"
assert_contains "fresh: CLAUDE.md pointer" "$(cat "$T/CLAUDE.md")" "## AppMaker"
assert_contains "fresh: hook wired" "$(cat "$T/.claude/settings.json")" "appmaker/hooks/session-start.sh"
[ -d "$T/appmaker/backlog/done" ] && [ -d "$T/appmaker/features/archive" ] && DIRS=yes || DIRS=no
assert_eq "fresh: backlog and feature dirs" "yes" "$DIRS"

# Re-run keeps project-owned edits
echo "MY RULE" >> "$T/appmaker/constitution.md"
echo "- [001] my lesson" >> "$T/appmaker/memory/lessons.md"
echo "custom_key: 1" >> "$T/appmaker/config.yaml"
OUT=$(cd "$T" && bash "$INIT" 2>&1)
assert_contains "rerun: reports current" "$OUT" "already current"
assert_contains "rerun: constitution kept" "$(cat "$T/appmaker/constitution.md")" "MY RULE"
assert_contains "rerun: lessons kept" "$(cat "$T/appmaker/memory/lessons.md")" "my lesson"
assert_contains "rerun: config kept" "$(cat "$T/appmaker/config.yaml")" "custom_key: 1"
assert_eq "rerun: one CLAUDE.md pointer" "1" "$(grep -c '^## AppMaker' "$T/CLAUDE.md")"
assert_eq "rerun: hook wired once" "1" "$(grep -o 'session-start.sh' "$T/.claude/settings.json" | wc -l | tr -d ' ')"
rm -rf "$T"

# TypeScript project: typecheck only from the local install, never fetched
T=$(setup_temp_dir)
echo '{"devDependencies":{"typescript":"^5"}}' > "$T/package.json"; echo '{}' > "$T/tsconfig.json"
(cd "$T" && bash "$INIT" >/dev/null 2>&1)
assert_eq "ts: typecheck uses the local install only" 'typecheck_command: "npx --no-install tsc --noEmit"' "$(grep '^typecheck_command' "$T/appmaker/config.yaml")"
rm -rf "$T"
T=$(setup_temp_dir)
echo '{}' > "$T/package.json"; echo '{}' > "$T/tsconfig.json"
(cd "$T" && bash "$INIT" >/dev/null 2>&1)
assert_eq "ts: no typecheck when typescript is not declared" "typecheck_command:" "$(grep '^typecheck_command' "$T/appmaker/config.yaml")"
rm -rf "$T"

# Upgrade of a 0.2.x project
T=$(setup_temp_dir)
mkdir -p "$T/appmaker/backlog/done" "$T/appmaker/features/057-intake" "$T/appmaker/skills/tdd" "$T/appmaker/memory" "$T/.claude"
echo "0.2.30" > "$T/appmaker/.appmaker-version"
printf 'rigor_level: standard\ntest_command: "npm run t"\n' > "$T/appmaker/config.yaml"
echo "old item" > "$T/appmaker/backlog/394-thing.md"
echo "old done" > "$T/appmaker/backlog/done/2026-10-23-391-thing.md"
echo "old prd" > "$T/appmaker/features/057-intake/prd.md"
echo "old lessons" > "$T/appmaker/memory/lessons.md"
echo "old ref" > "$T/appmaker/skills/tdd/tests.md"
echo "# Mine" > "$T/CLAUDE.md"
echo '{"permissions":{"allow":["Bash(ls)"]}}' > "$T/.claude/settings.json"
OUT=$(cd "$T" && bash "$INIT" 2>&1)
assert_contains "upgrade: reports versions" "$OUT" "0.2.30 → $VERSION"
assert_eq "upgrade: version marker bumped" "$VERSION" "$(cat "$T/appmaker/.appmaker-version")"
assert_eq "upgrade: open item kept" "old item" "$(cat "$T/appmaker/backlog/394-thing.md")"
assert_eq "upgrade: done item kept" "old done" "$(cat "$T/appmaker/backlog/done/2026-10-23-391-thing.md")"
assert_eq "upgrade: feature kept" "old prd" "$(cat "$T/appmaker/features/057-intake/prd.md")"
assert_eq "upgrade: lessons kept" "old lessons" "$(cat "$T/appmaker/memory/lessons.md")"
assert_eq "upgrade: old config kept" 'test_command: "npm run t"' "$(grep '^test_command' "$T/appmaker/config.yaml")"
assert_file_exists "upgrade: leftovers not deleted" "$T/appmaker/skills/tdd/tests.md"
assert_contains "upgrade: CLAUDE.md keeps content" "$(cat "$T/CLAUDE.md")" "# Mine"
assert_contains "upgrade: CLAUDE.md gains pointer" "$(cat "$T/CLAUDE.md")" "## AppMaker"
SETTINGS=$(cat "$T/.claude/settings.json")
assert_contains "upgrade: settings keep permissions" "$SETTINGS" "Bash(ls)"
assert_contains "upgrade: settings gain hook" "$SETTINGS" "session-start.sh"
rm -rf "$T"

# Hook switched off
T=$(setup_temp_dir)
mkdir -p "$T/appmaker"
echo "session_hook_enabled: false" > "$T/appmaker/config.yaml"
(cd "$T" && bash "$INIT" >/dev/null 2>&1)
[ -f "$T/appmaker/hooks/session-start.sh" ] && HOOK=present || HOOK=absent
assert_eq "hook off: not installed" "absent" "$HOOK"
[ -f "$T/.claude/settings.json" ] && SET=present || SET=absent
assert_eq "hook off: settings untouched" "absent" "$SET"
rm -rf "$T"

print_summary
