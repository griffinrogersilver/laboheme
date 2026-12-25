extends RefCounted
## Day 245: a demon that bargains, and lies (data/bargain.json). Late in the evening, at home, your
## life's own demon (demons.gd) sometimes makes an offer instead of a fight:
##   night      "one brilliant night's work, for the week after it"
##   that_one   "get rid of that one"
##   they_said  "they don't really like you; stay in"
## Each is a lie, and daylight shows it with your own things: the night's work is never as good as it
## looked, the picture it wants gone is always the best in the room, the friend was glad you came. What
## does make you better is dull and true: a few days running of sleep, food and company (stretch()).
## When you've seen through it often enough you can show it the list of your best works and what sort
## of week each came from, and it goes. It never asks you to hurt yourself; the most it can destroy is
## a canvas; a help line is on the screen.
## State: Game.bargain = {last, yes, no, seen, week_until, stretch, talked, slept, over: {key: day}}

const Demons = preload("res://scripts/systems/demons.gd")
const Making = preload("res://scripts/systems/making.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const Table = preload("res://scripts/systems/table.gd")
const Letters = preload("res://scripts/systems/letters.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const TimeSys = preload("res://scripts/systems/time_system.gd")
const PATH := "res://data/bargain.json"
const FIRST_DAY := 8
const EVERY := 6                 # days between visits
const FROM := 21 * 60            # after nine at night…
const UNTIL := 3 * 60            # …or before three
const CHANCE := 0.3              # on an evening when nothing's wrong
const WEEK := 5                  # how long the bill takes to pay
const SEE_THROUGH := 3           # how often you must have caught it out before the list will do
const STRETCH_FROM := 2
const STRETCH_BEST := 6.0

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func demon() -> String:
	return String(Demons.mine().get("name", "Doubt"))


# --- does it come tonight? -------------------------------------------------------------------------------

static func is_late() -> bool:
	return Game.minute >= FROM or Game.minute < UNTIL


static func is_over() -> bool:
	return Game.bargain.get("over", {}).has(Demons.key())


static func due() -> bool:
	if not is_late() or Game.day < FIRST_DAY or is_over() or Demons.is_near() or Demons.mine().is_empty():
		return false
	if Game.day - int(Game.bargain.get("last", 0)) < EVERY:
		return false
	var last: Dictionary = Game.nail.get("last", {})
	if Game.mood() < 45.0 or (int(last.get("day", -9)) >= Game.day - 1 and int(last.get("hands", 5)) <= 1):
		return true
	return absf(sin(Game.day * 12.9898 + hash(Game.character_id) % 97)) < CHANCE


## Called when you come home (main.gd).
static func on_location(loc_id: String) -> void:
	if loc_id == "home" and due():
		Events.bargain_offered.emit()


# --- the offer ----------------------------------------------------------------------------------------------

## The best thing in the room. That's always the one it wants gone.
static func best_here() -> Dictionary:
	var best: Dictionary = {}
	for w in Game.works:
		if best.is_empty() or int(w["quality"]) > int(best["quality"]):
			best = w
	return best


## Somebody who would open the door at this hour.
static func friend() -> String:
	var never: Array = cfg().get("not_tonight", {}).get(Game.character_id, [])
	var best := ""
	for id in Table.company():
		if not never.has(id) and (best == "" or Table.standing(id) > Table.standing(best)):
			best = id
	if best == "":
		for id in Game.relationships:
			if not never.has(id) and Table._here(id) and Game.relationship(id) >= 20 and (best == "" or Game.relationship(id) > Game.relationship(best)):
				best = id
	if best == "":
		var other := String(cfg().get("instead", {}).get(Game.character_id, ""))
		return other if other != "" and Table._here(other) else ""
	return best


static func can_make() -> bool:
	return ["painter", "poet", "bard", "writer"].has(Game.career_id)


## Tonight's lie: {lie, i, text, options: [[id, label], …], title, friend}. They take turns.
static func offer() -> Dictionary:
	var kinds: Array = []
	var w := best_here()
	var who := friend()
	if can_make():
		kinds.append("night")
	if Game.works.size() >= 3 and w.get("quality", 0) >= 30:
		kinds.append("that_one")
	if who != "":
		kinds.append("they_said")
	if kinds.is_empty():
		return {}
	var visits := int(Game.bargain.get("visits", 0))
	var lie: String = kinds[visits % kinds.size()]
	var c: Dictionary = cfg()["lies"][lie]
	var i := visits / kinds.size() % (c["say"] as Array).size()
	var o := {"lie": lie, "i": i, "title": String(w.get("title", "")), "friend": who, "text": "", "options": []}
	o["text"] = _fill(String(c["say"][i]), o)
	var paper := Legacy.family(w) != "painting" if not w.is_empty() else false
	for id in ["yes", "no", "friend"]:
		if id == "friend" and who == "":
			continue
		var key: String = id
		if lie == "that_one" and id != "friend":
			key = "%s_%s" % [id, "paper" if paper else "painting"]
		o["options"].append([id, _fill(String(c["options"][key]), o)])
	if has_list():
		o["options"].append(["list", String(cfg()["list"]["option"])])
	return o


static func _fill(t: String, o: Dictionary) -> String:
	var d := Letters.mid_sentence(demon())
	return t.replace("{demon}", d).replace("{Demon}", demon()).replace("{title}", String(o.get("title", ""))).replace("{friend}", Table.name_of(String(o.get("friend", ""))))


static func _one(lines, o: Dictionary) -> String:
	if lines is Array:
		return _fill(String(lines[int(o["i"]) % (lines as Array).size()]), o)
	return _fill(String(lines), o)


# --- the answer -------------------------------------------------------------------------------------------------

## Does what you chose, all but the morning. Returns what happens that night.
static func answer(o: Dictionary, what: String) -> String:
	var b := Game.bargain
	b["last"] = Game.day
	b["visits"] = int(b.get("visits", 0)) + 1
	Game.bump("bargain:%s:%s" % [o["lie"], what])
	var c: Dictionary = cfg()["lies"][o["lie"]]
	if what == "list":
		b["no"] = int(b.get("no", 0)) + 1
		return _show_list(o)
	if what == "yes":
		b["yes"] = int(b.get("yes", 0)) + 1
		b["stretch"] = 0
	else:
		b["no"] = int(b.get("no", 0)) + 1
	match "%s:%s" % [o["lie"], what]:
		"night:yes": _brilliant_night(o)
		"that_one:yes": _destroy(o)
		"that_one:friend":
			_give(o)
		"night:friend", "they_said:friend":
			Game.relationships[o["friend"]] = clampi(Game.relationship(o["friend"]) + 5, -100, 100)
			Game.change_need("social", 14.0)
			Game.last_seen[o["friend"]] = Game.day
	return _one(c[what], o)


## At four in the morning it says what it always says. The true quality is a little under what you do
## on an ordinary day; it is worked out now and shown at daylight.
static func _brilliant_night(o: Dictionary) -> void:
	var made: Array = Game.works + Game.legacy
	var usual := 40.0
	if not made.is_empty():
		usual = 0.0
		var last: Array = made.slice(maxi(0, made.size() - 8))
		for w in last:
			usual += float(w.get("quality", 40)) / last.size()
	var kind: Array = {"painter": ["painting", "painting", 40.0], "poet": ["poem", "poetry", 14.0], "bard": ["song", "music", 16.0], "writer": ["story", "prose", 30.0]}[Game.career_id]
	var plan := {"risk": "all", "at": "home", "night": true, "minute": 3 * 60}
	if kind[0] == "painting":
		plan["manner"] = Making.own_manner()
		plan["tags"] = ["night", "indoors"]
		plan["subject"] = "things"
	else:
		plan["lines"] = load("res://scripts/systems/notebook.gd").pick_three("home", "worn")
	plan["title"] = String(Making.titles(plan, kind[0])[0])
	var Economy = load("res://scripts/systems/economy.gd")
	var w: Dictionary = Economy.create_work(kind[0], kind[1], kind[2], 0.0, plan)
	w["quality"] = int(clampf(usual - 5.0 + randf_range(-6.0, 4.0), 5.0, 95.0))
	w["value"] = snappedf(maxf(1.0, Economy.INCOME_SCALE * float(kind[2]) * float(w["quality"]) / 50.0 * Economy.price_mult() * 0.8), 0.5)
	o["title"] = String(w["title"])
	Game.bargain["week_until"] = Game.day + WEEK


static func _destroy(o: Dictionary) -> void:
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if String(w["title"]) == o["title"]:
			o["quality"] = int(w["quality"])
			Game.works.remove_at(i)
			Legacy.leave(w, "painted_over" if Legacy.family(w) == "painting" else "burnt", {"loc": "home"})
			return


static func _give(o: Dictionary) -> void:
	for w in Game.works:
		if String(w["title"]) == o["title"]:
			Game.works.erase(w)
			Game.relationships[o["friend"]] = clampi(Game.relationship(o["friend"]) + 8, -100, 100)
			Legacy.leave(w, "gift", {"who": o["friend"]})
			Game.last_seen[o["friend"]] = Game.day
			Game.change_need("social", 14.0)
			Game.bump("gave_work")
			return


# --- the morning ---------------------------------------------------------------------------------------------------

## The night passes (asleep, unless you worked through it) and daylight says how it really was.
static func daylight(o: Dictionary, what: String) -> String:
	var to_morning := maxi(60, TimeSys.minutes_until_morning())
	if o["lie"] == "night" and what == "yes":
		Needs.sleep(to_morning, 0.0)   # the hours go by; you don't rest in them
		Game.needs["energy"] = 14.0
		Game.needs["hunger"] = minf(float(Game.needs["hunger"]), 34.0)
	else:
		Needs.sleep(to_morning, load("res://scripts/systems/economy.gd").sleep_quality())
	if what == "list":
		return _fill(String(cfg()["list"]["after"]), o)
	var c: Dictionary = cfg()["lies"][o["lie"]]
	var parts: Array = [_one(c["day_" + what], o)]
	if o["lie"] == "night" and what == "yes":
		parts.append(_the_truth(o))
		parts.append(_fill(String(c["bill"]), o))
	if what == "yes":
		if o["lie"] == "they_said":
			Game.set_flag("stay_in:%d" % Game.day)
			Table.word_gets_round(String(o["friend"]), 4, _fill(String(c["next_day"]), o))
			Game.change_need("social", -14.0)
		Game.change_need("inspiration", -6.0)
	else:
		Game.bargain["seen"] = int(Game.bargain.get("seen", 0)) + 1
		Game.change_need("inspiration", 9.0 if what == "friend" or o["lie"] == "that_one" else 4.0)
	return "\n\n".join(PackedStringArray(parts))


## The best thing you've made, and what sort of day it came from; if there's nothing better to show,
## that this one was no better.
static func _the_truth(o: Dictionary) -> String:
	var c: Dictionary = cfg()["lies"]["night"]
	var best := {}
	var mine := 0
	for w in Game.works + Game.legacy:
		if String(w["title"]) == o["title"] and w.get("how", {}).get("night", false):
			mine = int(w["quality"])
		elif _good_day(w) and (best.is_empty() or int(w["quality"]) > int(best["quality"])):
			best = w
	if best.is_empty() or int(best["quality"]) <= mine:
		return String(c["no_better"])
	var h: Dictionary = best.get("how", {})
	var when := Making.clock(int(h.get("minute", 720))) if h.has("minute") else "in the daytime"
	return String(c["best"]).replace("{best}", String(best["title"])).replace("{when}", when)


## Made on an ordinary day or a good one, and not in a sleepless night.
static func _good_day(w: Dictionary) -> bool:
	var h: Dictionary = w.get("how", {})
	return not h.get("night", false) and not ["starved", "worn", "low"].has(String(h.get("state", "plain")))


# --- the list ----------------------------------------------------------------------------------------------------------

static func five_best() -> Array:
	var all: Array = (Game.works + Game.legacy).filter(func(w): return w.has("quality") and not w.has("artist"))
	all.sort_custom(func(a, b): return int(a["quality"]) > int(b["quality"]))
	return all.slice(0, 5)


static func has_list() -> bool:
	return int(Game.bargain.get("seen", 0)) >= SEE_THROUGH and five_best().size() == 5


static func _show_list(o: Dictionary) -> String:
	var n: int = five_best().filter(_good_day).size()
	var over: Dictionary = Game.bargain.get("over", {})
	over[Demons.key()] = Game.day
	Game.bargain["over"] = over
	Game.bargain.erase("week_until")
	Game.change_need("inspiration", 20.0)
	Game.bump("showed_the_list")
	Game.log_event("Showed %s the list. It left by the door." % Letters.mid_sentence(demon()))
	return _fill(String(cfg()["list"]["text"]), o).replace("{count}", String(cfg()["counts"][n]))


## For the journal: the evidence, as it stands.
static func evidence() -> Array:
	var out: Array = []
	for w in five_best():
		var h: Dictionary = w.get("how", {})
		var st: String = {"starved": "made hungry", "worn": "made worn out", "low": "made on a bad day", "good": "made in good heart"}.get(String(h.get("state", "")), "made on an ordinary day")
		if h.get("night", false):
			st = "made in one night, for %s" % Letters.mid_sentence(demon())
		out.append("“%s” (%d) — %s" % [w["title"], int(w["quality"]), st])
	return out


static func journal_section() -> String:
	var l := evidence()
	if l.size() < 3 or int(Game.bargain.get("visits", 0)) == 0:
		return ""
	return "[b]The best things you've made, so far[/b]\n  " + "\n  ".join(PackedStringArray(l))


# --- what's true: a good stretch -------------------------------------------------------------------------------------------

static func stretch() -> int:
	return int(Game.bargain.get("stretch", 0))


## What a few days of sleep, food and company add to anything you make.
static func stretch_bonus() -> float:
	var n := stretch()
	return 0.0 if n < STRETCH_FROM else minf(STRETCH_BEST, 1.0 + float(n))


static func stretch_line() -> String:
	return String(cfg().get("stretch", "")) % stretch() if stretch() >= STRETCH_FROM else ""


## Every morning: was yesterday a day of sleep, food and company?
static func morning() -> void:
	var b := Game.bargain
	var talked := Game.count("talk_any") + Game.count("sat_at_table")
	var slept := Game.count("action:sleep") + int(b.get("no", 0))
	var rough := Game.count("passed_out") + Game.count("slept_rough")
	var good := talked > int(b.get("talked", 0)) and slept > int(b.get("slept", 0)) and rough == int(b.get("rough", 0)) and float(Game.needs["hunger"]) >= 22.0
	b["talked"] = talked
	b["slept"] = slept
	b["rough"] = rough
	b["stretch"] = stretch() + 1 if good else maxi(0, stretch() - 2)
	if b.has("week_until"):
		if Game.day > int(b["week_until"]):
			b.erase("week_until")
			Events.toast.emit(String(cfg().get("week_end", "")))
		else:
			if Game.day == int(b["week_until"]) - WEEK + 2:
				Events.toast.emit(String(cfg().get("week", "")))
				if not Table.company().is_empty():
					var who: String = Table.company()[Game.day % Table.company().size()]
					var say := func(key: String) -> String:
						return Table.named(String(cfg()[key][Game.day % cfg()[key].size()]), "{who}", who)
					Table.word_gets_round(who, -6, say.call("stood_up"), say.call("stood_up_there"))   # day 249: nobody waits for somebody who came
			Game.change_need("energy", -14.0)
			Game.change_need("inspiration", -8.0)
			b["stretch"] = 0


static func owes() -> bool:
	return Game.bargain.has("week_until")
