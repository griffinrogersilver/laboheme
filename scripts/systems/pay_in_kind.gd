extends RefCounted
## Day 242: hunger costs something. At the café you can pay for supper with something you made, and
## at home the concierge may take a picture against the rent. It's a bad bargain and sometimes the only
## one: what you hand over is gone, and what hangs by a till has a middling chance of lasting
## (systems/legacy.gd). A good picture is worth several suppers, put on the slate.
## True in outline of many painters: Agostina Segatori fed Van Gogh for flower pieces (HISTORY.md).
##
## The player chooses the work (ui/work_picker.gd puts it in the action as "work"); left alone, the
## one worth least goes.
##
## Day 249: only painters could buy a week that way. Everybody else (and a painter with nothing good
## enough) can give the concierge an evening's work: data/rent_by_hand.json, by career.

const Legacy = preload("res://scripts/systems/legacy.gd")
const HANDLES := ["supper_in_kind", "slate_supper", "rent_in_kind", "rent_by_hand"]
const PATH := "res://data/rent_by_hand.json"
const MEAL := 3.5            # the plat du jour (data/locations.json), before the era's prices
const OF_ITS_WORTH := 0.6    # what a café owner allows for art
const MOST := 6              # suppers for one work
const RENT_SHARE := 0.45     # of a week's rent: what a picture must be worth to the concierge


static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## What the concierge would let you do for her, or {}: she only has so many letters and so many nieces.
static func by_hand() -> Dictionary:
	var last := Game.count("rent_by_hand_day")
	if last > 0 and Game.day - last < int(cfg().get("again_after", 21)):
		return {}
	return cfg().get("jobs", {}).get(Game.career_id, {})


## The end of the warning on rent day: what she might take instead.
static func hint() -> String:
	if Game.career_id != "painter" and Game.works.any(func(w): return w["type"] == "painting"):
		return "She might take a picture against it."
	return String(by_hand().get("hint", "She might take a picture against it." if Game.career_id == "painter" else ""))


static func edible() -> Array:
	return Game.works.filter(func(w): return ["painting", "poem", "song"].has(String(w["type"])))


static func suppers_for(w: Dictionary) -> int:
	return clampi(int(float(w.get("value", 0.0)) * OF_ITS_WORTH / (MEAL * _prices())), 1, MOST)


static func _prices() -> float:
	return float(Data.era(Game.era_id).get("price_mult", 1.0))


static func on_the_slate() -> int:
	return Game.count("slate:" + Game.era_id)


static func good_enough_for_rent() -> Array:
	var due := float(Data.era(Game.era_id).get("rent", 20)) * RENT_SHARE
	return Game.works.filter(func(w): return w["type"] == "painting" and float(w.get("value", 0.0)) >= due)


# --- actions (see action_providers.gd) ------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	var out: Array = []
	if loc_id == "cafe":
		if on_the_slate() > 0:
			out.append({"id": "slate_supper", "label": "Supper, on the slate (%d left)" % on_the_slate(), "location": loc_id, "minutes": 45, "special": "slate_supper",
				"needs": {"hunger": 50, "social": 6, "health": 2}, "hint": "Your picture is watching you eat it."})
		elif not edible().is_empty():
			out.append({"id": "supper_in_kind", "label": "Pay for supper with something you made…", "location": loc_id, "minutes": 45, "special": "supper_in_kind", "picks": "supper",
				"needs": {"hunger": 50, "social": 8, "health": 2}, "hint": "The patron keeps it. A good one is worth several suppers."})
	elif loc_id == "home" and Game.rent_arrears > 0 and Game.home_level > 0:
		if not good_enough_for_rent().is_empty():
			out.append({"id": "rent_in_kind", "label": "Offer the concierge a picture against the rent…", "location": loc_id, "minutes": 20, "special": "rent_in_kind", "picks": "rent", "urgent": true,
				"hint": "She has an eye. She won't take a bad one."})
		elif not by_hand().is_empty():
			var job := by_hand()
			out.append({"id": "rent_by_hand", "label": String(job["label"]), "location": loc_id, "minutes": int(job["minutes"]), "special": "rent_by_hand", "urgent": true,
				"needs": job.get("needs", {}), "hint": "It clears what you owe. She won't ask twice in a season."})
	return out


static func blocker(_a: Dictionary) -> String:
	return ""


## What each choice would mean, for the picker.
static func says(a: Dictionary, w: Dictionary) -> String:
	if String(a.get("special", "")) == "rent_in_kind":
		return "It would clear what you owe. She'd hang it in the lodge, where the post is sorted."
	var n := suppers_for(w)
	return ("“That's supper,” says the patron." if n == 1 else "“That's supper until %s,” says the patron. (%d suppers)" % [_day_name(n), n])


static func _day_name(n: int) -> String:
	return ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][(Game.day - 1 + n - 1) % 7]


static func perform(a: Dictionary) -> String:
	match String(a.get("special", "")):
		"slate_supper":
			Game.bump("slate:" + Game.era_id, -1)
			Game.bump("ate_on_the_slate")
			return "Plat du jour, and nothing on the bill." if on_the_slate() > 0 else "Plat du jour. The patron wipes your name off the slate."
		"supper_in_kind":
			return _supper(_chosen(a, edible()))
		"rent_in_kind":
			return _rent(_chosen(a, good_enough_for_rent()))
		"rent_by_hand":
			var job := by_hand()
			Game.rent_arrears = 0
			Game.counters["rent_by_hand_day"] = Game.day
			Game.bump("rent_by_hand")
			Game.log_event("The rent, paid in an evening's work for the concierge.")
			Events.story_card.emit(String(job.get("title", "The rent")), String(job.get("done", "")))
			return ""
	return ""


static func _chosen(a: Dictionary, from: Array) -> Dictionary:
	var w = a.get("work", null)
	if w is Dictionary and from.has(w):
		return w
	var least := {}
	for x in from:
		if least.is_empty() or float(x["value"]) < float(least["value"]):
			least = x
	return least


static func _supper(w: Dictionary) -> String:
	if w.is_empty():
		return ""
	var n := suppers_for(w)
	Game.works.erase(w)
	Legacy.leave(w, "supper", {"loc": "cafe"})
	Game.bump("slate:" + Game.era_id, n - 1)
	Game.bump("paid_in_kind")
	Game.log_event("Paid for %s with “%s”." % ["supper" if n == 1 else "%d suppers" % n, w["title"]])
	return "“%s” goes up by the till. You eat with your back to it." % w["title"] if w["type"] == "painting" else "“%s” goes under the glass of the bar. You eat." % w["title"]


static func _rent(w: Dictionary) -> String:
	if w.is_empty():
		return ""
	Game.works.erase(w)
	Legacy.leave(w, "rent", {"loc": "home"})
	Game.rent_arrears = 0
	Game.bump("rent_in_kind")
	Game.log_event("The concierge took “%s” against the rent." % w["title"])
	return "She holds “%s” at arm's length for a long time. “It can stay,” she says. “So can you.”" % w["title"]


## What of yours hangs in this café.
static func on_the_wall() -> Array:
	return Game.legacy.filter(func(e): return e["left"]["way"] == "supper" and e["left"]["era"] == Game.era_id)
