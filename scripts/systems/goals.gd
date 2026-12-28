extends RefCounted
## Day 250: one goal at a time. A life has several stories going at once, and the street used to show three of
## them in small print. Now you follow one (Game.followed; your own story until you choose another in the
## journal), the screen shows only that one, and an arrow points to where its next thing is done.
##   Goals.followed()          the story being followed, or ""
##   Goals.text(pid)           what to do, in a sentence
##   Goals.left(pid)           how far along it is: "1 of 2"
##   Goals.place(pid)          {loc} or {npc} or {decide}: where that is
##   Goals.walk_to(pid)        the place in this scene to walk to for it (the station, if it's out of town)
## Text and places only; plots.gd decides what counts as done.

const Plots = preload("res://scripts/systems/plots.gd")
const Schedules = preload("res://scripts/systems/schedules.gd")
const SceneTravel = preload("res://scripts/systems/scene_travel.gd")

static var _scene_of := {}


## The stories that are going, your own first.
static func going() -> Array:
	var mine: Array = []
	var rest: Array = []
	for pid in Game.plot_state:
		if Plots.current_step(pid).is_empty() or not Plots._shows_now(pid):
			continue
		(mine if String(Data.plots[pid].get("character", "any")) == Game.character_id else rest).append(pid)
	return mine + rest


static func finished() -> Array:
	return Game.plot_state.keys().filter(func(pid): return bool(Game.plot_state[pid].get("done", false)))


static func followed() -> String:
	var all := going()
	if all.has(Game.followed):
		return Game.followed
	return "" if all.is_empty() else String(all[0])


static func follow(pid: String) -> void:
	Game.followed = pid
	Events.stats_changed.emit()


static func title(pid: String) -> String:
	return String(Data.plots.get(pid, {}).get("title", ""))


static func text(pid: String) -> String:
	var step := Plots.current_step(pid)
	if step.is_empty():
		return ""
	var t := Plots.text(step, "objective")
	return t if t != "" else String(step.get("title", ""))


## The conditions of the step you're on: [{ok, text}].
static func parts(pid: String) -> Array:
	var out: Array = []
	for c in Plots.current_step(pid).get("conditions", []):
		var ok := Plots._cond_ok(pid, c)
		out.append({"ok": ok, "text": Plots.cond_progress(pid, c).substr(4), "of": _of(pid, c)})
	return out


static func _of(pid: String, c: Dictionary) -> String:
	var base: Dictionary = Game.plot_state[pid].get("base", {})
	match String(c.get("type", "")):
		"counter":
			var n := int(c.get("delta", 1))
			return "%d of %d" % [mini(Game.count(c["key"]) - int(base.get(c["key"], 0)), n), n] if n > 1 else ""
		"total":
			var n := int(c.get("value", 1))
			return "%d of %d" % [mini(Game.count(c["key"]), n), n] if n > 1 else ""
	return ""


## How far along the step is, when it's something you do more than once.
static func left(pid: String) -> String:
	for p in parts(pid):
		if not p["ok"] and p["of"] != "":
			return p["of"]
	return ""


# --- where ---------------------------------------------------------------------------------------------------

## Where the first thing still to do is done. Empty when it isn't a matter of place (reputation, time).
static func place(pid: String) -> Dictionary:
	var step := Plots.current_step(pid)
	for c in step.get("conditions", []):
		if Plots._cond_ok(pid, c):
			continue
		var at := _place_of(c, step)
		if not at.is_empty():
			return at
	return {}


static func _place_of(c: Dictionary, step: Dictionary) -> Dictionary:
	match String(c.get("type", "")):
		"any":
			for sub in c.get("of", []):
				var at := _place_of(sub, step)
				if not at.is_empty():
					return at
		"flag":
			if String(c["flag"]).begins_with("chose:"):
				return {"decide": true}
			return _of_action(step, func(a): return (a.get("set_flags", []) as Array).has(c["flag"]))
		"rel":
			return {"npc": String(c["npc"])}
		"era":
			return {} if Game.era_id == String(c["era"]) else {"loc": "horloge"}
		"skill":
			return _of_action(step, func(a): return float(a.get("xp", {}).get(c["skill"], 0.0)) > 0.0)
		"best":
			return _of_action(step, func(a): return String(a.get("produce", {}).get("type", "")) == String(c["work"]))
		"home":
			return {"loc": "home"}
		"collection":
			return _of_action(step, func(a): return ["buy_cheap_art", "commission"].has(String(a.get("special", ""))))
		"counter", "total":
			return _of_key(String(c["key"]), step)
	return {}


