# Codex adapter

Codex reads skill metadata from `agents/openai.yaml` inside a skill folder. The installer copies each file from `skills/<skill>/openai.yaml` here to `.agents/skills/<skill>/agents/openai.yaml` when the target uses Codex (`--agent codex`).

Project instructions: add a line to `AGENTS.md` pointing at `.agents/workflow/agent-workflow.md` and `.agents/project.md`.

The skills with metadata: `pick-next`, `investigate-bug`, `review-pr`, `triage-issue`, `verify-delivery`.
