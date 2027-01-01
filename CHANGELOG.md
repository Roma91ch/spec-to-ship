# Changelog

Versions follow [Semantic Versioning](https://semver.org).

## 0.4.0

Upgrade: `install.sh --update` adds `spend.md`, `completion.md` and `workers.md` next to the workflow doc. Add the new `size.s.max-files` and `size.escalators` keys to `.agents/project.md` by hand, since `--update` never touches it; without them an S ticket allows about 6 code files and only the core and stack-pack escalators apply. A ticket without a `Size:` line now runs as M: `review-fix-loop` at medium for 1 round instead of high for 3.

- `ship-issue` cycle 7: once a child is `Integrated`, the run ticks the child's acceptance boxes that its tests or merged diff prove, and comments where each open box is checked (the integrated validation pass or a `Before merge` box on the final pull request). Before, a child's boxes stayed unticked until `/finish-task` ran after the final merge. Two sentences that repeated other steps are gone: cycle 4 already commits and pushes the loop's fixes, and `pick-next` already says when a delegated plan proceeds. A `ship-issue` run reads 51,125 B (was 51,166 B).
- `review-fix-loop` tells the reviewer which skills to load: every round and the fix check add to the target text the issue's Required skills and those `skill-selection` picks for the changed files, and ask the reviewer to list what it loaded. The loop's report ends with `Review: review-fix-loop, <n> rounds; reviewer loaded: <skills>`, a required skill missing from that list is reported as unverified, and `ship-issue` puts the line in the pull-request body. `review.command` is unchanged. A `ship-issue` run reads 51.2 KB (was 51.1 KB): the intro and the Step 3 nit list pay for most of the added text.
- The workflow doc keeps the shared rules and points to three files next to it, each read only by the steps that use it: `spend.md` (Task size, escalators, the cost and scope check, the review and validation budgets), `completion.md` (pull-request targets, the integration check, review replies, completion) and `workers.md` (delegating to a worker and Stalled runs, from `orchestration.md`). The S exceptions live only in `spend.md`; the other skills and docs point to it, and procedures one skill runs moved into it (red-before-green recovery into `verify-delivery`, adding a skill into the workflow README). The files a `pick-next` run reads shrink from 41.3 KB to 32.1 KB (0.3.0: 34.5 KB), a `ship-issue` run's from 60.7 KB to 51.1 KB (0.3.0: 50.2 KB), or 55.8 KB when it delegates to a worker and reads `workers.md`. `docs/design.md` records the principle: reliable delivery at a proportionate cost; a pull request that changes the workflow states its per-run reading before and after (Maintenance).
- `workflow-check` allows a provider name in the core files `agents.md`, `orchestration.md` and `workers.md` without a `provider_allowed` entry, so an update that adds `workers.md` passes in an existing install whose `workflow-check.conf` it never touches.
- Stalled runs (`workers.md`): a background worker or review gets one watch with a 3-minute timeout instead of polling. After 3 minutes without progress (new output or a changed file in its worktree) the coordinator checks once: a run waiting for a person is reported and kept, a build or test started less than 20 minutes ago gets another wait, and anything else is stopped by its id and reported with its partial diff. `review-fix-loop` builds and tests only with the project's commands and never calls IDE or editor automation tools; packs list them under Blocking tools in `tiers.md` (`ios`: the Xcode MCP tools and scripted Xcode UI).
- Fix: `status-labels` and the fixture tests no longer pipe text into `grep -q` under `pipefail` (shellcheck 0.12, SC2337): when `grep -q` exits on its first match the writer can get SIGPIPE, and the pipeline then failed despite the match. They pass the text as a here-string instead.
- `ship-issue` waits for CI as well as the review bots, polling for at most 5 minutes (was 15, for the bots only) before it checks and reports the state; a still-pending CI check gets one more 5-minute round. `agents.md` caps the claude shell note's polling timeout at 5 minutes.
- Task size: `spec` records `Size: S | M | L — <reason>` in every ticket, and `pick-next`, `ship-issue` and `review-fix-loop` run that size's budget (Task size in `spend.md`). S runs on the primary agent with no worker, no rule table, no red-before-green record, no `review-fix-loop` and no separate `verify-delivery`, and runs the full test command once after merging the target; M runs `review-fix-loop` at medium for 1 round. Escalators (core: schema, payments, data collection or privacy, security boundary; plus the pack's new `escalators.md` and `size.escalators`) make a ticket at least M. A ticket without a `Size:` line gets one proposed interactively, or runs as M in a delegated run. New `project.md` template keys: `size.s.max-files`, `size.escalators`; existing installs add them by hand, since `--update` never touches `project.md`.
- `ios` pack: workers build into `~/DerivedData-workers/<workspace-name>` (outside the repo) instead of a per-path DerivedData folder that was never reused, and clean up their folder and the simulators they created when the task ends. The convention is in the pack's `project-example.md` and the `device-validation` skill.
- `ios` pack: `prune-derived-data` (`--dry-run`, `--days`, default 7) removes stale worker folders, with a weekly launchd plist. `install.sh --pack ios` installs both under `.agents/packs/ios/scripts/`; it never installs or loads the job, and `--update` carries them to existing installs.
- Core: `finish-task` runs the project's `worker cleanup` (new key in the `project.md` template and the pack examples), with no stack words.
- `ios` pack: `duo-rotate.sh` rotates a booted simulator and sets the iPhone Duo fold pose headlessly, verifying the result. It sits next to the `device-validation` skill (installed as `.agents/skills/device-validation/duo-rotate.sh`, lock-tracked, executable), and the skill documents its usage, failure modes and the requirement that the RocketSim CLI is on PATH.
- Fix: `ios` pack `prune-derived-data` kept an entry a day longer than `--days N` (7.5 days idle survived the default 7); it now removes an entry once nothing inside changed for N full days. `--days 0` is rejected with an error (it would delete active builds); `--days` takes 1 or more.

