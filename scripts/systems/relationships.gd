extends RefCounted
## Romance and rivalry: the second relationship axis (data/relationships.json).
## - Romance: fictional adults only (npc.romance). Flirt → walks by the Seine → declare.
##   A partner is a muse (daily social and inspiration) but drifts away if neglected.
## - Rivalry: creative NPCs (npc.rival). Arguing costs friendship but spurs your work:
##   up to +5 quality on everything you create while a rivalry burns.

static func cfg() -> Dictionary:
	return Data.relationships_cfg


static func _line(kind: String) -> String:
	var lines: Array = cfg().get("lines", {}).get(kind, ["…"])
	return lines[randi() % lines.size()]


static func romance(id: String) -> int:
	return int(Game.romance.get(id, 0))


static func rivalry(id: String) -> int:
	return int(Game.rivalry.get(id, 0))


static func can_romance(id: String) -> bool:
	return Data.npcs.get(id, {}).get("romance", false)


static func can_rival(id: String) -> bool:
	return Data.npcs.get(id, {}).get("rival", false)


## Which relationship actions are available with this person right now: [[id, label, enabled, why]].
static func options(id: String) -> Array:
	var out := []
	if can_romance(id):
		if Game.partner == id:
			out.append(["date", "Spend the evening together (2h)", true, ""])
		else:
			var need := int(cfg().get("flirt_min_friendship", 25))
			out.append(["flirt", "Flirt", Game.relationship(id) >= need, "needs friendship %d" % need])
			var dm := int(cfg().get("date_min_romance", 40))
			if romance(id) >= dm:
				out.append(["date", "Walk by the Seine together (2h)", true, ""])
			var dc := int(cfg().get("declare_min_romance", 70))
			if romance(id) >= dc and Game.partner == "":
				out.append(["declare", "Declare your love", true, ""])
	if can_rival(id):
		out.append(["argue", "Argue about art", true, ""])
	# Day 191: mentoring, Sims-style. A friend who teaches can give you a lesson.
	var t: Dictionary = Data.npcs.get(id, {}).get("teaches", {})
	if not t.is_empty():
		var sk: String = t["skill"]
		var label := "Ask for a lesson in %s (2h)" % Data.skills.get(sk, {}).get("name", sk)
		var need := LESSON_MIN_FRIENDSHIP
		if Game.relationship(id) < need:
			out.append(["lesson", label, false, "needs friendship %d" % need])
		elif Game.skill_level(sk) >= int(t["level"]):
			out.append(["lesson", label, false, "nothing left to teach you"])
		elif Game.has_flag("lesson:%s:%d" % [id, Game.day]):
			out.append(["lesson", label, false, "one lesson a day"])
		else:
			out.append(["lesson", label, true, ""])
	return out


const LESSON_MIN_FRIENDSHIP := 30
const LESSON_XP := 40


static func act(kind: String, id: String) -> String:
	var line := ""
	match kind:
		"flirt":
			Game.advance_time(20)
			var chance := 0.35 + Game.skill_level("charm") * 0.06 + Game.relationship(id) / 200.0
			if randf() < chance:
				Game.romance[id] = mini(100, romance(id) + 8 + Game.skill_level("charm"))
				line = _line("flirt_ok")
			else:
				line = _line("flirt_no")
			Game.bump("flirt")
		"date":
			Game.advance_time(120)
			Game.romance[id] = mini(100, romance(id) + 10)
			Game.relationships[id] = clampi(Game.relationship(id) + 5, -100, 100)
			Game.change_need("social", 30.0)
			Game.change_need("inspiration", 20.0)
			Game.last_seen[id] = Game.day
			Game.bump("date")
			line = _line("date")
		"declare":
			Game.advance_time(30)
			if randf() < 0.5 + romance(id) / 200.0:
				Game.partner = id
				Game.last_seen[id] = Game.day
				Game.bump("partner")
				Game.log_event("Now together with %s." % Data.npcs[id]["name"])
				line = _line("declare_yes")
				Events.story_card.emit("Together", "%s and you are now a couple. %s will be your muse — as long as you make time for each other." % [Data.npcs[id]["name"], Data.npcs[id]["name"]])
			else:
				Game.romance[id] = maxi(0, romance(id) - 10)
				line = _line("declare_no")
		"lesson":   # day 191
			var t: Dictionary = Data.npcs[id]["teaches"]
			Game.advance_time(120)
			Game.set_flag("lesson:%s:%d" % [id, Game.day])
			Game.add_skill_xp(t["skill"], LESSON_XP)
			Game.change_need("energy", -8.0)
			Game.change_need("inspiration", 6.0)
			Game.relationships[id] = clampi(Game.relationship(id) + 2, -100, 100)
			Game.last_seen[id] = Game.day
			Game.bump("lesson")
			load("res://scripts/systems/making.gd").on_lesson(id)   # day 240: a painter's manner comes with the lesson
			line = String(t.get("how", "You learn something."))
		"argue":
			Game.advance_time(45)
			Game.rivalry[id] = mini(100, rivalry(id) + int(round(15 * load("res://scripts/systems/nature.gd").by("rival"))))
			Game.relationships[id] = clampi(Game.relationship(id) - 3, -100, 100)
			Game.change_need("inspiration", 15.0)
			Game.change_need("social", 5.0)
			var npc_skill := _rival_skill(id)
			Game.add_skill_xp(npc_skill, 8)
			Game.bump("argue")
			line = _line("argue")
	Events.stats_changed.emit()
	return line


static func _rival_skill(id: String) -> String:
	var role: String = Data.npcs.get(id, {}).get("role", "").to_lower()
	for pair in [["paint", "painting"], ["poet", "poetry"], ["sing", "music"], ["drum", "music"], ["writ", "prose"], ["novel", "prose"], ["photo", "painting"]]:
		if role.contains(pair[0]):
			return pair[1]
	return "charm"


## Bonus quality from your fiercest rivalry (+0..5).
static func rivalry_bonus() -> float:
	var best := 0
	for id in Game.rivalry:
		best = maxi(best, int(Game.rivalry[id]))
	return minf(5.0, best / 20.0)


## Daily: a partner is a muse; neglect ends it; rivalries cool slowly.
static func daily() -> void:
	if Game.partner != "":
		var since := Game.day - int(Game.last_seen.get(Game.partner, Game.day))
		if since > int(cfg().get("partner_neglect_days", 4)):
			var name: String = Data.npcs.get(Game.partner, {}).get("name", "")
			Game.romance[Game.partner] = 30
			Game.log_event("Parted from %s." % name)
			Events.story_card.emit("Drifting apart", "%s %s" % [_line("breakup"), "Perhaps, with time, you could begin again."])
			Game.partner = ""
		else:
			var d: Dictionary = cfg().get("partner_daily", {})
			for k in d:
				Game.change_need(k, float(d[k]))
	for id in Game.rivalry.keys():
		Game.rivalry[id] = maxi(0, int(Game.rivalry[id]) - 1)


## Talking to someone counts as seeing them.
static func on_talk(id: String) -> void:
	Game.last_seen[id] = Game.day
