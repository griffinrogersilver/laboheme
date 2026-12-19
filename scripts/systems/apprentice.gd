extends RefCounted
## Apprentices (day 44): from career rank 7 you can take on a student (at home). They pay a
## little tuition each day while lessons continue, raise your standing, and graduate after ten
## lessons. Neglect them for a week and they leave. Settings in data/apprentices.json.

const Economy = preload("res://scripts/systems/economy.gd")

## Action provider (see action_providers.gd).
const HANDLES := ["take_apprentice", "give_lesson"]


static func blocker(_a: Dictionary) -> String:
	return ""   # only offered when possible (see actions_at)


static func perform(a: Dictionary) -> String:
	return take() if a.get("special", "") == "take_apprentice" else lesson()


static func cfg() -> Dictionary:
	return Data.apprentices


static func has() -> bool:
	return not Game.apprentice.is_empty()


static func actions_at(loc_id: String) -> Array:
	if loc_id != "home" or Game.career_rank < int(cfg().get("min_rank", 7)):
		return []
	if not has():
		return [{"id": "take_apprentice", "label": "Take on an apprentice", "location": "home", "minutes": 60,
			"special": "take_apprentice", "requires": {"home": true},
			"hint": "A student pays tuition while you teach, and spreads your name."}]
	var a: Dictionary = Game.apprentice
	return [{"id": "give_lesson", "label": "Give %s a lesson (%d/%d)" % [a["name"], int(a["lessons"]), int(cfg()["lessons_to_graduate"])],
		"location": "home", "minutes": 120, "special": "give_lesson", "requires": {"home": true},
		"needs": {"energy": -10, "social": 8}, "hint": "Teaching sharpens your own skill too."}]


static func take() -> String:
	var names: Array = cfg()["names"].get(Game.era_id, ["Jean"])
	var name: String = names.pick_random()
	Game.apprentice = {"name": name, "since": Game.day, "lessons": 0, "last_lesson": Game.day}
	Game.bump("apprentice")
	Game.log_event("Took on %s as an apprentice." % name)
	return "%s arrives with a portfolio and too much hope. You have an apprentice." % name


static func lesson() -> String:
	var a: Dictionary = Game.apprentice
	a["lessons"] = int(a["lessons"]) + 1
	a["last_lesson"] = Game.day
	var skill: String = Data.career(Game.career_id).get("skill", "charm")
	Game.skills_xp[skill] = int(Game.skills_xp.get(skill, 0)) + 10
	Game.bump("lesson")
	if int(a["lessons"]) >= int(cfg()["lessons_to_graduate"]):
		Game.reputation = minf(100.0, Game.reputation + 5.0)
		Game.bump("apprentice_graduated")
		Game.log_event("%s graduated." % a["name"])
		Game.apprentice = {}
		return "%s doesn't need you any more. It's the best compliment a teacher gets." % a["name"]
	return "An afternoon with %s. You explain things you'd only ever done by instinct." % a["name"]


## Each morning: tuition while lessons are recent, or the apprentice leaves.
static func daily() -> void:
	if not has():
		return
	var a: Dictionary = Game.apprentice
	if Game.day - int(a["last_lesson"]) > int(cfg()["leaves_after_days"]):
		Events.toast.emit("%s has given up waiting for lessons and found another teacher." % a["name"])
		Game.log_event("%s left." % a["name"])
		Game.bump("apprentice_left")
		Game.apprentice = {}
		return
	Game.money += float(cfg()["tuition"]) * Economy.price_mult()
	Game.reputation = minf(100.0, Game.reputation + 0.3)


## Journal section (see scripts/ui/journal_sections.gd).
static func journal_section() -> String:
	return journal_line()


static func journal_line() -> String:
	if not has():
		return ""
	var a: Dictionary = Game.apprentice
	return "Apprentice: %s, %d/%d lessons, last lesson day %d" % [a["name"], int(a["lessons"]), int(cfg()["lessons_to_graduate"]), int(a["last_lesson"])]
