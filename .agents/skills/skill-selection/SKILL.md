---
name: skill-selection
description: Choose exactly which skills a task needs before starting it. Use at the start of any code task (feature, bug fix, refactor, review, investigation) and before writing a spec for a worker or subagent, so that only relevant skills are loaded and a missing one is proposed, never installed.
---

# Skill selection

Run this before writing code or a worker spec. It takes a minute, not a research project.

## 1. Assess the task

In one or two lines: what changes, which modules or files it touches, and what "done" looks like. Open the files the task touches and read their imports and main types before naming the stack. Every third-party framework found there is part of the stack, including a thin wrapper whose real content lives in a vendor's dashboard.

## 2. List the technologies involved

Name each technology the task really touches, third-party SDKs and the vendor dashboards behind them included. Leave out what it only brushes past.

## 3. Match each technology to a skill

Read the maps in this order; the first match for a technology wins:

1. The project's skill map: `.agents/project.md` (Skill map).
2. The active stack pack's skill map: `.agents/packs/<stack>/skill-map.md`.
3. Installed skills: the skill folders of the running agent, listed under `skill dirs` in `.agents/workflow/agents.md`.

Choose the smallest set that covers the stack, usually one to three skills. When a project skill and a general skill cover the same technology, take the project skill.

**Gap:** a technology that no map entry or installed skill covers.

- Searching outside is optional: check https://skills.sh/ or run `npx skills find <query>` (the `find-skills` skill explains how), when available.
- Judge whether a result would do better than what is installed: does it cover this use, is it current for this SDK, does its source have real installs?
- If it would, propose it to the user with its name, link and one line on why. Never install it; carry on with the installed skills unless the user installs it.
- If nothing good turns up, say so in one line and continue.

## 4. Load only what you chose

- Invoke only the chosen skills, never others "just in case".
- Load a skill when its part of the task begins when the task has clear phases (build, then verify).
- When the scope changes and a new technology comes in, repeat steps 2 and 3 for that part only.

## Output

State the choice before starting:

```
Stack: <technologies>
Skills: <chosen skills>
Gap: <technology>. Proposed: <name> (<link>), because <reason>.
```

When handing work to a worker or subagent, put this block in its spec and add: "Use only these skills; do not load others."
