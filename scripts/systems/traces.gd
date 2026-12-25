extends RefCounted
## Day 241: time answers back (data/traces.json). Three small things you can leave in one Paris and
## find in another, once the clock is open: a tree outside the Café des Heures Perdues, your initials
## under a café table, and a letter in a bookstall that strangers answer over a hundred years. All of
## it is the game's own invention. Works that turn up again are in legacy.gd.
## A trace: {kind: tree|initials|letter, id, era, day}.

const PATH := "res://data/traces.json"
const HANDLES := ["leave_trace", "find_trace"]
const LATEST := "1947"   # what you leave in 1971 has nobody left to find it here

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func left(kind: String) -> Dictionary:
	for t in Game.traces:
		if t["kind"] == kind:
			return t
	return {}


## Years since you left it, seen from the era you're in (negative: not yet).
static func age(t: Dictionary) -> int:
	return int(Game.era_id) - int(String(t.get("era", Game.era_id)))


static func leave(kind: String, id: String = "") -> String:
	if not left(kind).is_empty():
		return ""
	Game.traces.append({"kind": kind, "id": id, "era": Game.era_id, "day": Game.day})
	Game.bump("trace_left")
	Events.street_changed.emit()
	Game.change_need("inspiration", 6.0)
	Events.stats_changed.emit()
	match kind:
		"tree":
			Game.log_event("Planted a tree outside the Café des Heures Perdues.")
			return String(cfg()["tree"]["plant"])
		"initials":
			Game.log_event("Carved your initials under a table at %s." % Data.location_name("cafe", Game.era_id))
			return String(cfg()["initials"]["carve"])
	Game.log_event("Hid a letter in a bookstall.")
	return String(cfg()["letter"]["hide"])


# --- the tree ------------------------------------------------------------------------------------------

## How your tree looks this year: [id, words], or [] if there's no tree here.
static func tree_now() -> Array:
	var t := left("tree")
	if t.is_empty() or age(t) < 0:
		return []
	for a in cfg()["tree"]["ages"]:
		if age(t) >= int(a[0]) and age(t) <= int(a[1]):
			return [a[2], a[3]]
	return []


# --- the letter ------------------------------------------------------------------------------------------

static func letter_kind(id: String) -> Dictionary:
	for k in cfg()["letter"]["kinds"]:
		if k["id"] == id:
			return k
	return {}


## Everything written under your letter by this year, oldest first: [[era, answer], ...]
static func answers() -> Array:
	var t := left("letter")
	var out: Array = []
	if t.is_empty():
		return out
	var given: Dictionary = letter_kind(String(t["id"])).get("answers", {})
	for e in Data.era_order:
		if int(e) > int(String(t["era"])) and int(e) <= int(Game.era_id) and given.has(e):
			out.append([e, String(given[e])])
	return out


# --- actions (see action_providers.gd) ---------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	var out: Array = []
	if not Game.has_flag(String(cfg().get("offer_after", "clock_unlocked"))):
		return out
	var early := int(Game.era_id) <= int(LATEST)
	match loc_id:
		"horloge":
			var tree := left("tree")
			if tree.is_empty() and early:
				out.append(_leave("tree", "", "Plant a tree outside the door", loc_id, 30, "It won't look like much this year."))
			elif not tree_now().is_empty():
				out.append(_find("tree", "Sit under your tree" if age(tree) > 20 else "Sit beside your tree", loc_id, 60, tree_now()[1]))
		"cafe":
			var mine := left("initials")
			if mine.is_empty() and early:
				out.append(_leave("initials", "", "Carve your initials under the table", loc_id, 15, "Where the waiter's cloth doesn't reach."))
			elif not mine.is_empty() and age(mine) > 0 and not Game.has_flag("trace_found:initials:" + Game.era_id):
				out.append(_find("initials", "Feel under the edge of the tables", loc_id, 15, "You left something here once."))
		"bookstalls":
			var note := left("letter")
			if note.is_empty() and early:
				for k in cfg()["letter"]["kinds"]:
					out.append(_leave("letter", String(k["id"]), "Hide a letter in the book on beekeeping. " + String(k["label"]), loc_id, 15, "Somebody may find it. Somebody may answer."))
			elif not note.is_empty() and age(note) > 0:
				out.append(_find("letter", "Look in the book on beekeeping", loc_id, 15, "Nobody ever buys it."))
	return out


static func _leave(kind: String, id: String, label: String, loc: String, minutes: int, hint: String) -> Dictionary:
	return {"id": "leave_%s%s" % [kind, id], "label": label, "location": loc, "minutes": minutes, "special": "leave_trace", "kind": kind, "item": id, "hint": hint}


static func _find(kind: String, label: String, loc: String, minutes: int, hint: String) -> Dictionary:
	return {"id": "find_" + kind, "label": label, "location": loc, "minutes": minutes, "special": "find_trace", "kind": kind, "hint": hint}


static func blocker(a: Dictionary) -> String:
	if a.get("special", "") == "find_trace" and a.get("kind", "") == "tree" and Game.has_flag("sat_tree:%d" % Game.day):
		return "Once a day is enough, for a tree"
	return ""


static func perform(a: Dictionary) -> String:
	var kind := String(a.get("kind", ""))
	if a.get("special", "") == "leave_trace":
		return leave(kind, String(a.get("item", "")))
	return find(kind)


## You go back to something you left. The first time in each era means the most.
static func find(kind: String) -> String:
	var t := left(kind)
	if t.is_empty():
		return ""
	var first := not Game.has_flag("trace_found:%s:%s" % [kind, Game.era_id])
	Game.set_flag("trace_found:%s:%s" % [kind, Game.era_id])
	if first:
		Game.bump("trace_found")
		Game.change_need("inspiration", 14.0)
	match kind:
		"tree":
			Game.set_flag("sat_tree:%d" % Game.day)
			Game.change_need("energy", 8.0)
			Game.change_need("inspiration", 5.0)
			return String(cfg()["tree"]["sit"].get(String(tree_now()[0]) if not tree_now().is_empty() else "sapling", ""))
		"initials":
			Events.story_card.emit("Under the edge", String(cfg()["initials"]["found"].get(Game.era_id, "They're still there.")))
			return ""
	var body := "Your own handwriting, %d:\n“%s”\n" % [int(String(t["era"])), letter_kind(String(t["id"])).get("text", "")]
	for r in answers():
		body += "\n%s, in another hand:\n“%s”\n" % [r[0], r[1]]
	if answers().is_empty():
		body += "\nNobody has written anything under it yet."
	Events.story_card.emit("In the book on beekeeping", body + "\nYou put it back.")
	return ""
