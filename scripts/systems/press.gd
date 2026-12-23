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


## Day 217: when your reputation passes 20, 40, 60 or 80 in an era, the next morning's paper
## is about you (the papers are real; what they say is invented).
static func about_you() -> String:
	var paper := String(cfg().get("papers", {}).get(Game.era_id, "The papers"))
	for step in cfg().get("about_you", []):
		var at := int(step[0])
		var key := "press_you:%s:%d" % [Game.era_id, at]
		if Game.reputation >= at and not Game.has_flag(key):
			var title := ""
			for w in Game.works:
				if String(w.get("era", "")) == Game.era_id and int(w.get("quality", 0)) > int(-1 if title == "" else 0):
					title = String(w.get("title", ""))
			if String(step[1]).contains("{title}") and title == "":
				continue
			Game.set_flag(key)
			return String(step[1]).replace("{paper}", paper).replace("{name}", Game.display_name).replace("{title}", title)
	return ""


static func morning() -> String:
	var you := about_you()
	if you != "":
		Events.toast.emit("The morning papers: " + you)
		Game.log_event("The papers: " + you)
		return you
	var h := today()
	if h == "":
		return ""
	Events.toast.emit("The morning papers: " + h)
	Game.log_event("The papers: " + h)
	return h
