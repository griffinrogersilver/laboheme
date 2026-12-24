#!/bin/bash
# Installs the APK on the running emulator and plays it four ways, checking each:
#   1. A controller run from the title into a new life. The emulator has no gamepad, so the app
#      replays real pad events through Godot's input (scripts/systems/pad_replay.gd).
#   2. The Home button mid-life: the game must write its resume file, and nothing else.
#   3. A fresh start after being killed: A on "Continue your life" must bring the life back.
#   4. A touch run: tap Continue, hold the on-screen d-pad, and the player must have moved.
# It also checks that the picture fills the whole screen, and the log for script errors.
# Usage: tools/android_smoke.sh <apk> <out dir>
set -u
APK="$1"; OUT="$2"; PKG="com.griffinrogersilver.bohemianparis"
mkdir -p "$OUT"; FAILS=0
fail() { echo "FAIL: $1" | tee -a "$OUT/result.txt"; FAILS=$((FAILS + 1)); }
ok() { echo "ok: $1" | tee -a "$OUT/result.txt"; }
shot() { adb exec-out screencap -p > "$OUT/$1.png"; }
launch() { adb logcat -c; adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; }
log() { adb logcat -d > "$OUT/$1_full.txt"; grep "BP:" "$OUT/$1_full.txt" | cut -c1-240 > "$OUT/$1.txt"; }
stop() { adb shell am force-stop "$PKG"; sleep 2; }
pads() {   # the presses for the next launch, one "BUTTON seconds" a line
  printf "$1" > /tmp/pad_test.txt
  adb push /tmp/pad_test.txt /data/local/tmp/pad_test.txt > /dev/null
  adb shell chmod 644 /data/local/tmp/pad_test.txt
  adb shell "run-as $PKG sh -c 'mkdir -p files; cp /data/local/tmp/pad_test.txt files/pad_test.txt'"
}
wait_for() {   # wait_for <text> <seconds>: until the log says so
  for _ in $(seq 1 "$2"); do adb logcat -d | grep -q "BP:.*$1" && return 0; sleep 1; done; return 1
}

adb install -r "$APK" | tee "$OUT/install.txt"
adb shell settings put secure immersive_mode_confirmations confirmed

echo "== 1. controller"
launch; sleep 8; stop
pads 'A 5\nA 6\nA 3\nA 3\nA 3\nA 3\nRIGHT 0.4\nRIGHT 0.4\nRIGHT 0.4\nRIGHT 2\nY 4\nB 3\nSTART 3\nB 3\n'
launch; wait_for "pad replay done" 200; sleep 6; shot 1_controller; log pad_run
grep -q "pad replay done running=true" "$OUT/pad_run.txt" && ok "a controller starts a life" || fail "the controller run didn't reach a running life"

echo "== 2. Home button"
adb shell input keyevent KEYCODE_HOME; sleep 6; log paused
grep -q "resume saved=true" "$OUT/paused.txt" && ok "going to the background keeps your place" || fail "nothing was saved when the app was paused"
adb shell "run-as $PKG ls files" | tr -d '\r' > "$OUT/files.txt"
grep -q "save_1_resume.json$" "$OUT/files.txt" || fail "no resume file"
grep -q "^save.json$" "$OUT/files.txt" && fail "the pause wrote over the player's own save slot"
stop

echo "== 3. back after being killed"
pads 'A 12\n'
launch; wait_for "pad replay done" 120; sleep 6; shot 3_resumed; log resumed
grep -q "pad replay done running=true" "$OUT/resumed.txt" && ok "Continue brings the life back" || fail "Continue didn't bring the life back"
adb shell input keyevent KEYCODE_HOME; sleep 4; stop

echo "== 4. touch"
# The view is 360 units high, so on this 1080-line screen one unit is 3 pixels.
W=$(python3 -c "import struct,sys; print(struct.unpack('>II', open(sys.argv[1],'rb').read()[16:24])[0])" "$OUT/3_resumed.png")
C=$((W / 2))
launch; wait_for "running=false" 90; sleep 12; shot 4a_title
adb shell input tap "$C" 381; wait_for "running=true" 60; sleep 8; shot 4b_touch_life
# hold ">" on the d-pad: its middle is at (70 + 29.75, 294) in view units
adb shell input swipe 299 882 299 882 4000; sleep 6; shot 4c_walked; log touch
grep -q "running=true" "$OUT/touch.txt" && ok "a tap on Continue starts the life" || fail "tapping Continue did nothing"
N=$(grep "running=true" "$OUT/touch.txt" | grep -o "player=(.*)" | sort -u | wc -l)
[ "$N" -ge 2 ] && ok "the on-screen d-pad walks the player" || fail "the on-screen d-pad didn't move the player"

echo "== the picture"
python3 tools/android_picture.py "$OUT/4b_touch_life.png" "$OUT/touch.txt" && ok "the picture fills the screen" || fail "the picture doesn't fill the screen"
grep "running=true" "$OUT/touch.txt" | tail -4
[ -n "$(adb shell pidof "$PKG" | tr -d '\r')" ] && ok "still running at the end" || fail "the game is not running any more"
if cat "$OUT"/*_full.txt | grep -q "SCRIPT ERROR"; then fail "script errors"; cat "$OUT"/*_full.txt | grep -A3 "SCRIPT ERROR" | head -40; fi
echo "Android smoke: $FAILS failed" | tee -a "$OUT/result.txt"
[ "$FAILS" -eq 0 ]
