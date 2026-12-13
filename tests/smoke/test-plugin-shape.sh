#!/usr/bin/env bash
# The plugin's shape: the six skills, valid frontmatter, all model-invocable,
# one version everywhere, and no pointers to commands that no longer exist.

set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

REPO="$(cd "$SCRIPT_DIR/../.." && pwd)"
PLUGIN="$REPO/plugin/appmaker"

echo "=== plugin shape smoke tests ==="

assert_eq "exactly the six skills" "archive build grill init review task" "$(ls "$PLUGIN/skills" | sort | tr '\n' ' ' | sed 's/ $//')"

for s in archive build grill init review task; do
  F="$PLUGIN/skills/$s/SKILL.md"
  assert_file_exists "$s: SKILL.md" "$F"
  assert_eq "$s: frontmatter opens the file" "---" "$(head -1 "$F")"
  assert_eq "$s: name matches folder" "name: $s" "$(grep -m1 '^name:' "$F")"
  DESC=$(grep -m1 '^description:' "$F")
  assert_contains "$s: description says when to use it" "$DESC" ". Use "
  assert_eq "$s: model may invoke it" "0" "$(grep -c '^disable-model-invocation: true' "$F")"
  LINES=$(wc -l < "$F" | tr -d ' ')
  [ "$LINES" -le 120 ] && SHORT=yes || SHORT="no ($LINES lines)"
  assert_eq "$s: body stays short" "yes" "$SHORT"
done

# Bundled files that skills point at exist.
assert_file_exists "task: template asset" "$PLUGIN/skills/task/assets/backlog-item.md"
assert_file_exists "task: next-id script" "$PLUGIN/skills/task/scripts/next-id.sh"
assert_file_exists "init: materialize script" "$PLUGIN/scripts/init-materialize.sh"

# One version everywhere.
V=$(jq -r '.version' "$PLUGIN/.claude-plugin/plugin.json")
assert_eq "marketplace version matches plugin.json" "$V" "$(jq -r '.metadata.version' "$REPO/.claude-plugin/marketplace.json")"
assert_eq "README states the version" "1" "$(grep -c "^\*\*Version:\*\* $V\$" "$REPO/README.md")"

# No pointers to removed commands in what ships or in the README.
GONE='appmaker:(start|next|interview|prd|decompose|tdd|diagnose|qa|design-review|checklist|security-scan|context|feedback|glossary|debt|council|phase|afk|status|token-audit|grill-brownfield)'
HITS=$(grep -rEn "$GONE" "$PLUGIN" "$REPO/README.md" | grep -v 'Removed in 0.3' || true)
assert_eq "no references to removed commands" "" "$HITS"

print_summary
