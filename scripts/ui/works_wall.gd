extends HBoxContainer
## Day 240: the journal's Works page as a wall. Everything you've made hangs here: pictures as
## pictures, poems and songs as pages. Look at one and it tells you how it was made, what it would
## fetch and where. Patrons and dealers see their collection the same way. Later systems add their
## own rooms (ROOMS): what you've sold and given away (legacy.gd).

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Making = preload("res://scripts/systems/making.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")

const COLUMNS := 3
const WALL := Vector2(290, 244)
const NOTE := 240.0

var room := "with_you"
var advice: Callable          # work -> one line about where to take it (journal.gd's work_advice)
var _grid: GridContainer
var _note: VBoxContainer
var _rooms: HBoxContainer


## [id, name, the list, what to say when it's empty]
func rooms() -> Array:
	var out := [["with_you", "With you", Game.works, "Nothing yet. A bare wall is a kind of promise."]]
	if not Game.collection.is_empty() or Game.career_id == "patron" or Game.career_id == "vendor":
		out.append(["collection", "Collection", Game.collection, "You haven't bought anything yet."])
	out.append(["world", "Out in the world", Game.legacy, "Nothing of yours has left your hands yet. It can't very well last in a drawer."])   # day 241
	return out


func show_wall(line_for: Callable) -> void:
	advice = line_for
	add_theme_constant_override("separation", 10)
	var left := VBoxContainer.new()
	add_child(left)
	_rooms = HBoxContainer.new()
	_rooms.add_theme_constant_override("separation", 4)
	left.add_child(_rooms)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = WALL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	left.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_grid)
	_note = VBoxContainer.new()
	_note.custom_minimum_size = Vector2(NOTE, 0)
	_note.add_theme_constant_override("separation", 3)
	add_child(_note)
	enter(room)


func enter(id: String) -> void:
	room = id
	UiKit.clear(_rooms)
	UiKit.clear(_grid)
	for r in rooms():
		var rid: String = r[0]
		var b := UiKit.button("%s (%d)" % [r[1], (r[2] as Array).size()], func(): enter(rid), 8)
		b.disabled = rid == room
		_rooms.add_child(b)
		if rid != room:
			continue
		var list: Array = (r[2] as Array).duplicate()
		list.reverse()   # the newest by the door
		if list.is_empty():
			_say([[String(r[3]), 8, UiKit.DIM]])
		for w in list:
			var work: Dictionary = w
			var th := Thumbs.new()
			th.setup(work)
			th.looked_at.connect(func(): describe(work))
			_grid.add_child(th)
		if not list.is_empty():
			describe(list[0])


func _say(lines: Array) -> void:
	UiKit.clear(_note)
	for l in lines:
		var label := UiKit.wrap_label(String(l[0]), int(l[1]), NOTE - 4)
		label.add_theme_color_override("font_color", l[2])
		_note.add_child(label)


## The card beside the wall.
func describe(w: Dictionary) -> void:
	_say([])
	var pic := Thumbs.picture(w)
	if pic != null:
		var hold := CenterContainer.new()
		hold.custom_minimum_size = Vector2(NOTE, 128)
		var t := TextureRect.new()
		t.texture = pic
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.custom_minimum_size = Vector2(pic.get_size())
		hold.add_child(t)
		_note.add_child(hold)
	var lines: Array = [["“%s”" % w.get("title", ""), 10, UiKit.GOLD]]
	if room == "collection":
		lines.append(["%s%s" % [w.get("artist", ""), " — ★ discovered" if w.get("discovered", false) else ""], 8, UiKit.INK])
		lines.append(["Worth %s ₣. You paid %s ₣." % [Economy.fmt(float(w.get("value", 0.0))), Economy.fmt(float(w.get("bought", 0.0)))], 8, UiKit.INK])
	else:
		if w.has("text") and pic == null:
			for s in (w["text"] as Array).slice(0, 8):
				lines.append([String(s), 8, UiKit.INK])
		lines.append(["%s, quality %d, worth about %s ₣ (%s, day %d)" % [String(w.get("type", "")).capitalize(), int(w.get("quality", 0)), Economy.fmt(float(w.get("value", 0.0))), w.get("era", ""), int(w.get("day", 1))], 7, UiKit.DIM])
		var how := Making.caption(w)
		if how != "":
			lines.append([how, 7, UiKit.DIM])
		if room == "world":
			lines.append([Legacy.did(w), 8, UiKit.INK])
			if w.has("by"):
				lines.append(["It carries another name: %s." % w["by"], 7, UiKit.DIM])
			lines.append(["It %s (%d in 100 to reach 1971)." % [Legacy.word(w), Legacy.odds(w)], 8, _odds_colour(Legacy.odds(w))])
		elif advice.is_valid():
			lines.append([String(advice.call(w)), 7, Color(0.75, 0.68, 0.5)])
	for l in lines:
		var label := UiKit.wrap_label(String(l[0]), int(l[1]), NOTE - 4)
		label.add_theme_color_override("font_color", l[2])
		_note.add_child(label)
	if w.get("type", "") == "song" and w.get("how", {}).has("lines"):
		_note.add_child(UiKit.button("Hear it", func(): Audio.play_tune(w["how"]["lines"], String(w["how"].get("risk", "own")), String(w.get("era", Game.era_id))), 8))


static func _odds_colour(o: int) -> Color:
	return Color(0.62, 0.8, 0.52) if o >= 50 else (Color(0.9, 0.75, 0.4) if o >= 30 else Color(0.88, 0.5, 0.42))
