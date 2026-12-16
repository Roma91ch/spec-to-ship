# Changelog

Versions follow [Semantic Versioning](https://semver.org).

## Unreleased

- Fix: the installer now ships the Claude Code image-upload recipe to `.agents/adapters/claude-code/` with `--agent claude-code`, and the workflow docs point to `.agents/environment.example.md`; both were dangling paths in installed repositories.

## 0.1.0

First release.

- Core: eleven skills (`workflow-init`, `spec`, `triage-issue`, `pick-next`, `ship-issue`, `investigate-bug`, `review-pr`, `review-fix-loop`, `verify-delivery`, `finish-task`, `skill-selection`) and the workflow docs.
- Packs: `ios`, and `_template` for a new stack.
- Adapters for Claude Code, Codex and Orca.
- `install.sh`: repeatable `--pack`, `--agent`, `--update`, `--force`, `--dry-run`; a workflow lock with a hash per file; rollback on failure.
- `scripts/workflow-check`: structure and wording checks, `trace` (rule IDs to tests) and `privacy` (nothing private in the repository).
- CI on Ubuntu and macOS with an installer smoke test.
