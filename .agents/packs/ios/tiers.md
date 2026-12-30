# iOS validation tiers

Maps the core tiers (Validation budget in [agent-workflow.md](../../workflow/agent-workflow.md)) to iOS tools; the `device-validation` skill drives them.

Pick a **validation tier** from who sees the UI and how risky its layout is. Name the tier and the reason in the plan; never raise it silently (the user can). When unsure, take the lower tier and say so.

| Tier | When | Run |
|---|---|---|
| **T0** | No UI to drive: model, package, domain logic | Nothing; say "not validated on device, no UI" |
| **T1 Smoke** | Internal-only UI (DEBUG or TestFlight gated), or production copy, state or logic with no layout change | One simulator, portrait, default text size; drive the flow once |
| **T2 Standard** | Production row, button or section made of standard controls in a system `List` or `Form` | T1 plus AX5 portrait. Add xxxLarge and AX1 only if the code branches on `isAccessibilitySize`, uses `ViewThatFits` or fixed `@ScaledMetric` sizes |
| **T3 Full** | Production custom layout: pinned or floating CTA, split, hero, grid or carousel, `safeAreaInset`, new full screen or keyboard sheet | T2 plus landscape; iPad once for a new screen or split; AX3 only where column rules exist |

Signals in the diff: `#if DEBUG`, debug-only screens or an internal-tools section mean internal-only (T1 at most). `GeometryReader`, `LazyVGrid`, `NavigationSplitView`, fixed frames or a pinned bar mean T3.

A physical device is for haptics, camera, on-device models, hitches, cloud sync and real purchases. A runtime older than the newest simulator is for new API, persistence predicates, or a bug reported on that version.

## Blocking tools

A review or a worker never calls these: they drive the Xcode app and can block with no timeout.

- The Xcode MCP tools (`BuildProject`, `RunAllTests`, `RunSomeTests`, `RunProject`, `RenderPreview`, `RunCodeSnippet` and the rest of that server).
- Scripted Xcode UI (AppleScript or computer-use clicks on Xcode).

Build and test with `xcodebuild`, as `build` and `test command` in the project's `.agents/project.md` give it (shape in [project-example.md](project-example.md)).
