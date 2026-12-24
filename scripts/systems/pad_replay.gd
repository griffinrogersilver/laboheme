extends Node
## Android MVP test harness: replays controller presses on a real device or emulator, where a
## gamepad can't be faked from outside. Only in debug builds, and only when the file
## user://pad_test.txt exists (tools/android_smoke.sh puts it there with `adb run-as`); the file is
## deleted once read, so an ordinary launch never sees it. Each line is "<button> <seconds>",
## for example "A 4" or "DOWN 1". Every press goes through Input.parse_input_event exactly as a
## real pad's would, and the log says what had focus and whether a life was running.

const PATH := "user://pad_test.txt"
const BUTTONS := {"A": JOY_BUTTON_A, "B": JOY_BUTTON_B, "X": JOY_BUTTON_X, "Y": JOY_BUTTON_Y,
	"UP": JOY_BUTTON_DPAD_UP, "DOWN": JOY_BUTTON_DPAD_DOWN, "LEFT": JOY_BUTTON_DPAD_LEFT,
	"RIGHT": JOY_BUTTON_DPAD_RIGHT, "START": JOY_BUTTON_START, "LB": JOY_BUTTON_LEFT_SHOULDER,
	"RB": JOY_BUTTON_RIGHT_SHOULDER}

var steps: Array = []


static func wanted() -> bool:
	return OS.is_debug_build() and FileAccess.file_exists(PATH)


func _ready() -> void:
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	for line in f.get_as_text().split("\n"):
		var parts := line.strip_edges().split(" ", false)
		if parts.size() >= 1 and BUTTONS.has(parts[0]):
			steps.append([parts[0], float(parts[1]) if parts.size() > 1 else 2.0])
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	print("BP: pad replay with %d presses" % steps.size())
	_run.call_deferred()


func _run() -> void:
	await get_tree().create_timer(3.0).timeout
	for s in steps:
		press(String(s[0]))
		var fo := get_viewport().gui_get_focus_owner()
		print("BP: pad %s focus=%s running=%s ui_lock=%d" % [s[0], (fo.get("text") if fo != null and "text" in fo else str(fo)), Game.running, Game.ui_lock])
		await get_tree().create_timer(float(s[1])).timeout
	print("BP: pad replay done running=%s day=%d scene=%s" % [Game.running, Game.day, Game.scene_id])


static func press(name: String) -> void:
	for down in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.device = 0
		ev.button_index = BUTTONS[name]
		ev.pressed = down
		ev.pressure = 1.0 if down else 0.0
		Input.parse_input_event(ev)
