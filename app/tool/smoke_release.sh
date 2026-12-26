#!/usr/bin/env bash
# Starts a release on an emulator and waits for its login page. Finds what only
# breaks in release builds, such as code that was removed as unused.
#   app/tool/smoke_release.sh [device-id]
set -euo pipefail
cd "$(dirname "$0")/.."
app=com.inventorymgmt.inventory_app
name="Inventory Manager"
adb() { command adb -s "$device" "$@"; }
device="${1:-emulator-5554}"

adb install -r build/app/outputs/flutter-apk/app-release.apk
adb logcat -c
adb shell am start -W -n "$app/.MainActivity"

found=no
for i in $(seq 20); do
  sleep 3
  # Only the window in front. A new file each time, so that an old one does not
  # count when this fails.
  dump=$(adb shell uiautomator dump "/sdcard/ui-$i.xml" 2>&1) || true
  screen=$(adb shell cat "/sdcard/ui-$i.xml" 2>&1) || true
  # A slow emulator says that its own home screen does not respond, on top of
  # the app. Tap "Wait" there, but never when it is about the app.
  if [[ "$screen" == *aerr_wait* ]]; then
    [[ "$screen" != *"$name"* ]] || break
    if [[ "$screen" =~ aerr_wait\"[^\>]*bounds=\"\[([0-9]+),([0-9]+)\]\[([0-9]+),([0-9]+)\] ]]; then
      echo "Another program does not respond; tapping Wait."
      adb shell input tap \
        $(((BASH_REMATCH[1] + BASH_REMATCH[3]) / 2)) \
        $(((BASH_REMATCH[2] + BASH_REMATCH[4]) / 2))
    fi
  elif [[ "$screen" == *"$app"* && "$screen" == *"Sign in"* ]]; then
    found=yes
    break
  fi
done
mkdir -p build
adb exec-out screencap -p >build/release-start.png
log=$(adb logcat -d)
grep -E " (flutter|E AndroidRuntime) *:|ANR in" <<<"$log" || true

if grep -qE "FATAL EXCEPTION|Unhandled Exception|\[error\]|ANR in $app" <<<"$log"; then
  echo "error: the release reported an error at the start" >&2
  exit 1
fi
if [ "$found" != yes ]; then
  echo "uiautomator: $dump"
  echo "On screen: $screen"
  echo "error: the login page did not appear" >&2
  exit 1
fi
echo "The release starts and shows the login page."
