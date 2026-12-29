extends RefCounted
## A scene's map, read from data/scenes/<id>.json (day 89). Everything the world needs to know
## about a place's layout lives in that file: the rows, what each character means (tile, how it
## varies, whether it blocks walking) and which characters are doors to locations.
## New places (the countryside, Giverny…) are new files, not new code.

const Props := preload("res://scripts/art/props.gd")

var id := ""
var name := ""
var rows: Array = []
var legend: Dictionary = {}
var slots: Dictionary = {}        # map character -> location id
var slot_tiles: Dictionary = {}   # map character -> legend entry for slots that aren't doors
var solid_slots: Array = []
var props: Array = []           # day 91: pictures bigger than a tile, see scripts/art/props.gd
var residents: Array = []       # v3.2: [{npc, at, eras}] — who lives in this scene
var reach: Dictionary = {}      # v3.2: how to get here from Paris (SceneTravel)
var exits: Dictionary = {}      # v3: direction -> [x, y] where people leave for other quarters
var garlands: Array = []        # day 94: fairy-light strings
var buildings: Array = []       # day 90: painted façades, see scripts/art/facades.gd


static func load_scene(scene_id: String) -> RefCounted:
	var m = load("res://scripts/world/scene_map.gd").new()
	var d: Dictionary = Data.scenes.get(scene_id, {})
	m.id = scene_id
	m.name = d.get("name", scene_id)
	m.rows = d.get("map", [])
	m.legend = d.get("legend", {})
	m.slots = d.get("slots", {})
	m.slot_tiles = d.get("slot_tiles", {})
	m.solid_slots = d.get("solid_slots", [])
	m.buildings = d.get("buildings", [])
	m.props = d.get("props", [])
	m.garlands = d.get("garlands", [])
	m.exits = d.get("exits", {})
	m.residents = d.get("residents", [])
	m.reach = d.get("reach", {})
	# Day 170: a scene can be laid out differently in one era (same size, same places):
	# "maps_by_era": {"1925": {"map": [...], "buildings": [...], "slot_tiles": {...}}}.
	var over: Dictionary = d.get("maps_by_era", {}).get(Game.era_id, {})
	if not over.is_empty():
		m.rows = over.get("map", m.rows)
		m.buildings = over.get("buildings", m.buildings)
		m.slot_tiles = over.get("slot_tiles", m.slot_tiles)
		m.garlands = over.get("garlands", m.garlands)
	return m


## Day 170: true when this scene is laid out differently in some era.
func has_era_maps() -> bool:
	return not Data.scenes.get(id, {}).get("maps_by_era", {}).is_empty()


func width() -> int:
	return 0 if rows.is_empty() else String(rows[0]).length()


func height() -> int:
	return rows.size()


func char_at(t: Vector2i) -> String:
	if t.y < 0 or t.y >= height() or t.x < 0 or t.x >= width():
		return "#"
	return String(rows[t.y])[t.x]


func is_solid(t: Vector2i) -> bool:
	if solid_prop_at(t, Game.era_id):
		return true
	var ch := char_at(t)
	if slots.has(ch):
		return solid_slots.has(ch)
	return bool(legend.get(ch, {"solid": true}).get("solid", false))


## Location id -> tile, for every door or place in the scene.
func spots() -> Dictionary:
	var out := {}
	for y in height():
		var row: String = rows[y]
		for x in row.length():
			if slots.has(row[x]):
				out[slots[row[x]]] = Vector2i(x, y)
	return out


## Day 250: the tiles in front of a door: the step itself, one each side, and the one behind you. Nobody
## stands about on them, and on one of them the door comes before the people.
func doorsteps() -> Dictionary:
	var out := {}
	var all := spots()
	for loc in all:
		if not Data.is_outdoor(loc):
			for d in [Vector2i(0, 1), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, 2)]:
				out[all[loc] + d] = loc
	return out


## Which generated tile to draw at (x, y): kind and variant.
func tile_at(x: int, y: int) -> Array:
	var ch := char_at(Vector2i(x, y))
	var entry: Dictionary = legend.get(ch, {})
	if slots.has(ch):
		entry = slot_tiles.get(ch, {"tile": "door"})
	return [String(entry.get("tile", "street")), variant(String(entry.get("vary", "")), x, y)]


