extends "res://scripts/ui/modal.gd"
## Day 244: LE CLOU, the café's own newspaper: one sheet, on Sundays, about Saturday's nail
## (systems/verdict.gd). Your picture in black and white, what was said, and who's judging next week.

const Verdict = preload("res://scripts/systems/verdict.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const Making = preload("res://scripts/systems/making.gd")
const PAPER := Color(0.89, 0.85, 0.75)
const INK := Color(0.13, 0.11, 0.11)
const GREY := Color(0.36, 0.33, 0.31)
const COLUMN := 336.0
const PLATE := 172.0

var pending := false          # waits until nothing else is open (see main.gd)


func _panel_size() -> Vector2:
	return Vector2(548, 120)


func _ready() -> void:
	dim_alpha = 0.72
	super._ready()
	var st := StyleBoxFlat.new()
	st.bg_color = PAPER
	st.set_content_margin_all(10)
	st.border_color = PAPER.darkened(0.2)
	st.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel", st)
	body.add_theme_constant_override("separation", 2)


func open_paper(out: Dictionary) -> void:
	pending = false
	if out.is_empty():
		return
	open_modal()
	UiKit.clear(body)
	var p: Dictionary = Verdict.paper(out)
	var head := _type(String(p["name"]), 20, INK, true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(head)
	var strip := HBoxContainer.new()
	body.add_child(strip)
	strip.add_child(_type(String(p["motto"]), 7, GREY))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(gap)
	strip.add_child(_type(String(p["line"]), 7, GREY))
	body.add_child(_rule(2))
	var big := _type(String(p["head"]), 15, INK, true)
	big.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	big.custom_minimum_size.x = PLATE + 12 + COLUMN
	body.add_child(big)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = PLATE
	left.add_theme_constant_override("separation", 3)
	row.add_child(left)
	_plate(left, out)
	var hands := _Hands.new()
	hands.count = int(p["hands"])
	hands.custom_minimum_size = Vector2(172, 18)
	left.add_child(hands)
	if p["worth"] != "":
		left.add_child(_wrapped(String(p["worth"]), 7, GREY, PLATE))
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = COLUMN
	right.add_theme_constant_override("separation", 5)
	row.add_child(right)
	for t in p["body"]:
		right.add_child(_wrapped(String(t), 8, INK, COLUMN))
	if String(p["elsewhere"]) != "":
		right.add_child(_type("ELSEWHERE", 7, GREY, true))
		right.add_child(_wrapped(String(p["elsewhere"]), 7, GREY, COLUMN))
	body.add_child(_rule(1))
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	body.add_child(foot)
	var ad := VBoxContainer.new()
	ad.add_theme_constant_override("separation", 1)
	ad.add_child(_type("SMALL ADS", 7, GREY, true))
	ad.add_child(_wrapped(String(p["ad"]), 7, INK, PLATE))
	foot.add_child(ad)
	var next := VBoxContainer.new()
	next.add_theme_constant_override("separation", 1)
	next.add_child(_type("NEXT SATURDAY", 7, GREY, true))
	next.add_child(_wrapped(String(p["next"]), 7, INK, COLUMN))
	foot.add_child(next)
	var b := UiKit.button("Fold it up", close_modal, 8)
	body.add_child(b)
	b.grab_focus.call_deferred()


## The work, as a newspaper prints it: dots for a picture, the first lines for anything written.
func _plate(into: VBoxContainer, out: Dictionary) -> void:
	var w: Dictionary = Verdict.find(out)
	var tex := Thumbs.picture(w) if not w.is_empty() and (out["kind"] == "painting" or out["kind"] == "collection") else null
	if tex != null:
		var img := Making.unpack(String(w["pic"]))
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(printed(img))
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(172, 118)
		into.add_child(t)
	elif w.has("text"):
		var box := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = PAPER.lightened(0.25)
		st.set_content_margin_all(6)
		st.border_color = GREY
		st.set_border_width_all(1)
		box.add_theme_stylebox_override("panel", st)
		var v := VBoxContainer.new()
		box.add_child(v)
		for s in (w["text"] as Array).slice(0, 5):
			v.add_child(_wrapped(String(s), 7, INK, 158))
		into.add_child(box)
	var how := Making.caption(w) if not w.is_empty() else ""
	into.add_child(_wrapped("“%s.” %s" % [out["title"], how.get_slice(".", 0) + "." if how != "" else ""], 6, GREY, 172))


## A photograph in cheap ink: grey, softened, stretched to full black and white, and printed as dots.
static func printed(img: Image) -> Image:
	const DOT := [12, 5, 6, 13, 4, 0, 1, 7, 11, 3, 2, 8, 15, 10, 9, 14]
	var w := img.get_width()
	var h := img.get_height()
	var soft := img.duplicate() as Image
	soft.convert(Image.FORMAT_L8)
	soft.resize(w * 2 / 5, h * 2 / 5, Image.INTERPOLATE_LANCZOS)
	soft.resize(w, h, Image.INTERPOLATE_CUBIC)
	var grey := soft.get_data()
	var seen := PackedInt32Array()
	seen.resize(256)
	for v in grey:
		seen[v] += 1
	var low := 0
	var high := 255
	var n := 0
	while low < 254 and n < grey.size() / 25:
		n += seen[low]
		low += 1
	n = 0
	while high > low + 1 and n < grey.size() / 25:
		n += seen[high]
		high -= 1
	var out := Image.create(w, h, false, Image.FORMAT_RGB8)
	for y in h:
		for x in w:
			var l := clampf(float(grey[y * w + x] - low) / float(high - low), 0.0, 1.0)
			var level := (float(DOT[((y + (x / 4) * 2) % 4) * 4 + x % 4]) + 0.5) / 16.0
			out.set_pixel(x, y, PAPER.lightened(0.2) if pow(l, 0.85) > level else INK)
	return out


func _type(s: String, size_: int, c: Color, bold: bool = false) -> Label:
	var l := UiKit.label(s, size_, c)
	if bold:
		var f := FontVariation.new()
		f.base_font = ThemeDB.fallback_font
		f.variation_embolden = 0.9
		l.add_theme_font_override("font", f)
	return l


func _wrapped(s: String, size_: int, c: Color, width: float) -> Label:
	var l := UiKit.wrap_label(s, size_, width)
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("line_spacing", -1)
	return l


func _rule(h: int) -> ColorRect:
	var r := ColorRect.new()
	r.color = INK
	r.custom_minimum_size = Vector2(0, h)
	return r


## Five small hands, black for up.
class _Hands extends Control:
	var count := 0

	func _draw() -> void:
		for i in 5:
			var c := Color(0.13, 0.11, 0.11) if i < count else Color(0.13, 0.11, 0.11, 0.18)
			var x := 4.0 + i * 20.0
			draw_rect(Rect2(x, 6, 9, 9), c)
			for f in 4:
				draw_rect(Rect2(x + f * 2.4, 1 + (1 if f == 0 or f == 3 else 0), 1.7, 6), c)
			draw_rect(Rect2(x - 2, 8, 2, 4), c)
