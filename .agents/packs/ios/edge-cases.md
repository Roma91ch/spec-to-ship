# iOS edge cases

Walked by `spec` after the generic checklist. Each item becomes a requirement, an acceptance criterion, or "N/A because …".

- **Dynamic Type:** every new or changed view stays readable up to the largest accessibility size; nothing is truncated to fit.
- **Orientation and iPad:** portrait and landscape on iPhone, and the iPad size classes, unless the app is portrait-only on iPhone by decision.
- **Minimum OS:** the change works on the oldest supported iOS, not only the newest simulator; new API is availability-gated.
- **Privacy manifest:** a new required-reason API or tracking domain updates the privacy manifest.
- **App Store review:** a new permission, purchase flow or account feature fits the review guidelines and the store listing.
- **Accessibility:** VoiceOver labels and hints on icon-only controls, sufficient contrast, reduced motion.
- **Persistence:** a model change keeps an existing store opening; predicates are valid on the oldest supported OS.
- **Concurrency:** state crossing an actor boundary is `Sendable`; main-actor work stays on the main actor.