## Named variation rules, so maps don't look tiled.
static func variant(rule: String, x: int, y: int) -> int:
	match rule:
		"street3":
			return (x * 7 + y * 3) % 3
		"checker2":
			return (x + y) % 2
		"paved":      # day 250: the lamps by the doors stand on the pavement
			return 1 if y < 10 else 0
		"water3":
			return (x + y) % 3
		"wall":
			return 0 if (x % 3 == 1 and y % 2 == 0) else 1
	return 0


## Day 122: is this prop in the scene in this era? ("eras" absent = always).
static func prop_in_era(p: Dictionary, era: String) -> bool:
	if p.has("eras") and not p["eras"].has(era):
		return false
	# Day 175: a prop can belong to some lives, and appear only once a story step has happened.
	if p.has("lives") and not p["lives"].has(Game.character_id):
		return false
	if p.has("after_step") and Game.count("step_done:" + String(p["after_step"])) <= 0:
		return false
	return true


## Day 122: props marked "solid" block their whole footprint, only in the eras they're there.
func solid_prop_at(t: Vector2i, era: String) -> bool:
	for p in props:
		if p.get("solid", false) and prop_in_era(p, era) and _covers(p, t, 0) and (not Props.TALL.has(p["kind"]) or _foot_of(p, t)):
			return true
	return false


## Day 122: the caption of the nearest prop beside or under tile t ("note", or "notes" by era).
func note_near(t: Vector2i, era: String) -> String:
	for p in props:
		if prop_in_era(p, era) and _covers(p, t, 1):
			var n: String = p.get("notes", {}).get(era, p.get("note", ""))
			if n != "":
				return n
	return ""


## Is this tile the one a trunk of it stands on?
func _foot_of(p: Dictionary, t: Vector2i) -> bool:
	return Props.trunks(p["kind"]).any(func(r): return Vector2i(int(p["x"]) + int(r.get_center().x) / 16, int(p["y"]) + int(r.end.y - 1.0) / 16) == t)


## Is a point, in pixels, inside something? Like is_solid, but a tree is only as wide as its trunk, so you can walk
## behind it, in front of it and round it.
func blocks(p: Vector2) -> bool:
	var t := Vector2i(floori(p.x / 16.0), floori(p.y / 16.0))
	var foot := false
	for q in props:
		if Props.TALL.has(q["kind"]) and prop_in_era(q, Game.era_id):
			var at := Vector2(int(q["x"]), int(q["y"])) * 16.0
			for r in Props.trunks(q["kind"]):
				if Rect2(r.position + at, r.size).has_point(p):
					return true
			foot = foot or _foot_of(q, t)
	if foot:
		return false
	if is_tree(t):
		return Rect2(Vector2(t * 16) + Vector2(8.0 - Props.TRUNK.x / 2.0, 16.0 - Props.TRUNK.y), Props.TRUNK).has_point(p)
	return is_solid(t)


func is_tree(t: Vector2i) -> bool:
	var ch := char_at(t)
	return not slots.has(ch) and legend.get(ch, {}).get("tile", "") == "tree"


## The ground to paint: under a tree it's whatever's round about, since the tree stands on it.
func ground_at(x: int, y: int) -> Array:
	if not is_tree(Vector2i(x, y)):
		return tile_at(x, y)
	var count := {}
	var best := ["grass", (x + y) % 2]
	for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
		var t: Vector2i = Vector2i(x, y) + d
		if t.x < 0 or t.y < 0 or t.x >= width() or t.y >= height() or is_solid(t):
			continue
		var g := tile_at(t.x, t.y)
		count[g[0]] = int(count.get(g[0], 0)) + 1
		if int(count[g[0]]) > int(count.get(best[0], 0)) or not count.has(best[0]):
			best = g
	return best


func _covers(p: Dictionary, t: Vector2i, margin: int) -> bool:
	var size: Vector2i = Props.size_of(p["kind"])
	var x := int(p["x"])
	var y := int(p["y"])
	return t.x >= x - margin and t.x < x + size.x + margin and t.y >= y - margin and t.y < y + size.y + margin
