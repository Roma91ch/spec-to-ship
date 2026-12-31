# Agent workflow

Provider- and tool-agnostic process for agent work on a GitHub-tracked repository. It names agent roles and an orchestration method, never a provider, except in the files below.

| File | Holds |
| --- | --- |
| [agent-workflow.md](agent-workflow.md) | Shared rules: lifecycle, claims, authority, traceability; lists the files below |
| [spend.md](spend.md) | Task size, escalators, cost and scope check, review and validation budgets |
| [completion.md](completion.md) | Pull-request targets, integration check, review replies, completion |
| [agents.md](agents.md) | Roles and the agents filling them; routing |
| [orchestration.md](orchestration.md) | Methods, worktrees, tracker |
| [workers.md](workers.md) | Delegating to a worker, watching a background run |
| [behavior-doc-template.md](behavior-doc-template.md) | Behavior doc with the ID / Rule / Test table |
| [GLOSSARY.md](GLOSSARY.md) | Workflow terms |
| `../project.md` | This project's checks and skills (template: `templates/project.md` in the source repository) |
| `../environment.local.md` | Local config, gitignored (template: `.agents/environment.example.md`) |

Only `agents.md`, `orchestration.md`, `workers.md` and the environment files may name a provider; `scripts/workflow-check` enforces it for the files in this folder and the core skills. Its word lists are in `.agents/workflow-check.conf`; the core files allowed to name a provider are in the script, so an update never needs a conf edit.

## Adding a skill

New repo skills are created in `.agents/skills/<name>` with a relative symlink in each agent's skill dir (see [agents.md](agents.md)); the project's skill check (`.agents/project.md`) fails when the folders disagree, a symlink is broken, or a provider name appears in a core file outside the allowed ones. Vendored third-party skills (listed in `.agents/project.md`) are updated deliberately: pull upstream, review the diff, commit. The repo copy is the source of truth.

## Core skills

Folders stay in `.agents/skills` (agents discover them there):

`workflow-init`, `spec`, `skill-selection`, `pick-next`, `ship-issue`, `finish-task`, `triage-issue`, `investigate-bug`, `review-pr`, `review-fix-loop`, `verify-delivery`.

`scripts/workflow-check`, its configuration `.agents/workflow-check.conf` and its fixture tests in `tests/` are core tooling.
