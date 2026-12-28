extends RefCounted
## Day 250: what somebody's hands do with it. For a week, nobody who sat down at the café table could get up
## again, and not one test noticed, because none of them had ever sat down and then pressed left. So: every
## place there is to stand can be walked away from, every list has something chosen in it after every press,
## the door wins on a doorstep, and nobody stands on one.

const WorldScript = preload("res://scripts/world/world.gd")
const PlayerScript = preload("res://scripts/world/player.gd")
const Menu = preload("res://scripts/ui/action_menu.gd")
const Journal = preload("res://scripts/ui/journal.gd")
const Whereabouts = preload("res://scripts/systems/whereabouts.gd")
const Tidier = preload("res://scripts/world/label_tidier.gd")
const WayMarker = preload("res://scripts/world/way_marker.gd")
const Goals = preload("res://scripts/systems/goals.gd")

const FOUR := ["move_left", "move_right", "move_up", "move_down"]

var t: Node


func run(tests: Node) -> void:
	t = tests
	Game.new_game("van_gogh")
	Game.ui_lock = 0
	Game.weather = "clear"
	Game.minute = 11 * 60
	var w = WorldScript.new()
	t.add_child(w)
	var p = PlayerScript.new()
	p.world = w
	w.player = p
	w.add_child(p)
	_the_chair(w, p)
	_everywhere(w, p)
	_doors_first(w, p)
	_room_in_the_street(w)
	_signs(w, p)
	w.free()
	await _a_place_is_kept()
	Game.ui_lock = 0
	Game.running = false


## Holds a direction for a moment and says how far that went.
func _press(p, action: String, seconds: float = 0.6) -> float:
	var from: Vector2 = p.position
	Input.action_press(action)
	for i in int(seconds * 60.0):
		p._process(1.0 / 60.0)
	Input.action_release(action)
	return p.position.distance_to(from)


func _can_leave(p) -> bool:
	var at: Vector2 = p.position
	var sat: bool = p.seated
	for a in FOUR:
		p.position = at
		p.seated = sat
		if _press(p, a) > 12.0:
			return true
	return false


func _the_chair(w, p) -> void:
	p.sit(w.table_layer.your_position())
	t.check(p.seated, "you sit down")
	t.check(_press(p, "move_left") > 8.0 and not p.seated, "and get up again")
	for a in FOUR:
		p.sit(w.table_layer.your_position())
		_press(p, a)
		t.check(not p.seated and not p._blocked(p.position), "%s: on your feet, and not in the table" % a)


func _everywhere(w, p) -> void:
	var stuck := []
	var solid := []
	for loc in w.spots:
		var at: Vector2i = w._nearest_walkable(w.spots[loc] + Vector2i(0, 1))
		p.position = w.standing_at(at)
		p.seated = false
		if p._blocked(p.position):
			solid.append(loc)
		if not _can_leave(p):
			stuck.append(loc)
	t.check(stuck.is_empty(), "there's nowhere you can't walk away from %s" % [stuck])
	t.check(solid.is_empty(), "and nowhere you arrive with your feet in something %s" % [solid])


func _doors_first(w, p) -> void:
	for loc in w.spots:
		if Data.is_outdoor(loc) or not Data.location_open(loc, Game.era_id):
			continue
		var step: Vector2i = w.spots[loc] + Vector2i(0, 1)
		p.position = w.standing_at(step)
		var n = w.npc_nodes[0]
		var was: Vector2 = n.position
		var seen: bool = n.visible
		n.position = p.position + Vector2(6, 0)
		n.visible = true
		var hand: Dictionary = w.at_hand(p.position)
		t.check(hand.get("kind", "") == "door" and hand["loc"] == loc, "%s: on the step, A is the door, whoever's there" % loc)
		p.position = w.standing_at(step + Vector2i(0, 3))
		n.position = p.position + Vector2(6, 0)
		t.check(w.is_solid_tile(step + Vector2i(0, 3)) or w.at_hand(p.position).get("kind", "") in ["npc", "table"], "%s: a few steps off, it's them" % loc)
		n.position = was
		n.visible = seen


