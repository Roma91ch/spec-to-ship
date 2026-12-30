# iOS stack pack

Stack knowledge for iOS apps built with SwiftUI. The core workflow ([../../workflow/README.md](../../workflow/README.md)) names no stack; this folder holds what it defers to. A new stack starts from `.agents/packs/_template` in the spec-to-ship repository.

| File | Holds |
| --- | --- |
| [project-example.md](project-example.md) | Build, test, format and minimum-runtime keys for the project configuration |
| [edge-cases.md](edge-cases.md) | iOS edge-case checklist |
| [escalators.md](escalators.md) | iOS changes that make a ticket at least size M |
| [tiers.md](tiers.md) | Validation tiers T0–T3 mapped to simulator and device tools |
| [skill-map.md](skill-map.md) | Technology → skill, read by `skill-selection` |
| [recommended-skills.md](recommended-skills.md) | Third-party skills: source, install command, when to use |
| [scripts/prune-derived-data](scripts/prune-derived-data) | Weekly prune of stale worker build output, with a launchd plist; install notes in its header |
| [reproduction.md](reproduction.md) | Steps for reproducing an iOS bug |

Pack skills (owner-authored, generic; they live in `.agents/skills` so agents discover them):

- `device-validation` — validate a change live on a simulator or device
- `dynamic-type-ui` — keep screens usable at every Dynamic Type size
- `hitches` — record and analyze an Animation Hitches trace on a device
- `swiftui-form-editor` — Form-based editors with focus, keyboard bar and reorder sheet

Project facts these skills read are in the project's `.agents/project.md` (Device validation).
