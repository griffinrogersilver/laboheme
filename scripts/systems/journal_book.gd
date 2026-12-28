extends RefCounted
## Day 250: what the journal says, page by page, as short lists (ui/journal.gd turns the pages, ui/ledger.gd
## draws them). It used to be eight tabs of small print, all of it at once. Now the front page has one goal and
## five doors; a door opens a list; and a line in the list opens what there is to know about that one thing.
##   JournalBook.front()        {next, title, where, note, doors}
##   JournalBook.page("you")    [{id, title, note, bar, blocks: Callable}, {head: ...}]
## Systems add rows of their own through ui/journal_sections.gd. Text only; it changes nothing.

const Leveling = preload("res://scripts/systems/leveling.gd")
const SkillGates = preload("res://scripts/systems/skill_gates.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const Live = preload("res://scripts/systems/live.gd")
const Nature = preload("res://scripts/systems/nature.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const Schedules = preload("res://scripts/systems/schedules.gd")
const Relationships = preload("res://scripts/systems/relationships.gd")
const Memoirs = preload("res://scripts/systems/memoirs.gd")
const Exhibitions = preload("res://scripts/systems/exhibitions.gd")
const Letters = preload("res://scripts/systems/letters.gd")
const Keepsakes = preload("res://scripts/systems/keepsakes.gd")
const Favours = preload("res://scripts/systems/favours.gd")
const Timelines = preload("res://scripts/systems/timelines.gd")
const Overheard = preload("res://scripts/systems/overheard.gd")
const Routines = preload("res://scripts/systems/routines.gd")
const Demons = preload("res://scripts/systems/demons.gd")
const Making = preload("res://scripts/systems/making.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const Sections = preload("res://scripts/ui/journal_sections.gd")

const PAGES := [["you", "You"], ["goals", "Goals"], ["work", "Work"], ["people", "People"], ["memories", "Memories"]]
const GOOD := Color(0.36, 0.56, 0.28)
const FAIR := Color(0.80, 0.58, 0.18)
const LOW := Color(0.76, 0.36, 0.16)
const BAD := Color(0.66, 0.16, 0.13)
const WARM := Color(0.60, 0.38, 0.10)


static func state_colour(state: String) -> Color:
	return {"good": GOOD, "fine": FAIR, "low": LOW, "bad": BAD}.get(state, FAIR)


# --- the front page -------------------------------------------------------------------------------------------

static func front() -> Dictionary:
	var pid := Goals.followed()
	return {"next": Goals.text(pid) if pid != "" else "Nothing's waiting for you. Paris is yours.", "title": Goals.title(pid),
		"where": Goals.where_text(pid) if pid != "" else "", "left": Goals.left(pid) if pid != "" else "", "note": worth_knowing(), "doors": doors(), "week": week(), "life": Live.want()}


## Day 250: the week's goal is the rent, in as many words as it needs.
static func week() -> String:
	if Game.home_level <= 0:
		return "Find a room."
	var rent := Economy.weekly_rent()
	if Game.money >= rent:
		return "Keep %s ₣ for the rent. You have it." % Economy.fmt(rent)
	return "Rent: %s ₣. You need %s more." % [Economy.fmt(rent), Economy.fmt(rent - Game.money)]


## The need that wants you most, for the page to open at; "mood" when nothing does.
static func worst() -> String:
	var low := "mood"
	var v := 40.0
	for k in Game.NEED_KEYS:
		if float(Game.needs[k]) < v:
			v = float(Game.needs[k])
			low = k
	return low


## One thing, or nothing: what a friend would mention at the door.
static func worth_knowing() -> String:
	for s in HowYouAre.now():
		if not s["good"]:
			return "%s. %s" % [s["name"], s["helps"] if s["helps"] != "" else s["does"]]
	var errands := Goals.errands()
	if not errands.is_empty():
		return String(errands[0])
	return ""      # the rent has a line of its own (day 250)


## Each page's name and the one thing about it worth seeing from the front.
static func doors() -> Array:
	var letters := Letters.waiting()
	var friends := Game.relationships.values().filter(func(v): return int(v) >= 25).size()
	var known := Game.relationships.size()
	var made := Game.works.size()
	return [["you", "You", String(HowYouAre.mood()["word"])],
		["goals", "Goals", "%d going" % Goals.going().size()],
		["work", "Work", _count(made, "piece") if Game.career_id != "patron" else _count(Game.collection.size(), "picture")],
		["people", "People", _count(friends, "friend") if friends > 0 else ("%d met" % known if known > 0 else "nobody yet")],
		["memories", "Memories", "a letter" if not letters.is_empty() else "day %d" % Game.day]]


static func _count(n: int, what: String) -> String:
	return "%s %s%s" % [str(n) if n > 0 else "no", what, "" if n == 1 else "s"]


static func page(id: String) -> Array:
	match id:
		"you": return _you()
		"goals": return _goals()
		"work": return _work()
		"people": return _people()
		"memories": return _memories()
	return []


## Every word on a page, for tests and for searching.
static func all_text(id: String) -> String:
	var out := PackedStringArray()
	for e in page(id):
		out.append(String(e.get("head", e.get("title", ""))) + " " + String(e.get("note", "")))
		if e.has("blocks"):
			for b in e["blocks"].call():
				for part in (b as Array).slice(1):
					if part is String:
						out.append(part)
	return "\n".join(out)


static func _row(id: String, title: String, note: String, blocks: Callable) -> Dictionary:
	return {"id": id, "title": title, "note": note, "blocks": blocks}


# --- you ------------------------------------------------------------------------------------------------------

static func _you() -> Array:
	var m := HowYouAre.mood()
	var out: Array = [_row("mood", "How you are", String(m["word"]), _mood_blocks)]
	for k in Game.NEED_KEYS:
		var n := HowYouAre.need(k)
		var e := _row(k, String(n["name"]), "", _need_blocks.bind(k))
		e["bar"] = [float(n["value"]) / 100.0, state_colour(n["state"])]
		out.append(e)
	out.append({"head": "Your life"})
	out.append(_row("nature", "Gift and challenge", "", _nature_blocks))
	var best := _best_skill()
	out.append(_row("skills", "Skills", "%s %d" % [SkillGates.skill_name(best), Game.skill_level(best)], _skill_blocks))
	out.append(_row("calling", "Your calling", "rank %d" % Game.career_rank, _calling_blocks))
	out.append(_row("money", "Money and home", "%s ₣" % Economy.fmt(Game.money), _money_blocks))
	out.append(_row("so_far", "So far", "day %d" % Game.day, _so_far_blocks))
	return out


static func _mood_blocks() -> Array:
	var m := HowYouAre.mood()
	var out: Array = [["big", m["word"]], ["text", m["does"]]]
	var now := HowYouAre.now()
	if not now.is_empty():
		out.append(["head", "Just now"])
	for s in now.slice(0, 5):
		out.append(["bb", "[color=%s]%s.[/color] %s" % ["#3d6b33" if s["good"] else "#9e3324", s["name"], s["does"] if s["good"] or s["helps"] == "" else s["helps"]]])
	out.append(["head", "How it works"])
	out.append(["dim", HowYouAre.cfg()["mood"]["does"]])
	return out


static func _need_blocks(k: String) -> Array:
	var n := HowYouAre.need(k)
	var out: Array = [["big", n["word"], state_colour(n["state"])], ["text", n["does"]], ["do", "Show me the way", "way:" + k], ["head", "What helps"]]
	for h in n["helps"]:
		out.append(["text", h])
	out.append(["head", "How it works"])
	out.append(["dim", n["falls"]])
	return out


static func _nature_blocks() -> Array:
	var g := Nature.gift()
	var c := Nature.challenge()
	return [["big", String(g.get("name", "")), GOOD], ["text", String(g.get("says", ""))], ["dim", String(g.get("because", ""))],
		["big", String(c.get("name", "")), BAD], ["text", String(c.get("says", ""))], ["dim", String(c.get("because", ""))], ["do", "Read the opening pages again", "pages"]]


static func _best_skill() -> String:
	var keys: Array = Game.SKILL_KEYS.duplicate()
	var best := String(keys[0])
	for k in keys:
		if int(Game.skills_xp.get(k, 0)) > int(Game.skills_xp.get(best, 0)):
			best = String(k)
	return best


static func _skill_blocks() -> Array:
	var out: Array = []
	var story := SkillGates.story_needs()
	var keys: Array = Game.SKILL_KEYS.duplicate()
	keys.sort_custom(func(a, b): return [not story.has(a), -int(Game.skills_xp.get(a, 0)), a] < [not story.has(b), -int(Game.skills_xp.get(b, 0)), b])
	for k in keys:
		var lvl := Game.skill_level(k)
		out.append(["bar", SkillGates.skill_name(k), lvl / 10.0, WARM, "level %d" % lvl + ("  · your story needs %d" % int(story[k]) if story.has(k) else "")])
	var learn: Dictionary = Leveling.learning()
	out.append(["dim", "You're learning %s than usual (%s)." % ["faster" if float(learn["rate"]) > 1.0 else "more slowly", learn["why"]] if float(learn["rate"]) != 1.0 else "Using a skill raises it. You learn a quarter faster while you're inspired."])
	out.append(["head", "What the next level opens"])
	for k in keys:
		var nu := SkillGates.next_unlock(k)
		if not nu.is_empty():
			out.append(["text", "%s %d: %s" % [SkillGates.skill_name(k), int(nu["level"]), nu["label"]]])
	return out


static func _calling_blocks() -> Array:
	var ranks: Array = Data.career(Game.career_id).get("ranks", [])
	var out: Array = [["big", Careers.title()], ["dim", "%s, rank %d of %d" % [Careers.display_name(), Game.career_rank, ranks.size()]]]
	if Game.career_rank < ranks.size():
		out.append(["bar", "Next rank", Careers.rank_progress(), WARM, String(ranks[Game.career_rank].get("title", ""))])
		var need := Careers.promotion_blocker()
		if need != "":
			out.append(["text", "It also needs %s." % need])
	out.append(["bar", "Your name", clampf(Game.reputation / 100.0, 0.0, 1.0), WARM, Leveling.reputation_title()])
	out.append(["dim", "Your name grows when people see your work, and it raises your prices, and your rent."])
	for e in Sections.entries("calling"):
		out.append_array(e["blocks"].call())
	return out


static func _money_blocks() -> Array:
	var out: Array = [["big", "%s ₣" % Economy.fmt(Game.money)]]
	if Game.home_level <= 0:
		out.append(["text", "You have no room at the moment. Save up, then ask at your old door."])
	else:
		out.append(["text", "%s, %s ₣ a week." % [Economy.home_name(), Economy.fmt(Economy.weekly_rent())]])
		out.append(["text", HowYouAre.rent_line(7)])
		if Game.rent_arrears > 0:
			out.append(["text", "You're behind with it. Once more and you'll lose the room."])
		out.append(["dim", "The rent is taken first thing on Monday."])
		if Game.money < Economy.weekly_rent():
			out.append(["do", "Show me the way to some money", "way:rent"])
	if not Game.collection.is_empty():
		out.append(["text", "Your collection is worth %s ₣." % Economy.fmt(Economy.collection_value())])
	return out


static func _so_far_blocks() -> Array:
	var era: Dictionary = Data.era(Game.era_id)
	var out: Array = [["big", Game.display_name], ["dim", "%s, day %d" % [era.get("name", ""), Game.day]], ["bb", life_in_numbers()]]
	if String(era.get("climate_note", "")) != "":
		out.append(["head", "The weather here"])
		out.append(["dim", era["climate_note"]])
	return out


# --- goals ----------------------------------------------------------------------------------------------------

static func _goals() -> Array:
	var out: Array = []
	var on := Goals.followed()
	for pid in Goals.going():
		var st: Dictionary = Game.plot_state[pid]
		var n: int = Data.plots[pid].get("steps", []).size()
		out.append(_row("goal_" + pid, Goals.title(pid), "following" if pid == on else "%d of %d" % [int(st["step"]) + 1, n], _goal_blocks.bind(pid)))
	var errands := Goals.errands()
	var coming := Sections.entries("goals")
	if not errands.is_empty() or not coming.is_empty():
		out.append({"head": "Soon"})
	if not errands.is_empty():
		out.append(_row("errands", "Today", str(errands.size()), func() -> Array: return errands.map(func(l): return ["text", l])))
	out.append_array(coming)
	var done := Goals.finished()
	if not done.is_empty():
		out.append({"head": "Finished"})
		for pid in done:
			out.append(_row("goal_" + String(pid), Goals.title(pid), "✓", _finished_blocks.bind(pid)))
	return out


static func _goal_blocks(pid: String) -> Array:
	var step := Plots.current_step(pid)
	if step.is_empty():
		return _finished_blocks(pid)
	var out: Array = [["big", step.get("title", "")], ["text", Goals.text(pid)]]
	var where := Goals.where_text(pid)
	if where != "":
		out.append(["dim", where])
	if not (step.get("choices", []) as Array).is_empty() and not Game.has_flag(Plots.choice_flag(pid, String(step["id"]))):
		out.append(["do", "Decide now", "decide:%s:%s" % [pid, step["id"]]])
	elif Goals.followed() != pid:
		out.append(["do", "Follow this one", "follow:" + pid])
	var parts := Goals.parts(pid)
	if parts.size() > 1 or (parts.size() == 1 and parts[0]["of"] != ""):
		out.append(["head", "Still to do" if parts.any(func(p): return not p["ok"]) else "Done"])
		for p in parts:
			out.append(["check", p["ok"], p["text"]])
	out.append(["head", "The story"])
	out.append(["dim", Data.plots[pid].get("summary", "")])
	var so_far := _steps_done(pid)
	if not so_far.is_empty():
		out.append(["dim", "So far: %s." % ", ".join(PackedStringArray(so_far))])
	return out


static func _steps_done(pid: String) -> Array:
	return (Data.plots[pid].get("steps", []) as Array).slice(0, int(Game.plot_state[pid]["step"])).map(func(s): return String(s.get("title", "")))


static func _finished_blocks(pid: String) -> Array:
	return [["big", String(Data.plots[pid].get("ending_title", "The End"))], ["text", Data.plots[pid].get("summary", "")], ["head", "How it went"], ["dim", ", ".join(PackedStringArray(_steps_done(pid))) + "."]]


# --- work -----------------------------------------------------------------------------------------------------

static func _work() -> Array:
	var out: Array = []
	var mine: Array = Game.works.duplicate()
	mine.reverse()
	if mine.is_empty() and Game.career_id not in ["patron", "vendor"]:
		out.append(_row("none", "Nothing yet", "", func() -> Array: return [["text", "A bare wall is a kind of promise. Whatever you make will be here."]]))
	elif not mine.is_empty():
		out.append({"head": "With you"})
	for i in mine.size():
		out.append(_row("work_%d" % i, String(mine[i].get("title", "")), "%s ₣" % Economy.fmt(float(mine[i].get("value", 0.0))), _work_blocks.bind(mine[i])))
	if not Game.collection.is_empty():
		out.append({"head": "Your collection"})
		for i in Game.collection.size():
			var c: Dictionary = Game.collection[i]
			out.append(_row("bought_%d" % i, String(c.get("title", "")), "%s ₣" % Economy.fmt(float(c.get("value", 0.0))), _bought_blocks.bind(c)))
	var also := Sections.entries("work")
	if not also.is_empty():
		out.append({"head": "Where it could go"})
		out.append_array(also)
	if not Game.legacy.is_empty():
		out.append({"head": "Out in the world"})
		var gone: Array = Game.legacy.duplicate()
		gone.reverse()
		for i in gone.size():
			out.append(_row("gone_%d" % i, String(gone[i].get("title", "")), "%d%%" % Legacy.odds(gone[i]), _gone_blocks.bind(gone[i])))
	return out


static func _looks(w: Dictionary) -> Array:
	var out: Array = []
	if String(w.get("type", "painting")) == "painting":
		out.append(["pic", w])
	out.append(["big", "“%s”" % w.get("title", "")])
	if String(w.get("type", "painting")) != "painting":
		for l in (w.get("text", []) as Array).slice(0, 8):
			out.append(["text", String(l)])
		if w.get("type", "") == "song" and w.get("how", {}).has("lines"):
			out.append(["do", "Hear it", "hear:%s" % w.get("title", "")])
	return out


static func _made_line(w: Dictionary) -> String:
	return "%s of quality %d. %s" % [String(w.get("type", "")).capitalize(), int(w.get("quality", 0)), Making.caption(w)]


static func _work_blocks(w: Dictionary) -> Array:
	var tip := work_advice(w)
	return _looks(w) + [["text", tip.left(1).to_upper() + tip.substr(1) + "."], ["dim", _made_line(w)]]


static func _bought_blocks(w: Dictionary) -> Array:
	return [["pic", w], ["big", "“%s”" % w.get("title", "")], ["text", "%s%s" % [w.get("artist", ""), ". People have started to talk about them." if w.get("discovered", false) else ""]],
		["text", "Worth %s ₣. You paid %s ₣." % [Economy.fmt(float(w.get("value", 0.0))), Economy.fmt(float(w.get("bought", 0.0)))]]]


static func _gone_blocks(w: Dictionary) -> Array:
	var o := Legacy.odds(w)
	var out := _looks(w) + [["text", Legacy.did(w)]]
	if w.has("by"):
		out.append(["text", "It carries another name: %s." % w["by"]])
	return out + [["bar", "To reach 1971", o / 100.0, GOOD if o >= 50 else (FAIR if o >= 30 else BAD), "%d in 100" % o], ["text", "It %s." % Legacy.word(w)], ["dim", _made_line(w)]]


# --- people ---------------------------------------------------------------------------------------------------

static func friend_word(v: int) -> String:
	return "Kindred spirit" if v >= 70 else ("Close friend" if v >= 45 else ("Friend" if v >= 25 else ("Acquaintance" if v >= 10 else "Stranger")))


static func _people() -> Array:
	var out: Array = []
	var ids: Array = Game.relationships.keys()
	ids.sort_custom(func(a, b): return [Game.relationship(b), a] < [Game.relationship(a), b])
	if ids.is_empty():
		out.append(_row("nobody", "Nobody yet", "", func() -> Array: return [["text", "Walk up to somebody in the street and say hello."]]))
	var here: Array = ids.filter(func(i): return Goals.is_here(i))
	var away: Array = ids.filter(func(i): return not Goals.is_here(i))
	for id in here + ([""] if not here.is_empty() and not away.is_empty() else []) + away:
		if id == "":
			out.append({"head": "In other years"})
			continue
		var v := Game.relationship(id)
		var e := _row("who_" + String(id), String(Data.npcs.get(id, {}).get("name", id)), "", _person_blocks.bind(id))
		e["bar"] = [clampf(absf(v) / 100.0, 0.0, 1.0), BAD if v < 0 or Relationships.rivalry(id) > 0 else GOOD]
		out.append(e)
	var also := Sections.entries("people")
	if not also.is_empty():
		out.append({"head": "And"})
		out.append_array(also)
	return out


static func _person_blocks(id: String) -> Array:
	var n: Dictionary = Data.npcs.get(id, {})
	var v := Game.relationship(id)
	var out: Array = [["face", n.get("look", {})], ["big", n.get("name", id)], ["text", n.get("role", "")], ["bar", friend_word(v), clampf(v / 100.0, 0.0, 1.0), GOOD, str(v)]]
	if Game.partner == id:
		out.append(["text", "♥ Your partner, and your muse while you make time for each other."])
	elif Relationships.romance(id) > 0:
		out.append(["text", "♥ Something more than friendship (%d)." % Relationships.romance(id)])
	if Relationships.rivalry(id) > 0:
		out.append(["text", "⚔ A rival (%d). It sharpens your work.%s" % [Relationships.rivalry(id), "  " + "★".repeat(mini(5, Exhibitions.fame(id))) + " famous" if Exhibitions.fame(id) > 0 else ""]])
	out.append(["head", "Where to find them"])
	var at := Goals.where_is(id)
	if not Goals.is_here(id):
		out.append(["text", "In %s." % ", ".join(PackedStringArray(n.get("eras", [])))])
	else:
		out.append(["text", "Not about just now. Try %s." % Goals.next_seen(id) if at == "" else "%s now." % (Data.at_place(at, Game.era_id).left(1).to_upper() + Data.at_place(at, Game.era_id).substr(1))])
		out.append(["dim", Schedules.describe(n)])
	var met := met_text(id)
	if met != "":
		out.append(["dim", met.left(1).to_upper() + met.substr(1) + "."])
	return out


# --- memories -------------------------------------------------------------------------------------------------

static func _memories() -> Array:
	var letters: Array = Letters.mine().filter(func(l): return Game.has_flag("letter_read:" + String(l["id"])))
	letters.reverse()
	var out: Array = [_row("diary", "Diary", "day %d" % Game.day, func() -> Array: return [["bb", diary_text()]])]
	out.append(_row("letters", "Letters", _some(letters.size()), func() -> Array:
		if letters.is_empty():
			return [["text", "No letters yet. The post comes every few days."]]
		var b: Array = []
		for l in letters:
			b.append_array([["head", String(l["from"])], ["text", String(l["text"])]])
		return b))
	out.append(_row("memoirs", "Memoirs", "%d of %d" % [Game.memoirs.size(), Data.memoirs.size()], func() -> Array: return [["bb", Memoirs.journal_text()]]))
	if not Keepsakes.mine().is_empty():
		var kept := Keepsakes.kept()
		out.append(_row("keepsakes", "Keepsakes", _some(kept.size()), func() -> Array:
			if kept.is_empty():
				return [["text", "Nothing yet. Things come your way as your story goes on."]]
			var b: Array = []
			for k in kept:
				b.append_array([["head", String(k["name"])], ["text", String(k["text"])]])
			return b))
	var fav: Array = Favours.journal_lines()
	if not fav.is_empty():
		out.append(_row("favours", "Favours", _some(fav.size()), func() -> Array: return fav.map(func(l): return ["bb", String(l).strip_edges()])))
	var heard: Array = Overheard.heard()
	if not heard.is_empty():
		out.append(_row("overheard", "Overheard", _some(heard.size()), func() -> Array: return [["text", ", ".join(PackedStringArray(heard)) + "."]]))
	var known := places()
	if not known.is_empty():
		out.append(_row("places", "Your places", _some(known.size()), func() -> Array: return known.map(func(p): return ["text", p])))
	var habits: Array = Routines.cfg().get("habits", []).filter(func(h): return h.get("life", "") == Game.character_id)
	if not habits.is_empty():
		out.append(_row("habits", "Habits", "", func() -> Array:
			return habits.map(func(h):
				var n := Game.count("routine:" + String(h["id"]))
				return ["text", "%s: %s" % [h["title"], ("%d days%s" % [n, ", and yours now" if n >= Routines.SETTLED_AT else ""]) if n > 0 else "not yet"]])))
	var d := Demons.mine()
	if not d.is_empty():
		out.append(_row("demon", String(d.get("name", "")), "", func() -> Array:
			var w := Demons.wins()
			return [["big", d.get("name", "")], ["text", "You've faced it and won %d time%s.%s" % [w, "" if w == 1 else "s", " It keeps its distance now." if w >= Demons.AT_BAY else ""] if w > 0 else "You haven't faced it yet."]]))
	if Timelines.text() != "":
		out.append(_row("real", "What really happened", "", func() -> Array: return [["bb", Timelines.text()]]))
	out.append_array(Sections.entries("memories"))
	return out


static func _some(n: int) -> String:
	return "none" if n == 0 else str(n)


## Day 225: the places you know best, by how often you've been.
static func places() -> Array:
	var counts := []
	for k in Game.counters:
		var key := String(k)
		if key.begins_with("visit:") and Data.locations.has(key.substr(6)):
			counts.append([key.substr(6), Game.count(key)])
	counts.sort_custom(func(a, b): return [-int(a[1]), a[0]] < [-int(b[1]), b[0]])
	return counts.slice(0, 8).map(func(c):
		var reg := ", where you're a regular" if Game.has_flag("regular:%s:%s" % [Game.era_id, c[0]]) else ""
		return "%s: %d visit%s%s" % [Data.location_name(String(c[0]), Game.era_id), int(c[1]), "" if int(c[1]) == 1 else "s", reg])


# --- the older texts --------------------------------------------------------------------------------------------

## Day 74: lifetime totals, only the lines that have something in them.
static func life_in_numbers() -> String:
	var rows := [
		["work made", "works made", Game.count("create_any")], ["work sold", "works sold", Game.count("sell_any")],
		["franc earned", "francs earned", Game.count("earned")], ["masterwork", "masterworks", Game.count("masterwork")],
		["exhibition entered", "exhibitions entered", Game.count("exhibit_enter") + Game.count("loan")],
		["acceptance by a jury", "acceptances by a jury", Game.count("exhibit_accepted")], ["medal", "medals", Game.count("exhibit_medal")],
		["rival outshone", "rivals outshone", Game.count("beat_rival")], ["commission delivered", "commissions delivered", Game.count("commission_done")],
		["apprentice graduated", "apprentices graduated", Game.count("apprentice_graduated")], ["trip through the clock", "trips through the clock", Game.count("travel")],
		["memoir page", "memoir pages", Game.memoirs.size()],
	]
	var parts := PackedStringArray()
	for r in rows:
		var n := int(r[2])
		if n > 0:
			parts.append("%d %s" % [n, r[0] if n == 1 else r[1]])
	return "[b]Life in numbers[/b]  day %d\n%s" % [Game.day, " · ".join(parts) if not parts.is_empty() else "Nothing yet: every life starts somewhere."]


## The totals alone, on one line ("" if there are none), for the Past lives list (day 76).
static func numbers_line() -> String:
	var t := life_in_numbers()
	var body := t.substr(t.find("\n") + 1)
	return "" if body.begins_with("Nothing yet") else body


## Day 58: one line of advice per unsold work: the best buyer today, and any open show or
## commission it qualifies for.
static func work_advice(w: Dictionary) -> String:
	var parts := PackedStringArray()
	var best: Array = Economy.best_buyer(w)
	if best[0] != "":
		var place: String = Data.locations[best[0]].get("name", best[0])
		if place.begins_with("The "):
			place = place.substr(4)
		parts.append("best sold at the %s today, ~%s ₣" % [place.to_lower(), Economy.fmt(float(best[1]))])
	else:
		parts.append("nobody buys this kind of work")
	for e in Exhibitions.in_era():
		if Exhibitions.window_open(e) and not Exhibitions.entered(e) and e["accepts"].has(w["type"]):
			parts.append("could go to %s" % e["name"])
	for c in Game.commissions:
		if c["type"] == w["type"] and int(w["quality"]) >= int(c["min_q"]):
			parts.append("meets %s's commission" % Data.npcs.get(c["npc"], {}).get("name", c["npc"]))
	return "; ".join(parts)


## Day 224: the diary, newest day first, each day under its own heading.
static func diary_text() -> String:
	var s := "[b]Diary[/b]\n"
	var days := {}
	var order := []
	for l in Game.log_lines:
		var line := String(l)
		var d := -1
		if line.begins_with("Day ") and line.contains(" — "):
			d = int(line.get_slice(" ", 1))
			line = line.substr(line.find(" — ") + 3)
		if not days.has(d):
			days[d] = []
			order.append(d)
		days[d].append(line)
	order.reverse()
	var per := int(Data.weather.get("days_per_season", 14))
	for d in order:
		if int(d) >= 1:
			var wd: String = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][(int(d) - 1) % 7]
			var season: String = ["Spring", "Summer", "Autumn", "Winter"][int((int(d) - 1) / per) % 4]
			s += "\n[color=#dcae5c]Day %d · %s · %s[/color]\n" % [d, wd, season]
		for line in days[d]:
			s += "  %s\n" % line
	if Game.log_lines.is_empty():
		s += "Nothing written yet.\n"
	return s


## Day 221: "first met in 1887, on day 12, on the Seine".
static func met_text(id: String) -> String:
	for f in Game.flags:
		var parts := String(f).split(":")
		if parts.size() == 5 and parts[0] == "met" and parts[1] == id:
			var place := String(Data.scenes.get(parts[4], {}).get("name", parts[4]))
			return "first met in %s, on day %s (%s)" % [parts[2], parts[3], place]
	return ""
