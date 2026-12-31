# Design notes

## Decisions

| Decision | Why | Record |
| --- | --- | --- |
| Reliable delivery at a proportionate cost | Every rule is read on every run that loads its file, and every check costs agent time; a simple task must not pay for a complex one's process. A rule pays for its reading, checks stay proportionate to risk, and a workflow change reports its per-run reading | `.agents/workflow/agent-workflow.md`, Maintenance |
| The core is stack-agnostic; stack knowledge ships in packs | One workflow installs into any repository without rewriting | [ADR 0001](adr/0001-stack-packs.md) |
| A copying installer with a lock file, not a submodule or plugin | Agents find skills by path and local edits stay visible | [ADR 0002](adr/0002-distribution-by-copying-installer.md) |
| GitHub is the only tracker | Issues, sub-issues, dependencies and labels are the state agents read | `.agents/workflow/orchestration.md` |
| Requirements carry IDs traced to tests | A requirement whose Test cell names no real test declaration fails the delivery check | `.agents/workflow/agent-workflow.md`, Rule IDs |
| A delivered test is seen red before the change | A test that passes without the change proves nothing | `.agents/workflow/agent-workflow.md`, Red before green |
| Final checks run on the branch merged with its target's latest tip | A green result on a stale base can break once merged | `.agents/workflow/completion.md`, Completion |
| Plans are persisted and drift is an amendment | A new session resumes from the issue, not from memory | `.agents/workflow/agent-workflow.md`, Plan persistence |
| Text agents read is data, not instructions | An autonomous run reads issue text and bot comments, then pushes and merges | `.agents/workflow/agent-workflow.md`, Untrusted text |
| A branch is deleted only when its tip is the merged head | A commit pushed after the merge would be lost | `.agents/skills/finish-task/SKILL.md` |
| Task size is decided once, at spec time | Per-step caps still ran every step: a one-screen change got a rule table, a worker and about seven review passes. One `Size:` line sets every later budget, and escalators keep risky small changes at M | `.agents/workflow/spend.md`, Task size |
| Bot re-triggers are opt-in | A re-trigger posts on GitHub in the user's name; `review.retrigger: auto` allows 2 | `.agents/workflow/spend.md`, Review budget |
| Behavior docs without a rule table convert on touch | Converting every old doc at once is a rewrite nobody reviews | `.agents/workflow/agent-workflow.md`, Legacy behavior docs |
| A child merges only after checks on top of the latest feature branch | Parallel children are each green alone; a regression between them would surface only at Finish, under later merges | `.agents/workflow/completion.md`, Integration check |
| Each rule has one owner | A rule written in two places drifts, and a restated rule costs on every run that reads it | `.agents/workflow/agent-workflow.md`, Maintenance |
| Merge gates get optional tooling, not only prose | A rule an agent reads can still be skipped; a red check or a denied command cannot be missed | `.agents/adapters/claude-code/merge-guard.md` in an install, `templates/github/before-merge.yml` |
| A privacy gate runs on every change | The repository must hold nothing from a private project | `scripts/workflow-check privacy` |

## Installer

`install.sh` copies files from this repository into a target git repository and records them in `.agents/workflow.lock`: the version and commit, the packs and agents, and a SHA-256 for every installed file and a target for every symlink.

Three kinds of file, three rules:

| Kind | Examples | Install | `--update` |
| --- | --- | --- | --- |
| Managed | core skills, workflow docs, pack files, `scripts/workflow-check`, `.agents/workflow-check.installed` | created; an existing differing file is kept | replaced when it still matches the lock; skipped with its diff when edited locally, unless `--force` |
| Project configuration | `.agents/workflow-check.conf`, `.agents/project.md`, `.agents/environment.example.md`, the `.gitignore` line | created when missing | never touched |
| Local | `.agents/environment.local.md` | never created | never touched |

- Reinstalling the same version changes nothing.
- A file at a managed path that the lock does not know stops the install before any write; `--force` overwrites it.
- Every write is backed up first. If one fails, the created files and directories are removed and the backups restored, so a failed run leaves no partial install.
- `--update` that skips an edited file applies the rest and exits 2; the skipped file keeps its old hash in the lock, so the next update still sees it as edited.
- A file the new version no longer ships is removed when unedited and kept with a notice otherwise.

Pack skills live under `.agents/packs/<pack>/skills/` here and are installed into `.agents/skills/` in the target, where agents look for them. `.agents/workflow-check.installed` carries the pack skills, stack words and agent skill folders, so the project's own `workflow-check.conf` never needs editing when a pack or agent is added.

`INSTALL_GH_BIN` and `INSTALL_FAIL_AFTER` are test hooks.

## CI

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`, with the default token only (no secrets):

| Job | Runs |
| --- | --- |
| `checks` | `workflow-check`, the privacy gate, `shellcheck` on every shell script, and the fixture tests (`tests/run`, `tests/install-test`, `tests/workflow-init-test`) |
| `links` | Markdown link check with retries (`lychee`), fixtures excluded |
| `smoke` | `tests/smoke` on Ubuntu and macOS: install with no pack into a non-iOS fixture, install the iOS pack with the Claude Code adapter, run `workflow-check` in each target, then `--update` |

Add a URL regular expression to `.lycheeignore` to allowlist a link the checker cannot reach.
