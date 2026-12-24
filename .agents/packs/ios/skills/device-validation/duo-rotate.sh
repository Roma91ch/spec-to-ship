#!/usr/bin/env bash
# Rotate a simulator and, on an iPhone Duo, set the fold pose. Headless, verified, no GUI.
# usage: duo-rotate.sh <udid|simulator name> <portrait|landscapeLeft|landscapeRight> [closed|book|open] [screenshot.png]
set -uo pipefail

dev=${1:-}; orient=${2:-}; pose=${3:-}; shot=${4:-}
die() { echo "duo-rotate: $*" >&2; exit 1; }
[ -n "$dev" ] && [ -n "$orient" ] || die "usage: $0 <udid|name> <portrait|landscapeLeft|landscapeRight> [closed|book|open] [screenshot.png]"
case $orient in portrait | landscapeLeft | landscapeRight) ;; *) die "bad orientation '$orient'" ;; esac
case $pose in "" | closed | book | open) ;; *) die "bad pose '$pose'" ;; esac
command -v rocketsim >/dev/null || die "rocketsim CLI not on PATH"

row=$(xcrun simctl list -j devices | python3 -I -c '
import json, sys
dev = sys.argv[1]
for runtime in json.load(sys.stdin)["devices"].values():
    for d in runtime:
        if d["state"] == "Booted" and dev in (d["udid"], d["name"]):
            print(d["udid"], "duo" if "iPhone-Duo" in d["deviceTypeIdentifier"] else "other"); sys.exit()
sys.exit(1)' "$dev") || die "no booted simulator '$dev'"
udid=${row%% *}; kind=${row##* }

hinge_is() { [[ "$(rocketsim duo hinge --udid "$udid")" == *"\"hinge_state\":\"$1\""* ]]; }

if [ -n "$pose" ]; then
  [ "$kind" = duo ] || die "pose only applies to an iPhone Duo"
  rocketsim duo pose "$pose" --udid "$udid" >/dev/null || die "pose command failed"
  case $pose in closed) want=closed ;; book) want=partiallyOpen ;; open) want=openFlat ;; esac
  for _ in $(seq 40); do hinge_is "$want" && break; sleep 0.25; done
  hinge_is "$want" || die "hinge never reached $want"
fi

shot_hash() { rocketsim screenshot --udid "$udid" | md5 -q; }
shape() { rocketsim elements --udid "$udid" 2>/dev/null | python3 -I -c '
import json, sys
w, h = json.load(sys.stdin)["canvasSize"]; print("wide" if w > h else "tall")'; }

# A Duo that is not closed lays its panels side by side, so its "portrait" canvas is the wide one.
tall_is_portrait=1; [ "$kind" = duo ] && ! hinge_is closed && tall_is_portrait=0
expect_shape() { # $1 orientation
  if [ "$1" = portrait ]; then [ $tall_is_portrait = 1 ] && echo tall || echo wide
  else [ $tall_is_portrait = 1 ] && echo wide || echo tall; fi
}

# rocketsim's own wait_timeout is a false negative on the Duo (it rotates anyway), so only that failure on a Duo is tolerated and the canvas is checked instead. Any other failure aborts.
rotate_to() { # $1 orientation
  local out want got status
  out=$(rocketsim interact rotate --orientation "$1" --udid "$udid" 2>&1)
  status=$?
  if [ $status -ne 0 ] && { [ "$kind" != duo ] || [[ "$out" != *wait_timeout* ]]; }; then
    die "rocketsim interact rotate $1 failed (exit $status): $(echo "$out" | head -1 | cut -c1-160)"
  fi
  echo "$out" | head -1 | cut -c1-160
  got=$(sed -n 's/.*orientation=\([A-Za-z]*\).*/\1/p' <<<"$out" | head -1)
  [ -z "$got" ] || [ "$got" = "$1" ] || die "asked for $1 but the simulator reports $got"
  want=$(expect_shape "$1")
  for _ in $(seq 40); do
    [ "$(shape)" = "$want" ] && return 0
    sleep 0.5
  done
  die "canvas never became $want for $1 (foreground app must allow rotation; the Duo cover home screen is portrait-only)"
}

# Landscape direction is proven against a reference: rotate to the opposite landscape first, then the requested one must change the screen.
case $orient in
  landscapeLeft) opposite=landscapeRight ;;
  landscapeRight) opposite=landscapeLeft ;;
  *) opposite= ;;
esac
if [ -n "$opposite" ]; then
  rotate_to "$opposite"
  reference=$(shot_hash)
fi
rotate_to "$orient"
if [ -n "$opposite" ] && [ "$(shot_hash)" = "$reference" ]; then
  die "$orient left the screen identical to $opposite"
fi

if [ -n "$shot" ]; then
  rocketsim screenshot --udid "$udid" >"$shot.part" || { rm -f "$shot.part"; die "could not save screenshot to $shot"; }
  [ -s "$shot.part" ] || { rm -f "$shot.part"; die "screenshot $shot is empty"; }
  mv "$shot.part" "$shot" || die "could not write $shot"
fi
echo "ok $udid $orient ${pose:-} canvas=$(expect_shape "$orient")"
