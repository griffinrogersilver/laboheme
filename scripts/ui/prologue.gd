extends Control
## Day 248: how it begins. A flea market in 1971, something in a frame that nobody can make out any
## more, and three ways to find out whose it was. And, an hour into that life, the same frame again
## with the glass clean, and what you've just made in it (data/prologue.json).

signal chosen(life: String)      # "" for somebody else: the whole list
signal closed                    # back to the life you were in

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const PATH := "res://data/prologue.json"
const TEXT_W := 520.0
const PANEL := 104.0        # the part of the screen that says something
const SAY := Color(1.0, 0.93, 0.8)
const DIM := Color(0.68, 0.62, 0.55)

var is_open := false
var stage := ""             # market, wipe, cafe, three, clock, reveal
var _wipes := 0
var _work: Dictionary = {}
var _picked := ""
var _scene: Control
var _body: VBoxContainer
var _skip: Button
static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false


func _open() -> void:
	if not is_open:
		is_open = true
		Game.ui_lock += 1
	visible = true
	move_to_front()
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var back := ColorRect.new()
	back.color = Color(0.05, 0.04, 0.06)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_scene = _Scene.new()
	_scene.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_scene.offset_bottom = size.y - PANEL
	_scene.clip_contents = true
	add_child(_scene)
	var hold := CenterContainer.new()
	hold.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hold.offset_top = 4.0 - PANEL
	add_child(hold)
	_body = VBoxContainer.new()
	_body.custom_minimum_size = Vector2(TEXT_W, PANEL - 12.0)
	_body.add_theme_constant_override("separation", 5)
	hold.add_child(_body)


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	Game.ui_lock = maxi(0, Game.ui_lock - 1)


func begin() -> void:
	_open()
	_wipes = 0
	_picked = ""
	_skip = UiKit.button(String(cfg()["skip"]), func(): _choose(""), 7)
	_skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_skip.offset_left = -66
	_skip.offset_right = -8
	_skip.offset_top = 6
	_skip.offset_bottom = 22
	_skip.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skip.focus_mode = Control.FOCUS_NONE       # never where a stray press can find it; B or Esc does the same
	add_child(_skip)
	Audio.play_theme("1971")
	_go("market")


func _say(lines: Array) -> void:
	UiKit.clear(_body)
	for l in lines:
		var lab := UiKit.wrap_label(String(l[0]), int(l[1]), TEXT_W)
		lab.add_theme_color_override("font_color", l[2])
		_body.add_child(lab)


func _button(word: String, cb: Callable) -> void:
	var b := UiKit.button(word, cb, 9)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_body.add_child(b)
	b.grab_focus.call_deferred()


func _go(to: String) -> void:
	stage = to
	_scene.show_stage(to)
	var c: Dictionary = cfg().get(to, {})
	match to:
		"market":
			_say([[c["place"], 8, DIM], [c["text"], 10, SAY]])
			_button(String(c["go"]), func():
				Audio.play_sfx("coin")
				_say([[c["dealer"], 10, SAY]])
				_scene.taken = true
				_button(String(c["pay"]), func(): _go("wipe")))
		"wipe":
			_say([[c["text"], 10, SAY]])
			_button(String(c["go"]), _wipe)
		"cafe":
			FirstSteps.frame = true      # it's been seen: an hour into the life there's something in it
			_say([[c["text"], 10, SAY]])
			_button(String(c["give"]), func():
				_scene.shaken = true
				Audio.play_sfx("page")
				_say([[c["more"], 10, SAY]])
				_button(String(c["go"]), func(): _go("three")))
		"three":
			_say([[c["text"], 9, SAY]])
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			_body.add_child(row)
			for it in c["items"]:
				var life := String(it["life"])
				var i: int = (c["items"] as Array).find(it)
				var b := UiKit.button(String(it["head"]), func(): _choose(life), 9)
				b.focus_entered.connect(func(): _look_at(i))
				b.mouse_entered.connect(func(): _look_at(i))
				row.add_child(b)
			var other := UiKit.button(String(c["other"]), func(): _choose(""), 7)
			other.focus_entered.connect(func(): _look_at(-1))
			row.add_child(other)
			var what := UiKit.wrap_label("", 8, TEXT_W)
			what.name = "what"
			what.add_theme_color_override("font_color", Color(0.86, 0.78, 0.62))
			_body.add_child(what)
			row.get_child(0).grab_focus.call_deferred()
		"clock":
			_say([[c["text"], 10, SAY]])
			_button(String(c["go"]), func():
				var who: Array = c["who"].get(_picked, ["", ""])
				_scene.turn_back()
				Audio.play_theme(String(Data.characters.get(_picked, {}).get("era", "1887")))
				_say([[who[0], 13, UiKit.GOLD], [who[1], 10, SAY]])
				_button(String(c["begin"]), func(): _leave_for(_picked)))


