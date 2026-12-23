extends RefCounted
## Day 211: keepsakes (data/keepsakes.json). When a story step in a life is done, an object from
## that life comes to you: Carjat's photograph, Sido's letters, Algren's ring. The journal's
## Letters page keeps them. Hooked into main.gd on plot_advanced; remove that line and nothing
## else changes.

const PATH := "res://data/keepsakes.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## The story whose steps bring this life's keepsakes: the life's own, or its later chapter.
static func plot_id() -> String:
	if Game.character_id == "custom":
		return "custom_bohemian"   # day 217: a life of your own keeps things too
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	if Game.character_id != "custom" and Game.era_id != native:
		return "%s_%s" % [Game.character_id, Game.era_id]
	return Game.character_id


static func mine() -> Array:
	var pid := plot_id()
	if pid != Game.character_id:
		return cfg().get("chapters", {}).get(pid, [])   # day 212: later chapters have one each
	return cfg().get("lives", {}).get(Game.character_id, [])


## The keepsakes you have, in story order.
static func kept() -> Array:
	var out := []
	for k in mine():
		if Game.has_flag("keepsake:" + String(k["id"])):
			out.append(k)
	return out


## After a story step: hand over anything whose step is now done. Returns how many came.
static func check() -> int:
	var n := 0
	for k in mine():
		var id := String(k["id"])
		if Game.has_flag("keepsake:" + id):
			continue
		if Game.count("step_done:%s:%s" % [plot_id(), String(k["after"])]) > 0:
			Game.set_flag("keepsake:" + id)
			Events.toast.emit("A keepsake: %s." % k["name"])
			n += 1
	return n
