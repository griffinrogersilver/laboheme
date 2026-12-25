extends RefCounted
## Exhibitions (day 37): each era has juried shows (data/exhibitions.json) judged once a season.
## In the five days before judging you can submit your best unsold work of an accepted type.
## On judging day the jury weighs quality, reputation, rivalry and luck: a medal (prize money
## and more fame), acceptance (fame, and a buyer often follows), or refusal (the work comes back).

const Economy = preload("res://scripts/systems/economy.gd")
const Relationships = preload("res://scripts/systems/relationships.gd")
const Critics = preload("res://scripts/systems/critics.gd")
const Making = preload("res://scripts/systems/making.gd")

## Action provider (see action_providers.gd).
const HANDLES := ["enter_exhibition", "lend_exhibition", "opening_stall"]
const WINDOW := 5          # days before judging when submissions are open
const MEDAL_MARGIN := 25   # points above the jury bar for a medal


static func in_era() -> Array:
	var out := []
	for e in Data.exhibitions:
		if e["era"] == Game.era_id:
			out.append(e)
	return out


## The next judging day after today.
static func next_judge_day(e: Dictionary) -> int:
	var every := int(e.get("every", 14))
	var d := Game.day + 1
	while d % every != int(e["judge"]) % every:
		d += 1
	return d


static func window_open(e: Dictionary) -> bool:
	return next_judge_day(e) - Game.day <= WINDOW


static func entered(e: Dictionary) -> bool:
	return Game.exhibitions.has(e["id"])


## Index of your best unsold work this show accepts, or -1.
static func best_work(e: Dictionary) -> int:
	var best := -1
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if e["accepts"].has(w["type"]) and (best < 0 or int(w["quality"]) > int(Game.works[best]["quality"])):
			best = i
	return best


## Actions offered at a location: one "Submit to ..." per open show.
## Day 52: the show's opening is its judging day, when the crowds come.
static func opening_today(e: Dictionary) -> bool:
	return Game.day % int(e.get("every", 14)) == int(e["judge"]) % int(e.get("every", 14))


static func actions_at(loc_id: String) -> Array:
	var out := []
	# Day 52: vendors set up a stall outside a show on its opening day.
	if Game.career_id == "vendor" and Game.stock > 0:
		for e in in_era():
			if e["location"] == loc_id and opening_today(e) and not Game.has_flag("opening:%d:%s" % [Game.day, e["id"]]):
				out.append({"id": "opening_" + e["id"], "label": "Sell to the crowd at the opening of %s" % e["name"],
					"location": loc_id, "minutes": 180, "special": "opening_stall", "item": e["id"],
					"hint": "Opening-day crowds pay double, and buy more."})
	for e in in_era():
		if e["location"] != loc_id or not window_open(e):
			continue
		# Day 48: collectors lend a painting from their walls to shows that hang paintings.
		if not Game.collection.is_empty() and e["accepts"].has("painting"):
			out.append({"id": "lend_" + e["id"], "label": "Lend a canvas to %s (judged day %d)" % [e["name"], next_judge_day(e)],
				"location": loc_id, "minutes": 30, "special": "lend_exhibition", "item": e["id"],
				"hint": "Your most valuable canvas hangs as a loan: fame for you, a higher value for it."})
		out.append({"id": "enter_" + e["id"], "label": "Submit to %s (judged day %d)" % [e["name"], next_judge_day(e)],
			"location": loc_id, "minutes": 30, "cost": float(e.get("fee", 0)), "special": "enter_exhibition", "item": e["id"],
			"hint": "Your best unsold %s goes before the jury." % " or ".join(PackedStringArray(e["accepts"]))})
	return out


static func perform(a: Dictionary) -> String:
	match a.get("special", ""):
		"enter_exhibition":
			return enter(a.get("item", ""))
		"lend_exhibition":
			return lend(a.get("item", ""))
		"opening_stall":
			return opening_stall(a.get("item", ""))
	return ""


static func blocker(a: Dictionary) -> String:
	if a.get("special", "") == "opening_stall":
		return ""   # only offered on the opening day, once (see actions_at)
	var e := find(a.get("item", ""))
	if e.is_empty():
		return "No such exhibition"
	if entered(e):
		return "Already submitted"
	if not window_open(e):
		return "Submissions are closed"
	if a.get("special", "") == "lend_exhibition":
		return "Your walls are bare" if Game.collection.is_empty() else ""
	if best_work(e) < 0:
		return "Needs an unsold %s" % " or ".join(PackedStringArray(e["accepts"]))
	return ""


static func find(id: String) -> Dictionary:
	for e in Data.exhibitions:
		if e["id"] == id:
			return e
	return {}


