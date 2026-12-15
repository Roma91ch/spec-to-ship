# The workflow is distributed by a copying installer with a lock file

---
status: accepted
---

This repository is installed by a script that copies the core (and any packs) into the target repository and writes a workflow lock: version, source commit and a hash per core file. `--update` replaces core files only and refuses to overwrite a locally modified one without `--force`. It never touches project configuration or local environment files.

## Considered Options

- A git submodule: rejected, agents discover skills by path and a submodule hides local edits from the project.
- A Claude Code plugin: rejected for now, it ties the workflow to one agent; `npx skills add` compatibility is a follow-up.
