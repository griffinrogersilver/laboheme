extends Node2D
## The quarter: a 48×24 tile map of boulevards, buildings with doors, a park and the
## Seine. The layout is shared by every era; names, colours and inhabitants change.

const T := 16
const NameTag = preload("res://scripts/world/name_tag.gd")
const LabelTidier = preload("res://scripts/world/label_tidier.gd")
const SceneMap = preload("res://scripts/world/scene_map.gd")
## The scene shown (day 89: scenes are data in data/scenes/; only the Seine exists so far).
const DEFAULT_SCENE := "seine"

const TallLayer = preload("res://scripts/world/tall_layer.gd")
const FriendWalk = preload("res://scripts/world/friend_walk.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const NpcScript = preload("res://scripts/world/npc.gd")
const Whereabouts = preload("res://scripts/systems/whereabouts.gd")
const Weather = preload("res://scripts/systems/weather.gd")

var palette: Dictionary = {}:
	set(v):
		palette = v
		_ground = null
var _ground: ImageTexture = null   # day 235: the scene's tiles in one picture, painted when needed
var _lit := 0.0   # day 210: the share of windows lit, from Facades.window_share()
const Facades := preload("res://scripts/art/facades.gd")
const Props := preload("res://scripts/art/props.gd")
const Daylight := preload("res://scripts/world/daylight.gd")
const NightLights := preload("res://scripts/world/night_lights.gd")
const FairyLights := preload("res://scripts/world/fairy_lights.gd")
const StreetLife := preload("res://scripts/world/street_life.gd")
const SeasonLayer := preload("res://scripts/world/season_layer.gd")
const FestivalLayer := preload("res://scripts/world/festival_layer.gd")
const PosterLayer := preload("res://scripts/world/poster_layer.gd")
const OverheardLayer := preload("res://scripts/world/overheard_layer.gd")
const TracesLayer := preload("res://scripts/world/traces_layer.gd")
const TableLayer := preload("res://scripts/world/table_layer.gd")
const Table := preload("res://scripts/systems/table.gd")
const Invitations = preload("res://scripts/systems/invitations.gd")
const PetScript := preload("res://scripts/world/pet.gd")
const GreetLayer := preload("res://scripts/world/greet_layer.gd")
const Footprints := preload("res://scripts/world/footprints.gd")
const ChimneySmoke := preload("res://scripts/world/chimney_smoke.gd")
const LampMoths := preload("res://scripts/world/lamp_moths.gd")
const RiverMist := preload("res://scripts/world/river_mist.gd")
var festival_layer: Node2D   # day 211: bunting, fireworks, confetti on festival days
var poster_layer: Node2D     # day 211: bills on the walls
var overheard_layer: Node2D  # day 212: snatches of talk
var traces_layer: Node2D     # day 241: what you left here in another year
var table_layer: Node2D      # day 243: your table outside the café
var pet: Node2D = null       # day 214: the life's own animal
var greet_layer: Node2D      # day 216: friends say hello
var footprints: Node2D       # day 216: prints in the snow
var chimney_smoke: Node2D    # day 222: smoke from the chimneys
var lamp_moths: Node2D       # day 224: moths round the lamps
var river_mist: Node2D       # day 229: morning mist on the river
var tall_layer: Node2D       # trees and lamp posts you can walk behind
var friend_walk: Node2D      # day 250: somebody shows you round, on a first morning
var season_layer: Node2D   # day 209: leaves, snow on the roofs, blossom
var street_life: Node2D   # day 209: passers-by, traffic, pigeons
var night_lights: NightLights
var fairy_lights: FairyLights
var scene: RefCounted:         # SceneMap for the current scene
	set(v):
		scene = v
		_ground = null
var spots := {}           # loc_id -> Vector2i tile
var doorsteps := {}       # day 250: tile -> the door it belongs to
var npc_nodes: Array = []
var player: Node2D
var _last_hour := -1
var _last_total := -1
var _season := ""
var _labels: Array = []
var _light: CanvasModulate
var way_marker: Node2D = null      # day 250: main.gd adds it


func _ready() -> void:
	_light = CanvasModulate.new()
	add_child(_light)
	night_lights = NightLights.new()
	add_child(night_lights)
	fairy_lights = FairyLights.new()
	add_child(fairy_lights)
	season_layer = SeasonLayer.new()
	add_child(season_layer)
	footprints = Footprints.new()
	add_child(footprints)
	chimney_smoke = ChimneySmoke.new()
	add_child(chimney_smoke)
	lamp_moths = LampMoths.new()
	add_child(lamp_moths)
	river_mist = RiverMist.new()
	add_child(river_mist)
	festival_layer = FestivalLayer.new()
	add_child(festival_layer)
	poster_layer = PosterLayer.new()
	add_child(poster_layer)
	overheard_layer = OverheardLayer.new()
	add_child(overheard_layer)
	traces_layer = TracesLayer.new()
	add_child(traces_layer)
	Events.street_changed.connect(func() -> void: traces_layer.setup(self))
	table_layer = TableLayer.new()
	add_child(table_layer)
	Events.table_changed.connect(_on_table_changed)
	var tidier := LabelTidier.new()   # day 250: the names over the doors
	tidier.world = self
	add_child(tidier)
	y_sort_enabled = true        # people, trees and the café table: whoever's lower down the screen is in front
	tall_layer = TallLayer.new()
	add_child(tall_layer)
	greet_layer = GreetLayer.new()
	add_child(greet_layer)
	friend_walk = FriendWalk.new()
	friend_walk.world = self
	add_child(friend_walk)
	street_life = StreetLife.new()
	add_child(street_life)
	_set_scene(Game.scene_id if Data.scenes.has(Game.scene_id) else DEFAULT_SCENE)
	Events.era_changed.connect(_on_era_changed)
	Events.time_changed.connect(_update_light)
	Events.time_changed.connect(_update_routines)
	Events.day_started.connect(_on_day_started)
	rebuild()


## v3.2: switch to another scene (the Seine, Argenteuil, Giverny…): map, lights, people.
func load_scene(scene_id: String) -> void:
	if scene != null and scene.id == scene_id:
		return
	_set_scene(scene_id)
	rebuild()


func _set_scene(scene_id: String) -> void:
	scene = SceneMap.load_scene(scene_id)
	spots = scene.spots()
	doorsteps = scene.doorsteps()
	night_lights.setup(scene)
	fairy_lights.setup(scene, global_position)
	_lit = -1.0   # force the façades to repaint for the new scene
	queue_redraw()


func size_px() -> Vector2:
	return Vector2(scene.width() * T, scene.height() * T)


func _on_era_changed(_e: String) -> void:
	if scene != null and scene.has_era_maps():
		_set_scene(scene.id)   # day 170: this quarter looks different in this era
		_unstick_player()
	rebuild()


## Day 170: if the new layout put a wall where the player stands, step to the nearest open tile.
func _unstick_player() -> void:
	if player == null or not is_solid_at(player.position):
		return
	var here := Vector2i(floori(player.position.x / T), floori(player.position.y / T))
	for r in range(1, 12):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var t := here + Vector2i(dx, dy)
				if t.x >= 0 and t.y >= 0 and t.x < scene.width() and t.y < scene.height() and not scene.is_solid(t):
					player.position = standing_at(t)
					return


func rebuild() -> void:
	_season = Weather.season()
	palette = Weather.seasonal_palette(Data.era(Game.era_id).get("palette", {}))
	_rebuild_labels()
	_spawn_npcs()
	street_life.setup(self)
	season_layer.setup(self)
	festival_layer.setup(self)
	footprints.setup(self)
	chimney_smoke.setup(self)
	lamp_moths.setup(self)
	river_mist.setup(self)
	poster_layer.setup(self)
	overheard_layer.setup(self)
	traces_layer.setup(self)
	table_layer.setup(self)
	tall_layer.setup(self)
	greet_layer.setup(self)
	_place_pet()
	queue_redraw()
	_update_light()


## Repaints the quarter when the season turns (no NPC respawn), and refreshes the weather tint.
func _on_day_started(_d: int) -> void:
	if Weather.season() != _season:
		_season = Weather.season()
		palette = Weather.seasonal_palette(Data.era(Game.era_id).get("palette", {}))
		queue_redraw()
		tall_layer.setup(self)
	_update_light()


func _draw() -> void:
	if _ground == null:
		_ground = Pixel.ground(scene.width(), scene.height(), palette, scene.ground_at)
	draw_texture(_ground, Vector2.ZERO)
	for b in scene.buildings:
		if b.has("eras") and not b["eras"].has(Game.era_id):
			continue
		draw_texture(Facades.building(b, palette, _lit), Vector2(int(b["x"]) * T, int(b["y"]) * T))
	for p in scene.props:
		if not scene.prop_in_era(p, Game.era_id):
			continue   # v3.2: e.g. the Sacré-Cœur's scaffolding only from 1875
		var kind := String(p["kind"])
		if Props.TALL.has(kind):
			continue   # tall_layer.gd: in with the people
		if kind == "bouquiniste" and _lit > 0.0:
			kind = "bouquiniste_shut"   # day 230: the green boxes are locked up for the night
		draw_texture(Props.texture(kind, palette, int(p.get("variant", 0))), Vector2(int(p["x"]) * T, int(p["y"]) * T))


func _rebuild_labels() -> void:
	for l in _labels:
		l.queue_free()
	_labels.clear()
	for loc_id in spots:
		var t: Vector2i = spots[loc_id]
		if not Data.locations.get(loc_id, {}).get("map_label", true) or not Data.location_open(loc_id, Game.era_id):
			continue   # small outdoor spots are named by the prompt when you're beside them
		var below: bool = Data.is_outdoor(loc_id)
		var door := Vector2(t.x * T + T / 2.0, t.y * T + T / 2.0)
		var l := NameTag.place(Data.location_name(loc_id, Game.era_id), door, below)
		l.set_meta("loc", loc_id)
		add_child(l)
		LabelTidier.keep_on(l, scene.width() * T)
		_labels.append(l)


func _spawn_npcs() -> void:
	for n in npc_nodes:
		n.queue_free()
	npc_nodes.clear()
	table_layer.setup(self)   # day 243: the chairs first, then who sits in them
	var hour := Game.minute / 60
	var here := people_here()
	_sort_inside(here, hour)
	for data in here:
		_spawn_one(data, hour)
	_last_hour = hour
	_last_total = Game.day * 1440 + Game.minute


func _spawn_one(data: Dictionary, hour: int) -> void:
	if data.get("character", "") == Game.character_id and Game.character_id != "":
		return  # don't meet yourself
	if data.has("requires_flag") and not Game.has_flag(data["requires_flag"]):
		return
	var npc = NpcScript.new()
	npc.npc_id = data["id"]
	npc.world = self
	var loc := want_for(data, hour)
	npc.loc_id = loc
	var haunt: String = data.get("haunt", "cafe")
	add_child(npc)
	npc.inside = _inside.has(data["id"])
	npc.place_at(_in_front(loc) if npc.inside else spot_for(data["id"], haunt if loc == "off" else loc), loc != "off" and not npc.inside)
	npc_nodes.append(npc)
	take_seat(npc)


## Day 250: who's inside this hour (systems/whereabouts.gd). In the country everybody's out of doors.
var _inside := {}


func _sort_inside(here: Array, hour: int) -> void:
	_inside = {}
	Whereabouts.indoors = {}
	if not scene.residents.is_empty() or Data.scenes.get(scene.id, {}).has("residents"):
		return
	var at := {}
	for data in here:
		at[data["id"]] = want_for(data, hour)
	_inside = Whereabouts.sort(at)
	for id in _inside:
		if not Whereabouts.indoors.has(at[id]):
			Whereabouts.indoors[at[id]] = []
		Whereabouts.indoors[at[id]].append(id)


## Day 250: where somebody stands who's walked you to a place: beside the way in, not on it.
func beside(loc_id: String) -> Vector2i:
	var t: Vector2i = spots.get(loc_id, Vector2i(20, 6)) + (Vector2i(2, 1) if not Data.is_outdoor(loc_id) else Vector2i(2, 0))
	return _nearest_walkable(t)


func _in_front(loc_id: String) -> Vector2i:
	return _nearest_walkable(spots.get(loc_id, Vector2i(20, 6)) + Vector2i(0, 1))


## Day 243: somebody at your table sits down in their own chair.
func take_seat(npc: Node2D) -> void:
	if npc.loc_id != Table.PLACE or not table_layer.here():
		return
	var i := Table.seated().find(npc.npc_id)
	if i >= 0:
		npc.sit(table_layer.seat_position(i), table_layer.faces_left(i))


## Somebody has joined the table or left it: they come, or go, now.
func _on_table_changed() -> void:
	if scene == null or not table_layer.here():
		return
	table_layer.setup(self)
	for data in people_here():
		if not npc_nodes.any(func(n): return n.npc_id == data["id"]):
			_spawn_one(data, Game.minute / 60)
	_last_hour = -1
	_update_routines()


## Day 243: are you standing at your own place?
func at_your_table(p: Vector2) -> bool:
	return spots.has(Table.PLACE) and tile_of(p) == spots[Table.PLACE]


## v3.2: who is in this scene in this era. A scene with "residents" shows only them
## ({npc, at, eras}); the Seine shows the era's people except those who live in a scene.
func people_here() -> Array:
	return _people_here().filter(func(d): return Game.character_id == "" or d.get("character", "") != Game.character_id)   # don't meet yourself


func _people_here() -> Array:
	var out: Array = []
	# Day 176: only a scene with no "residents" list at all (the Seine) shows the whole era;
	# a place that lists none (backstage, the printer's…) has nobody unless the story brings them.
	if scene.residents.is_empty() and not Data.scenes.get(scene.id, {}).has("residents"):
		for data in Data.npcs_in_era(Game.era_id):
			if not data.get("scene_only", false) or (table_layer != null and table_layer.here() and Table.seated().has(data["id"])):
				out.append(data)   # day 243: people from elsewhere come in for the evening
		return out
	for r in scene.residents:
		if r.get("eras", []).has(Game.era_id) and Data.npcs.has(r["npc"]):
			out.append(Data.npcs[r["npc"]])
	return out


## Where someone wants to be at this hour: their routine in Paris; in a scene with residents,
## their place there while they're up ("off" at night all the same).
func want_for(data: Dictionary, hour: int) -> String:
	if Invitations.expects(String(data.get("id", ""))) and spots.has(Invitations.place(String(data["id"]))):
		return Invitations.place(String(data["id"]))   # day 249: whoever asked you to supper is there, waiting
	if table_layer != null and table_layer.here():   # day 243: the evening at your table comes first
		if Table.chair_for(String(data.get("id", "")), Game.minute) >= 0:
			return Table.PLACE
		if data.get("scene_only", false) and scene.residents.is_empty():
			return "off"
	var want := Whereabouts.want(data, hour)
	if want == "off":
		return "off"
	for r in scene.residents:
		if r["npc"] == data.get("id", ""):
			return String(r["at"])
	return want


## The tile where an NPC stands when "at" a location: just outside its door, spread out a
## little so several people at the same place don't stack on one tile.
func spot_for(npc_id: String, loc_id: String) -> Vector2i:
	if loc_id == Table.PLACE and table_layer != null and table_layer.here():
		var chair := Table.seated().find(npc_id)
		return table_layer.seat_tile(chair) if chair >= 0 else spots[loc_id]
	var base: Vector2i = spots.get(loc_id, Vector2i(20, 6))
	if not Data.is_outdoor(loc_id):
		base += Vector2i(0, 1)
	# Day 250: a place of their own, clear of the doors and of each other.
	var taken := {}      # tile -> is it somebody at the same place?
	for n in npc_nodes:
		if n.npc_id != npc_id and not n.inside and n.loc_id != "off":
			taken[n.path.back() if not n.path.is_empty() else n.home] = n.loc_id == loc_id
	var free: Array = []
	for dy in range(0, 4):
		for dx in range(-4, 5):
			var t := base + Vector2i(dx, dy)
			if is_solid_tile(t) or is_reserved(t) or taken.has(t) or taken.keys().any(func(o): return taken[o] and absi(o.x - t.x) <= 1 and o.y == t.y):
				continue
			free.append(t)
	if free.is_empty():
		return _nearest_walkable(base)
	free.sort_custom(func(a, b): return _apart(a, base) < _apart(b, base))
	return free[absi(hash(npc_id)) % mini(8, free.size())]


## How far along the pavement: a step sideways is nearer than a step into the road.
static func _apart(t: Vector2i, base: Vector2i) -> float:
	return absf(t.x - base.x) + absf(t.y - base.y) * 1.7 + t.x * 0.001


## Day 243: the chairs at your table are kept for the people who sit in them. Day 250: and so is the way in.
func is_reserved(t: Vector2i) -> bool:
	return doorsteps.has(t) or table_layer != null and table_layer.is_reserved(t)


## Re-routes NPCs whenever the hour changes. After a long jump in time (sleep, hospital)
## they are simply placed where their routine says they should be.
func _update_routines() -> void:
	var hour := Game.minute / 60
	var total := Game.day * 1440 + Game.minute
	var jumped := _last_total >= 0 and total - _last_total > 45
	_last_total = total
	if hour == _last_hour and not jumped:
		return
	if hour != _last_hour and (hour == Table.FROM / 60 or hour == Table.UNTIL / 60 or hour == Table.FROM / 60 - 1 or jumped):
		table_layer.setup(self)   # day 243: glasses out, chairs up
	_last_hour = hour
	_sort_inside(people_here(), hour)
	for n in npc_nodes:
		if n.led:
			continue   # day 250: they're showing you round
		var data: Dictionary = Data.npcs.get(n.npc_id, {})
		var want := want_for(data, hour)
		var goes_in: bool = _inside.has(n.npc_id)
		if want == n.loc_id and goes_in == n.inside and not jumped:
			continue
		var was_in: bool = n.inside
		n.inside = goes_in
		var haunt: String = data.get("haunt", "cafe")
		var dest := home_spot(n.npc_id) if want == "off" else (_in_front(want) if goes_in else spot_for(n.npc_id, want))
		if jumped:
			n.place_at(dest, want != "off" and not goes_in)
		elif want == "off" or goes_in:
			if was_in:
				n.place_at(_in_front(n.loc_id), true)
			elif n.loc_id == "off":
				n.place_at(home_spot(n.npc_id), true)
			n.walk_route(find_path(tile_of(n.position), dest), true)
		else:
			if n.loc_id == "off":   # morning: they come in from home
				n.place_at(home_spot(n.npc_id), true)
			elif was_in:
				n.place_at(_in_front(n.loc_id), true)
			n.walk_route(find_path(tile_of(n.position), dest), false)
		n.loc_id = want
		if n.path.is_empty():
			take_seat(n)


## v3: where an NPC goes at night — their own door if it's on this street, otherwise the
## edge of the map towards their quarter (data/npcs.json "home", the scene's "exits").
func home_spot(npc_id: String) -> Vector2i:
	for r in scene.residents:   # v3.2: in the country, residents go home to their place there
		if r["npc"] == npc_id and r.has("home") and spots.has(r["home"]):
			return spot_for(npc_id, r["home"])
	var home: Dictionary = Data.npc_home(npc_id)
	if home.has("door") and spots.has(home["door"]):
		return spot_for(npc_id, home["door"])
	var ex: Array = scene.exits.get(home.get("exit", ""), [])
	if ex.size() == 2:
		return _nearest_walkable(Vector2i(int(ex[0]), int(ex[1])))
	return spot_for(npc_id, Data.npcs.get(npc_id, {}).get("haunt", "cafe"))


## Day 250: where you stand on a tile with both feet on it (and none on the next one).
func standing_at(t: Vector2i) -> Vector2:
	return Vector2(t * T) + Vector2(8, 8)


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
	if t.y < 0 or t.y >= scene.height() or t.x < 0 or t.x >= scene.width():
		return "#"
	return scene.char_at(t)


func is_solid_tile(t: Vector2i) -> bool:
	return scene.is_solid(t)


func is_solid_at(p: Vector2) -> bool:
	return scene.blocks(p)


## The location the player at `p` can use, or "".
func location_near(p: Vector2) -> String:
	var here := Vector2i(floori(p.x / T), floori(p.y / T))
	for loc_id in spots:
		var s: Vector2i = spots[loc_id]
		if not Data.location_open(loc_id, Game.era_id):
			continue   # day 122: e.g. La Coupole before 1927
		if Data.is_outdoor(loc_id):
			if absi(s.x - here.x) <= 1 and absi(s.y - here.y) <= 1:
				return loc_id
		elif absi(s.x - here.x) <= 1 and here.y == s.y + 1:
			return loc_id
	return ""


## Day 122: the historical caption of a street prop beside the player, or "".
func note_near(p: Vector2) -> String:
	var yours: String = traces_layer.note_near(p)   # day 241
	return yours if yours != "" else scene.note_near(Vector2i(floori(p.x / T), floori(p.y / T)), Game.era_id)


## Day 250: what A does where you're standing: {"kind": "table" | "npc" | "door", "npc": node, "loc": id}, or {}.
## Your own chair first; then, on a doorstep, the door, whoever's passing; anywhere else, whoever's nearest.
func at_hand(p: Vector2) -> Dictionary:
	if at_your_table(p):
		var later := FirstSteps.shut_place(Table.PLACE)      # its day hasn't come
		return {"kind": "table", "loc": Table.PLACE} if later == "" else {"kind": "later", "loc": Table.PLACE, "text": later}
	var loc := location_near(p)
	if loc != "" and FirstSteps.shut_place(loc) != "":
		return {"kind": "later", "loc": loc, "text": FirstSteps.shut_place(loc)}
	if loc != "" and doorsteps.get(tile_of(p), "") == loc:
		return {"kind": "door", "loc": loc}
	var npc := npc_near(p)
	if npc != null:
		return {"kind": "npc", "npc": npc}
	return {"kind": "door", "loc": loc} if loc != "" else {}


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
	var c := Daylight.sky(m)
	night_lights.set_amount(Daylight.lamps(m))
	fairy_lights.set_amount(Daylight.lamps(m))
	var lit := Facades.window_share(m)
	if not is_equal_approx(lit, _lit):
		_lit = lit
		queue_redraw()
	var tint := Color(palette.get("tint", "#ffffff"))
	_light.color = c * tint * Weather.tint_multiplier()


## Day 214: the life's own animal, if it has one (Basket, F. Puss, Babou).
func _place_pet() -> void:
	if pet != null and is_instance_valid(pet):
		pet.queue_free()
	pet = null
	var p: Dictionary = PetScript.mine()
	if p.is_empty():
		return
	pet = PetScript.new()
	add_child(pet)
	pet.setup(self, p)