## Every year, right through the day: nobody on a doorstep, nobody on top of anybody, and never a crowd.
func _room_in_the_street(w) -> void:
	for era in Data.era_order:
		Game.new_game("custom", {"name": "Nobody", "career": "poet", "era": era})
		Game.ui_lock = 0
		w.rebuild()
		for hour in [8, 10, 13, 16, 19, 22]:
			Game.minute = hour * 60
			w._last_total = 0
			w._last_hour = -1
			w._update_routines()
			var out: Array = w.npc_nodes.filter(func(n): return n.visible and n.loc_id != "your_table")
			var tiles := {}
			var on_step := []
			var crowd := {}
			for n in out:
				var at: Vector2i = w.tile_of(n.position)
				tiles[at] = int(tiles.get(at, 0)) + 1
				if w.doorsteps.has(at):
					on_step.append(n.npc_id)
				if not Data.is_outdoor(n.loc_id):
					crowd[n.loc_id] = int(crowd.get(n.loc_id, 0)) + 1
			t.check(on_step.is_empty(), "%s, %dh: nobody's in a doorway %s" % [era, hour, on_step])
			t.check(tiles.values().all(func(k): return k == 1), "%s, %dh: nobody's standing in anybody" % [era, hour])
			t.check(crowd.values().all(func(k): return k <= 3), "%s, %dh: never more than three outside a door %s" % [era, hour, crowd])
			for loc in Whereabouts.indoors:
				for id in Whereabouts.indoors[loc]:
					var node: Array = w.npc_nodes.filter(func(n): return n.npc_id == id)
					t.check(node.size() == 1 and not node[0].visible, "%s, %dh: %s is inside, and only inside" % [era, hour, id])
	# whoever your story needs waits outside, where you can see them
	Game.new_game("rimbaud")
	Game.ui_lock = 0
	Game.minute = 10 * 60
	w.rebuild()
	var v: Array = w.npc_nodes.filter(func(n): return n.npc_id == "verlaine")
	t.check(Goals.place(Goals.followed()).get("npc", "") == "verlaine" and v.size() == 1 and v[0].visible, "Verlaine's on the pavement on Rimbaud's first morning")
	# and somebody inside can be talked to there
	var menu = Menu.new()
	t.add_child(menu)
	var asked: Array = []
	var hear := func(id: String) -> void: asked.append(id)
	Events.dialogue_requested.connect(hear)
	menu.open_location("cafe")
	menu._show_all()
	var rows: Array = menu.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with("Talk to "))
	t.check(rows.size() == Whereabouts.inside_now("cafe").size() and not rows.is_empty(), "the café's menu has whoever's in the café")
	if not rows.is_empty():
		rows[0].pressed.emit()
	t.check(asked.size() == 1 and not menu.is_open, "and you can talk to them")
	Events.dialogue_requested.disconnect(hear)
	menu.free()


func _signs(w, p) -> void:
	Game.new_game("van_gogh")
	Game.ui_lock = 0
	w.rebuild()
	for loc in ["cafe", "studio", "market", "bookshop"]:
		p.position = w.standing_at(w.spots[loc] + Vector2i(0, 1))
		Tidier.tidy(w._labels, p.position, loc)
		var up: Array = w._labels.filter(func(l): return l.visible)
		var clash := 0
		for i in up.size():
			for j in range(i + 1, up.size()):
				if Tidier.words_of(up[i]).intersects(Tidier.words_of(up[j])):
					clash += 1
		t.check(clash == 0, "by the %s no sign's written over another" % loc)
		t.check(up.any(func(l): return l.get_meta("loc", "") == loc and l.get_theme_color("font_color") == Tidier.GOLD), "and where you're going is in gold")
	for l in w._labels:
		var r: Rect2 = Tidier.words_of(l)
		t.check(r.position.x >= 0.0 and r.end.x <= w.size_px().x, "“%s” stays on the map" % l.text)
	# the arrow
	var a = WayMarker.new()
	a.world = w
	w.add_child(a)
	a.ask()
	t.check(a.target() != Vector2.INF, "there's an arrow to the next thing in the story")
	Game.show_way = false
	a.ask()
	t.check(a.target() == Vector2.INF, "unless you've switched it off")
	Game.show_way = true
	a.free()


## After every press there's something chosen, so a pad always has somewhere to go.
func _a_place_is_kept() -> void:
	Game.new_game("verlaine")
	Game.ui_lock = 0
	var menu = Menu.new()
	t.add_child(menu)
	menu.open_location("cafe")
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	var on := func() -> Control: return t.get_viewport().gui_get_focus_owner()
	t.check(on.call() != null and menu.is_ancestor_of(on.call()), "a menu opens with something chosen")
	for k in 3:
		menu.rebuild()
		await t.get_tree().process_frame
		await t.get_tree().process_frame
		t.check(on.call() != null and menu.is_ancestor_of(on.call()), "and still has after it's drawn again (%d)" % k)
	menu._show_all()
	menu._row = 14
	menu._all = false
	menu.rebuild()
	await t.get_tree().process_frame
	await t.get_tree().process_frame
	t.check(on.call() != null and menu.is_ancestor_of(on.call()), "a long list that turns into a short one too")
	menu.close_modal()
	menu.free()
	var j = Journal.new()
	t.add_child(j)
	j.open_journal()
	for id in ["you", "goals", "work", "people", "memories", ""]:
		j.turn_to(id)
		await t.get_tree().process_frame
		await t.get_tree().process_frame
		t.check(on.call() != null and j.is_ancestor_of(on.call()), "the journal's %s page too" % (id if id != "" else "front"))
	j.close_modal()
	j.free()
