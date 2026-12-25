extends Control
## Day 246: walking round the exhibition of 1971 (systems/exhibition_1971.gd). One long wall: what was
## kept, and empty frames for what wasn't. Left and right to walk, the action button to look closer (or
## hear a song), and at the end a table with the visitors' book, what really happened, and the door.
## Opens from Ondine's café in a life, and from "Past lives" on the title screen.

signal closed
signal life_ended

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Show = preload("res://scripts/systems/exhibition_1971.gd")
const Making = preload("res://scripts/systems/making.gd")
const Aging = preload("res://scripts/art/aging.gd")
const Poster = preload("res://scripts/ui/exhibition_poster.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")

const STEP := 178.0          # from one frame to the next
const DOOR := 210.0          # the wall before the first
const END := 700.0           # and after the last
const WALK := 96.0
const NEAR := 74.0
const WALL := Color(0.87, 0.84, 0.77)
const TEXT := Color(0.2, 0.17, 0.16)
const PALE := Color(0.45, 0.41, 0.38)

var is_open := false
var data: Dictionary = {}
var from_title := false
var me := 60.0
var _cam := 0.0
var _t := 0.0
var _tex: Array = []
var _guests: Array = []
var _left := false
var _moving := false
var _card: PanelContainer
var _card_body: VBoxContainer
var _said: Label
var _hint: Label
var _shown := -99            # what the card is showing: a frame's number, or -1 the book, -2 the truth, -3 the door
var _close: Control = null   # the close-up, or the way out
var _floor := 236.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(false)
	_card = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.97, 0.95, 0.9)
	st.set_content_margin_all(7)
	st.shadow_color = Color(0, 0, 0, 0.35)
	st.shadow_size = 3
	_card.add_theme_stylebox_override("panel", st)
	add_child(_card)
	_card_body = VBoxContainer.new()
	_card_body.add_theme_constant_override("separation", 1)
	_card.add_child(_card_body)
	_said = UiKit.wrap_label("", 8, 420)
	_said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_said.add_theme_color_override("font_color", TEXT)
	add_child(_said)
	_hint = UiKit.label("", 7, PALE)
	add_child(_hint)


func open_show(d: Dictionary, title_screen: bool = false) -> void:
	if d.is_empty() or is_open:
		return
	data = d
	from_title = title_screen
	is_open = true
	visible = true
	move_to_front()
	add_to_group("art_level")     # the touch d-pad stays up, as in the café shift
	Game.ui_lock += 1
	me = 60.0
	_cam = 0.0
	_shown = -100
	_left = false
	_textures()
	_invite()
	_drop_close()
	set_process(true)
	Audio.play_theme("1971")


func leave() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	set_process(false)
	remove_from_group("art_level")
	Game.ui_lock = maxi(0, Game.ui_lock - 1)
	_drop_close()
	_tex.clear()
	Audio.stop_tune()
	if Game.running:
		Audio.play_theme(Game.era_id)
	closed.emit()


func _textures() -> void:
	_tex.clear()
	for it in data["items"]:
		var img: Image = Making.unpack(String(it.get("pic", "")))
		if img == null:
			_tex.append(null)
			continue
		var years := maxi(0, 1971 - int(it["year"]))
		_tex.append(ImageTexture.create_from_image(Aging.age(img, years, int(it["seed"]), 0.22)))   # cleaned for the evening


func _invite() -> void:
	_guests.clear()
	var all: Array = Show.cfg()["guests"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(data["name"]))
	var n: int = (data["guests"] as Array).size()
	for i in n:
		for g in all:
			if g["id"] == data["guests"][i]:
				var x := DOOR + (i + 0.6) * (_length() - DOOR - 420.0) / maxf(1.0, n) + rng.randf_range(-30, 30)
				_guests.append({"g": g, "x": x, "to": x, "wait": rng.randf_range(1.0, 6.0), "y": rng.randf_range(0.0, 34.0), "left": rng.randf() < 0.5, "line": rng.randi() % (g["lines"] as Array).size()})


# --- where things are ------------------------------------------------------------------------------------

func _length() -> float:
	return DOOR + (data["items"] as Array).size() * STEP + END