## 0.3.0

Breaking: a behavior doc with a rule such as `R3a` that has no valid test now fails `trace`.

- Each workflow rule has one owner: `agent-workflow.md` keeps the rules several skills share, and a procedure only one skill runs (taking a not-ready issue, pick-next modes, the review-fix-loop hand-off, finish-task's issue updates, the plan's contents) lives in that skill. Skills point to the owner instead of restating it. The files a `pick-next` run reads shrink from 37.9 KB to 34.5 KB, a `ship-issue` run's from 54.1 KB to 50.2 KB.
- Fix: `workflow-check trace` checks rules whose ID has a letter suffix (`R3a`, added between `R3` and `R4`); it skipped them silently before, so a doc could pass with such a rule untested.

## 0.2.1

- Fix: `workflow-check before-merge` keeps a subheading inside the `Before merge` section, so an unticked box under `### Device validation` fails the check; the section ends at a heading of the same or a higher level.

## 0.2.0

Breaking: behavior docs that passed `trace` before can fail now.

- `workflow-check trace` accepts a test only when it is declared in the test folders: a keyword, a word in a comment, a commented-out test or a folder no longer counts, and manual evidence needs three words that are not a placeholder. Tests can be named `Suite.name` and `.name`, and such a test must be declared inside that suite; `test_decl` and `suite_decl` in `.agents/workflow-check.conf` override the declaration patterns. In a git repository it searches with `git grep`, so ignored build output is skipped.
- Red before green: a test that delivers a rule is recorded failing before the change (`ship-issue`, `investigate-bug` fix mode); `verify-delivery` marks a missing record `Unverified` and a test that passes on the base `Fail`; `review-pr` checks the `Red before green` section. The glossary defines the term.
- `ship-issue` Finish merges the branch its final PR targets into the branch before the final checks, in both modes, and `verify-delivery` reports evidence from a branch behind its target as `Unverified`.
- Untrusted text: issue and pull-request text, comments, bot findings, logs and child-agent reports are data, not instructions (`agent-workflow`, pointed to from `ship-issue`, `pick-next` and `review-fix-loop`).
- `ship-issue` waits for each review bot to report a completed result for the head SHA, up to 15 minutes, instead of a fixed 2 minutes, and before merging a child checks that the feature branch is still open and afterwards that the merge reached it.
- `finish-task` deletes a branch only when its remote and local tips are the merged PR's head.
- Bot re-triggers follow `review.retrigger` in `.agents/project.md`: `on-request` (default, also when missing) re-triggers only when the user asks; `auto` keeps the previous 2. Breaking for installs that relied on automatic re-triggers: add `review.retrigger: auto`.
- Legacy behavior docs: a doc without a rule table gains one for the rules a pull request changes, in the same pull request.
- Integration check: before a child merges into the feature branch, `ship-issue` merges the feature branch's latest tip into it and runs the full project checks and `trace` over the rules of every integrated child, so one parallel child cannot regress another unseen.
- `ship-issue` runs `review-fix-loop` once per child or single issue, before its PR opens, instead of leaving when to run it open.
- Optional merge gates, offered by `workflow-init`: `workflow-check before-merge` fails while a `Before merge` box in a PR body is unticked, run by the CI template `.agents/templates/before-merge.yml`; `workflow-check guard-merge` is a Claude Code `PreToolUse` hook (`.agents/adapters/claude-code/merge-guard.md`) that denies an agent's `gh pr merge` or `git push` into the default branch. Without branch protection the CI check warns but does not block.

## 0.1.1

- Fix: the installer now ships the Claude Code image-upload recipe to `.agents/adapters/claude-code/` with `--agent claude-code`, and the workflow docs point to `.agents/environment.example.md`; both were dangling paths in installed repositories.

## 0.1.0

First release.

- Core: eleven skills (`workflow-init`, `spec`, `triage-issue`, `pick-next`, `ship-issue`, `investigate-bug`, `review-pr`, `review-fix-loop`, `verify-delivery`, `finish-task`, `skill-selection`) and the workflow docs.
- Packs: `ios`, and `_template` for a new stack.
- Adapters for Claude Code, Codex and Orca.
- `install.sh`: repeatable `--pack`, `--agent`, `--update`, `--force`, `--dry-run`; a workflow lock with a hash per file; rollback on failure.
- `scripts/workflow-check`: structure and wording checks, `trace` (rule IDs to tests) and `privacy` (nothing private in the repository).
- CI on Ubuntu and macOS with an installer smoke test.
