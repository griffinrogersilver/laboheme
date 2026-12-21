extends RefCounted
## Day 96: the pages of the stat hub. Each page is one static function returning up to
## five rows; a row is {"label": String, "bar": 0..1 or -1 for none, "text": String, "color": Color}.
## Add a page: write a function and list it in PAGES. Nothing in stat_hub.gd changes.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Leveling = preload("res://scripts/systems/leveling.gd")
const SkillGates = preload("res://scripts/systems/skill_gates.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Weather = preload("res://scripts/systems/weather.gd")

const PAGES := ["needs", "mood", "skills", "career", "people", "money"]
const TITLES := {"needs": "Needs", "mood": "Mood", "skills": "Skills", "career": "Career",
	"people": "People", "money": "Money"}
const MAX_ROWS := 5
const GOOD := Color(0.55, 0.8, 0.45)
const BAD := Color(0.85, 0.4, 0.35)


static func rows(page: String) -> Array:
	var out: Array = []
	match page:
		"needs": out = _needs()
		"mood": out = _mood()
		"skills": out = _skills()
		"career": out = _career()
		"people": out = _people()
		"money": out = _money()
	return out.slice(0, MAX_ROWS)


static func row(label: String, bar: float, text: String = "", color: Color = UiKit.GOLD) -> Dictionary:
	return {"label": label, "bar": bar, "text": text, "color": color}


static func _needs() -> Array:
	var out: Array = []
	for k in Game.NEED_KEYS:
		var v := float(Game.needs.get(k, 0.0))
		out.append(row(String(k).capitalize(), v / 100.0, "", UiKit.NEED_COLORS.get(k, UiKit.GOLD)))
	return out


static func _mood() -> Array:
	var m := Needs.mood()
	var lowest := ""
	var low := 101.0
	for k in Game.NEED_KEYS:
		if float(Game.needs.get(k, 0.0)) < low:
			low = float(Game.needs.get(k, 0.0))
			lowest = String(k).capitalize()
	return [
		row("Mood", m / 100.0, Needs.mood_label(), GOOD.lerp(BAD, 1.0 - m / 100.0)),
		row("Weakest", -1.0, "%s (%d)" % [lowest, int(low)]),
		row("Sleep", Game.sleep_quality / 1.5, "%d%%" % int(Game.sleep_quality * 100)),
		row("Weather", -1.0, String(Weather.current().get("name", Game.weather))),
	]


static func _skills() -> Array:
	var keys: Array = Game.SKILL_KEYS.duplicate()
	# Day 182: skills your story is waiting on come first, marked with the level it needs.
	var needs: Dictionary = SkillGates.story_needs()
	keys.sort_custom(func(a, b):
		if needs.has(a) != needs.has(b):
			return needs.has(a)
		return int(Game.skills_xp.get(a, 0)) > int(Game.skills_xp.get(b, 0)))
	var out: Array = []
	var learn: Dictionary = Leveling.learning()   # day 186
	if float(learn["rate"]) != 1.0:
		out.append(row("Learning", -1.0, "×%.2f (%s)" % [float(learn["rate"]), learn["why"]], GOOD if float(learn["rate"]) > 1.0 else BAD))
	for k in keys:
		var xp := int(Game.skills_xp.get(k, 0))
		var note := ("story needs %d" % int(needs[k])) if needs.has(k) else ""
		if note == "":   # day 185: otherwise, what the next level opens
			var nu: Dictionary = SkillGates.next_unlock(k)
			if not nu.is_empty():
				note = "unlock at %d" % int(nu["level"])
		out.append(row("%s %d" % [String(k).capitalize(), Leveling.level_for_xp(xp)], Leveling.progress(xp), note, BAD if needs.has(k) else UiKit.GOLD))
	return out


static func _career() -> Array:
	return [
		row("Path", -1.0, Game.career_name()),
		row("Title", -1.0, Game.career_title()),
		row("Rank %d" % Game.career_rank, Careers.rank_progress(),
			("promotion needs " + Careers.promotion_blocker()) if Careers.promotion_waiting() else "", BAD),
		row("Renown", clampf(Game.reputation / 100.0, 0.0, 1.0), "%d" % int(Game.reputation)),
		row("Bohemian lv", -1.0, "%d" % Leveling.bohemian_level()),
	]


static func _people() -> Array:
	var ids: Array = Game.relationships.keys()
	ids.sort_custom(func(a, b): return int(Game.relationships[a]) > int(Game.relationships[b]))
	var out: Array = []
	if Game.partner != "":
		out.append(row("Love: " + _name(Game.partner), float(Game.romance.get(Game.partner, 0)) / 100.0, "", Color(0.9, 0.5, 0.6)))
	for id in ids:
		if id == Game.partner:
			continue
		var v := int(Game.relationships[id])
		out.append(row(_name(id), absf(v) / 100.0, "", GOOD if v >= 0 else BAD))
	if out.is_empty():
		out.append(row("No friends yet", -1.0, "go and talk"))
	return out


static func _name(id: String) -> String:
	var n: String = Data.npcs.get(id, {}).get("name", id)
	return n.split(" ")[0] if n.length() > 14 else n


static func _money() -> Array:
	var out: Array = [
		row("Purse", -1.0, "₣ " + Economy.fmt(Game.money), GOOD if Game.money >= 0 else BAD),
		row("Rent/week", -1.0, "₣ " + Economy.fmt(Economy.weekly_rent())),
		row("Works made", -1.0, "%d" % Game.works.size()),
	]
	if Game.rent_arrears > 0:
		out.append(row("Arrears", -1.0, "%d weeks" % Game.rent_arrears, BAD))
	if not Game.collection.is_empty():
		out.append(row("Collection", -1.0, "%d pieces" % Game.collection.size()))
	return out
