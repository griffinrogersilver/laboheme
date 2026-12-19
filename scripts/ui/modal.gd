extends Control
## Base for modal overlays. While any modal is open, time and movement are paused.

const UiKit = preload("res://scripts/ui/ui_kit.gd")

var is_open := false
var panel: PanelContainer
var body: VBoxContainer
var dim_alpha := 0.45


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, dim_alpha)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	panel = UiKit.centered_panel(_panel_size())
	add_child(panel)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	panel.add_child(body)
	visible = false


func _panel_size() -> Vector2:
	return Vector2(300, 120)


func open_modal() -> void:
	if not is_open:
		is_open = true
		Game.ui_lock += 1
	visible = true
	move_to_front()
	_focus_first.call_deferred()


## Gives keyboard/gamepad focus to the first enabled button, so menus work without a mouse.
func _focus_first() -> void:
	var stack: Array = [self]
	while not stack.is_empty():
		var n = stack.pop_front()
		if n is BaseButton and n.is_visible_in_tree() and not n.disabled:
			n.grab_focus()
			return
		stack.append_array(n.get_children())


func close_modal() -> void:
	if is_open:
		is_open = false
		Game.ui_lock = maxi(0, Game.ui_lock - 1)
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_close"):
		close_modal()
		get_viewport().set_input_as_handled()