static func enter(id: String) -> String:
	var e := find(id)
	var idx := best_work(e)
	var w: Dictionary = Game.works[idx]
	Game.works.remove_at(idx)
	Game.exhibitions[id] = {"work": w, "judge_day": next_judge_day(e), "era": Game.era_id}
	Game.bump("exhibit_enter")
	Game.bump("submit:" + id)   # v3.1: plots can ask for a submission to one show
	Game.log_event("Submitted “%s” to %s." % [w["title"], e["name"]])
	return "You hand over “%s” (quality %d). The jury sits on day %d." % [w["title"], int(w["quality"]), next_judge_day(e)]


## Day 48: lend the most valuable canvas in your collection. Loans always hang.
static func lend(id: String) -> String:
	var e := find(id)
	var best := 0
	for i in Game.collection.size():
		if float(Game.collection[i]["value"]) > float(Game.collection[best]["value"]):
			best = i
	var c: Dictionary = Game.collection[best]
	Game.collection.remove_at(best)
	Game.exhibitions[id] = {"loan": c, "judge_day": next_judge_day(e), "era": Game.era_id}
	Game.bump("loan")
	Game.log_event("Lent %s's “%s” to %s." % [c["artist"], c["title"], e["name"]])
	return "%s's “%s” goes off to %s on loan, judged day %d." % [c["artist"], c["title"], e["name"], next_judge_day(e)]


static func _return_loan(id: String, entry: Dictionary) -> void:
	var e := find(id)
	var c: Dictionary = entry["loan"]
	c["value"] = snappedf(float(c["value"]) * 1.15, 0.5)
	Game.collection.append(c)
	Game.reputation = minf(100.0, Game.reputation + float(e.get("rep", 5)) * 0.6)
	Game.bump("loan_shown")
	Game.log_event("“%s” came back from %s." % [c["title"], e.get("name", "the show")])
	Events.story_card.emit("Your loan at %s" % e.get("name", "the show"),
		"%s's “%s” hung with a card reading “lent by %s”. People asked who %s was.\n\nIt comes home worth %s ₣." % [
			c["artist"], c["title"], Game.display_name, Game.display_name, Economy.fmt(float(c["value"]))])


## Day 52: an opening-day stall sells more units at twice the usual price (cf. run_stall).
static func opening_stall(id: String) -> String:
	var e := find(id)
	Game.set_flag("opening:%d:%s" % [Game.day, id])
	var units := mini(Game.stock, 6 + Game.skill_level("commerce") * 2)
	Game.stock -= units
	var unit_price := Economy.INCOME_SCALE * 3.2 * Economy.price_mult() * (1.0 + Game.skill_level("commerce") * 0.12 + Game.career_rank * 0.06) * 2.0
	Game.add_money(units * unit_price, "from %d sales at the opening" % units)
	Game.bump("stall_sales", units)
	Game.bump("opening_stall")
	Game.bump("earned", int(units * unit_price))
	Game.reputation = minf(100.0, Game.reputation + 1.0)
	return "The crowd spills out of %s straight to your stall. You sell %d crates' worth." % [e["name"], units]


## Called each morning: judge every entry whose day has come.
static func judge_day() -> void:
	for id in Game.exhibitions.keys():
		var entry: Dictionary = Game.exhibitions[id]
		if Game.day >= int(entry["judge_day"]):
			if entry.has("loan"):
				_return_loan(id, entry)
			else:
				_judge(id, entry)
			Game.exhibitions.erase(id)


## Day 56: rivals (rivalry 20+) in this show's era whose craft it accepts enter too.
const RIVAL_TYPES := {"painting": ["painting"], "poetry": ["poem"], "music": ["song"], "prose": ["story", "manuscript"]}


static func rival_entries(e: Dictionary, era_id: String) -> Array:
	var out := []
	for id in Game.rivalry:
		if Relationships.rivalry(id) < 20:
			continue
		var n: Dictionary = Data.npcs.get(id, {})
		if not n.get("eras", []).has(era_id) or n.get("character", "") == Game.character_id:
			continue
		var types: Array = RIVAL_TYPES.get(Relationships._rival_skill(id), [])
		var fits := false
		for t in types:
			fits = fits or e["accepts"].has(t)
		if fits:
			out.append({"id": id, "name": n.get("name", id), "score": 50.0 + Relationships.rivalry(id) * 0.25 + fame_bonus(id) + randf_range(-10.0, 10.0)})
	return out


## Day 62: a rival's medals make them famous (+2 score per medal, up to +10).
static func fame(id: String) -> int:
	return int(Game.rival_fame.get(id, 0))


static func fame_bonus(id: String) -> float:
	return minf(10.0, fame(id) * 2.0)


static func score(w: Dictionary) -> float:
	# Day 243: people at your table speak up for you. Day 240: a jury likes a safe picture.
	var friends: int = load("res://scripts/systems/table.gd").company().size()
	return float(w["quality"]) + Game.reputation * 0.2 + Relationships.rivalry_bonus() + Critics.favor() * 2.0 + friends + float(Making.risk({"risk": w.get("how", {}).get("risk", "own")}).get("jury", 0.0)) + randf_range(-8.0, 8.0)


