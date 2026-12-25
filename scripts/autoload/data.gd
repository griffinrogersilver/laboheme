extends Node
## Loads all game content from data/*.json. Content files are listed in
## data/manifest.json so exported builds never depend on directory listing.

var eras := {}
var era_order: Array = []
var characters := {}
var character_order: Array = []
var careers := {}
var career_order: Array = []
var plots := {}
var plot_order: Array = []
var npcs := {}
var locations := {}
var location_order: Array = []
var events: Array = []
var skills := {}
var schedules := {}
var furniture := {}
var apprentices := {}          # day 44: apprentice settings, see Apprentice
var critics := {}              # day 42: reviews after exhibitions, see Critics
var cards := {}                # v3.1: Le Jeu des Bohèmes, see scripts/systems/card_game.gd
var history := {}              # v3: history id -> {cards}, see scripts/systems/history.gd
var scenes := {}               # day 89: scene id -> map data, see scripts/world/scene_map.gd
var help: Array = []           # day 77: How to play sections, see Help
var guide: Array = []          # day 39: first-day tips, see Guide
var commissions := {}          # day 38: commission settings, see Commissions
var exhibitions: Array = []    # day 37: juried shows per era, see Exhibitions
var memoirs: Array = []        # day 36: lifetime milestones, see Memoirs
var life_threads: Dictionary = {}   # day 147: character id -> [threads], see LifeThreads
var weather := {}
var relationships_cfg := {}
var furniture_order: Array = []
var load_errors: Array = []


func _ready() -> void:
	load_all()


func load_all() -> void:
	load_errors.clear()
	var manifest = _load_json("res://data/manifest.json")
	if manifest == null:
		return
	var era_list = _load_json("res://data/eras.json")
	if era_list != null:
		for e in era_list:
			eras[e["id"]] = e
			era_order.append(e["id"])
	skills = _as_dict(_load_json("res://data/skills.json"))
	schedules = _as_dict(_load_json("res://data/schedules.json"))
	weather = _as_dict(_load_json("res://data/weather.json"))
	relationships_cfg = _as_dict(_load_json("res://data/relationships.json"))
	var appr = _load_json("res://data/apprentices.json")
	if appr is Dictionary:
		apprentices = appr
	var crit = _load_json("res://data/critics.json")
	if crit is Dictionary:
		critics = crit
	var cd = _load_json("res://data/cards.json")
	if cd is Dictionary:
		cards = cd
	for hid in manifest.get("history", []):
		var hd = _load_json("res://data/history/%s.json" % hid)
		if hd is Dictionary:
			history[hid] = hd
	for sid in manifest.get("scenes", []):
		var sc = _load_json("res://data/scenes/%s.json" % sid)
		if sc is Dictionary:
			scenes[sid] = sc
	var hp = _load_json("res://data/help.json")
	if hp is Array:
		help = hp
	var gd = _load_json("res://data/guide.json")
	if gd is Array:
		guide = gd
	var com = _load_json("res://data/commissions.json")
	if com is Dictionary:
		commissions = com
	var exh = _load_json("res://data/exhibitions.json")
	if exh is Array:
		exhibitions = exh
	var mem = _load_json("res://data/memoirs.json")
	if mem is Array:
		memoirs = mem
	var lt = _load_json("res://data/life_threads.json")
	if lt is Dictionary:
		life_threads = lt
	var furn = _load_json("res://data/furniture.json")
	if furn != null:
		for f in furn:
			furniture[f["id"]] = f
			furniture_order.append(f["id"])
	var loc_list = _load_json("res://data/locations.json")
	if loc_list != null:
		for l in loc_list:
			locations[l["id"]] = l
			location_order.append(l["id"])
	for f in manifest.get("careers", []):
		var c = _load_json("res://data/careers/%s.json" % f)
		if c != null:
			careers[c["id"]] = c
			career_order.append(c["id"])
	var char_list = _load_json("res://data/characters.json")
	if char_list != null:
		for c in char_list:
			characters[c["id"]] = c
			character_order.append(c["id"])
	var npc_list = _load_json("res://data/npcs.json")
	if npc_list != null:
		for n in npc_list:
			npcs[n["id"]] = n
	var ev = _load_json("res://data/events.json")
	if ev != null:
		events = ev
	for f in manifest.get("plots", []):
		var p = _load_json("res://data/plots/%s.json" % f)
		if p != null:
			plots[p["id"]] = p
			plot_order.append(p["id"])


