#!/bin/bash
# Asks the open Godot editor (with the Test trigger plugin enabled) to run a scene, then waits
# for its result file. Usage: tools/run_tests_background.sh [tests|smoke]
cd "$(dirname "$0")/.."
case "${1:-tests}" in
  smoke) scene="res://tests/visual_smoke.tscn"; out="screenshots/smoke_log.txt"; done_re="DONE" ;;
  *)     scene="res://tests/test_runner.tscn";  out="test_output.txt";         done_re="passed" ;;
esac
start=$(date +%s)
printf '%s\n' "$scene" > .run_scene
for i in $(seq 1 170); do
  sleep 1
  if [ -f "$out" ] && [ "$(stat -c %Y "$out")" -ge "$start" ] && grep -q "$done_re" "$out"; then cat "$out"; exit 0; fi
done
echo "No result after 170 s (is the editor open with the Test trigger plugin enabled?)"
[ -f .run_scene ] && echo "The request file is still waiting: the plugin hasn't picked it up."
exit 1
