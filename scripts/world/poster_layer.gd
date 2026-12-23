extends Node2D
## Day 211: bills pasted on the ground floor of the façades (data/posters.json): Chocolat Menier,
## Le Chat Noir, the Revue Nègre, Le Tabou. Which bill goes where is fixed by the scene and era.
## Stand by one to read it. Paris only; the blue enamel street plaques name real streets of the quarter. Drawn above the façades, like the season layer.

const T := 16
const PATH := "res://data/posters.json"
const W := 8
const H := 11

static var _cfg: Dictionary = {}

var world: Node = null
var spots: Array = []   # {pos: Vector2 (top-left), poster: Dictionary}
var plaques: Array = []  # {pos: Vector2, name: String}
var columns: Array = []  # day 225: Morris columns and poster walls, with what's playing {pos, text}
var slates: Array = []   # day 224: the plat du jour chalked outside the cafés {pos, text}
var washing: Array = []  # day 219: {pos, w, colours} lines of washing from the windows
var _key := ""
var _label: Label = null
var _check := 0.0
var _washing_was := false


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func for_era(era: String) -> Array:
	return cfg().get("eras", {}).get(era, [])


func setup(w: Node) -> void:
	world = w
	_key = ""
	_place()


## One bill on every other building, on its lowest row, where the wall meets the street.
func _place() -> void:
	var k := "%s|%s|%d" % [Game.scene_id, Game.era_id, Game.day]
	if k == _key or world == null:
		return
	_key = k
	spots.clear()
	plaques.clear()
	slates.clear()
	columns.clear()
	var plays: Array = cfg().get("theatre", {}).get(Game.era_id, [])
	if not plays.is_empty():
		for p in world.scene.props:
			if ["morris_column", "poster_wall"].has(String(p.get("kind", ""))) and world.scene.prop_in_era(p, Game.era_id):
				columns.append({"pos": Vector2(int(p["x"]) * T + 8, (int(p["y"]) + 2) * T), "text": String(plays[0])})
	var plats: Array = cfg().get("plats", {}).get(Game.era_id, [])
	if not plats.is_empty():
		for b in world.scene.buildings:
			if ["cafe", "bistro", "soupe", "dome", "rotonde", "select", "coupole", "closerie"].has(String(b.get("shop", ""))):
				var plat := String(plats[(Game.day + int(b["x"])) % plats.size()])
				slates.append({"pos": Vector2((int(b["x"]) + int(b["w"])) * T - 12, (int(b["y"]) + int(b.get("h", 1))) * T + 1), "text": plat})
	washing.clear()
	# Day 219: washing hung out from the windows of the old plaster and timber houses.
	var wr := RandomNumberGenerator.new()
	wr.seed = hash(k + "washing")
	for b in world.scene.buildings:
		if not ["plaster", "timber"].has(String(b.get("style", ""))) or int(b["w"]) < 3 or wr.randf() < 0.4:
			continue
		var cols := []
		for i in wr.randi_range(3, 5):
			cols.append([Color(0.95, 0.94, 0.9), Color(0.85, 0.88, 0.95), Color(0.9, 0.8, 0.8), Color(0.75, 0.8, 0.7), Color(0.95, 0.92, 0.8)][wr.randi() % 5])
		var lw := mini(int(b["w"]) * T - 8, 40)
		washing.append({"pos": Vector2(int(b["x"]) * T + 4, int(b["y"]) * T + 26 + wr.randi_range(0, 6)), "w": lw, "colours": cols})
	var bills := for_era(Game.era_id)
	if not cfg().get("paris_scenes", []).has(Game.scene_id):
		bills = []
	var names: Array = cfg().get("plaques", {}).get(Game.scene_id, [])
	var pi := 0
	for b in world.scene.buildings:
		if names.is_empty() or int(b["w"]) < 3 or pi >= names.size():
			continue
		# a plaque at the corner of each wide building, at first-floor height
		if int(b.get("h", 1)) >= 2:
			plaques.append({"pos": Vector2(int(b["x"]) * T + 2, (int(b["y"]) + int(b.get("h", 1)) - 2) * T + 4), "name": names[pi]})
			pi += 1
	if bills.is_empty():
		queue_redraw()
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash(k)
	var i := 0
	for b in world.scene.buildings:
		i += 1
		if int(b["w"]) < 2 or i % 2 == 0:
			continue
		var tx := int(b["x"]) + r.randi_range(0, int(b["w"]) - 1)
		var ty := int(b["y"]) + int(b.get("h", 1)) - 1
		spots.append({"pos": Vector2(tx * T + (T - W) / 2.0, ty * T + 3), "poster": bills[r.randi() % bills.size()]})
	queue_redraw()