func _frame_x(i: int) -> float:
	return DOOR + (i + 0.5) * STEP + 30.0


func _after() -> float:
	return DOOR + (data["items"] as Array).size() * STEP + 40.0


## What you're standing in front of: a frame's number, -1 the book, -2 what really happened, -3 the door, or -99.
func at() -> int:
	for i in (data["items"] as Array).size():
		if absf(me - _frame_x(i)) < NEAR:
			return i
	if absf(me - (_after() + 170.0)) < 62.0:
		return -1
	if absf(me - (_after() + 380.0)) < 80.0:
		return -2
	if me > _length() - 90.0 or me < 34.0:
		return -3
	return -99


# --- walking ----------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	if _close == null:
		var dir := Input.get_axis("move_left", "move_right")
		_moving = absf(dir) > 0.1
		if _moving:
			_left = dir < 0.0
			me = clampf(me + dir * WALK * delta, 24.0, _length() - 24.0)
	var want := clampf(me - size.x / 2.0, 0.0, maxf(0.0, _length() - size.x))
	_cam = lerpf(_cam, want, minf(1.0, delta * 6.0))
	for g in _guests:
		g["wait"] -= delta
		if g["wait"] <= 0.0:
			if absf(g["x"] - g["to"]) < 1.5:
				g["wait"] = randf_range(3.0, 9.0)
				g["to"] = clampf(g["x"] + randf_range(-150, 150), DOOR, _after() + 260.0)
			else:
				g["left"] = g["to"] < g["x"]
				g["x"] += signf(g["to"] - g["x"]) * 26.0 * delta
	_describe()
	queue_redraw()


func _describe() -> void:
	var here := at()
	if here != _shown:
		_shown = here
		UiKit.clear(_card_body)
		_card.visible = here > -3
		if here >= 0:
			for l in Show.label(data["items"][here], String(data["name"])):
				_line(String(l[0]), {"head": 10, "plain": 8, "dim": 7}.get(l[1], 8), TEXT if l[1] != "dim" else PALE)
		elif here == -1:
			_line(String(Show.cfg()["book_title"]), 10, TEXT)
			for e in data["book"]:
				_line("%s — %s" % [e[0], e[1]], 7, TEXT)
		elif here == -2:
			_line(String(Show.cfg()["truth"]), 10, TEXT)
			_line(String(data["truth"]), 8, TEXT)
		_card.reset_size()
	_card.visible = here > -3 and _close == null
	_card.size = Vector2.ZERO
	_card.position = Vector2((size.x - _card.size.x) / 2.0, size.y - _card.size.y - 6.0)
	var said := ""
	for g in _guests:
		if absf(g["x"] - me) < 20.0 and here < -3 or absf(g["x"] - me) < 13.0:
			said = String(g["g"]["lines"][g["line"]])
	_said.text = said
	_said.position = Vector2((size.x - 420.0) / 2.0, 4.0)
	var key := InputMode.interact_key()
	var word := ""
	if here >= 0:
		var it: Dictionary = data["items"][here]
		word = "" if not it["alive"] else ("%s — hear it" % key if it.has("lines") else "%s — look closer" % key)
	elif here == -3:
		word = "%s — the way out" % key
	elif here == -99 and me < 200.0:
		word = "Left and right to walk"
	_hint.text = word
	_hint.reset_size()
	_hint.position = Vector2(clampf(me - _cam - _hint.size.x / 2.0, 6.0, size.x - _hint.size.x - 6.0), _floor - 19.0)   # over your head, not across it
	_hint.visible = _close == null


func _line(s: String, size_: int, c: Color) -> void:
	var l := UiKit.wrap_label(s, size_, 336)
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("line_spacing", -1)
	_card_body.add_child(l)


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if _close != null:
		if event.is_action_pressed("ui_close"):
			_drop_close()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		var here := at()
		if here >= 0:
			_look_closer(here)
		elif here == -3:
			_way_out()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_close"):
		_way_out()
		get_viewport().set_input_as_handled()


func _drop_close() -> void:
	if _close != null:
		_close.queue_free()
	_close = null


# --- closer, and out -----------------------------------------------------------------------------------------------------

