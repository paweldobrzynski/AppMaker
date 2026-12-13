# AppMaker

**A project notebook and a short working agreement for building software with Claude Code.**

**Version:** 0.3.0

AppMaker keeps the things a capable model cannot recover from the code: what was meant to exist, what earlier work taught, and where the owner's hard limits are. It does not tell the model how to work.

## What it puts in a project

```
your-project/
├── CLAUDE.md                  ← gains a short "AppMaker" working agreement
└── appmaker/
    ├── backlog/               ← one file per work item: outcome, observable criteria, risk
    │   └── done/
    ├── features/              ← optional shared notes for multi-item work
    │   └── archive/
    ├── memory/
    │   ├── lessons.md         ← one line per lesson; read before every build and review
    │   └── decisions.md       ← hard-to-reverse decisions and why
    ├── context/               ← grill outcomes
    ├── constitution.md        ← the project's few rules
    ├── glossary.md            ← the project's vocabulary
    └── config.yaml            ← the project's check commands
```

The working agreement lives in `CLAUDE.md` because that file is loaded in every session. The habits hold whether or not anyone invokes a skill.

## Skills

All six can be invoked by the model or typed as `/appmaker:<name>`.

| Skill | What it is for |
|---|---|
| `init` | Set up or upgrade `appmaker/` without overwriting anything the project owns |
| `grill` | Find out what the owner actually wants: one question at a time, with a recommendation |
| `task` | Write a backlog item with an outcome, observable criteria and a risk level |
| `build` | Carry one item from open to done |
| `review` | Independent review against the item's criteria and the project's lessons |
| `archive` | Close a feature and write down what it taught |

Each skill states the outcome and the limits, with the reason for each. The method is left to the model.

## Install

```bash
claude --plugin-dir /path/to/AppMaker/plugin/appmaker
```

Then ask for `init` in the project, or type `/appmaker:init`.

## Why it is this small

Versions up to 0.2.30 ran a full lifecycle of 25 commands with gates at each step. That design compensated for models that skipped steps, lost context and needed their plans checked. In a mature project it produced nearly as many lines of process documents as of production code, and most commands could only be started by the user typing them, which made the user the bottleneck.

What survived the review of that experience, because it is independent of how capable the model is:

- **The owner's intent** has to be asked for. No amount of reading reveals it.
- **A written item with observable criteria** gives a reviewer something to check other than the builder's own account.
- **An independent reviewer** catches defects the builder reads past. Recorded lessons from real projects credit it with finding serious bugs.
- **Lessons** are the project's memory across sessions.
- **The owner's word** before anything irreversible is a matter of authority, not capability.

Removed in 0.3: the interview → PRD → decomposition chain, TDD plan checks and execution records, checklists, the decision council, the phase orchestrator and AFK runner, context packets, the debt ledger, token audits, the status command and the Studio UI. Claude Code's own planning, code review, security review, multi-agent workflows and memory cover that ground. The 0.2 design documents are in `history/v0.2/`.

## Upgrading a 0.2.x project

Run `init`. Nothing is deleted; existing backlog items, feature folders and memory remain valid. The skill lists the plugin-owned leftovers that are no longer used and removes them only with agreement.

## Tests

```bash
bash tests/smoke/run-all.sh
```

## Credits

The grill pattern comes from [Matt Pocock's skills](https://github.com/mattpocock/skills); the feature folder and archive flow from [OpenSpec](https://github.com/Fission-AI/OpenSpec); the constitution from [Spec Kit](https://github.com/github/spec-kit). See `REFERENCES.md`.
