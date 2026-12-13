---
name: grill
description: Interview the user until the outcome is unambiguous — one question at a time, each with a recommended answer — before anything is specified or built. Use when a request leaves open what should exist, for whom, or where it lives; when starting a new project or feature; or when the user says "grill me". In an existing project it reads the code and the project's memory first.
---

# Grill

The one thing no amount of reading can tell you is what the user actually wants. Grill exists to find that out before work starts, because a feature built on a wrong assumption gets rebuilt.

Ask only what the user alone can answer: intent, audience, taste, constraints from their world. Technical and design choices you can make well yourself are not questions; make them, say what you chose, and move on. A short grill that settles three real unknowns beats a long one that makes the user decide things they hired you to decide.

## Read before asking

Never ask for a fact you can look up. When `appmaker/` exists, read `glossary.md`, `constitution.md`, `memory/lessons.md` and `memory/decisions.md`, then the code around the topic. Use the glossary's terms; if what you read contradicts how the user frames the request, say so instead of quietly agreeing.

## Product-shape questions come first

For anything a person will use, settle these before data models or edge cases. They are the questions whose absence has caused finished, passing work to be redirected:

1. **Which surface** the person uses for this — even when a page for it already exists. Do not anchor on the existing screen.
2. **What they type or click**, and what travels together in one action.
3. **What happens when they give no instruction** — bare input, empty field, nothing selected.
4. **Every kind of input** they will really hand over (photos, scans, DOCX, forwarded e-mails), not only the tidy one.
5. **Which model, provider or service** does the work, and which key or account the environment actually has.

Before proposing a flow or integration, check how the leading products solve the same problem and whether the vendor already ships a component for it. Recommend the common pattern and name the reference; propose something bespoke only when you can say why the standard does not fit.

## How to ask

- One question per turn. Later questions depend on earlier answers.
- Plain language, context first: say what the question is about and why it matters before asking it.
- Always give your recommended answer and one line of why. The user confirms, rejects or refines.
- Resolve the decisions other decisions depend on first.

Stop when every branch is resolved, when the user says enough, or when further answers would no longer change what gets built.

## Write the decisions down

If `appmaker/` exists, save the outcome to `appmaker/context/<YYYY-MM-DD>-<topic>-grill.md`: the decisions and their reasons as short bullets, plus anything explicitly left open. Decisions, not a transcript. Add new domain terms to `appmaker/glossary.md`.

Then offer the next step: the `task` skill turns these decisions into backlog items.
