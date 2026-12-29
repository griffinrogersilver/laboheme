#!/bin/bash
# Installs the APK on the running emulator and plays it, checking each of these:
#   0. The update (day 249): a life is begun in the last version that was handed out (the branch
#      apk-released), this one is installed over it, and the life has to be there. Nobody can give
#      a phone's owner a lost life back.
#   1. A controller run from the title into a new life. The emulator has no gamepad, so the app
#      replays real pad events through Godot's input (scripts/systems/pad_replay.gd).
#   2. The Home button mid-life: the game must write its resume file, and nothing else.
#   3. A fresh start after being killed: A on "Continue your life" must bring the life back.
#   4. A touch run: tap Continue, hold the on-screen d-pad, and the player must have moved.
#   5. The exhibition of 1971 (day 248): the on-screen d-pad walks along the wall, and the poster
#      is saved as a picture.
# It also checks that the picture fills the whole screen, and the log for script errors.
# Usage: tools/android_smoke.sh <apk> <out dir> [<dir with the last version: BohemianParis.apk, start.txt>]
set -u
APK="$1"; OUT="$2"; OLD="${3:-}"; PKG="com.griffinrogersilver.bohemianparis"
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

adb shell settings put secure immersive_mode_confirmations confirmed

if [ -n "$OLD" ] && [ -s "$OLD/BohemianParis.apk" ]; then
  echo "== 0. the update"
  kept() { adb exec-out run-as "$PKG" cat files/save_1_resume.json > "$OUT/$1.json"; }
  adb install -r "$OLD/BohemianParis.apk" | tee "$OUT/install_old.txt"
  launch; sleep 8; stop
  pads "$(tr '\n' '|' < "$OLD/start.txt" | sed 's/|/\\n/g')"      # the presses that begin a life in that version
  launch; wait_for "pad replay done" 200; sleep 6; shot 0a_before; log before
  adb shell input keyevent KEYCODE_HOME; sleep 6; kept before; stop
  adb install -r "$APK" | tee "$OUT/install_over.txt"
  grep -q Success "$OUT/install_over.txt" && ok "it installs over the last version" || fail "it doesn't install over the last version"
  pads 'A 12\n'
  launch; wait_for "pad replay done" 120; sleep 6; shot 0b_after; log after
  adb shell input keyevent KEYCODE_HOME; sleep 6; kept after; stop
  python3 tools/android_kept.py "$OUT/before.json" "$OUT/after.json" && ok "a life begun in the last version goes on in this one" || fail "the update lost a life"
  adb uninstall "$PKG" > /dev/null      # and the rest begins from nothing
fi

adb install -r "$APK" | tee "$OUT/install.txt"

echo "== 1. controller"
launch; sleep 8; stop
# Day 248: "Begin", the flea market (three francs, a sleeve, somewhere dry, three things out of the
# back of a frame, the clock), a first life, a few steps, the journal and the menu. Day 250: the
# opening pages come first (who you are, your gift, how hard, how you live), and at the end somebody
# sits down at the café table and has to be able to walk away from it.
pads 'A 5\nA 3\nA 3\nA 2\nA 2\nA 2\nA 2\nA 3\nA 3\nA 3\nA 3\nA 4\nA 8\nA 3\nA 3\nA 3\nA 4\nRIGHT 0.4\nRIGHT 0.4\nRIGHT 0.4\nRIGHT 2\nY 4\nB 3\nSTART 3\nB 3\nDO table 2\n'
launch; wait_for "pad replay done" 200; sleep 6; shot 1_controller; log pad_run
grep -q "pad replay done running=true" "$OUT/pad_run.txt" && ok "a controller starts a life" || fail "the controller run didn't reach a running life"
N=$(grep -o "BP: table .*walked=[0-9]*" "$OUT/pad_run.txt" | tail -1 | grep -o "[0-9]*$")
[ "${N:-0}" -ge 16 ] && ok "you can get up from the table" || fail "sat down at the table and couldn't leave (${N:-nothing})"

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
launch; wait_for "title button" 90; sleep 12; shot 4a_title
# the title says where its first button is, in view units
Y=$(adb logcat -d | grep -o "BP: title button at ([0-9.]*, [0-9.]*)" | tail -1 | sed 's/.*, //; s/)//')
adb shell input tap "$C" "$(python3 -c "print(round(float('${Y:-127}') * 3))")"; wait_for "running=true" 60; sleep 8; shot 4b_touch_life
# hold ">" on the d-pad: its middle is at (70 + 29.75, 294) in view units
adb shell input swipe 299 882 299 882 4000; sleep 6; shot 4c_walked; log touch
grep -q "running=true" "$OUT/touch.txt" && ok "a tap on Continue starts the life" || fail "tapping Continue did nothing"
N=$(grep "running=true" "$OUT/touch.txt" | grep -o "player=(.*)" | sort -u | wc -l)
[ "$N" -ge 2 ] && ok "the on-screen d-pad walks the player" || fail "the on-screen d-pad didn't move the player"

[ -n "$(adb shell pidof "$PKG" | tr -d '\r')" ] && ok "still running after the touch run" || fail "the game is not running any more"

echo "== 5. 1971"
adb shell input keyevent KEYCODE_HOME; sleep 4; stop
pads 'A 12\nDO exhibition 26\nDO poster 5\n'
launch; wait_for "exhibition open=true" 120; sleep 2; shot 5a_exhibition
adb shell input tap "$C" 60; sleep 1                 # a finger on the screen brings the buttons back
adb shell input swipe 299 882 299 882 7000; sleep 1; shot 5b_along_the_wall
wait_for "pad replay done" 120; sleep 2; log show
grep -q "exhibition open=true" "$OUT/show.txt" && ok "the exhibition opens" || fail "the exhibition didn't open"
N=$(grep "exhibition open=true" "$OUT/show.txt" | grep -o "me=[0-9]*" | sort -u | wc -l)
[ "$N" -ge 3 ] && ok "the on-screen d-pad walks along the wall" || fail "the on-screen d-pad didn't move anybody in 1971"
grep "BP: poster" "$OUT/show.txt" | tail -1
adb shell "ls -l /sdcard/Download" | tr -d '\r' > "$OUT/downloads.txt"; cat "$OUT/downloads.txt"
if grep -q "A Portable Banquet.*png" "$OUT/downloads.txt"; then
  adb pull "/sdcard/Download/$(grep -o "A Portable Banquet.*png" "$OUT/downloads.txt" | head -1)" "$OUT/5c_poster.png" > /dev/null
  python3 -c "import sys; d = open(sys.argv[1], 'rb').read(); sys.exit(0 if d[:8] == b'\x89PNG\r\n\x1a\n' and len(d) > 20000 else 1)" "$OUT/5c_poster.png" && ok "the poster is in Downloads, and it's a picture" || fail "the poster in Downloads is broken"
else fail "the poster isn't where a player could find it"; fi

echo "== the picture"
python3 tools/android_picture.py "$OUT/4b_touch_life.png" "$OUT/touch.txt" && ok "the picture fills the screen" || fail "the picture doesn't fill the screen"
grep "running=true" "$OUT/touch.txt" | tail -4
if cat "$OUT"/*_full.txt | grep -q "SCRIPT ERROR"; then fail "script errors"; cat "$OUT"/*_full.txt | grep -A3 "SCRIPT ERROR" | head -40; fi
echo "Android smoke: $FAILS failed" | tee -a "$OUT/result.txt"
[ "$FAILS" -eq 0 ]
