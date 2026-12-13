---
name: task
description: Write one backlog item — the outcome, acceptance criteria that can be observed, what is excluded, and the risk level — into appmaker/backlog/. Use when work is agreed and needs a durable record before it is built, such as a feature slice, a bug or a piece of feedback. Splits larger work into several items that each deliver something usable.
---

# Task

A backlog item is the durable record of what was meant to exist. It outlives the session, lets a reviewer check the work against something other than the builder's own account, and is what `build` picks up.

A typo or a one-line fix needs no item. Just do it.

## Write the item

1. Allocate the id: `bash "${CLAUDE_SKILL_DIR}/scripts/next-id.sh"` (run from the project root; prints the next free number).
2. Copy `assets/backlog-item.md` from this skill to `appmaker/backlog/<id>-<slug>.md` and fill it in.

What makes an item good:

- **Outcome** names who can do what once it is done, in one or two sentences. Avoid file paths; they go stale.
- **Acceptance criteria** are each observable, and each says how it will be observed: a test, or a named human check ("operator sends a real invitation and receives it"). If you cannot say how you would see it hold, it is not a criterion yet.
- **Not included** lists the nearby things a reader might assume are in scope.
- **Notes** carries decisions already made (link the grill file) and constraints such as "without redeploying".

## Risk

Set `risk: high` when a mistake is hard to undo or reaches outside the team: it sends something to a real person, moves money, changes permissions or sign-in, migrates or deletes data, or writes to a live document. Everything else is `risk: low`.

High risk means an independent review before the item counts as finished, and the user's explicit word before anything irreversible is run.

## Splitting

Split when the work will not fit one sitting or when part of it can ship and be used on its own. Each item should leave something a person can use or see, cutting through every layer it needs, instead of one item per layer. Link items with `feature:` and order them with `blocked_by`. Do not split to look organised; one item is the normal case.

When several items form a feature, keep any shared notes in `appmaker/features/<NNN-slug>/notes.md`. A feature folder is optional.
