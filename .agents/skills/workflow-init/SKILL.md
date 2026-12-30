---
name: workflow-init
description: Bootstrap a repository that has just installed the workflow — interview the user for the project's checks, test and review commands, docs layout and stack, write the project configuration, add a glossary stub, ADR folder and behavior-doc template, create the status labels after confirmation, and run a health check. Use after install.sh, or when the user says "/workflow-init", "set up the workflow", or "initialize the workflow in this repo".
version: 1.0.0
---

# Workflow Init

Take a repository from "just installed" to "ready for `spec` and `pick-next`". Interview first: propose a default for every question and let the user answer "yes" to accept it. Read [the repository workflow](../../workflow/agent-workflow.md) for the lifecycle the labels encode.

## Steps

1. **Read the state.** Run `scripts/health-check` from [this skill](scripts/health-check) (read-only) and keep its report. Stop and report when `.agents/workflow.lock` is missing: the installer has not run. Read `.agents/project.md`, the installed packs under `.agents/packs/`, and the repository layout, so every proposed default comes from what is there.
2. **Interview.** Ask one question at a time, each with a proposed default, in this order:
   - the stack: an installed pack, or none;
   - the checks: build, test command, format command, minimum runtime; start from the pack's `project-example.md` when a pack is installed;
   - the review command and the review bots, if any, and whether the agent may re-trigger them on its own (`review.retrigger`: `on-request`, the default, or `auto`);
   - the task-size keys: the most code files a size S ticket touches (`size.s.max-files`, default 6) and the project's escalators (`size.escalators`, default none);
   - the docs layout: behavior docs folder (default `docs`), ADR folder (default `docs/adr`), glossary path (default `GLOSSARY.md`).
   The step is done when every key has an answer or an explicit "none".
3. **Write the project configuration.** Fill the placeholders in `.agents/project.md` with the answers. Show the resulting diff and apply it after the user agrees. A value the user already set stays as it is; propose a change and wait for the answer.
4. **Create the scaffolding that is missing.** For each of these, create it only when its path does not exist, and list the ones skipped because they did:
   - the glossary stub from `.agents/templates/glossary.md`;
   - the ADR folder with `.agents/templates/adr-template.md` as `0000-template.md`;
   - the behavior-doc template, copied from `.agents/workflow/behavior-doc-template.md` into the behavior docs folder.
5. **Status labels.** Run `scripts/status-labels --list`, show which of the eight lifecycle labels are missing, and ask. Run `scripts/status-labels --create --yes` only after the user says yes.
6. **Merge gates (optional).** Offer each and apply it only after the user says yes:
   - the `Before merge` CI check: copy `.agents/templates/before-merge.yml` to `.github/workflows/before-merge.yml`. Say that without branch protection on the default branch the red check warns but does not block a merge;
   - the merge guard hook, for each installed agent whose adapter ships `.agents/adapters/<agent>/merge-guard.md`: follow that file, reading the agent's settings file first and merging the hook into it, keeping every existing setting. Say that with it on the agent cannot merge into the default branch even when asked.
7. **Health check.** Run `scripts/health-check` again and report each line: installed version, `gh` authentication, sub-issue and dependency API availability, `workflow-check`. A `warn` reading "unverified" means the repository has no issues yet; the first spec run confirms it.

## Report

End with what was written, what was skipped because it existed, the labels created, the merge gates added, and the health-check lines. Leave committing to the user.
