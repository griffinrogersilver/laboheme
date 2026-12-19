extends Node2D
## The quarter: a 48×24 tile map of boulevards, buildings with doors, a park and the
## Seine. The layout is shared by every era; names, colours and inhabitants change.

const T := 16
const MAP := [
	"rrrrrrrrrrrr.rrrrrrrrrrrr.rrrrrrrrrrrr.ggggggggg",
	"rrrrrrrrrrrr.rrrrrrrrrrrr.rrrrrrrrrrrr.gTgggggTg",
	"############.############.############.ggggggggg",
	"############.############.############.ggggTgggg",
	"###0###a1a##.###2####3###.###4###a5a##.ggggggggg",
	"..L.....L.....L.....L.....L.....L......gggbggggg",
	".......................................gTggggggg",
	".......................................gggggggTg",
	"rrrrrrrrrrrr.rrrrrrrrrrrr.rrrrrrrrrrrr.ggggPgggg",
	"rrrrrrrrrrrr.rrrrrrrrrrrr.rrrrrrrrrrrr.gggggbggg",
	"############.############.############.ggggggggg",
	"############.############.############.gggTggggg",
	"###a6a######.####a7a#####.####a8a#####.ggggggggg",
	".......................................gggggggTg",
	".......................................gTggggggg",
	"..L.....L.....L.....L.....L.....L......ggggggggg",
	"qqqqqqqqqqQqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
	"wwwwwwwwwwwwwwwwwwww====wwwwwwwwwwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwwwwwww====wwwwwwwwwwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwwwwwww====wwwwwwwwwwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwwwwwww====wwwwwwwwwwwwwwwwwwwwwwww",
	"wwwwwwwwwwwwwwwwwwww====wwwwwwwwwwwwwwwwwwwwwwww",
	"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
	"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
]
const SLOTS := {
	"0": "home", "1": "cafe", "2": "studio", "3": "salon", "4": "gallery",
	"5": "bookshop", "6": "market", "7": "cabaret", "8": "horloge", "P": "park", "Q": "quay",
}
const SOLID := "r#aTw012345678"

const NpcScript = preload("res://scripts/world/npc.gd")

var palette: Dictionary = {}
var spots := {}           # loc_id -> Vector2i tile
var npc_nodes: Array = []
var player: Node2D
var _labels: Array = []
var _light: CanvasModulate


func _ready() -> void:
	_light = CanvasModulate.new()
	add_child(_light)
	for y in MAP.size():
		var row: String = MAP[y]
		for x in row.length():
			if SLOTS.has(row[x]):
				spots[SLOTS[row[x]]] = Vector2i(x, y)
	Events.era_changed.connect(_on_era_changed)
	Events.time_changed.connect(_update_light)
	rebuild()


func size_px() -> Vector2:
	return Vector2(MAP[0].length() * T, MAP.size() * T)


func _on_era_changed(_e: String) -> void:
	rebuild()


func rebuild() -> void:
	palette = Data.era(Game.era_id).get("palette", {})
	_rebuild_labels()
	_spawn_npcs()
	queue_redraw()
	_update_light()


func _draw() -> void:
	for y in MAP.size():
		var row: String = MAP[y]
		for x in row.length():
			draw_texture(_tex_for(row[x], x, y), Vector2(x * T, y * T))


func _tex_for(ch: String, x: int, y: int) -> Texture2D:
	match ch:
		".":
			return Pixel.tile("street", palette, (x * 7 + y * 3) % 3)
		"r":
			return Pixel.tile("roof", palette)
		"#":
			return Pixel.tile("wall", palette, 0 if (x % 3 == 1 and y % 2 == 0) else 1)
		"a":
			return Pixel.tile("awning", palette)
		"g", "P":
			return Pixel.tile("grass", palette, (x + y) % 2)
		"T":
			return Pixel.tile("tree", palette)
		"b":
			return Pixel.tile("bench", palette)
		"L":
			return Pixel.tile("lamp", palette)
		"q", "Q":
			return Pixel.tile("quay", palette, (x + y) % 2)
		"w":
			return Pixel.tile("water", palette, (x + y) % 3)
		"=":
			return Pixel.tile("floor", palette)
	if SLOTS.has(ch):
		return Pixel.tile("door", palette)
	return Pixel.tile("street", palette)


