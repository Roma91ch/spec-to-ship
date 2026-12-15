# Orca adapter

Orca creates a worktree per task and runs worker agents inside it. Set `orchestration.method: orca` in `.agents/environment.local.md` (template: `templates/environment.example.md`).

The commands for creating and removing a worktree and for starting a worker are the `orca` entries in `.agents/workflow/orchestration.md`. Orca chooses the worktree path; read it from the command's JSON result.
