# Agent environment (template)

Copy to `.agents/environment.local.md` (gitignored) and keep only the keys you change. One `key: value` per line; a missing file or key means the default. Skills read it from the main checkout. Reference: `.agents/workflow/orchestration.md`.

```
orchestration.method: orca
agents.primary: claude
agents.secondary: codex
worktree.root: <path>
orca.activate: true
orca.setup: skip
```
