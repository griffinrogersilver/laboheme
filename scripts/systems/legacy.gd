extends RefCounted
## Day 241: what survives (data/legacy.json). You can't change history, only what it keeps. Every work
## that leaves your hands is followed from then on: whose hands it went to, how good and how bold it
## was, whether your name was known and whether anyone would miss it decide how likely it is to reach
## 1971. Each work has its own fixed luck, so nothing is rolled again when you look: what you do
## about it changes the odds, not the dice.
##   Legacy.leave(work, "gallery", {"loc": "gallery"})      a work goes out into the world
##   Legacy.odds(entry)                                     0..100, to reach 1971
##   Legacy.alive_in(entry, "1925")                         does it still exist then?
##   Legacy.final()                                         every work, with how it ended
## An entry in Game.legacy is the work itself plus "left": {way, day, era, loc, who}.

const Making = preload("res://scripts/systems/making.gd")
const PATH := "res://data/legacy.json"
const LAST := 1971
const HANDLES := ["ask_after", "find_work", "brass_plate"]
const KEPT := 90             # entries followed; beyond that the likeliest losses are forgotten
const PICTURES := 60         # of those, how many keep their picture in the save
const DUSTY := 16            # days a work can lie about before Madame Personne may come for it
const VISIT_EVERY := 11
const FINDS := 2             # how many things turn up when you step into a later year
const NAMED := 12.0          # everything lasts better once somebody dry-shod is looking after it

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func family(w: Dictionary) -> String:
	match String(w.get("type", "painting")):
		"painting": return "painting"
		"song": return "song"
		"manuscript": return "manuscript"
	return "paper"


# --- leaving your hands -------------------------------------------------------------------------------

## The way a work leaves when it's sold at this place.
static func way_of_sale(loc_id: String, w: Dictionary) -> String:
	match loc_id:
		"gallery", "salon": return "gallery" if family(w) == "painting" else "print"
		"bookshop": return "print"
		"market", "quay": return "market"
	return "cafe" if family(w) == "painting" else "print"


static func leave(w: Dictionary, way: String, opts: Dictionary = {}) -> Dictionary:
	var e := w.duplicate()
	if not e.has("luck"):
		e["luck"] = _luck_of(e)
	e["left"] = {"way": way, "day": Game.day, "era": Game.era_id, "loc": String(opts.get("loc", "")), "who": String(opts.get("who", "")), "rep": int(Game.reputation)}
	if opts.has("bonus"):
		e["left"]["bonus"] = float(opts["bonus"])
	Game.legacy.append(e)
	Game.bump("left_your_hands")
	_thin_out()
	return e


## For works made before day 241: always the same number for the same work.
static func _luck_of(w: Dictionary) -> float:
	return float(absi(hash("%s|%s|%s" % [w.get("title", ""), w.get("day", 0), w.get("quality", 0)])) % 1000) / 1000.0


static func _thin_out() -> void:
	if Game.legacy.size() > KEPT:
		var worst := 0
		for i in Game.legacy.size():
			if odds(Game.legacy[i]) < odds(Game.legacy[worst]):
				worst = i
		Game.legacy.remove_at(worst)
		Game.bump("legacy_forgotten")
	var with_pic: Array = Game.legacy.filter(func(e): return e.has("pic"))
	if with_pic.size() > PICTURES:
		with_pic.sort_custom(func(a, b): return odds(a) < odds(b))
		with_pic[0].erase("pic")


# --- the odds ---------------------------------------------------------------------------------------------

static func year(era_id: String) -> int:
	return int(era_id)


