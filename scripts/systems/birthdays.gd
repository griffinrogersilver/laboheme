extends RefCounted
## Day 212: your birthday (data/birthdays.json). The real date is mapped onto the game's
## calendar the same way the festivals are (Spring is March to May, and so on; the Fourteenth of
## July lands on Summer day 6). On the morning, a card with your age that year and a small treat.
## Hooked into main.gd on day_started; remove that line and nothing else changes.

const PATH := "res://data/birthdays.json"
const Weather = preload("res://scripts/systems/weather.gd")
const Festivals = preload("res://scripts/systems/festivals.gd")
const Table = preload("res://scripts/systems/table.gd")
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


## Age that year (the era's year). Day 248: the game's year begins in March, so a birthday in January or
## February is already next year's; so is one that had gone by when the story begins ("late": Baker landed
## in September). And a second winter in the same Paris makes one a year older.
static func age() -> int:
	var b := mine()
	if b.is_empty():
		return 0
	var parts := String(b["born"]).split("-")
	var before := 0
	for f in Game.flags:
		before += 1 if String(f).begins_with("birthday:%s:" % Game.era_id) else 0
	return int(Game.era_id) - int(parts[0]) + (1 if int(parts[1]) < 3 or b.get("late", false) else 0) + maxi(0, before - 1)


static func morning() -> bool:
	if not is_today() or Game.has_flag("birthday:%s:%d" % [Game.era_id, Game.day]):
		return false
	Game.set_flag("birthday:%s:%d" % [Game.era_id, Game.day])
	var b := mine()
	Game.change_need("social", 20.0)
	Game.change_need("inspiration", 10.0)
	Game.bump("birthdays")
	Events.story_card.emit("Your birthday", "You are %d today. %s" % [age(), b.get("then", {}).get(Game.era_id, b["line"])])   # day 249: "then", years later
	return true


## Day 212: friends' birthdays ("friends" in birthdays.json, real dates). In the morning a line
## says whose it is; talk to them that day to wish them well, for a closer friendship.
const WISH := 8


static func is_on(born: String) -> bool:
	var parts := born.split("-")
	var gd := game_date(int(parts[1]), int(parts[2]))
	return gd[0] == Weather.season() and int(gd[1]) == Festivals.day_in_season()


## People of this era (not you) whose birthday it is today.
static func friends_today() -> Array:
	var out := []
	var fr: Dictionary = cfg().get("friends", {})
	for id in fr:
		if String(Data.npcs.get(id, {}).get("character", id)) == Game.character_id or not is_on(String(fr[id])):
			continue   # day 249: nor you as you were, or will be ("monet_old")
		var eras: Array = Data.npcs.get(id, {}).get("eras", [])
		if eras.has(Game.era_id) and int(String(fr[id]).substr(0, 4)) < int(Game.era_id):
			out.append(id)
	return out


static func friends_morning() -> int:
	var ids := friends_today()
	for id in ids:
		Events.toast.emit("It's %s's birthday today." % Table.name_of(id))
	return ids.size()


static func on_talk(npc_id: String) -> bool:
	var key := "wished:%s:%s:%d" % [npc_id, Game.era_id, Game.day]
	if not friends_today().has(npc_id) or Game.has_flag(key):
		return false
	Game.set_flag(key)
	Game.relationships[npc_id] = clampi(Game.relationship(npc_id) + WISH, -100, 100)
	Events.toast.emit("You wish %s a happy birthday." % Table.name_of(npc_id))
	return true



## Day 230: a year (four seasons) since you first met a friend: a line in the morning, and the
## friendship warms a little.
static func anniversaries() -> Array:
	var per := int(Data.weather.get("days_per_season", 14))
	var year := per * 4
	var out := []
	for f in Game.flags:
		var parts := String(f).split(":")
		if parts.size() == 5 and parts[0] == "met" and parts[2] == Game.era_id:
			var d := Game.day - int(parts[3])
			if d > 0 and d % year == 0 and Game.relationship(parts[1]) >= 25:
				out.append(parts[1])
	return out


static func anniversary_morning() -> int:
	var ids := anniversaries()
	for id in ids:
		Game.relationships[id] = clampi(Game.relationship(id) + 3, -100, 100)
		Events.toast.emit("A year ago today you first met %s." % Table.name_of(id))
	return ids.size()
