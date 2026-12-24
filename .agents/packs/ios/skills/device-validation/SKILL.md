---
name: device-validation
description: Validate a change live on the iOS simulator or a physical device with rocketsim on simulators and mobile-mcp on physical devices before calling it done — build from the current worktree, install, drive the affected screen, capture evidence, and report exactly what was and wasn't checked. Use for "validate on device", "test it on the simulator", "smoke test", "check the fix on device", or before marking any user-facing change done. Local Mac only; never available in CI or cloud runs.
---

# Device validation

Project facts (app scheme, bundle id, simulator, devices, routes, smoke test, project-specific gotchas) are in `.agents/project.md` (Device validation). Read them first.

A green build and passing tests prove correctness, not behavior. Any change to a user-facing flow (new UI, navigation or state change, a fix for a reported bug) gets driven live before it's called done.

## Only on the local Mac

This needs macOS with Xcode, an iOS simulator runtime, the `rocketsim` CLI (simulators) and the `mobile-mcp` server (physical devices). CI does not run on a Mac runner and has no simulator, and cloud sessions (including `/code-review ultra`) have none either. When none of that is available, **don't fake it**: say "not validated on device — no simulator in this environment" in the report and list the screens a local run should check.

## 1 · Decide what to check

Pick a **validation tier** from who sees the UI and how risky its layout is. Name the tier and the reason in the plan; never raise it silently (the user can). When unsure, take the lower tier and say so. The tier table and the diff signals that raise a tier are in `.agents/packs/ios/tiers.md`.

Independent of the tier:

- **Spend is justified, not default** (Validation budget in the workflow). Each step above T1 (AX sizes, landscape, iPad, a physical device) names its reason: hardware behavior, a new or changed layout, or a bug reported on that target. Children of an umbrella get no pass of their own; the integrated branch gets one.
- **Behavior is validated separately from layout.** Internal-only UI shrinks only the layout matrix; a production code path the diff touches (routing, a destructive action) is still driven once on one simulator.
- Physical phone only for haptics, camera, on-device models, hitches, cloud sync and real purchases. An older supported runtime only for new API, persistence predicates or a bug reported on that version. A foldable-device simulator only on request or when fold or resizability code changes.
- In the report, list by-design omissions in one line ("n/a: T1, internal-only"), not under "not checked".

