---
name: init
description: Set up or upgrade AppMaker in a project — creates appmaker/ (backlog, features, memory, glossary, constitution, config) from the plugin's resources without overwriting anything the project owns. Use when starting AppMaker in a new or existing project, or when appmaker/.appmaker-version is older than the plugin.
---

# Init

Run from the project root:

```bash
bash "${CLAUDE_SKILL_DIR}/../../scripts/init-materialize.sh"
```

The script is safe to re-run. It creates what is missing, never overwrites a file the project owns (constitution, glossary, memory, backlog, features, config), refreshes the session-start hook, adds the working agreement to the project's `CLAUDE.md` (so the habits hold in every session, with or without a skill being invoked), and writes the plugin version to `appmaker/.appmaker-version`.

Afterwards:

- Open `appmaker/config.yaml` and fill in any check command the script could not detect.
- In a fresh project, read `appmaker/constitution.md` with the user once; it is theirs to edit.
- The usual next step is the `grill` skill, then `task`.

## Upgrading from 0.2.x

Nothing is deleted and existing backlog items, feature folders and memory stay valid as they are.

The script leaves an existing `## AppMaker` section in `CLAUDE.md` alone. Replace that old section with the current one from `${CLAUDE_SKILL_DIR}/../../resources/claude-md-section.md`, keeping anything project-specific the owner added under it.

Version 0.3 no longer uses these plugin-owned leftovers: `appmaker/skills/`, `appmaker/templates/`, `appmaker/hooks/glossary-extract.sh`, and the report folders `afk/`, `phase-plans/`, `checklists/`, `diagnostics/`, `decisions/`, `security/`, `debt/`. List the ones that exist, note which hold project-written reports, and remove them only if the user agrees. Extra keys in an older `config.yaml` are ignored.
