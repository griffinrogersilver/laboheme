extends RefCounted
## Day 244: the Saturday verdict (data/verdict.json). There's one nail by the café's door. Every
## Saturday one of your works can hang on it, and five people say what they think, out loud: a
## painter, the butcher, a friend from your table (or a stranger), somebody at the back who votes with
## the room, and that week's judge. On Sunday the café's one-sheet newspaper prints the result, and
## says who the next judge is and what they'd like to see, so the week has something to aim at, or to
## refuse. What pleases a Saturday isn't always what lasts (see legacy.gd).
##   Verdict.judge(week)          this week's judge
##   Verdict.can_hang()           the works you could put up
##   Verdict.hold(work, words)    the evening: {hands, voices, judge, …}, kept in Game.nail["last"]
##   Verdict.morning()            the notice, the reminder, and Sunday's paper
## State: Game.nail = {last: {...}, shown: [[day, era, title, hands, want], …], held: day}

const HowHard = preload("res://scripts/systems/how_hard.gd")
const Making = preload("res://scripts/systems/making.gd")
const Table = preload("res://scripts/systems/table.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Press = preload("res://scripts/systems/press.gd")
const PATH := "res://data/verdict.json"
const HANDLES := ["saturday_nail"]
const FROM := 16 * 60
const FIRST_NOTICE := 3          # the day the nail goes up
const REP := [-1.0, 0.0, 1.0, 2.0, 3.5, 6.0]
const WORTH := [0.92, 1.0, 1.05, 1.15, 1.3, 1.6]
const NOTICED := [0.0, 0.0, 2.0, 4.0, 7.0, 12.0]
const CHEER := [-6.0, -2.0, 2.0, 6.0, 10.0, 16.0]
const LAUGHED_AT := 8.0          # a risk nobody liked is still talked about
const HAT := 1.2                 # francs a hand, before the year's prices
const NOISE := 8.0

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


# --- the week ----------------------------------------------------------------------------------------------

static func is_saturday() -> bool:
	return Game.day % 7 == 6


static func week(day: int = -1) -> int:
	return (Game.day if day < 0 else day) / 7


## The judge of the Saturday in this week, in this year of Paris.
static func judge(w: int = -1, era: String = "") -> Dictionary:
	var e := era if era != "" else Game.era_id
	var all: Array = cfg().get("judges", []).filter(func(j): return j["era"] == e)
	if all.is_empty():
		return {}
	return all[(week() if w < 0 else w) % all.size()]


static func want(j: Dictionary) -> Dictionary:
	return cfg().get("wants", {}).get(String(j.get("want", "")), {})


static func waiter() -> String:
	return Table.name_of(String(Table.cfg().get("waiters", {}).get(Game.era_id, "")))


# --- what could hang there ------------------------------------------------------------------------------------

## Your works, best first; for a collector, the pictures you've bought. Nothing hangs twice.
static func can_hang() -> Array:
	var out: Array = Game.works.filter(func(w): return not w.has("nail"))
	if out.is_empty() or Game.career_id == "patron":
		for c in Game.collection:
			if not c.has("nail") and not c.get("real", false):   # day 249: Picasso's portrait of Stein stays over the sofa
				out.append(c)
	out.sort_custom(func(a, b): return quality(a) > quality(b))
	return out


static func is_bought(w: Dictionary) -> bool:
	return w.has("artist")


static func kind(w: Dictionary) -> String:
	return "collection" if is_bought(w) else String(w.get("type", "painting"))


static func noun(w: Dictionary) -> String:
	return String({"painting": "picture", "collection": "picture", "poem": "poem", "song": "song", "manuscript": "page", "story": "story"}.get(kind(w), "work"))


static func quality(w: Dictionary) -> float:
	if is_bought(w):   # a collector is judged on the eye, not the hand
		# Day 248: and not on the price. What's worth a great deal is as likely to be laughed at.
		var odd := float(absi(hash("%s|%s" % [w["title"], w["artist"]])) % 37) - 18.0
		return clampf(33.0 + Game.skill_level("commerce") * 2.0 + minf(12.0, (float(w["value"]) / maxf(1.0, float(w["bought"])) - 1.0) * 10.0) + odd, 8.0, 96.0)
	return float(w.get("quality", 40))


## What it's about, as the nail's judges see it: a picture's subject and light, a page's themes.
static func about(w: Dictionary) -> Array:
	var how: Dictionary = w.get("how", {})
	var out: Array = (how.get("tags", []) as Array).duplicate()
	for t in ["sitter", "self", "things"]:
		if String(how.get("subject", "")) == t:
			out.append(t)
	if is_bought(w):
		out.append(["street", "trees", "sitter", "things", "water", "night"][absi(hash(String(w["title"]))) % 6])
	return out


static func themes(w: Dictionary) -> Array:
	var out: Array = []
	for l in w.get("how", {}).get("lines", []):
		if l is Array and l.size() > 2 and not out.has(l[2]):
			out.append(l[2])
	return out


static func matches(w: Dictionary, j: Dictionary) -> bool:
	var x := want(j)
	return about(w).any(func(t): return x.get("tags", []).has(t)) or themes(w).any(func(t): return x.get("themes", []).has(t))


## What people expect of you by now: mostly what you've been doing, a little of your name.
static func expected() -> float:
	var past: Array = (Game.works + Game.legacy).filter(func(w): return w.has("quality"))
	past.sort_custom(func(a, b): return int(a.get("day", 0)) > int(b.get("day", 0)))
	past = past.slice(0, 6)
	var usual := 42.0
	if not past.is_empty():
		usual = 0.0
		for w in past:
			usual += float(w["quality"]) / past.size()
	return 8.0 + usual * 0.87 + Game.reputation * 0.04


## For the picker: how this one stands with the judge.
static func note(w: Dictionary) -> String:
	var j := judge()
	var x := String(want(j).get("word", ""))
	return "%s would like %s. %s" % [j.get("name", "The judge"), x, "There's some in this." if matches(w, j) else "There isn't any here."]


# --- Saturday night ----------------------------------------------------------------------------------------------

## The five people whose opinion counts tonight, in the order they give it: {who, name, look, friend}.
static func room() -> Array:
	var c := cfg()
	var out: Array = []
	for who in ["painter", "butcher", "friend", "back", "judge"]:
		var p := {"who": who, "name": String(c["names"].get(who, "")), "look": c["looks"].get(who, {}), "friend": ""}
		if who == "judge":
			var j := judge()
			p["name"] = String(j.get("name", ""))
			p["look"] = j.get("look", {})
		elif who == "friend":
			var here := Table.company()
			if here.is_empty():
				p["name"] = String(c["names"]["matches"])
				p["look"] = c["looks"]["matches"]
			else:
				p["friend"] = here[Game.day % here.size()]
				p["name"] = Table.name_of(p["friend"])
				p["look"] = Data.npcs.get(p["friend"], {}).get("look", {})
		out.append(p)
	return out


## Hangs `w`, says `words` ("silence", "talk" or "cheek") and asks the room. Returns the evening.
static func hold(w: Dictionary, words: String, roll: int = -1) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = roll if roll >= 0 else hash("%s %d %s" % [w.get("title", ""), Game.day, words])
	var j := judge()
	var risk := String(w.get("how", {}).get("risk", "own"))
	var base := quality(w) - expected()
	var hit := matches(w, j)
	var again := _again(w)
	if again:
		base -= 6.0
	var voices: Array = []
	var yes := 0
	for p in room():
		var v := _voice(p, j, base, risk, words, hit, yes, voices.size(), rng)
		voices.append(v)
		if v["yes"]:
			yes += 1
	var out := {"day": Game.day, "era": Game.era_id, "title": String(w["title"]), "kind": kind(w), "noun": noun(w), "risk": risk, "words": words, "hands": yes, "voices": voices, "judge": j.get("id", ""), "match": hit, "again": again, "name": Game.display_name}
	out["was"] = float(w["value"])
	_settle(w, out)
	Game.nail["last"] = out
	Game.nail["held"] = Game.day
	var shown: Array = Game.nail.get("shown", [])
	shown.append([Game.day, Game.era_id, String(w["title"]), yes, _first_tag(w)])
	Game.nail["shown"] = shown.slice(maxi(0, shown.size() - 40))
	return out


static func _voice(p: Dictionary, j: Dictionary, base: float, risk: String, words: String, hit: bool, yes: int, before: int, rng: RandomNumberGenerator) -> Dictionary:
	var m := base + rng.randf_range(-NOISE, NOISE)
	var who := String(p["who"])
	var set_of := who
	var key := ""
	match who:
		"painter":
			m += {"all": 12.0, "own": 2.0, "safe": -10.0}.get(risk, 0.0) + {"cheek": 3.0, "talk": -4.0}.get(words, 0.0)
			key = "yes_all" if risk == "all" else ""
			if m <= 0.0:
				key = "no_safe" if risk == "safe" else ""
		"butcher":
			m += {"all": -9.0, "own": 0.0, "safe": 8.0}.get(risk, 0.0) + {"cheek": -3.0, "talk": 2.0}.get(words, 0.0)
			key = "yes_safe" if risk == "safe" else ""
			if m <= 0.0:
				key = "no_all" if risk == "all" else ""
		"friend":
			if p["friend"] == "":
				set_of = "matches"
			else:
				m += 13.0
		"back":
			m += 7.0 if yes * 2 > before else -7.0
		"judge":
			m += (11.0 if hit else -4.0) + _taste(String(j.get("risk", "own")), risk)
			m += 8.0 if words == j.get("likes", "") else (-9.0 if words == j.get("hates", "") else 0.0)
	var up := m > 0.0
	var line := ""
	if who == "judge":
		line = String(j["match"] if hit else j["yes"]) if up else String(j["no"][rng.randi() % (j["no"] as Array).size()])
	else:
		var lines: Dictionary = cfg()["voices"][set_of]
		var l: Array = lines.get(key, lines["yes" if up else "no"]) if key != "" else lines["yes" if up else "no"]
		line = _not_said_lately(l, rng).replace("{friend}", String(p["name"]))
	var v := p.duplicate()
	v["yes"] = up
	v["line"] = line
	return v


## Day 248: something nobody has said on the last few Saturdays, if there is anything.
static func _not_said_lately(l: Array, rng: RandomNumberGenerator) -> String:
	var said: Array = Game.nail.get("said", [])
	var fresh: Array = l.filter(func(x): return not said.has(hash(x)))
	var line := String((l if fresh.is_empty() else fresh)[rng.randi() % (l if fresh.is_empty() else fresh).size()])
	said.append(hash(line))
	Game.nail["said"] = said.slice(maxi(0, said.size() - 36))
	return line


static func _taste(theirs: String, yours: String) -> float:
	if theirs == yours:
		return 6.0
	return -8.0 if theirs != "own" and yours != "own" else 0.0


static func _first_tag(w: Dictionary) -> String:
	var a := about(w) + themes(w)
	return String(a[0]) if not a.is_empty() else ""


## The same sort of thing on the nail three Saturdays running.
static func _again(w: Dictionary) -> bool:
	var shown: Array = Game.nail.get("shown", [])
	var t := _first_tag(w)
	return t != "" and shown.size() >= 2 and String(shown[-1][4]) == t and String(shown[-2][4]) == t


static func _settle(w: Dictionary, out: Dictionary) -> void:
	var n := int(out["hands"])
	var kind := HowHard.first("nail")   # day 250: the first Saturday can only help you
	if kind:
		HowHard.used("nail")
		out["first"] = true
	Game.reputation = clampf(Game.reputation + maxf(float(REP[n]), 0.0 if kind else -100.0), 0.0, 100.0)
	Game.change_need("inspiration", maxf(float(CHEER[n]), 0.0 if kind else -100.0))
	Game.change_need("social", 14.0)
	w["value"] = snappedf(float(w["value"]) * maxf(float(WORTH[n]), 1.0 if kind else 0.0), 0.5)
	w["nail"] = [n, Game.day, Game.era_id]
	w["noticed"] = float(w.get("noticed", 0.0)) + float(NOTICED[n]) + (LAUGHED_AT if n <= 1 and out["risk"] == "all" else 0.0)
	var hat := snappedf(n * HAT * Economy.price_mult(), 0.5)
	out["hat"] = hat
	out["value"] = float(w["value"])
	if hat > 0.0:
		Game.add_money(hat, "the hat, passed round")
	Game.bump("saturdays")
	Game.bump("hands", n)
	if n == 5:
		Game.bump("five_hands")
	Game.log_event("Hung “%s” on the nail: %s of five." % [w["title"], cfg()["hands_words"][n]])
	_at_the_table(n)


## A good Saturday brings somebody you barely know to your table. After a bad one, a friend moves closer.
static func _at_the_table(n: int) -> void:
	if n >= 4:
		var fresh: Array = Data.npcs_in_era(Game.era_id).filter(func(d): return Table._here(d["id"]) and not Table.wont(d["id"]) and not Table.not_yet(d["id"]) and not d.get("scene_only", false) and not Table.seated().has(d["id"]) and Game.relationship(d["id"]) < 25 and not d.has("requires_flag"))
		if not fresh.is_empty():
			var who: Dictionary = fresh[(Game.day * 5) % fresh.size()]
			Game.relationships[who["id"]] = clampi(Game.relationship(who["id"]) + 6, -100, 100)
			Table.word_gets_round(who["id"], 7, Table.named(_pick("new_friend"), "{who}", String(who["id"])))
	elif n <= 1 and not Table.company().is_empty():
		var f: String = Table.company()[Game.day % Table.company().size()]
		Table.word_gets_round(f, 4, Table.named(_pick("consoled"), "{who}", f))


static func _pick(key: String) -> String:
	var l: Array = cfg().get(key, [""])
	return String(l[(Game.next_of("nail:" + key) + absi(hash(Game.character_id + key))) % l.size()])   # day 249: in turn, each life from somewhere else


# --- a judge who buys ---------------------------------------------------------------------------------------------

## Some judges have a cheque book: what they'd give for it, or 0.
static func offer(out: Dictionary) -> float:
	var j := judge(week(int(out["day"])), String(out["era"]))
	if not j.get("buys", false) or int(out["hands"]) < 4 or not bool(out["voices"][4]["yes"]) or out["kind"] == "collection":
		return 0.0
	return snappedf(float(out["value"]) * 1.35, 0.5)


static func sell(out: Dictionary) -> String:
	var price := offer(out)
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if price > 0.0 and w["title"] == out["title"] and w.has("nail"):
			Game.works.remove_at(i)
			var j := judge(week(int(out["day"])), String(out["era"]))
			load("res://scripts/systems/legacy.gd").leave(w, "gallery" if w["type"] == "painting" else "print", {"loc": "cafe"})
			Game.add_money(price, "“%s”, bought off the nail" % w["title"])
			Game.bump("sell_any")
			Game.bump("sell:" + String(w["type"]))
			Game.bump("earned", int(price))
			out["sold"] = price
			return "%s buys “%s” off the nail for %s ₣, and leaves the nail." % [j.get("name", "Somebody"), w["title"], Economy.fmt(price)]
	return ""


# --- Sunday's paper --------------------------------------------------------------------------------------------------

## Everything on the page, ready to set: {name, motto, line, head, body, voices, hands, next, ad, title, kind}.
static func paper(out: Dictionary) -> Dictionary:
	var c := cfg()
	var n := int(out["hands"])
	var k := int(out["day"]) / 7
	var era := String(out["era"])
	var fill := func(t: String) -> String:
		return t.replace("{name}", String(out["name"])).replace("{title}", String(out["title"])).replace("{work}", String(out["noun"])).replace("{waiter}", waiter())
	var heads: Array = c["heads"][str(n)]
	var how := "collection" if out["kind"] == "collection" else String(out["risk"])
	var close: Array = c["close"]["%s_%s" % [how, "yes" if n >= 3 else "no"]]
	var body: Array = [fill.call(String(c["hung"].get(out["kind"], c["hung"]["painting"])))]
	if out.get("again", false):
		body[0] += " " + String(c["again"])
	var said: Array = [out["voices"][4]]   # the judge always gets a line; then somebody who disagreed
	for v in out["voices"]:
		if v["yes"] != said[0]["yes"]:
			said.append(v)
			break
	if said.size() < 2:
		said.append(out["voices"][n % 4])
	for v in said:
		body.append(String(v["line"]))
	body.append(fill.call(String(close[k % close.size()])))
	if out.has("sold"):
		body.append("It has been bought, and has left with its new owner. The nail is available.")
	var j := judge(k + 1, era)
	return {
		"name": c["paper"]["name"], "motto": c["paper"]["motto"],
		"line": "Sunday, %s · No. %d · %s" % [_date(int(out["day"]) + 1, era), Game.count("saturdays"), c["paper"]["price"].get(era, "")],
		"head": fill.call(String(heads[k % heads.size()])), "body": body, "hands": n,
		"hands_word": String(c["hands_words"][n]), "next": String(j.get("announce", "")), "ad": _ad(k, era),
		"worth": "Worth %s ₣ on Friday, %s ₣ today." % [Economy.fmt(float(out["was"])), Economy.fmt(float(out["value"]))] if absf(float(out["was"]) - float(out["value"])) >= 0.5 else "",
		"elsewhere": Press.today() if era == Game.era_id else "",   # what was really going on that year
		"title": out["title"], "kind": out["kind"]}


static func _date(_day: int, era: String) -> String:
	return "%s %s" % [String(Weather.season()).to_lower(), era]


static func _ad(k: int, era: String) -> String:
	var all: Array = cfg()["ads"].filter(func(a): return int(era) >= int(a[0]) and int(era) <= int(a[1]))
	return String(all[(k * 5 + int(era)) % all.size()][2])


## The work on the page, wherever it is now.
static func find(out: Dictionary) -> Dictionary:
	for list in [Game.works, Game.legacy, Game.collection]:
		for w in list:
			if w.has("nail") and w["title"] == out["title"] and int(w["nail"][1]) == int(out["day"]):
				return w
	return {}


# --- mornings ------------------------------------------------------------------------------------------------------------

static func morning() -> void:
	var c := cfg()
	if c.is_empty():
		return
	var j := judge()
	var d := Game.day % 7
	if not Game.has_flag("nail_up"):
		if Game.day >= FIRST_NOTICE and d >= 1 and d <= 5:
			Game.set_flag("nail_up")
			var first: Array = c["first"]
			Events.story_card.emit(String(first[0]), String(first[1]).replace("{waiter}", waiter()).replace("{announce}", String(j.get("announce", ""))))
		return
	if d == 6:
		Events.toast.emit(String(c["reminder"]).replace("{judge}", String(j.get("name", ""))).replace("{want}", String(want(j).get("word", ""))))
	elif d == 0:
		var last: Dictionary = Game.nail.get("last", {})
		if int(last.get("day", -9)) == Game.day - 1:
			Events.paper_out.emit()
		else:
			var l: Array = c["nobody"]
			var next := judge(week())
			Events.toast.emit("Le Clou: " + String(l[Game.day / 7 % l.size()]).replace("{waiter}", waiter()))
			Game.log_event("Next Saturday at the nail: %s, who'd like %s." % [next.get("name", ""), want(next).get("word", "")])


## For the journal's list of what's coming: [day, text], or [].
static func upcoming() -> Array:
	if not Game.has_flag("nail_up"):
		return []
	var sat := Game.day + posmod(6 - Game.day % 7, 7)
	if int(Game.nail.get("held", -1)) == Game.day:
		sat += 7
	var j := judge(sat / 7)
	return [sat, "at the nail: %s, who'd like %s" % [j.get("name", ""), want(j).get("word", "")]]


# --- actions (see action_providers.gd) ---------------------------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	if not is_saturday() or (loc_id != "cafe" and loc_id != Table.PLACE) or not Game.has_flag("nail_up"):
		return []
	var j := judge()
	return [{"id": "saturday_nail", "label": "Hang something on the nail (tonight: %s)" % j.get("name", ""), "location": loc_id, "minutes": 60, "special": "saturday_nail", "picks": "nail",
		"hint": "%s would like %s." % [j.get("name", ""), want(j).get("word", "")]}]


static func blocker(_a: Dictionary) -> String:
	if int(Game.nail.get("held", -1)) == Game.day:
		return "The nail has had its Saturday"
	if Game.minute < FROM:
		return "From four o'clock"
	if can_hang().is_empty():
		return "You've nothing to hang"
	return ""


## With no screen to choose on (tests, the balance bots) the best one goes up in silence.
static func perform(a: Dictionary) -> String:
	var all := can_hang()
	if all.is_empty():
		return ""
	var w: Dictionary = a.get("work", all[0])
	var out := hold(w, String(a.get("words", "silence")))
	return "" if a.get("shown", false) else "“%s” gets %s of five." % [out["title"], cfg()["hands_words"][int(out["hands"])]]
