extends Node
## Android MVP test harness: replays controller presses on a real device or emulator, where a
## gamepad can't be faked from outside. Only in debug builds, and only when the file
## user://pad_test.txt exists (tools/android_smoke.sh puts it there with `adb run-as`); the file is
## deleted once read, so an ordinary launch never sees it. Each line is "<button> <seconds>",
## for example "A 4" or "DOWN 1". Every press goes through Input.parse_input_event exactly as a
## real pad's would, and the log says what had focus and whether a life was running.
## Day 248: "DO exhibition 14" and "DO poster 6" get a test to 1971 without playing there.
## Day 250: "DO table 2" sits down at the café table and holds left, as somebody did for a week in vain.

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
		elif parts.size() == 3 and parts[0] == "DO":
			steps.append(["DO " + parts[1], float(parts[2])])
	f.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	print("BP: pad replay with %d presses" % steps.size())
	_run.call_deferred()


func _run() -> void:
	await get_tree().create_timer(3.0).timeout
	for s in steps:
		if String(s[0]).begins_with("DO "):
			await _do(String(s[0]).trim_prefix("DO "), float(s[1]))
			continue
		press(String(s[0]))
		var fo := get_viewport().gui_get_focus_owner()
		print("BP: pad %s focus=%s running=%s ui_lock=%d" % [s[0], (fo.get("text") if fo != null and "text" in fo else str(fo)), Game.running, Game.ui_lock])
		await get_tree().create_timer(float(s[1])).timeout
	print("BP: pad replay done running=%s day=%d scene=%s" % [Game.running, Game.day, Game.scene_id])


## The exhibition of the life that's running, with a few things in it to hang; and its poster.
func _do(what: String, seconds: float) -> void:
	var show = get_parent().exhibition
	match what:
		"exhibition":
			for k in 7:
				load("res://scripts/systems/economy.gd").create_work("painting", "painting", 40.0, 10.0 + k * 3, {"risk": ["own", "all", "safe"][k % 3], "at": ["quay", "park", "cafe"][k % 3], "tags": [], "subject": "view", "minute": 500 + k * 90, "title": "Number %d" % (k + 1)})
			Events.exhibition_opened.emit()
			for i in int(seconds):
				await get_tree().create_timer(1.0).timeout
				print("BP: exhibition open=%s me=%d of %d" % [show.is_open, int(show.me), int(show._length())])
		"table":
			var main = get_parent()
			main.player.sit(main.world.table_layer.your_position())
			await get_tree().create_timer(1.0).timeout
			var from: Vector2 = main.player.position
			_button("LEFT", true)
			await get_tree().create_timer(1.2).timeout
			_button("LEFT", false)
			print("BP: table sat=%s walked=%d" % [str(from.round()), int(main.player.position.distance_to(from))])
			await get_tree().create_timer(seconds).timeout
		"poster":
			print("BP: poster %s" % await load("res://scripts/ui/exhibition_poster.gd").save(show, show.data))
			await get_tree().create_timer(seconds).timeout


static func press(name: String) -> void:
	for down in [true, false]:
		_button(name, down)


static func _button(name: String, down: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = BUTTONS[name]
	ev.pressed = down
	ev.pressure = 1.0 if down else 0.0
	Input.parse_input_event(ev)
