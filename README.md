# spec-to-ship

A spec-driven delivery workflow for coding agents: idea, spec, tickets, pull requests and verified delivery, with approval gates and evidence at each step.

Work in progress. The first import, installer and documentation land in follow-up pull requests.

## Install

```
git clone https://github.com/Roma91ch/spec-to-ship.git
cd your-repo && ../spec-to-ship/install.sh --pack ios --agent claude-code
../spec-to-ship/install.sh --update
```

Omit `--pack` for the core only. `--agent` is `claude-code` or `codex`. The installer needs a git repository and the GitHub CLI, and writes `.agents/workflow.lock`. See [docs/design.md](docs/design.md) for what it will and will not overwrite.

## Layout

| Path | Holds |
| --- | --- |
| `.agents/skills`, `.agents/workflow` | The core: ten skills and the workflow docs |
| `.agents/packs` | Stack packs (`ios`) and `_template` for a new stack |
| `adapters` | Claude Code, Codex and Orca specifics |
| `templates` | Project, environment, glossary and ADR templates |
| `scripts/workflow-check`, `tests` | The checker, the privacy gate and their fixture tests |
| `docs/adr` | Design decisions |
