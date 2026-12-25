extends RefCounted
## Day 211: the morning papers (data/headlines.json), as a toast and in the log. Hooked into main.gd on
## day_started; remove the line and nothing else changes.
## Day 248: what really happened that year comes in order, one headline every few days, each once. (It
## used to go round and round: President Grévy resigned every eight days.) On some of the mornings in
## between there's an item from the bottom of page four, and those are invented.

const PATH := "res://data/headlines.json"

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


const EVERY := 4            # days between two real headlines
const PAGE_FOUR := "Page four: "


## How many of this era's headlines this life has read, and the day of the last one.
static func _read() -> int:
	return Game.count("papers:" + Game.era_id)


static func _last() -> int:
	return int(Game.counters.get("papers_on:" + Game.era_id, -99))


## The latest real headline of this era: what the newsboy cries, and what Sunday's paper has "elsewhere".
static func today() -> String:
	var list: Array = cfg().get("eras", {}).get(Game.era_id, [])
	if list.is_empty():
		return ""
	return String(list[clampi(_read() - 1, 0, list.size() - 1)])


## The next real headline, if it's time for one.
static func _next() -> String:
	var list: Array = cfg().get("eras", {}).get(Game.era_id, [])
	if _read() >= list.size() or Game.day - _last() < EVERY:
		return ""
	Game.bump("papers:" + Game.era_id)
	Game.counters["papers_on:" + Game.era_id] = Game.day
	return today()


## Something from the bottom of page four, the one read longest ago (or never), every other morning.
static func page_four() -> String:
	if Game.day % 2 == 1:
		return ""
	var year := int(Game.era_id)
	var best := -1
	var all: Array = cfg().get("page_four", [])
	for k in all.size():
		var i := (k * 17 + absi(hash(Game.character_id))) % all.size()   # another life turns another page first
		if year < int(all[i][0]) or year > int(all[i][1]):
			continue
		if best < 0 or int(Game.counters.get("page4:%d" % i, 0)) < int(Game.counters.get("page4:%d" % best, 0)):
			best = i
	if best < 0:
		return ""
	Game.counters["page4:%d" % best] = Game.day
	return String(all[best][2])


## Day 217: when your reputation passes 20, 40, 60 or 80 in an era, the next morning's paper
## is about you (the papers are real; what they say is invented).
static func about_you() -> String:
	var paper := String(cfg().get("papers", {}).get(Game.era_id, "The papers"))
	for step in cfg().get("about_you", []):
		var at := int(step[0])
		var key := "press_you:%s:%d" % [Game.era_id, at]
		if Game.reputation >= at and not Game.has_flag(key):
			var title := ""
			for w in Game.works:
				if String(w.get("era", "")) == Game.era_id and int(w.get("quality", 0)) > int(-1 if title == "" else 0):
					title = String(w.get("title", ""))
			if String(step[1]).contains("{title}") and title == "":
				continue
			Game.set_flag(key)
			return String(step[1]).replace("{paper}", paper).replace("{name}", Game.display_name).replace("{title}", title)
	return ""


static func morning() -> String:
	var you := about_you()
	if you != "":
		Events.toast.emit("The morning papers: " + you)
		Game.log_event("The papers: " + you)
		return you
	var h := _next()
	if h != "":
		Events.toast.emit("The morning papers: " + h)
		Game.log_event("The papers: " + h)
		return h
	h = page_four()
	if h != "":
		Events.toast.emit(PAGE_FOUR + h)
	return h
