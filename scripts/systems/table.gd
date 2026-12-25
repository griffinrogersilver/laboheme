extends RefCounted
## Day 243: your table at the café (data/table.json). Five chairs and yours. Who sits in them follows
## from what you do: every option of every story decision has somebody who comes closer or gets up,
## and you see it at the table the next evening. Friends who aren't asked drift off; some people won't
## sit together; and anyone who has got up can be talked to. The chairs matter: company feeds you
## (social, inspiration), gives a writer lines, speaks up for you before a jury, and would miss you.
##   Table.seated()                 the five chairs in this era: npc ids, "" for an empty one
##   Table.on_choice(plot, step, choice)   called by Plots.choose
##   Table.morning()                what the last few days have done to the table
## State: Game.table = {seats: {era: [ids]}, mood: {id: n}, away: {id: until day}, hurt: {id: tries}, news: [...]}

const Notebook = preload("res://scripts/systems/notebook.gd")
const PATH := "res://data/table.json"
const HANDLES := ["sit_table", "mend", "ask_over"]
const PLACE := "your_table"
const CHAIRS := 5
const COMES := 6             # a reaction this warm fills a chair
const GETS_UP := -6          # and one this cold empties it
const WOUNDED := -12         # a real quarrel takes two tries to mend
const SULK := 9              # days somebody stays away if nothing is said
const JOINS := 22            # friendship plus mood at which somebody sits down unasked
const FROM := 18 * 60        # when they come…
const UNTIL := 23 * 60       # …and go home
const DRIFT := 11            # days without a word before a chair empties

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func _state() -> Dictionary:
	for k in ["seats", "mood", "away", "hurt"]:
		if not Game.table.has(k):
			Game.table[k] = {}
	if not Game.table.has("news"):
		Game.table["news"] = []
	return Game.table


static func name_of(id: String) -> String:
	return String(Data.npcs.get(id, {}).get("name", id))


static func _here(id: String) -> bool:
	var n: Dictionary = Data.npcs.get(id, {})
	var eras: Array = n.get("eras", [])
	return not n.is_empty() and (eras.has(Game.era_id) or eras.has("all")) and (n.get("character", "") == "" or n.get("character", "") != Game.character_id)


## Day 248: some people won't sit down with you, whatever they think of the soup: the pairs of
## not_together hold when you are one of them.
static func wont(id: String) -> bool:
	for p in cfg().get("not_together", []):
		if (p[0] == id and p[1] == Game.character_id) or (p[1] == id and p[0] == Game.character_id):
			return true
	return id == "personne"      # nobody has ever seen Madame Personne sit down


## Would somebody get up if they came?
static func _in_the_way(id: String) -> bool:
	for p in cfg().get("not_together", []):
		if (p[0] == id and seated().has(p[1])) or (p[1] == id and seated().has(p[0])):
			return true
	return false


# --- the chairs ----------------------------------------------------------------------------------------

static func seated() -> Array:
	var s := _state()
	if not s["seats"].has(Game.era_id):
		s["seats"][Game.era_id] = _first_evening()
	var list: Array = s["seats"][Game.era_id]
	while list.size() < CHAIRS:
		list.append("")
	return list


## Who's already at your table when a life, or a chapter, begins.
static func _first_evening() -> Array:
	var out: Array = []
	var all: Dictionary = cfg().get("regulars", {})
	var mine: Array = all.get("%s_%s" % [Game.character_id, Game.era_id], all.get(Game.character_id, []) if Game.era_id == Game.native_era else [])
	if mine.is_empty():
		mine = [String(cfg().get("waiters", {}).get(Game.era_id, ""))]
	for id in mine:
		if _here(String(id)):
			out.append(id)
			_state()["mood"][id] = maxi(int(_state()["mood"].get(id, 0)), JOINS - Game.relationship(id))
			Game.last_seen[id] = Game.day
	return out


static func company() -> Array:
	return seated().filter(func(id): return id != "")


static func standing(id: String) -> int:
	return Game.relationship(id) + int(_state()["mood"].get(id, 0))


static func is_away(id: String) -> bool:
	return int(_state()["away"].get(id, 0)) > Game.day


## Everyone in this era who has got up and not come back.
static func away() -> Array:
	return _state()["away"].keys().filter(func(id): return is_away(id) and _here(id))


## Sits somebody down. If every chair is taken, the one who cares least gives theirs up. Returns the
## lines to say about it.
static func seat(id: String) -> Array:
	var list := seated()
	if list.has(id) or not _here(id) or wont(id):
		return []
	var lines: Array = []
	for p in cfg().get("not_together", []):   # some people won't sit together
		if not p.slice(0, 2).has(id):
			continue
		var other: String = p[1] if p[0] == id else p[0]
		if list.has(other):
			list[list.find(other)] = ""
			lines.append(String(p[2]).replace("{gone}", name_of(other)).replace("{came}", name_of(id)))
	var at := list.find("")
	if at < 0:
		at = 0
		for i in list.size():
			if standing(list[i]) < standing(list[at]):
				at = i
		if standing(list[at]) >= standing(id):
			return lines
	list[at] = id
	_state()["away"].erase(id)
	_state()["hurt"].erase(id)
	Game.last_seen[id] = Game.day
	Game.bump("table_joined")
	Events.table_changed.emit()
	return lines


