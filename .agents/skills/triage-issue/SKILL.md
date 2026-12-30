---
name: triage-issue
description: Analyze a GitHub issue for scope, duplicates, dependencies, decisions, acceptance criteria, required skills, and delivery readiness. Use when a new or unclear issue must become actionable; do not implement the issue or invent missing product decisions.
---

# Triage Issue

Turn an issue into a decision-complete, dependency-aware unit of work.

Read [the repository workflow](../../../.agents/workflow/agent-workflow.md) before reading or updating live issue state.

## Modes

- Analysis is read-only by default.
- When the user explicitly asks to triage the live GitHub issue, updating that issue's status, metadata, and triage summary is in scope.
- Triage never authorizes implementation.
- When invoked from `/pick-next`, the user's acceptance of the presented findings authorizes the live issue update.

## Investigate

Read the issue, parent initiative, related issues, repository instructions, the glossary and ADRs (paths in the Spec section of `.agents/project.md`), relevant code, and live GitHub metadata. Use the glossary's terms. Determine:

- the user or product outcome;
- in-scope and out-of-scope work;
- duplicates or overlapping work;
- native dependencies and parallel-safe relationships;
- testable acceptance criteria;
- required product or architectural decisions;
- required domain skills;
- the size, with its reason and any escalator (Task size in the workflow);
- expected base branch, target branch, and evidence;
- realistic risks and unresolved assumptions.

Run the cost and scope check (Proportionate spend in the workflow). Each flag becomes a proposed cut or split in the findings; an oversized ticket is not `Ready` until the user accepts or overrides the cut.

Do not turn platform facts already evident from the repository into filler. Keep the issue self-contained enough that a fresh agent can execute it without relying on the umbrella body being loaded.

## Decisions

When user input materially changes the result, stop before finalizing readiness. Ask one structured question at a time with two or three mutually exclusive choices, recommended choice first, and concise trade-offs. Record the answer in the issue when live triage is authorized.

## Set the outcome

Choose exactly one result:

- `Ready` when scope, acceptance criteria, dependencies, required skills, and branch workflow are actionable;
- `Needs input` when a user decision is still required;
- `Blocked` when a dependency or external condition prevents work;
- remain in `Triage` when investigation is incomplete.

For authorized live triage, reconcile the Project status or lifecycle label, native dependencies, and issue body. Add one concise triage summary containing outcome, scope, size, acceptance criteria, dependencies, required skills, decisions, and delivery target. Read the issue back and report the final state.
