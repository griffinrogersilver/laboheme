extends "res://scripts/ui/modal.gd"
## Day 241: choose one of your works: to give away, to pay for supper with, to send before a jury.
##   picker.open_for("Give Theo…", "Which one?", works, func(w): ..., func(w): return "what it means")
## Whoever opens it supplies the list, what each choice would mean, and what to do with the answer.

const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const Making = preload("res://scripts/systems/making.gd")

const NOTE := 230.0

var _pick: Callable
var _note_for: Callable
var _side: VBoxContainer
var _chosen: Dictionary = {}
var _word := "This one"


func _panel_size() -> Vector2:
	return Vector2(560, 250)


func open_for(head: String, text: String, works: Array, on_pick: Callable, note_for: Callable = Callable(), word: String = "This one") -> void:
	if works.is_empty():
		return
	_pick = on_pick
	_note_for = note_for
	_word = word
	open_modal()
	UiKit.clear(body)
	body.add_child(UiKit.label(head, 12, UiKit.GOLD))
	body.add_child(UiKit.wrap_label(text, 8, 540))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(296, 200)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	row.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	_side = VBoxContainer.new()
	_side.custom_minimum_size = Vector2(NOTE, 0)
	_side.add_theme_constant_override("separation", 4)
	row.add_child(_side)
	for w in works:
		var work: Dictionary = w
		var th := Thumbs.new()
		th.setup(work)
		th.looked_at.connect(func(): _look(work))
		th.pressed.connect(_choose)
		grid.add_child(th)
	_look(works[0])


func _look(w: Dictionary) -> void:
	_chosen = w
	UiKit.clear(_side)
	_side.add_child(UiKit.wrap_label("“%s”" % w.get("title", ""), 11, NOTE))
	_side.add_child(_dim("%s, quality %d" % [String(w.get("type", "")).capitalize(), int(w.get("quality", 0))]))
	var how := Making.caption(w)
	if how != "":
		_side.add_child(_dim(how))
	if _note_for.is_valid():
		_side.add_child(UiKit.wrap_label(String(_note_for.call(w)), 8, NOTE))
	_side.add_child(UiKit.button(_word, _choose, 9))
	_side.add_child(UiKit.button("None of them", close_modal, 8))


func _dim(s: String) -> Label:
	var l := UiKit.wrap_label(s, 7, NOTE)
	l.add_theme_color_override("font_color", UiKit.DIM)
	return l


func _choose() -> void:
	if _chosen.is_empty():
		return
	var w := _chosen
	_chosen = {}
	close_modal()
	_pick.call(w)
