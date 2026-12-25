extends CanvasLayer
## Android MVP: on-screen controls for playing without a controller. A d-pad on the left; on the
## right A (interact), B (back) and Y (journal), the same letters as on a pad. They press the same input
## actions the keyboard and the pad do, so nothing else needs to know about them. They show only
## on a touchscreen, and hide while a controller is connected or being used.

const InputMode = preload("res://scripts/systems/input_mode.gd")
const ScreenFit = preload("res://scripts/systems/screen_fit.gd")

signal layout_wanted(on: bool)   # the HUD makes room for the buttons

const R := 17.0
const GAP := R * 1.75    # d-pad arms
const FACE := R * 1.9    # A, B and Y from their middle
## action, letter, which corner (0 bottom left, 1 bottom right), offset from that corner's middle
const BUTTONS := [
	["move_up", "^", 0, Vector2(0, -GAP)], ["move_down", "v", 0, Vector2(0, GAP)],
	["move_left", "<", 0, Vector2(-GAP, 0)], ["move_right", ">", 0, Vector2(GAP, 0)],
	["interact", "A", 1, Vector2(FACE, 0)], ["ui_close", "B", 1, Vector2(0, FACE)],
	["journal", "Y", 1, Vector2(0, -FACE)],
]
var buttons: Array = []
var _root: Node2D


func _ready() -> void:
	layer = 20
	_root = Node2D.new()
	add_child(_root)
	for spec in BUTTONS:
		_add(spec[0], Vector2.ZERO, spec[1])
	_layout()
	get_viewport().size_changed.connect(_layout)
	_refresh()
	Input.joy_connection_changed.connect(func(_d, _c): _refresh())


## Day 234: into the corners of whatever screen this is, clear of the camera cut-out.
func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var inset := ScreenFit.insets(get_viewport())
	var mid := [Vector2(70 + inset.x, vp.y - 66), Vector2(vp.x - 80 - inset.y, vp.y - 66)]
	for i in BUTTONS.size():
		buttons[i].position = mid[BUTTONS[i][2]] + BUTTONS[i][3] - Vector2(R, R)


func _add(action: String, center: Vector2, glyph: String) -> void:
	var b := TouchScreenButton.new()
	b.texture_normal = _disc(Color(1, 1, 1, 0.16))
	b.texture_pressed = _disc(Color(1, 0.9, 0.6, 0.45))
	b.action = action
	b.passby_press = action.begins_with("move_")   # slide a thumb across the d-pad
	b.position = center - Vector2(R, R)
	b.name = action
	var l := Label.new()
	l.text = glyph
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	l.size = Vector2(R * 2, R * 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	_root.add_child(b)
	buttons.append(b)


static var _discs := {}


static func _disc(col: Color) -> ImageTexture:
	var key := col.to_html()
	if _discs.has(key):
		return _discs[key]
	var n := int(R * 2)
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in n:
		for x in n:
			var d := Vector2(x + 0.5 - R, y + 0.5 - R).length()
			if d < R - 1.0:
				img.set_pixel(x, y, col)
			elif d < R:
				img.set_pixel(x, y, Color(1, 1, 1, col.a + 0.2))
	_discs[key] = ImageTexture.create_from_image(img)
	return _discs[key]


## Hidden on the title screen (you tap its buttons), and whenever a controller is in use.
## Hidden behind menus too, which you tap directly, but not in the café shift or a demon fight.
func _refresh() -> void:
	var in_level := not get_tree().get_nodes_in_group("art_level").is_empty()
	var on: bool = (Game.running or in_level) and InputMode.show_touch()   # day 246: a past life's exhibition, from the title
	visible = on and (Game.ui_lock == 0 or in_level)
	layout_wanted.emit(on)


var _check := 0.0


func _process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 0.15
		_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventScreenTouch:
		_refresh()
	# Day 234: Android also sends each touch as a mouse click. Over one of these buttons that
	# click must not reach what's underneath (it turned the stat hub's pages, and in the café
	# shift it pressed the action button whenever you moved).
	if visible and event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION and over_button(event.position):
		get_viewport().set_input_as_handled()


func over_button(p: Vector2) -> bool:
	for b in buttons:
		if p.distance_to(b.position + Vector2(R, R)) <= R + 2.0:
			return true
	return false
