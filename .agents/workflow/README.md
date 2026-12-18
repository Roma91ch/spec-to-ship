# Agent workflow

Provider- and tool-agnostic process for agent work on a GitHub-tracked repository. It names agent roles and an orchestration method, never a provider, except in the files below.

| File | Holds |
| --- | --- |
| [agent-workflow.md](agent-workflow.md) | Shared rules: lifecycle, claims, authority, budgets, traceability, completion |
| [agents.md](agents.md) | Roles and the agents filling them; routing |
| [orchestration.md](orchestration.md) | Methods, worktrees, delegation, tracker |
| [behavior-doc-template.md](behavior-doc-template.md) | Behavior doc with the ID / Rule / Test table |
| [GLOSSARY.md](GLOSSARY.md) | Workflow terms |
| `../project.md` | This project's checks and skills (template: `templates/project.md` in the source repository) |
| `../environment.local.md` | Local config, gitignored (template: `.agents/environment.example.md`) |

Only `agents.md`, `orchestration.md` and the environment files may name a provider; `scripts/workflow-check` enforces it for the files in this folder and the core skills; its word lists are in `.agents/workflow-check.conf`.

## Core skills

Folders stay in `.agents/skills` (agents discover them there):

`workflow-init`, `spec`, `skill-selection`, `pick-next`, `ship-issue`, `finish-task`, `triage-issue`, `investigate-bug`, `review-pr`, `review-fix-loop`, `verify-delivery`.

`scripts/workflow-check`, its configuration `.agents/workflow-check.conf` and its fixture tests in `tests/` are core tooling.