| Change | Validate on | Proves |
|---|---|---|
| Responsiveness, scroll hitching, latency | Physical phone (`hitches` skill) or a screen recording | Feel |
| Haptics, camera, on-device AI (Foundation Models) | Physical phone (the project's run-on-device skill, see `.agents/project.md`) | Real hardware behavior |
| Fold / resizability | The project's foldable-device simulator (see `.agents/project.md`) | Fold states |
| Pure model, package or domain logic | Nothing to drive; say so explicitly | — |

A post-tap screenshot or element list proves the **end state** only, never that a control feels responsive.

## 2 · Build from the worktree and install

Build the checkout you changed, with its own DerivedData (`~/DerivedData-workers/<workspace-name>`, see Worker build output in the pack's `project-example.md`), so another worktree's build isn't installed by mistake:

```bash
udid=$(xcrun simctl list devices available | grep "<simulator name>" | grep Booted | head -1 | sed -E 's/.*\(([-A-F0-9]+)\).*/\1/')
[ -z "$udid" ] && udid=$(xcrun simctl list devices available | grep "<simulator name>" | head -1 | sed -E 's/.*\(([-A-F0-9]+)\).*/\1/')
xcrun simctl boot "$udid" 2>/dev/null || true
xcodebuild -project <project> -scheme <scheme> -destination "id=$udid" \
  -derivedDataPath ~/DerivedData-workers/$(basename "$PWD") build 2>&1 | grep -E "error:|\*\* BUILD"
xcrun simctl install "$udid" "$(find ~/DerivedData-workers/$(basename "$PWD") -name <App>.app -path '*iphonesimulator*' | head -1)"
xcrun simctl terminate "$udid" <bundle id> 2>/dev/null; xcrun simctl launch "$udid" <bundle id>
```

The project, scheme, simulator name, app name and bundle id come from `.agents/project.md`.

- Use `id=<udid>`, not `name=<device>,OS=latest`: the simulator name can carry a suffix such as `(iOS 27)`.
- Fresh state (first launch, onboarding, first-run setup): `xcrun simctl uninstall "$udid" <bundle id>` before installing. Auto mode can block the uninstall as irreversible even on a simulator you created; do not work around it, create a fresh one instead (`xcrun simctl create "<device> w<task>" <device type id> <runtime id>`) and delete it when done. Delete every simulator you create when the task ends, and never another.
- Physical phone: the project's run-on-device skill. If it reports the device is locked, ask the user to unlock it and open the app.

## 3 · Pick the driver, then drive the screen

| Target | Driver | Why |
|---|---|---|
| Simulator (iPhone, iPad, foldable) | `rocketsim` CLI, background, `--udid <udid>` | About 6x fewer tokens than mobile-mcp and no tool catalog in context (161 vs 980 tokens for one sign-in, simulator-use benchmark). |
| Physical iPhone or real foldable | mobile-mcp | `rocketsim` CLI only targets simulators (`--udid` is a simulator UDID; `interact` has no device option as of 16.9.0). |
| Rotate, fold or unfold a simulator | `duo-rotate.sh` (next to this file) | Headless and verified; no Simulator window needed. Needs the `rocketsim` CLI on PATH. |
| Fold glitches | The project's fold tools | Only with the user's go-ahead; some take the mouse. |

Use mobile-mcp on a simulator only when `rocketsim` cannot do the step (hold, a missing element tree). Say so in the report. Recheck the table when RocketSim ships a device target for `interact`.

The mobile-mcp rules below apply to mobile-mcp; the `rocketsim` loop is `screen` or `elements --agent`, then `interact tap|type|swipe`, then `wait`, then `screenshot`.

Pass the device id to every mobile-mcp call. Read the screen with `mobile_list_elements_on_screen` and tap by `ref`; use screenshots for visuals and for things missing from the tree.

Gotchas, each one hit in practice:

- **Coordinates go stale while scrolling.** A Form or list keeps scrolling briefly after a swipe, so take a fresh list or screenshot before tapping.
- **Rows below the fold are listed too.** The element tree covers the whole scroll content. Confirm on a screenshot that the target is visible before tapping its coordinates.
- **Check focus before typing.** `mobile_type_keys` types into whatever has focus. A newly added row can focus a different field than the one you mean, so tap the intended field and look for `[focused]` in the element list first.
- **Open menus swallow the next tap.** A picker menu or popover left open captures the next tap. Dismiss it (tap its current value) before moving on.
- **Batches can't take screenshots.** `mobile_take_screenshot` can't run inside `mobile_batch_commands`. Batch the taps and typing, then take the screenshot as a separate call.
- **Bottom-pinned bars can report odd coordinates.** A bottom-pinned CTA can report a y-coordinate that looks wrong next to the screenshot. Tap the reported coordinate; it lands.
- **Overlays can be missing from the tree.** Modals over a sheet (review prompt, account prompt) may not appear in the element list. Tap from the screenshot instead of re-querying in a loop.
- **Waiting needs a loop.** In an agent shell a plain `sleep N` can return early. To wait out a timer, use `for i in $(seq N); do sleep 1; done`, and check with `date` if timing matters.
- **No hold-and-drag.** mobile-mcp can't drag. Verify drag-and-drop on a physical device and cover the logic with tests.
- **Landscape mis-maps taps.** Navigate in portrait, rotate, then capture with `xcrun simctl io "$udid" screenshot <file>`. On the iPad simulator `set_orientation` can drop the app to the Home Screen: `xcrun simctl launch "$udid" <bundle id>` brings it back.
- **Sheet in landscape with the keyboard up is unreliable.** The simulator can draw the app in portrait inside the landscape frame (only the keyboard rotates) and stay that way. Don't call it a layout result: report landscape as not checked.
- **Transient states need a frame strip.** A tap-then-screenshot misses a spinner or checkmark that lasts under a second. Start a detached loop first (`nohup bash -c 'for i in $(seq 1 14); do xcrun simctl io "$udid" screenshot f$i.png; sleep 0.15; done' >/dev/null 2>&1 & disown`; a plain `( … ) &` inside a background Bash call dies with it), then tap, then tile the frames into one contact sheet and read that: `ffmpeg -loglevel error -y -pattern_type glob -i 'f*.png' -vf 'scale=300:-1,tile=8x3' -frames:v 1 sheet.png`. The system `python3` has no PIL, and this ffmpeg has no `drawtext`, so the tiles carry no labels.
- **Fades: measure, don't eyeball.** For "no dip or flash during a transition", record with `recordVideo` and print the per-frame brightness of a crop: `ffmpeg -i v.mp4 -vf "fps=20,crop=iw*0.3:ih*0.5:iw*0.35:ih*0.2,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=y.txt" -f null -`. A dip only on the foreground images, while a background crop stays flat, means the fading view lacks `.compositingGroup()`: SwiftUI applies a transition's opacity to each image separately, so a fading background covers the identical art underneath.
- **Static screens and `rocketsim elements --agent`.** The default nav mode lists only interactive elements and returns 0 rows on a loading screen. Use plain `rocketsim elements --udid <udid>` to check a VoiceOver label there.
- **Unreachable states: temporary local patch.** The simulator has no scanner and cannot fail a write on demand. With a clean tree, force the state (a flag, a `throw` keyed on a magic name), build, drive it, then `git checkout -- <files>` and confirm `git status` is empty and nothing from the patch reached a commit. Say in the report that the state was forced.
  - Never run the test command while the patch is in the tree: it builds the same worktree. Project recipes for forcing states are in `.agents/project.md`.
- **The newest simulator runtime can ignore Dynamic Type.** `simctl ui content_size` reports the accessibility size, but the app stays at the default size even after a relaunch. First check that the size took effect on a screen that visibly changes at AX sizes (the project names one). If it didn't, check AX on the previous runtime and say which runtime was used.
- **A leftover Dynamic Type or orientation changes the next run.** `simctl ui <udid> content_size` and mobile-mcp `set_orientation` persist across tasks and builds; read `xcrun simctl ui <udid> content_size` and reset to `large` and portrait before capturing a default-size state. mobile-mcp `set_orientation` can send the app to the home screen: relaunch after it. The app then comes back already rotated, with no rotation animation, so it can't reproduce a bug that happens during the rotation. Rotate a physical device for those.
- **rocketsim cannot drive a race.** `interact tap` returns only after the UI settles (1–2 s), so back-to-back taps never land inside a sub-second window (a save, a debounce); `rocketsim do` steps wait the same way. Cover such a race with a lock or logic test and report it "not reproduced". The iPad navigation sidebar overlays the content and never narrows the container, so a narrow-window path needs iPad Split View or Stage Manager; say "not validated" otherwise.
- **Cards under the tab bar tap the tab.** A ref tap on a tall card hits its centre, which can sit under the tab bar and switches tab instead. Tap a coordinate above the bar.
- **Proving image-cache reuse offline.** `rocketsim network set airplane --bundle-id <bundle id>` cuts the app's network; `rocketsim network off` restores it (always run it afterwards). It fails with `network_extension_not_ready` until the user approves RocketSim's Network Extension once (RocketSim's Networking window, then System Settings → General → Login Items & Extensions → Network Extensions). Load one screen online, go offline, open another: covers already loaded must render and unseen ones stay blank; rotate and re-check. While throttled, `rocketsim elements` can come back empty, so tap by point coordinates (screenshot pixels × points/pixels).
- **Other iOS versions.** A newest-only simulator hides iOS 26 failures. Create an iOS 26 simulator (`xcrun simctl list runtimes`, then `simctl create`) and run the screen and its tests there.
- **Device console.** `xcrun devicectl device process launch --device <id> --terminate-existing --console <bundle id>` with `DEVICECTL_CHILD_OS_ACTIVITY_DT_MODE=YES` prints SwiftData and os_log errors. macOS has no `timeout`: run it in the background and stop it with a `sleep` loop and `kill`.
- **A freeze or "crash" on a physical device.** Pull its logs with `xcrun devicectl device copy from --device <id> --domain-type systemCrashLogs --source / --destination <dir>`. `0x8BADF00D` (scene-update watchdog) means a main-thread hang: the stack shows whatever was running when iOS killed it, not the cause, so don't fix the hot frame (a per-row `id` getter was blamed once while the cause was a layout loop). Count state writes instead: add a temporary `NSLog`, build it from a scratch `git worktree add --detach` copy so it never reaches the task branch or the test run, and read it with `--console`. Thousands of writes per gesture is a loop.
- **Time Profiler on a device.** `xcrun xctrace record --template "Time Profiler" --device <id> --time-limit 75s --output <file> --launch -- <app path>`: every flag goes before `--launch --`, which hands the rest to the app. Take the app path from the `==> App:` line of the run log, never a `DerivedData/<App>-*` glob (it picked a stale build from another worktree). Run `swiftui-expert-skill`'s `analyze_trace.py` with plain `python3`, not `-I`, or it can't import its sibling `instruments_parser`.
- **A foldable-device simulator is driven with `rocketsim`, not mobile-mcp.** Drive it with `rocketsim --udid <udid>`: `elements`, `interact tap`, `screenshot`, and `rocketsim duo pose closed|book|open` for the poses, all in the background. The project's fold tools are in `.agents/project.md`.
- **Rotate and fold headlessly with `duo-rotate.sh <udid|name> <portrait|landscapeLeft|landscapeRight> [closed|book|open] [shot.png]`.** Use it whenever a check needs a landscape or a fold pose on a booted simulator. Works on iPhone, iPad and the iPhone Duo; exits non-zero when the canvas never reaches the expected shape. Rules learned on Xcode 27 / RocketSim 17.0.0:
  - It needs the RocketSim CLI (`rocketsim`) on PATH. Without it the script exits 1 with `duo-rotate: rocketsim CLI not on PATH` after checking its arguments and before touching any simulator; install RocketSim and its CLI first.
  - It wraps `rocketsim duo pose` (verified through `rocketsim duo hinge`) and `rocketsim interact rotate`, then polls `rocketsim elements` `canvasSize`. A landscape request first rotates to the opposite landscape and fails if the requested one leaves the screen identical, so it takes twice as long and needs no cached state. A `[shot.png]` that cannot be written or comes out empty is an error.
  - `rocketsim interact rotate` reports `wait_timeout` on a Duo that is not closed even though it rotated: its predicate disagrees with the real orientation. Trust the screenshot size, never that exit code.
  - A Duo that is closed behaves like a phone (portrait 1398x2034). Book and open lay the panels side by side, so portrait is the wide 2853x2007 canvas and both landscapes are tall 2007x2853. Book and open can render identically in an app that does not react to the hinge.
  - The foreground app must allow the orientation: the Duo cover home screen is portrait-only, so launch an app first (`xcrun simctl launch`).
  - `simctl` has no rotate or fold command and there is no `Simulator.app` on Xcode 27, so do not script a window for it.
  - A Duo needs a runtime that ships the iPhone Duo device type (`simctl create` with `com.apple.CoreSimulator.SimDeviceType.iPhone-Duo` fails on a runtime without it); list them with `xcrun simctl list runtimes`.
  - Everything else on a foldable simulator is the normal `rocketsim --udid <udid>` loop: `elements`, `interact tap`, `screenshot`.
- **Toasts and other short-lived UI.** A screenshot after a `wait` usually misses a toast that lasts a few seconds. Start `xcrun simctl io <udid> recordVideo --codec h264 --force <file>.mp4` in the background, tap, wait, stop it with `kill -INT`, then pull frames with `ffmpeg` (a `fps=4,tile=7x2` contact sheet, or one frame with `-ss`).

## 4 · Screen routes

The routes to each screen, and the quick run that records a result fastest, are in `.agents/project.md` (Device validation). When a route turns out to be wrong or a new screen comes up often, update that table.

## 5 · Evidence and report

- Save the screenshots that prove each claim. For a multi-round fix, keep one set per round.
- Start the report with `Tool / Target`, for example `rocketsim / <simulator> (<udid>)` or `mobile-mcp / <device name>`. Name the fallback when one was used.
- Report three lists: **checked** (screen, orientation, device), **not checked** (and why: landscape skipped, needs the phone, no simulator), and **failures** with the screenshot.
- Never write "verified on device" for something that was only unit-tested, or for a simulator-only check of a feel or hardware behavior.

