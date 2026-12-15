# Validation tiers

Maps the core tiers (Validation budget in [agent-workflow.md](../../workflow/agent-workflow.md)) to this stack's tools.

| Tier | Run |
| --- | --- |
| T0 | Automated checks only. |
| T1 | <Smoke: one environment, default settings, drive the flow once.> |
| T2 | <T1 plus the variations the change's risk calls for.> |
| T3 | <T2 plus every environment the change depends on.> |
