# Orchestration

How work runs: the orchestration method, where the task worktree lives, and the tracker. Workers and background runs are in [workers.md](workers.md); agents and roles in [agents.md](agents.md). Personal choices live in `.agents/environment.local.md` (gitignored; template `.agents/environment.example.md`). Ignored files are not copied into worktrees, so read it from the main checkout, the first entry of `git worktree list`. A missing file or key means the default.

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

## Tracker

GitHub is the only tracker: issues, `status:*` labels, Project status, pull requests, `gh`. Prefer a direct GitHub integration, then `gh`, then the browser.

- Sub-issues and dependencies (REST; the write calls take the issue's internal `id` from `gh api repos/{owner}/{repo}/issues/<n> --jq .id`, not its number):
  - read: `gh api repos/{owner}/{repo}/issues/<parent>/sub_issues`, `gh api repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by`;
  - add a sub-issue: `gh api -X POST repos/{owner}/{repo}/issues/<parent>/sub_issues -F sub_issue_id=<child id>`;
  - add a blocker: `gh api -X POST repos/{owner}/{repo}/issues/<n>/dependencies/blocked_by -F issue_id=<blocker id>`.
- Images in issues: only result screenshots the user approved, never source or design assets; an upload to `user-attachments` cannot be deleted afterwards. `gh` and the REST API cannot upload attachments, so the agent needs a browser tool; the Claude Code recipe is `.agents/adapters/claude-code/image-upload.md`. Without a browser tool, leave the placeholder for the user.
- Review bots on pull requests, and any CI-hosted agent action that cannot resolve initiative branches: `.agents/project.md` (`review.bots`, Tracker notes).
