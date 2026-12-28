extends RefCounted
## Day 250: how you are, in words. The five needs, your mood and whatever else is acting on you, each with
## what it's called just now, what it does and what helps (data/how_you_are.json). The screen, the journal
## and the first warnings all read from here, so a thing has one name everywhere.
##   HowYouAre.need("hunger")  {id, name, value, word, state, does, helps}
##   HowYouAre.now()           what's acting on you: [{id, name, good, does, helps}], the most urgent first
##   HowYouAre.news()          anything in now() that this life hasn't been told about yet
## The numbers are the ones the rules use: needs_system.gd, leveling.gd, bargain.gd, economy.gd.

const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Bargain = preload("res://scripts/systems/bargain.gd")
const PATH := "res://data/how_you_are.json"
const GOOD := "good"
const FINE := "fine"
const LOW := "low"
const BAD := "bad"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func name_of(key: String) -> String:
	return String(cfg()["needs"].get(key, {}).get("name", key.capitalize()))


## A need as it stands: which of its four states, and the words for it.
static func need(key: String) -> Dictionary:
	var n: Dictionary = cfg()["needs"][key]
	var v := float(Game.needs.get(key, 0.0))
	var at := 3
	for i in 3:
		if v >= float(n["from"][i]):
			at = i
			break
	return {"id": key, "name": n["name"], "value": v, "word": n["words"][at], "state": [GOOD, FINE, LOW, BAD][at],
		"does": n["does"][at], "falls": n["falls"], "helps": n["helps"], "low": n["low"], "from": n["from"]}


static func mood() -> Dictionary:
	var m := Needs.mood()
	for w in cfg()["mood"]["words"]:
		if m >= float(w[0]):
			return {"value": m, "word": w[1], "does": w[2]}
	return {"value": m, "word": "", "does": ""}


static func _status(id: String, fill: Dictionary = {}) -> Dictionary:
	var s: Dictionary = cfg()["statuses"][id]
	return {"id": id, "name": String(s["name"]).format(fill), "good": bool(s.get("good", false)),
		"does": String(s["does"]).format(fill), "helps": String(s.get("helps", "")).format(fill)}


static func now() -> Array:
	var bad: Array = []
	var good: Array = []
	for k in ["health", "hunger", "energy", "inspiration", "social"]:
		var n := need(k)
		if n["state"] == BAD:
			bad.push_front(_status(k + "_bad"))
		elif n["state"] == LOW:
			bad.append(_status(k + "_low"))
	if Game.home_level <= 0:
		bad.push_front(_status("homeless"))
	elif Game.rent_arrears > 0:
		bad.push_front(_status("arrears"))
	if Bargain.owes():
		bad.append(_status("week_owed"))
	if need("inspiration")["state"] == GOOD:
		good.append(_status("inspired"))
	if Bargain.stretch() >= Bargain.STRETCH_FROM:
		good.append(_status("stretch", {"n": Bargain.stretch()}))
	if Game.partner != "":
		good.append(_status("muse", {"who": String(Data.npcs.get(Game.partner, {}).get("name", "Somebody"))}))
	return bad + good


## What this life hasn't had explained yet; asking marks the first one as told.
static func news() -> Dictionary:
	for s in now():
		var key := "status:" + String(s["id"])
		if not Game.hints_seen.has(key):
			Game.hints_seen[key] = true
			return s
	return {}


## Rent, when it's near enough to matter: "Rent on Monday: 14 ₣. You have 13 ₣." or "".
static func rent_line(within: int = 3) -> String:
	if Game.home_level <= 0:
		return ""
	var due := days_to_rent()
	if due > within:
		return ""
	var when: String = "tomorrow" if due == 1 else "in %d days" % due
	return "Rent is due %s: %s ₣. You have %s ₣." % [when, Economy.fmt(Economy.weekly_rent()), Economy.fmt(Game.money)]


static func days_to_rent() -> int:
	var d := posmod(1 - Game.day, 7)   # taken first thing on a Monday
	return 7 if d == 0 else d
