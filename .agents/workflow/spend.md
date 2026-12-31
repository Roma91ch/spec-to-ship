# Proportionate spend

Every ticket, review and validation pass costs agent time in proportion to its scope. Spend stays proportionate to the outcome and the risk, never to how thorough a step could be.

## Task size

`spec` decides each ticket's size once and records it in the ticket as `Size: S | M | L — <one-line reason>`; the user can override it at the gate. Every later skill runs that size's budget:

| | S | M | L |
| --- | --- | --- | --- |
| When | One outcome in one area, at most `size.s.max-files` code files (about 6 when the key is missing), no escalator | Several screens or new logic | Slices that depend on each other: the umbrella, whose children each carry their own size |
| Spec | One grilling round, at most 5 acceptance criteria, no rule table: a paragraph in the area's behavior doc, or a short new doc without a table when the area has none | Rule table, at most 8 acceptance criteria | As M |
| Executor | The primary agent inline, no worker, unless the issue has `agent:secondary` | Routing rule in [agents.md](agents.md); a worker only for a large or parallelizable change | Routing rule |
| Tests | Written with the change; targeted suites while iterating; the full test command once, after merging the target and before push, again only when a later fix or merge changes the code. No red-before-green record. `trace` only on the rule IDs it changes or, for an S child, delivers; none for a single S issue that alters no existing row | Red before green and `trace` | As M |
| Review | Bots only; one inline review at low effort when no bot is configured or a bot stays silent | `review-fix-loop` at medium, 1 round and its fix check, in the foreground | `review-fix-loop` at high, up to 3 rounds |
| Delivery | A criterion-to-evidence checklist in the pull-request body, no separate `verify-delivery` | `verify-delivery` | As M |

A single S issue cites no rule IDs and has rule rows only when it changes an existing one; an S child cites the umbrella IDs it delivers and fills their Test cells. An S pull-request body without rule rows names the behavior doc it changed instead of `Rules changed:`, or states `No behavior change`; that doc is what its drift check compares. Every size keeps the hard rules: docs and tests travel with a behavior change, the project checks run, the validation tier follows the Validation budget, and every criterion without observed evidence becomes a `Before merge` box.

**Escalators** make a ticket at least M; an L stays L. Core escalators: a data schema change, payments, new data collection or a privacy change, a security boundary. The stack pack (`.agents/packs/<stack>/escalators.md`) and `size.escalators` in `.agents/project.md` add their own. An escalator found after S work began switches the ticket to M, which catches up: rule rows for the behavior it changes, the pull-request body's `Rules changed:` and `Red before green` lines, `review-fix-loop`, and `verify-delivery`, which recovers the red-before-green record from the merge base. Every report that changes a size names the escalator.

**Missing size.** An interactive run proposes a size in the cost and scope check; a delegated run uses M and reports that the size was missing.

## Cost and scope check

Run on a draft spec, or on a ticket before it is claimed. Each flag ends in a proposed cut or split that the user accepts or overrides:

| Flag | Proposed cut |
| --- | --- |
| More than one independent outcome | One ticket per outcome |
| More than about 8 acceptance criteria | Split by outcome, or drop the criteria that do not serve it |
| Criteria for migrating stored content the project does not have (`Live data` in `.agents/project.md`) | Record "N/A: no live data" and drop them |
| An umbrella whose children could each reach the default branch alone | Independent tickets to the default branch |
| A child that only verifies or reports | Fold into `verify-delivery` at Finish |
| A requirement no stated outcome needs | Drop it, or move it to Out of scope |
| No `Size:` line, or a size its reason or an escalator contradicts | Propose a size (Task size) |

A clean check is reported as one line. Work proceeds on the cut the user approved.

## Review budget

Severity, mapped from each reviewer's own labels: **P0** data loss, crash or security; **P1** a wrong result on a main path; **P2** an edge case or a degraded secondary path.

- A child or a single issue gets its size's review once: M and L after the project checks and before the pull request opens, S from the bots on the open pull request. An S child's last reviewed commit is the last one its bots or its inline review saw.
- A pull request gets its initial bot review. An agent re-triggers a bot only as `review.retrigger` in `.agents/project.md` allows: `on-request` (the default) only when the user's current message asks for another review; `auto` at most 2 times after the initial review. The user may always ask for more.
- On an umbrella's final pull request, the agent's own review covers only the change since the children's last reviewed commits, and bot findings on code a child pull request already reviewed are treated as P2.
- On a final pull request, P0 and P1 findings are fixed; a P2 finding is fixed when the fix is a few lines, and otherwise goes into one follow-up issue that the reply in the review thread links.

## Validation budget

The plan names the lowest tier that covers the change's risk, with its reason, at every size. Children of an umbrella get no runtime validation of their own; the integrated branch gets one pass at Finish. Each expensive target (real hardware, accessibility settings, extra orientations or screen sizes) needs a stated reason: hardware behavior, a new or changed layout, or a bug reported on that target.

| Tier | Run |
| --- | --- |
| T0 | No runtime surface: automated checks only. |
| T1 | Smoke: drive the affected flow once in the lightest environment. |
| T2 | Standard: T1 plus the variations the change's risk calls for (accessibility settings, a second environment). |
| T3 | Full: T2 plus every environment the change's layout or behavior depends on. |

The stack pack (`.agents/packs/<stack>/tiers.md`) maps each tier to its tools.
