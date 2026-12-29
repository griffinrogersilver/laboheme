extends HBoxContainer
## Under the clock: stop, slower, the name of the speed, faster (systems/pace.gd). For a mouse or a finger; on a pad
## it's LB and RB, with Back to stop, and the strip says so.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Pace = preload("res://scripts/systems/pace.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const SIZE := Vector2(128, 19)
const THUMB := Vector2(176, 32)      # bigger on a touchscreen

var _stop: Button
var _down: Button
var _up: Button
var _name: Label
var _mode := ""


func _ready() -> void:
	anchor_left = 1.0
	anchor_right = 1.0
	offset_left = -SIZE.x - 4
	offset_right = -4
	offset_top = 71
	offset_bottom = 71 + SIZE.y
	add_theme_constant_override("separation", 1)
	_stop = _button(Pace.toggle)
	_down = _button(Pace.step.bind(-1))
	_name = UiKit.label("", 9, UiKit.INK)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_name)
	_up = _button(Pace.step.bind(1))
	Events.stats_changed.connect(refresh)
	refresh()


func _button(cb: Callable) -> Button:
	var b := UiKit.button("", cb, 8)
	b.focus_mode = Control.FOCUS_NONE      # the pad has its own buttons for this
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(b)
	return b


func _process(_d: float) -> void:
	if _mode != InputMode.mode:
		refresh()


func refresh() -> void:
	_mode = InputMode.mode
	var big := _mode == "touch"
	var room := THUMB if big else SIZE
	offset_left = -room.x - 4
	offset_bottom = 71 + room.y
	for b in [_stop, _down, _up]:
		b.custom_minimum_size = Vector2(40 if big else 24, room.y)
	var pad := _mode == "pad"
	_stop.text = "▶" if Pace.paused() else "❚❚"
	_down.text = "LB" if pad else "−"
	_up.text = "RB" if pad else "+"
	_down.disabled = Pace.at() == 0
	_up.disabled = Pace.at() == Pace.ALL.size() - 1
	_name.text = Pace.name_of()
	_name.add_theme_color_override("font_color", UiKit.GOLD if Pace.paused() else UiKit.INK)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiKit.BG)
