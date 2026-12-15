---
name: dynamic-type-ui
description: Build or change SwiftUI screens so they stay fully readable and usable at every Dynamic Type size (up to AX5), in portrait and landscape. Use when adding or editing any view, row, card, button, chip or screen; when a layout truncates, clips or overlaps at large text sizes; or when reviewing UI for accessibility scaling. Covers font tokens, ViewThatFits stacking, dropping decoration, floating-CTA relocation, grid column rules, icon-only buttons with VoiceOver labels, and the simulator check at AX1/AX3/AX5.
---

# Dynamic Type UI

Every user-facing view must read fully and stay operable at the largest sizes. Never fix a large-size layout by truncating, shrinking or hiding information. Rearrange it, and drop decoration first.

## Fonts

- Use the project's typography tokens or a system text style (`.body`, `.caption2`…). All of them scale.
- Never use `.font(.system(size:))` for text. A fixed size ignores Dynamic Type. A custom size must be an `@ScaledMetric(relativeTo: <style>)` value, or a `Font.custom(_:size:relativeTo:)`.
- Icons beside text use a text style (`.caption2`, `.footnote`) so they scale with the label. A fixed `.system(size:)` icon is a bug.
- An icon inside a fixed-size container (44pt circle button, 38pt tile square) gets `.dynamicTypeSize(...DynamicTypeSize.xxxLarge)` on the image, so it can't outgrow the container at AX sizes. The container stays fixed; never grow it to fit the icon.
- Fixed point sizes for frames (step-number column, edit-button circle, carousel card width) also go through `@ScaledMetric`, optionally with a `min(…, cap)`.
- Remove `lineLimit(1/2)` and `minimumScaleFactor` on content the user needs to read. Cap only when the full text would be absurd. Names and titles: up to 4 lines.

## Layout

Rows repeated in one list share one layout chosen by `dynamicTypeSize.isAccessibilitySize` (and, where panes get narrow, the row's measured width, which every row in the list shares), never a per-row `ViewThatFits` whose result depends on content length. `ViewThatFits` stays useful for one-off elements such as buttons, headers, footnotes and metadata grids.

Give a wrapping name the remaining inline width and keep only its trailing controls rigid. Stack the same content from the first accessibility size:

```swift
@Environment(\.dynamicTypeSize) private var dynamicTypeSize

if dynamicTypeSize.isAccessibilitySize {
    VStack(alignment: .leading, spacing: DesignTokens.Spacing.sm) { name; trailing }
} else {
    HStack(spacing: DesignTokens.Spacing.smd) {
        name.frame(maxWidth: .infinity, alignment: .leading)
        trailing.fixedSize(horizontal: true, vertical: false)
    }
}
```

A shared row layout can also stack the list when the row is narrower than a minimum inline width that scales with text size. The project's facts (`.agents/project/ios-validation.md`, Dynamic Type) name the shared layouts to read before changing them.

Rules that bite:

- Build each variant from shared subview properties. Never copy-paste the content.
- A variant only fails to fit if its ideal width is rigid. Text that can wrap always "fits" and breaks mid-word. Don't fight this with `fixedSize` hacks on buttons (it makes them hug and lose full width). If the layout is a known one-or-the-other, branch on `@Environment(\.dynamicTypeSize).isAccessibilitySize` instead.
- `ViewThatFits` measures the ideal size. Put a leading `frame(maxWidth:)` on the stacked variant, not on the row.
- Text's ideal width is its single-line width, so a repeated row containing a long name can choose a different variant from its neighbours. Use the shared text-size rule for lists instead.
- Chips and pills: drop the icon first, then allow wrapping.
- Metadata grids: try one row, then two per row, then one column.
- Label above bars or controls when the label no longer fits beside them.

## Floating and pinned elements

- A floating CTA that wraps to two lines steals vertical space. Move it inline to the end of the scroll content and drop its arrow icon. Use the project's action button and its wrap signal (`.onActionButtonWrapChange { wraps = $0 }` or equivalent). Hide the floating copy and show the inline copy when `wraps` is true.
- A control's label never wraps to a second line: give the action button a `shortTitle` ("Save and Continue" → "Save"). It tries the full title with icon, without icon, then the short title, then wraps. The short title also raises the wrap signal, so the inline relocation above still triggers at the same width.
- Decide inline-vs-floating from measurements that don't change when the control moves (content height + the bar's reserve against the outer container), never from the control's own wrap state alone, or it flips back and forth.
- Exception: a bar that must always stay reachable stays pinned. It stays horizontal and goes icon-only at accessibility sizes instead.
- Icon-only buttons need `.accessibilityLabel` and `.accessibilityHint` set explicitly, so VoiceOver reads them without visible text.
- Section headers in plain lists should be rows, not pinned `Section` headers, so they scroll away at large sizes.
- A scroll view that overflows starts at the top: `.defaultScrollAnchor(.top, for: .initialOffset)` plus `.defaultScrollAnchor(.bottom, for: .alignment)` to keep short content at the bottom. Reset with `ScrollPosition.scrollTo(edge: .top)` when the content changes.

## Grids and carousels

- Grid column count at accessibility sizes comes from one function and is unit-tested; the project's facts give the rule for each grid.
- Carousel cards scale their width with `@ScaledMetric` and cap it.

## Landscape

- At compact height cap a pinned button's label at `.accessibility1`, so it doesn't consume the pane.
- Side-by-side splits follow the project's layout rules (its instructions file).

## Checklist for every UI change

1. No new `.font(.system(size:))` on text, and no icon with a fixed size next to scaling text.
2. No `lineLimit` or `minimumScaleFactor` hiding required content.
3. Every `HStack` that can overflow has a `ViewThatFits` fallback, or an `isAccessibilitySize` branch.
4. Pinned or floating controls are checked for the two-line case.
5. Icon-only states carry an accessibility label and hint.
6. Check a list with a short and a long name side by side.
7. Verify on the simulator at the sizes and orientations the validation tier table in `.agents/packs/ios/tiers.md` calls for; that table is the only place the matrix lives. Commands:

```bash
xcrun simctl ui <udid> content_size accessibility-extra-extra-extra-large   # AX5
xcrun simctl ui <udid> content_size accessibility-extra-large               # AX3
xcrun simctl ui <udid> content_size accessibility-medium                    # AX1
xcrun simctl ui <udid> content_size extra-extra-extra-large                  # xxxLarge
xcrun simctl ui <udid> content_size large                                    # reset
```

   Changing the size can reset scroll and orientation. Re-apply them, and re-launch the app if the view doesn't update. Reset to `large` when done. Follow the `device-validation` skill for driving the app, and say exactly which sizes and screens were not checked.