## How likely this is to reach 1971. Works still with you count as things left in your room.
static func odds(e: Dictionary) -> int:
	var left: Dictionary = e.get("left", {})
	var way := String(left.get("way", "kept"))
	var base := float(cfg().get("ways", {}).get(way, {"base": 30}).get("base", 30))
	if base <= 0.0:
		return 0
	if base >= 100.0:
		return 100
	var how: Dictionary = e.get("how", {})
	base += (float(e.get("quality", 40)) - 50.0) * 0.35
	base += float(Making.cfg().get("risks", {}).get(String(how.get("risk", "own")), {}).get("last", 0.0))
	base += float(left.get("rep", int(Game.reputation))) * 0.12
	base += float(left.get("bonus", 0.0)) + float(e.get("noticed", 0.0))
	var who := String(left.get("who", ""))
	if way == "gift" and who != "":
		base += float(clampi(Game.relationship(who), 0, 100)) * 0.22
	base += minf(8.0, 2.0 * missed_by())
	if Game.has_flag("ending_named"):
		base += NAMED
	base += {"1872": -8.0, "1874": -8.0, "1887": -5.0, "1947": 6.0, "1971": 25.0}.get(String(left.get("era", e.get("era", Game.era_id))), 0.0)
	return clampi(int(base), 2, 97)


## Close friends: people who'd notice if something of yours went missing.
static func missed_by() -> int:
	var n := 0
	for id in Game.relationships:
		if int(Game.relationships[id]) >= 50:
			n += 1
	if Game.table.has("seats"):   # day 243: or simply notice that you weren't at the table
		n = maxi(n, (Game.table["seats"].get(Game.era_id, []) as Array).filter(func(x): return x != "").size())
	return n


static func word(e: Dictionary) -> String:
	var o := odds(e)
	for w in cfg().get("words", []):
		if o >= int(w[0]):
			return String(w[1])
	return ""


## Does it still exist in this year? If it reaches 1971 it was there all along.
static func alive_in(e: Dictionary, era_id: String) -> bool:
	var from := year(String(e.get("left", {}).get("era", e.get("era", Game.era_id))))
	var to := year(era_id)
	if to <= from:
		return odds(e) > 0
	var p := odds(e) / 100.0
	if p <= 0.0:
		return false
	return float(e.get("luck", 0.5)) < pow(p, float(to - from) / maxf(1.0, LAST - from))


# --- what became of it --------------------------------------------------------------------------------------------

static func _fits(t: Dictionary, e: Dictionary, by: int) -> bool:
	var left: Dictionary = e.get("left", {})
	var from := String(left.get("era", e.get("era", "")))
	if t.has("ways") and not t["ways"].has(String(left.get("way", "kept"))):
		return false
	if t.has("to") and year(from) > year(String(t["to"])):
		return false
	if t.has("from") and year(from) < year(String(t["from"])):
		return false
	var when := int(t.get("year", 1900))
	return when == 1900 or not t.has("year") or (when >= year(from) and when <= by)


## The story of how it lasted or didn't, always the same for the same work: {t, lent}.
static func story(e: Dictionary, alive: bool, by: int = LAST) -> Dictionary:
	var all: Array = cfg().get("alive" if alive else "lost", {}).get(family(e), [])
	var way := String(e.get("left", {}).get("way", "kept"))
	var fit: Array = all.filter(func(t): return _fits(t, e, by))
	var own: Array = fit.filter(func(t): return t.has("ways") and t["ways"].has(way))
	if ["evicted", "taken", "burnt", "painted_over"].has(way) and not own.is_empty():
		fit = own   # nothing else could have happened
	if fit.is_empty():
		return {"t": "Nobody can say what became of it." if not alive else "It's still about, if you know where to look.", "lent": "Private collection"}
	var pick: Dictionary = fit[absi(hash("%s|%s" % [e.get("title", ""), e.get("luck", 0.0)])) % fit.size()]
	return {"t": String(pick["t"]).replace("{who}", _who(e)).replace("{place}", _where(e)), "lent": String(pick.get("lent", ""))}


static func _who(e: Dictionary) -> String:
	var id := String(e.get("left", {}).get("who", ""))
	return String(Data.npcs.get(id, {}).get("name", "a friend")) if id != "" else "a friend"


static func _where(e: Dictionary) -> String:
	var left: Dictionary = e.get("left", {})
	var loc := String(left.get("loc", ""))
	return Data.location_name(loc, String(left.get("era", Game.era_id))) if Data.locations.has(loc) else "a stall"


