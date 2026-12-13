---
name: build
description: Implement one backlog item end to end — read it and the project's recorded lessons, trace everything the change touches, write the failing test first for behaviour, run the project's checks, tick each acceptance criterion only after seeing it hold, and close the item. Use when asked to build, implement or fix a backlog item, or to carry on with the next open one.
---

# Build

Carry one item in `appmaker/backlog/` from open to done without stopping for permission at each step. Stop only where the last section says to.

The item fixes the outcome and its limits. How to get there is yours: the approach, the structure, the design. The sections below say what must be true by the end and why, not the order to work in. If you see a better way to deliver the outcome than the item implies, take it and say so under Deviations. For anything with a look or a feel, make real design choices instead of reaching for the safest default. If you see a better outcome than the one asked for, deliver what was asked and raise the idea alongside it, so the user's goal is never silently swapped for yours.

## 1. Read

- The item. If `blocked_by` lists anything not done, say so and stop.
- `appmaker/memory/lessons.md` and, where present, `appmaker/memory/wiki/`. These record what went wrong before in this project; a lesson that applies becomes a test or a check in this build.
- `appmaker/constitution.md`, `appmaker/glossary.md`, and the feature's notes if `feature:` is set.

Items written by earlier AppMaker versions carry extra sections (Approved TDD Plan, Execution Record, Brownfield Impact Audit). Leave them as they are; do not backfill them.

Ask only about what the user alone knows: what they want, for whom, and where it lives. If the item leaves that open, ask before building, because a guess there costs a rebuild. Everything else is yours to decide; state the assumption in the Record and keep going.

## 2. Trace what the change touches

In existing code, before editing, search for every caller, reader and writer of what is about to change: hardcoded copies of a key or status, client-side mirrors of server rules, and second paths that do the same job (the PDF as well as the e-mail, the agent tool as well as the page). Decide for each hit whether it changes or stays, and why. Include the comments, docs and tests that state the fact being changed, such as a count or a list of callers; they go stale silently.

Read the acceptance criteria against the item's outcome before starting. A criterion worded more broadly than the outcome it serves is either more work than was meant or a criterion to narrow; settle which, and say so in the Record, instead of ticking it on a narrow reading.

This step earns its place: the defects that reached production in AppMaker projects mostly sat in the path nobody opened, not in the code that was edited.

## 3. Build

- For behaviour and bug fixes, write the failing test first, through the public interface, one behaviour at a time, and watch it fail. A test that has never been red proves nothing.
- Test against real boundaries where the claim depends on them. A fake more permissive than the real thing makes a green suite meaningless.
- For UI, take element locators from the running page, not from memory.
- Reuse the project's existing components and patterns. Prefer the simplest implementation that meets the criteria. For a new dependency or a change of architecture, compare the real options, choose, and record the choice and its reason in `appmaker/memory/decisions.md`; settle "does it work here?" with a small spike instead of an argument. Check with the user first only when the choice is hard to reverse or changes what they were promised.
- Mark a deliberate shortcut in the code where it is taken, with what it limits and how to upgrade it.

## 4. Verify

Run the commands in `appmaker/config.yaml` (`test_command`, `lint_command`, `typecheck_command`, `build_command`) or the project's own equivalents. Then exercise the outcome the way its user would; use a real browser when the claim depends on browser behaviour.

Tick a criterion only after observing it hold. Criteria that need a person stay unticked and are listed for the user with exactly what to do.

## 5. Close

Set `status: in_progress` when you start. When finished, append to the item:

```markdown
## Record

- Changed: <what, in a line or two>
- Checks: <commands run and their result>
- Deviations: <anything that differs from the item, or "none">
- Left for a person: <unticked criteria, or "none">
```

Then set `status: done`, add `completed: <date>`, and move the file to `appmaker/backlog/done/<YYYY-MM-DD>-<id>-<slug>.md` with `git mv`. Add any new domain terms to the glossary. If criteria are waiting on a person, leave the item open and say so.

For `risk: high`, or when the diff turned out to touch sending, money, permissions or live data, run the `review` skill before reporting the item as finished.

## Where to stop

Deploying to production, sending anything to real people, and destructive operations on data need the user's explicit word in this conversation; an earlier or general go-ahead does not count. Commits, branches and pull requests follow the project's own conventions.
