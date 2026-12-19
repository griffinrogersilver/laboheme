extends RefCounted
## Memoirs (day 36): lifetime milestones of this bohemian, recorded with the day and the era
## they happened in. Defined in data/memoirs.json with the same conditions as story steps,
## checked with the stories (Game.check_progress), and shown in the journal's Memoirs tab.

const Plots = preload("res://scripts/systems/plots.gd")


static func check() -> void:
	if not Game.running and Game.character_id == "":
		return
	for m in Data.memoirs:
		var id: String = m["id"]
		if Game.memoirs.has(id):
			continue
		if Plots.cond_met(m.get("when", {})):
			record(id)


## At the start of a life, milestones a character already has (Stein's rank and studio,
## Fitzgerald's fame) are written in quietly as "before Paris" instead of toasting at once.
static func seed_starting() -> void:
	for m in Data.memoirs:
		if Plots.cond_met(m.get("when", {})):
			Game.memoirs[m["id"]] = {"day": 0, "era": Game.era_id}


static func record(id: String) -> void:
	if Game.memoirs.has(id) or Data.memoir(id).is_empty():
		return
	Game.memoirs[id] = {"day": Game.day, "era": Game.era_id}
	var m := Data.memoir(id)
	Events.toast.emit("Memoir: %s" % m["title"])
	Game.log_event("Memoir — %s." % m["title"])


static func unlocked_count() -> int:
	return Game.memoirs.size()


## Journal text: written memoirs in the order they happened, then how many remain.
static func journal_text() -> String:
	var s := "[b][color=#dcae5c]Memoirs[/color][/b]  %d of %d written\n\n" % [Game.memoirs.size(), Data.memoirs.size()]
	var ids: Array = Game.memoirs.keys()
	ids.sort_custom(func(a, b): return int(Game.memoirs[a]["day"]) < int(Game.memoirs[b]["day"]))
	if ids.is_empty():
		s += "[i]Nothing yet. Live a little.[/i]\n"
	for id in ids:
		var m := Data.memoir(id)
		var at: Dictionary = Game.memoirs[id]
		var when := "before Paris" if int(at["day"]) == 0 else "day %d · %s" % [int(at["day"]), Data.era(at["era"]).get("name", at["era"])]
		s += "[b]%s[/b]  [color=#9a8a70]%s[/color]\n%s\n\n" % [m["title"], when, m["text"]]
	var left := Data.memoirs.size() - Game.memoirs.size()
	if left > 0:
		s += "[color=#9a8a70]%d pages still blank.[/color]" % left
	return s
