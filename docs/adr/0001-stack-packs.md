# The workflow core is stack-agnostic; stack knowledge ships in packs

---
status: accepted
---

The core names no project, provider or stack. Stack knowledge (validation tool map, reproduction steps, edge cases, skill map) lives in a stack pack folder under `.agents/packs/<stack>/`, iOS first, with a template for other stacks. Project facts (checks, test and review commands, review bots, worktree root) live in `.agents/project.md` in the installing repository.

`scripts/workflow-check` enforces the rule with word lists from `.agents/workflow-check.conf`: core files may not contain project, stack or issue-number wording; pack files may contain their stack's words. Third-party skills are referenced by source and install command, never vendored into a pack.

## Considered Options

- One workflow with stack facts inline: rejected, it cannot be installed in another repository without rewriting it.
- A configuration file per stack in the core: rejected, a pack also carries prose and skills, not only values.