func _look_closer(i: int) -> void:
	var it: Dictionary = data["items"][i]
	if not it["alive"]:
		return
	if it.has("lines"):
		Audio.play_tune(it["lines"], String(it.get("risk", "own")), String(it["year"]))
	_close = Control.new()
	_close.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_close)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_close.add_child(dim)
	var hold := CenterContainer.new()
	hold.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_close.add_child(hold)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	hold.add_child(v)
	if _tex[i] != null:
		var s := Vector2(_tex[i].get_size())
		var k := minf(minf((size.x - 80.0) / s.x, (size.y - 70.0) / s.y), 2.6)
		var pic := TextureRect.new()
		pic.texture = _tex[i]
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.custom_minimum_size = s * k
		pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(pic)
	else:
		var sheet := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.86, 0.79, 0.62)
		st.set_content_margin_all(16)
		sheet.add_theme_stylebox_override("panel", st)
		var lines := VBoxContainer.new()
		sheet.add_child(lines)
		for s in [it["title"], ""] + it.get("text", ["The ink has gone brown. It's still legible, just."]):
			var l := UiKit.wrap_label(String(s), 11 if s == it["title"] else 9, 300)
			l.add_theme_color_override("font_color", Color(0.3, 0.2, 0.14))
			lines.add_child(l)
		v.add_child(sheet)
	var b := UiKit.button("Step back", _drop_close, 8)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	b.grab_focus.call_deferred()


func _way_out() -> void:
	_close = Control.new()
	_close.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_close)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_close.add_child(dim)
	var panel := UiKit.centered_panel(Vector2(330, 60))
	panel.theme = theme
	_close.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	panel.add_child(v)
	v.add_child(UiKit.wrap_label(String(Show.cfg()["closing"]), 11, 316))
	v.add_child(UiKit.wrap_label(String(data["counts"]), 8, 316))
	var word := UiKit.wrap_label("", 7, 316)
	word.add_theme_color_override("font_color", UiKit.DIM)
	var save := UiKit.button("Save the poster as a picture", func() -> void: pass)
	save.pressed.connect(func() -> void:
		save.disabled = true
		word.text = await Poster.save(self, data)
		word.visible = true)
	v.add_child(save)
	word.visible = false
	v.add_child(word)
	v.add_child(UiKit.button("Go round once more", _drop_close))
	if from_title:
		v.add_child(UiKit.button("Leave", leave))
	else:
		v.add_child(UiKit.button("Go back to the life you were in", leave))
		var end := UiKit.button("End the life here", func() -> void: pass)
		end.pressed.connect(func() -> void:
			if end.text.begins_with("Really"):
				leave()
				life_ended.emit()
			else:
				end.text = "Really end it? %s's story stops today. Press again" % data["name"])
		v.add_child(end)
	UiKit.first_button(panel).grab_focus.call_deferred()


# --- the room ------------------------------------------------------------------------------------------------------------------

func _draw() -> void:
	if data.is_empty():
		return
	var font := ThemeDB.fallback_font
	_floor = size.y - 124.0
	draw_rect(Rect2(Vector2.ZERO, size), WALL)
	draw_rect(Rect2(0, 0, size.x, 14), WALL.darkened(0.12))
	draw_rect(Rect2(0, _floor - 5, size.x, 5), Color(0.55, 0.47, 0.38))
	draw_rect(Rect2(0, _floor, size.x, size.y - _floor), Color(0.5, 0.35, 0.22))
	var off := fposmod(-_cam, 46.0)
	for k in 6:   # floorboards
		var y := _floor + 6.0 + k * k * 4.0 + k * 6.0
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.42, 0.29, 0.18), 1.0)
	for k in int(size.x / 46.0) + 3:
		draw_line(Vector2(off + k * 46.0, _floor), Vector2(off + k * 46.0 + (off + k * 46.0 - size.x / 2.0) * 0.5, size.y), Color(0.42, 0.29, 0.18, 0.5), 1.0)
	_entrance(font)
	for i in (data["items"] as Array).size():
		var x := _frame_x(i) - _cam
		if x > -140.0 and x < size.x + 140.0:
			_frame(i, x)
	_the_end(font)
	var people: Array = _guests.duplicate()
	people.sort_custom(func(a, b): return a["y"] < b["y"])
	for g in people:
		_person(Pixel.character_frames(g["g"]["look"]), g["x"] - _cam, _floor + 20.0 + g["y"], g["left"], absf(g["x"] - g["to"]) > 1.5 and g["wait"] <= 0.0)
		if g["g"]["id"] == "goat":
			_goat(g["x"] - _cam + (18.0 if g["left"] else -18.0), _floor + 22.0 + g["y"], g["left"])
	_person(Pixel.character_frames(data["look"]), me - _cam, _floor + 34.0, _left, _moving)


