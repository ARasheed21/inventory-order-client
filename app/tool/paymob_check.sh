#!/usr/bin/env bash
set -u
mkdir -p out
adb install -r app/build/app/outputs/flutter-apk/app-$MODE.apk
adb logcat -c
adb shell am start -n com.inventorymgmt.inventory_app/.MainActivity
for i in 1 2 3 4 5; do sleep 4; adb exec-out screencap -p > out/$i.png; adb shell dumpsys activity activities | grep -m2 -E 'topResumedActivity|ResumedActivity' ; done
adb shell input keyevent 4; sleep 4; adb exec-out screencap -p > out/back.png
adb shell dumpsys activity activities | grep -m2 -E 'ResumedActivity'
adb shell input keyevent 4; sleep 3; adb exec-out screencap -p > out/back2.png
adb logcat -d > out/log.txt
grep -E 'PAYMOB-CHECK|AndroidRuntime|FATAL|ClassNotFound|NoSuchMethod|START u0|[Pp]aymob|Koin|okhttp|System.err' out/log.txt | cut -c1-400 | head -150
true
