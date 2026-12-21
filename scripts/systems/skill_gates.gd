extends RefCounted
## Day 182: skill gates, Sims-style. A requirement is a dictionary of skill → level, such as
## {"charm": 4, "prose": 3}. Story choices can carry one ("requires"), and story steps gate on
## skills with ordinary "skill" conditions. This module only answers questions; it changes nothing.


## True when every skill in `req` is at least the level asked.
static func met(req: Dictionary) -> bool:
	for s in req:
		if have(s) < int(req[s]):
			return false
	return true


## Day 187: a requirement key is a skill ("charm") or a friendship ("rel:zola").
static func have(key: String) -> int:
	if key.begins_with("rel:"):
		return Game.relationship(key.substr(4))
	return Game.skill_level(key)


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
		var got := have(s)
		if got < int(req[s]):
			parts.append("%s %d (you: %d)" % [skill_name(s), int(req[s]), got])
	return ", ".join(parts)


static func skill_name(s: String) -> String:
	if s.begins_with("rel:"):   # day 187: "Friendship with Émile Zola"
		return "Friendship with " + String(Data.npcs.get(s.substr(4), {}).get("name", s.substr(4)))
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
				if String(s).begins_with("rel:"):
					continue
				if Game.skill_level(s) < int(r[s]):
					out[s] = maxi(int(out.get(s, 0)), int(r[s]))
	return out


## Day 185: skill unlocks. Actions marked "unlock": true open at a skill level, like the Sims.
## An unlock stays hidden until you're within two levels of it, so menus don't fill with
## things a beginner can't do; once near, it shows greyed out with what it needs.
const UNLOCK_SHOW_WITHIN := 2


static func unlock_req(a: Dictionary) -> Dictionary:
	return a.get("requires", {}).get("skill", {})


static func unlock_visible(a: Dictionary) -> bool:
	if not a.get("unlock", false):
		return true
	var req := unlock_req(a)
	for s in req:
		if Game.skill_level(s) + UNLOCK_SHOW_WITHIN < int(req[s]):
			return false
	return true


## Every unlock in the game: [{skill, level, label, location}], sorted by skill then level.
static func all_unlocks() -> Array:
	var out: Array = []
	for loc_id in Data.locations:
		for a in Data.locations[loc_id].get("actions", []):
			if not a.get("unlock", false):
				continue
			var req := unlock_req(a)
			for s in req:
				out.append({"skill": s, "level": int(req[s]), "label": String(a.get("label", "")),
					"location": String(Data.locations[loc_id].get("name", loc_id))})
	out.sort_custom(func(x, y): return [x["skill"], x["level"]] < [y["skill"], y["level"]])
	return out


## Unlocks that open at exactly `level` of `skill` (for the level-up message).
static func unlocks_at(skill: String, level: int) -> Array:
	return all_unlocks().filter(func(u): return u["skill"] == skill and u["level"] == level)


## The next unlock above your current level in `skill`, or {} when there is none.
static func next_unlock(skill: String) -> Dictionary:
	var have := Game.skill_level(skill)
	for u in all_unlocks():
		if u["skill"] == skill and u["level"] > have:
			return u
	return {}
