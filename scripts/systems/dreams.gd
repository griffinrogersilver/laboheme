extends RefCounted
## Day 216: dreams (data/dreams.json). One night in three you remember a dream when you wake,
## from the images of your life. Invented, and listed in FACT_AND_FICTION. Called from the
## sleep action in careers.gd.

const PATH := "res://data/dreams.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func mine() -> Array:
	return cfg().get("lives", {}).get(Game.character_id, cfg().get("lives", {}).get("custom", []))


## Tonight's dream, or "" (two nights in three).
static func tonight() -> String:
	var d := mine()
	if d.is_empty() or (Game.day + hash(Game.character_id)) % 3 != 0:
		return ""
	var n := Game.count("dreams")
	Game.bump("dreams")
	Game.log_event("A dream.")
	return String(d[n % d.size()])
