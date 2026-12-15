---
name: swiftui-form-editor
description: Build or change a SwiftUI Form-based editor (keyboard, previous/next field navigation, focus after adding rows, numeric fields, nested rows, reorder sheet) with a focus enum, a scroll target, a keyboard bar and a reorder sheet. Use when adding fields, rows or sections to a Form, wiring focus or a keyboard bar, scrolling to off-screen fields, or reordering rows across sections; do not use for read-only screens or non-Form layouts.
---

# SwiftUI Form editor

Load `swiftui-expert-skill` and `swift-concurrency` first. The project's reference implementation and behavior doc are in `.agents/project/ios-validation.md` (Form editor).

## Focus and scrolling

- `Form` is lazy: assigning `@FocusState` to a field that is off screen silently does nothing. Move focus through a `scrollTarget` state, never by assigning `focusedField` directly:
  - wrap the form in `ScrollViewReader`; on `.onChange(of: scrollTarget)` call `proxy.scrollTo(id, anchor: .center)`, wait ~250 ms, then set `focusedField`.
  - after dismissing a sheet (e.g. a picker) wait ~400 ms before setting `scrollTarget`, or the sheet's dismissal resets focus.
- Every scroll target needs an explicit `.id` on the row (`ForEach` rows included, `.id(item.id)`); `scrollTo` does not find rows by `ForEach` identity alone. Map a field to its scroll id (`scrollID`) when the id is the row's.
- Keep one focus enum with a case per focusable field (`case itemAmount(UUID)`); the focus order is a computed array that mirrors the on-screen order exactly. A wrong order makes "next" jump across the form.
- After adding a row set `scrollTarget` to its first text field so the keyboard stays open.

## Keyboard bar

- iOS 26's keyboard toolbar is always a centered floating bubble; `ToolbarSpacer(.flexible, placement: .keyboard)` does not widen it.
- For a full-width bar use `.safeAreaInset(edge: .bottom)` shown while `focusedField != nil`: `HStack { Spacer(); previous; next; Done }` with `.glassEffect(.regular, in: Capsule())`, fixed height (60), horizontal padding ~12. `ConcentricRectangle` rendered as a plain rectangle on device; use an explicit shape.
- Previous/next are disabled at the ends of the focus order.

## Fields

- Numeric amount: bind `TextField(value:)` to a `Binding<Double?>` mapping `<= 0` to `nil`, so a new row is empty. Show the "can't be empty" hint after the field was left (`touchedFields`), not immediately.
- Make a whole row tappable: `.frame(maxWidth: .infinity, alignment: .leading)` + `.contentShape(Rectangle())` (also on picker list rows under `.buttonStyle(.plain)`).
- Menus that replace pickers (category/type/unit): a `Menu` with an inner `Picker`, label `Text + chevron.up.chevron.down`, brand colour, `HStack(spacing: 20)`.
- A label + `TextField` row: use `HStack { Text(label).layoutPriority(1); TextField(...).frame(minWidth: 60) }`, not `LabeledContent`. In `LabeledContent` the field takes half the row and truncates longer (e.g. Ukrainian) labels; `layoutPriority` on its label has no effect.
- A plain `Picker` needs its own Form row. Stack two in one row (a `VStack` inside a row view) and tapping the second one opens the first one's menu. Put each `Picker` directly in the `Section`. A `Menu`-label `HStack` (rule above) is fine.
- One action is a button, not a `Menu` unless the project says otherwise; a destructive remove is a `Menu` with a single destructive item only when the user asks for it.

## Nested data

- Put children inside their parent in the draft model and derive the flat list (`parents.flatMap(\.children)`) so validation and persistence keep working; no migration needed.
- Loose children from older data are placed by one function used by every entry path.

## Reordering

- Do not set `.environment(\.editMode, .active)` on the `Form` (greys NavigationLinks like "Country"); on a `ForEach` it has no effect. Put reordering in a separate sheet with its own `List` in edit mode.
- SwiftUI `List` + `onMove` cannot make headers non-draggable while still accepting drops into empty or collapsed sections: it rejects a drop whose target position is a `moveDisabled` row, and a header that stays movable shows a drag handle. Do not go back to it.
- The Reorder sheet is a `UICollectionView` list (a `UIViewController` wrapped by `UIViewControllerRepresentable`): one section per parent, item 0 the header (no `reorderingHandlers.canReorderItem`, no handle), children with `UICellAccessory.reorder(displayed: .always)`, and `targetIndexPathForMoveOfItemFromOriginalIndexPath` clamping `item` to `>= 1` so a drop never lands above a header. Dropping at item 1 works for empty and collapsed parents.
- Parents are reordered with chevron buttons in the header, not by drag. A collapsed parent expands after receiving a drop.
- Keep the layout → model logic in a pure function and unit-test it.

## Testing

- `mobile-mcp` cannot hold-and-drag; verify drag on a physical device and cover the logic with tests.
- Taps under the navigation bar are swallowed; scroll the target below it. Sheets and the keyboard shift coordinates, so re-list elements after each action.
- A string catalog: insert entries as text; rewriting the file with a JSON dump reformats thousands of lines.
