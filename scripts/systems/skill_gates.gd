extends RefCounted
## Day 182: skill gates, Sims-style. A requirement is a dictionary of skill → level, such as
## {"charm": 4, "prose": 3}. Story choices can carry one ("requires"), and story steps gate on
## skills with ordinary "skill" conditions. This module only answers questions; it changes nothing.


## True when every skill in `req` is at least the level asked.
static func met(req: Dictionary) -> bool:
	for s in req:
		if Game.skill_level(s) < int(req[s]):
			return false
	return true


## "Charm 4, Prose 3": the requirement as a player reads it.
static func text(req: Dictionary) -> String:
	var parts: Array = []
	for s in req:
		parts.append("%s %d" % [skill_name(s), int(req[s])])
	return ", ".join(parts)


## What's still missing, with the player's own level: "Charm 4 (you: 2)". Empty when met.
static func missing(req: Dictionary) -> String:
	var parts: Array = []
	for s in req:
		var have := Game.skill_level(s)
		if have < int(req[s]):
			parts.append("%s %d (you: %d)" % [skill_name(s), int(req[s]), have])
	return ", ".join(parts)


static func skill_name(s: String) -> String:
	return String(Data.skills.get(s, {}).get("name", s.capitalize()))


## A choice's requirement ({} when it has none).
static func choice_req(choice: Dictionary) -> Dictionary:
	return choice.get("requires", {})


## Can the player pick this choice now?
static func choice_open(choice: Dictionary) -> bool:
	return met(choice_req(choice))


## What the stories in front of you ask for right now: skill → the highest level any current
## step or open decision needs that you don't have yet. Used by the Skills page of the stats hub.
static func story_needs() -> Dictionary:
	var Plots = load("res://scripts/systems/plots.gd")
	var out := {}
	for pid in Game.plot_state:
		if Game.plot_state[pid].get("done", false) or not Plots._shows_now(pid):
			continue
		var step: Dictionary = Plots.current_step(pid)
		var reqs: Array = []
		for c in step.get("conditions", []):
			if c.get("type", "") == "skill":
				reqs.append({c["skill"]: int(c["level"])})
		for ch in step.get("choices", []):
			reqs.append(choice_req(ch))
		for r in reqs:
			for s in r:
				if Game.skill_level(s) < int(r[s]):
					out[s] = maxi(int(out.get(s, 0)), int(r[s]))
	return out
