extends RefCounted
## Day 250: every life has one gift and one challenge, taken from what's known of the person (data/natures.json).
## Van Gogh paints in two thirds of the time and forgets to eat; Cézanne's pictures last and take for ever.
##   Nature.gift(), Nature.challenge()       {name, says, because}
##   Nature.quality(kind, plan)              what it adds to something being made, and why: [add, [line]]
##   Nature.by("fall", {"need": "hunger"})   a number to multiply by, 1.0 when it's nothing to do with you
##   Nature.plus("wine")                     a number to add, 0.0 likewise
## The systems ask; nothing here changes anything by itself, except morning().

const PATH := "res://data/natures.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func of(life: String) -> Dictionary:
	return cfg()["lives"].get(life, {})


static func gift(life: String = "") -> Dictionary:
	return of(life if life != "" else Game.character_id).get("gift", {})


static func challenge(life: String = "") -> Dictionary:
	return of(life if life != "" else Game.character_id).get("challenge", {})


static func _rules(on: String) -> Array:
	var out: Array = []
	var mine := of(Game.character_id)
	for half in ["gift", "challenge"]:
		for r in mine.get(half, {}).get("rules", []):
			if r["on"] == on:
				out.append([r, mine[half]])
	return out


## Does a rule apply here? 'about' says what's being asked about: need, kind, skill, food.
static func _fits(r: Dictionary, about: Dictionary) -> bool:
	if r.has("need") and r["need"] != about.get("need", ""):
		return false
	if r.has("skill") and r["skill"] != about.get("skill", ""):
		return false
	if r.has("kind") and not (r["kind"] as Array).has(about.get("kind", "")):
		return false
	if r.get("food", false) and not about.get("food", false):
		return false
	return not (r.has("rep_below") and Game.reputation >= float(r["rep_below"]))


static func by(on: String, about: Dictionary = {}) -> float:
	var m := 1.0
	for x in _rules(on):
		if _fits(x[0], about):
			m *= float(x[0].get("by", 1.0))
	return m


static func plus(on: String, about: Dictionary = {}) -> float:
	var n := 0.0
	for x in _rules(on):
		if _fits(x[0], about):
			n += float(x[0].get("by", 0.0))
	return n


static func quality(kind: String, plan: Dictionary) -> Array:
	var add := 0.0
	var why: Array = []
	for x in _rules("quality"):
		var r: Dictionary = x[0]
		if _fits(r, {"kind": kind}) and _when(r.get("when", {}), plan):
			add += float(r["add"])
			var line := "%s: %s" % [x[1]["name"], "that helped." if float(r["add"]) > 0.0 else "that didn't help."]
			if not why.has(line):
				why.append(line)
	return [add, why]


static func _when(w: Dictionary, plan: Dictionary) -> bool:
	var minute := int(plan.get("minute", Game.minute))
	var at := String(plan.get("at", ""))
	if w.has("risk") and w["risk"] != plan.get("risk", "own"):
		return false
	if w.has("outdoors") and not Data.is_outdoor(at):
		return false
	if w.has("rain") and not ["rain", "storm"].has(Game.weather):
		return false
	if w.has("before") and minute >= int(w["before"]) * 60:
		return false
	if w.has("after") and minute < int(w["after"]) * 60 and minute >= 5 * 60:
		return false
	if w.has("at") and not (w["at"] as Array).has(at):
		return false
	if w.has("subject") and not (w["subject"] as Array).has(plan.get("subject", "")):
		return false
	if w.has("same_manner"):
		var mine: Array = Game.works.filter(func(x): return x.get("type", "") == "painting" and x.has("how"))
		if mine.is_empty() or String(mine.back()["how"].get("manner", "?")) != String(plan.get("manner", "")):
			return false
	return true


## What's gone from your pocket when you wake (Sartre).
static func morning() -> void:
	for x in _rules("morning"):
		var over: float = Game.money - float(x[0].get("over", 0.0))
		if over > 0.0:
			var gone := snappedf(over * float(x[0]["by"]), 0.5)
			if gone >= 0.5:
				Game.money -= gone
				Events.toast.emit("You gave away %s ₣ yesterday. You can't quite say who to." % load("res://scripts/systems/economy.gd").fmt(gone))
