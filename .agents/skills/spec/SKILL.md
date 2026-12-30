---
name: spec
description: Turn a raw feature idea into an approved specification and the GitHub issues that carry it — grill the user on the decisions that are theirs, cover edge cases, slice the work into vertical tickets with a dependency graph, and after one approval gate create the umbrella and child issues (or a single issue for small work). Use when the user says "/spec", wants to plan or specify a new feature, or hands over a description, screenshots or an existing issue to turn into work for `ship-issue` or `pick-next`; do not use to implement, to triage one existing issue (use `triage-issue`), or to run the work.
---

# Spec

Take a feature from idea to issues that `ship-issue` (autonomous, a single ticket or an umbrella) or `pick-next` (interactive, one ticket) can take into work.

Read [the repository workflow](../../../.agents/workflow/agent-workflow.md) and the Spec section of `.agents/project.md` before starting. That section names the project's instructions file, docs layout, glossary and ADR paths, test conventions, edge-case checklist and required skills; this skill never assumes them.

## Authority

Everything before the gate is read-only: no GitHub write, no branch, no file in the repository. The user's approval at the gate authorizes creating and linking the issues, and nothing more. Never create a branch, a worktree or code.

## Input

`/spec <anything>`: free text, screenshot or file paths, links, or an existing issue number. An existing issue becomes the umbrella (or the single ticket); keep its original text in the new body. Read every image the user gives; it informs the grilling like any other input.

## 1. Grill

Map the work as a tree of decisions. Before asking anything, answer every fact you can from the code, docs, glossary, ADRs and live GitHub state; use sub-agents for the lookups. Facts are your job, decisions are the user's.

Ask in rounds. A round holds every decision whose prerequisites are settled, numbered, each with your recommended answer, worded so "yes" accepts it. Questions that depend on an open answer wait for a later round. Answer in the user's language. "Use your defaults" accepts every recommendation still open. Work that looks like size S follows its spec budget (Task size in the workflow).

While grilling:

- Challenge any term that conflicts with the glossary, and propose one canonical term for a vague one.
- Check what the user says against the code; surface contradictions.
- Probe boundaries with concrete scenarios.
- Walk the edge-case checklist: the generic one below plus the project's. Each item becomes a requirement or acceptance criterion, or is recorded as "N/A because …". Never skip one silently.
  Generic: loading, empty and error states; offline and slow network; permissions and privacy; accessibility; data migration and existing installs (content migration is "N/A: no live data" while the project's `Live data` is no); backward compatibility; analytics; docs and tests.
- Propose glossary terms and ADRs; do not write them. An ADR earns its place only when the decision is hard to reverse, surprising without context, and the result of a real trade-off. They land on the feature branch, in the first child ticket or the one that introduces them.
- Settle the test seams: the boundary each behavior is tested at. Prefer existing seams, the highest one possible, as few as possible, following the project's test conventions.

Grilling ends when no decision is open. A decision the user defers stays open and its ticket gets `Needs input`.

## 2. Specify

Draft the umbrella body (or the single issue's body). Use the glossary's terms. No file paths or code snippets: they go stale.

- **Outcome** — the problem and the solution, from the user's side.
- **Branches** — `Base branch:` and the proposed `Feature branch: feature/<name>` (umbrella only).
- **Design target** — when images were given: one line per image with a short description, never a local path.
- **User stories** — a short list, only for user-visible behavior: "As a <who>, I want <what>, so that <why>".
- **Requirements** — a table of rows `R1…` (ID, Requirement); an ID is never reused or renumbered. An S ticket has no table and follows its spec budget (Task size in the workflow). **Edge cases** — including every checklist item and its outcome, citing the IDs that cover it.
- **Testing decisions** — the seams and what each test proves.
- **Required skills** — chosen with the `skill-selection` skill.
- **Out of scope**.
- **Duplicate and overlap check** — open and closed issues searched, and what was found.
- **Decision log** — every settled decision, one line each; proposed glossary terms and ADRs.
- **Dependency graph** (mermaid) and an empty **Progress** table (umbrella only).

## 3. Slice

Structure first. Work that fits one pull request in one area becomes a single issue with no umbrella and no feature branch. Independent outcomes become separate single issues. Only slices that depend on each other and cannot reach the default branch separately become an umbrella with children. Propose the structure; the user can override it at the gate.

Then give every ticket its `Size:` line with a one-line reason (Task size in the workflow). An escalator in the work makes it at least M; name it in the reason.

Each child is one vertical slice:

- a narrow path through every layer it needs, ending in a result that can be verified on its own;
- one pull request, small enough for one agent context window;
- prefactoring comes first; a wide mechanical refactor goes expand, then migrate in batches, then contract;

Give every child its blocking edges. Children run in parallel only when they touch different files. Flag the project's shared files (listed in `.agents/project.md`) as conflict hotspots and serialize the children that touch them.

Each child body holds: a link to the parent; what it delivers; its `Size:` line; acceptance criteria, each citing the requirement IDs it delivers as `(R<n>)` (a single S issue cites none; an S child cites the umbrella IDs it delivers); tests; docs; Design decisions; `Base branch:` (the feature branch for a child); executor `[primary]` or `[secondary]` with a one-line reason, per the size's executor and the routing rule in `agents.md`; required skills; labels for area, workstream and priority; for a single issue, the validation tier with its reason (Validation budget in the workflow); a child's validation runs once on the integrated branch.

## 4. Check cost and scope

Run the cost and scope check (Proportionate spend in the workflow) on the draft spec and every ticket. Apply each cut you can make without a user decision, and carry the rest into the gate as proposed cuts.

Done when every flag has an applied cut or a proposed one.

## 5. Gate

Show the whole package at once: the cost and scope check result, the spec, the edge-case outcomes, the ticket list with each ticket's size and blocking edges, the graph, and the proposed glossary terms and ADRs. Ask whether granularity and edges are right. Iterate until the user approves. Make no GitHub change before that approval.

## 6. Create

1. Re-read live GitHub state for the duplicates you found; stop if it changed.
2. Create issues in dependency order, blockers first, so edges can use real numbers: the umbrella first, then each child as its sub-issue, then the native blocked-by links. The tracker calls are in Tracker in `orchestration.md`.
3. Set the status per the workflow's fallback rule: `Ready` when nothing is open (order comes from the blocked-by links), `Needs input` with what is missing for a ticket that has a deferred decision.
4. Fill the umbrella's graph and Progress table with the real numbers.
5. Upload nothing by default. The user's source images and design assets stay local; ask which images, if any, go into the issue before attaching (Tracker in `orchestration.md`), and embed each with the `**Screenshot:**` block at 30% width. Never commit them to the repository or upload them to another host, and never write a local path in the issue.
6. Read every issue, link, status and image back. Report any partial failure with the exact state.

## 7. Hand off

End with the issue links and the exact next command: `/ship-issue #<umbrella>` with `feature/<name>`, or `/ship-issue #<issue>` for a single ticket (`/pick-next #<issue>` when the user wants to approve the plan). For an umbrella, `ship-issue` commits the approved spec as the project's behavior doc (the requirement table becomes its ID / Rule / Test table, shaped like `.agents/workflow/behavior-doc-template.md`) as the first commit on the feature branch. From then on that file is the source of truth, and the umbrella links to it.

## Credit

The grilling rounds, glossary and ADR discipline, spec template and tracer-bullet slicing adapt ideas from Matt Pocock's skills (`grilling`, `domain-modeling`, `to-spec`, `to-tickets`; MIT, github.com/mattpocock/skills).
