extends RefCounted
## Day 211: the year's festivals (data/festivals.json): Mi-Carême, the first of May, the
## Fourteenth of July, Christmas, New Year's Day, each on its day of the game's calendar and
## only in the eras that kept it. In the morning a card says what's on; the festival layer
## (world/festival_layer.gd) dresses the street. Hooked into main.gd on day_started.

const PATH := "res://data/festivals.json"
const Weather = preload("res://scripts/systems/weather.gd")

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func day_in_season() -> int:
	var per := int(Data.weather.get("days_per_season", 14))
	return (Game.day - 1) % per


## Today's festival in this era, or {}.
static func today() -> Dictionary:
	for f in cfg().get("festivals", []):
		if f["season"] == Weather.season() and int(f["day"]) == day_in_season() and (f["eras"] as Dictionary).has(Game.era_id):
			return f
	return {}


static func decor() -> String:
	return String(today().get("decor", ""))


## Day 236: whom this life remembers on All Saints' Day, or "".
static func remembered() -> String:
	if String(today().get("id", "")) != "toussaint":
		return ""
	return String(cfg().get("remember", {}).get(Game.character_id, {}).get(Game.era_id, ""))


static func morning() -> bool:
	var f := today()
	if f.is_empty():
		return false
	Events.story_card.emit(String(f["name"]), String(f["eras"][Game.era_id]))
	var dead := remembered()
	if dead != "":
		Events.story_card.emit("Your own dead", dead)
	Game.change_need("social", float(f.get("social", 6.0)))   # day 236: nothing festive about All Saints'
	Game.log_event(String(f["name"]) + ".")
	return true
