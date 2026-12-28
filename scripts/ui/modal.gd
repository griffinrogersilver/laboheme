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
	var b := UiKit.first_button(self)
	if b != null:
		b.grab_focus()


# --- day 250: a pad always has something to press ---------------------------------------------------------
# A screen that rebuilds itself after a choice used to forget where you were, and with a controller that
# left nothing to press but B. The place is kept here, for every screen: after a rebuild the same row is
# chosen again, or its neighbour, and whatever scrolls follows you.

var _row := 0              # which button you were on, counted from the top


func _process(delta: float) -> void:
	if is_open and visible:
		keep_place()
		_scroll_with_stick(delta)


func keep_place() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f != null and f.is_visible_in_tree():
		if is_ancestor_of(f):
			var i := buttons().find(f)
			if i >= 0:
				_row = i
				_follow(f)
		elif on_top() and _covers(f):
			f.release_focus()      # something underneath still had it
		return
	if not on_top():
		return
	var all := buttons()
	var near := clampi(_row, 0, maxi(0, all.size() - 1))      # the list may have got shorter
	for d in all.size():
		for i in [near + d, near - d]:
			if i >= 0 and i < all.size() and not all[i].disabled and all[i].focus_mode != Control.FOCUS_NONE:
				all[i].grab_focus()
				return


func buttons() -> Array:
	return find_children("*", "BaseButton", true, false).filter(func(b): return b.is_visible_in_tree())


## Is anything open over this one?
func on_top() -> bool:
	for c in get_parent().get_children().slice(get_index() + 1):
		if c is Control and c.visible and c.mouse_filter == Control.MOUSE_FILTER_STOP:
			return false
	return true


func _covers(f: Control) -> bool:
	var top: Node = f
	while top != null and top.get_parent() != get_parent():
		top = top.get_parent()
	return top != null and top.get_index() < get_index()


func _follow(f: Control) -> void:
	var p := f.get_parent()
	while p != null and p != self:
		if p is ScrollContainer and not p.follow_focus:
			p.follow_focus = true
			p.ensure_control_visible(f)
		p = p.get_parent()


## Long words with nothing to choose in them: the right stick turns the page.
func _scroll_with_stick(delta: float) -> void:
	var y := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if absf(y) < 0.25 or not on_top():
		return
	for s in find_children("*", "ScrollContainer", true, false):
		if s.is_visible_in_tree() and s.get_v_scroll_bar().max_value > s.size.y:
			s.scroll_vertical += int(y * 260.0 * delta)


func close_modal() -> void:
	if is_open:
		is_open = false
		Game.ui_lock = maxi(0, Game.ui_lock - 1)
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_close"):
		close_modal()
		get_viewport().set_input_as_handled()
