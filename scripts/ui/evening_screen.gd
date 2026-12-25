extends Control
## Day 247: one evening, from one chair (systems/evenings.gd): a small lit stage above, and below it
## what's said, what's done and what you make of it. Pick the evening and the chair here too.

signal closed

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Evenings = preload("res://scripts/systems/evenings.gd")
const Sets = preload("res://scripts/art/evening_sets.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")

const TEXT_W := 500.0
const SAY := Color(1.0, 0.93, 0.8)
const THINK := Color(0.72, 0.8, 0.92)
const DONE := Color(0.86, 0.78, 0.62)

var is_open := false
var stage := "list"          # list, play, truth
var evening: Dictionary = {}
var chair := ""
var _moments: Array = []
var _at := -1
var _chosen: Dictionary = {}
var _speaker := ""
var _t := 0.0
var _set: Control
var _body: VBoxContainer
var _list: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(false)


func open_list() -> void:
	if not is_open:
		is_open = true
		Game.ui_lock += 1
	visible = true
	move_to_front()
	_show_list()


func leave() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	set_process(false)
	Game.ui_lock = maxi(0, Game.ui_lock - 1)
	_wipe()
	closed.emit()


func _wipe() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_set = null
	_body = null
	_list = null


func _back(colour: Color) -> void:
	var r := ColorRect.new()
	r.color = colour
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(r)


# --- choosing one ------------------------------------------------------------------------------------------

func _show_list() -> void:
	stage = "list"
	set_process(false)
	_wipe()
	_back(Color(0.08, 0.06, 0.09))
	var c := Evenings.cfg()
	var hold := MarginContainer.new()
	hold.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for m in ["left", "right"]:
		hold.add_theme_constant_override("margin_" + m, 24)
	hold.add_theme_constant_override("margin_top", 12)
	hold.add_theme_constant_override("margin_bottom", 10)
	add_child(hold)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	hold.add_child(v)
	v.add_child(UiKit.label(String(c["head"]), 14, UiKit.GOLD))
	v.add_child(UiKit.wrap_label(String(c["blurb"]), 8, size.x - 60.0))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	v.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 7)
	scroll.add_child(_list)
	for e in Evenings.all():
		_list.add_child(_row(e))
	v.add_child(UiKit.button("Back", leave, 8))
	_focus.call_deferred()


func _row(e: Dictionary) -> Control:
	var c := Evenings.cfg()
	var open := Evenings.is_open(e["id"])
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var head := UiKit.label("%s   %s" % [e["title"], e["date"]], 10, UiKit.INK if open else UiKit.DIM)
	box.add_child(head)
	if not open:
		box.add_child(UiKit.label(String(c["locked"]).replace("{names}", Evenings.who_opens(e)), 7, UiKit.DIM))
		return box
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	for ch in e["chairs"]:
		var who: String = ch
		var again := Evenings.played(e["id"], who)
		row.add_child(UiKit.button(("✓ " if again else "") + String(c["again" if again else "sit"]).replace("{name}", Evenings.chair_name(e, who)), func(): begin(e["id"], who), 8))
	box.add_child(row)
	if Evenings.all_chairs(e["id"]):
		var l := UiKit.wrap_label(String(e["both"]), 7, 560)
		l.add_theme_color_override("font_color", UiKit.GOLD)
		box.add_child(l)
	return box


func _focus() -> void:
	var b := UiKit.first_button(self)
	if b != null:
		b.grab_focus()


# --- the evening ----------------------------------------------------------------------------------------------

func begin(id: String, who: String) -> void:
	evening = Evenings.evening(id)
	chair = who
	_moments = Evenings.moments(id, who)
	_at = -1
	_chosen = {}
	_speaker = ""
	stage = "play"
	_wipe()
	_back(Color(0.05, 0.04, 0.06))
	_set = _Stage.new()
	_set.evening = evening
	_set.you = who
	_set.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_set.offset_bottom = size.y - 150.0
	_set.clip_contents = true
	add_child(_set)
	var hold := CenterContainer.new()
	hold.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hold.offset_top = -146.0
	add_child(hold)
	_body = VBoxContainer.new()
	_body.custom_minimum_size = Vector2(TEXT_W, 134)
	_body.add_theme_constant_override("separation", 5)
	hold.add_child(_body)
	set_process(true)
	_put([[String(evening["title"]), 13, UiKit.GOLD], ["%s. %s" % [evening["date"], evening["place"]], 8, DONE], [_you_are(), 8, THINK]])
	_go_on("Sit down")


func _you_are() -> String:
	var p := Evenings.person(evening, chair)
	return "You're %s%s." % [p["name"], ", " + String(p["who"]) if String(p.get("who", "")) != "" else ""]


func _put(lines: Array) -> void:
	UiKit.clear(_body)
	for l in lines:
		var lab := UiKit.wrap_label(String(l[0]), int(l[1]), TEXT_W)
		lab.add_theme_color_override("font_color", l[2])
		_body.add_child(lab)


func _go_on(word: String = "Go on") -> void:
	var b := UiKit.button(word, _next, 8)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_body.add_child(b)
	b.grab_focus.call_deferred()


