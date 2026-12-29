extends Node
## Day 250: somebody with a controller and no plan. Every other test calls the game's own functions, which is
## how a chair nobody could get up from went out: nothing had ever sat down and then pressed left. This one
## only presses buttons. It walks to a door, goes in, presses things until it's out again, and walks on; and
## it says when it can't: feet that won't move, a screen that won't close, a lock with nothing on the screen,
## a menu with nothing chosen for the pad to press.
##   echo "fast res://tests/pad_player.tscn" > .try     lives, one a line, in .shots; "life seed beats"
## Writes screenshots/pad_player.txt. tests/suites/hands.gd runs a short one with every full test.

const MainScene = preload("res://scenes/main.tscn")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Lives = preload("res://scripts/systems/lives.gd")
const PadReplay = preload("res://scripts/systems/pad_replay.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const DEFAULT := ["rimbaud 1 500", "van_gogh 2 500", "stein 3 500", "custom:vendor:1947 4 500", "baker 5 500", "morrison 6 500"]
const DIRS := {"LEFT": Vector2i(-1, 0), "RIGHT": Vector2i(1, 0), "UP": Vector2i(0, -1), "DOWN": Vector2i(0, 1)}

var main
var log_: Array = []
var found := {}            # what went wrong -> how often
var seen := {}             # screens opened -> how often
var rng := RandomNumberGenerator.new()
var _held := ""
var _last := []            # the last presses, for the report


func _ready() -> void:
	SaveLoad.unlock_path = "user://unlocks_pad.json"
	SaveLoad.prefix = "user://pad_save"
	Lives.path = "user://pad_lives.json"
	main = MainScene.instantiate()
	add_child(main)
	await _frames(5)
	var want: Array = DEFAULT
	if FileAccess.file_exists("res://.shots"):
		want = Array(FileAccess.get_file_as_string("res://.shots").strip_edges().split("\n"))
	for line in want:
		var p: PackedStringArray = String(line).strip_edges().split(" ", false)
		await play(p[0], int(p[1]), int(p[2]))
	_write()
	get_tree().quit()


func _write() -> void:
	DirAccess.make_dir_recursive_absolute("res://screenshots")
	var f := FileAccess.open("res://screenshots/pad_player.txt", FileAccess.WRITE)
	f.store_string("FOUND %d\n" % found.size())
	for k in found:
		f.store_string("  %3d x %s\n" % [found[k], k])
	f.store_string("SCREENS\n")
	for k in seen:
		f.store_string("  %4d %s\n" % [seen[k], k])
	f.store_string("LOG\n" + "\n".join(PackedStringArray(log_)) + "\n")
	f.close()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


# --- hands --------------------------------------------------------------------------------------------

func _event(button: String, down: bool) -> void:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = PadReplay.BUTTONS[button]
	ev.pressed = down
	ev.pressure = 1.0 if down else 0.0
	Input.parse_input_event(ev)


func press(button: String, wait: int = 4) -> void:
	_last.append(button)
	if _last.size() > 14:
		_last.pop_front()
	_event(button, true)
	await _frames(2)
	_event(button, false)
	await _frames(wait)


func hold(button: String) -> void:
	if _held == button:
		return
	if _held != "":
		_event(_held, false)
	_held = button
	if button != "":
		_event(button, true)


# --- eyes ---------------------------------------------------------------------------------------------

## What's on the screen that isn't the street: the names of the scripts, the top one last.
func screens() -> Array:
	var out: Array = []
	for c in main.ui_root.get_children():
		if c == main.hud or not c.visible or not c is Control or c is ColorRect:
			continue
		var n: String = (c.get_script().resource_path as String).get_file().get_basename() if c.get_script() != null else String(c.name)
		if n not in ["touch_controls", "effects", "toast_stack"]:
			out.append(n)
	return out


func wrong(what: String) -> void:
	found[what] = int(found.get(what, 0)) + 1
	if found[what] <= 2:
		log_.append("!! %s, day %d %02d:%02d at %s: %s   (pressed %s)" % [Game.display_name, Game.day, Game.minute / 60, Game.minute % 60, str(main.player.position.round()) if main.player != null else "-", what, " ".join(PackedStringArray(_last))])


# --- playing ------------------------------------------------------------------------------------------

func play(life: String, seed_: int, beats: int) -> void:
	rng.seed = seed_
	seed(seed_)
	main.title.visible = false
	Game.ui_lock = 0
	if life.begins_with("custom:"):
		Game.new_game("custom", {"name": "Dominique Vidal", "career": life.get_slice(":", 1), "era": life.get_slice(":", 2)})
	elif life.begins_with("first:"):   # with the first steps on, as somebody new has them
		FirstSteps.wanted = true
		load("res://scripts/ui/life_card.gd").wanted = true
		Game.new_game(life.get_slice(":", 1))
	else:
		Game.new_game(life)
	Game.speed = 1.0
	await _frames(20)
	log_.append("== %s %d" % [life, seed_])
	var in_screens := 0
	var idle := 0
	for b in beats:
		if not Game.running:
			log_.append("the life ended on day %d" % Game.day)
			break
		for k in Game.needs:   # it isn't the needs that are being tested
			Game.needs[k] = maxf(float(Game.needs[k]), 35.0)
		var up := screens()
		if up.is_empty():
			in_screens = 0
			if Game.ui_lock > 0:
				await _frames(40)
				if screens().is_empty() and Game.ui_lock > 0:
					wrong("locked with nothing on the screen (%d)" % Game.ui_lock)
					Game.ui_lock = 0
				continue
			await _walk_on()
			continue
		seen[up[-1]] = int(seen.get(up[-1], 0)) + 1
		in_screens += 1
		await _poke(up[-1], in_screens)
		if in_screens > 90:   # the way anybody would try to get out
			for i in 12:
				await press("B", 8)
			for i in 30:
				if screens().is_empty():
					break
				await press(["A", "B", "START"][i % 3], 10)
			if not screens().is_empty() and screens()[-1] == up[-1]:
				wrong("can't get out of %s" % up[-1])
				_force_out()
			in_screens = 0
	hold("")
	log_.append("   got to day %d, %02d:%02d, %s, %d works" % [Game.day, Game.minute / 60, Game.minute % 60, Game.scene_id, Game.works.size()])


func _force_out() -> void:
	for c in main.ui_root.get_children():
		if c.has_method("close_modal"):
			c.close_modal()
	Game.ui_lock = 0


## In a screen: mostly choose, sometimes look about, now and then go back.
func _poke(top: String, n: int) -> void:
	hold("")
	var r := rng.randf()
	if top in ["cafe_shift", "demon_fight"]:
		await press(["LEFT", "RIGHT", "UP", "DOWN", "A", "A"][rng.randi() % 6], 3)
		return
	if get_viewport().gui_get_focus_owner() == null and n > 6 and top in ["action_menu", "journal", "work_picker", "era_menu", "settings_menu", "dialogue_box", "life_card", "night_page", "story_card"]:
		var over: Array = main.ui_root.get_children().filter(func(c): return c is Control and c.visible and c.mouse_filter == Control.MOUSE_FILTER_STOP).map(func(c): return String(c.name))
		wrong("nothing chosen in %s (%s)" % [top, ", ".join(PackedStringArray(over))])
	if r < 0.42:
		await press("A", 6)
	elif r < 0.7:
		await press("DOWN")
	elif r < 0.78:
		await press("UP")
	elif r < 0.86:
		await press("RIGHT")
	elif r < 0.9:
		await press("LEFT")
	elif r < 0.92:
		await press("Y")
	else:
		await press("B", 6)


## On the street: to somewhere in particular, on foot.
func _walk_on() -> void:
	var w = main.world
	var here: Vector2i = w.tile_of(main.player.position)
	var tries := 0
	for d in DIRS:   # can you move at all?
		var was: Vector2 = main.player.position
		hold(d)
		await _frames(10)
		if Game.ui_lock > 0 or not screens().is_empty():
			hold("")
			return
		if main.player.position.distance_to(was) > 2.0:
			tries += 1
			if tries >= 2:
				break
	hold("")
	if tries == 0:
		wrong("can't move from %s in %s, %s" % [str(here), w.scene.id, Game.era_id])
		main._place_player_at("home")
		return
	var places: Array = w.spots.keys()
	var to: String = places[rng.randi() % places.size()]
	if rng.randf() < 0.12 and w.spots.has("your_table"):
		to = "your_table"
	var goal: Vector2i = w.spots[to]
	if w.is_solid_tile(goal):
		goal = w._nearest_walkable(goal + Vector2i(0, 1))
	var route: Array = w.find_path(w.tile_of(main.player.position), goal)
	for t in route:
		if not await _step_to(t):
			break
	hold("")
	await _frames(2)
	if Game.ui_lock > 0 or not screens().is_empty():
		return
	var r := rng.randf()
	if r < 0.86:
		await press("A", 8)
	elif r < 0.92:
		await press("Y", 8)
	elif r < 0.95:
		await press("X", 4)
	elif r < 0.97:
		await press("START", 8)
	else:
		await press("RB", 4)


func _step_to(t: Vector2i) -> bool:
	var goal: Vector2 = main.world.standing_at(t)
	var still := 0
	for i in 60:
		if Game.ui_lock > 0 or not screens().is_empty():
			hold("")
			return false
		var d: Vector2 = goal - main.player.position
		if absf(d.x) < 1.6 and absf(d.y) < 1.6:
			return true
		var was: Vector2 = main.player.position
		if absf(d.x) >= 1.6 and (absf(d.y) < 1.6 or i % 24 < 12):
			hold("RIGHT" if d.x > 0 else "LEFT")
		else:
			hold("DOWN" if d.y > 0 else "UP")
		await _frames(1)
		still = still + 1 if main.player.position.distance_to(was) < 0.2 else 0
		if still > 30:
			wrong("the way is barred at %s in %s, %s" % [str(t), main.world.scene.id, Game.era_id])
			return false
	return true
