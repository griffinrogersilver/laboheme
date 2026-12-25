extends "res://scripts/ui/modal.gd"
## Day 244: Saturday at the nail (systems/verdict.gd). You say something, or nothing; then the room
## answers one at a time, and hands go up or don't. Any key hurries it along.

signal finished

const Verdict = preload("res://scripts/systems/verdict.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const WAIT := 1.15       # seconds between one voice and the next
const WIDE := 300.0
const FACE := 40.0

var _action: Dictionary = {}
var _work: Dictionary = {}
var _out: Dictionary = {}
var _said: VBoxContainer
var _faces: Array = []
var _next := -1
var _t := 0.0


func _panel_size() -> Vector2:
	return Vector2(590, 300)


func _ready() -> void:
	dim_alpha = 0.7
	super._ready()
	set_process(false)


func open_for(a: Dictionary, w: Dictionary) -> void:
	_action = a.duplicate(true)
	_work = w
	_out = {}
	_next = -1
	open_modal()
	UiKit.clear(body)
	var j := Verdict.judge()
	body.add_child(UiKit.label("Saturday at the nail", 12, UiKit.GOLD))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var wall := _Wall.new()
	wall.custom_minimum_size = Vector2(252, 196)
	wall.clip_contents = true
	wall.work = w
	row.add_child(wall)
	_said = VBoxContainer.new()
	_said.custom_minimum_size = Vector2(WIDE, 196)
	_said.add_theme_constant_override("separation", 4)
	row.add_child(_said)
	_said.add_child(UiKit.wrap_label("“%s”" % w.get("title", ""), 11, WIDE))
	_said.add_child(UiKit.wrap_label("%s, %s, would like to see %s." % [j.get("name", ""), j.get("who", ""), Verdict.want(j).get("word", "")], 8, WIDE))
	_said.add_child(UiKit.wrap_label("The room turns round. What do you say?", 8, WIDE))
	for k in ["silence", "talk", "cheek"]:
		var words: String = k
		_said.add_child(UiKit.button(String(Verdict.cfg()["words"][k]["label"]), func(): _speak(words)))
	_faces.clear()
	var people := HBoxContainer.new()
	people.alignment = BoxContainer.ALIGNMENT_CENTER
	people.add_theme_constant_override("separation", 6)
	people.custom_minimum_size = Vector2(0, 62)
	body.add_child(people)
	for i in 5:
		var f := _Face.new()
		f.custom_minimum_size = Vector2(104, 62)
		f.person = Verdict.room()[i]
		people.add_child(f)
		_faces.append(f)


func _speak(words: String) -> void:
	if not _out.is_empty():
		return
	_action["work"] = _work
	_action["words"] = words
	_action["shown"] = true
	Game.do_action(_action)
	_out = Game.nail.get("last", {})
	UiKit.clear(_said)
	_said.add_child(UiKit.wrap_label(String(Verdict.cfg()["words"][words]["did"]), 8, WIDE))
	for i in 5:
		_faces[i].person = _out["voices"][i]
		_faces[i].queue_redraw()
	if _out["kind"] == "song" and _work.get("how", {}).has("lines"):
		Audio.play_tune(_work["how"]["lines"], String(_work["how"].get("risk", "own")), Game.era_id)
	_next = 0
	_t = 0.4
	set_process(true)


func _process(delta: float) -> void:
	if _next < 0:
		return
	_t -= delta
	if _t <= 0.0:
		_t = WAIT
		_one_more()


func _one_more() -> void:
	if _next >= 5:
		_total()
		return
	var v: Dictionary = _out["voices"][_next]
	_said.add_child(UiKit.wrap_label(String(v["line"]), 8, WIDE))
	_faces[_next].state = 1 if v["yes"] else -1
	_faces[_next].queue_redraw()
	Audio.play_sfx("click")
	_next += 1


func _total() -> void:
	_next = -1
	set_process(false)
	var n := int(_out["hands"])
	var j := Verdict.judge()
	var c := Verdict.cfg()
	if _out["words"] == j.get("likes", ""):
		_small(_cap(String(c["liked"][Game.day / 7 % 2]).replace("{judge}", String(j.get("short", "")))))
	elif _out["words"] == j.get("hates", ""):
		_small(_cap(String(c["hated"][Game.day / 7 % 2]).replace("{judge}", String(j.get("short", "")))))
	var sum := UiKit.label("%s." % _cap(String(c["hands_words"][n])), 12, UiKit.GOLD)
	_said.add_child(sum)
	var worth := "The hat comes round with %s ₣ in it. " % Economy.fmt(float(_out["hat"])) if float(_out["hat"]) > 0.0 else ""
	if absf(float(_out["value"]) - float(_out["was"])) >= 0.5:
		worth += "It's worth %s ₣ now (it was %s)." % [Economy.fmt(float(_out["value"])), Economy.fmt(float(_out["was"]))]
	if worth != "":
		_small(worth)
	Audio.play_sfx("levelup" if n >= 4 else ("coin" if n > 0 else "page"))
	var price := Verdict.offer(_out)
	if price > 0.0:
		_said.add_child(UiKit.button("Sell it to %s, off the nail (%s ₣)" % [j.get("name", ""), Economy.fmt(price)], func():
			Events.toast.emit(Verdict.sell(_out))
			_leave()))
	var done := UiKit.button("Take it down and go home" if price <= 0.0 else "Keep it", _leave)
	_said.add_child(done)
	done.grab_focus.call_deferred()


func _small(s: String) -> void:
	var l := UiKit.wrap_label(s, 7, WIDE)
	l.add_theme_color_override("font_color", UiKit.DIM)
	_said.add_child(l)


static func _cap(s: String) -> String:
	return s.substr(0, 1).to_upper() + s.substr(1)


func _leave() -> void:
	close_modal()
	finished.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if _next >= 0:
		if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or event.is_action_pressed("ui_close") or (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
			_t = 0.0
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_close"):
		_leave()
		get_viewport().set_input_as_handled()


## The café's wall, the nail, and what's hanging from it.
class _Wall extends Control:
	const Pics = preload("res://scripts/ui/work_thumb.gd")
	var work: Dictionary = {}
	var _tex: Texture2D = null      # kept: a texture dropped before the frame is drawn draws white

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.42, 0.25, 0.18))
		for x in range(0, int(size.x), 18):   # the paper's stripes
			draw_rect(Rect2(x, 0, 9, size.y), Color(0.46, 0.28, 0.2))
		draw_rect(Rect2(0, size.y - 34, size.x, 34), Color(0.26, 0.16, 0.11))
		draw_rect(Rect2(0, size.y - 36, size.x, 2), Color(0.6, 0.45, 0.25))
		if _tex == null:
			_tex = Pics.picture(work)
		var tex := _tex
		var mid := size.x / 2.0
		draw_circle(Vector2(mid, 11), 60.0, Color(1.0, 0.85, 0.5, 0.05))
		draw_circle(Vector2(mid, 60), 90.0, Color(1.0, 0.85, 0.5, 0.06))
		if tex != null:
			var s := Vector2(tex.get_size())
			var k := minf(200.0 / s.x, 140.0 / s.y)
			var at := Rect2(Vector2(mid - s.x * k / 2.0, 30), s * k)
			draw_line(Vector2(mid, 12), at.position + Vector2(at.size.x * 0.3, -5), Color(0.75, 0.68, 0.5), 1.0)
			draw_line(Vector2(mid, 12), at.position + Vector2(at.size.x * 0.7, -5), Color(0.75, 0.68, 0.5), 1.0)
			draw_rect(Rect2(at.position + Vector2(4, 5), at.size).grow(6), Color(0, 0, 0, 0.25))
			draw_rect(at.grow(6), Color(0.5, 0.36, 0.16))
			draw_rect(at.grow(4), Color(0.7, 0.54, 0.26))
			draw_texture_rect(tex, at, false)
		else:
			var at := Rect2(mid - 74, 16, 148, 150)
			draw_rect(Rect2(at.position + Vector2(4, 4), at.size), Color(0, 0, 0, 0.25))
			draw_rect(at, Color(0.91, 0.87, 0.76))
			var f := ThemeDB.fallback_font
			var y := at.position.y + 22
			draw_string(f, Vector2(at.position.x + 8, y), String(work.get("title", "")), HORIZONTAL_ALIGNMENT_LEFT, at.size.x - 14, 9, Color(0.2, 0.15, 0.14))
			for s in (work.get("text", []) as Array).slice(0, 8):
				y += 14
				draw_string(f, Vector2(at.position.x + 8, y), String(s), HORIZONTAL_ALIGNMENT_LEFT, at.size.x - 14, 7, Color(0.3, 0.24, 0.22))
		draw_circle(Vector2(mid, 12), 2.5, Color(0.75, 0.75, 0.78))
		draw_circle(Vector2(mid - 0.5, 11.5), 1.0, Color(1, 1, 1))