static func _at(e: Dictionary) -> String:
	var left: Dictionary = e.get("left", {})
	var loc := String(left.get("loc", ""))
	return Data.at_place(loc, String(left.get("era", Game.era_id))) if Data.locations.has(loc) else "at a stall"


## "Sold at the Café Guerbois, 1874."
static func did(e: Dictionary) -> String:
	var left: Dictionary = e.get("left", {})
	var t := String(cfg().get("ways", {}).get(String(left.get("way", "kept")), {}).get("did", "Out in the world"))
	return "%s, %s." % [t.replace("{who}", _who(e)).replace("{place}", _where(e)).replace("{at}", _at(e)), left.get("era", e.get("era", ""))]


## Every work of this life as 1971 finds it: [{work, alive, t, lent}]. Works still with you count as
## left behind in your room, unless you're standing in 1971 with them under your arm.
static func final() -> Array:
	var out: Array = []
	for e in Game.legacy:
		out.append(_ending(e))
	for w in Game.works:
		var e: Dictionary = w.duplicate()
		e["left"] = {"way": "kept", "day": Game.day, "era": Game.era_id, "loc": "home", "who": "", "rep": int(Game.reputation)}
		if not e.has("luck"):
			e["luck"] = _luck_of(e)
		var x := _ending(e)
		x["of"] = w      # day 249: `work` is a copy; this is the one in your room
		out.append(x)
	return out


static func _ending(e: Dictionary) -> Dictionary:
	var alive := alive_in(e, "1971")
	if String(e.get("left", {}).get("era", "")) == "1971" and odds(e) > 0:
		alive = float(e.get("luck", 0.5)) < odds(e) / 100.0 + 0.25   # hardly time to be lost
	var s := story(e, alive)
	return {"work": e, "alive": alive, "t": s["t"], "lent": s["lent"], "way": did(e)}


# --- stepping into a later year ---------------------------------------------------------------------------------------

## What of yours has turned up here. Called when you arrive by the clock; the finds wait in Game.finds
## until you go and look.
static func on_arrival(era_id: String) -> void:
	Game.finds = Game.finds.filter(func(f): return f["era"] == era_id)
	if Game.has_flag("arrived:%s:%d" % [era_id, Game.day]):
		return
	Game.set_flag("arrived:%s:%d" % [era_id, Game.day])
	var taken := {}
	for f in Game.finds:
		taken[f["at"]] = true
	var older: Array = []
	for i in Game.legacy.size():
		var e: Dictionary = Game.legacy[i]
		if year(String(e["left"]["era"])) < year(era_id) and not e.get("seen_in", []).has(era_id) and alive_in(e, era_id):
			older.append(i)
	older.sort_custom(func(a, b): return float(Game.legacy[a].get("luck", 0.5)) < float(Game.legacy[b].get("luck", 0.5)))
	for i in older:
		if Game.finds.size() >= FINDS:
			break
		var e: Dictionary = Game.legacy[i]
		var spots: Array = cfg().get("finds", {}).get(family(e), []).filter(func(s): return s["era"] == era_id and not taken.has(s["at"]) and Data.location_open(String(s["at"]), era_id))
		if spots.is_empty():
			continue
		var s: Dictionary = spots[absi(hash(String(e["title"]))) % spots.size()]
		taken[s["at"]] = true
		var seen: Array = e.get("seen_in", [])
		seen.append(era_id)
		e["seen_in"] = seen
		Game.finds.append({"era": era_id, "at": s["at"], "t": s["t"], "title": e["title"], "luck": e["luck"]})
	Events.street_changed.emit()


static func _entry_of(f: Dictionary) -> int:
	for i in Game.legacy.size():
		if Game.legacy[i]["title"] == f["title"] and is_equal_approx(float(Game.legacy[i].get("luck", -1.0)), float(f["luck"])):
			return i
	return -1


static func find_at(loc_id: String) -> Dictionary:
	for f in Game.finds:
		if f["at"] == loc_id and f["era"] == Game.era_id and _entry_of(f) >= 0:
			return f
	return {}


