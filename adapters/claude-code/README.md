# Claude Code adapter

Claude Code discovers skills under `.claude/skills`. The installer links each installed skill there:

```
.claude/skills/<skill> -> ../../.agents/skills/<skill>
```

`workflow-check` fails on a missing or broken link (`agent_skill_dirs` in `.agents/workflow-check.conf`).

Project instructions: add a line to `CLAUDE.md` pointing at `.agents/workflow/agent-workflow.md` and `.agents/project.md`.

| File | Holds |
| --- | --- |
| [image-upload.md](image-upload.md) | Attach a screenshot to an issue with Claude in Chrome |
| [merge-guard.md](merge-guard.md) | Optional hook that stops merges and pushes to the default branch |
