---
name: review-pr
description: Review a GitHub pull request for correctness, regressions, issue acceptance criteria, architecture, tests, and delivery evidence. Use for PR review or readiness assessment; do not edit, approve, merge, or post externally unless the user explicitly asks for that action.
---

# Review Pull Request

Review the actual change and its intended outcome, then report actionable findings before summaries.

Read [the repository workflow](../../../.agents/workflow/agent-workflow.md) before interpreting or updating issue state.

## Establish context

Read the pull request, full diff, linked issue, parent initiative when relevant, repository instructions, review history, checks, base branch, and linked workflow status. Load required domain skills listed by the issue or clearly necessary for the changed area.

Verify that the pull request targets the branch required by the issue. A child issue may target an initiative feature branch rather than the default branch.

## Review

Prioritize defects that affect correctness, data integrity, crashes, concurrency, security, accessibility, user outcome, or acceptance criteria. Check tests and evidence for the changed behavior. Avoid style-only findings unless they violate an enforced repository rule or obscure a real defect.

For each finding provide severity, precise location, user or system impact, and a concrete correction. Do not claim a problem without evidence from the diff or reproducible behavior.

Check the body's `Rules changed:` line against the diff. Flag code that changes behavior while the behavior doc's rows (for S, the doc its body names) did not change, a `No behavior change` claim that the diff contradicts, and a decision taken during implementation that the doc and decision log do not record. Check the `Red before green` section: every test the diff adds or changes for a rule has a line with the failure seen, or `existing: <reason>`; flag a missing line and an `existing` reason the diff contradicts. An S issue has no such section (Task size in the workflow); check instead that its body names the behavior doc it changed or states `No behavior change`, and that no escalator in the diff calls for M.

If UI behavior changed, inspect visual and accessibility evidence. Treat screenshots as proof of end state, not haptics, responsiveness, or animation feel.

## Outcome

Return findings first, ordered by severity, followed by:

- acceptance-criteria coverage;
- checks and evidence reviewed or run;
- unresolved or unverified risks;
- review disposition.

Review is read-only by default. Post comments, submit a GitHub review, change code, approve, or merge only when explicitly requested.

When a live workflow update is authorized, keep the issue `In review` while the pull request is open. After observing a merge into an initiative feature branch, set `Integrated`; after observing the outcome in the default branch, set `Done` and close the issue. Read back the resulting state. Never infer a merge from approval alone.
