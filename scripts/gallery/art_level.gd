extends Control
## Day 206: base for one Gallery level. A level is a short game drawn at 640x360 with _draw.
## This file owns the frame around every level: the intro card, the clock, the end card with
## the story of the work, the best score, and leaving with Esc. A level only overrides the
## _setup / _step / _draw_level / _progress / _done hooks, and its rules run through step()
## so tests can play a level headless without input or a window.

signal left(score: int)
signal encore_requested(hard: int)   # day 206: play again, harder, after a good score

const Gallery = preload("res://scripts/systems/gallery.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const W := 640.0
const H := 360.0
const PAPER := Color(1.0, 0.93, 0.8)
const GOLD := Color(0.86, 0.68, 0.36)
const DIM := Color(0.62, 0.56, 0.5)

var work: Dictionary = {}
var state := "intro"          # intro → play → end
var time_left := 90.0
var t := 0.0                  # seconds of play
var score := 0
var new_best := false
var hard := 0                 # encore rounds: each one gives a quarter less time
const ENCORE_SCORE := 80
const MAX_HARD := 2
var rng := RandomNumberGenerator.new()
var _pointer := Vector2(-1, -1)   # mouse position while dragging, or (-1,-1)
var keep_record := true       # day 210: the café shift uses this frame too, without Gallery records
var back_to := "the Gallery"  # what the end card says you go back to
var _pointer_down := false


func setup(w: Dictionary, seed_value: int = 0, hard_level: int = 0) -> void:
	work = w
	hard = hard_level
	time_left = float(w.get("seconds", 90))
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	_setup()
	if _has_encore():
		time_left *= pow(0.75, hard)


func can_encore() -> bool:
	return _has_encore() and state == "end" and score >= ENCORE_SCORE and hard < MAX_HARD


## Levels whose length is the music or the river itself have no encore.
func _has_encore() -> bool:
	return true


func _ready() -> void:
	# Day 234: a level is always 640x360. On a wider or taller screen it sits in the middle with
	# black round it, instead of in the corner.
	add_to_group("art_level")
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -W / 2.0
	offset_right = W / 2.0
	offset_top = -H / 2.0
	offset_bottom = H / 2.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	grab_focus.call_deferred()


func begin() -> void:
	if state == "intro":
		state = "play"
		if work.has("music") and is_inside_tree():
			Audio.play_theme(String(work["music"]))   # the era's tune under the level


func _process(delta: float) -> void:
	if state == "play":
		var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		var act := Input.is_action_pressed("interact") or _pointer_down
		if dir == Vector2.ZERO and _pointer_down:
			dir = pointer_dir()
		step(delta, dir, act)
	queue_redraw()


## One tick of play: `dir` is the stick or keys, `act` is the action button held.
func step(delta: float, dir: Vector2, act: bool) -> void:
	if state != "play":
		return
	t += delta
	time_left -= delta
	var before := _progress()
	_step(delta, dir, act)
	if _progress() > before:
		_sfx("click")   # a small tick whenever the score rises
	if time_left <= 0.0 or _done():
		finish()


func finish() -> void:
	if state == "end":
		return
	state = "end"
	score = clampi(int(round(_progress() * 100.0)), 0, 100)
	_sfx("levelup" if score >= 60 else "page")
	if keep_record:
		new_best = Gallery.record(String(work.get("id", "")), score)


func _sfx(name: String) -> void:
	if is_inside_tree():
		Audio.play_sfx(name)


func leave() -> void:
	left.emit(score)
	queue_free()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer_down = event.pressed
		_pointer = event.position
		if event.pressed and state != "play":
			_advance()
		accept_event()
	elif event is InputEventMouseMotion:
		_pointer = event.position
		_on_pointer(event.position, _pointer_down)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_close"):
		if state == "play":
			finish()
		else:
			leave()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if state != "play":
			_advance()
			get_viewport().set_input_as_handled()


func _advance() -> void:
	if state == "intro":
		begin()
	elif state == "end":
		if can_encore():
			encore_requested.emit(hard + 1)
			queue_free()
		else:
			leave()


func _draw() -> void:
	draw_rect(Rect2(-W, -H, W * 3.0, H * 3.0), Color(0, 0, 0))
	draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.05, 0.07))   # nothing behind a level shows through
	_draw_level()
	for r in [Rect2(-W, -H, W, H * 3.0), Rect2(W, -H, W, H * 3.0), Rect2(0, -H, W, H), Rect2(0, H, W, H)]:
		draw_rect(r, Color(0, 0, 0))   # and nothing drawn off the edge shows outside it
	var font := get_theme_default_font()
	if state == "play":
		draw_rect(Rect2(0, 0, W, 16), Color(0, 0, 0, 0.45))
		draw_string(font, Vector2(6, 12), String(work.get("title", "")) + ("  · encore %d" % hard if hard > 0 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)
		var info := "%d%%   %d s   %s ends" % [int(_progress() * 100.0), ceili(maxf(time_left, 0.0)), InputMode.back_key()]
		draw_string(font, Vector2(6, 12), info, HORIZONTAL_ALIGNMENT_RIGHT, W - 12, 9, GOLD)
	elif state == "intro":
		_card(font, String(work.get("title", "")),
			"%s · %s · %s" % [work.get("artist", ""), work.get("year", ""), work.get("kind", "")],
			"%s\n\n%s" % [work.get("blurb", ""), work.get("how", "")], "%s — begin    %s — back" % [InputMode.go_key(), InputMode.back_key()])
	else:
		var best := Gallery.best(String(work.get("id", ""))) if keep_record else -1
		var head := "%d%%%s" % [score, "  — a new best" if new_best else ("   (best %d%%)" % best if best >= 0 else "")]
		var foot := ("%s — encore, with less time    %s — back to %s" % [InputMode.go_key(), InputMode.back_key(), back_to]) if can_encore() else ("%s — back to %s" % [InputMode.go_key(), back_to])
		var title := String(work.get("title", "")) + ("  · encore %d" % hard if hard > 0 else "")
		_card(font, title, head, String(work.get("about", "")), foot)


func _card(font: Font, title: String, sub: String, text: String, foot: String) -> void:
	var r := Rect2(70, 60, 500, 220)
	draw_rect(r, Color(0.12, 0.09, 0.11, 0.94))
	draw_rect(r, GOLD, false, 1.0)
	draw_string(font, Vector2(r.position.x, r.position.y + 28), title, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 16, GOLD)
	draw_string(font, Vector2(r.position.x, r.position.y + 46), sub, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 8, DIM)
	draw_multiline_string(font, Vector2(r.position.x + 18, r.position.y + 70), text, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 36, 8, -1, PAPER)
	draw_string(font, Vector2(r.position.x, r.end.y - 10), foot, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 8, GOLD)


# --- hooks for each level -------------------------------------------------------------

func _setup() -> void:
	pass


func _step(_delta: float, _dir: Vector2, _act: bool) -> void:
	pass


## 0..1, shown as a percentage and kept as the score.
func _progress() -> float:
	return 0.0


func _done() -> bool:
	return false


func _draw_level() -> void:
	pass


func _on_pointer(_pos: Vector2, _down: bool) -> void:
	pass


## Day 209: hold the mouse button and the player walks toward the pointer, in every level
## with a walking figure (`me`, `boat` or `me_x`). Levels that use the pointer themselves
## (painting, placing) override _on_pointer instead.
func pointer_dir() -> Vector2:
	var at = null
	for prop in ["me", "boat"]:
		if get(prop) is Vector2:
			at = get(prop)
	if at == null and get("me_x") is float:
		at = Vector2(float(get("me_x")), _pointer.y)
	if at == null:
		return Vector2.ZERO
	var d: Vector2 = _pointer - (at as Vector2)
	return Vector2.ZERO if d.length() < 4.0 else d.limit_length(24.0) / 24.0


## A simple player for tests and the smoke run: returns [dir, act] for the next tick.
func autopilot() -> Array:
	return [Vector2.ZERO, false]
