extends RefCounted
## Day 212: your birthday (data/birthdays.json). The real date is mapped onto the game's
## calendar the same way the festivals are (Spring is March to May, and so on; the Fourteenth of
## July lands on Summer day 6). On the morning, a card with your age that year and a small treat.
## Hooked into main.gd on day_started; remove that line and nothing else changes.

const PATH := "res://data/birthdays.json"
const Weather = preload("res://scripts/systems/weather.gd")
const Festivals = preload("res://scripts/systems/festivals.gd")
const SEASON_START := {"Spring": 3, "Summer": 6, "Autumn": 9, "Winter": 12}

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func mine() -> Dictionary:
	return cfg().get("lives", {}).get(Game.character_id, {})


## A real month and day as [season, day in season].
static func game_date(month: int, day: int) -> Array:
	var per := int(Data.weather.get("days_per_season", 14))
	for s in SEASON_START:
		var into := (month - int(SEASON_START[s]) + 12) % 12
		if into < 3:
			return [s, int((into * 31 + day - 1) * per / 93)]
	return ["Spring", 0]


static func is_today() -> bool:
	var b := mine()
	if b.is_empty():
		return false
	var parts := String(b["born"]).split("-")
	var gd := game_date(int(parts[1]), int(parts[2]))
	return gd[0] == Weather.season() and int(gd[1]) == Festivals.day_in_season()


## Age that year (the era's year).
static func age() -> int:
	var b := mine()
	if b.is_empty():
		return 0
	var parts := String(b["born"]).split("-")
	return int(Game.era_id) - int(parts[0])


static func morning() -> bool:
	if not is_today() or Game.has_flag("birthday:%s:%d" % [Game.era_id, Game.day]):
		return false
	Game.set_flag("birthday:%s:%d" % [Game.era_id, Game.day])
	var b := mine()
	Game.change_need("social", 20.0)
	Game.change_need("inspiration", 10.0)
	Game.bump("birthdays")
	Events.story_card.emit("Your birthday", "You are %d today. %s" % [age(), b["line"]])
	return true
