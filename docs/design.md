# Design notes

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
