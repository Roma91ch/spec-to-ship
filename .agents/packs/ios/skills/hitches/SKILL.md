---
name: hitches
description: Record an Instruments Animation Hitches trace on a physical iPhone while the user scrolls or exercises a screen, then analyze it for scroll hitches, hangs, and GPU offscreen-render passes and map findings to SwiftUI source. Use when the user says "hitches", "profile the hitches", "why is X hitchy/janky", "record a hitch trace", "check scroll performance on device", or reports stutter on a screen and wants it measured. Handles the full record → finalize → analyze → diagnose loop, including the xctrace-zombie gotcha that hangs device recordings.
version: 1.2.0
---

# Hitches — Device Scroll-Performance Profiler

End-to-end loop for diagnosing scroll stutter: record an **Animation Hitches**
trace on the physical iPhone while the user exercises a screen, finalize it
cleanly, then analyze it for hitches, hangs, and — the key signal on image-card
screens — **GPU offscreen-render passes**. The device, scheme and source files
to map findings to are in `.agents/project.md` (Device validation).

## When to use

- "hitches" / "profile the hitches" / "record a hitch trace" / "why is <screen> janky"
- User reports stutter/jank on a screen and wants it measured, not guessed.
- Verifying a perf fix landed (before/after offscreen-pass count).

For **recording only** with no analysis, or non-hitch profiling, use the
`swiftui-expert-skill` trace flows directly.

## Prerequisites

- App installed + running on device (use the project's run-on-device skill first if not).
- Device reachable via `xcodebuild -scheme <scheme> -showdestinations`
  (device name and scheme from the project's facts).
- Device reachable **for Instruments specifically** via `xcrun xctrace list
  devices` — this is a separate transport from the one `xcodebuild`/
  `devicectl` use, and lags behind it. A device can build/install/launch fine
  while `xctrace list devices` still lists it under `== Devices Offline ==`.
  Unlocking the phone is not enough to fix this; physically unplugging and
  reconnecting the cable is what re-establishes it. Poll
  `xcrun xctrace list devices` after a replug until the device moves out of
  the offline section before recording — don't just retry `record_trace.py`
  against a device xctrace still considers offline.

## Steps

### 1. Clear stray sessions (critical — prevents the hang)

Interrupted `xctrace` runs leave zombies that own the device and deadlock the
next recording (bundle stalls with only `Trace1.run`, no `form.template`):

```bash
pkill -9 -f "xctrace record"; sleep 2; pgrep -fl xctrace   # expect: none
```

### 2. Record with a fixed time-limit (NEVER the stop-file / Ctrl+C path on device)

Let xctrace hit its own limit and finalize itself. Use a **fresh** output path.
Tell the user to scroll/exercise the target screen for the whole window.

```bash
OUT=~/Downloads/hitches_$(unique-suffix).trace   # fresh path each run
python3 .agents/skills/swiftui-expert-skill/scripts/record_trace.py \
  --device "<device name>" --attach "<app name>" \
  --template "Animation Hitches" --time-limit 18s --output "$OUT"
```

If `~/Downloads` isn't writable in this session (`File path is not readable`),
write into the scratchpad directory instead — same command, just point `OUT`
there.

`Animation Hitches` (not `SwiftUI`) is deliberate: lighter, streams reliably over
the device link, and its hitches lane carries the offscreen-pass narrative we
need. The SwiftUI template tends to hang finalizing over the device link.

**Driving the scroll: mobile-mcp works on a physical device.** Prefer it over
asking the user to scroll manually whenever the recording window needs to be
gap-free: start `record_trace.py` in the background (`run_in_background`),
then immediately issue back-to-back `mobile_swipe_on_screen` calls against the
device id from `mobile_list_available_devices` for the whole window. A human
scrolling by hand will often pause partway through without meaning to, and
that pause reads as a false "Severe Hang" in the hitches analysis (see step 5).
Still ask the user to scroll when you want their subjective feel of the
interaction, not just the numbers.

### 3. Wait for finalization (~90s after the window)

Device finalize is slow. Poll for `form.template`; don't touch the bundle before
it appears. A complete bundle has `form.template`, `instrument_data`,
`corespace`, `symbols` — not just `Trace1.run`.

```bash
until [ -f "$OUT/form.template" ]; do sleep 4; done; echo "finalized"
```

### 4. Analyze

```bash
python3 .agents/skills/swiftui-expert-skill/scripts/analyze_trace.py \
  --trace "$OUT" --json-only --top 8 --top-hitches 8
```

### 5. Interpret

- **Hitch narrative = "Potentially expensive render, N offscreen passes"** is the
  dominant failure mode on image-card screens. Each offscreen pass is a GPU intermediate
  buffer forced by: `.ultraThinMaterial`/`.thinMaterial` (live blur),
  `.shadow` cast from clipped/masked content, `.saturation`/color filters (even
  identity `1.0`), `.blur`, and stacked/redundant `.clipShape`s. On image-card
  grids these multiply by the number of live cards.
- Cross-reference `references/trace-analysis.md` in `swiftui-expert-skill` for
  `main_running_coverage_pct` (CPU-bound vs blocked) and the cause graph.
- **A "Severe Hang" with near-zero `main_running_coverage_pct` in its own
  correlation window is very likely a recording artifact (the user paused
  scrolling), not a real app freeze.** A genuine hang from expensive app work
  shows the main thread busy — real symbols, high coverage — for the hang's
  duration. Don't report a multi-second hang as a regression without checking
  this first; re-record with mobile-mcp-driven continuous scrolling (above) to
  rule it out before concluding anything caused a real freeze.
- Map view names and hot symbols to source; the project's facts list the card layers and the files to open first.

### 6. Report before/after

Lead with a table: hitch count, total hitch ms, worst ms, offscreen-passes
min/max, hangs. Note the recording surface (device vs simulator) since Simulator
inflates GPU cost and isn't apples-to-apples with a device trace.

### 7. Isolating whether a specific commit caused a regression

When the user suspects a *specific recent change* reintroduced hitches (not
"is this screen janky" in general), don't just re-measure HEAD — measure HEAD
against the commit before the suspected change, back to back, same manual
scroll protocol each time:

```bash
git status --short   # confirm clean before switching commits
git checkout <suspect-commit>^ --detach   # or the last known-good SHA
```

Rebuild + reinstall (the project's run-on-device skill), record, wait for finalization,
analyze — then `git checkout <original-branch>` and repeat the same three
steps at HEAD. Compare the two JSON summaries directly; don't rely on memory
of an earlier session's numbers, since thermal state and background load
make traces recorded minutes apart the only fair comparison. This isolates
the suspected commit's actual effect instead of assuming correlation
("I installed a new build and then felt a hitch") means causation — in the
one case this was used for, it showed the suspected commit had *improved*
the numbers, and the perceived hitch was a pre-existing, unrelated cost.

## Fix playbook

1. Gate color filters: apply `.saturation` only when it actually changes something, never identity `1.0`.
2. Cast shadows from a plain filled shape behind the (opaque, clipped) content, not `.shadow` on the masked content.
3. Replace `.ultraThinMaterial` scrims/fills with a dark gradient or solid translucent fill where a live blur isn't essential.
4. Drop redundant `.clipShape`s — one rounded clip per card is enough.

The project's facts name the helpers and the cards these fixes were proven on.

## References

- `swiftui-expert-skill` → `references/trace-analysis.md`, `references/performance-patterns.md`.
