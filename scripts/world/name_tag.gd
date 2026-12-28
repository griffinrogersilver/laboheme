extends RefCounted
## Name tags over the world (polish, day 81). One place for how labels look: change a colour,
## size or offset here and every character and building tag follows.
##   person  — a character's name, centred just below their feet (clear of building signs)
##   place   — a building's name, above its door

const PERSON_SIZE := 5
const PLACE_SIZE := 5
const PERSON_COLOR := Color(0.85, 0.9, 1)
const HISTORICAL_COLOR := Color(1, 0.9, 0.6)
const PLACE_COLOR := Color(1, 0.95, 0.8)
const OUTLINE := Color(0.05, 0.04, 0.06)
const PERSON_WIDTH := 80.0
const PLACE_WIDTH := 120.0
## Offset from the character's feet (their node position) to the tag's top-left corner.
const PERSON_OFFSET := Vector2(-PERSON_WIDTH / 2.0, 3)


static func _base(text: String, size: int, color: Color, outline: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", OUTLINE)
	l.add_theme_constant_override("outline_size", outline)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func person(text: String, historical: bool) -> Label:
	var l := _base(text, PERSON_SIZE, HISTORICAL_COLOR if historical else PERSON_COLOR, 2)
	l.size = Vector2(PERSON_WIDTH, 8)
	l.position = PERSON_OFFSET
	l.z_index = 4   # day 248: over the table outside the café, which hid half of Madame Pipelet
	return l


## `door` is the door's centre in world pixels; `below` puts the tag under it (park, quay).
static func place(text: String, door: Vector2, below: bool = false) -> Label:
	var l := _base(text, PLACE_SIZE, PLACE_COLOR, 3)
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP if below else VERTICAL_ALIGNMENT_BOTTOM
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size = Vector2(PLACE_WIDTH, 14)
	l.position = door + Vector2(-PLACE_WIDTH / 2.0, 10.0 if below else -24.0)
	l.z_index = 5
	return l


## Day 250: what somebody says, over their head, on a dark ground so that it can be read across a shop sign.
const SPEECH_W := 130.0


static func speech(color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 6)
	l.add_theme_color_override("font_color", color)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.09, 0.07, 0.07, 0.88)
	s.set_corner_radius_all(2)
	s.content_margin_left = 3
	s.content_margin_right = 3
	s.content_margin_top = 1
	s.content_margin_bottom = 1
	l.add_theme_stylebox_override("normal", s)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.z_index = 8
	return l


## Sizes it to its words and sets it over a head at `at`, inside a map this wide.
static func say_over(l: Label, text: String, at: Vector2, map_w: float) -> void:
	l.text = text
	var f := l.get_theme_font("font")
	var one := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x + 8.0
	var w := minf(one, SPEECH_W)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF if one <= SPEECH_W else TextServer.AUTOWRAP_WORD_SMART
	var h := f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, w - 6.0, 6).y + 2.0
	l.reset_size()
	l.size = Vector2(w, h)
	l.position = Vector2(clampf(at.x - w / 2.0, 2.0, maxf(2.0, map_w - w - 2.0)), maxf(2.0, at.y - 23.0 - h)).round()