func _person(frames: Array, x: float, y: float, left: bool, walking: bool) -> void:
	if x < -30.0 or x > size.x + 30.0:
		return
	draw_circle(Vector2(x, y), 9.0, Color(0, 0, 0, 0.14))
	var tex: Texture2D = frames[int(_t * 6.0) % 2 if walking else 0]
	draw_set_transform(Vector2(x, y), 0.0, Vector2(-1 if left else 1, 1))
	draw_texture_rect(tex, Rect2(-20, -38, 40, 40), false)
	draw_set_transform(Vector2.ZERO)


func _goat(x: float, y: float, left: bool) -> void:
	var d := -1.0 if left else 1.0
	var c := Color(0.92, 0.9, 0.84)
	draw_rect(Rect2(x - 8, y - 13, 16, 8), c)
	for lx in [-7, -3, 3, 6]:
		draw_rect(Rect2(x + lx, y - 5, 2, 6), c.darkened(0.2))
	draw_rect(Rect2(x + d * 8 - 3, y - 18, 6, 7), c)
	draw_rect(Rect2(x + d * 8 - 2, y - 22, 1, 4), Color(0.5, 0.42, 0.32))
	draw_rect(Rect2(x + d * 8 + 1, y - 22, 1, 4), Color(0.5, 0.42, 0.32))
	draw_rect(Rect2(x + d * 11 - 1, y - 11, 1, 3), c.darkened(0.3))


func _entrance(font: Font) -> void:
	var x := 24.0 - _cam
	if x < -220.0:
		return
	var p: Dictionary = Show.cfg()["poster"]
	var y := 44.0
	draw_string(font, Vector2(x, y), String(data["name"]), HORIZONTAL_ALIGNMENT_LEFT, 200, 15, TEXT)
	draw_string(font, Vector2(x, y + 20), String(p["title"]), HORIZONTAL_ALIGNMENT_LEFT, 200, 12, Color(0.62, 0.2, 0.16))
	draw_multiline_string(font, Vector2(x, y + 40), "%s\n%s\n%s" % [p["place"], p["when"], p["small"]], HORIZONTAL_ALIGNMENT_LEFT, 170, 7, -1, PALE)
	draw_rect(Rect2(x, y + 82, 60, 1), PALE)
	draw_multiline_string(font, Vector2(x, y + 96), String(Show.cfg()["arrive"]), HORIZONTAL_ALIGNMENT_LEFT, 178, 7, 7, TEXT)


