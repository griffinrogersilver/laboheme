extends RefCounted
## Android MVP: which kind of input the player is using right now (keys, pad or touch), so
## prompts can say "A" on a controller, "E" on a keyboard and "tap A" on a touchscreen, and the
## on-screen touch controls can hide while a controller is in use. Updated from main.gd's _input.

static var mode := "keys"


## At start-up: a pad if one is plugged in, else touch on a phone, else keys.
static func start() -> void:
	if not Input.get_connected_joypads().is_empty():
		mode = "pad"
	elif DisplayServer.is_touchscreen_available():
		mode = "touch"


static func note(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.4):
		mode = "pad"
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		mode = "touch"
	elif event is InputEventKey:
		mode = "keys"


## The word for the interact button in the current mode.
static func interact_key() -> String:
	match mode:
		"pad":
			return "A"
		"touch":
			return "Tap A"
	return "E"


## Day 234: the words a level's cards use for "go on" and "back".
static func go_key() -> String:
	return {"pad": "A", "touch": "Tap"}.get(mode, "E or click")


static func back_key() -> String:
	return {"pad": "B", "touch": "Back"}.get(mode, "Esc")


## Whether the on-screen buttons should show: on a touchscreen with no controller in use.
static func show_touch() -> bool:
	return DisplayServer.is_touchscreen_available() and mode != "pad" and Input.get_connected_joypads().is_empty()
