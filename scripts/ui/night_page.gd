extends "res://scripts/ui/modal.gd"
## Day 250: the page at bedtime, and "the story so far" (systems/bedtime.gd). Three lines, large, and A.

const Kit = preload("res://scripts/ui/paper_kit.gd")
const Bedtime = preload("res://scripts/systems/bedtime.gd")
const WIDE := 420.0

signal closed


func _panel_size() -> Vector2:
	return Vector2(WIDE + 34, 120)


func _ready() -> void:
	dim_alpha = 0.75
	super._ready()
	panel.add_theme_stylebox_override("panel", Kit.sheet(16))
	panel.theme = Kit.theme()
	body.add_theme_constant_override("separation", 6)


func show_page(p: Dictionary) -> void:
	UiKit.clear(body)
	open_modal()
	body.add_child(Kit.words(String(p["title"]), Kit.TITLE))
	body.add_child(Kit.rule(WIDE))
	for l in p["lines"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var k := Kit.words(String(l[0]), Kit.SMALL, Kit.RED)
		k.custom_minimum_size.x = 64
		k.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		row.add_child(k)
		row.add_child(Kit.words(String(l[1]), Kit.BODY + 1, Kit.INK, WIDE - 74.0))
		body.add_child(row)
	body.add_child(Kit.gap(2))
	var b := Button.new()
	b.text = "Good morning" if p["title"] != "The story so far" else "Go on"
	b.custom_minimum_size = Vector2(130, 25)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_stylebox_override("normal", load("res://scripts/ui/ledger.gd")._edge())
	b.pressed.connect(_done)
	body.add_child(b)
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	b.grab_focus.call_deferred()


func _done() -> void:
	close_modal()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if is_open and on_top() and event.is_action_pressed("ui_close"):
		_done()
		get_viewport().set_input_as_handled()
