extends RefCounted
## Day 213: the real life, year by year (data/timelines.json), for the journal's Stories page.
## The year you're playing in is marked; years still ahead are shown in grey.

const PATH := "res://data/timelines.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func mine() -> Array:
	return cfg().get("lives", {}).get(Game.character_id, [])


static func text() -> String:
	var t := mine()
	if t.is_empty():
		return ""
	var now := int(Game.era_id)
	var s := "[b][color=#dcae5c]The real life[/color][/b]\n"
	var marked := false
	for e in t:
		var y := int(e["year"])
		if not marked and y > now:
			s += "  [b]➤ %d — you are here[/b]\n" % now
			marked = true
		if y > now:
			s += "  [color=#8a8a8a]%d  %s[/color]\n" % [y, e["text"]]
		else:
			s += "  %d  %s\n" % [y, e["text"]]
	if not marked:
		s += "  [b]➤ %d — you are here[/b]\n" % now
	return s
