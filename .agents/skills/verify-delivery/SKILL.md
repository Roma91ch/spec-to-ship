---
name: verify-delivery
description: Verify a branch, worktree, or pull request against its linked GitHub issue, acceptance criteria, tests, and required UI or runtime evidence. Use before requesting review or declaring delivery complete; do not fix failures unless the user also asks for implementation changes.
---

# Verify Delivery

Prove whether the requested outcome was delivered, not merely whether code exists.

Read [the repository workflow](../../../.agents/workflow/agent-workflow.md) before changing live status, and `completion.md` next to it for the completion rules.

## Resolve the contract

Identify the exact issue, implementation branch or pull request, base branch, and acceptance criteria. Fetch and confirm the branch contains its target's tip (`git merge-base --is-ancestor origin/<target> HEAD`); evidence from a branch behind its target is `Unverified` until the target is merged in. Read the parent initiative when it changes the delivery target. Load every required skill named by the issue that is available in the current environment; report any missing required skill.

## Verify proportionally

Inspect the diff and choose evidence appropriate to the change:

- targeted and regression tests;
- build, formatter, lint, or repository validation commands;
- UI state, accessibility, localization, and adaptive-layout checks;
- screenshots or recordings for visual end states;
- real-hardware checks for responsiveness, or behavior that an emulated environment cannot establish;
- data migrations, bundled resources, and backwards compatibility where relevant.

Use repository-provided commands and specialized skills instead of inventing alternate test paths. Never claim unrun or unavailable evidence as passed.

## Rules

Run `workflow-check trace <behavior doc> <rule IDs the change delivers>`. A rule whose Test cell names neither a test declaration `trace` finds nor `manual: <evidence>` is `Fail`, whatever the code shows. A manual rule is `Pass` only when its evidence was observed; otherwise `Unverified`. Compare the diff with the doc: behavior-changing code whose rows did not change is `Fail` (drift), as is a PR body without a `Rules changed:` or `No behavior change` line (for an S ticket without rule rows, naming the behavior doc it changed also satisfies it). Apply Red before green (in the workflow) to every test the change delivers: a delivered rule without a record is `Unverified`; recover the record by running the test in a scratch worktree of the merge base with only the pull request's test-file changes applied, and a test that passes there without an `existing` reason is `Fail`. For an S ticket, Task size in `spend.md` sets what to trace, what record to check and what the drift check compares.

## Verdict

Map every acceptance criterion to evidence and mark it `Pass`, `Fail`, or `Unverified`. Report:

1. overall verdict;
2. criterion-to-evidence mapping;
3. commands and environments actually used;
4. failures and unverified risks;
5. whether the work is ready for review, and the `Unverified` items that must be ticked before merge.

Verification is read-only unless the user explicitly asks to update the live workflow. For an authorized update:

- set `In review` only when all required criteria pass and a reviewable pull request exists;
- otherwise keep `In progress` and add a concise blocker summary;
- never mark `Integrated` or `Done` before the corresponding merge state exists.

Read back the GitHub state after any update. Do not modify implementation code unless fixing was explicitly requested.
