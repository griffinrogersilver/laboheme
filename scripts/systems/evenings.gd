extends RefCounted
## Day 247: the same night from the other chair (data/evenings.json). Nine short evenings, each told
## from two or three lives. Finishing a life opens its evening for good, on the title screen and at
## Ondine's café. What people say and do is the same from every chair; what they notice isn't. And what
## you choose in one chair is what the others see when you sit in theirs.
## Kept in user://evenings.json: {"done": {evening: {chair: {beat: option}}}}, open ones in the unlocks file.

const SaveLoad = preload("res://scripts/systems/save_load.gd")
const PATH := "res://data/evenings.json"
const HANDLES := ["sit_evening"]

static var kept_path := "user://evenings.json"
static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func all() -> Array:
	return cfg().get("evenings", [])


static func evening(id: String) -> Dictionary:
	for e in all():
		if e["id"] == id:
			return e
	return {}


## The evening a life is in, or {}.
static func of_life(character_id: String) -> Dictionary:
	for e in all():
		if (e["chairs"] as Array).has(character_id):
			return e
	return {}


static func chair_name(e: Dictionary, chair: String) -> String:
	return String(person(e, chair).get("name", chair))


## {name, look, who} for somebody in an evening: a life of the game, or somebody only met here.
static func person(e: Dictionary, who: String) -> Dictionary:
	if e.get("extra", {}).has(who):
		return e["extra"][who]
	var c: Dictionary = Data.characters.get(who, {})
	var look: Dictionary = (c.get("look", {}) as Dictionary).duplicate()
	look.erase("by_era")
	return {"name": c.get("name", who), "look": look, "who": ""}


# --- which are open --------------------------------------------------------------------------------------

static func is_open(id: String) -> bool:
	var u := SaveLoad.unlocks()
	if u.has("evening:" + id):
		return true
	for c in evening(id).get("chairs", []):   # day 249: a life finished before there were evenings opened its art
		if u.has("gallery:" + String(c)) and String(of_life(String(c)).get("id", "")) == id:
			return true
	return false


static func any_open() -> bool:
	return all().any(func(e): return is_open(e["id"]))


## A life's own story is finished (Plots): its evening opens.
static func on_plot_done(pid: String) -> void:
	var e := of_life(pid)
	if e.is_empty() or SaveLoad.unlocks().has("evening:" + String(e["id"])):
		return
	SaveLoad.add_unlock("evening:" + String(e["id"]), String(cfg()["opened"]).replace("{title}", String(e["title"])).replace("{date}", String(e["date"])))


## "Arthur Rimbaud or Paul Verlaine"
static func who_opens(e: Dictionary) -> String:
	var names: Array = (e["chairs"] as Array).filter(func(c): return Data.characters.has(c)).map(func(c): return chair_name(e, c))
	return String(names[0]) if names.size() == 1 else ", ".join(PackedStringArray(names.slice(0, names.size() - 1))) + " or " + String(names[-1])


# --- what was chosen ----------------------------------------------------------------------------------------------

static func kept() -> Dictionary:
	if not FileAccess.file_exists(kept_path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(kept_path))
	return parsed if parsed is Dictionary else {}


static func played(id: String, chair: String) -> bool:
	return kept().get(id, {}).has(chair)


static func all_chairs(id: String) -> bool:
	var e := evening(id)
	return not e.is_empty() and (e["chairs"] as Array).all(func(c): return played(id, c))


static func keep(id: String, chair: String, choices: Dictionary) -> void:
	var k := kept()
	if not k.has(id):
		k[id] = {}
	k[id][chair] = choices
	var f := FileAccess.open(kept_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(k))
		f.close()


## What somebody else does at this moment: what you did when that chair was yours, or the first way.
static func option_of(e: Dictionary, beat: int) -> Dictionary:
	var b: Dictionary = e["beats"][beat]
	var chosen := String(kept().get(e["id"], {}).get(b["do"], {}).get(str(beat), ""))
	for o in b["options"]:
		if o["id"] == chosen:
			return o
	return b["options"][0]


## The evening from one chair, moment by moment:
##   {kind: "say", who, text} {kind: "act", text} {kind: "see", text} {kind: "choose", beat, options}
## Somebody else's choice comes as what they do, and what you make of it.
static func moments(id: String, chair: String) -> Array:
	var e := evening(id)
	var out: Array = []
	for i in (e["beats"] as Array).size():
		var b: Dictionary = e["beats"][i]
		if b.has("say"):
			out.append({"kind": "say", "who": b["say"][0], "text": b["say"][1]})
		elif b.has("act"):
			out.append({"kind": "act", "text": b["act"]})
		elif b.has("see"):
			out.append({"kind": "see", "text": b["see"][chair]})
		elif b["do"] == chair:
			out.append({"kind": "choose", "beat": i, "options": b["options"]})
		else:
			var o := option_of(e, i)
			out.append({"kind": "act", "who": b["do"], "text": o["out"]})
			out.append({"kind": "see", "text": o["seen"][chair]})
	return out


# --- at Ondine's (see action_providers.gd) ------------------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	if loc_id != "horloge" or not any_open():
		return []
	return [{"id": "sit_evening", "label": String(cfg()["at_ondines"]), "location": loc_id, "minutes": 0, "special": "sit_evening",
		"hint": String(cfg()["head"]) + "."}]


static func blocker(_a: Dictionary) -> String:
	return ""


static func perform(_a: Dictionary) -> String:
	Events.evenings_opened.emit()
	return ""