func _as_dict(v) -> Dictionary:
	return v if v is Dictionary else {}


func _load_json(path: String):
	if not FileAccess.file_exists(path):
		load_errors.append("Missing data file: " + path)
		push_error("Missing data file: " + path)
		return null
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		var msg := "JSON error in %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()]
		load_errors.append(msg)
		push_error(msg)
		return null
	return json.data


## Convenience lookups ---------------------------------------------------------------

func era(id: String) -> Dictionary:
	return eras.get(id, {})


func career(id: String) -> Dictionary:
	return careers.get(id, {})


func npcs_in_era(era_id: String) -> Array:
	var out := []
	for id in npcs:
		var n: Dictionary = npcs[id]
		var n_eras: Array = n.get("eras", [])
		if n_eras.has(era_id) or n_eras.has("all"):
			out.append(n)
	return out


## Location display name for an era, e.g. "cafe" in 1872 → "Café du Rat Mort".
## Open-air places (v3): you use them standing beside them, and rain can stop work there.
## Day 122: a place that only existed in some eras ("eras" on the location; absent = always).
func location_open(loc_id: String, era_id: String) -> bool:
	var eras: Array = locations.get(loc_id, {}).get("eras", [])
	return eras.is_empty() or eras.has(era_id)


func is_outdoor(loc_id: String) -> bool:
	return bool(locations.get(loc_id, {}).get("outdoor", false))


func location_name(loc_id: String, era_id: String) -> String:
	# v3: a historical life's own address, in their own era
	if loc_id == "home" and era_id == Game.native_era:
		var ch: Dictionary = characters.get(Game.character_id, {})
		if ch.has("home"):
			return String(ch["home"].get("name", ""))
	# Day 175: a life place takes its name from the life (the stage is the Chat Noir for Satie)
	# and can change name after an event in it: {"": "Contrescarpe cellar", "kerlan:hootenanny": "…"}.
	var loc: Dictionary = locations.get(loc_id, {})
	var ln: Dictionary = loc.get("life_names", {})
	var mine = ln.get("%s:%s" % [Game.character_id, era_id], ln.get(Game.character_id, null) if era_id == Game.native_era else null)
	if mine is String:
		return mine
	if mine is Dictionary:
		var best: String = String(mine.get("", ""))
		for k in mine:
			if k != "" and Game.count("step_done:" + String(k)) > 0:
				best = String(mine[k])
		if best != "":
			return best
	if loc.get("era_names", {}).has(era_id):
		return String(loc["era_names"][era_id])
	var e := era(era_id)
	var names: Dictionary = e.get("location_names", {})
	if names.has(loc_id):
		return names[loc_id]
	return locations.get(loc_id, {}).get("name", loc_id)


## Day 249: a place in the middle of a sentence: "at the Café de Flore", "on the Quai de Bourbon". A
## location may say it its own way ("at": {"1887": "…", "": "…"} in locations.json).
const PLACED := {"Café": "at the ", "Galerie": "at the ", "Académie": "at the ", "Atelier": "at the ", "Librairie": "at the ", "Cabaret": "at the ",
	"Marché": "at the ", "Folies": "at the ", "Jardin": "in the ", "Parc": "in the ", "Place": "in the ", "Rue": "in the ", "Quai": "on the "}


func at_place(loc_id: String, era_id: String) -> String:
	var own: Dictionary = locations.get(loc_id, {}).get("at", {})
	if own.has(era_id) or own.has(""):
		return String(own.get(era_id, own.get("", "")))
	var name := location_name(loc_id, era_id)
	for article in ["The ", "A ", "An ", "Your "]:
		if name.begins_with(article):
			return "at " + name.left(1).to_lower() + name.substr(1)
	if name.begins_with("Rue "):
		return "in the rue " + name.substr(4)
	return String(PLACED.get(name.get_slice(" ", 0), "at ")) + name


## Day 151: where an NPC lives in the current era ("homes_by_era" overrides "home").
func npc_home(npc_id: String) -> Dictionary:
	var n: Dictionary = npcs.get(npc_id, {})
	return n.get("homes_by_era", {}).get(Game.era_id, n.get("home", {}))


func memoir(id: String) -> Dictionary:
	for m in memoirs:
		if m["id"] == id:
			return m
	return {}
