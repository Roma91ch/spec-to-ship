# Pull requests and completion

## Targets and closing

An implementation pull request for a child issue targets the initiative feature branch when the issue defines one. The final initiative pull request targets the default branch. The tracker's CI action does not resolve initiative branches (Tracker in [orchestration.md](orchestration.md)), so initiative children run in a local session.

GitHub closing keywords only take effect for pull requests targeting the default branch; a child pull request into a feature branch uses a non-closing reference such as `Refs #<n>`.

## Integration check

A child merges only after the integration check: its branch contains the feature branch's latest tip, and the full project checks and `trace` over the rules of every integrated child and this one pass on it, so a child that breaks an earlier child's rule never lands. Set the child issue to `Integrated` after that merge; set it to `Done` and close it only when its outcome reaches the default branch, unless the issue explicitly defines a different completion boundary.

## Review replies

After pushing a fix for a pull-request review comment (human or bot), reply in that comment's thread with the commit, what changed, and the test or check that covers it; when declining a comment, reply with the reason. Use `gh api repos/<owner>/<repo>/pulls/<pr>/comments/<comment id>/replies -f body=...`; without the PR number the path returns 404. Leave resolving the thread to the user. Fixing a comment is the authorization to reply to it.

## Completion

Work is complete on evidence, never on code presence: the acceptance criteria, the relevant automated checks, and any required UI, accessibility, hardware or manual evidence.

Before the final checks, the branch merges the latest tip of the branch its final pull request targets (merge, never rebase or force-push), so the evidence describes the code that will land. An initiative finishes with `verify-delivery` against the integrated feature branch, the umbrella requirements, and every child acceptance criterion, each marked `Pass`, `Fail`, or `Unverified`. A required `Fail` is fixed before the pull request opens. The pull request opens ready for review, never as a draft, so the review bots run at once; every required `Unverified` is an unchecked box under a `Before merge` heading in its body, and it is not mergeable until each box is ticked. Two optional guards back these gates, offered by `workflow-init`: a CI check (`workflow-check before-merge`) that fails while a `Before merge` box is unticked, and an agent hook (`workflow-check guard-merge`, where the agent's adapter ships one) that denies an agent's merge or push into the default branch.

After the user reports the pull request merged, `/finish-task` cleans up and updates the linked issues. An issue moves to `Done` or `Integrated` only when every acceptance box it ticks is satisfied; unmerged or dirty work is never deleted.
