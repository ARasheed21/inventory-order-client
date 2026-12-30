#!/usr/bin/env bash
# Watches the remote settings on an emulator while somebody publishes two changes
# in Firebase: the first within 10 minutes after the start, while the app is
# open, and the second within the 4 minutes after that, while it is closed.
#   app/tool/settings_check.sh <apk> [device-id]
set -euo pipefail
app=com.inventorymgmt.inventory_app
apk="$1"
device="${2:-emulator-5554}"
adb() { command adb -s "$device" "$@"; }

last() { adb logcat -d -s flutter | grep -o "settings: payments.*" | tail -n 1 || true; }

# Waits until the app shows something else than $1, for up to $2 seconds.
wait_for_other_than() {
  for ((i = 0; i < $2; i += 2)); do
    now=$(last)
    if [ -n "$now" ] && [ "$now" != "$1" ]; then
      echo "$(date -u +%T) $now"
      return
    fi
    sleep 2
  done
  adb logcat -d -s flutter | tail -n 40
  echo "error: no change within $2 seconds" >&2
  exit 1
}

start() {
  adb logcat -c
  adb shell am start -W -n "$app/.MainActivity"
}

adb install -r "$apk"
start
wait_for_other_than "" 90
sleep 20 # The first load of this phone.
before=$(last)
echo "$(date -u +%T) OPEN, publish the first change. Now: $before"
wait_for_other_than "$before" 600
open=$now

adb shell am force-stop "$app"
echo "$(date -u +%T) CLOSED, publish the second change"
sleep 240
start
wait_for_other_than "" 90
[ "$now" != "$open" ] || wait_for_other_than "$open" 90
echo "Both changes arrived."