func _rebuild_labels() -> void:
	for l in _labels:
		l.queue_free()
	_labels.clear()
	for loc_id in spots:
		var t: Vector2i = spots[loc_id]
		var l := Label.new()
		l.text = Data.location_name(loc_id, Game.era_id)
		l.add_theme_font_size_override("font_size", 5)
		l.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.06))
		l.add_theme_constant_override("outline_size", 3)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size = Vector2(72, 14)
		var above := 1 if loc_id != "park" and loc_id != "quay" else -1
		l.position = Vector2(t.x * T + T / 2.0 - 36.0, (t.y - above) * T - 2)
		l.z_index = 5
		add_child(l)
		_labels.append(l)


func _spawn_npcs() -> void:
	for n in npc_nodes:
		n.queue_free()
	npc_nodes.clear()
	for data in Data.npcs_in_era(Game.era_id):
		if data.get("character", "") == Game.character_id and Game.character_id != "":
			continue  # don't meet yourself
		if data.has("requires_flag") and not Game.has_flag(data["requires_flag"]):
			continue
		var npc = NpcScript.new()
		npc.npc_id = data["id"]
		npc.world = self
		var haunt: String = data.get("haunt", "cafe")
		var home_tile: Vector2i = spots.get(haunt, Vector2i(20, 6))
		npc.home = _nearest_walkable(home_tile + Vector2i(0, 1))
		npc.position = Vector2(npc.home * T) + Vector2(T / 2.0, T / 2.0)
		add_child(npc)
		npc_nodes.append(npc)


func _nearest_walkable(t: Vector2i) -> Vector2i:
	for r in range(0, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c := t + Vector2i(dx, dy)
				if not is_solid_tile(c):
					return c
	return Vector2i(20, 6)


func tile_char(t: Vector2i) -> String:
	if t.y < 0 or t.y >= MAP.size() or t.x < 0 or t.x >= MAP[0].length():
		return "#"
	return MAP[t.y][t.x]


func is_solid_tile(t: Vector2i) -> bool:
	return SOLID.contains(tile_char(t))


func is_solid_at(p: Vector2) -> bool:
	return is_solid_tile(Vector2i(floori(p.x / T), floori(p.y / T)))


## The location the player at `p` can use, or "".
func location_near(p: Vector2) -> String:
	var here := Vector2i(floori(p.x / T), floori(p.y / T))
	for loc_id in spots:
		var s: Vector2i = spots[loc_id]
		if loc_id == "park" or loc_id == "quay":
			if absi(s.x - here.x) <= 1 and absi(s.y - here.y) <= 1:
				return loc_id
		elif absi(s.x - here.x) <= 1 and here.y == s.y + 1:
			return loc_id
	return ""


func npc_near(p: Vector2) -> Node2D:
	var best: Node2D = null
	var best_d := 22.0
	for n in npc_nodes:
		var d: float = n.position.distance_to(p)
		if d < best_d:
			best_d = d
			best = n
	return best


func _update_light() -> void:
	var m := Game.minute
	var c := Color(1, 1, 1)
	if m < 5 * 60 or m >= 22 * 60:
		c = Color(0.42, 0.45, 0.72)
	elif m < 7 * 60:
		c = Color(0.42, 0.45, 0.72).lerp(Color(1, 0.85, 0.75), (m - 5 * 60) / 120.0)
	elif m < 9 * 60:
		c = Color(1, 0.85, 0.75).lerp(Color(1, 1, 1), (m - 7 * 60) / 120.0)
	elif m >= 18 * 60 and m < 20 * 60:
		c = Color(1, 1, 1).lerp(Color(1, 0.78, 0.6), (m - 18 * 60) / 120.0)
	elif m >= 20 * 60:
		c = Color(1, 0.78, 0.6).lerp(Color(0.42, 0.45, 0.72), (m - 20 * 60) / 120.0)
	var tint := Color(palette.get("tint", "#ffffff"))
	_light.color = c * tint
