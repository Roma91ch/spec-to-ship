# <Stack> stack pack (template)

Copy this folder to `.agents/packs/<stack>/` and fill every file. A pack holds the stack knowledge the core workflow defers to; it never names a project or an agent provider. Stack words are allowed here.

| File | Holds |
| --- | --- |
| [project-example.md](project-example.md) | A worked example of the project configuration for this stack: build, test, format, minimum runtime |
| [edge-cases.md](edge-cases.md) | The stack's edge-case checklist, read by `spec` after the generic one |
| [escalators.md](escalators.md) | Stack changes that make a ticket at least size M, read after the core escalators |
| [tiers.md](tiers.md) | Validation tiers T0–T3 mapped to this stack's tools |
| [skill-map.md](skill-map.md) | Technology → skill, read by `skill-selection` |
| [recommended-skills.md](recommended-skills.md) | Third-party skills to install: source, install command, when to use |
| [reproduction.md](reproduction.md) | Steps for reproducing a bug on this stack |

Pack skills owned by the pack author are listed here with their folder under `.agents/skills`:

- `<skill>` — <one line>

Third-party skills are referenced in `recommended-skills.md` and never copied into the pack.