static func price() -> float:
	return float(cfg().get("buy_back", {}).get(Game.era_id, 20))


## The find is dealt with: "buy" it back, "tell" them what it is, or "leave" it.
static func settle_find(loc_id: String, what: String) -> String:
	var f := find_at(loc_id)
	if f.is_empty():
		return ""
	var i := _entry_of(f)
	var e: Dictionary = Game.legacy[i]
	Game.finds.erase(f)
	Game.bump("works_found")
	Events.street_changed.emit.call_deferred()
	match what:
		"buy":
			if Game.money < price():
				Game.finds.append(f)
				return "They want more than you've got."
			Game.money -= price()
			Game.legacy.remove_at(i)
			e.erase("left")
			e["noticed"] = float(e.get("noticed", 0.0)) + 12.0
			e["came_back"] = Game.era_id
			Game.works.append(e)
			Game.log_event("Bought back “%s”, made in %s." % [e["title"], e["era"]])
			return "You carry “%s” home under your arm. It weighs less than you remember." % e["title"]
		"tell":
			e["noticed"] = float(e.get("noticed", 0.0)) + 26.0
			Game.log_event("Told somebody in %s what “%s” was." % [Game.era_id, e["title"]])
			var told: Array = cfg().get("told", ["You tell them."])
			return String(told[absi(hash(String(e["title"]))) % told.size()])
	return "You leave it where it is. It has got this far without you."


# --- actions (see action_providers.gd) -----------------------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	var out: Array = []
	if loc_id == "horloge" and Game.has_flag("clock_unlocked") and not Game.legacy.is_empty():
		out.append({"id": "ask_after", "label": "Ask Ondine what became of your things", "location": loc_id, "minutes": 15, "special": "ask_after",
			"hint": "She keeps a ledger."})
	var f := find_at(loc_id)
	if not f.is_empty():
		out.append({"id": "find_work", "label": "Look closer: something here is yours", "location": loc_id, "minutes": 10, "special": "find_work", "item": loc_id,
			"hint": String(f["t"])})
	return out


static func blocker(_a: Dictionary) -> String:
	return ""


static func perform(a: Dictionary) -> String:
	match String(a.get("special", "")):
		"find_work":
			Events.find_opened.emit(String(a.get("item", "")))
			return ""
		"brass_plate":
			hang_on_the_nail(String(a.get("item", "")) == "named")
			return ""
	Events.story_card.emit("Ondine's ledger", ledger())
	return ""


## What Ondine can tell you today: how your things stand, seen from the year you're in.
static func ledger() -> String:
	var lines: Array = []
	var here: Array = Game.legacy.duplicate()
	here.reverse()
	for e in here:
		if lines.size() >= 5:
			break
		var from := year(String(e["left"]["era"]))
		if year(Game.era_id) > from:
			var alive := alive_in(e, Game.era_id)
			var now := "Still about, in %s. It %s." % [Game.era_id, word(e)]
			if not alive:
				now = String(story(e, false, year(Game.era_id))["t"])
			elif Game.era_id == "1971":
				now = String(story(e, true)["t"])
			lines.append("“%s” (%s). %s" % [e["title"], e["era"], now])
		else:
			lines.append("“%s”: %s It %s." % [e["title"], did(e), word(e)])
	if lines.is_empty():
		return "“Nothing of yours has gone out into the world yet,” says Ondine. “It can't very well survive in a drawer.”"
	return "She runs a finger down the page.\n\n" + "\n\n".join(PackedStringArray(lines))


# --- Madame Personne ----------------------------------------------------------------------------------------------------------

