# Workers and background runs

Read when a run delegates a step to a worker or starts a background review. The orchestration method and the worktree are in [orchestration.md](orchestration.md); roles and routing in [agents.md](agents.md).

## Delegating to a worker

After the plan is approved, implementation may run in a worker inside the task worktree. Delegation is optional; the user asks for it or approves it in the plan. The worker edits only the paths its spec lists and never commits, pushes or opens a PR: the coordinating session does that, only when the user says so.

- `orca`: load the Orca orchestration skill with `orca skills get orchestration`, then run `orca orchestration worker-start --spec-file <file> --task-title "<title>" --worktree path:<task worktree> --agent <agent> --keep-open --json`. Use `--worktree path:<task worktree>`, not `current`, which is the coordinator's checkout. The worker reports with `worker_done`; Orca wakes the coordinator, which summarizes the worker's evidence and then ends its turn. Never poll, and never launch a bare agent with `orca agent launch`: it has no channel back to the coordinator.
- `subagent`: start a background subagent with the worktree's absolute path in its prompt, and use only that path. The subagent type is the agent's `subagent` entry in [agents.md](agents.md), bound in `.agents/project.md`; if that type is unavailable, use a general-purpose subagent and say that the named agent did not execute the step. Its completion notification returns the report.
- `inline`: the coordinating session executes the step itself; `secondary`-routed steps run unchanged and `primary` reviews them in a separate pass, noting that no independent executor ran.

Arm the watch (Stalled runs) right after an `orca` or `subagent` start.

The spec is self-contained: issue and cause, the approved plan, the files the worker may edit, the project checks to run (listed in `.agents/project.md`) and that builds and tests use only the project's commands, never the pack's Blocking tools (`tiers.md`), and the evidence to return (`git status --short`, `git diff HEAD --stat`, each check's result with exact failures, deviations). It names the required skills and says device validation is not done by the worker.

One worker owns a worktree at a time. Before replacing a running worker, stop it and close its terminal, then tell the replacement to review the partial diff instead of starting over.

## Stalled runs

A background run is a worker or a background review that the coordinator started and that reports when it ends. A tool call with no timeout can hang one forever, so the coordinator watches each one from its start.

- **Progress** is new output from the run (transcript, terminal or output file) or changed content in its worktree: compare the output file's size and a checksum of `git diff`, `git diff --cached` and the untracked files' contents (`git status` alone misses a second edit to a file it already lists).
- **The watch** is one bounded background wait that ends when the run ends or after 3 minutes without progress. Its end wakes the coordinator, which checks once, then arms the next wait or acts; it never loops on status inside its turn, and stops a leftover watch once the run has reported.
  - `orca` worker: keep a baseline (the cursor of `orca orchestration worker-read --dispatch <id> --json` and the worktree checksum), then `orca terminal wait --terminal <worker terminal> --for tui-idle --timeout-ms 180000 --json`. Idle: read the report, checking `worker-show` first when no `worker_done` came. `"code": "timeout"`: new rows since the cursor or a changed worktree are progress.
  - Any other run: a background command that exits when neither its output file nor the worktree changed for 3 minutes, bounded at 5 minutes (shell note in [agents.md](agents.md)).
- **The stall check**, after 3 minutes without progress:
  1. The run waits for a person (a permission or question prompt; `orca`: `observation.agentWait` in `worker-show`): report it and keep the run.
  2. Its last action is the project's build or test command (`.agents/project.md`) in a shell, started less than 20 minutes ago: arm the next wait. A build or test through an IDE or editor tool does not count.
  3. Otherwise stop it by the id it was started with (`orca orchestration worker-stop --dispatch <id>`; for a subagent, the harness's stop for its task id), never another run, and keep the worktree.
- **The report** names the run, its last action and idle time, and the partial change (`git -C <worktree> diff --stat`). A stopped review round counts as not reviewed. The user chooses: rerun, hand the step to the other agent, or take it over inline.
