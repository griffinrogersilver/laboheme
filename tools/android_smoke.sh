#!/bin/bash
# Installs the APK on the running emulator, launches it, presses controller buttons through the
# start screen and into the game, takes screenshots and checks the log for script errors.
# Usage: tools/android_smoke.sh <apk> <out dir>
set -u
APK="$1"; OUT="$2"; PKG="com.griffinrogersilver.bohemianparis"
mkdir -p "$OUT"
adb install -r "$APK" | tee "$OUT/install.txt"
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
sleep 45; shot 01_start
pad() { adb shell input gamepad keyevent "$1"; sleep "${2:-3}"; }
pad KEYCODE_BUTTON_A 6; shot 02_after_a
pad KEYCODE_BUTTON_A 6; shot 03_after_a2
pad KEYCODE_BUTTON_A 8; shot 04_after_a3
for i in 1 2 3 4 5 6; do adb shell input gamepad keyevent KEYCODE_DPAD_RIGHT; sleep 0.4; done
sleep 2; shot 05_walked
pad KEYCODE_BUTTON_Y 4; shot 06_journal
pad KEYCODE_BUTTON_B 3; shot 07_closed
adb logcat -d > "$OUT/logcat_full.txt"
grep -iE "godot|SCRIPT ERROR|FATAL|AndroidRuntime" "$OUT/logcat_full.txt" | tail -300 > "$OUT/logcat_godot.txt"
pid=$(adb shell pidof "$PKG" | tr -d '\r')
echo "pid after run: ${pid:-none}" | tee "$OUT/alive.txt"
if grep -q "SCRIPT ERROR" "$OUT/logcat_full.txt"; then echo "script errors on Android"; grep -A3 "SCRIPT ERROR" "$OUT/logcat_full.txt" | head -40; exit 1; fi
if [ -z "${pid}" ]; then echo "the game is not running any more"; exit 1; fi
echo "Android smoke passed"