static func leave(id: String, days: int, wound: int = 0) -> void:
	var list := seated()
	if list.has(id):
		list[list.find(id)] = ""
		Game.bump("table_left")
	if days > 0:
		_state()["away"][id] = Game.day + days
		_state()["hurt"][id] = 2 if wound <= WOUNDED else 1
	Events.table_changed.emit()


# --- what your decisions do ---------------------------------------------------------------------------------

static func reactions(pid: String, step_id: String, choice_id: String) -> Array:
	return cfg().get("choices", {}).get("%s:%s:%s" % [pid, step_id, choice_id], [])


## A decision is known at the table by the next evening.
static func on_choice(pid: String, step_id: String, choice_id: String) -> void:
	for r in reactions(pid, step_id, choice_id):
		_state()["news"].append({"day": Game.day + 1, "who": r[0], "by": int(r[1]), "line": r[2]})


## Anything else that makes somebody think better or worse of you (the Saturday verdict, a quarrel).
static func word_gets_round(who: String, by: int, line: String) -> void:
	_state()["news"].append({"day": Game.day + 1, "who": who, "by": by, "line": line})


## You sold a picture of somebody you know. They'll have an opinion about the price.
static func on_sale(w: Dictionary, price: float) -> void:
	var how: Dictionary = w.get("how", {})
	var who := String(how.get("who", ""))
	if who == "" or not _here(who):
		return
	var proud := price >= float(w["quality"]) * 0.8
	var l: Array = cfg().get("sold_proud" if proud else "sold_hurt", [])
	if l.is_empty():
		return
	word_gets_round(who, 6 if proud else -6, String(l[(Game.day + absi(hash(who))) % l.size()]).replace("{who}", name_of(who)).replace("{price}", String.num(price, 0)).replace("{title}", String(w["title"])))


static func morning() -> void:
	var s := _state()
	seated()
	var said: Array = []
	var later: Array = []
	for n in s["news"]:
		if int(n["day"]) > Game.day:
			later.append(n)
		elif _here(String(n["who"])):
			said.append_array(_react(n))
	s["news"] = later
	if not said.is_empty():
		Events.story_card.emit("At your table", "\n\n".join(PackedStringArray(said)))
		Game.log_event("At your table: " + String(said[0]))
		return
	said = _drift()   # nobody has done anything; people come and go all the same
	if not said.is_empty():
		Events.toast.emit(" ".join(PackedStringArray(said)))
		Game.log_event("At your table: " + String(said[0]))


static func _react(n: Dictionary) -> Array:
	var who := String(n["who"])
	var by := int(n["by"])
	var s := _state()
	var was := seated().has(who)
	s["mood"][who] = clampi(int(s["mood"].get(who, 0)) + by, -40, 60)
	var lines: Array = [String(n["line"])]
	if by >= COMES:
		s["mood"][who] = maxi(int(s["mood"][who]), JOINS - Game.relationship(who))
		var others := seat(who)
		if not was and seated().has(who):
			lines[0] += " " + String(cfg().get("joined", "")).replace("{who}", name_of(who))
		lines.append_array(others)
	elif by <= GETS_UP:
		leave(who, SULK, by)
		lines[0] += " " + String(cfg().get("left", "")).replace("{who}", name_of(who))
	return lines


## Nobody has done anything: friends turn up of their own accord, and drift off the same way.
static func _drift() -> Array:
	for id in company():
		if Game.day - int(Game.last_seen.get(id, Game.day)) >= DRIFT:
			leave(id, 0)
			return [_line("drifts", id)]
	if seated().has(""):
		var best := ""
		for id in Game.relationships:
			if _here(id) and not seated().has(id) and not is_away(id) and not wont(id) and not _in_the_way(id) and Game.relationship(id) >= 10 and standing(id) >= JOINS and (best == "" or standing(id) > standing(best)):
				best = id
		if best != "" and Game.day % 2 == 0:
			var others := seat(best)
			return [_line("comes", best)] + others
	return []


static func _line(key: String, who: String) -> String:
	var l: Array = cfg().get(key, ["…"])
	return String(l[(Game.day + absi(hash(who))) % l.size()]).replace("{who}", name_of(who))


# --- in the evening ---------------------------------------------------------------------------------------------

## Which chair somebody is walking to at this time of day (0-4), or -1. The world asks.
static func chair_for(id: String, minute: int) -> int:
	if minute < FROM or minute >= UNTIL or not Game.table.has("seats"):
		return -1
	return seated().find(id)


static func open_now() -> bool:
	return Game.minute >= FROM - 60 and Game.minute < UNTIL


