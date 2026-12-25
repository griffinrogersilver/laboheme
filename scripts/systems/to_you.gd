extends RefCounted
## Day 249: what people say about you, said to your face. A line in npcs.json is written as anybody
## would hear it: Theo tells a stranger that Vincent paints six canvases a week. Vincent he tells "You
## paint six canvases a week. I sell none of them. Yet." (data/to_you.json, by life.) Used wherever
## somebody speaks one of their own lines: talking to them, and the evening at your table.

const PATH := "res://data/to_you.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## The line as you hear it.
static func said(line: String) -> String:
	return String(cfg().get("lines", {}).get(Game.character_id, {}).get(line, line))


## Everything somebody might say to you today: their lines in this era, or what they only tell a friend.
static func lines_of(npc_id: String, close: bool = false) -> Array:
	var n: Dictionary = Data.npcs.get(npc_id, {})
	var key := "lines_close" if close else "lines"
	var now: Dictionary = n.get("lines_close_by_era" if close else "lines_by_era", {})
	return now.get(Game.era_id, n.get(key, []))


## A line in the middle of a sentence: “Everyone pays eventually,” says Père Tanguy.
static func quoted(line: String, who: String) -> String:
	var l := line.strip_edges()
	if l.ends_with(".") and not l.ends_with("..."):
		l = l.left(l.length() - 1) + ","
	return "“%s” says %s." % [l, who]
