#!/usr/bin/env bash
# Starts the telemetry check twice on an emulator: the reports of the first
# start leave with the second one.
#   app/tool/telemetry_check.sh <apk> [device-id]
set -euo pipefail
app=com.inventorymgmt.inventory_app
apk="$1"
device="${2:-emulator-5554}"
adb() { command adb -s "$device" "$@"; }

adb uninstall "$app" >/dev/null 2>&1 || true
adb install "$apk"
adb shell setprop log.tag.FirebaseCrashlytics DEBUG
adb logcat -c
for wait in 25 40; do
  adb shell am start -W -n "$app/.MainActivity"
  sleep "$wait"
  adb shell am force-stop "$app"
done
log=$(adb logcat -d)
grep -E "FirebaseCrashlytics|flutter *:" <<<"$log" | tail -n 80 || true
grep -q "an uncaught test error" <<<"$log" || { echo "error: the check did not run" >&2; exit 1; }
