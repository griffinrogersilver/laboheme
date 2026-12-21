extends RefCounted
## Day 190: the Skill book, the journal's Skills tab. One place for everything the six skills
## do, Sims-style: level and progress, how fast you're learning, what your stories and your next
## promotion are waiting on, and every unlock (opened ✓ or still locked 🔒). Text only; it
## changes nothing.

const Leveling = preload("res://scripts/systems/leveling.gd")
const SkillGates = preload("res://scripts/systems/skill_gates.gd")


static func text() -> String:
	var s := "[b][color=#dcae5c]Skill book[/color][/b]\n"
	var learn: Dictionary = Leveling.learning()
	if float(learn["rate"]) != 1.0:
		s += "Learning ×%.2f right now (%s).\n" % [float(learn["rate"]), learn["why"]]
	else:
		s += "Learning at the usual pace. Inspired, you'd learn a quarter faster.\n"
	var story: Dictionary = SkillGates.story_needs()
	var promo: Dictionary = _promotion_needs()
	var keys: Array = Game.SKILL_KEYS.duplicate()   # your strongest skills first
	keys.sort_custom(func(a, b): return int(Game.skills_xp.get(a, 0)) > int(Game.skills_xp.get(b, 0)))
	for k in keys:
		var xp := int(Game.skills_xp.get(k, 0))
		var lvl := Leveling.level_for_xp(xp)
		s += "\n[b]%s[/b]  %s  level %d" % [SkillGates.skill_name(k), "■".repeat(lvl) + "□".repeat(10 - lvl), lvl]
		if lvl < 10:
			s += "  (%d xp to %d)" % [maxi(0, Leveling.xp_for_level(lvl + 1) - xp), lvl + 1]
		var needs: Array = []
		if story.has(k):
			needs.append("your story needs %d" % int(story[k]))
		if promo.has(k):
			needs.append("your next promotion needs %d" % int(promo[k]))
		if not needs.is_empty():
			s += "\n  [color=#e07060]→ %s[/color]" % "; ".join(needs)
		var ul: Array = SkillGates.all_unlocks().filter(func(u): return u["skill"] == k)
		if not ul.is_empty():
			var parts: Array = []
			for u in ul:
				var open: bool = lvl >= int(u["level"])
				parts.append("%s %d %s" % ["✓" if open else "🔒", int(u["level"]), u["label"]])
			s += "\n  " + "\n  ".join(parts)
	return s


## Skills the next promotion still needs: skill → level.
static func _promotion_needs() -> Dictionary:
	var ranks: Array = Data.career(Game.career_id).get("ranks", [])
	if Game.career_rank >= ranks.size():
		return {}
	var out := {}
	var need: Dictionary = ranks[Game.career_rank].get("skills", {})
	for k in need:
		if Game.skill_level(k) < int(need[k]):
			out[k] = int(need[k])
	return out
