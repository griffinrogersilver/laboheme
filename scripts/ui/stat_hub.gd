extends Control
## Day 96: the stat hub in the lower-left corner, in the spirit of the console Sims' corner
## dial: one page at a time — Needs, Mood, Skills, Career, People, Money — cycled with H,
## the X button, or the arrows. Pages come from stat_pages.gd; this file only draws them.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Pages = preload("res://scripts/ui/stat_pages.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")

const SIZE := Vector2(150, 84)
const ROW_H := 12
const BAR_W := 56

var page := 0
var _title: Label
var _labels: Array = []
var _texts: Array = []
var _rows: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	anchor_left = 0.0
	anchor_right = 0.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = 4
	offset_right = 4 + SIZE.x
	offset_top = -SIZE.y - 14
	offset_bottom = -14
	_title = UiKit.label("", 8, UiKit.GOLD)
	_title.position = Vector2(26, 1)
	add_child(_title)
	for i in Pages.MAX_ROWS:
		var l := UiKit.label("", 7)
		l.position = Vector2(6, 16 + i * ROW_H)
		add_child(l)
		_labels.append(l)
		var t := UiKit.label("", 7, UiKit.DIM)
		t.position = Vector2(SIZE.x - BAR_W - 6, 16 + i * ROW_H)
		add_child(t)
		_texts.append(t)
	gui_input.connect(_on_gui_input)
	Events.stats_changed.connect(refresh)
	Events.time_changed.connect(refresh)
	refresh()


func cycle(step: int = 1) -> void:
	page = posmod(page + step, Pages.PAGES.size())
	refresh()


func page_id() -> String:
	return Pages.PAGES[page]


func _unhandled_input(event: InputEvent) -> void:
	if Game.running and Game.ui_lock == 0 and InputMap.has_action("stat_hub") and event.is_action_pressed("stat_hub"):
		cycle(1)
		get_viewport().set_input_as_handled()


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		cycle(-1 if event.position.x < SIZE.x / 2.0 else 1)
		accept_event()


func refresh() -> void:
	_rows = Pages.rows(page_id())
	_title.text = Pages.TITLES[page_id()]
	for i in Pages.MAX_ROWS:
		var has := i < _rows.size()
		_labels[i].text = _rows[i]["label"] if has else ""
		var bar: float = _rows[i]["bar"] if has else -1.0
		_texts[i].text = _rows[i]["text"] if has and bar < 0.0 else ""
		if has:
			_texts[i].add_theme_color_override("font_color", _rows[i]["color"] if bar < 0.0 else UiKit.DIM)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), UiKit.BG)
	draw_rect(Rect2(Vector2.ZERO, SIZE), UiKit.GOLD, false, 1.0)
	# mood medallion
	var m := Needs.mood() / 100.0
	var c := Vector2(13, 8)
	draw_circle(c, 6.0, Pages.BAD.lerp(Pages.GOOD, m))
	draw_arc(c, 6.0, 0, TAU, 16, UiKit.GOLD, 1.0)
	# arrows and page dots
	_arrow(Vector2(SIZE.x - 40, 8), -1)
	_arrow(Vector2(SIZE.x - 8, 8), 1)
	for i in Pages.PAGES.size():
		var p := Vector2(SIZE.x - 34 + i * 4.5, 8)
		draw_circle(p, 1.5 if i == page else 1.0, UiKit.GOLD if i == page else UiKit.DIM)
	draw_line(Vector2(4, 14), Vector2(SIZE.x - 4, 14), UiKit.GOLD.darkened(0.4), 1.0)
	for i in _rows.size():
		var bar: float = _rows[i]["bar"]
		if bar < 0.0:
			continue
		var r := Rect2(SIZE.x - BAR_W - 6, 19 + i * ROW_H, BAR_W, 6)
		draw_rect(r, Color(0, 0, 0, 0.5))
		draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(bar, 0.0, 1.0), r.size.y)), _rows[i]["color"])
		draw_rect(r, UiKit.DIM.darkened(0.3), false, 1.0)


func _arrow(at: Vector2, dir: int) -> void:
	var pts := PackedVector2Array([at + Vector2(-2 * dir, -3), at + Vector2(2 * dir, 0), at + Vector2(-2 * dir, 3)])
	draw_colored_polygon(pts, UiKit.GOLD)
