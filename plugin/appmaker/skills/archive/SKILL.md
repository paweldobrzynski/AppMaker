---
name: archive
description: Close out a finished feature or batch of backlog items — confirm nothing is left open, write what was learned into appmaker/memory/lessons.md, record hard-to-reverse decisions, and move the feature folder to the archive. Use when every item of a feature is done, or when asked to archive or wrap up finished work.
---

# Archive

Archiving is where a project's memory gets written. The file moves are housekeeping; the lessons are the point, because `build` and `review` read them on every later item.

## 1. Check nothing is open

Find the items linked to the feature (`feature: <NNN-slug>` in `appmaker/backlog/` and `appmaker/backlog/done/`). Stop and list them if any is not `done`, or if a `risk: high` item has no `## Review` with PASS or a recorded override. The user may tell you to archive anyway; record `archive: forced` and the reason in the feature's notes.

Feature folders from earlier AppMaker versions hold `prd.md`, `decomposition.md` and similar files. They are fine as they are; nothing is required to be present.

## 2. Write the lessons

Draft them from what actually happened: review findings, the Deviations lines in the items' Records, defects found after the fact, and anything the user corrected along the way. Do not interview the user for them; ask one question only when something that happened is unexplained.

Append to `appmaker/memory/lessons.md` as one-line bullets prefixed with the feature id:

```markdown
- [057] A fix answers the class, not the instance — otherwise each review round reopens what the last fix narrowed.
```

Keep a lesson only if it would change how the next item is built or reviewed. A feature that taught nothing new gets no bullets.

## 3. Record decisions

Add to `appmaker/memory/decisions.md` only decisions that are both hard to reverse and surprising without context:

```markdown
### <YYYY-MM-DD> — <title>
**Feature:** <NNN-slug>
**Decision:** <what was chosen>
**Why:** <the trade-off and what was rejected>
**Consequences:** <what this constrains later>
```

## 4. Move

`git mv appmaker/features/<NNN-slug> appmaker/features/archive/<YYYY-MM-DD>-<NNN-slug>`, and move any linked item still sitting in `appmaker/backlog/` to `backlog/done/` with its date prefix. Items without a feature have nothing to move.

Archived folders are not edited afterwards.

## 5. Report

Two or three lines: what was archived, how many items, the lessons added (quote them, so the user can correct one on the spot).
