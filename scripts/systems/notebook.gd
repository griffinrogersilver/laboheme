extends RefCounted
## Day 240: the notebook writers and singers work from (data/notebook.json). Lines come from the
## street: what people say to you, what you overhear, and always the weather, the hour, the place and
## the state you're in. A poem, a song or a chapter is built from three of them. A line is spent when
## it's used.
## An entry: {t: the line, who: who said it, at, day, theme, kind: heard|said|seen}

const Weather = preload("res://scripts/systems/weather.gd")
const PATH := "res://data/notebook.json"
const PAGES := 18           # what the notebook holds; the oldest line falls out
const LONGEST := 96         # characters: anything longer is cut at a sentence, or not written down
const SHORTEST := 9
const HEARD := 2.5          # what a line from life adds to the work…
const SEEN := 1.0           # …against one of your own remarks on the weather
const ONE_THEME := 3.5      # all three pull the same way
const FRESH := 1.0          # heard today

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func keeps_one() -> bool:
	return ["poet", "writer", "bard"].has(Game.career_id)


## Writes down something somebody said. `line` may start with "Name: ".
static func hear(line: String, who: String, kind: String = "heard") -> void:
	if not keeps_one():
		return
	var t := line.strip_edges()
	if t.contains(": ") and t.find(": ") < 24:
		who = t.get_slice(": ", 0).strip_edges()
		t = t.substr(t.find(": ") + 2).strip_edges()
	t = shorten(t.replace("“", "").replace("”", ""))
	if t == "":
		return
	for e in Game.notebook:
		if e["t"] == t:
			return
	if Game.has_flag("spent:" + str(hash(t))):
		return   # you've already used that one
	if who == "A" or who == "B":
		who = "someone at the next table"
	Game.notebook.append({"t": t, "who": who, "at": "", "day": Game.day, "theme": theme(t), "kind": kind})
	while Game.notebook.size() > PAGES:
		Game.notebook.pop_front()


## The line itself if it's short enough, or its first sentence, or "".
static func shorten(t: String) -> String:
	if t.length() <= LONGEST:
		return t if t.length() >= SHORTEST else ""
	var cut := -1
	for mark in [". ", "? ", "! "]:
		var i := t.find(mark)
		if i >= SHORTEST and i < LONGEST and (cut < 0 or i < cut):
			cut = i
	return t.substr(0, cut + 1) if cut > 0 else ""


## What a line is about, from the words in it ("city" when nothing else fits).
static func theme(t: String) -> String:
	var low := " " + t.to_lower() + " "
	for mark in [".", ",", "?", "!", ";", ":", "'", "’", "—"]:
		low = low.replace(mark, " ")
	var best := ""
	var most := 0
	var themes: Dictionary = cfg().get("themes", {})
	for k in themes:
		var n := 0
		for word in themes[k]:
			if low.contains(" " + String(word) + " ") or low.contains(" " + String(word) + "s "):
				n += 1
		if n > most:
			most = n
			best = k
	return best if best != "" else "city"


static func _own(entry: Array) -> Dictionary:
	return {"t": entry[0], "who": "", "at": "", "day": Game.day, "theme": entry[2], "kind": "seen"}


## What you can write down about right now without leaving your chair.
static func here(loc_id: String, state_id: String) -> Array:
	var out: Array = []
	var pick := func(list: Array, salt: int) -> void:
		if not list.is_empty():
			var e: Array = list[(Game.day * 3 + salt) % list.size()]
			if not Game.has_flag("spent:%s:%d" % [str(hash(String(e[0]))), Game.day]):
				out.append(_own(e))
	pick.call(cfg().get("weather", {}).get(Game.weather, []), 0)
	for span in cfg().get("hour", []):
		if Game.minute >= int(span[0]) and Game.minute < int(span[1]):
			pick.call(span[2], 1)
	var places: Dictionary = cfg().get("place", {})
	pick.call(places.get(loc_id, places.get("", [])), 2)
	pick.call(cfg().get("state", {}).get(state_id, []), 0)
	pick.call(cfg().get("season", {}).get(Weather.season(), []), 0)
	return out


## Everything on offer for a new piece: the freshest from life first, then your own remarks.
static func pages(loc_id: String, state_id: String) -> Array:
	var life: Array = Game.notebook.duplicate()
	life.reverse()
	life.append_array(here(loc_id, state_id))
	return life


