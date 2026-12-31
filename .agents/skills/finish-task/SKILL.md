---
name: finish-task
description: Clean up after a task's pull request is merged — verify the merge and issue state, remove the task worktree and its local and remote branch, return the root repo to main and pull the latest, then tick the issue's acceptance boxes, set its status and comment. Use when the user says "finish task", "/finish-task", "merged - clean up", "delete the worktree and branch", or reports a PR as merged.
version: 1.0.0
---

# Finish Task

Run after the user says the pull request is merged. Read [the repository workflow](../../../.agents/workflow/agent-workflow.md) for lifecycle states, and `completion.md` next to it for when an issue may move to `Done` or `Integrated`.

## Steps

1. **Identify the task.** Use the current worktree (`git worktree list`), or the one the user names. Find its branch with `git -C <worktree> branch --show-current` and its PR with `gh pr list --head <branch> --state all`.
2. **Verify before deleting.**
   - The PR state is `MERGED`. If it is not, stop and report; never delete unmerged work.
   - `git -C <worktree> status -s` is empty and no commits are unpushed. If there are changes, list them and ask.
   - The branch holds nothing the merge left out. Read `headRefOid` (`gh pr view <n> --json headRefOid`) and compare it with the remote tip (`git ls-remote origin refs/heads/<branch>`) and the local tip. If either differs, stop and list `git log --oneline <headRefOid>..<tip>`. An empty `ls-remote` means GitHub already deleted the branch.
3. **Remove the worktree and branches** from the root repo (never from inside the worktree):
   ```bash
   git worktree remove <worktree path>   # method-specific removal: orchestration.md, Worktree
   git branch -D <branch>
   git push origin --delete <branch>   # skip if GitHub already deleted it
   ```
   Use `-D` because a squash merge leaves the local branch looking unmerged.
4. **Run the project's worker cleanup** (`worker cleanup` in `.agents/project.md`; skip when it names none). It removes only what this worker created, by the name or id it created; never touch anything else. Report what was removed.
5. **Return the root repo to `main`:** `git checkout main && git pull --ff-only`, then show the latest commits. If the root repo has uncommitted changes or is on another branch with work in it, stop and ask instead of switching.
6. **Update the linked issues.** For each issue the PR closes or refs (`Closes #N`, `Refs #N`), without asking:
   - Tick every acceptance-criteria checkbox the merged work satisfies and verified, by editing the issue body. Leave a box unticked when its work was not done, and say which in the comment.
   - Complete only a fully satisfied issue: when every box is ticked, set the Project status (or the single `status:*` label) to `Done`, or `Integrated` when the PR targeted a feature branch, and close it once the work reached the default branch. When any box stays unticked, keep the current status, do not close it, list the remaining work in the comment and ask one structured question, recommended option first: close it and open a follow-up issue for the unticked boxes (only after the user picks this; the follow-up links back, states only the remaining criteria and starts at `Triage`), keep it open as is, or accept the unticked boxes as not needed and complete it. Never create the follow-up unasked, and never close a child issue early under an umbrella run by `ship-issue`. A partly addressing PR should have used `Refs #N`, not `Closes #N`; report it if it used `Closes`.
   - Post a short comment: merge commit, what was verified, and what was skipped or only partly checked.
   - Update the umbrella or tracker the issue belongs to when one exists.
   - Read the issue back and report its state, ticked-box count, and status.

## Rules

- Never touch other worktrees (for example `feature/*` or another agent's), other branches, or the shared stash.
- Do not commit or push repository changes as part of this skill; updating the linked issues is part of it.
- Report exactly what was deleted, the resulting `main` commit, and what changed on each issue.
