extends Control
## Day 246: the exhibition's poster, as a picture to keep or send to somebody: every frame on the wall,
## the empty ones too. Drawn once in a small viewport of its own and saved as a PNG in the Pictures
## folder (on Android in Downloads: since Android 10 an app may only put files of its own there or in
## Documents), or inside the game's own folder if the device won't allow that.

const Show = preload("res://scripts/systems/exhibition_1971.gd")
const Making = preload("res://scripts/systems/making.gd")
const SIZE := Vector2i(1080, 1350)      # what phones and feeds like: four by five
const PAPER := Color(0.94, 0.9, 0.81)
const RED := Color(0.72, 0.2, 0.14)
const INK := Color(0.13, 0.11, 0.12)

var data: Dictionary = {}
var _tex: Array = []


## Paints it and saves it. Returns what to tell the player.
static func save(from: Node, d: Dictionary) -> String:
	var img: Image = await paint(from, d)
	var c := Show.cfg()
	if img == null or img.is_empty():
		return String(c["unsaved"])
	var file := "A Portable Banquet - %s 1971.png" % _plain(String(d["name"]))
	var phone := OS.has_feature("android")
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS if phone else OS.SYSTEM_DIR_PICTURES)
	var folder := "Downloads" if phone else "Pictures"
	if dir != "" and img.save_png(dir.path_join(file)) == OK:
		return String(c["saved"]).replace("{folder}", folder).replace("{file}", file)
	if img.save_png("user://" + file) == OK:
		return String(c["saved_inside"]).replace("{folder}", folder).replace("{file}", ProjectSettings.globalize_path("user://" + file))
	return String(c["unsaved"])


static func _plain(s: String) -> String:
	var out := ""
	for ch in s:
		out += ch if ch.to_lower() != ch.to_upper() or ch == " " or ch == "-" else ""
	return out if out.strip_edges() != "" else "A life"


static func paint(from: Node, d: Dictionary) -> Image:
	if DisplayServer.get_name() == "headless":
		return null
	var vp := SubViewport.new()
	vp.size = SIZE
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var p = load("res://scripts/ui/exhibition_poster.gd").new()
	p.data = d
	p.size = Vector2(SIZE)
	vp.add_child(p)
	from.add_child(vp)
	for i in 3:
		await from.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return img


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for it in data["items"]:
		var img: Image = Making.unpack(String(it.get("pic", "")))
		_tex.append(ImageTexture.create_from_image(img) if img != null else null)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var bold := FontVariation.new()
	bold.base_font = font
	bold.variation_embolden = 1.1
	var c := Show.cfg()
	var p: Dictionary = c["poster"]
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	draw_rect(Rect2(0, 0, size.x, 250), RED)
	var name := String(data["name"])
	var fs := 84
	while fs > 34 and bold.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 120:
		fs -= 2
	draw_string(bold, Vector2(60, 128), name, HORIZONTAL_ALIGNMENT_LEFT, size.x - 120, fs, PAPER)
	draw_string(bold, Vector2(62, 200), String(p["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(1, 0.86, 0.6))
	# the wall: three to a row
	var items: Array = data["items"]
	var n := items.size()
	var cols := 3 if n > 4 else 2
	var rows := ceili(n / float(cols))
	var area := Rect2(60, 290, size.x - 120, 800)
	var cell := Vector2(area.size.x / cols, area.size.y / maxi(1, rows))
	for i in n:
		var it: Dictionary = items[i]
		var in_row := mini(cols, n - (i / cols) * cols)
		var at := area.position + Vector2(((i % cols) + 0.5 + (cols - in_row) * 0.5) * cell.x, (i / cols + 0.5) * cell.y)
		var room := cell - Vector2(44, 62)
		var s := Vector2(4, 3) * minf(room.x / 4.0, room.y / 3.0)
		if _tex[i] != null:
			var t := Vector2(_tex[i].get_size())
			s = t * minf(room.x / t.x, room.y / t.y)
		elif it["kind"] != "painting":
			s = Vector2(3, 4) * minf(room.x / 3.0, room.y / 4.0)
		var r := Rect2(at - s / 2.0 - Vector2(0, 12), s)
		if not it["alive"]:
			_dashes(r)
		else:
			draw_rect(r.grow(8), INK)
			draw_rect(r.grow(5), Color(0.75, 0.58, 0.3))
			if _tex[i] != null:
				draw_texture_rect(_tex[i], r, false)
			else:
				draw_rect(r, Color(0.98, 0.95, 0.86))
				var y := 24.0
				for l in it.get("text", [it["title"]]):
					if y < r.size.y - 8:
						draw_string(font, r.position + Vector2(12, y), String(l), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 20, 13, INK)
					y += 20.0
		draw_string(font, Vector2(at.x - cell.x / 2.0 + 6, r.end.y + 32), "%s, %s%s" % [it["title"], it["year"], "" if it["alive"] else " (lost)"], HORIZONTAL_ALIGNMENT_CENTER, cell.x - 12, 17, INK if it["alive"] else Color(0.5, 0.46, 0.42))
	draw_rect(Rect2(60, 1116, size.x - 120, 3), INK)
	draw_multiline_string(bold, Vector2(60, 1160), String(data["counts"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 120, 28, 2, INK)
	draw_string(font, Vector2(60, 1246), "%s · %s · %s" % [p["place"], p["when"], p["small"]], HORIZONTAL_ALIGNMENT_LEFT, size.x - 120, 19, RED)
	draw_string(font, Vector2(60, 1286), String(c["closing"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 120, 19, INK)
	draw_string(font, Vector2(60, 1318), "From a life in the game A Portable Banquet. The works and the exhibition are invented.", HORIZONTAL_ALIGNMENT_LEFT, size.x - 120, 15, Color(0.45, 0.41, 0.38))


func _dashes(r: Rect2) -> void:
	var c := Color(0.5, 0.45, 0.4)
	for x in range(0, int(r.size.x), 18):
		draw_rect(Rect2(r.position + Vector2(x, 0), Vector2(minf(10, r.size.x - x), 2)), c)
		draw_rect(Rect2(r.position + Vector2(x, r.size.y - 2), Vector2(minf(10, r.size.x - x), 2)), c)
	for y in range(0, int(r.size.y), 18):
		draw_rect(Rect2(r.position + Vector2(0, y), Vector2(2, minf(10, r.size.y - y))), c)
		draw_rect(Rect2(r.position + Vector2(r.size.x - 2, y), Vector2(2, minf(10, r.size.y - y))), c)