## One of the five: a face, a name, and a hand.
class _Face extends Control:
	var person: Dictionary = {}
	var state := 0      # 1 up, -1 no, 0 not yet

	func _draw() -> void:
		var mid := size.x / 2.0
		if person.is_empty():
			return
		var up := state == 1
		var tex: Texture2D = Pixel.character_frames(person.get("look", {}))[0]
		var at := Rect2(mid - 20, 8 - (4 if up else 0), 40, 40)
		draw_texture_rect(tex, at, false, Color(1, 1, 1) if state >= 0 else Color(0.62, 0.6, 0.62))
		if up:     # a hand in the air
			var hand := Color(person.get("look", {}).get("skin", "#e8b896"))
			draw_rect(Rect2(mid + 15, 10, 5, 16), Color(person.get("look", {}).get("coat", "#3a4a6a")))
			draw_rect(Rect2(mid + 14, 3, 7, 8), hand)
			for i in 3:
				draw_rect(Rect2(mid + 14 + i * 2.6, 0, 1.6, 4), hand)
		draw_string(ThemeDB.fallback_font, Vector2(0, 58), String(person.get("name", "")), HORIZONTAL_ALIGNMENT_CENTER, size.x, 6, Color(0.86, 0.68, 0.36) if up else Color(0.62, 0.56, 0.5))