func _next() -> void:
	_at += 1
	if _at >= _moments.size():
		_finish()
		return
	var m: Dictionary = _moments[_at]
	_speaker = String(m.get("who", ""))
	_set.speaker = _speaker
	match String(m["kind"]):
		"say":
			var mine := _speaker == chair
			_put([[("You" if mine else Evenings.chair_name(evening, _speaker)) + ":", 7, UiKit.GOLD], ["“%s”" % m["text"], 11, SAY]])
			_go_on()
		"act":
			_put([[String(m["text"]), 10, DONE]])
			# what you make of it comes with it, so that the two are read together
			if _at + 1 < _moments.size() and _moments[_at + 1]["kind"] == "see" and m.has("who"):
				_at += 1
				_think(String(_moments[_at]["text"]))
			_go_on()
		"see":
			_put([])
			_think(String(m["text"]))
			_go_on()
		"choose":
			_set.speaker = chair
			_put([["What do you do?", 8, THINK]])
			for o in m["options"]:
				var id := String(o["id"])
				_body.add_child(UiKit.button(String(o["label"]), func(): _choose(id), 9))
			_focus_in_body.call_deferred()


func _think(s: String) -> void:
	var l := UiKit.wrap_label(s, 9, TEXT_W)
	l.add_theme_color_override("font_color", THINK)
	_body.add_child(l)


func _focus_in_body() -> void:
	if _body == null:
		return
	for c in _body.get_children():
		if c is Button:
			c.grab_focus()
			return


func _choose(id: String) -> void:
	var m: Dictionary = _moments[_at]
	if m["kind"] != "choose" or _chosen.has(str(m["beat"])):
		return
	_chosen[str(m["beat"])] = id
	for o in m["options"]:
		if o["id"] == id:
			_put([[String(o["out"]), 10, DONE]])
	_go_on()


func _finish() -> void:
	Evenings.keep(String(evening["id"]), chair, _chosen)
	stage = "truth"
	_set.speaker = ""
	_set.lights = 0.35
	var c := Evenings.cfg()
	_put([[String(c["truth"]), 10, UiKit.GOLD], [String(evening["truth"]), 8, SAY], [String(evening["invented"]), 7, UiKit.DIM]])
	if Evenings.all_chairs(String(evening["id"])):
		var l := UiKit.wrap_label("%s: %s" % [c["both_word"], evening["both"]], 8, TEXT_W)
		l.add_theme_color_override("font_color", UiKit.GOLD)
		_body.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_body.add_child(row)
	for ch in evening["chairs"]:
		var who: String = ch
		if who != chair:
			row.add_child(UiKit.button(String(c["sit"]).replace("{name}", Evenings.chair_name(evening, who)), func(): begin(evening["id"], who), 8))
	row.add_child(UiKit.button("Back", _show_list, 8))
	row.get_child(0).grab_focus.call_deferred()


func _process(delta: float) -> void:
	_t += delta


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not event.is_action_pressed("ui_close"):
		return
	if stage == "list":
		leave()
	else:
		_show_list()
	get_viewport().set_input_as_handled()


## The stage: the room, the people in it, and a little more light on whoever is speaking, and on you.
class _Stage extends Control:
	var evening: Dictionary = {}
	var you := ""
	var speaker := ""
	var lights := 1.0
	var _t := 0.0
	var _l := 1.0

	func _process(delta: float) -> void:
		_t += delta
		_l = lerpf(_l, lights, minf(1.0, delta * 2.0))
		queue_redraw()

	func _draw() -> void:
		if evening.is_empty():
			return
		var places: Dictionary = Sets.paint(self, String(evening["set"]), size, _t)
		for who in places:
			var p: Array = places[who]     # [x, foot, facing left, seated]
			var x: float = p[0]
			var foot: float = p[1]
			var person: Dictionary = Evenings.person(evening, who)
			if person.get("look", {}).is_empty():
				continue
			var talking: bool = who == speaker
			var hop := absf(sin(_t * 9.0)) * 1.6 if talking else 0.0
			if who == you:
				draw_circle(Vector2(x, foot - 20.0), 44.0, Color(1.0, 0.86, 0.55, 0.07))
				draw_circle(Vector2(x, foot - 20.0), 30.0, Color(1.0, 0.86, 0.55, 0.09))
			draw_circle(Vector2(x, foot), 13.0, Color(0, 0, 0, 0.18))
			draw_set_transform(Vector2(x, foot - hop), 0.0, Vector2(-1.0 if p[2] else 1.0, 0.86 if p[3] else 1.0))
			var on: bool = who == you or talking or speaker == ""
			draw_texture_rect(Pixel.character_frames(person["look"])[0], Rect2(-32, -62, 64, 64), false, Color(1, 1, 1) if on else Color(0.68, 0.66, 0.74))
			draw_set_transform(Vector2.ZERO)
		Sets.front(self, String(evening["set"]), size, _t)
		for who in places:
			if evening["chairs"].has(who) or who == speaker:
				var name_ := "you" if who == you else String(Evenings.person(evening, who)["name"])
				draw_string_outline(ThemeDB.fallback_font, Vector2(places[who][0] - 60.0, places[who][1] + 14.0), name_, HORIZONTAL_ALIGNMENT_CENTER, 120, 7, 3, Color(0, 0, 0, 0.6))
				draw_string(ThemeDB.fallback_font, Vector2(places[who][0] - 60.0, places[who][1] + 14.0), name_, HORIZONTAL_ALIGNMENT_CENTER, 120, 7, Color(1.0, 0.86, 0.55) if who == you else Color(1, 1, 1, 0.7))
		if _l < 0.99:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05, (1.0 - _l) * 0.9))
