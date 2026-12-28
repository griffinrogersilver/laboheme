extends RefCounted
## Day 250: what a new life needs telling (data/how_to_live.json): who you are, what you want, how you make a
## living, and who'll show you round. The opening pages (ui/life_card.gd), the journal and the friend at the
## door (systems/friend.gd) all read it from here.

const Economy = preload("res://scripts/systems/economy.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const PATH := "res://data/how_to_live.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func mine() -> Dictionary:
	return cfg()["lives"].get(Game.character_id, cfg()["anyone"])


static func who() -> String:
	return String(mine()["who"])


## What this life is about, in a sentence. It stays in the journal.
static func want() -> String:
	return String(mine()["want"])


static func calling() -> Dictionary:
	return cfg()["callings"].get(Game.career_id, {})


## The things that are true for everybody: [[id, text]].
static func everyone() -> Array:
	return (cfg()["everyone"] as Array).map(func(e): return [e[0], String(e[1]).replace("{rent}", Economy.fmt(Economy.weekly_rent())).replace("{how}", how_key())])


static func how_key() -> String:
	return {"pad": "X", "touch": "the bar itself"}.get(InputMode.mode, "H")
