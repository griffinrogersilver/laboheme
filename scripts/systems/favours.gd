extends RefCounted
## Day 212: favours (data/favours.json). Every few days a friend from your life asks something
## small: Verlaine wants a Baudelaire from the quays, Camille needs the grocer paid, Zelda wants
## you at the cabaret with money. Do it at that place for a little reward and a closer friend.
## In the life's own era, and one in each later chapter. Hooked into main.gd on day_started and as an action provider.

const Letters := preload("res://scripts/systems/letters.gd")
const PATH := "res://data/favours.json"
const HANDLES := ["do_favour"]
const EVERY := 6
const FRIENDSHIP := 10
const Plots = preload("res://scripts/systems/plots.gd")

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func mine() -> Array:
	if Game.character_id == "custom":   # a life of your own: the regulars of whichever era you chose
		return cfg().get("lives", {}).get("custom", []).filter(func(f): return String(f.get("era", "")) == Game.era_id)
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	if Game.era_id != native:
		return cfg().get("chapters", {}).get("%s_%s" % [Game.character_id, Game.era_id], [])   # later chapters
	return cfg().get("lives", {}).get(Game.character_id, [])


static func active() -> Dictionary:
	for f in mine():
		if Game.has_flag("favour_asked:" + String(f["id"])) and not Game.has_flag("favour_done:" + String(f["id"])):
			return f
	return {}


static func morning() -> bool:
	if not active().is_empty() or Game.day < 3 or Game.day - Game.count("favour_last_day") < EVERY:
		return false
	for f in mine():
		if f.has("after") and Game.count("step_done:" + String(f["after"])) <= 0:   # day 249: nobody asks before you've met
			continue
		if Game.character_id == "custom" and Game.count("talk:" + String(f.get("npc", ""))) <= 0:   # you came to Paris knowing nobody
			continue
		if not Game.has_flag("favour_asked:" + String(f["id"])) and not load("res://scripts/systems/table.gd").is_cross(String(f.get("npc", ""))):   # day 249: not while they're not speaking to you
			Game.set_flag("favour_asked:" + String(f["id"]))
			Game.bump("favour_last_day", Game.day - Game.count("favour_last_day"))
			Events.toast.emit("%s %s a favour: \"%s\"" % [f["from"], "ask" if f.get("many", false) else "asks", f["ask"]])
			Game.log_event("%s asked a favour." % f["from"])
			return true
	return false


static func actions_at(loc_id: String) -> Array:
	var f := active()
	if f.is_empty() or String(f["at"]) != loc_id:
		return []
	return [{"id": "do_favour", "label": "%s (for %s)" % [f["label"], Letters.mid_sentence(String(f["from"]))], "special": "do_favour", "location": loc_id, "minutes": 60}]


static func blocker(_a: Dictionary) -> String:
	var cost := -float(active().get("effects", {}).get("money", 0.0))
	if cost > 0.0 and Game.money < cost:
		return "You need %d francs for that." % int(cost)
	return ""


static func perform(_a: Dictionary) -> String:
	var f := active()
	if f.is_empty():
		return ""
	Game.set_flag("favour_done:" + String(f["id"]))
	Game.bump("favours_done")
	Plots.apply_rewards(f.get("effects", {}))
	var npc := String(f.get("npc", ""))
	if npc != "":
		Game.relationships[npc] = clampi(Game.relationship(npc) + FRIENDSHIP, -100, 100)
	Events.story_card.emit("A favour for %s" % Letters.mid_sentence(String(f["from"])), String(f["done"]))
	_all_done()
	return ""


## Day 228: once you've done every favour in a life, word gets round that you're a good friend.
static func _all_done() -> bool:
	var m := mine()
	if m.is_empty() or Game.has_flag("favours_all:%s:%s" % [Game.character_id, Game.era_id]):
		return false
	for f in m:
		if not Game.has_flag("favour_done:" + String(f["id"])):
			return false
	Game.set_flag("favours_all:%s:%s" % [Game.character_id, Game.era_id])
	Game.reputation = clampf(Game.reputation + 3.0, 0.0, 100.0)
	Events.toast.emit("Word gets round: you're the friend people can count on.")
	Game.log_event("Every favour done. People know they can count on you.")
	return true


## For the journal: what's been asked and done.
static func journal_lines() -> Array:
	var out := []
	for f in mine():
		var id := String(f["id"])
		if Game.has_flag("favour_done:" + id):
			out.append("%s — %s (done)" % [f["from"], f["label"]])
		elif Game.has_flag("favour_asked:" + id):
			out.append("%s — %s (%s)" % [f["from"], f["label"], Data.at_place(String(f["at"]), Game.era_id)])
	return out
