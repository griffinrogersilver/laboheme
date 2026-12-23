extends RefCounted
## Day 210: work and rest at the café, in every era and every life (data/cafe_job.json).
##   "Wait tables for a shift" — the café shift (scripts/minigames/cafe_shift.gd): wages and tips,
##   a staff meal, four hours gone, tired legs.
##   "Write at your table" / "Talk with a regular" — saves the game, with a small lift.
## An action provider (scripts/systems/action_providers.gd); the shift itself opens through
## Events.minigame_requested, hosted by main.gd.

const PATH := "res://data/cafe_job.json"
const HANDLES := ["cafe_shift", "cafe_write", "cafe_talk"]
const Shift = preload("res://scripts/minigames/cafe_shift.gd")

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func era_cfg() -> Dictionary:
	return cfg().get("eras", {}).get(Game.era_id, cfg().get("eras", {}).get("1947", {}))


static func head_waiter() -> bool:
	return Game.count("cafe_shifts") >= int(cfg().get("promotion_at", 5))


static func wage() -> float:
	return float(cfg().get("head_waiter_wage", 6.0)) if head_waiter() else float(cfg().get("wage", 4.0))


static func cafe_name() -> String:
	return Data.location_name("cafe", Game.era_id)


static func actions_at(loc_id: String) -> Array:
	if loc_id != "cafe" or cfg().is_empty():
		return []
	return [
		{"id": "cafe_shift", "label": "%s (about %d ₣ and tips)" % ["Work a shift as head waiter" if head_waiter() else "Wait tables for a shift", int(wage())],
			"special": "cafe_shift", "location": "cafe", "minutes": 0,
			"hint": "Take the orders, fetch them from the zinc, carry them out, collect the bill. The quicker you are, the better the tips."},
		{"id": "cafe_write", "label": "Write at your table (saves the game)", "special": "cafe_write", "location": "cafe", "minutes": 0,
			"hint": "A coffee, a notebook, an hour: the day goes down on paper."},
		{"id": "cafe_talk", "label": "Talk with a regular (saves the game)", "special": "cafe_talk", "location": "cafe", "minutes": 0,
			"hint": "Tonight it's %s." % era_cfg().get("regular", "a regular")},
	]


static func blocker(a: Dictionary) -> String:
	if a.get("special", "") == "cafe_shift" and float(Game.needs.get("energy", 100.0)) < 15.0:
		return "You're too tired to work a shift"
	return ""


static func perform(a: Dictionary) -> String:
	match String(a.get("special", "")):
		"cafe_shift":
			Events.minigame_requested.emit("cafe_shift")
			return ""
		"cafe_write":
			Game.change_need("inspiration", 6.0)
			Game.advance_time(60)
			Game.save_game()
			return "You write up the day at your table at %s." % cafe_name()
		"cafe_talk":
			Game.change_need("social", 8.0)
			Game.advance_time(45)
			Game.save_game()
			var g: Array = era_cfg().get("gossip", [])
			if not g.is_empty():
				# day 211: the regular has news, real gossip of the day, a different piece each visit
				var line := String(g[Game.count("cafe_gossip") % g.size()])
				Game.bump("cafe_gossip")
				return "You talk for an hour with %s. \"%s\"" % [era_cfg().get("regular", "a regular"), line]
			return "You talk for an hour with %s." % era_cfg().get("regular", "a regular")
	return ""


## The level for a shift, ready to add to the screen.
static func make_shift(seed_value: int = 0):
	var lv = Shift.new()
	var e := era_cfg()
	lv.keep_record = false
	lv.back_to = "the café"
	lv.setup({"id": "cafe_shift", "title": "A shift at %s" % cafe_name(), "cafe": cafe_name(),
		"artist": "Waiting tables", "year": Data.era(Game.era_id).get("name", Game.era_id), "kind": "a light shift",
		"seconds": 90, "menu": e.get("menu", ["coffee", "wine"]), "looks": cfg().get("looks", [{}]),
		"wage": wage(), "famous": e.get("famous", []),
		"blurb": "The patron needs another pair of hands. Apron on.",
		"how": "Walk to a table with ! to take the order. Fetch it from the zinc when it's ready (you can carry three), take it out, and come back for the bill (₣). Patience runs down at every table: quick service, bigger tips.",
		"about": "Most of the artists in this game waited at some time on the kindness of a café: a warm room, a table for the price of a coffee, a patron who let the bill run. Some, like Kiki, worked in cafés and bakeries before anyone knew their names."}, seed_value)
	return lv


## Pays out a finished shift and returns the line for the corner.
static func settle(lv) -> String:
	var pay: float = lv.earnings() if lv.state == "end" or lv.t > 0.0 else 0.0
	if pay <= 0.0:
		return ""
	Game.add_money(pay, "A shift at %s" % cafe_name())
	Game.change_need("hunger", float(cfg().get("staff_meal", 30)))
	Game.change_need("energy", -float(cfg().get("tiredness", 22)))
	Game.add_skill_xp("charm", 4)
	Game.advance_time(int(cfg().get("shift_minutes", 240)))
	Game.bump("cafe_shifts")
	Game.bump("cafe_served", int(lv.served))
	var line := "Shift over: %.1f ₣ in wages and tips, and the staff meal." % pay
	if String(lv.famous_served) != "":
		line += " You served %s, who tipped well." % lv.famous_served
		Game.log_event("Waited on %s at %s." % [lv.famous_served, cafe_name()])
	if Game.count("cafe_shifts") == int(cfg().get("promotion_at", 5)):
		Events.story_card.emit("Head waiter", "The patron of %s takes you aside after your fifth shift: from now on you're head waiter, at %d francs a shift. The other waiters grumble, and then ask for your advice." % [cafe_name(), int(cfg().get("head_waiter_wage", 6.0))])
	Events.stats_changed.emit()
	return line
