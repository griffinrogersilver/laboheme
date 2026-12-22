extends RefCounted
## Day 210: each life's real daily habit (data/routines.json): Monet at the water by first
## light, Hemingway's mornings, Lautrec's nights at the cabarets, Beauvoir at the Flore at nine.
## Open one of the habit's places during its hours and it counts for the day: a small lift to a
## need, a card the first time, and on the seventh day a second card when it has become yours
## (+2 reputation). Hooked in by one line in main.gd (location_opened); remove it and nothing
## else changes.

const PATH := "res://data/routines.json"
const LIFT := 5.0
const SETTLED_AT := 7

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func in_hours(hour: int, from: int, to: int) -> bool:
	if from <= to:
		return hour >= from and hour < to
	return hour >= from or hour < to   # past midnight


## The habit of the current life that this place and hour fit, or {}.
static func habit_here(loc_id: String) -> Dictionary:
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	var hour := Game.minute / 60
	for h in cfg().get("habits", []):
		if h.get("life", "") != Game.character_id:
			continue
		if not (h.get("eras", [native]) as Array).has(Game.era_id):
			continue
		if (h.get("places", []) as Array).has(loc_id) and in_hours(hour, int(h["from"]), int(h["to"])):
			return h
	return {}


## Called when a place is opened. Returns true if a habit counted today.
static func on_location(loc_id: String) -> bool:
	var h := habit_here(loc_id)
	if h.is_empty():
		return false
	var id := String(h["id"])
	var day_key := "routine_day:" + id
	if Game.count(day_key) == Game.day:
		return false
	Game.bump(day_key, Game.day - Game.count(day_key))   # remember the day it last counted
	Game.bump("routine:" + id)
	var need := String(h.get("need", "inspiration"))
	if Game.needs.has(need):
		Game.needs[need] = minf(100.0, float(Game.needs[need]) + LIFT)
	var n := Game.count("routine:" + id)
	if n == 1:
		Events.story_card.emit(String(h.get("title", "")), String(h.get("text", "")))
	elif n == SETTLED_AT:
		Game.reputation = clampf(Game.reputation + 2.0, 0.0, 100.0)
		Events.story_card.emit(String(h.get("title", "")), String(h.get("settled", "")))
	else:
		Events.toast.emit("%s (day %d)" % [h.get("title", ""), n])
	return true
