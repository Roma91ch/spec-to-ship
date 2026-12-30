# Orchestration

How work runs: where the task worktree lives, how a worker is started, and how it reports. Agents and roles are in [agents.md](agents.md). Personal choices live in `.agents/environment.local.md` (gitignored; template `.agents/environment.example.md`). Ignored files are not copied into worktrees, so read it from the main checkout, the first entry of `git worktree list`. A missing file or key means the default.

## Method

Selection, first match wins; `orchestration.method` in the environment file overrides it:

1. `orca` — the `orca` CLI exists and Orca is running.
2. `subagent` — the session can start subagents.
3. `inline` — the current session does the work.

| Key | Default | Meaning |
| --- | --- | --- |
| `orchestration.method` | auto (order above) | `orca`, `subagent` or `inline`. |
| `agents.primary` / `agents.secondary` | from [agents.md](agents.md) | Agent filling the role. |
| `worktree.root` | the project's value in `.agents/project.md` | Where `subagent` and `inline` put worktrees, relative to the main checkout. |
| `orca.activate` | `true` | Reveal a new worktree in the Orca app. |
| `orca.setup` | `skip` | Orca setup hooks: `skip`, `run` or `inherit`. |

CI and cloud runs have no local environment file or Orca, so they use `subagent` or `inline`. If the chosen method fails to start (CLI missing, Orca closed), fall through to the next one and tell the user what the fallback loses: `subagent` loses the Orca panels and the worker channel; `inline` also loses an independent executor and reviewer.

## Worktree

Name = `<issue-number>-<slug>`, or the task slug when there is no issue.

- `orca`: `orca worktree create --repo path:<main checkout> --name <name> --branch <branch> --base-branch <base> --parent-worktree path:<main checkout> [--issue <n>] --setup <orca.setup> [--activate] --json`. `--parent-worktree` groups it under the project's main worktree even when created from inside another worktree. Orca chooses the path: read it from `result.worktree.path` and use that path everywhere afterwards, never `worktree.root`.
- `subagent`, `inline`: `git worktree add <worktree.root>/<name> -b <branch> <base>`.

Remove after merge, from outside the worktree: `orca` runs `orca worktree rm --worktree branch:<branch> --delete-branch --force`; the others run `git worktree remove <path>`. Either way, delete the remote branch afterwards if GitHub has not. A worktree made with plain `git worktree add` while the method is `orca` is invisible to Orca; the user must add it in the Orca app by hand.

## Delegating to a worker

After the plan is approved, implementation may run in a worker inside the task worktree. Delegation is optional; the user asks for it or approves it in the plan. The worker edits only the paths its spec lists and never commits, pushes or opens a PR: the coordinating session does that, only when the user says so. Routing is in [agents.md](agents.md).

- `orca`: load the Orca orchestration skill with `orca skills get orchestration`, then run `orca orchestration worker-start --spec-file <file> --task-title "<title>" --worktree path:<task worktree> --agent <agent> --keep-open --json`. Use `--worktree path:<task worktree>`, not `current`, which is the coordinator's checkout. The worker reports with `worker_done`; Orca wakes the coordinator, which summarizes the worker's evidence and then ends its turn. Arm the watch (Stalled runs) right after the start. Never poll, and never launch a bare agent with `orca agent launch`: it has no channel back to the coordinator.
- `subagent`: start a background subagent with the worktree's absolute path in its prompt, and use only that path. The subagent type is the agent's `subagent` entry in [agents.md](agents.md), bound in `.agents/project.md`; if that type is unavailable, use a general-purpose subagent and say that the named agent did not execute the step. Its completion notification returns the report; arm the watch (Stalled runs) right after the start.
- `inline`: the coordinating session executes the step itself; `secondary`-routed steps run unchanged and `primary` reviews them in a separate pass, noting that no independent executor ran.

The spec is self-contained: issue and cause, the approved plan, the files the worker may edit, the project checks to run (listed in `.agents/project.md`) and that builds and tests use only the project's commands, never the pack's Blocking tools (`tiers.md`), and the evidence to return (`git status --short`, `git diff HEAD --stat`, each check's result with exact failures, deviations). It names the required skills and says device validation is not done by the worker.

One worker owns a worktree at a time. Before replacing a running worker, stop it and close its terminal, then tell the replacement to review the partial diff instead of starting over.

## Stalled runs

A background run is a worker or a review (a background `review-fix-loop` or review command) that the coordinator started and that reports when it ends. A tool call with no timeout can hang one forever, so the coordinator watches each one from its start.

- **Progress** is new output from the run (transcript, terminal or output file) or changed content in its worktree. Compare the output file's size and a checksum of `git diff`, `git diff --cached` and the untracked files' contents: `git status` alone misses a second edit to a file it already lists.
- **The watch** is one bounded wait, started in the background right after the run, that ends when the run ends or after 3 minutes without progress. Its end wakes the coordinator, which checks once, then arms the next wait or acts; it never loops on status inside its turn, and stops a leftover watch once the run has reported.
  - `orca` worker: keep a baseline (the cursor of `orca orchestration worker-read --dispatch <id> --json` and the worktree checksum), then wait with `orca terminal wait --terminal <worker terminal> --for tui-idle --timeout-ms 180000 --json`. Idle: read the report, checking `worker-show` first when no `worker_done` came. `"code": "timeout"`: new rows since the cursor or a changed worktree are progress.
  - Any other background run (`subagent`, a background command, a review with no worker terminal): a background command that exits when neither its output file nor the worktree changed for 3 minutes, bounded at 5 minutes (shell note in [agents.md](agents.md)).
- **The stall check**, after 3 minutes without progress:
  1. The run waits for a person (a permission or question prompt; `orca`: `observation.agentWait` in `worker-show`): report it and keep the run.
  2. Its last action is the project's build or test command (`.agents/project.md`) in a shell, started less than 20 minutes ago: arm the next wait. A build or test through an IDE or editor tool does not count.
  3. Otherwise stop it by the id it was started with (`orca orchestration worker-stop --dispatch <id>`; for a subagent, the harness's stop for its task id), never another run, and keep the worktree.
- **The report** names the run, its last action and idle time, and the partial change (`git -C <worktree> diff --stat`). A stopped review round counts as not reviewed. The user chooses: rerun, hand the step to the other agent, or take it over inline.

## Tracker

GitHub is the only tracker: issues, `status:*` labels, Project status, pull requests, `gh`. Prefer a direct GitHub integration, then `gh`, then the browser.

- Sub-issues and dependencies (REST; the write calls take the issue's internal `id` from `gh api repos/{owner}/{repo}/issues/<n> --jq .id`, not its number):
  - read: `gh api repos/{owner}/{repo}/issues/<parent>/sub_issues`, `gh api repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by`;
  - add a sub-issue: `gh api -X POST repos/{owner}/{repo}/issues/<parent>/sub_issues -F sub_issue_id=<child id>`;
  - add a blocker: `gh api -X POST repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by -F issue_id=<blocker id>`.
- Images in issues: only result screenshots the user approved, never source or design assets; an upload to `user-attachments` cannot be deleted afterwards. `gh` and the REST API cannot upload attachments, so the agent needs a browser tool; the Claude Code recipe is `.agents/adapters/claude-code/image-upload.md`. Without a browser tool, leave the placeholder for the user.
- Review bots on pull requests, and any CI-hosted agent action that cannot resolve initiative branches: `.agents/project.md` (`review.bots`, Tracker notes).
