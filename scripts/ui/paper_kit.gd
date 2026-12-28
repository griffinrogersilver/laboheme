extends RefCounted
## Day 250: the look of a notebook: cream paper, brown ink, words large enough to read at arm's length.
## The journal and the opening pages of a life (life_card.gd) are written on it; the street's own panels
## stay dark (ui_kit.gd). Nothing here is smaller than SMALL.

const PAPER := Color(0.945, 0.91, 0.82)
const SHADE := Color(0.90, 0.85, 0.73)
const INK := Color(0.17, 0.11, 0.09)
const SOFT := Color(0.40, 0.31, 0.24)
const RULE := Color(0.74, 0.64, 0.49)
const RED := Color(0.62, 0.20, 0.14)
const GREEN := Color(0.24, 0.42, 0.20)
const GOLD := Color(0.60, 0.38, 0.10)
const PICKED := Color(0.86, 0.72, 0.46)

const SMALL := 10
const BODY := 12
const LARGE := 15
const TITLE := 20

## The colours the older texts were written in, for a dark panel, and what they are on paper.
const ON_PAPER := {"#dcae5c": "#99611a", "#9a8a70": "#664f3d", "#8a8a8a": "#7a6a58", "#9c9": "#3d6b33", "#e07060": "#9e3324"}


static func sheet(margin: int = 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PAPER
	s.border_color = Color(0.36, 0.22, 0.13)
	s.set_border_width_all(2)
	s.border_width_left = 7      # the cloth spine
	s.set_corner_radius_all(3)
	s.set_content_margin_all(margin)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 5
	return s


static func theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = BODY
	t.set_stylebox("normal", "Button", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0)))
	t.set_stylebox("hover", "Button", _box(SHADE, Color(0, 0, 0, 0)))
	t.set_stylebox("pressed", "Button", _box(PICKED, GOLD))
	t.set_stylebox("disabled", "Button", _box(Color(0, 0, 0, 0), Color(0, 0, 0, 0)))
	t.set_stylebox("focus", "Button", _box(Color(PICKED, 0.55), RED))
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color(SOFT, 0.7))
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	var bar := _box(Color(RULE, 0.35), Color(0, 0, 0, 0))
	bar.content_margin_left = 2
	bar.content_margin_right = 2
	t.set_stylebox("scroll", "VScrollBar", bar)
	for g in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(g, "VScrollBar", _box(SOFT, Color(0, 0, 0, 0)))
	return t


static func _box(bg: Color, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.border_width_left = 3 if edge.a > 0.0 else 0
	s.set_corner_radius_all(2)
	s.content_margin_left = 8
	s.content_margin_right = 6
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s


static func words(text: String, size: int = BODY, color: Color = INK, width: float = 0.0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = width
	return l


static func rule(width: float = 0.0) -> ColorRect:
	var r := ColorRect.new()
	r.color = RULE
	r.custom_minimum_size = Vector2(width, 1)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func gap(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = h
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func on_paper(bb: String) -> String:
	for was in ON_PAPER:
		bb = bb.replace("[color=%s]" % was, "[color=%s]" % ON_PAPER[was])
	return bb


## A bar with an edge you can see on paper.
class Bar extends Control:
	var share := 0.5
	var color := Color.WHITE
	func _init(v: float, c: Color, box: Vector2) -> void:
		share = clampf(v, 0.0, 1.0)
		color = c
		custom_minimum_size = box
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.11, 0.09, 0.14))
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * share, size.y)), color)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.11, 0.09, 0.6), false, 1.0)
