# Agents

The workflow speaks in roles. This file maps roles to agents and holds the routing rule. Change an agent here and nowhere else.

## Roles

- `primary` — spec and triage, implementation plan, final review of every pull request, and high-risk execution: concurrency, persistence models and migrations, payment or purchase logic, architecture and cross-module changes. The reason is risk, not tooling.
- `secondary` — default executor of an approved plan step, including moderate reasoning: identifiers, localization, assets, tests written to the plan, mechanical refactors, bounded features, and UI work that needs device or accessibility validation. `primary` reviews that step's validation evidence and diff.
- `reviewer` — second look at a diff. Defaults to the opposite role of the diff's author.

Current mapping (a local `agents.primary` / `agents.secondary` in the environment file overrides it):

```
primary: claude
secondary: codex
```

## Routing

When unsure, `primary` executes. An issue of size S runs on `primary` inline, and one of size M gets a `secondary` worker only when the change is large or parallelizable (Task size in [agent-workflow.md](agent-workflow.md)). The label `agent:secondary` marks an issue or plan step executed by `secondary`, and overrides both. The `pick-next` plan tags each step `[primary]` or `[secondary]` with a one-line reason; `ship-issue` picks each issue's executor the same way. `primary` reviews every `secondary`-executed diff (`review-pr`, checks run, report against the diff) before the pull request is marked ready. A step that needs a skill the executor lacks goes to the other agent, or the spec inlines the rules. If an agent's sandbox is denied, do not bypass it; hand the step to the other agent.

## claude

```
role: primary
launch: claude (orchestration method orca: --agent claude)
skill dirs: .claude/skills (relative symlinks to .agents/skills)
subagent: general-purpose
review subagent: none; reviews with /code-review and review-pr
strengths: reasoning, planning, architecture, final review
reviewed by: codex
shell notes: a foreground `sleep` is blocked, so poll with an `until` loop and a timeout of at most 5 minutes, then check and report; in zsh write `${var}` when text follows the variable
```

## codex

```
role: secondary
launch: codex (orchestration method orca: --agent codex)
skill dirs: .agents/skills
subagent: the agent binding in `.agents/project.md`
review subagent: the agent binding in `.agents/project.md`
strengths: bounded execution of an approved step, mechanical edits, independent second review
reviewed by: claude
```
