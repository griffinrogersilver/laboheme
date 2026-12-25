extends Node
## Day 240: runs only the newer suites (tests/suites/*.gd), in seconds instead of minutes, while
## one of them is being worked on. The full run (test_runner.tscn) includes them too.
##   echo res://tests/quick_runner.tscn > .run_scene      results in quick_output.txt
## A file named .test_only with suite names, one a line, narrows it further.

const DIR := "res://tests/suites"

var passed := 0
var failed := 0
var failures: Array = []


static func suites() -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".gd"):
			out.append(f.get_basename())
	out.sort()
	return out


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL: " + label)
		print("FAIL: " + label)


func _ready() -> void:
	load("res://scripts/systems/save_load.gd").unlock_path = "user://unlocks_test.json"
	var want: Array = suites()
	if FileAccess.file_exists("res://.test_only"):
		want = Array(FileAccess.get_file_as_string("res://.test_only").strip_edges().split("\n"))
	var notes: Array = []
	for s in want:
		var script: GDScript = load("%s/%s.gd" % [DIR, String(s).strip_edges()])
		if script == null:
			check(false, "suite %s loads" % s)
			continue
		var from := Time.get_ticks_msec()
		var before := passed
		await script.new().run(self)
		notes.append("%s: %d checks, %d ms" % [s, passed - before, Time.get_ticks_msec() - from])
	var f := FileAccess.open("res://quick_output.txt", FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(PackedStringArray(notes + failures)) + "\n=== %d passed, %d failed ===\n" % [passed, failed])
		f.close()
	print("=== %d passed, %d failed ===" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
