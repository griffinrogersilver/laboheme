extends RefCounted
## Day 211: the morning papers (data/headlines.json). Each morning a headline from the era,
## about something that really happened then, comes up as a toast and goes in the log. Hooked
## into main.gd on day_started; remove the line and nothing else changes.

const PATH := "res://data/headlines.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## Today's headline in this era (they come round in turn, one a day).
static func today() -> String:
	var list: Array = cfg().get("eras", {}).get(Game.era_id, [])
	if list.is_empty():
		return ""
	return String(list[(Game.day - 1) % list.size()])


static func morning() -> String:
	var h := today()
	if h == "":
		return ""
	Events.toast.emit("The morning papers: " + h)
	Game.log_event("The papers: " + h)
	return h
