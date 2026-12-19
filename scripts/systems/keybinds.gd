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


## The HUD's help line, built from the current keys (day 68).
static func help_text() -> String:
	return "%s%s%s%s move · %s interact · %s journal · 1-3 speed · %s pause · M mute · Esc settings · F5/F9 save/load" % [
		label("move_up"), label("move_left"), label("move_down"), label("move_right"),
		label("interact"), label("journal"), label("pause")]
