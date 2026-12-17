# Merge guard

A `PreToolUse` hook that stops the agent from merging a pull request into the default branch or pushing to it. Pull requests into a feature branch, as `ship-issue` merges children, pass. `workflow-init` offers to add it; it is optional.

Add to `.claude/settings.json`, merged with any hooks already there:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/scripts/workflow-check guard-merge" }
        ]
      }
    ]
  }
}
```

`workflow-check guard-merge` reads the hook input and denies:

- `gh pr merge` with no argument, a number, a URL or a branch, when the pull request's base is the default branch (`--disable-auto`, which cancels auto-merge, passes);
- `git push` with a refspec whose destination is the default branch, and a plain `git push` from the default branch.

It is a seatbelt, not a security boundary. It does not see `gh api` merge calls, `git push --all` or `--mirror`, pushes from scripts it cannot read, or the GitHub web interface, and a command that only prints `git push` can trip it. It follows `cd` and `git -C` inside a compound command, and resolves a `HEAD` destination to the current branch. When `gh` is missing or cannot read the pull request it allows the command and prints a note. With the hook on, the agent cannot merge into the default branch even when asked; the user merges there themselves.
