extends RefCounted
## Shared UI helpers: a parchment-and-ink theme and small widget constructors.

const INK := Color(1.0, 0.93, 0.8)
const GOLD := Color(0.86, 0.68, 0.36)
const DIM := Color(0.62, 0.56, 0.5)
const BG := Color(0.12, 0.09, 0.11, 1.0)   # opaque: text behind a panel must never show through (polish)

const NEED_COLORS := {
	"hunger": Color(0.85, 0.55, 0.25),
	"energy": Color(0.95, 0.85, 0.35),
	"social": Color(0.45, 0.75, 0.95),
	"inspiration": Color(0.75, 0.5, 0.95),
	"health": Color(0.45, 0.85, 0.45),
}


static func build_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 9
	var panel := _box(BG, GOLD, 1, 6)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	t.set_stylebox("normal", "Button", _box(Color(0.22, 0.16, 0.16), Color(0.45, 0.35, 0.25), 1, 3))
	t.set_stylebox("hover", "Button", _box(Color(0.32, 0.22, 0.18), GOLD, 1, 3))
	t.set_stylebox("pressed", "Button", _box(Color(0.42, 0.3, 0.2), GOLD, 1, 3))
	t.set_stylebox("disabled", "Button", _box(Color(0.15, 0.12, 0.12), Color(0.3, 0.25, 0.22), 1, 3))
	t.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), GOLD, 1, 3))
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", Color(1, 1, 0.9))
	t.set_color("font_disabled_color", "Button", DIM)
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_stylebox("background", "ProgressBar", _box(Color(0.08, 0.06, 0.07), Color(0.3, 0.25, 0.2), 1, 0))
	t.set_stylebox("fill", "ProgressBar", _box(GOLD, GOLD, 0, 0))
	t.set_stylebox("normal", "LineEdit", _box(Color(0.08, 0.06, 0.07), GOLD, 1, 3))
	t.set_color("font_color", "LineEdit", INK)
	return t


static func _box(bg: Color, border: Color, bw: int, margin: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(2)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = maxi(1, margin - 2)
	s.content_margin_bottom = maxi(1, margin - 2)
	return s


static func label(text: String, size: int = 9, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func wrap_label(text: String, size: int = 9, width: float = 280.0) -> Label:
	var l := label(text, size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


static func button(text: String, cb: Callable, size: int = 9) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func(): Audio.play_sfx("click"))
	b.pressed.connect(cb)
	return b


static func need_bar(key: String) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(64, 6)
	var fill := _box(NEED_COLORS.get(key, GOLD), NEED_COLORS.get(key, GOLD), 0, 0)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


static func centered_panel(min_size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = min_size
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	return p


## Day 234: the first button you can press under `root`, in reading order, for pad and keyboard
## focus. The title screen and every modal use this one.
static func first_button(root: Node) -> BaseButton:
	if root is BaseButton and root.is_visible_in_tree() and not root.disabled:
		return root
	for c in root.get_children():
		var b := first_button(c)
		if b != null:
			return b
	return null


static func clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


## A scrolling block of BBCode text (polish): used by How to play, Past lives and Settings help.
static func scroll_text(text: String, box: Vector2, font_size: int = 9) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = box
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var t := RichTextLabel.new()
	t.bbcode_enabled = true
	t.fit_content = true
	t.custom_minimum_size = Vector2(box.x - 10.0, 0)
	t.add_theme_font_size_override("normal_font_size", font_size)
	t.add_theme_font_size_override("bold_font_size", font_size + 1)
	t.add_theme_font_size_override("italics_font_size", font_size)
	t.text = text
	scroll.add_child(t)
	return scroll
