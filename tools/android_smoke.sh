#!/bin/bash
# Installs the APK on the running emulator, launches it, goes through the start screen and into
# the game with keys (the emulator has no gamepad device, so a pad's buttons can't be faked
# there; the same input actions are bound to both), taps the on-screen buttons, takes
# screenshots and checks the log for script errors.
# Usage: tools/android_smoke.sh <apk> <out dir>
set -u
APK="$1"; OUT="$2"; PKG="com.griffinrogersilver.bohemianparis"
mkdir -p "$OUT"
adb install -r "$APK" | tee "$OUT/install.txt"
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
sleep 90; shot 01_start
key() { adb shell input keyevent "$1"; sleep "${2:-3}"; }
# The game fills x 188-1960, y 83-1080 on a Pixel 4 in landscape (a 640x360 view scaled by about
# 2.77), so a view point (vx, vy) is at 188+vx*2.77, 83+vy*2.77.
tap() { adb shell input tap "$(python3 -c "print(int(188+$1*2.77))")" "$(python3 -c "print(int(83+$2*2.77))")"; sleep "${3:-2}"; }
tap 319 141 6; shot 01b_tapped_begin
key KEYCODE_ENTER 6; shot 02_enter
key KEYCODE_ENTER 6; shot 03_enter2
key KEYCODE_ENTER 6; shot 04_enter3
key KEYCODE_ENTER 8; shot 05_enter4
for i in 1 2 3 4 5 6 7 8; do adb shell input keyevent KEYCODE_DPAD_RIGHT; sleep 0.3; done
sleep 2; shot 06_walked
key KEYCODE_J 4; shot 07_journal
key KEYCODE_ESCAPE 3; shot 08_closed
tap 40 290 0.3; tap 40 290 0.3; tap 40 290 2; shot 09_touch_left
adb logcat -d > "$OUT/logcat_full.txt"
grep -iE "godot|SCRIPT ERROR|FATAL|AndroidRuntime" "$OUT/logcat_full.txt" | tail -300 > "$OUT/logcat_godot.txt"
grep "BP:" "$OUT/logcat_full.txt" > "$OUT/heartbeat.txt"; cat "$OUT/heartbeat.txt"
pid=$(adb shell pidof "$PKG" | tr -d '\r')
echo "pid after run: ${pid:-none}" | tee "$OUT/alive.txt"
if grep -q "SCRIPT ERROR" "$OUT/logcat_full.txt"; then echo "script errors on Android"; grep -A3 "SCRIPT ERROR" "$OUT/logcat_full.txt" | head -40; exit 1; fi
if [ -z "${pid}" ]; then echo "the game is not running any more"; exit 1; fi
echo "Android smoke passed"
