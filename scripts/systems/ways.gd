extends RefCounted
## Day 250: point at a problem and get the way there. Pick the red bar and the gold arrow takes you to soup.
##   Ways.to("hunger")      {loc, text}: the best place in this scene for it, now, with what you've got
##   Ways.start("hunger")   the arrow and the plate on the screen follow that until it's better
##   Ways.check()           lets go of it when it is (or after a few hours: you've something else on)
## State: Game.way (not saved) = {for, loc, text, was, at}

const Goals = preload("res://scripts/systems/goals.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Making = preload("res://scripts/systems/making.gd")
const Table = preload("res://scripts/systems/table.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const HOURS := 5


static func to(problem: String) -> Dictionary:
	match problem:
		"energy":
			return _at("home", "Go home and sleep.") if Game.home_level > 0 else _best("energy")
		"health":
			return to("hunger") if float(Game.needs["hunger"]) < 45.0 else _at("home", "Go home, and stay in bed.")
		"money", "rent":
			return _money()
		"social":
			if Table.open_now() and not Table.company().is_empty() and _here(Table.PLACE) and FirstSteps.is_open("table"):
				return _at(Table.PLACE, "Sit down with your friends.")
	return _best(problem)


static func _here(loc: String) -> bool:
	return Goals.in_scene(loc, Game.scene_id)


static func _at(loc: String, text: String) -> Dictionary:
	return {"loc": Goals.way_to(loc), "text": text}


## The action that does most for a need, for what you can pay, in the time there is.
static func _best(k: String) -> Dictionary:
	var best := {}
	var top := 0.0
	for loc in (Data.scenes.get(Game.scene_id, {}).get("slots", {}) as Dictionary).values():
		if not Data.location_open(loc, Game.era_id):
			continue
		for a in Careers.actions_at(loc):
			var gain := float(a.get("needs", {}).get(k, 0.0))
			if gain < 8.0 or Careers.action_blocker(a) != "" or FirstSteps.shut(a) != "":
				continue
			var s := minf(gain, 105.0 - float(Game.needs[k])) - 40.0 * Careers.cost_of(a) / maxf(1.0, Game.money) - Careers.minutes_of(a) / 12.0
			if a.get("special", "") == "supper_in_kind":
				s -= 25.0      # it costs a picture
			for other in a["needs"]:
				if other != k:
					s += float(a["needs"][other]) * 0.15
			if s > top:
				top = s
				best = _at(loc, "%s, %s." % [String(a.get("label", "")).trim_suffix("…").trim_suffix("."), Data.at_place(loc, Game.era_id)])
	return best


static func _money() -> Dictionary:
	var top := 0.0
	var best := {}
	for w in Game.works:
		var b := Economy.best_buyer(w)
		if String(b[0]) != "" and _here(b[0]) and float(b[1]) > top:
			top = float(b[1])
			best = _at(b[0], "Sell “%s” %s: %s ₣." % [w["title"], Data.at_place(b[0], Game.era_id), Economy.fmt(top)])
	if not best.is_empty():
		return best
	for loc in (Data.scenes.get(Game.scene_id, {}).get("slots", {}) as Dictionary).values():
		for a in Careers.actions_at(loc):
			if (a.has("earn") or a.get("special", "") in ["cafe_shift", "run_stall", "rent_by_hand", "rent_in_kind"]) and Careers.action_blocker(a) == "":
				return _at(loc, "%s, %s." % [String(a.get("label", "")).trim_suffix("…"), Data.at_place(loc, Game.era_id)])
	return {}


static func start(problem: String) -> bool:
	var w := to(problem)
	if w.is_empty() or w["loc"] == "":
		Events.toast.emit("There's nothing nearby for that just now.")
		return false
	w["for"] = problem
	w["was"] = _level(problem)
	w["at"] = Game.day * 1440 + Game.minute
	Game.way = w
	Events.stats_changed.emit()
	return true


static func _level(problem: String) -> float:
	return Game.money if problem in ["money", "rent"] else float(Game.needs.get(problem, 0.0))


static func title() -> String:
	return "" if Game.way.is_empty() else ({"money": "Money for the rent", "rent": "Money for the rent"}.get(Game.way["for"], String(HowYouAre.need(String(Game.way["for"]) if Game.needs.has(Game.way["for"]) else "hunger")["name"])))


static func check() -> void:
	if Game.way.is_empty():
		return
	var better: bool = _level(Game.way["for"]) >= float(Game.way["was"]) + (1.0 if Game.way["for"] in ["money", "rent"] else 8.0)
	if better or Game.day * 1440 + Game.minute - int(Game.way["at"]) > HOURS * 60 or not Goals.in_scene(Game.way["loc"], Game.scene_id):
		Game.way = {}
		Events.stats_changed.emit()
