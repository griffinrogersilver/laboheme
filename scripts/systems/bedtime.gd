extends RefCounted
## Day 250: a page at bedtime. Three lines each night: what you made, what changed, and one idea for tomorrow.
## And when somebody comes back to a life after a few days away, the same page says "the story so far".
##   Bedtime.page()        {title, lines: [[label, text]]} for the day that's just gone
##   Bedtime.so_far()      the same, for a life that's been waiting
##   Bedtime.wake()        remembers how things stand, to compare with tonight
## State: Game.last_night, saved with the life.

const Goals = preload("res://scripts/systems/goals.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const TimeSys = preload("res://scripts/systems/time_system.gd")
const Live = preload("res://scripts/systems/live.gd")
const AWAY := 2 * 24 * 3600      # seconds


static func wake() -> void:
	var skills := {}
	for k in Game.SKILL_KEYS:
		skills[k] = Game.skill_level(k)
	Game.last_night = {"day": Game.day, "money": Game.money, "rep": Game.reputation, "made": Game.count("create_any") + Game.count("chapter"), "sold": Game.count("sell_any"),
		"bought": Game.count("collect"), "stock": Game.count("stall_sales"), "skills": skills, "rank": Game.career_rank, "rel": Game.relationships.duplicate(), "steps": _steps_done()}


static func _steps_done() -> int:
	var n := 0
	for pid in Game.plot_state:
		n += int(Game.plot_state[pid].get("step", 0)) + (1 if Game.plot_state[pid].get("done", false) else 0)
	return n


static func page() -> Dictionary:
	var was: Dictionary = Game.last_night
	var day := int(was.get("day", Game.day - 1))
	return {"title": "%s night" % TimeSys.DAY_NAMES[posmod(day - 1, 7)], "lines": [["Made", _made(was)], ["Changed", _changed(was)], ["Tomorrow", tomorrow()]]}


static func _made(was: Dictionary) -> String:
	var n := Game.count("create_any") + Game.count("chapter") - int(was.get("made", 0))
	if n > 0:
		var w: Dictionary = {}
		for x in Game.works + Game.legacy:
			if int(x.get("day", -1)) >= int(was.get("day", 0)) and (w.is_empty() or int(x.get("quality", 0)) > int(w.get("quality", 0))):
				w = x
		if w.is_empty():
			return "A chapter. The novel's a little longer than it was."
		var best := "“%s”. It's %s." % [w["title"], Economy.quality_word(int(w["quality"]))]
		return best if n == 1 else "%d things. The best is %s" % [n, best]
	if Game.count("collect") > int(was.get("bought", 0)) and not Game.collection.is_empty():
		return "Nothing. But you bought “%s”, and somebody ate." % Game.collection.back()["title"]
	if Game.count("stall_sales") > int(was.get("stock", 0)):
		return "A living: %d crates sold." % (Game.count("stall_sales") - int(was["stock"]))
	return "Nothing today. That's allowed."


## The biggest thing that changed: a story, a rank, a friend, a skill, or money.
static func _changed(was: Dictionary) -> String:
	if _steps_done() > int(was.get("steps", 0)):
		var pid := Goals.followed()
		return "Your story moved on." if pid == "" else "“%s” moved on a page." % Goals.title(pid)
	if Game.career_rank > int(was.get("rank", Game.career_rank)):
		return "They call you %s now." % Game.career_title().left(1).to_lower() + Game.career_title().substr(1)
	var most := 0
	var who := ""
	for id in Game.relationships:
		var d := int(Game.relationships[id]) - int(was.get("rel", {}).get(id, 0))
		if absi(d) > absi(most):
			most = d
			who = String(id)
	for k in was.get("skills", {}):
		if Game.skill_level(k) > int(was["skills"][k]):
			return "Your %s is better than it was: level %d." % [String(Data.skills.get(k, {}).get("name", k)).to_lower(), Game.skill_level(k)]
	if absi(most) >= 5:
		return ("You're better friends with %s." if most > 0 else "You and %s are colder than you were.") % Data.npcs.get(who, {}).get("name", who)
	var money := Game.money - float(was.get("money", Game.money))
	if absf(money) >= 1.0:
		return "You've %s ₣ %s than this morning." % [Economy.fmt(absf(money)), "more" if money > 0.0 else "less"]
	return "Not much. The river went by."


## One idea, the most useful there is: what's new, what's urgent, or the next page of your story.
static func tomorrow() -> String:
	var new_thing: Dictionary = FirstSteps.new_on(Game.day) if FirstSteps.on() else {}
	if not new_thing.is_empty():
		return "%s. %s" % [new_thing["head"], new_thing["text"]]
	for s in HowYouAre.now():
		if not s["good"] and String(s["helps"]) != "":
			return "%s: %s" % [s["name"], String(s["helps"]).left(1).to_lower() + String(s["helps"]).substr(1)]
	if HowYouAre.days_to_rent() <= 2 and Game.home_level > 0 and Game.money < Economy.weekly_rent():
		return HowYouAre.rent_line(2)
	var pid := Goals.followed()
	return Goals.text(pid) if pid != "" else "Whatever you like. Paris is yours."


## A life picked up again after a few days away.
static func so_far() -> Dictionary:
	var pid := Goals.followed()
	var last := ""
	for l in Game.log_lines:
		if not String(l).contains("Paid ") and not String(l).contains("Sold "):
			last = String(l).get_slice(" — ", 1)
	return {"title": "The story so far", "lines": [
		["You", "%s, day %d of %s. %s" % [Game.display_name, Game.day, Data.era(Game.era_id).get("short", Game.era_id), Live.want()]],
		["Last", last if last != "" else _changed(Game.last_night)],
		["Next", Goals.text(pid) if pid != "" else "Whatever you like."]]}


## Was the life left alone for long enough to have been forgotten?
static func been_away(played_at: int) -> bool:
	return played_at > 0 and int(Time.get_unix_time_from_system()) - played_at >= AWAY
