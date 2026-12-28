extends RefCounted
## Day 240: making the art yourself (data/making.json). Any action that produces a work takes a
## "plan": what you looked at, in which manner, how much you risked, which lines you used. The plan
## changes the work's quality and value, and the work remembers it ("how"), so the journal, the
## Saturday paper and the exhibition of 1971 can say how it was made.
## No screen is needed: with no plan given, plan_default() stands in, which is how the story tests
## and the balance simulation play. ui/making_screen.gd is where a player makes the choices.
##
## A plan: {risk: safe|own|all, manner (painters), tags: [...], subject: view|sketch|sitter|things,
##          who (a sitter's name), lines: [[text, who], ...] (writers and singers), title, tune}

const Nature = preload("res://scripts/systems/nature.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Daylight = preload("res://scripts/world/daylight.gd")
const Painter = preload("res://scripts/art/canvas_painter.gd")
const Composer = preload("res://scripts/art/view_composer.gd")
const Sitters = preload("res://scripts/art/sitters.gd")
const SceneMap = preload("res://scripts/world/scene_map.gd")
const PATH := "res://data/making.json"

const SKETCHES := 6          # pages in the sketchbook
const PICTURE_QUALITY := 0.86
const SUIT_ONE := 4.0        # the manner suits one thing in the view
const SUIT_MORE := 7.0       # or several
const LOVED := 3.0           # a light or a subject this painter is best at
const STALE := -5.0          # the same place in the same light, again
const SERIES := 4.0          # unless that's your method, and the light has changed
const POORLY := 0.4          # below this vigour, bare canvas shows
const BREAKTHROUGH := 13.0   # points above expectation, when everything was risked

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


# --- which actions make something ---------------------------------------------------------------------

## "painting", "poem", "song", "story", "manuscript", "chapter", or "" when nothing is made.
static func makes(a: Dictionary) -> String:
	if a.has("produce"):
		return String(a["produce"].get("type", ""))
	match String(a.get("special", "")):
		"write_chapter":
			return "chapter"
		"finish_novel":
			return "manuscript"
	return ""


static func is_painting(a: Dictionary) -> bool:
	return makes(a) == "painting"


# --- manners ----------------------------------------------------------------------------------------------

static func _painter() -> Dictionary:
	var p: Dictionary = cfg().get("painters", {})
	return p.get(Game.character_id, p.get("", {}))


## The manner that's yours: a known painter's own; for anyone else, the one they've used most.
## Day 250: what being hungry, tired or low cost the thing you've just made: {why, quality} with what it would
## have come to, fed and rested; {} when it cost nothing worth saying. Ask before the action, with its quality
## after it.
static func what_it_cost(needs: Dictionary, was: float, quality: int) -> Dictionary:
	var low := ""
	for k in ["hunger", "energy", "inspiration", "health", "social"]:
		if float(needs.get(k, 100.0)) < 40.0 and (low == "" or float(needs[k]) < float(needs[low])):
			low = k
	if low == "" or was <= 0.0:
		return {}
	var would := clampi(int(round(quality * (0.6 + 78.0 / 250.0) / was)), 0, 100)
	if would - quality < 4:
		return {}
	return {"why": {"hunger": "You were hungry", "energy": "You were tired", "inspiration": "You'd run dry", "health": "You were ill", "social": "You were lonely"}[low],
		"cure": {"hunger": "On a full stomach", "energy": "After a night's sleep", "inspiration": "With something to say", "health": "In good health", "social": "In better company"}[low], "quality": would}


static func own_manner() -> String:
	var mine := String(_painter().get("own", "smooth"))
	if cfg().get("painters", {}).has(Game.character_id):
		return mine
	var best := 2   # one or two tries don't make a manner
	for m in Painter.MANNERS:
		if Game.count("manner:" + m) > best:
			best = Game.count("manner:" + m)
			mine = m
	return mine


## The manners you can paint in: your own first, then what you were taught, then what you've learned.
static func known_manners() -> Array:
	var out: Array = [own_manner()]
	for m in _painter().get("knows", ["smooth"]):
		if not out.has(m):
			out.append(m)
	for m in Painter.MANNERS:
		if Game.has_flag("knows:" + m) and not out.has(m):
			out.append(m)
	return out


static func manner_name(m: String) -> String:
	return String(cfg().get("manners", {}).get(m, {}).get("name", m))


## Learns a manner. Returns true if it was new.
static func learn(m: String, from: String) -> bool:
	if not cfg().get("manners", {}).has(m) or known_manners().has(m):
		return false
	Game.set_flag("knows:" + m)
	Game.bump("manners_learned")
	Events.toast.emit("From %s you learn a manner of painting: %s." % [from, manner_name(m).to_lower()])
	Game.log_event("Learned a manner from %s: %s." % [from, manner_name(m).to_lower()])
	return true


## A painter friend's lesson teaches their manner too (called from relationships.gd).
static func on_lesson(npc_id: String) -> void:
	var m := String(cfg().get("teachers", {}).get(npc_id, ""))
	if m != "" and Game.career_id == "painter":
		learn(m, String(Data.npcs.get(npc_id, {}).get("name", npc_id)))


## Looking at the same pictures again and again teaches you how they're done.
static func on_location(loc_id: String) -> void:
	if Game.career_id != "painter":
		return
	for l in cfg().get("look_and_learn", []):
		if l["era"] == Game.era_id and l["at"] == loc_id and not known_manners().has(l["manner"]):
			var key := "looked:%s:%s" % [l["era"], loc_id]
			Game.bump(key)
			if Game.count(key) == int(cfg().get("looks_needed", 3)):
				Events.story_card.emit("Three steps back", String(l["text"]))
				learn(String(l["manner"]), "the pictures on the wall")
			return


# --- the state you're in ---------------------------------------------------------------------------------------

## 0..1: how much the body gives the hand. Fed, rested and cheerful is 1.
static func vigour() -> float:
	var body := minf(float(Game.needs.get("hunger", 60.0)), float(Game.needs.get("energy", 60.0)))
	return clampf((body * 0.6 + Game.mood() * 0.4 - 8.0) / 52.0, 0.0, 1.0)


static func state() -> Dictionary:
	for s in cfg().get("states", []):
		var w: Dictionary = s.get("when", {})
		if w.has("hunger_below") and float(Game.needs["hunger"]) >= float(w["hunger_below"]):
			continue
		if w.has("energy_below") and float(Game.needs["energy"]) >= float(w["energy_below"]):
			continue
		if w.has("mood_below") and Game.mood() >= float(w["mood_below"]):
			continue
		if w.has("mood_from") and Game.mood() < float(w["mood_from"]):
			continue
		return s
	return {"id": "plain", "say": "", "label": ""}


# --- what the hour and the weather put in a picture ------------------------------------------------------------------

static func light_tag(minute: int) -> String:
	var m := Daylight.equivalent(minute)
	if m >= 1265 or m < 330:
		return "night"
	if m < 540:
		return "dawn"
	if m >= 690 and m < 840:
		return "noon"
	if m >= 1080 and m < 1185:
		return "gold"
	if m >= 1185:
		return "dusk"
	return ""


## Tags for this hour and weather, to add to what the view itself shows.
static func air_tags(minute: int) -> Array:
	var out: Array = []
	var l := light_tag(minute)
	if l != "":
		out.append(l)
	if Game.weather != "clear" and Game.weather != "cloudy":
		out.append("rain" if Game.weather == "storm" else Game.weather)
	return out


## The next good light today after `minute`: [minute, tag], or [] when it's too late to wait.
static func next_light(minute: int) -> Array:
	var now := light_tag(minute)
	for m in range(minute + 15, mini(minute + 6 * 60, 23 * 60), 15):
		var t := light_tag(m)
		if t != "" and t != now and t != "noon":
			return [m, t]
	return []


static func words(tags: Array) -> String:
	var w: Dictionary = cfg().get("tag_words", {})
	var out: Array = []
	for t in tags:
		if w.has(t):
			out.append(String(w[t]))
	if out.size() < 2:
		return "" if out.is_empty() else String(out[0])
	return ", ".join(PackedStringArray(out.slice(0, out.size() - 1))) + " and " + String(out[-1])


## The things in this view that a manner is good for.
static func suits(manner: String, tags: Array) -> Array:
	var good: Array = cfg().get("manners", {}).get(manner, {}).get("suits", [])
	return tags.filter(func(t): return good.has(t))


static func loved(tags: Array) -> Array:
	var good: Array = _painter().get("loves", [])
	return tags.filter(func(t): return good.has(t))


# --- plans -----------------------------------------------------------------------------------------------------------

static func plan_default(a: Dictionary) -> Dictionary:
	var kind := makes(a)
	if kind == "":
		return {}
	var plan := {"risk": "own", "at": String(a.get("location", "")), "auto": true}
	if kind == "painting":
		plan["manner"] = own_manner()
		plan["tags"] = air_tags(Game.minute)
		plan["subject"] = "view"
	return plan


static func risk(plan: Dictionary) -> Dictionary:
	return cfg().get("risks", {}).get(String(plan.get("risk", "own")), {"spread": 8, "bonus": 0, "sale": 1.0})


## What the plan does to the work, before luck: {bonus, spread, sale, why: [lines]}.
static func effects(plan: Dictionary) -> Dictionary:
	var r := risk(plan)
	var bonus := float(r.get("bonus", 0.0))
	var why: Array = []
	if plan.is_empty() or plan.get("auto", false):
		return {"bonus": bonus, "spread": float(r.get("spread", 8.0)), "sale": float(r.get("sale", 1.0)), "why": why}
	if plan.has("manner"):
		var tags: Array = plan.get("tags", [])
		var fit := suits(String(plan["manner"]), tags)
		if fit.size() >= 2:
			bonus += SUIT_MORE
		elif fit.size() == 1:
			bonus += SUIT_ONE
		if not fit.is_empty():
			why.append("The manner suited it: %s." % words(fit))
		var love := loved(tags)
		if not love.is_empty():
			bonus += LOVED
			why.append("Nobody sees %s the way you do." % words(love.slice(0, 1)))
		var again := _again(plan)
		if again == "stale":
			bonus += STALE
			why.append("You've painted this, in this light, before.")
		elif again == "series":
			bonus += SERIES
			why.append("The same place, another light: one more in the series.")
	elif plan.has("lines") and not plan.get("counted", false):
		var n := Notebook.worth(plan["lines"])
		bonus += float(n["bonus"])
		why.append_array(n["why"])
	return {"bonus": bonus, "spread": float(r.get("spread", 8.0)), "sale": float(r.get("sale", 1.0)), "why": why}


## "stale" when one of your last three pictures shows the same place in the same light; "series" when
## the light differs and that's how you work (Monet).
static func _again(plan: Dictionary) -> String:
	if String(plan.get("subject", "view")) != "view":
		return ""
	var mine: Array = Game.works.filter(func(w): return w.get("type", "") == "painting" and w.has("how"))
	var light := light_tag(int(plan.get("minute", Game.minute)))
	var other := false
	for w in mine.slice(maxi(0, mine.size() - 3)):
		var h: Dictionary = w["how"]
		if String(h.get("at", "")) == String(plan.get("at", "")) and int(h.get("look", 0)) == int(plan.get("look", 0)) and String(h.get("subject", "view")) == "view":
			if light_tag(int(h.get("minute", 0))) == light:
				return "stale"
			other = true
	return "series" if other and _painter().get("series", false) else ""


## Called by Economy.create_work: writes how the work was made into the work itself.
static func remember(w: Dictionary, plan: Dictionary, luck: float) -> void:
	var how := {"risk": String(plan.get("risk", "own")), "at": String(plan.get("at", "")), "minute": int(plan.get("minute", Game.minute)),
		"weather": Game.weather, "season": Weather.season(), "state": String(state()["id"]), "scene": Game.scene_id}
	for k in ["manner", "subject", "who", "look", "tags", "lines", "night"]:
		if plan.has(k):
			how[k] = plan[k]
	if plan.has("lines"):
		Notebook.spend(plan["lines"])
		w["text"] = Notebook.set_out(plan["lines"], String(plan.get("risk", "own")))
	if plan.has("pic"):
		w["pic"] = plan["pic"]
	last_made = w
	if String(plan.get("risk", "own")) == "all" and luck >= BREAKTHROUGH:
		how["broke_through"] = true
		Game.bump("broke_through")
	w["how"] = how
	w["luck"] = snappedf(maxf(0.0, randf() - Nature.plus("lasts")), 0.001)   # day 241: whether it lasts, decided now and never rolled again
	if plan.has("manner"):
		Game.bump("manner:" + String(plan["manner"]))
	Game.bump("risk:" + String(how["risk"]))


## The last work made, for the screen that asked for it.
static var last_made: Dictionary = {}


## A chapter isn't a work yet: its opening line waits for the novel.
static func remember_chapter(plan: Dictionary) -> void:
	var lines: Array = plan.get("lines", [])
	Notebook.spend(lines)
	Game.chapter_lines.append([String(plan.get("title", "")), lines[0] if not lines.is_empty() else []])
	Game.bump("risk:" + String(plan.get("risk", "own")))


static func novel_lines() -> Array:
	var lines: Array = []
	for c in Game.chapter_lines:
		if c is Array and c.size() == 2 and not (c[1] as Array).is_empty():
			lines.append(c[1])
	return lines


## The novel is made of its chapters' opening lines, and they've already been spent.
static func novel_plan(plan: Dictionary) -> Dictionary:
	var p := plan.duplicate()
	var lines := novel_lines()
	Game.chapter_lines.clear()
	if not lines.is_empty():
		p["lines"] = lines
		p["counted"] = true   # each chapter already had the good of its own
		p.erase("auto")
	return p


# --- titles ---------------------------------------------------------------------------------------------------------------

static func place_name(loc_id: String, era_id: String = "") -> String:
	if not Data.locations.has(loc_id):
		return "Paris"
	var n := Data.location_name(loc_id, era_id if era_id != "" else Game.era_id)
	if n.contains(","):
		n = n.get_slice(",", 1 if loc_id == "quay" else 0).strip_edges()
	return n.get_slice(" (", 0)


static func hour_word(minute: int) -> String:
	for h in cfg().get("hours", []):
		if minute < int(h[0]):
			return String(h[1])
	return "Late"


static func _fill(t: String, plan: Dictionary) -> String:
	var who := String(plan.get("who", ""))
	for l in plan.get("lines", []):
		if who == "" and l is Array and l.size() > 1:
			who = String(l[1])
	var place := place_name(String(plan.get("at", "")))
	if not t.begins_with("{place}") and place.begins_with("The "):   # "Seen from the Maquis"
		place = "the " + place.substr(4)
	return t.replace("{place}", place).replace("{hour}", hour_word(int(plan.get("minute", Game.minute)))) \
		.replace("{weather}", String(cfg().get("weather_words", {}).get(Game.weather, "Clear Weather"))).replace("{who}", who if who != "" else "Somebody")


## Three titles to choose from, all different, none used before in this life if that can be helped.
static func titles(plan: Dictionary, kind: String) -> Array:
	var t: Dictionary = cfg().get("titles", {})
	var pool: Array = []
	if kind == "painting":
		var tags: Array = plan.get("tags", []).duplicate()
		match String(plan.get("subject", "view")):
			"sitter": tags = ["sitter"]
			"self": tags = ["self"]
			"things": tags = ["things"]
		tags.shuffle()
		for tag in tags:
			var list: Array = t.get(tag, []).duplicate()
			list.shuffle()
			pool.append_array(list.slice(0, 2))
		if String(plan.get("subject", "view")) == "view":
			var here: Array = t.get("place", []).duplicate()
			here.shuffle()
			pool.insert(mini(1, pool.size()), here[0])
	else:
		for l in plan.get("lines", []):
			var own := Notebook.title_for(String(l[0]))
			if own != "":
				pool.append(own)
		var ways: Array = t.get("write", []).duplicate()
		ways.shuffle()
		pool.insert(mini(1, pool.size()), ways[0])
	var used := {}
	for w in Game.works:
		used[String(w.get("title", ""))] = true
	var out: Array = []
	for p in pool:
		var s := _fill(String(p), plan)
		if out.size() < 3 and not out.has(s) and not used.has(s):
			out.append(s)
	var career: Array = []
	for cid in Data.careers:
		career = Data.careers[cid].get("titles", {}).get("manuscript" if kind == "chapter" else kind, career)
	var rest := career.duplicate()
	rest.shuffle()
	for s in rest:
		if out.size() < 3 and not out.has(s) and not used.has(s):
			out.append(s)
	while out.size() < 3:
		out.append("Untitled, day %d%s" % [Game.day, "" if out.is_empty() else ", again"])
	return out


# --- captions ----------------------------------------------------------------------------------------------------------------

static func clock(minute: int) -> String:
	var h := minute / 60
	var part := "in the morning" if h < 12 else ("in the afternoon" if h < 18 else ("in the evening" if h < 22 else "at night"))
	if h < 5:
		part = "at night"
	var names := ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"]
	if h == 12:
		return "at noon"
	if h == 0:
		return "at midnight"
	return "at %s %s" % [names[h % 12], part]


## "Quai Voltaire, at six in the evening, in rain. Broken colour. Made hungry."
static func caption(w: Dictionary) -> String:
	var h: Dictionary = w.get("how", {})
	if h.is_empty():
		return ""
	var parts: Array = []
	var era := String(w.get("era", ""))
	var where := place_name(String(h.get("at", "")), era)
	match String(h.get("subject", "")):
		"sitter": where = "%s sat for it" % h.get("who", "A friend")
		"self": where = "Painted from the mirror"
		"things": where = "Set up on a table"
		"sketch": where = "Worked up from a sketch (%s)" % where
	var first := "%s, %s" % [where, clock(int(h.get("minute", 720)))]
	var weather := String(h.get("weather", "clear"))
	if ["view", "sketch"].has(String(h.get("subject", ""))) and weather != "clear":
		first += ", in %s" % {"cloudy": "grey weather", "storm": "a storm", "heat": "the heat"}.get(weather, weather)
	parts.append(first + ".")
	if h.has("manner"):
		parts.append(manner_name(String(h["manner"])) + ".")
	if h.get("night", false):
		parts.append("Made in one night.")
	var st: String = {"starved": "Made hungry.", "worn": "Made worn out.", "low": "Made on a bad day.", "good": "Made in good heart."}.get(String(h.get("state", "")), "")
	if st != "":
		parts.append(st)
	parts.append({"safe": "Made to please.", "all": "Everything risked."}.get(String(h.get("risk", "own")), ""))
	if h.get("broke_through", false):
		parts.append("It came off.")
	if w.has("nail"):   # day 244
		parts.append(["Nobody", "One hand", "Two hands", "Three hands", "Four hands", "All five hands"][int(w["nail"][0])] + " for it on the café's nail.")
	return " ".join(PackedStringArray(parts.filter(func(p): return p != "")))


# --- pictures, small enough for a save file --------------------------------------------------------------------------------------

static func pack(img: Image) -> String:
	return Marshalls.raw_to_base64(img.save_webp_to_buffer(true, PICTURE_QUALITY))


static func unpack(s: String) -> Image:
	if s == "":
		return null
	var img := Image.new()
	if img.load_webp_from_buffer(Marshalls.base64_to_raw(s)) != OK:
		return null
	return img


## A picture for a work that has none: one made without the screen, or a canvas bought from somebody
## else. Always the same for the same work.
static func made_up(w: Dictionary) -> String:
	var how: Dictionary = w.get("how", {})
	var salt := absi(hash("%s|%s|%s" % [w.get("title", ""), w.get("artist", ""), w.get("day", w.get("bought", 0))]))
	var view: Image = null
	var horizon := 0
	var focus := Rect2i()
	var usual: String = ["smooth", "broken", "planes", "flat", "naive", "dots"][salt % 6] if w.has("artist") else own_manner()   # day 249: your own are in your own manner
	var manner := String(how.get("manner", usual))
	if String(w.get("title", "")).to_lower().contains("portrait") or String(how.get("subject", "")) == "sitter":
		var coats := ["#3a4a6a", "#2f5a40", "#5a2a5a", "#6a4a30", "#2a2a3a"]
		view = Sitters.portrait({"coat": coats[salt % 5], "hair": ["#3a2418", "#8a5a30", "#1a1414", "#a0522d"][salt / 5 % 4], "dress": salt / 20 % 2 == 0, "beard": salt / 20 % 4 == 1}, Color("#5c7882"), salt, salt % 3 - 1)
		focus = Sitters.FACE
	elif String(how.get("subject", "")) == "things" or salt % 4 == 0 and how.is_empty():
		view = Sitters.still_life(salt, String(how.get("season", "Summer")))
	else:
		var sc = SceneMap.load_scene("seine")
		var spots: Dictionary = sc.spots()
		var ids: Array = spots.keys()
		var at: Vector2i = spots.get(String(how.get("at", "")), spots[ids[salt % ids.size()]])
		var cams: Array = Composer.cameras(sc, at + Vector2i(0, 1))
		var v: Dictionary = Composer.compose(sc, Weather.seasonal_palette(Data.era(Game.era_id).get("palette", {})), cams[salt % cams.size()], {"minute": int(how.get("minute", 480 + salt % 600)), "weather": String(how.get("weather", "clear"))})
		view = v["image"]
		horizon = int(v["horizon"])
	var p := Painter.new()
	p.begin(view, manner, {"seed": salt, "vigour": {"starved": 0.1, "worn": 0.15, "low": 0.45}.get(String(how.get("state", "")), 0.9), "horizon": horizon, "focus": focus})
	p.work()
	return pack(p.canvas)


# --- the sketchbook --------------------------------------------------------------------------------------------------------------

## Keeps what you saw: the view, the hour and the weather, to work up in the studio later.
static func keep_sketch(view: Image, plan: Dictionary) -> void:
	Game.sketches.append({"pic": pack(view), "at": String(plan.get("at", "")), "minute": int(plan.get("minute", Game.minute)), "weather": Game.weather,
		"season": Weather.season(), "era": Game.era_id, "scene": Game.scene_id, "day": Game.day, "tags": plan.get("tags", []), "look": int(plan.get("look", -1))})
	while Game.sketches.size() > SKETCHES:
		Game.sketches.pop_front()


static func sketch_label(s: Dictionary) -> String:
	return "%s, %s" % [place_name(String(s.get("at", "")), String(s.get("era", ""))), hour_word(int(s.get("minute", 720))).to_lower()]
