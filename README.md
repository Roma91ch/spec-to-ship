# spec-to-ship

[![CI](https://github.com/Roma91ch/spec-to-ship/actions/workflows/ci.yml/badge.svg)](https://github.com/Roma91ch/spec-to-ship/actions/workflows/ci.yml)

A spec-driven delivery workflow for coding agents. An idea becomes a reviewed specification, the specification becomes tickets, the tickets become pull requests, and every pull request carries evidence that each requirement was met. The agent does the work; a human approves the spec and merges the result.

## The problem

Agents write code quickly and lose the thread: requirements drift between the chat and the pull request, "done" means "it compiles", two agents grab the same ticket, and nobody can say which test proves which requirement. spec-to-ship puts gates and evidence around the agent so that speed does not cost trust.

## The flow

```mermaid
flowchart LR
  idea([Idea]) --> spec["spec<br/>grill, slice, approve"]
  spec --> issues[Umbrella and child issues]
  issues --> pick["pick-next<br/>claim and plan"]
  pick --> ship["ship-issue<br/>red-first tests, implement, review rounds"]
  ship --> verify["verify-delivery<br/>fresh base, criterion to evidence"]
  verify --> pr[Pull request]
  pr --> human{{Human merges}}
  human --> finish["finish-task<br/>clean up, close"]
```

Two gates are fixed: the spec needs the user's approval before any ticket exists, and nothing merges to the default branch without the user (the hexagon).

## Install

```
git clone https://github.com/Roma91ch/spec-to-ship.git
cd your-repo
../spec-to-ship/install.sh --pack ios --agent claude-code
```

Omit `--pack` for the core only; `--agent` is `claude-code` or `codex`. The installer needs a git repository and the GitHub CLI and writes `.agents/workflow.lock`. Update later with `../spec-to-ship/install.sh --update`: it replaces only files you have not edited and shows the diff of the ones you have. Details: [docs/design.md](docs/design.md).

Then ask your agent to run `workflow-init`. It interviews you for the project's checks, test and review commands, docs layout and stack (every question has a default you accept with "yes"), fills `.agents/project.md`, adds a glossary stub, an ADR folder and a behavior-doc template where they are missing, creates the `status:*` labels once you confirm, and runs a health check.

## Skills

| Skill | Use it to |
| --- | --- |
| `workflow-init` | Bootstrap a freshly installed repository |
| `spec` | Turn an idea into an approved specification and its GitHub issues |
| `triage-issue` | Make a vague issue actionable: scope, decisions, acceptance criteria |
| `pick-next` | Rank ready issues, or claim one and plan it |
| `ship-issue` | Take an approved issue or umbrella to a pull request without per-step approvals |
| `investigate-bug` | Reproduce a bug, isolate the cause, define regression coverage |
| `review-pr` | Review a pull request against its issue and acceptance criteria |
| `review-fix-loop` | Review, fix and re-review until a round finds nothing new |
| `verify-delivery` | Map every acceptance criterion to observed evidence |
| `finish-task` | Clean up after a merge and update the issue |
| `skill-selection` | Pick the few skills a task needs before starting |

## Principles

- **Gates.** The user approves the spec, the plan for anything not ready, and every merge to the default branch. An autonomy grant names exactly which of commit, push, pull request and child merge an agent may do.
- **Roles.** The workflow speaks of a primary and a secondary executor and a reviewer; one file maps roles to the agents you use.
- **Evidence.** A pull request maps each acceptance criterion to a test or an observation as Pass, Fail or Unverified. Each requirement has an ID (R1, R2, ...); `workflow-check trace` fails a requirement whose test is not a real test declaration, and each new test is recorded failing before the change that makes it pass.
- **Packs.** The core names no stack. Stack knowledge (validation tiers, reproduction steps, edge cases, a skill map) ships in a pack: `ios` today, `_template` for another stack.
- **Drift is a decision.** A change to an approved spec is recorded as an amendment, never absorbed silently.

## Demo

A small SwiftUI app with one real spec-to-ship run, issues and pull requests included: [spec-to-ship-demo](https://github.com/Roma91ch/spec-to-ship-demo).

- Spec and behavior doc: [umbrella issue 3](https://github.com/Roma91ch/spec-to-ship-demo/issues/3), children [4](https://github.com/Roma91ch/spec-to-ship-demo/issues/4), [5](https://github.com/Roma91ch/spec-to-ship-demo/issues/5), [6](https://github.com/Roma91ch/spec-to-ship-demo/issues/6).
- Install and `workflow-init`: [pull request 1](https://github.com/Roma91ch/spec-to-ship-demo/pull/1).
- Child pull requests: [7](https://github.com/Roma91ch/spec-to-ship-demo/pull/7), [8](https://github.com/Roma91ch/spec-to-ship-demo/pull/8), [9](https://github.com/Roma91ch/spec-to-ship-demo/pull/9); final pull request with the evidence map: [10](https://github.com/Roma91ch/spec-to-ship-demo/pull/10).

## Verification

Each claim above has a check you can run or read:

- `tests/run`, `tests/install-test` and `tests/workflow-init-test` are three separate suites: the checker fixtures, the installer and `workflow-init`. Run all three.
- [CI](.github/workflows/ci.yml) runs `scripts/workflow-check`, the link check and an installer smoke test on Ubuntu and macOS.
- `scripts/workflow-check privacy` fails when anything private is in the repository.
- The demo's behavior doc maps every rule to a test, checked by `scripts/workflow-check trace`.

## Layout

| Path | Holds |
| --- | --- |
| `.agents/skills`, `.agents/workflow` | The core: eleven skills and the workflow docs |
| `.agents/packs` | Stack packs (`ios`) and `_template` for a new stack |
| `adapters` | Claude Code, Codex and Orca specifics |
| `templates` | Project, environment, glossary and ADR templates |
| `scripts/workflow-check`, `tests` | The checker, the privacy gate and their fixture tests |
| `docs` | Design notes and decisions |

## Credits

The writing guidance in the skills and the glossary and ADR habits adapt ideas from [Matt Pocock's skills](https://github.com/mattpocock/skills) (MIT). The iOS pack points to third-party skills it does not vendor; see `.agents/packs/ios/recommended-skills.md`.

## Licence

MIT, see [LICENSE](LICENSE).