# --- actions (see action_providers.gd) -------------------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	var out: Array = []
	if loc_id != PLACE and not (loc_id == "cafe" and open_now()):
		return out
	var here := company()
	out.append({"id": "sit_table", "label": "Sit down at your table (%s)" % ("%d of %d chairs taken" % [here.size(), CHAIRS] if not here.is_empty() else "nobody comes any more"), "location": loc_id, "minutes": 75, "special": "sit_table",
		"needs": {"social": 4 + 6 * here.size(), "inspiration": 2 + 2 * here.size(), "energy": -3}, "hint": "They come at six and go home at eleven."})
	if loc_id == "cafe":
		return out
	for id in away().slice(0, 3):
		out.append({"id": "mend_" + id, "label": "Go and make it up with %s" % name_of(id), "location": loc_id, "minutes": 60, "cost": 1.0, "special": "mend", "item": id,
			"hint": "It may take more than one try." if int(_state()["hurt"].get(id, 1)) > 1 else "You'll have to say it out loud."})
	if here.size() < CHAIRS:
		var who := _would_come()
		if who != "":
			out.append({"id": "ask_" + who, "label": "Ask %s to your table" % name_of(who), "location": loc_id, "minutes": 20, "special": "ask_over", "item": who,
				"hint": "An empty chair is only a chair."})
	return out


static func _would_come() -> String:
	var best := ""
	for id in Game.relationships:
		if _here(id) and not seated().has(id) and not is_away(id) and not wont(id) and Game.relationship(id) >= 12 and (best == "" or standing(id) > standing(best)):
			best = id
	return best


static func blocker(a: Dictionary) -> String:
	match String(a.get("special", "")):
		"sit_table":
			if Game.has_flag("sat:%d" % Game.day):
				return "You've had your evening"
			if Game.has_flag("stay_in:%d" % Game.day):   # day 245
				return "You said that you were busy"
			if not open_now():
				return "They come at six"
		"mend":
			if Game.has_flag("mended:%s:%d" % [a.get("item", ""), Game.day]):
				return "Leave it till tomorrow"
	return ""


static func perform(a: Dictionary) -> String:
	var id := String(a.get("item", ""))
	match String(a.get("special", "")):
		"sit_table":
			return _sit()
		"mend":
			return mend(id)
		"ask_over":
			_state()["mood"][id] = maxi(int(_state()["mood"].get(id, 0)), JOINS - Game.relationship(id))
			var others := seat(id)
			return " ".join(PackedStringArray([_line("asked", id)] + others))
	return ""


static func _sit() -> String:
	Game.set_flag("sat:%d" % Game.day)
	Game.bump("sat_at_table")
	var here := company()
	if here.is_empty():
		return String(cfg().get("alone", ""))
	for id in here:
		Game.relationships[id] = clampi(Game.relationship(id) + 2, -100, 100)
		Game.last_seen[id] = Game.day
	var names: Array = here.map(name_of)
	var list: String = names[0] if names.size() == 1 else ", ".join(PackedStringArray(names.slice(0, names.size() - 1))) + " and " + String(names[-1])
	var text := _next_line("sit" if names.size() > 1 else "sit_one").replace("{list}", list).replace("{who}", list)
	var evening := Game.count("sat_at_table")
	var who: String = here[evening % here.size()]
	if evening % 2 == 0:      # day 248: every other evening, what they were talking about
		var b := String(names[(evening / 2) % names.size()])
		var a := String(names[(evening / 2 + 1) % names.size()])
		return text + " " + (_next_line("topics").replace("{a}", a).replace("{b}", b) if names.size() > 1 else _next_line("solo").replace("{who}", list))
	var says: Array = Data.npcs.get(who, {}).get("lines_by_era", {}).get(Game.era_id, Data.npcs.get(who, {}).get("lines", []))
	if not says.is_empty():
		var line := String(says[Game.next_of("table_said:" + who) % says.size()])
		text += " “%s” says %s." % [line, name_of(who)]
		Notebook.hear(line, name_of(who), "said")
	return text


## The lines of a list in turn, each life starting somewhere else in it, so nothing comes round again
## until all of it has been said.
static func _next_line(key: String) -> String:
	var l: Array = cfg().get(key, [""])
	return String(l[(Game.next_of("table_line:" + key) + absi(hash(Game.character_id + key))) % l.size()])


static func mend(id: String) -> String:
	var s := _state()
	Game.set_flag("mended:%s:%d" % [id, Game.day])
	Game.bump("made_it_up")
	var tries := int(s["hurt"].get(id, 1)) - 1
	if tries > 0:
		s["hurt"][id] = tries
		return _line("mend_hard", id)
	s["away"].erase(id)
	s["hurt"].erase(id)
	s["mood"][id] = maxi(int(s["mood"].get(id, 0)) + 8, JOINS - Game.relationship(id))
	Game.relationships[id] = clampi(Game.relationship(id) + 3, -100, 100)
	var others := seat(id)
	return " ".join(PackedStringArray([_line("mend", id)] + others))
