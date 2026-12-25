extends RefCounted
## Day 246: the exhibition of 1971 (data/exhibition_1971.json): an ending. What's left of everything
## you made hangs in Ondine's back room: a label under each says how it was made, whose hands it
## passed through and who lends it, and there's an empty frame for what was lost. You can walk round it
## whenever you've made enough, go back and change it, or end the life there; a past life keeps its own.
##   Exhibition1971.show()        the whole thing: {name, life, items, others, book, guests, counts, truth}
##   Exhibition1971.pack_for_life()   the same, small enough to keep in lives.json

const Legacy = preload("res://scripts/systems/legacy.gd")
const Making = preload("res://scripts/systems/making.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Traces = preload("res://scripts/systems/traces.gd")
const Table = preload("res://scripts/systems/table.gd")
const PATH := "res://data/exhibition_1971.json"
const HANDLES := ["exhibition_1971"]
const LEAST := 5              # things made before Ondine gets the ladder out
const HUNG := 9               # how many survivors hang
const EMPTY := 4              # and how many empty frames
const ENTRIES := 6            # in the visitors' book

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func made() -> int:
	return Game.works.size() + Game.legacy.size()


# --- what hangs --------------------------------------------------------------------------------------------

## How much a curator would want it: how good, what was risked, what Saturday thought.
static func _worth(x: Dictionary) -> float:
	var w: Dictionary = x["work"]
	var s := float(w.get("quality", 40))
	s += {"all": 12.0, "safe": -8.0}.get(String(w.get("how", {}).get("risk", "own")), 0.0)
	if w.has("nail"):
		s += absf(float(w["nail"][0]) - 2.0) * 3.0
	if w.has("by"):
		s += 40.0
	if w.get("first", false):
		s += 200.0      # day 248: it's how all this began
	if w.get("left", {}).get("way", "") in ["gift", "supper", "plate", "burnt", "painted_over"]:
		s += 8.0
	return s


## The frames on the wall, in the order things were made: [{title, year, kind, alive, lines, pic, text, how, …}].
static func items() -> Array:
	var kept: Array = []
	var lost: Array = []
	for x in Legacy.final():
		if x["work"].has("quality"):
			(kept if x["alive"] else lost).append(x)
	var by_worth := func(a, b): return _worth(a) > _worth(b)
	kept.sort_custom(by_worth)
	lost.sort_custom(by_worth)
	var frames := EMPTY + maxi(0, mini(3, HUNG - kept.size()))
	var on: Array = kept.slice(0, HUNG) + lost.slice(0, frames)
	on.sort_custom(func(a, b):
		var ea := int(String(a["work"].get("era", "0")))
		var eb := int(String(b["work"].get("era", "0")))
		return ea < eb if ea != eb else int(a["work"].get("day", 0)) < int(b["work"].get("day", 0)))
	return on.map(_item)


static func _item(x: Dictionary) -> Dictionary:
	var w: Dictionary = x["work"]
	var own: Dictionary = x.get("of", w)   # what's found out here about a thing in your room is kept on the thing
	var c := cfg()
	var kind := String(w.get("type", "painting"))
	var how := Making.caption(w)
	var it := {
		"title": String(w.get("title", "")), "year": String(w.get("era", "")), "kind": kind, "alive": bool(x["alive"]),
		"medium": String(c["mediums"].get(kind, "")), "how": how, "way": String(x["way"]), "story": String(x["t"]), "lent": String(x["lent"]),
		"by": String(w.get("by", "")), "seed": absi(hash(String(w.get("title", "")))), "left": String(w.get("left", {}).get("way", "")), "last_year": int(String(w.get("left", {}).get("era", w.get("era", "1887")))),
		"night": bool(w.get("how", {}).get("night", false)), "first": bool(w.get("first", false))}
	if x["alive"]:
		if kind == "painting":
			if not own.has("pic"):
				own["pic"] = Making.made_up(own)
			it["pic"] = String(own["pic"])
		else:
			if not own.has("text"):   # day 249: from before there was a notebook
				Notebook.give_words(own)
			it["text"] = (own["text"] as Array).slice(0, 8)
		if kind == "song":
			it["lines"] = own.get("how", {}).get("lines", own.get("made_up", []))
			it["risk"] = String(w.get("how", {}).get("risk", "own"))
	return it


## The label under a frame, line by line: [[text, size word], …].
static func label(it: Dictionary, name: String) -> Array:
	var c := cfg()
	var out: Array = [["“%s”, %s" % [it["title"], it["year"]], "head"]]
	out.append(["%s. %s" % [it["by"] if it["by"] != "" else name, it["medium"] if it["alive"] else c["lost"]], "dim"])
	if it["how"] != "":
		out.append([it["how"], "dim"])
	out.append(["%s %s" % [it["way"], it["story"]], "plain"])
	if it["alive"] and it.get("first", false):
		out.append([c["first"], "dim"])
	elif it["alive"] and it["lent"] != "":
		out.append([it["lent"], "dim"])
	return out


# --- everything about it ---------------------------------------------------------------------------------------

static func show() -> Dictionary:
	var c := cfg()
	var on := items()
	var all := Legacy.final().filter(func(x): return x["work"].has("quality"))
	var kept := all.filter(func(x): return x["alive"]).size()
	var hung_kept := on.filter(func(i): return i["alive"]).size()
	var others := all.size() - on.size()
	var facts := _facts(all)
	var name: String = Game.display_name
	var counts := String(c["counts_none" if kept == 0 else ("counts_one" if kept == 1 else "counts")])
	return {
		"name": name, "life": Game.character_id, "look": Game.look, "items": on,
		"others": "" if others <= 0 else String(c["others_some" if kept > hung_kept else "others_none"]).replace("{n}", str(others)).replace("{m}", str(kept - hung_kept)),
		"book": _book(facts, name), "guests": c["guests"].filter(func(g): return not g.has("if") or facts.has(g["if"])).map(func(g): return g["id"]),
		"counts": counts.replace("{n}", str(all.size())).replace("{m}", str(kept)).replace("{name}", name),
		"kept": kept, "made": all.size(),
		"truth": String(Data.characters.get(Game.character_id, {}).get("coda", "")) if Game.character_id != "custom" else String(c["truth_custom"]).replace("{name}", name)}


## What's true of this life, for the guests and the visitors' book.
static func _facts(all: Array) -> Dictionary:
	var f := {"any": true}
	var kept: Array = all.filter(func(x): return x["alive"])
	var share := float(kept.size()) / maxf(1.0, all.size())
	if kept.is_empty():
		f["none"] = true
	elif share >= 0.55:
		f["kept_most"] = true
	elif share <= 0.3:
		f["kept_few"] = true
	var way := func(list: Array, ways: Array) -> int:
		return list.filter(func(x): return ways.has(String(x["work"].get("left", {}).get("way", "")))).size()
	var given: int = way.call(all, ["gift", "supper"])
	var sold: int = way.call(all, ["gallery", "market", "cafe", "print"])
	if given >= 3 and sold >= 3 and float(way.call(kept, ["gift", "supper"])) / given >= 0.6 and float(way.call(kept, ["gallery", "market", "cafe", "print"])) / sold <= 0.4:
		f["gifts_last"] = true
	if way.call(kept, ["gift"]) > 0:
		f["gift_kept"] = true
	for w in ["painted_over", "burnt", "evicted"]:
		if way.call(all, [w]) > 0:
			f[w] = true
	if way.call(all, ["supper"]) >= 2:
		f["suppers"] = true
	for x in all:
		var n: Array = x["work"].get("nail", [])
		if not n.is_empty() and int(n[0]) == 5:
			f["nail_five"] = true
		elif not n.is_empty() and int(n[0]) == 0:
			f["nail_zero"] = true
		if x["work"].get("how", {}).get("night", false) and x["alive"]:
			f["night"] = true
	var risk := func(r: String) -> float:
		return float(all.filter(func(x): return String(x["work"].get("how", {}).get("risk", "own")) == r).size()) / maxf(1.0, all.size())
	if risk.call("all") >= 0.4:
		f["bold"] = true
	if risk.call("safe") >= 0.4:
		f["tame"] = true
	if all.any(func(x): return x["work"]["type"] == "song"):
		f["songs"] = true
	for t in Game.traces:
		if t is Dictionary and t.has("kind") and (t["kind"] != "letter" or t.get("id", "") == "question"):   # Lucie answered one letter
			f[String(t["kind"])] = true
	if Game.has_flag("ending_named"):
		f["named"] = true
	else:
		f["unnamed"] = true
	for e in Game.table.get("seats", {}):
		if (Game.table["seats"][e] as Array).filter(func(id): return id != "").size() == 5:
			f["table_full"] = true
	if Game.day <= 20:
		f["short"] = true
	return f


static func _book(f: Dictionary, name: String) -> Array:
	var out: Array = []
	var signed := {}
	for e in cfg()["book"]:
		if out.size() < ENTRIES and f.has(e[0]) and not signed.has(e[2]):   # nobody writes twice
			signed[e[2]] = true
			out.append([String(e[1]).replace("{name}", name), String(e[2])])
	return out


# --- keeping it ----------------------------------------------------------------------------------------------------

## For lives.json: the same exhibition, once there's enough of it.
static func pack_for_life() -> Dictionary:
	return show() if made() >= LEAST else {}


# --- the door (see action_providers.gd) -------------------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	if loc_id != "horloge" or not Game.has_flag("clock_unlocked"):
		return []
	return [{"id": "exhibition_1971", "label": "The exhibition of 1971", "location": loc_id, "minutes": 0, "special": "exhibition_1971",
		"hint": "Everything of yours that's left, on one wall. You can come back from it, or end the life there."}]


static func blocker(_a: Dictionary) -> String:
	return "Ondine wants five things to hang" if made() < LEAST else ""


static func perform(_a: Dictionary) -> String:
	Game.bump("saw_the_exhibition")
	Events.exhibition_opened.emit()
	return ""
