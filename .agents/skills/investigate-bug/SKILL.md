---
name: investigate-bug
description: Reproduce a reported bug, isolate its root cause, assess impact and confidence, and define regression coverage before a fix. Use for bug investigation or an explicitly requested reproduce-and-fix workflow; do not change code in investigation-only mode.
---

# Investigate Bug

Establish reproducible evidence and root cause before proposing or implementing a fix.

Read [the repository workflow](../../../.agents/workflow/agent-workflow.md) before updating live issue state.

## Modes

- **Investigate** is the default: reproduce, diagnose, and report without changing product code.
- When invoked from `/pick-next`, the user's acceptance of the presented findings authorizes the live issue update.
- **Fix** requires an explicit request. It adds a minimal correction, regression coverage, delivery verification, and the normal pull-request workflow.

## Investigate

Read the report, linked issue and pull requests, recent relevant changes, repository instructions, and affected code. Clarify environment-specific facts only when they materially affect reproduction.

Ask for, or read from the report, the reporter's exact platform version and build channel first, and reproduce on that version. Follow the active stack pack's reproduction steps (`.agents/packs/<stack>/reproduction.md`) and the project's own (`.agents/project.md`).

Create the smallest reliable reproduction. Record:

- expected and actual behavior;
- environment and preconditions;
- reproducibility rate;
- logs, screenshots, traces, or failing tests that actually demonstrate the bug;
- affected scope and likely regressions;
- root cause, competing hypotheses, and confidence.

Prefer a failing regression test when the behavior is testable. Do not alter production behavior merely to manufacture a reproduction.

If the report is not reproducible, say so and list the exact missing evidence or next experiment. Do not present a speculative cause as confirmed.

## Fix mode

Before editing, ensure the issue is explicitly claimed and `In progress`. Load required domain skills. Write the regression test first and record it red (Red before green in the workflow; S: Task size in `spend.md`). Implement the smallest root-cause correction, preserve unrelated behavior, run the regression test green plus proportionate verification, and prepare review evidence.

Do not silently expand scope to adjacent defects. Create or recommend a separate issue when the adjacent work is independently valuable.

## GitHub state

Investigation is read-only unless the user explicitly asks to triage or update the live bug. For authorized live work:

- use `Triage`, `Needs input`, `Ready`, or `Blocked` after investigation;
- use `In progress` only after a successful claim for fix mode;
- use `In review` only when a reviewable pull request and required evidence exist.

Add a concise evidence-based investigation summary and read back the resulting state. Never mark the bug resolved solely because it could not be reproduced.