func _frame(i: int, x: float) -> void:
	var it: Dictionary = data["items"][i]
	var mid := Vector2(x, 112.0)
	for k in 5:   # the spotlight
		draw_circle(mid - Vector2(0, 6), 92.0 - k * 15.0, Color(1.0, 0.95, 0.8, 0.07))
	var tex: Texture2D = _tex[i]
	var s := Vector2(112, 80)
	if tex != null:
		var t := Vector2(tex.get_size())
		s = t * minf(132.0 / t.x, 104.0 / t.y)
	elif it["kind"] != "painting":
		s = Vector2(74, 96)
	var r := Rect2(mid - s / 2.0, s)
	if not it["alive"]:   # a pale place where it would have been
		draw_rect(r.grow(6), Color(0.45, 0.35, 0.2))
		draw_rect(r.grow(3), Color(0.62, 0.5, 0.3))
		draw_rect(r, WALL.lightened(0.45))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color(0, 0, 0, 0.12))
		draw_rect(Rect2(r.position, Vector2(3, r.size.y)), Color(0, 0, 0, 0.08))
	else:
		draw_rect(Rect2(r.position + Vector2(3, 5), r.size).grow(6), Color(0, 0, 0, 0.16))
		if tex != null:
			draw_rect(r.grow(6), Color(0.45, 0.33, 0.15))
			draw_rect(r.grow(4), Color(0.72, 0.56, 0.28))
			draw_texture_rect(tex, r, false)
		else:
			draw_rect(r.grow(5), Color(0.16, 0.13, 0.12))
			draw_rect(r.grow(2), Color(0.95, 0.93, 0.88))
			draw_rect(r, Color(0.86, 0.79, 0.62))
			var font := ThemeDB.fallback_font
			draw_string(font, r.position + Vector2(5, 13), String(it["title"]), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 9, 6, Color(0.3, 0.2, 0.14))
			var y := 24.0
			for l in it.get("text", []):
				draw_string(font, r.position + Vector2(5, y), String(l), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 9, 4, Color(0.36, 0.26, 0.2))
				y += 9.0
	var card := Rect2(x + s.x / 2.0 - 8.0, mid.y + s.y / 2.0 + 14.0, 26, 15)
	draw_rect(card, Color(0.98, 0.97, 0.94))
	for k in 4:
		draw_rect(Rect2(card.position + Vector2(3, 3 + k * 3), Vector2(20 - k * 3, 1)), Color(0.5, 0.47, 0.45))


func _the_end(font: Font) -> void:
	var x := _after() - _cam
	if x > size.x + 40.0:
		return
	draw_multiline_string(font, Vector2(x - 6, 60), String(data["counts"]), HORIZONTAL_ALIGNMENT_LEFT, 128, 9, 6, TEXT)
	if String(data["others"]) != "":
		draw_multiline_string(font, Vector2(x - 6, 146), String(data["others"]), HORIZONTAL_ALIGNMENT_LEFT, 124, 7, 6, PALE)
	# the table: a cloth, glasses, the book
	var tx := x + 170.0
	draw_rect(Rect2(tx - 44, _floor - 22, 88, 8), Color(0.96, 0.95, 0.92))
	draw_colored_polygon(PackedVector2Array([Vector2(tx - 44, _floor - 14), Vector2(tx + 44, _floor - 14), Vector2(tx + 40, _floor + 8), Vector2(tx - 40, _floor + 8)]), Color(0.88, 0.87, 0.84))
	for k in 6:
		draw_rect(Rect2(tx - 40 + k * 7, _floor - 29, 3, 7), Color(0.55, 0.1, 0.16) if k < 4 else Color(0.8, 0.86, 0.88, 0.7))
	draw_rect(Rect2(tx + 10, _floor - 38, 5, 16), Color(0.13, 0.22, 0.14))
	draw_rect(Rect2(tx + 20, _floor - 25, 20, 4), Color(0.35, 0.16, 0.14))
	draw_rect(Rect2(tx + 21, _floor - 26, 18, 2), Color(0.95, 0.93, 0.86))
	# what really happened: a sober grey panel
	var bx := x + 380.0
	draw_rect(Rect2(bx - 56, 44, 112, 118), Color(0.32, 0.35, 0.38))
	draw_string(font, Vector2(bx - 48, 62), String(Show.cfg()["truth"]), HORIZONTAL_ALIGNMENT_LEFT, 100, 8, Color(0.95, 0.95, 0.92))
	for k in 9:
		draw_rect(Rect2(bx - 48, 74 + k * 9, 92 - (k * 13) % 26, 2), Color(0.7, 0.72, 0.72))
	# the door
	var dx := _length() - 58.0 - _cam
	draw_rect(Rect2(dx - 26, _floor - 112, 52, 112), Color(0.36, 0.25, 0.16))
	draw_rect(Rect2(dx - 21, _floor - 107, 42, 107), Color(0.16, 0.22, 0.34))
	draw_rect(Rect2(dx - 21, _floor - 40, 42, 40), Color(0.3, 0.2, 0.13))
	draw_circle(Vector2(dx + 6, _floor - 84), 5, Color(0.95, 0.93, 0.8))
	draw_string(font, Vector2(dx - 26, _floor - 118), "SORTIE", HORIZONTAL_ALIGNMENT_CENTER, 52, 7, PALE)
