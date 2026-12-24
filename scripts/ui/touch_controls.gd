extends CanvasLayer
## Android MVP: on-screen controls for playing without a controller. A d-pad on the left; on the
## right A (interact), B (back) and Y (journal), the same letters as on a pad. They press the same input
## actions the keyboard and the pad do, so nothing else needs to know about them. They show only
## on a touchscreen, and hide while a controller is connected or being used.

const R := 17.0
var buttons: Array = []
var _root: Node2D


func _ready() -> void:
	layer = 20
	_root = Node2D.new()
	add_child(_root)
	var vp := Vector2(640, 360)
	# The d-pad, bottom left.
	var c := Vector2(70, vp.y - 70)
	_add("move_up", c + Vector2(0, -R * 1.75), "^")
	_add("move_down", c + Vector2(0, R * 1.75), "v")
	_add("move_left", c + Vector2(-R * 1.75, 0), "<")
	_add("move_right", c + Vector2(R * 1.75, 0), ">")
	# The face buttons, bottom right.
	var f := Vector2(vp.x - 80, vp.y - 70)
	_add("interact", f + Vector2(R * 1.9, 0), "A")
	_add("ui_close", f + Vector2(0, R * 1.9), "B")
	_add("journal", f + Vector2(0, -R * 1.9), "Y")
	_refresh()
	Input.joy_connection_changed.connect(func(_d, _c): _refresh())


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
func _refresh() -> void:
	visible = Game.running and load("res://scripts/systems/input_mode.gd").show_touch()


var _check := 0.0


func _process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 0.5
		_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventScreenTouch:
		_refresh()