## Each morning. She comes for something nobody has looked at in a long while; or, if you've been good
## to her, she brings something back.
static func morning() -> void:
	if not Game.has_flag("clock_unlocked") or Game.has_flag("ending_named"):
		return
	if Game.day - Game.count("personne_day") < VISIT_EVERY:
		return
	if Game.relationship("personne") >= 25:
		var gone: Array = Game.legacy.filter(func(e): return e["left"]["way"] == "taken")
		if not gone.is_empty():
			var e: Dictionary = gone[0]
			Game.legacy.erase(e)
			e.erase("left")
			Game.works.append(e)
			_visited()
			Events.toast.emit("A parcel by the door, tied with a bootlace: “%s”. She's given it back." % e["title"])
			Game.log_event("Madame Personne gave back “%s”." % e["title"])
			return
	var dusty := -1
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if Game.day - int(w.get("day", Game.day)) >= DUSTY and String(w.get("era", "")) == Game.era_id and (dusty < 0 or int(w["quality"]) < int(Game.works[dusty]["quality"])):
			dusty = i
	if dusty < 0 or Game.works.size() < 4:
		return
	var w: Dictionary = Game.works[dusty]
	Game.works.remove_at(dusty)
	leave(w, "taken", {"loc": "home"})
	_visited()
	Events.toast.emit("Something has gone from behind the door. You can't quite think what was on it. (Madame Personne has been.)")
	Game.log_event("“%s” is gone. Nobody had looked at it for a while." % w["title"])


static func _visited() -> void:
	Game.bump("personne_day", Game.day - Game.count("personne_day"))


## Once she has her name back, everyone uses it (and the next life starts with her as she was).
static func rename() -> void:
	if Data.npcs.has("personne"):
		var named := Game.has_flag("ending_named")
		Data.npcs["personne"]["name"] = "Honorine Vial" if named else "Madame Personne"
		Data.npcs["personne"]["role"] = "Painter" if named else "A woman with a portfolio"


## The end of "What Survives": your best work hangs at Ondine's for good, under one name or the other.
static func hang_on_the_nail(named: bool) -> void:
	var best := -1
	for i in Game.works.size():
		if best < 0 or int(Game.works[i]["quality"]) > int(Game.works[best]["quality"]):
			best = i
	var e := {}
	if best >= 0:
		e = leave(Game.works[best], "plate", {"loc": "horloge"})
		Game.works.remove_at(best)
	else:   # everything has already gone out: she gets the best of it back for you
		for x in Game.legacy:
			if odds(x) > 0 and (e.is_empty() or int(x["quality"]) > int(e["quality"])):
				e = x
		if e.is_empty():
			return
		e["left"]["way"] = "plate"
	if named:
		e["by"] = "Honorine Vial"
	Game.log_event("“%s” hangs on Ondine's nail%s." % [e["title"], ", under Honorine Vial's name" if named else ""])


# --- giving -----------------------------------------------------------------------------------------------------------------------

const GIFT_AT := 15          # friendship before you'd give someone your work
const GIFT_EVERY := 7


static func can_give(npc_id: String) -> String:
	if Game.works.is_empty():
		return "nothing to give"
	if Game.relationship(npc_id) < GIFT_AT:
		return "needs friendship %d" % GIFT_AT
	if Game.counters.has("gave:" + npc_id) and Game.day - Game.count("gave:" + npc_id) < GIFT_EVERY:
		return "again in %d days" % (GIFT_EVERY - Game.day + Game.count("gave:" + npc_id))
	return ""


static func give(npc_id: String, w: Dictionary) -> String:
	if can_give(npc_id) != "" or not Game.works.has(w):
		return ""
	Game.works.erase(w)
	Game.relationships[npc_id] = clampi(Game.relationship(npc_id) + 5 + int(w.get("quality", 40)) / 10, -100, 100)
	Game.counters["gave:" + npc_id] = Game.day
	leave(w, "gift", {"who": npc_id})
	Game.bump("gave_work")
	Game.log_event("Gave “%s” to %s." % [w["title"], Data.npcs.get(npc_id, {}).get("name", npc_id)])
	Events.stats_changed.emit()
	var q := int(w.get("quality", 40))
	if q >= 65:
		return "Nobody says anything for a while. “You're sure?”"
	return "“For me?” It goes under the arm, face inwards, as if somebody might take it back." if q >= 35 else "“It's very kind of you,” they say, and look for the right way up."
