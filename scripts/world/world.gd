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
const Schedules = preload("res://scripts/systems/schedules.gd")
const Weather = preload("res://scripts/systems/weather.gd")

var palette: Dictionary = {}
var spots := {}           # loc_id -> Vector2i tile
var npc_nodes: Array = []
var player: Node2D
var _last_hour := -1
var _last_total := -1
var _season := ""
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
	Events.time_changed.connect(_update_routines)
	Events.day_started.connect(_on_day_started)
	rebuild()


func size_px() -> Vector2:
	return Vector2(MAP[0].length() * T, MAP.size() * T)


func _on_era_changed(_e: String) -> void:
	rebuild()


func rebuild() -> void:
	_season = Weather.season()
	palette = Weather.seasonal_palette(Data.era(Game.era_id).get("palette", {}))
	_rebuild_labels()
	_spawn_npcs()
	queue_redraw()
	_update_light()


## Repaints the quarter when the season turns (no NPC respawn), and refreshes the weather tint.
func _on_day_started(_d: int) -> void:
	if Weather.season() != _season:
		_season = Weather.season()
		palette = Weather.seasonal_palette(Data.era(Game.era_id).get("palette", {}))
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
	var hour := Game.minute / 60
	for data in Data.npcs_in_era(Game.era_id):
		if data.get("character", "") == Game.character_id and Game.character_id != "":
			continue  # don't meet yourself
		if data.has("requires_flag") and not Game.has_flag(data["requires_flag"]):
			continue
		var npc = NpcScript.new()
		npc.npc_id = data["id"]
		npc.world = self
		var loc := Schedules.location_at(data, hour)
		npc.loc_id = loc
		var haunt: String = data.get("haunt", "cafe")
		add_child(npc)
		npc.place_at(spot_for(data["id"], haunt if loc == "off" else loc), loc != "off")
		npc_nodes.append(npc)
	_last_hour = hour
	_last_total = Game.day * 1440 + Game.minute


## The tile where an NPC stands when "at" a location: just outside its door, spread out a
## little so several people at the same place don't stack on one tile.
func spot_for(npc_id: String, loc_id: String) -> Vector2i:
	var base: Vector2i = spots.get(loc_id, Vector2i(20, 6))
	if loc_id != "park" and loc_id != "quay":
		base += Vector2i(0, 1)
	var spread := int(absi(hash(npc_id)) % 5) - 2
	return _nearest_walkable(base + Vector2i(spread, int(absi(hash(npc_id + "y")) % 2)))


## Re-routes NPCs whenever the hour changes. After a long jump in time (sleep, hospital)
## they are simply placed where their routine says they should be.
func _update_routines() -> void:
	var hour := Game.minute / 60
	var total := Game.day * 1440 + Game.minute
	var jumped := _last_total >= 0 and total - _last_total > 45
	_last_total = total
	if hour == _last_hour and not jumped:
		return
	_last_hour = hour
	for n in npc_nodes:
		var data: Dictionary = Data.npcs.get(n.npc_id, {})
		var want := Schedules.location_at(data, hour)
		if want == n.loc_id and not jumped:
			continue
		var haunt: String = data.get("haunt", "cafe")
		var dest := spot_for(n.npc_id, haunt if want == "off" else want)
		if jumped:
			n.place_at(dest, want != "off")
		elif want == "off":
			n.walk_route(find_path(tile_of(n.position), dest), true)
		else:
			if n.loc_id == "off":
				n.place_at(spot_for(n.npc_id, haunt), true)
			n.walk_route(find_path(tile_of(n.position), dest), false)
		n.loc_id = want


func tile_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / T), floori(p.y / T))


## Breadth-first route over walkable tiles. Returns the tiles to walk, excluding `from`.
func find_path(from: Vector2i, to: Vector2i) -> Array:
	if from == to:
		return []
	var came := {from: from}
	var queue: Array = [from]
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		if cur == to:
			break
		for d in dirs:
			var nxt: Vector2i = cur + d
			if came.has(nxt) or is_solid_tile(nxt):
				continue
			came[nxt] = cur
			queue.append(nxt)
	if not came.has(to):
		return [to]
	var route: Array = []
	var step: Vector2i = to
	while step != from:
		route.push_front(step)
		step = came[step]
	return route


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
		if not n.is_present():
			continue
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
	_light.color = c * tint * Weather.tint_multiplier()