func _look_at(i: int) -> void:
	_scene.looking = i
	var what := _body.get_node_or_null("what") as Label
	if what != null:
		var items: Array = cfg()["three"]["items"]
		what.text = String(items[i]["text"]) if i >= 0 else String(cfg()["three"]["other_text"])


func _wipe() -> void:
	var c: Dictionary = cfg()["wipe"]
	var found: Array = c["found"]
	_scene.wipe(_wipes)
	Audio.play_sfx("page")
	_wipes += 1
	_say([[String(found[mini(_wipes, found.size()) - 1]), 10, SAY]])
	if _wipes >= found.size():
		_button(String(c["done"]), func(): _go("cafe"))
	else:
		_button(String(c["go"]), _wipe)


func _choose(life: String) -> void:
	if life == "":
		_leave_for("")
		return
	_picked = life
	_scene.year = int(String(Data.characters.get(life, {}).get("era", "1887")))
	_go("clock")


func _leave_for(life: String) -> void:
	close()
	chosen.emit(life)


# --- an hour into the life ---------------------------------------------------------------------------------

## `w`: the first thing made. A chapter has no work yet, so it brings {type, title, text, era}.
func reveal(w: Dictionary) -> void:
	_work = w
	_open()
	stage = "reveal"
	var c: Dictionary = cfg()["reveal"]
	var type := String(w.get("type", "painting"))
	var year := String(w.get("era", Game.era_id))
	var late := year == "1971"      # there's nowhere to go back to
	var mine := String(c["bought" if w.has("bought") else ("yours" if type == "painting" else "yours_paper")])
	for k in ["title", "artist", "year"]:
		mine = mine.replace("{%s}" % k, year if k == "year" else String(w.get(k, "")))
	_scene.show_stage("reveal")
	_scene.set_work(w)
	Audio.play_theme("1971")
	_say([[c["place_1971" if late else "place"], 8, DIM], [c["painting" if type == "painting" else ("song" if type == "song" else "paper")], 10, SAY]])
	_button(String(c["look"]), func():
		_scene.clean = true
		if type == "song" and w.get("how", {}).has("lines"):
			Audio.play_tune(w["how"]["lines"], String(w["how"].get("risk", "own")), year)
		else:
			Audio.play_sfx("levelup")
		_say([[mine, 11, SAY]])
		_button(String(c["on"]), func():
			_say([[c["so_far"], 9, SAY], [c["closing"], 13, UiKit.GOLD]])
			_button(String(c["go_1971" if late else "go"]).replace("{year}", year), _back)))


func _back() -> void:
	close()
	Audio.stop_tune()
	Audio.play_theme(Game.era_id)
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not event.is_action_pressed("ui_close"):
		return
	if stage == "reveal":
		_back()
	else:
		_choose("")
	get_viewport().set_input_as_handled()


## The upper part of the screen: the stall, the frame close to, the café, the counter, the clock.
class _Scene extends Control:
	const Paint = preload("res://scripts/art/prologue_sets.gd")
	const Pics = preload("res://scripts/ui/work_thumb.gd")
	const Tunes = preload("res://scripts/systems/tunes.gd")
	var stage := ""
	var taken := false
	var shaken := false
	var looking := 0
	var year := 1887
	var clean := false
	var _t := 0.0
	var _turned := -1.0            # seconds since the clock began to go back
	var _wiped: Array = []         # [band, how far along]
	var _under: Texture2D = null
	var _page: Array = []
	var _title := ""
	var _notes: Array = []
	var _fade := 0.0

	func show_stage(to: String) -> void:
		stage = to
		_turned = -1.0

	func wipe(band: int) -> void:
		_wiped.append([band, 0.0])

	func turn_back() -> void:
		_turned = 0.0

	func set_work(w: Dictionary) -> void:
		clean = false
		_fade = 0.0
		_under = Pics.picture(w)
		_page = w.get("text", [])
		_title = String(w.get("title", ""))
		_notes = Tunes.notes(w.get("how", {}).get("lines", [[_title]]), String(w.get("how", {}).get("risk", "own"))) if String(w.get("type", "")) == "song" else []

	func _process(delta: float) -> void:
		_t += delta
		if _turned >= 0.0:
			_turned += delta
		for b in _wiped:
			b[1] = minf(1.0, b[1] + delta * 2.2)
		if clean:
			_fade = minf(1.0, _fade + delta * 0.55)
		queue_redraw()

	func _draw() -> void:
		match stage:
			"market": Paint.market(self, size, _t, taken)
			"wipe":
				Paint.table(self, size)
				Paint.frame(self, Paint.frame_rect(size), _wiped, _t)
			"cafe": Paint.cafe(self, size, _t, true, shaken)
			"three": Paint.three(self, size, _t, looking)
			"clock": Paint.clock(self, size, _t, _turned, year)
			"reveal":
				Paint.cafe(self, size, _t, false, false)
				draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05, 0.5))
				Paint.revealed(self, Paint.frame_rect(size), _under, _title, _page, _notes, _fade, _t)
