extends RefCounted
## Actions, careers and promotion. Every action is plain data (data/locations.json and
## data/careers/*.json); this script interprets it.
##
## Action fields:
##   id, label, location | locations, minutes, cost (₣, scaled by era prices)
##   needs {need: delta}, xp {skill: n}, career_xp, rep
##   produce {type, skill, base_value, bonus}       → creates a work you can sell
##   earn {base, per_level, skill}                  → immediate wages / tips
##   special "sleep" | "nap" | "sleep_rough" | "upgrade_home" | "buy_stock" | "run_stall" |
##           "buy_cheap_art" | "commission" | "host_salon" | "fund_artist" |
##           "write_chapter" | "finish_novel" | "travel" | "buy_furniture" (item) | "enter_exhibition" (item) | "deliver_commission" (item) | "lend_exhibition" (item) | "opening_stall" (item) | "vernissage"
##   requires {rank, money, flag, not_flag, eras, home, homeless, stock, chapters, chapters_below,
##             collection, skill{}}
##   counter "key"  (extra counter bumped for plots), text (shown afterwards)
##   consume_work "type", requires.works {type: n}
##   once (only once per game), set_flags [..], story {title, body}  (used by plot actions)

const Nature = preload("res://scripts/systems/nature.gd")
const Dreams = preload("res://scripts/systems/dreams.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Leveling = preload("res://scripts/systems/leveling.gd")
const TimeSys = preload("res://scripts/systems/time_system.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const ActionProviders = preload("res://scripts/systems/action_providers.gd")
const SkillGates = preload("res://scripts/systems/skill_gates.gd")
const Making = preload("res://scripts/systems/making.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")


static func rank_threshold(career_id: String, rank: int) -> int:
	var ranks: Array = Data.career(career_id).get("ranks", [])
	if rank < 1 or ranks.is_empty():
		return 0
	return int(ranks[mini(rank, ranks.size()) - 1].get("xp", 0))


static func is_evolved() -> bool:
	var ev: Dictionary = Data.career(Game.career_id).get("evolves", {})
	if ev.is_empty():
		return false
	return Game.career_rank >= int(ev.get("rank", 99)) or ev.get("eras", []).has(Game.era_id)


static func display_name() -> String:
	var c := Data.career(Game.career_id)
	if is_evolved():
		return c["evolves"].get("name", c.get("name", ""))
	return c.get("name", Game.career_id)


static func title() -> String:
	var c := Data.career(Game.career_id)
	var ranks: Array = c.get("ranks", [])
	if ranks.is_empty():
		return ""
	var r: Dictionary = ranks[clampi(Game.career_rank, 1, ranks.size()) - 1]
	if is_evolved() and r.has("evolved_title"):
		return r["evolved_title"]
	return r.get("title", "")


static func add_xp(xp: int) -> void:
	Game.career_xp += xp
	var c := Data.career(Game.career_id)
	var ranks: Array = c.get("ranks", [])
	var was_evolved := is_evolved()
	while Game.career_rank < ranks.size() and Game.career_xp >= int(ranks[Game.career_rank].get("xp", 0)) \
			and promotion_blocker() == "":
		Game.career_rank += 1
		Game.reputation = minf(100.0, Game.reputation + 2.0)
		Game.bump("promotion")
		Audio.play_sfx("levelup")
		var r: Dictionary = ranks[Game.career_rank - 1]
		Game.log_event("Became %s." % title())
		Events.story_card.emit("Promotion — %s" % title(), r.get("text", "Your standing in Paris rises."))
	# Day 189: say once per rank when only skills stand between you and a promotion.
	if promotion_waiting() and not Game.has_flag("promo_wait:%d" % Game.career_rank):
		Game.set_flag("promo_wait:%d" % Game.career_rank)
		Events.toast.emit("You've earned a promotion, but it needs %s." % promotion_blocker())
	if not was_evolved and is_evolved():
		var ev: Dictionary = c.get("evolves", {})
		Events.story_card.emit("You are now a %s" % ev.get("name", ""), ev.get("text", ""))


## Day 189: Sims-style promotions. Each rank can need skills ("skills": {"painting": 4,
## "charm": 2}); with the experience but not the skills, the promotion waits. Returns what's
## missing for the next rank ("Charm 2 (you: 1)"), or "" when nothing is.
static func promotion_blocker() -> String:
	var ranks: Array = Data.career(Game.career_id).get("ranks", [])
	if Game.career_rank >= ranks.size():
		return ""
	return SkillGates.missing(ranks[Game.career_rank].get("skills", {}))


## True when the experience for the next rank is there and only skills hold it back.
static func promotion_waiting() -> bool:
	var ranks: Array = Data.career(Game.career_id).get("ranks", [])
	if Game.career_rank >= ranks.size():
		return false
	return Game.career_xp >= int(ranks[Game.career_rank].get("xp", 0)) and promotion_blocker() != ""


static func rank_progress() -> float:
	var ranks: Array = Data.career(Game.career_id).get("ranks", [])
	if Game.career_rank >= ranks.size():
		return 1.0
	var a := rank_threshold(Game.career_id, Game.career_rank)
	var b := rank_threshold(Game.career_id, Game.career_rank + 1)
	return clampf(float(Game.career_xp - a) / float(maxi(1, b - a)), 0.0, 1.0)


static func _at(a: Dictionary, loc_id: String) -> bool:
	if a.get("location", "") == loc_id:
		return true
	return a.get("locations", []).has(loc_id)


static func actions_at(loc_id: String) -> Array:
	var out := []
	var loc: Dictionary = Data.locations.get(loc_id, {})
	for a in loc.get("actions", []):
		var copy: Dictionary = a.duplicate(true)
		copy["location"] = loc_id
		out.append(copy)
	var c := Data.career(Game.career_id)
	for a in c.get("actions", []):
		if _at(a, loc_id):
			var copy2: Dictionary = a.duplicate(true)
			copy2["career"] = Game.career_id
			copy2["location"] = loc_id
			out.append(copy2)
	# Exhibitions, commissions, apprentices… (see action_providers.gd).
	out.append_array(ActionProviders.actions_at(loc_id))
	# Furniture for sale at home, one action per item not yet owned.
	if loc_id == "home":
		for fid in Data.furniture_order:
			if Game.furniture.has(fid):
				continue
			var f: Dictionary = Data.furniture[fid]
			out.append({"id": "buy_" + fid, "label": "Buy: %s" % f["name"], "location": "home", "minutes": 30,
				"cost": float(f["cost"]), "special": "buy_furniture", "item": fid, "requires": {"home": true},
				"hint": f.get("description", "")})
	# Story actions offered by the current step of each active plot.
	for pid in Game.plot_state:
		var step: Dictionary = Plots.current_step(pid)
		for a in step.get("actions", []):
			if _at(a, loc_id):
				var copy3: Dictionary = a.duplicate(true)
				copy3["plot"] = pid
				copy3["location"] = loc_id
				out.append(copy3)
	return out


static func cost_of(a: Dictionary) -> float:
	if HowHard.is_free(a):
		return 0.0   # day 250: a new face gets the first one on the house
	var c := float(a.get("cost", 0.0)) * Economy.price_mult()
	if a.get("id", "") == "cook":
		c *= 1.0 - minf(0.9, Economy.furniture_effect("cook_discount"))
	return c * Nature.by("cost", {"food": float(a.get("needs", {}).get("hunger", 0.0)) > 0.0})


static func action_blocker(a: Dictionary) -> String:
	var req: Dictionary = a.get("requires", {})
	if a.get("once", false) and Game.has_flag("done:" + a.get("id", "")):
		return "Done"
	if cost_of(a) > Game.money + 0.001:
		return "Costs %s ₣" % Economy.fmt(cost_of(a))
	if req.has("rank") and Game.career_rank < int(req["rank"]):
		return "Needs career rank %d" % int(req["rank"])
	if req.has("money") and Game.money < float(req["money"]):
		return "Needs %s ₣" % Economy.fmt(float(req["money"]))
	if req.has("flag") and not Game.has_flag(req["flag"]):
		return req.get("flag_hint", "Not yet available")
	if req.has("not_flag") and Game.has_flag(req["not_flag"]):
		return "Already done"
	if req.has("eras") and not req["eras"].has(Game.era_id):
		return "Not in this era"
	if req.get("home", false) and Game.home_level <= 0:
		return "You have no home"
	if req.get("homeless", false) and Game.home_level > 0:
		return "You have a bed at home"
	if req.has("stock") and Game.stock < int(req["stock"]):
		return "No stock to sell"
	if req.has("chapters") and Game.chapters.size() < int(req["chapters"]):
		return "Need %d chapters (have %d)" % [int(req["chapters"]), Game.chapters.size()]
	if req.has("chapters_below") and Game.chapters.size() >= int(req["chapters_below"]):
		return "Draft complete — finish the novel"
	if req.has("collection") and Game.collection.size() < int(req["collection"]):
		return "Your collection is empty"
	var need_works: Dictionary = req.get("works", {})
	for t in need_works:
		if _count_works(t) < int(need_works[t]):
			return "Needs %d unsold %s(s)" % [int(need_works[t]), t]
	var sk: Dictionary = req.get("skill", {})
	for s in sk:
		if Game.skill_level(s) < int(sk[s]):
			return "Needs %s level %d" % [Data.skills.get(s, {}).get("name", s), int(sk[s])]
	if a.get("special", "") == "vernissage":
		if Game.count("fund_artist") < 1:
			return "Fund an artist first"
		if Game.counters.has("vernissage_day") and Game.day - Game.count("vernissage_day") < 7:
			return "Next vernissage from day %d" % (Game.count("vernissage_day") + 7)
	var pb := ActionProviders.blocker(a)
	if pb != "":
		return pb
	if a.get("special", "") == "buy_furniture" and Game.furniture.size() >= Economy.furniture_slots():
		return "No room (%d/%d) — move somewhere bigger" % [Game.furniture.size(), Economy.furniture_slots()]
	if a.get("special", "") == "upgrade_home" and Economy.upgrade_cost() < 0.0:
		return "Finest lodgings already"
	if a.get("special", "") == "upgrade_home" and Game.money < Economy.upgrade_cost():
		return "Costs %s ₣" % Economy.fmt(Economy.upgrade_cost())
	var wx := Weather.blocks(a)
	if wx != "":
		return wx
	# Creative work needs at least a little energy.
	if a.has("produce") and Game.needs["energy"] < 8.0:
		return "Too exhausted to create"
	return ""


static func _count_works(t: String) -> int:
	var n := 0
	for w in Game.works:
		if w["type"] == t:
			n += 1
	return n


## Removes the lowest-quality unsold work of a type (used by trades in stories).
static func _consume_work(t: String) -> void:
	var idx := -1
	var low := 999
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if w["type"] == t and int(w["quality"]) < low:
			low = int(w["quality"])
			idx = i
	if idx >= 0:
		load("res://scripts/systems/legacy.gd").leave(Game.works[idx], "story")   # day 241
		Game.works.remove_at(idx)


## Day 250: how long it takes you: some people paint faster than others.
static func minutes_of(a: Dictionary) -> int:
	return int(round(int(a.get("minutes", 0)) * Nature.by("minutes", {"kind": Making.makes(a)}) / 5.0)) * 5 if int(a.get("minutes", 0)) > 0 and Making.makes(a) != "" else int(a.get("minutes", 0))


static func describe(a: Dictionary) -> String:
	var parts := []
	var mins := minutes_of(a)
	if a.get("special", "") == "sleep":
		parts.append("until morning")
	elif mins > 0:
		parts.append("%dh%02d" % [mins / 60, mins % 60] if mins >= 60 else "%dm" % mins)
	var c := cost_of(a)
	if HowHard.is_free(a):
		parts.append("free, the first time")
	if c > 0.0:
		parts.append("%s ₣" % Economy.fmt(c))
	if a.get("special", "") == "upgrade_home" and Economy.upgrade_cost() > 0.0:
		parts.append("%s ₣" % Economy.fmt(Economy.upgrade_cost()))
	return ", ".join(PackedStringArray(parts))


static func perform(a: Dictionary) -> void:
	var blocker := action_blocker(a)
	if blocker != "":
		Events.toast.emit(blocker)
		return
	var cost := cost_of(a)
	if cost > 0.0:
		Game.money -= cost
	if HowHard.is_free(a):
		HowHard.used("supper")
		Events.toast.emit("The first supper's on the house. After this it's %s ₣." % Economy.fmt(cost_of(a)))
	var special: String = a.get("special", "")
	var minutes := minutes_of(a)
	var message: String = a.get("text", "")
	# Day 240: how the thing is to be made, if this action makes one (systems/making.gd).
	var plan: Dictionary = a.get("plan", {}) if a.has("plan") else Making.plan_default(a)

	# Actions owned by another system (exhibitions, commissions, apprentices…).
	if ActionProviders.handles(a):
		message = ActionProviders.perform(a)

	match special:
		"sleep":
			Needs.sleep(maxi(60, TimeSys.minutes_until_morning()), Economy.sleep_quality())
			Events.slept.emit.call_deferred()      # day 250: the page at bedtime
			message = "You sleep in your %s." % Economy.home_name().to_lower()
			var dream := Dreams.tonight()   # day 216
			if dream != "":
				message += " " + dream
		"nap":
			Needs.sleep(minutes, Economy.sleep_quality())
			minutes = 0
		"sleep_rough":
			Needs.sleep(maxi(60, TimeSys.minutes_until_morning()), 0.55)
			Game.change_need("health", -4.0)
			Game.bump("slept_rough")
			minutes = 0
		"upgrade_home":
			if Economy.upgrade_cost() < 0.0:   # day 174: already in the best rooms
				return
			var uc := Economy.upgrade_cost()
			Game.money -= uc
			Game.home_level += 1
			Game.bump("home_upgrade")
			message = "You move into a %s. Weekly rent is now %s ₣." % [Economy.home_name().to_lower(), Economy.fmt(Economy.weekly_rent())]
			Game.log_event("Moved into a %s." % Economy.home_name().to_lower())
		"buy_furniture":
			var fid: String = a.get("item", "")
			Game.furniture.append(fid)
			Game.bump("furniture")
			message = "The %s is carried up the stairs. %s" % [Data.furniture[fid]["name"].to_lower(), Data.furniture[fid].get("description", "")]
			Game.log_event("Bought a %s." % Data.furniture[fid]["name"].to_lower())
		"buy_stock":
			Game.stock += 10
			message = "You buy ten crates of goods. Stock: %d." % Game.stock
		"run_stall":
			var units := mini(Game.stock, 3 + Game.skill_level("commerce"))
			Game.stock -= units
			var unit_price := Economy.INCOME_SCALE * 3.2 * Economy.price_mult() * (1.0 + Game.skill_level("commerce") * 0.12 + Game.career_rank * 0.06)
			Game.advance_time(minutes)
			minutes = 0
			Game.add_money(units * unit_price, "from %d sales at your stall" % units)
			Game.bump("stall_sales", units)
		"buy_cheap_art":
			var price := cost
			var artists: Array = Data.era(Game.era_id).get("struggling_artists", ["an unknown painter"])
			var artist: String = artists[randi() % artists.size()]
			var hidden := price * randf_range(0.6, 2.0) * (1.0 + Game.skill_level("commerce") * 0.1)
			var bought := Economy._title_for("collected")   # day 249: they were all called "Canvas from the café"
			Game.collection.append({"title": bought, "artist": artist, "value": snappedf(hidden * Nature.by("bought"), 0.5), "bought": price})
			Game.bump("collect")
			message = "You buy “%s” from %s for %s ₣. Is it any good? Time will tell." % [bought, artist, Economy.fmt(price)]
		"commission":
			var artists2: Array = Data.era(Game.era_id).get("struggling_artists", ["an unknown painter"])
			var artist2: String = artists2[randi() % artists2.size()]
			var val := cost * randf_range(0.9, 1.7) * (1.0 + Game.career_rank * 0.06)
			Game.collection.append({"title": Economy._title_for("commissioned"), "artist": artist2, "value": snappedf(val * Nature.by("bought"), 0.5), "bought": cost})
			Game.bump("commission")
			message = "You commission a portrait from %s: “%s”." % [artist2, Game.collection[-1]["title"]]
		"host_salon":
			for n in Data.npcs_in_era(Game.era_id):
				if n.get("salon", false):
					Game.relationships[n["id"]] = clampi(Game.relationship(n["id"]) + 8, -100, 100)
			Game.bump("salon")
		"fund_artist":
			Game.bump("fund_artist")
		"vernissage":
			# Day 57: an opening for your protégé. Guests buy; the patron takes the usual third.
			Game.counters["vernissage_day"] = Game.day
			Game.bump("vernissage")
			var artists: Array = Data.era(Game.era_id).get("struggling_artists", ["your protégé"])
			var who: String = artists.pick_random()
			var sold := randi_range(1, 2 + Game.skill_level("charm") / 3)
			var cut := sold * 18.0 * Economy.price_mult() * (1.0 + Game.skill_level("commerce") * 0.1) / 3.0
			Game.add_money(cut, "your third of %d sales at the vernissage" % sold)
			Game.bump("earned", int(cut))
			message = "Your vernissage for %s fills the gallery. %d canvases sell, and the critics come for the wine and stay for the paintings." % [who, sold]
		"write_chapter":
			Game.advance_time(minutes)
			minutes = 0
			var fx: Dictionary = Making.effects(plan)
			var cq := (12.0 + Game.skill_level("prose") * 8.0 + Game.career_rank * 1.5 + float(fx["bonus"]) + float(Nature.quality("chapter", plan)[0])) * Needs.work_multiplier() + randf_range(-float(fx["spread"]), float(fx["spread"]))
			Game.chapters.append(clampf(cq, 1.0, 100.0))
			Making.remember_chapter(plan)
			Game.bump("chapter")
			message = "You finish a chapter (%d of 8)." % Game.chapters.size()
		"finish_novel":
			Game.advance_time(minutes)
			minutes = 0
			var total := 0.0
			for q in Game.chapters:
				total += float(q)
			var avg := total / maxi(1, Game.chapters.size())
			Game.chapters.clear()
			var w := Economy.create_work("manuscript", "prose", 150.0, avg - 40.0, Making.novel_plan(plan))
			Game.bump("novel")
			message = "You write THE END on “%s”. It is %s." % [w["title"], Economy.quality_word(w["quality"])]

	if minutes > 0:
		Game.advance_time(minutes)
	if a.has("consume_work"):
		_consume_work(a["consume_work"])

	var needs: Dictionary = a.get("needs", {})
	for k in needs:
		var d := float(needs[k])
		Game.change_need(k, d * (Nature.by("gain", {"need": k}) if d > 0.0 else (Nature.by("effort", {"kind": Making.makes(a)}) if k == "energy" else 1.0)))
	if String(a.get("id", "")) == "wine":
		Game.change_need("health", Nature.plus("wine"))

	if a.has("produce"):
		var p: Dictionary = a["produce"]
		var w2 := Economy.create_work(p["type"], p.get("skill", "painting"), float(p.get("base_value", 30.0)), _era_bonus(p), plan)
		message = "You create “%s” — %s (quality %d)." % [w2["title"], Economy.quality_word(w2["quality"]), w2["quality"]]

	if a.has("earn"):
		var e: Dictionary = a["earn"]
		var amt := Economy.INCOME_SCALE * (float(e.get("base", 0.0)) + float(e.get("per_level", 0.0)) * Game.skill_level(e.get("skill", "charm"))) \
			* Economy.price_mult() * (0.7 + Needs.mood() / 300.0) * randf_range(0.8, 1.2)
		if is_evolved():
			amt *= float(Data.career(Game.career_id).get("evolves", {}).get("earn_mult", 1.0))
		amt *= (1.0 + (Game.career_rank - 1) * 0.12) * Nature.by("earn")
		Game.add_money(amt, a.get("earn_label", ""))
		Game.bump("earned", int(amt))

	var xp: Dictionary = a.get("xp", {})
	for s in xp:
		Game.add_skill_xp(s, int(xp[s]))
	if (a.has("career") or a.has("plot")) and int(a.get("career_xp", 0)) > 0:
		add_xp(int(a["career_xp"]))
	if a.has("rep"):
		Game.reputation = clampf(Game.reputation + float(a["rep"]) * (Nature.by("rep") if float(a["rep"]) > 0.0 else 1.0), 0.0, 100.0)

	Game.bump("action:" + a.get("id", "?"))
	Game.bump("visit:" + a.get("location", "?"))
	if a.has("counter"):
		Game.bump(a["counter"])
	if a.get("once", false):
		Game.set_flag("done:" + a.get("id", ""))
	for f in a.get("set_flags", []):
		Game.set_flag(f)
	if a.has("story"):
		var st: Dictionary = a["story"]
		Events.story_card.emit(st.get("title", ""), st.get("body", ""))
	if message != "":
		Events.toast.emit(message)


static func _era_bonus(p: Dictionary) -> float:
	var bonus := float(p.get("bonus", 0.0))
	var eb: Dictionary = p.get("era_bonus", {})
	return bonus + float(eb.get(Game.era_id, 0.0))


## Journal section (see scripts/ui/journal_sections.gd): career-specific progress.
static func journal_section() -> String:
	match Game.career_id:
		"writer":
			return "Novel in progress: %d/8 chapters" % Game.chapters.size()
		"vendor":
			return "Stock: %d crates" % Game.stock
	return ""