static func _of_key(key: String, step: Dictionary) -> Dictionary:
	var what := key.get_slice(":", 0)
	var which := key.get_slice(":", 1) if key.contains(":") else ""
	match what:
		"talk":
			return {"npc": which}
		"talk_any":
			return {"loc": "cafe"}
		"visit":
			return {"loc": which}
		"visit_scene":
			return {} if Game.scene_id == which else {"loc": SceneTravel.paris_arrival(which)}
		"action":
			return _of_action(step, func(a): return String(a.get("id", "")) == which)
		"create", "create_any", "masterwork":
			return _of_action(step, func(a): return a.has("produce") and (which == "" or String(a["produce"].get("type", "")) == which))
		"sell", "sell_any":
			for loc in Data.locations:
				var buys: Dictionary = Data.locations[loc].get("buys", {})
				if buys.has(which) or (which == "" and Game.works.any(func(w): return buys.has(w["type"]))):
					return {"loc": String(loc)}
		"chapter":
			return _of_action(step, func(a): return String(a.get("special", "")) == "write_chapter")
		"novel":
			return _of_action(step, func(a): return String(a.get("special", "")) == "finish_novel")
		"travel":
			return {"loc": "horloge"}
	return _of_action(step, func(a): return String(a.get("counter", "")) == key)


## The place of the first action that fits: the story's own, your calling's, then anybody's; somewhere in
## this scene if it can be.
static func _of_action(step: Dictionary, fits: Callable) -> Dictionary:
	if not _asked.is_empty():      # wants() asks about one action, not where it is
		return {"hit": true} if fits.call(_asked) else {}
	var first := ""
	for list in [step.get("actions", []), Data.career(Game.career_id).get("actions", [])]:
		for a in list:
			if not fits.call(a):
				continue
			var locs: Array = a.get("locations", [a.get("location", "")])
			for l in locs:
				if in_scene(String(l), Game.scene_id):
					return {"loc": String(l)}
			if first == "" and not locs.is_empty():
				first = String(locs[0])
	if first != "":
		return {"loc": first}
	for loc in Data.locations:
		if not in_scene(String(loc), Game.scene_id):
			continue
		if (Data.locations[loc].get("actions", []) as Array).any(fits):
			return {"loc": String(loc)}
	return {}


static var _asked := {}


## Day 250: would doing this get a story of yours further along? With a story named, that one only.
static func wants(a: Dictionary, pid: String = "") -> bool:
	for p in ([pid] if pid != "" else going()):
		var step := Plots.current_step(p)
		if a.get("plot", "") == p:
			return true
		for c in step.get("conditions", []):
			if Plots._cond_ok(p, c):
				continue
			_asked = a
			var at := _place_of(c, step)
			_asked = {}
			if at.has("hit"):
				return true
	return false


## Has a story asked you to sell something, or to earn?
static func wants_sale() -> bool:
	for p in going():
		for c in Plots.current_step(p).get("conditions", []):
			if not Plots._cond_ok(p, c) and (String(c.get("key", "")).begins_with("sell") or c.get("key", "") == "earned"):
				return true
	return false


## Is a story of yours sending you there, or through there?
static func wants_place(loc: String) -> bool:
	return going().any(func(p): return walk_to(p) == loc)


static func in_scene(loc: String, scene_id: String) -> bool:
	return (Data.scenes.get(scene_id, {}).get("slots", {}) as Dictionary).values().has(loc)


## Which scene a place is in: this one, Paris, or the first that can be reached from here.
static func scene_of(loc: String) -> String:
	if in_scene(loc, Game.scene_id):
		return Game.scene_id
	if in_scene(loc, SceneTravel.HOME_SCENE):
		return SceneTravel.HOME_SCENE
	for sid in Data.scenes:
		if in_scene(loc, sid) and SceneTravel.reachable(sid):
			return String(sid)
	return ""


## The place in this scene to walk to for something at `loc`: itself, or where one leaves from for it.
static func way_to(loc: String) -> String:
	var sid := scene_of(loc)
	if sid == Game.scene_id:
		return loc
	if sid == "":
		return ""
	return SceneTravel.return_at(Game.scene_id) if Game.scene_id != SceneTravel.HOME_SCENE else SceneTravel.paris_arrival(sid)