static func _judge(id: String, entry: Dictionary) -> void:
	var e := find(id)
	var w: Dictionary = entry["work"]
	if e.is_empty():
		Game.works.append(w)
		return
	var s := score(w)
	var jury := float(e["jury"])
	var rivals := rival_entries(e, entry.get("era", Game.era_id))
	var top_rival := {}
	for r in rivals:
		if top_rival.is_empty() or float(r["score"]) > float(top_rival["score"]):
			top_rival = r
	var pm := float(Data.era(entry.get("era", Game.era_id)).get("price_mult", 1.0))
	var title := "Verdict: %s" % _cap(e["name"])
	# A show with no jury (the Indépendants) hangs everything, however the dice fall.
	if jury <= 0.0 or s >= jury:
		var medal: bool = e.get("prize", 0) > 0 and s >= jury + MEDAL_MARGIN
		# Only one medal: a rival who outscores you at medal level takes it.
		var rival_medal: bool = medal and not top_rival.is_empty() and float(top_rival["score"]) > s
		if rival_medal:
			medal = false
		var gain := float(e["rep"]) * (1.5 if medal else 1.0)
		Game.reputation = minf(100.0, Game.reputation + gain)
		Game.bump("exhibit_accepted")
		var body: String = e["accepted"]
		if medal:
			var prize := float(e["prize"]) * pm
			Game.add_money(prize, "a medal at %s" % e["name"])
			Game.bump("exhibit_medal")
			Game.bump("earned_prize", int(prize))
			body += "\n\n[b]A medal![/b] The jury awards you %s ₣." % Economy.fmt(prize)
		# Being seen sells: a buyer often follows; otherwise the work comes home with new fame.
		if randf() < 0.6:
			var price := float(w.get("value", 10.0)) * 1.5
			Game.add_money(price, "“%s”, sold at the exhibition" % w["title"])
			load("res://scripts/systems/legacy.gd").leave(w, "show" if w["type"] == "painting" else "print_review", {"loc": e["location"], "bonus": 10.0 if medal else 0.0})   # day 241
			Game.bump("sell_any")
			Game.bump("earned", int(price))
			body += "\n\nA visitor buys “%s” for %s ₣." % [w["title"], Economy.fmt(price)]
		else:
			Game.works.append(w)
			body += "\n\n“%s” comes home with you, worth more for having been seen." % w["title"]
		if rival_medal:
			body += "\n\nYour work deserved a medal, but %s's was judged better still, and the medal went to them." % top_rival["name"]
			Game.rivalry[top_rival["id"]] = mini(100, Relationships.rivalry(top_rival["id"]) + 5)
			Game.bump("rival_took_medal")
			Game.rival_fame[top_rival["id"]] = fame(top_rival["id"]) + 1
			if fame(top_rival["id"]) == 3:
				Events.toast.emit("%s is the talk of Paris after a third medal." % top_rival["name"])
		body += _rival_notes(rivals, s)
		Game.log_event("Accepted at %s%s." % [e["name"], " (medal)" if medal else ""])
		body += "\n\n" + Critics.review(w["type"], "medal" if medal else "accepted")
		Events.story_card.emit(title, body)
	else:
		Game.reputation = maxf(0.0, Game.reputation - 1.0)
		Game.works.append(w)
		Game.bump("exhibit_refused")
		Game.log_event("Refused by %s." % e["name"])
		var review := Critics.review(w["type"], "refused") + _rival_notes(rivals, s)
		Events.story_card.emit(title, "%s\n\n“%s” is returned to you.\n\n%s" % [e["refused"], w["title"], review])


## Rivals you beat stoke the rivalry; a line for each rival in the show.
static func _rival_notes(rivals: Array, mine: float) -> String:
	var t := ""
	for r in rivals:
		if mine > float(r["score"]):
			t += "\n\nYou outshone %s, who also entered. They won't forget it." % r["name"]
			Game.rivalry[r["id"]] = mini(100, Relationships.rivalry(r["id"]) + 3)
			Game.bump("beat_rival")
		else:
			t += "\n\n%s also entered, and the critics preferred their work." % r["name"]
	return t


## Journal section (see scripts/ui/journal_sections.gd).
static func journal_section() -> String:
	var lines := journal_lines()
	return "" if lines.is_empty() else "[b]Exhibitions[/b]\n" + "\n".join(PackedStringArray(lines))


## One line per show in this era for the journal.
static func journal_lines() -> Array:
	var out := []
	for e in in_era():
		var d := next_judge_day(e)
		var state := "submitted" if entered(e) else ("open now" if window_open(e) else "opens day %d" % (d - WINDOW))
		out.append("%s — %s; judged day %d (%s)" % [_cap(e["name"]), " / ".join(PackedStringArray(e["accepts"])), d, state])
	return out


## First letter only: String.capitalize() would turn "the Salon de Paris" into "The Salon De Paris".
static func _cap(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1)
