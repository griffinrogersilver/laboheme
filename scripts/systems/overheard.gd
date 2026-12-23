extends RefCounted
## Day 212: snatches of talk (data/overheard.json). When two people who know each other stand
## close at the same haunt and you pass by, their exchange appears line by line over their
## heads. Each exchange is heard once a day. Driven from world/overheard_layer.gd.

const PATH := "res://data/overheard.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## The pair entry for two people in this era, or {}.
static func pair(a: String, b: String) -> Dictionary:
	for p in cfg().get("pairs", []):
		if String(p["era"]) == Game.era_id and ((p["a"] == a and p["b"] == b) or (p["a"] == b and p["b"] == a)):
			return p
	return {}


## The next exchange not yet heard today, or [].
static func next_talk(a: String, b: String) -> Array:
	var p := pair(a, b)
	if p.is_empty():
		return []
	var talks: Array = p["talk"]
	var key := "overheard:%s:%s:%d" % [p["a"], p["b"], Game.day]
	if Game.count(key) >= talks.size():
		return []
	var t: Array = talks[Game.count(key)]
	Game.bump(key)
	return t



## Day 213: once you have a name (reputation 20+) and a good work in this era (quality 50+), two
## strangers standing together talk about it, once a day.
const NAME_AT := 20.0
const GOOD := 50


static func best_work() -> Dictionary:
	var best := {}
	for w in Game.works:
		if String(w.get("era", "")) == Game.era_id and int(w.get("quality", 0)) >= GOOD and int(w.get("quality", 0)) > int(best.get("quality", 0)):
			best = w
	return best


static func gossip() -> Array:
	if Game.reputation < NAME_AT or Game.has_flag("gossip_day:%d" % Game.day):
		return []
	var w := best_work()
	var lines: Array = cfg().get("about_you", [])
	if w.is_empty() or lines.is_empty():
		return []
	Game.set_flag("gossip_day:%d" % Game.day)
	Game.bump("gossip_heard")
	var out := []
	for l in lines[Game.day % lines.size()]:
		out.append(String(l).replace("{title}", String(w.get("title", ""))).replace("{name}", Game.display_name))
	return out
