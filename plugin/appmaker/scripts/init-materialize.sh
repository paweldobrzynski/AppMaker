#!/usr/bin/env bash
# Creates or upgrades the appmaker/ tree in the current project from plugin resources.
# Idempotent: creates what is missing, never overwrites project-owned files.
# The plugin version comes from plugin.json (single source of truth).

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RESOURCES_DIR="$PLUGIN_ROOT/resources"
PLUGIN_MANIFEST="$PLUGIN_ROOT/.claude-plugin/plugin.json"

if command -v jq >/dev/null 2>&1; then
  PLUGIN_VERSION=$(jq -r '.version' "$PLUGIN_MANIFEST")
else
  PLUGIN_VERSION=$(grep -m1 '"version"' "$PLUGIN_MANIFEST" | sed -E 's/.*"version"[^"]*"([^"]+)".*/\1/')
fi
[ -z "$PLUGIN_VERSION" ] && { echo "✗ Could not read version from $PLUGIN_MANIFEST" >&2; exit 1; }

PREVIOUS_VERSION="$(cat appmaker/.appmaker-version 2>/dev/null || true)"

mkdir -p appmaker/{backlog/done,features/archive,memory,context,hooks}

# Config: only when absent.
if [ ! -f appmaker/config.yaml ]; then
  sed "s/\${VERSION}/$PLUGIN_VERSION/g" "$RESOURCES_DIR/config.yaml.template" > appmaker/config.yaml
fi

# Fill in check commands that are still empty.
patch_cmd() {
  local key="$1" value="$2"
  grep -qE "^${key}:[[:space:]]*$" appmaker/config.yaml 2>/dev/null && \
    sed -i.bak -E "s|^${key}:[[:space:]]*\$|${key}: \"${value}\"|" appmaker/config.yaml && \
    rm -f appmaker/config.yaml.bak
}
if [ -f package.json ]; then
  patch_cmd test_command "npm test"
  grep -q '"lint"' package.json && patch_cmd lint_command "npm run lint"
  # --no-install: never fetch a package from the registry; only when the project declares TypeScript.
  [ -f tsconfig.json ] && grep -q '"typescript"' package.json && patch_cmd typecheck_command "npx --no-install tsc --noEmit"
  grep -q '"build"' package.json && patch_cmd build_command "npm run build"
elif [ -f pyproject.toml ]; then
  patch_cmd test_command "pytest"
  patch_cmd lint_command "ruff check"
elif [ -f Cargo.toml ]; then
  patch_cmd test_command "cargo test"
  patch_cmd lint_command "cargo clippy"
elif [ -f go.mod ]; then
  patch_cmd test_command "go test ./..."
fi

# Project-owned seeds: only when absent.
[ -f appmaker/constitution.md ] || cp "$RESOURCES_DIR/constitution.md.seed" appmaker/constitution.md

[ -f appmaker/glossary.md ] || \
  printf '# Glossary\n\nThe project'"'"'s own terms, one per line: **term** — meaning.\n' > appmaker/glossary.md

[ -f appmaker/memory/lessons.md ] || \
  printf '# Lessons\n\nOne line each, prefixed with the feature or item id. Read by build and review; written by archive.\n' > appmaker/memory/lessons.md

[ -f appmaker/memory/decisions.md ] || \
  printf '# Decisions\n\nOnly decisions that are hard to reverse and surprising without context.\n' > appmaker/memory/decisions.md

# Session-start hook (plugin-owned: refreshed on every run unless switched off).
HOOK_ENABLED=$(grep -E '^session_hook_enabled:' appmaker/config.yaml 2>/dev/null | awk '{print $2}' | head -1)
HOOK_CMD="bash appmaker/hooks/session-start.sh"
if [ "${HOOK_ENABLED:-true}" = "true" ]; then
  cp "$PLUGIN_ROOT/hooks/session-start.sh" appmaker/hooks/session-start.sh
  chmod +x appmaker/hooks/session-start.sh
  mkdir -p .claude
  if [ ! -f .claude/settings.json ]; then
    printf '{\n  "hooks": {\n    "SessionStart": [\n      { "matcher": "", "hooks": [ { "type": "command", "command": "%s" } ] }\n    ]\n  }\n}\n' "$HOOK_CMD" > .claude/settings.json
  elif grep -qF "$HOOK_CMD" .claude/settings.json; then
    :
  elif command -v jq >/dev/null 2>&1; then
    cp .claude/settings.json .claude/settings.json.bak
    jq --arg cmd "$HOOK_CMD" \
      '.hooks.SessionStart = ((.hooks.SessionStart // []) + [{"matcher":"","hooks":[{"type":"command","command":$cmd}]}])' \
      .claude/settings.json.bak > .claude/settings.json
  else
    echo "⚠ .claude/settings.json exists and jq is not installed: add the SessionStart hook by hand:"
    echo "    $HOOK_CMD"
  fi
fi

# Working agreement in the project's CLAUDE.md. CLAUDE.md is always loaded, so the
# habits hold even in a session where no AppMaker skill is invoked.
AGREEMENT="$RESOURCES_DIR/claude-md-section.md"
if [ ! -f CLAUDE.md ]; then
  cat "$AGREEMENT" > CLAUDE.md
elif ! grep -q '^## AppMaker' CLAUDE.md; then
  printf '\n' >> CLAUDE.md
  cat "$AGREEMENT" >> CLAUDE.md
fi

echo "$PLUGIN_VERSION" > appmaker/.appmaker-version

if [ -z "$PREVIOUS_VERSION" ]; then
  echo "✓ AppMaker $PLUGIN_VERSION set up in appmaker/"
elif [ "$PREVIOUS_VERSION" = "$PLUGIN_VERSION" ]; then
  echo "✓ AppMaker $PLUGIN_VERSION already current; missing pieces restored"
else
  echo "✓ AppMaker upgraded $PREVIOUS_VERSION → $PLUGIN_VERSION (project files untouched)"
fi