## What three chosen lines add: {bonus, why}. Each line is [text, who, theme, kind, day].
static func worth(lines: Array) -> Dictionary:
	var bonus := 0.0
	var why: Array = []
	var themes := {}
	var heard := 0
	for l in lines:
		if String(l[3]) == "seen":
			bonus += SEEN
		else:
			bonus += HEARD
			heard += 1
			if int(l[4]) == Game.day:
				bonus += FRESH
		themes[String(l[2])] = int(themes.get(String(l[2]), 0)) + 1
	if heard > 0:
		why.append("%s from life." % ["One line", "Two lines", "Every line"][mini(heard, 3) - 1])
	if lines.size() >= 3 and themes.size() == 1:
		bonus += ONE_THEME
		why.append("It holds together: %s." % theme_name(String(themes.keys()[0])))
	return {"bonus": bonus, "why": why}


static func theme_name(k: String) -> String:
	return String(cfg().get("theme_names", {}).get(k, k))


## A line as a plan carries it.
static func as_line(e: Dictionary) -> Array:
	return [String(e["t"]), String(e.get("who", "")), String(e.get("theme", "city")), String(e.get("kind", "heard")), int(e.get("day", Game.day))]


## Used lines are gone: heard ones for good, your own remarks until tomorrow.
static func spend(lines: Array) -> void:
	for l in lines:
		if String(l[3]) == "seen":
			Game.set_flag("spent:%s:%d" % [str(hash(String(l[0]))), Game.day])
		else:
			Game.set_flag("spent:" + str(hash(String(l[0]))))
			Game.notebook = Game.notebook.filter(func(e): return e["t"] != l[0])


## The best three without asking anyone: what the default plan would pick.
static func pick_three(loc_id: String, state_id: String) -> Array:
	return pages(loc_id, state_id).slice(0, 3).map(func(e): return as_line(e))


## The title that comes with one of your own lines, or a short first clause of a heard one.
static func title_for(line: String) -> String:
	for group in ["weather", "place", "season", "state"]:
		for k in cfg().get(group, {}):
			for e in cfg()[group][k]:
				if String(e[0]) == line:
					return String(e[1])
	for span in cfg().get("hour", []):
		for e in span[2]:
			if String(e[0]) == line:
				return String(e[1])
	var first := line
	for mark in [".", ",", "?", "!", ";", " —"]:
		first = first.get_slice(mark, 0)
	var n := first.split(" ", false).size()
	if n < 2 or n > 5 or first.length() > 34:
		return ""
	return first.substr(0, 1).to_upper() + first.substr(1)


## Day 249: words for a piece that has none, because it was made before there was a notebook. They're kept on
## the piece, so they never change, and no two pieces share a line while there are lines left.
## (Making.made_up does the same for pictures.)
static func give_words(w: Dictionary) -> void:
	var all: Array = []
	for group in ["place", "weather", "season", "state"]:
		for k in cfg().get(group, {}):
			all.append_array(cfg()[group][k])
	for span in cfg().get("hour", []):
		all.append_array(span[2])
	var used := {}
	for x in Game.works + Game.legacy:
		for l in x.get("how", {}).get("lines", []) + x.get("made_up", []):
			used[String(l[0])] = true
	var fresh: Array = all.filter(func(e): return not used.has(String(e[0])))
	var from: Array = fresh if fresh.size() >= 3 else all
	var salt := absi(hash("%s|%s" % [w.get("title", ""), str(int(w.get("day", 0)))]))
	var lines: Array = []
	for i in mini(3, from.size()):
		var e: Array = from.pop_at((salt / (i + 1)) % from.size())
		lines.append([String(e[0]), "", String(e[2]), "seen", int(w.get("day", 0))])
	w["made_up"] = lines
	w["text"] = set_out(lines, ["own", "safe", "all"][salt % 3])


## The three lines set out as the thing they've become. `form` is safe, own or all.
static func set_out(lines: Array, form: String) -> Array:
	var t: Array = lines.map(func(l): return String(l[0]))
	match form:
		"safe":   # squared off, with the first line come round again at the end
			var out: Array = []
			for i in t.size():
				var s := String(t[i]).trim_suffix(".")
				out.append(s.substr(0, 1).to_upper() + s.substr(1) + ("," if i < t.size() - 1 and not (s.ends_with("?") or s.ends_with("!")) else (";" if not (s.ends_with("?") or s.ends_with("!")) else "")))
			if not t.is_empty():
				out.append(String(t[0]).substr(0, 1).to_upper() + String(t[0]).substr(1))
			return out
		"all":    # no capitals, no stops, broken where the breath breaks
			var out: Array = []
			for s in t:
				var w := String(s).to_lower().replace(".", "").replace(",", "").replace("?", "").replace("!", "").split(" ", false)
				var half := maxi(1, w.size() * 2 / 3)
				out.append(" ".join(w.slice(0, half)))
				if w.size() > half:
					out.append("      " + " ".join(w.slice(half)))
			return out
	return t
