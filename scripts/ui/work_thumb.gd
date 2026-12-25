extends Button
## Day 240: one work, small, in a thin frame: a painting's picture, or the page a poem, a song or a
## novel is written on. Focus or hover shows it on the card beside the wall.

signal looked_at

const Making = preload("res://scripts/systems/making.gd")
const Tunes = preload("res://scripts/systems/tunes.gd")
const SIZE := Vector2(88, 66)
const PAPER := Color(0.91, 0.87, 0.76)
const PEN := Color(0.25, 0.2, 0.18)

var work: Dictionary = {}
var _tex: Texture2D


func setup(w: Dictionary) -> void:
	work = w
	custom_minimum_size = SIZE
	tooltip_text = String(w.get("title", ""))
	_tex = picture(w)
	focus_entered.connect(func(): looked_at.emit())
	mouse_entered.connect(func(): looked_at.emit())
	pressed.connect(func(): looked_at.emit())


## A work's picture as a texture, or null for things written on paper. A picture that was never
## kept (made without the screen, or a collector's canvas) is made up once and kept from then on.
static func picture(w: Dictionary) -> Texture2D:
	if String(w.get("type", "painting")) != "painting":
		return null
	if not w.has("pic"):
		w["pic"] = Making.made_up(w)
	var img := Making.unpack(String(w["pic"]))
	return ImageTexture.create_from_image(img) if img != null else null


func _draw() -> void:
	var r := Rect2(Vector2(3, 3), size - Vector2(6, 6))
	if _tex != null:
		var s := Vector2(_tex.get_size())
		var k := minf(r.size.x / s.x, r.size.y / s.y)
		var at := Rect2(r.position + (r.size - s * k) / 2.0, s * k)
		draw_rect(at.grow(2), Color(0.62, 0.47, 0.22))
		draw_texture_rect(_tex, at, false)
		return
	var page := Rect2(r.position + Vector2(r.size.x * 0.18, 0), Vector2(r.size.x * 0.64, r.size.y))
	if String(work.get("type", "")) == "manuscript":
		for i in 3:
			draw_rect(Rect2(page.position + Vector2(4 - i * 2, 4 - i * 2), page.size - Vector2(4, 4)), PAPER.darkened(0.24 - i * 0.08))
	else:
		draw_rect(page, PAPER)
	if String(work.get("type", "")) == "song":
		var notes: Array = Tunes.notes(work.get("how", {}).get("lines", [[String(work.get("title", "la la la la"))]]), String(work.get("how", {}).get("risk", "own")))
		for row in 3:
			for i in 5:
				draw_line(page.position + Vector2(4, 9 + row * 17 + i * 2.5), page.position + Vector2(page.size.x - 4, 9 + row * 17 + i * 2.5), PEN.lightened(0.45), 0.5)
		for i in mini(notes.size(), 24):
			draw_circle(page.position + Vector2(7 + (i % 8) * (page.size.x - 14) / 8.0, 19 + (i / 8) * 17 - int(notes[i][2]) * 1.2), 1.3, PEN)
	else:
		var lines: Array = work.get("text", ["", "", ""])
		for i in mini(lines.size(), 7):
			var long := clampf(String(lines[i]).length() / 60.0, 0.35, 0.95)
			draw_line(page.position + Vector2(6, 10 + i * 6), page.position + Vector2(6 + (page.size.x - 12) * long, 10 + i * 6), PEN, 1.0)
