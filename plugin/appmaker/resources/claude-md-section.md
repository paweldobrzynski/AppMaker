## AppMaker

`appmaker/` is this project's notebook: what was meant to exist and what earlier work taught.

- `appmaker/backlog/` holds the work items, each with an outcome and observable acceptance criteria; finished ones move to `backlog/done/`.
- `appmaker/memory/lessons.md` records what went wrong before. Read it before building or reviewing here.
- `appmaker/constitution.md` holds the project's rules; `appmaker/glossary.md` its vocabulary.

Working agreement:

- Ask only what the owner alone knows: what they want, for whom, where it lives. Decide the rest and say what you chose.
- Work that is more than a small fix gets a backlog item first. Tick a criterion only after seeing it hold.
- Before changing existing behaviour, find every caller, mirror and second path of what changes.
- Work that is irreversible, reaches a real person, or touches money, permissions or live data gets an independent review by a fresh reviewer before it counts as finished.
- When a feature closes, add what it taught to `lessons.md`, one line each.
- Deploying to production, sending to real people and destructive data operations need the owner's explicit word each time.