## Do they live in the year you're in? (The clock leaves people behind.)
static func is_here(npc_id: String) -> bool:
	return (Data.npcs.get(npc_id, {}).get("eras", []) as Array).has(Game.era_id)


## Where somebody is at this hour: a place, or "" when they're asleep or away.
static func where_is(npc_id: String) -> String:
	var n: Dictionary = Data.npcs.get(npc_id, {})
	if n.is_empty() or not is_here(npc_id):
		return ""
	for sid in Data.scenes:
		for r in Data.scenes[sid].get("residents", []):
			if r["npc"] == npc_id and r.get("eras", []).has(Game.era_id) and (sid == Game.scene_id or SceneTravel.reachable(sid)):
				return String(r["at"])
	var at := _their_place(n, Game.minute / 60)
	return "" if at == "off" else at


static func _their_place(n: Dictionary, hour: int) -> String:
	var at := Schedules.location_at(n, hour)
	return "off" if at == "home" and n.has("household") and not n["household"].has(Game.character_id) else at


## Day 250: when they'll next be about, and where: "at the café from four o'clock"; "" if it can't be said.
static func next_seen(npc_id: String) -> String:
	var n: Dictionary = Data.npcs.get(npc_id, {})
	for k in range(1, 25):
		var h := (Game.minute / 60 + k) % 24
		var at := _their_place(n, h)
		if at != "off":
			return "%s from %s" % [Data.at_place(at, Game.era_id), oclock(h)]
	return ""


static func oclock(h: int) -> String:
	const WORDS := ["midnight", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "noon"]
	var w: String = WORDS[h] if h <= 12 else WORDS[h - 12]
	if h == 0 or h == 12:
		return w
	return w + (" in the morning" if h < 12 else (" in the afternoon" if h < 18 else (" in the evening" if h < 22 else " at night")))


static func walk_to(pid: String) -> String:
	var p := place(pid)
	if p.has("npc"):
		if not is_here(p["npc"]):
			return way_to("horloge")
		var at := where_is(p["npc"])
		return "" if at == "" else way_to(at)
	return way_to(p["loc"]) if p.has("loc") else ""


## "At the Café du Rat Mort", "Paul Verlaine is at the café", "Verlaine is asleep": one line.
static func where_text(pid: String) -> String:
	var p := place(pid)
	if p.has("decide"):
		return "It's for you to decide."
	if p.has("npc"):
		var who := String(Data.npcs.get(p["npc"], {}).get("name", p["npc"]))
		if not is_here(p["npc"]):
			var years: Array = Data.npcs.get(p["npc"], {}).get("eras", [])
			return "" if years.is_empty() else "%s is in another year. The clock in the Café des Heures Perdues goes to %s." % [who, years[0]]
		var at := where_is(p["npc"])
		if at == "":
			var next := next_seen(p["npc"])
			return "%s isn't about just now. Try %s." % [who, next] if next != "" else "%s isn't about just now." % who
		return "%s is %s now." % [who, Data.at_place(at, Game.era_id)]
	if p.has("loc"):
		var sid := scene_of(p["loc"])
		var s := Data.at_place(p["loc"], Game.era_id)
		s = s.left(1).to_upper() + s.substr(1)
		if sid != "" and sid != Game.scene_id:
			return "%s. Leave from %s." % [s, Data.location_name(way_to(p["loc"]), Game.era_id)]
		return s + "."
	return ""


## Day 227: the day's small errands under the story goals: a favour a friend asked, tonight's
## supper invitation, a gift you're carrying.
static func errands() -> Array:
	var out := []
	var f: Dictionary = load("res://scripts/systems/favours.gd").active()
	if not f.is_empty():
		out.append("Favour for %s: %s, %s." % [load("res://scripts/systems/letters.gd").mid_sentence(String(f["from"])), String(f["label"]).left(1).to_lower() + String(f["label"]).substr(1), Data.at_place(String(f["at"]), Game.era_id)])
	var inv: Dictionary = load("res://scripts/systems/invitations.gd").today()
	if not inv.is_empty():
		var iv = load("res://scripts/systems/invitations.gd")
		out.append("Supper with %s %s, from seven." % [iv.Table.name_of(inv["npc"]), iv.where(inv["npc"])])
	var g: String = load("res://scripts/systems/gifts.gd").carrying()
	if g != "":
		out.append("Carrying %s to give someone." % g)
	return out
