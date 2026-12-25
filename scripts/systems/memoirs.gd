extends RefCounted
## Memoirs (day 36): lifetime milestones of this bohemian, recorded with the day and the era
## they happened in. Defined in data/memoirs.json with the same conditions as story steps,
## checked with the stories (Game.check_progress), and shown in the journal's Memoirs tab.

const Plots = preload("res://scripts/systems/plots.gd")
const Careers = preload("res://scripts/systems/careers.gd")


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


## Memoir ids in the order they happened (what was there on the first morning comes first).
static func in_order() -> Array:
	var ids: Array = Game.memoirs.keys()
	ids.sort_custom(func(a, b): return int(Game.memoirs[a]["day"]) < int(Game.memoirs[b]["day"]))
	return ids


## Day 249: he, she, or they for a life of your own ("pronoun" in characters.json).
const WORDS := {
	"he": {"they": "he", "their": "his", "were": "was"},
	"she": {"they": "she", "their": "her", "were": "was"},
	"they": {"they": "they", "their": "their", "were": "were"},
}


static func _words() -> Dictionary:
	return WORDS[String(Data.characters.get(Game.character_id, {}).get("pronoun", "they"))]


## "A life so far" (day 43): the memoirs read back as a short third-person biography,
## one sentence per stretch of life spent in the same era.
static func biography() -> String:
	var name: String = Game.display_name
	var w := _words()
	var s := "%s, %s, in the Paris of %s." % [name, Careers.display_name().to_lower(), Game.native_era]
	var ids := in_order()
	var before := []
	var runs := []          # [[era, [clauses]], ...]
	for id in ids:
		var at: Dictionary = Game.memoirs[id]
		var clause: String = String(Data.memoir(id).get("bio", "")).format(w)
		if clause == "":
			continue
		if int(at["day"]) == 0:
			before.append(clause)
		elif runs.is_empty() or runs[-1][0] != at["era"]:
			runs.append([at["era"], [clause]])
		else:
			runs[-1][1].append(clause)
	if not before.is_empty():
		s += " %s had already %s." % [String(w["they"]).capitalize(), _join(before)]
	for i in runs.size():
		var year := String(runs[i][0])
		if i == 0 and year == String(Game.native_era):
			s += " %s %s." % [String(w["they"]).capitalize(), _join(runs[i][1])]
			continue
		var opener := "In %s" % year if i == 0 else ("Back in %s" % year if _seen_before(runs, i) or year == String(Game.native_era) else "Then, in %s" % year)
		s += " %s, %s %s." % [opener, w["they"], _join(runs[i][1])]
	if runs.is_empty():
		s += " The rest is still unwritten."
	elif Game.day > 1:
		s += " By day %d, the story was still going." % Game.day
	return s


static func _seen_before(runs: Array, i: int) -> bool:
	for j in i:
		if runs[j][0] == runs[i][0]:
			return true
	return false


## "a", "a and b", "a, b and c" — at most five clauses, then "and much else".
static func _join(parts: Array) -> String:
	var p := parts.duplicate()
	if p.size() > 5:
		p = p.slice(0, 4)
		p.append("much else besides")
	if p.size() == 1:
		return p[0]
	return ", ".join(PackedStringArray(p.slice(0, p.size() - 1))) + " and " + String(p[-1])


## Journal text: the biography, then written memoirs in the order they happened.
static func journal_text() -> String:
	var s := "[b][color=#dcae5c]Memoirs[/color][/b]  %d of %d written\n\n" % [Game.memoirs.size(), Data.memoirs.size()]
	if not Game.memoirs.is_empty():
		s += "[i]%s[/i]\n\n" % biography()
	var ids := in_order()
	if ids.is_empty():
		s += "[i]Nothing yet. Live a little.[/i]\n"
	for id in ids:
		var m := Data.memoir(id)
		var at: Dictionary = Game.memoirs[id]
		var when := "from before" if int(at["day"]) == 0 else "day %d · %s" % [int(at["day"]), Data.era(at["era"]).get("name", at["era"])]
		s += "[b]%s[/b]  [color=#9a8a70]%s[/color]\n%s\n\n" % [m["title"], when, m["text"]]
	var left := Data.memoirs.size() - Game.memoirs.size()
	if left > 0:
		s += "[color=#9a8a70]%d pages still blank.[/color]" % left
	return s
