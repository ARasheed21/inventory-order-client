#!/usr/bin/env bash
# Starts a release on an emulator and waits for its login page. Finds what only
# breaks in release builds, such as code that was removed as unused.
#   app/tool/smoke_release.sh [device-id]
set -euo pipefail
cd "$(dirname "$0")/.."
app=com.inventorymgmt.inventory_app
adb() { command adb -s "$device" "$@"; }
device="${1:-emulator-5554}"

adb install -r build/app/outputs/flutter-apk/app-release.apk
adb logcat -c
adb shell am start -W -n "$app/.MainActivity"

found=no
for _ in $(seq 15); do
  sleep 3
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  if adb shell cat /sdcard/ui.xml 2>/dev/null | grep -q "Sign in"; then
    found=yes
    break
  fi
done
adb exec-out screencap -p >build/release-start.png
log=$(adb logcat -d)
grep -E "flutter|AndroidRuntime" <<<"$log" || true

if grep -qE "FATAL EXCEPTION|Unhandled Exception|\[error\]" <<<"$log"; then
  echo "error: the release reported an error at the start" >&2
  exit 1
fi
[ "$found" = yes ] || { echo "error: the login page did not appear" >&2; exit 1; }
echo "The release starts and shows the login page."
