extends RefCounted
## Key rebinding (day 67). Each rebindable action's *primary* keyboard key (the first one,
## W/S/A/D, E, J, P by default) can be changed; the secondary keys (arrows, Space, Tab…) and
## gamepad buttons stay. Choosing a key another action already uses as its primary swaps the
## two, so no action is ever left without a key. Saved by the settings menu as {action: keycode}.

const REBINDABLE := ["move_up", "move_down", "move_left", "move_right", "interact", "journal", "pause"]
const LABELS := {"move_up": "Walk up", "move_down": "Walk down", "move_left": "Walk left", "move_right": "Walk right",
	"interact": "Interact", "journal": "Journal", "pause": "Pause"}
const DEFAULTS := {"move_up": KEY_W, "move_down": KEY_S, "move_left": KEY_A, "move_right": KEY_D,
	"interact": KEY_E, "journal": KEY_J, "pause": KEY_P}
## Keys that can't be taken: menus and saving depend on them.
const RESERVED := [KEY_ESCAPE, KEY_F5, KEY_F9]


static func _primary_event(action: String) -> InputEventKey:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			return ev
	return null


static func primary(action: String) -> int:
	var ev := _primary_event(action)
	return int(ev.physical_keycode) if ev != null else KEY_NONE


static func label(action: String) -> String:
	return OS.get_keycode_string(primary(action))


## Rebinds; returns "" or the reason it was refused.
static func rebind(action: String, keycode: int) -> String:
	if not REBINDABLE.has(action):
		return "That action can't be rebound"
	if RESERVED.has(keycode):
		return "%s is reserved" % OS.get_keycode_string(keycode)
	var old := primary(action)
	if old == keycode:
		return ""
	for other in REBINDABLE:
		if other != action and primary(other) == keycode:
			_set_primary(other, old)   # swap, so nothing is left unbound
	_set_primary(action, keycode)
	return ""


static func _set_primary(action: String, keycode: int) -> void:
	var ev := _primary_event(action)
	var events := InputMap.action_get_events(action)
	InputMap.action_erase_events(action)
	var fresh := InputEventKey.new()
	var code: Variant = keycode
	fresh.physical_keycode = code
	InputMap.action_add_event(action, fresh)
	for e in events:
		if e != ev:
			InputMap.action_add_event(action, e)


static func to_dict() -> Dictionary:
	var d := {}
	for a in REBINDABLE:
		if primary(a) != int(DEFAULTS[a]):
			d[a] = primary(a)
	return d


static func from_dict(d: Dictionary) -> void:
	for a in d:
		if REBINDABLE.has(a):
			rebind(a, int(d[a]))


static func reset() -> void:
	for a in REBINDABLE:
		rebind(a, int(DEFAULTS[a]))


## The HUD's help line, built from the current keys (day 68). Android MVP: for a pad or a
## touchscreen it names those controls instead.
static func help_text(mode: String = "keys") -> String:
	if mode == "pad":
		return "%s  do      %s  journal      X  how you are      LB RB  speed      %s  pause      Start  menu" % [pad_label("interact"), pad_label("journal"), pad_label("pause")]
	if mode == "touch":
		return "A  do      Y  journal      B  menu"
	return "%s%s%s%s move · %s interact · %s journal · 1-5 speed · %s pause · H stats · M mute · Esc settings · F5/F9 save/load" % [
		label("move_up"), label("move_left"), label("move_down"), label("move_right"),
		label("interact"), label("journal"), label("pause")]


# --- Gamepad (day 71) -------------------------------------------------------------------
## Rebindable pad actions. B (back), Start (settings) and the d-pad (moving, menus) are reserved.
const PAD_REBINDABLE := ["interact", "journal", "speed_1", "speed_3", "pause"]
const PAD_LABELS := {"interact": "Interact", "journal": "Journal", "speed_1": "Slow the clock", "speed_3": "Speed it up", "pause": "Stop the clock"}
const PAD_DEFAULTS := {"interact": JOY_BUTTON_A, "journal": JOY_BUTTON_Y, "speed_1": JOY_BUTTON_LEFT_SHOULDER, "speed_3": JOY_BUTTON_RIGHT_SHOULDER, "pause": JOY_BUTTON_BACK}
const PAD_RESERVED := [JOY_BUTTON_B, JOY_BUTTON_START, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
const PAD_NAMES := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_START: "Start"}


static func _pad_event(action: String) -> InputEventJoypadButton:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadButton:
			return ev
	return null


static func pad_button(action: String) -> int:
	var ev := _pad_event(action)
	return int(ev.button_index) if ev != null else -1


static func pad_label(action: String) -> String:
	var b := pad_button(action)
	return PAD_NAMES.get(b, "—" if b < 0 else "Button %d" % b)


static func rebind_pad(action: String, button: int) -> String:
	if not PAD_REBINDABLE.has(action):
		return "That action can't be rebound"
	if PAD_RESERVED.has(button):
		return "%s is reserved" % PAD_NAMES.get(button, "That button")
	var old := pad_button(action)
	if old == button:
		return ""
	for other in PAD_REBINDABLE:
		if other != action and pad_button(other) == button:
			_set_pad(other, old)
	_set_pad(action, button)
	return ""


static func _set_pad(action: String, button: int) -> void:
	var ev := _pad_event(action)
	if ev != null:
		InputMap.action_erase_event(action, ev)
	if button < 0:
		return
	var fresh := InputEventJoypadButton.new()
	var idx: Variant = button
	fresh.button_index = idx
	InputMap.action_add_event(action, fresh)


static func pad_to_dict() -> Dictionary:
	var d := {}
	for a in PAD_REBINDABLE:
		if pad_button(a) != int(PAD_DEFAULTS[a]):
			d[a] = pad_button(a)
	return d


static func pad_from_dict(d: Dictionary) -> void:
	for a in d:
		if PAD_REBINDABLE.has(a):
			rebind_pad(a, int(d[a]))


static func reset_pad() -> void:
	for a in PAD_REBINDABLE:
		rebind_pad(a, int(PAD_DEFAULTS[a]))
