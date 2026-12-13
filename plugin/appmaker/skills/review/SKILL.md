---
name: review
description: Independent review of finished work by a fresh reviewer that has not seen the builder's reasoning — checks the diff against the backlog item's acceptance criteria and the project's recorded lessons, then records PASS or FAIL on the item. Use after building a high-risk item, before archiving a feature, or when asked to review an item, a feature or the current diff.
---

# Review

The builder is the worst-placed reader of its own work: it knows what the code was meant to do and reads that into it. Review hands the work to a reader without that knowledge.

Scope is one of: a backlog item id, `feature <NNN>`, or the current diff.

## 1. Gather evidence yourself

Run the project's checks and keep the output. The reviewer reads that output instead of running the suite, because a second full run alongside yours makes suites flaky and a reviewer's sandbox often cannot execute them at all.

## 2. Brief a fresh reviewer

Start a subagent with the Agent tool (`review_subagent` from `appmaker/config.yaml`, otherwise a general-purpose one). Give it:

- the path of the backlog item (or items, for a feature),
- how to see the change (`git diff <base>...HEAD`, or the working tree),
- the paths of `appmaker/memory/lessons.md` and `appmaker/constitution.md`,
- the check output from step 1.

Do not give it your summary, your explanation of the design or your view of whether it is right. A reviewer handed the builder's account tends to confirm it.

Ask it to report:

1. For each acceptance criterion, whether the code and tests show it holds, citing file and line. "A test exists" is not enough; the test has to be able to fail for the right reason.
2. Defects the change introduces, each with a concrete failure scenario.
3. Callers, mirrors and second paths of anything whose contract changed that the diff did not touch.
4. Any recorded lesson that this change repeats.
5. Work outside the item's scope.

Each finding is either **critical** (wrong behaviour, data loss, a criterion not met) or a **note**.

## 3. Check the findings

Confirm each critical finding against the code before acting on it; reviewers produce false alarms. Drop what does not hold and say that you dropped it.

## 4. Record

Append to the backlog item (for a feature, write `appmaker/features/<NNN-slug>/review.md`):

```markdown
## Review

<YYYY-MM-DD> — PASS | FAIL
- critical: <finding> — <file:line>
- note: <finding>
```

PASS means no confirmed critical finding remains.

## On FAIL

Fix the class of problem, not the single instance the reviewer happened to name, then review the fixes and what they touch instead of starting over. If two rounds reopen the same area, stop and re-examine the approach with the user; another round of patching will not converge.

Never record PASS over an open critical finding. The user may override; record `review: overridden` and the reason in the item.

For the deepest bug hunt on a critical change, the built-in `/code-review` at a higher effort level goes further on correctness. This review adds what that one cannot know: the item's criteria and the project's lessons.
