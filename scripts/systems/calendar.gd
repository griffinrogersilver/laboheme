extends RefCounted
## Upcoming (day 63): the next dates that matter, soonest first, for the journal's Life tab —
## rent, the end of the season, exhibitions (submissions and judging), commission deadlines,
## your apprentice's patience, and the next possible vernissage.

const Exhibitions = preload("res://scripts/systems/exhibitions.gd")
const Apprentice = preload("res://scripts/systems/apprentice.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")


## [[day, text], ...] sorted by day, at most `limit` entries, nothing in the past.
static func upcoming(limit: int = 8) -> Array:
	var out := []
	if Game.home_level > 0:
		var d := Game.day + 1
		while d % 7 != 1:
			d += 1
		out.append([d, "rent is due"])
	var per := int(Data.weather.get("days_per_season", 14))
	var next_season := Game.day + 1
	while (next_season - 1) % per != 0:
		next_season += 1
	out.append([next_season, "a new season begins"])
	for e in Exhibitions.in_era():
		var j := Exhibitions.next_judge_day(e)
		if Exhibitions.entered(e):
			out.append([int(Game.exhibitions[e["id"]]["judge_day"]), "verdict at %s" % e["name"]])
		elif Exhibitions.window_open(e):
			out.append([j - 1, "last day to submit to %s" % e["name"]])
		else:
			out.append([j - Exhibitions.WINDOW, "submissions open at %s" % e["name"]])
	for c in Game.commissions:
		out.append([int(c["due"]), "%s's commission is due" % Data.npcs.get(c["npc"], {}).get("name", c["npc"])])
	if Apprentice.has():
		var a: Dictionary = Game.apprentice
		out.append([int(a["last_lesson"]) + int(Apprentice.cfg()["leaves_after_days"]), "%s gives up without a lesson" % a["name"]])
	if Game.career_id == "patron" and Game.count("fund_artist") > 0 and Game.counters.has("vernissage_day"):
		var v := Game.count("vernissage_day") + 7
		if v > Game.day:
			out.append([v, "you can host another vernissage"])
	var nail: Array = Verdict.upcoming()   # day 244
	if not nail.is_empty():
		out.append(nail)
	out = out.filter(func(x): return int(x[0]) >= Game.day)
	out.sort_custom(func(a, b): return int(a[0]) < int(b[0]))
	return out.slice(0, limit)


## Journal section (see scripts/ui/journal_sections.gd).
static func journal_section() -> String:
	return journal_text().strip_edges()


static func journal_text() -> String:
	var items := upcoming()
	if items.is_empty():
		return ""
	var lines := PackedStringArray()
	for it in items:
		var when := "today" if int(it[0]) == Game.day else ("tomorrow" if int(it[0]) == Game.day + 1 else "day %d" % int(it[0]))
		lines.append("  %s — %s" % [when, it[1]])
	return "[b]Upcoming[/b]\n" + "\n".join(lines) + "\n\n"