## The bill the player is standing by, or {}.
func near(p: Vector2) -> Dictionary:
	for s in spots:
		if (s["pos"] as Vector2 + Vector2(W / 2.0, H)).distance_to(p) < 18.0:
			return s["poster"]
	for s in columns:
		if (s["pos"] as Vector2).distance_to(p) < 18.0:
			return {"text": "Now playing", "sub": s["text"]}
	for s in slates:
		if (s["pos"] as Vector2 + Vector2(4, 8)).distance_to(p) < 16.0:
			return {"text": "Plat du jour", "sub": s["text"]}
	for s in plaques:
		if (s["pos"] as Vector2 + Vector2(6, 20)).distance_to(p) < 20.0:
			return {"text": s["name"], "sub": "the street plaque"}
	return {}


func _process(delta: float) -> void:
	_check -= delta
	if _check > 0.0:
		return
	_check = 0.25
	_place()
	var wo := washing_out()
	if wo != _washing_was:
		_washing_was = wo
		queue_redraw()
	if world == null or world.player == null:
		return
	var p := near(world.player.position)
	if p.is_empty():
		if _label != null:
			_label.visible = false
		return
	if _label == null:
		_label = Label.new()
		_label.add_theme_font_size_override("font_size", 5)
		_label.size = Vector2(160, 8)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.z_index = 6
		_label.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
		_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		_label.add_theme_constant_override("outline_size", 2)
		add_child(_label)
	_label.text = "%s — %s" % [p["text"], p["sub"]]
	_label.position = world.player.position + Vector2(-80, -34)
	_label.visible = true


func washing_out() -> bool:
	return not ["rain", "storm", "snow"].has(Game.weather) and Game.minute >= 7 * 60 and Game.minute < 20 * 60


func _draw_slates() -> void:
	for s in slates:
		var q: Vector2 = s["pos"]
		draw_line(q + Vector2(1, 10), q + Vector2(4, 0), Color(0.45, 0.3, 0.15), 1.0)   # the easel legs
		draw_line(q + Vector2(7, 10), q + Vector2(4, 0), Color(0.45, 0.3, 0.15), 1.0)
		draw_rect(Rect2(q + Vector2(0, 0), Vector2(9, 7)), Color(0.12, 0.13, 0.12))
		draw_rect(Rect2(q + Vector2(1, 2), Vector2(6, 1)), Color(0.9, 0.9, 0.88, 0.8))   # chalk
		draw_rect(Rect2(q + Vector2(1, 4), Vector2(4, 1)), Color(0.9, 0.9, 0.88, 0.7))


func _draw() -> void:
	_draw_slates()
	if washing_out():
		for l in washing:
			var p: Vector2 = l["pos"]
			var lw := int(l["w"])
			draw_line(p, p + Vector2(lw, 2), Color(0.3, 0.28, 0.25), 1.0)
			var cols: Array = l["colours"]
			for i in cols.size():
				var x := 3 + i * (lw - 6) / maxi(1, cols.size())
				var c: Color = cols[i]
				draw_rect(Rect2(p + Vector2(x, 1 + 2.0 * x / lw), Vector2(4, 5 if i % 2 == 0 else 3)), c)
				draw_rect(Rect2(p + Vector2(x, 1 + 2.0 * x / lw), Vector2(4, 1)), c.darkened(0.15))
	for s in plaques:
		var q: Vector2 = s["pos"]
		draw_rect(Rect2(q - Vector2(1, 1), Vector2(14, 7)), Color(0.15, 0.25, 0.2))   # green frame
		draw_rect(Rect2(q, Vector2(12, 5)), Color(0.12, 0.22, 0.55))                  # blue enamel
		draw_rect(Rect2(q + Vector2(2, 2), Vector2(8, 1)), Color(0.92, 0.92, 0.9))    # white letters
	for s in spots:
		var pos: Vector2 = s["pos"]
		var p: Dictionary = s["poster"]
		var bg := Color(String(p.get("bg", "#f0e6c8")))
		var fg := Color(String(p.get("fg", "#202020")))
		draw_rect(Rect2(pos + Vector2(1, 1), Vector2(W, H)), Color(0, 0, 0, 0.25))   # paste shadow
		draw_rect(Rect2(pos, Vector2(W, H)), bg)
		draw_rect(Rect2(pos + Vector2(1, 1), Vector2(W - 2, 2)), fg)                  # the title
		draw_rect(Rect2(pos + Vector2(2, 5), Vector2(W - 4, 3)), fg.lerp(bg, 0.5))    # a picture
		draw_rect(Rect2(pos + Vector2(1, H - 2), Vector2(W - 2, 1)), fg)              # small print
		draw_line(pos + Vector2(W - 1, 0), pos + Vector2(W, 2), bg.darkened(0.3), 1.0) # a peeling corner
