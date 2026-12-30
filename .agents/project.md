# Project

Read by every workflow skill. Keep it short; facts only.

This is the workflow's source repository. `install.sh` never copies this file into a target: a target gets `templates/project.md`.

## Project configuration

```
test command:     tests/run && tests/install-test && tests/prune-test && tests/rotate-test && tests/workflow-init-test && tests/smoke
review.command:   /code-review {effort} --fix {target}
review.bots:      chatgpt-codex-connector[bot]
review.retrigger: on-request
size.s.max-files: 6
size.escalators:  none
worktree.root:    ../spec-to-ship-worktrees
worker cleanup:   none
stack pack:       none
skill map:        the table below
```

## Checks

Run in this order, the order CI runs them (`.github/workflows/ci.yml`). Each command works in bash and zsh.

1. `scripts/workflow-check`
2. `scripts/workflow-check privacy`
3. shellcheck, on every tracked shell script outside `tests/fixtures`:
   `git ls-files | grep -v '^tests/fixtures/' | while IFS= read -r f; do head -1 "$f" 2>/dev/null | grep -q '^#!.*\(bash\|sh\)' && printf '%s\n' "$f"; done | tr '\n' '\0' | xargs -0 shellcheck -S warning -x`
4. `tests/run && tests/install-test && tests/prune-test && tests/rotate-test && tests/workflow-init-test`
5. Markdown links, CI only when `lychee` is not installed locally:
   `lychee --max-retries 3 --retry-wait-time 5 --timeout 20 --exclude-path tests/fixtures --no-progress '**/*.md'`
6. `tests/smoke` (CI runs it on Ubuntu and macOS)

## Skill map

| Technology | Skill |
| --- | --- |
| Bash scripts (`scripts/`, `tests/`, `install.sh`) | none |
| Skills and workflow docs (`.agents/skills/`, `.agents/workflow/`) | writing-for-agents |

## Spec

- Instructions file: none at the repository root; agents read `.agents/workflow/agent-workflow.md` and this file.
- Behavior docs: `docs/` (`docs/design.md`). ADRs: `docs/adr/`. Glossary: `.agents/workflow/GLOSSARY.md`.
- Test conventions: each suite is a bash script under `tests/` that runs fixtures from `tests/fixtures/` and prints one `ok` or `FAIL` line per case; a new rule gets a case in the suite of the script it changes.
- Edge-case checklist: the generic one in `spec`; no stack pack adds to it.
- Shared files (conflict hotspots): `.agents/workflow/agent-workflow.md`, `scripts/workflow-check`, `install.sh`.
- Required skills: none.
- Agent bindings: none; `agents.md` roles apply as written.
- Vendored third-party skills: none.
- Live data: no.

## Tracker notes

- No GitHub Project: the `status:*` labels carry the lifecycle (`.agents/skills/workflow-init/scripts/status-labels --list`). Right after a label is created, `--list` can report it missing for a minute while GitHub's label search catches up.
- Branches: `<type>/<issue-number>-<slug>`.
- The review bot's login is `chatgpt-codex-connector[bot]`; `gh pr view` shows it as `chatgpt-codex-connector`, so match both.
- At its usage limit the review bot posts a usage-limit comment and a review summary whose state reads `"status":"failed"` for the head SHA. That is not a review: stop waiting and run the one inline review.

## Gotchas

- shellcheck 0.12 adds SC2337 (`grep -q` in a pipe under `pipefail`) and warns on the test scripts; the older shellcheck on CI's Ubuntu runner does not. A local SC2337 finding alone is not a failed check.
