extends "res://scripts/ui/modal.gd"
## Day 245: the night your demon makes an offer (systems/bargain.gd). Three moments on one screen: the
## offer, by lamplight, with a shadow on the wall that is a good deal bigger than you; what you did; and
## the same room by daylight.

signal finished

const Bargain = preload("res://scripts/systems/bargain.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const WIDE := 292.0

var _offer: Dictionary = {}
var _chosen := ""
var _stage := "offer"
var _room: Control
var _side: VBoxContainer


func _panel_size() -> Vector2:
	return Vector2(566, 230)


func _ready() -> void:
	dim_alpha = 0.8
	super._ready()


func open_offer(o: Dictionary) -> void:
	if o.is_empty() or is_open:
		return
	_offer = o
	_chosen = ""
	_stage = "offer"
	open_modal()
	UiKit.clear(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	_room = _Room.new()
	_room.custom_minimum_size = Vector2(244, 206)
	_room.clip_contents = true
	_room.about = Bargain.best_here() if o["lie"] == "that_one" else {}
	row.add_child(_room)
	_side = VBoxContainer.new()
	_side.custom_minimum_size = Vector2(WIDE, 206)
	_side.add_theme_constant_override("separation", 5)
	row.add_child(_side)
	_say(Bargain.demon(), String(o["text"]))
	for x in o["options"]:
		var id := String(x[0])
		_side.add_child(UiKit.button(String(x[1]), func(): _answer(id)))
	_help()
	_focus_no.call_deferred()


## Never on the offer itself: a stray press goes to bed.
func _focus_no() -> void:
	var seen := 0
	for c in _side.get_children():
		if c is Button:
			seen += 1
			if seen == 2:
				c.grab_focus()


func _say(head: String, text: String) -> void:
	UiKit.clear(_side)
	if head != "":
		_side.add_child(UiKit.label(head, 11, Color(0.68, 0.6, 0.78) if _stage != "day" else UiKit.GOLD))
	_side.add_child(UiKit.wrap_label(text, 8, WIDE))


func _help() -> void:
	var l := UiKit.wrap_label(String(Bargain.cfg().get("help", "")), 6, WIDE)
	l.add_theme_color_override("font_color", UiKit.DIM)
	_side.add_child(l)


func _answer(id: String) -> void:
	if _stage != "offer":
		return
	_stage = "night"
	_chosen = id
	var text: String = Bargain.answer(_offer, id)
	_room.mood = {"yes": "bigger", "no": "smaller", "friend": "gone", "list": "leaving"}.get(id, "smaller")
	if id == "yes" and _offer["lie"] == "that_one":
		_room.about = {}
	_say(String(Bargain.cfg()["list"]["title"]) if id == "list" else "", text)
	_side.add_child(UiKit.button("Until morning", _morning))
	_help()
	Audio.play_sfx("page")
	_focus_first.call_deferred()


func _morning() -> void:
	if _stage != "night":
		return
	_stage = "day"
	var text: String = Bargain.daylight(_offer, _chosen)
	_room.mood = "day"
	if _offer["lie"] == "night" and _chosen == "yes":
		for w in Game.works:
			if w["title"] == _offer["title"]:
				_room.about = w
	_say("By daylight", text)
	_side.add_child(UiKit.button("Get up", _leave))
	_focus_first.call_deferred()


func _leave() -> void:
	close_modal()
	Game.check_progress()
	Events.stats_changed.emit()
	if _chosen == "list":
		var l: Dictionary = Bargain.cfg()["list"]
		Events.story_card.emit(String(l["truth_title"]), String(l["truth"]))
	finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not event.is_action_pressed("ui_close"):
		return
	match _stage:   # going back is going to bed
		"offer": _answer("no")
		"night": _morning()
		_: _leave()
	get_viewport().set_input_as_handled()


## Your room, a lamp, you on the edge of the bed, and your shadow, which isn't doing what you're doing.
class _Room extends Control:
	const Pics = preload("res://scripts/ui/work_thumb.gd")
	var mood := "offer"           # offer, bigger, smaller, gone, leaving, day
	var about: Dictionary = {}:
		set(v):
			about = v
			_tex = null
	var _t := 0.0
	var _size := 1.0
	var _tex: Texture2D = null
	var _shape: PackedVector2Array = []
	var _dark := 1.0

	func _ready() -> void:
		var img: Image = Pixel.character_frames(Game.look)[0].get_image()
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a > 0.5:
					_shape.append(Vector2(x - 8, y - 16))

	func _process(delta: float) -> void:
		_t += delta
		var want: float = {"offer": 1.0, "bigger": 1.45, "smaller": 0.45, "gone": 0.0, "leaving": 0.12, "day": 0.0}.get(mood, 1.0)
		_size = lerpf(_size, want, minf(1.0, delta * 2.4))
		_dark = lerpf(_dark, 0.0 if mood == "day" else 1.0, minf(1.0, delta * 3.0))
		queue_redraw()

	func _draw() -> void:
		var night := _dark
		var wall := Color(0.55, 0.47, 0.4).lerp(Color(0.17, 0.14, 0.24), night)
		var floor_c := Color(0.42, 0.3, 0.2).lerp(Color(0.1, 0.08, 0.13), night)
		var h := size.y
		var w := size.x
		var line := h - 46.0
		draw_rect(Rect2(0, 0, w, h), wall)
		for x in range(0, int(w), 14):
			draw_rect(Rect2(x, 0, 1, line), wall.darkened(0.12))
		# the window
		var sky := Color(0.72, 0.85, 0.95).lerp(Color(0.07, 0.09, 0.2), night)
		draw_rect(Rect2(14, 22, 46, 62), Color(0.3, 0.22, 0.16).lerp(Color(0.1, 0.08, 0.1), night))
		draw_rect(Rect2(17, 25, 40, 56), sky)
		if night > 0.5:
			draw_circle(Vector2(46, 38), 5, Color(0.95, 0.93, 0.8))
			for s in [Vector2(23, 32), Vector2(31, 45), Vector2(51, 58), Vector2(26, 60)]:
				draw_rect(Rect2(s, Vector2.ONE), Color(1, 1, 0.9, 0.5 + 0.5 * sin(_t * 2.0 + s.x)))
		for i in 5:   # roofs
			draw_rect(Rect2(17 + i * 8, 72 - (i * 5) % 9, 8, 9 + (i * 5) % 9), Color(0.4, 0.42, 0.5).lerp(Color(0.05, 0.05, 0.1), night))
		draw_rect(Rect2(36, 25, 2, 56), Color(0.3, 0.22, 0.16).lerp(Color(0.1, 0.08, 0.1), night))
		draw_rect(Rect2(17, 52, 40, 2), Color(0.3, 0.22, 0.16).lerp(Color(0.1, 0.08, 0.1), night))
		draw_rect(Rect2(0, line, w, h - line), floor_c)
		draw_rect(Rect2(0, line - 3, w, 3), wall.darkened(0.3))
		# lamplight
		var lamp := Vector2(70, line - 14)
		if night > 0.05:
			var f := 1.0 + 0.04 * sin(_t * 9.0) + 0.03 * sin(_t * 23.0)
			for i in 6:
				draw_circle(lamp, (28.0 + i * 24.0) * f, Color(1.0, 0.72, 0.36, 0.055 * night))
		# the picture on the wall
		if not about.is_empty():
			if _tex == null:
				_tex = Pics.picture(about)
			var at := Rect2(164, 20, 70, 50)
			if _tex != null:
				var s := Vector2(_tex.get_size())
				var k := minf(at.size.x / s.x, at.size.y / s.y)
				at = Rect2(at.get_center() - s * k / 2.0, s * k)
				draw_rect(at.grow(3), Color(0.55, 0.42, 0.2).darkened(0.45 * night))
				draw_texture_rect(_tex, at, false, Color(1, 1, 1).lerp(Color(0.62, 0.55, 0.62), night))
			else:
				at = Rect2(168, 24, 38, 52)
				draw_rect(at, Color(0.91, 0.87, 0.76).darkened(0.35 * night))
				for i in 6:
					draw_rect(Rect2(at.position + Vector2(5, 7 + i * 7), Vector2(18 + (i * 7) % 11, 1)), Color(0.3, 0.24, 0.22))
		# the shadow
		if _size > 0.02:
			var s := 6.6 * _size
			var foot := Vector2(150 - (1.0 - _size) * 26.0, line)
			var ink := wall.lerp(Color(0.03, 0.02, 0.07), 0.9)
			ink.a = 1.0 if mood != "day" else night
			for p in _shape:
				var sway := sin(_t * 1.7 + p.y * 0.35) * (1.2 + absf(p.y) * 0.16) * _size
				draw_rect(Rect2(foot + Vector2(p.x * s + sway, p.y * s), Vector2(s + 1.0, s + 1.0)), ink)
			if _size > 0.25:
				var eye := foot + Vector2(sin(_t * 1.7 - 3.8) * 2.6 * _size, -10.2 * s)
				for dx in [-1.9, 1.2]:
					draw_rect(Rect2(eye + Vector2(dx * s, 0), Vector2(s * 0.8, 1.0 if fmod(_t, 4.6) < 0.14 else s * 0.42)), Color(0.88, 0.86, 0.72, 0.9 * night))
		# the bed, the lamp and you
		draw_rect(Rect2(82, line - 8, 74, 16), Color(0.36, 0.24, 0.16).darkened(0.35 * night))
		draw_rect(Rect2(82, line - 14, 74, 9), Color(0.86, 0.83, 0.76).darkened(0.45 * night))
		draw_rect(Rect2(104, line - 15, 52, 10), Color(0.55, 0.25, 0.24).darkened(0.4 * night))
		draw_rect(Rect2(84, line - 18, 16, 6), Color(0.95, 0.93, 0.88).darkened(0.4 * night))
		draw_rect(Rect2(64, line - 4, 12, 14), Color(0.3, 0.2, 0.14).darkened(0.3 * night))
		draw_rect(Rect2(68, line - 11, 4, 7), Color(0.75, 0.62, 0.35))
		draw_rect(Rect2(67, line - 18, 6, 7), Color(1.0, 0.88, 0.6).lerp(Color(1.0, 0.8, 0.42), night) if night > 0.3 else Color(0.8, 0.8, 0.82))
		draw_texture_rect(Pixel.character_frames(Game.look)[0], Rect2(108, line - 42, 36, 32), false, Color(1, 1, 1).lerp(Color(0.8, 0.66, 0.62), night))
