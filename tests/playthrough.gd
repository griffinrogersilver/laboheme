extends RefCounted
## Day 174: a bot that plays a life's stories the way a player would, to find dead ends and slow
## stretches. Each day it tops up its needs (survival is the balance simulator's job), then tries
## to meet the current step's conditions with the game's own actions: story actions wherever they
## are, talking to people, travelling through the clock, the career's ordinary work, and the
## first option at every decision. Anything it can only meet by forcing a counter is a dead end.

const Plots := preload("res://scripts/systems/plots.gd")
const SkillGates := preload("res://scripts/systems/skill_gates.gd")
const Economy := preload("res://scripts/systems/economy.gd")
const SPECIALS := {"chapter": "write_chapter", "novel": "finish_novel"}

const MAX_DAYS := 160
const SLOW_DAYS := 30   # a single step that takes longer than this is reported as slow


static func run(char_id: String) -> Dictionary:
	Game.new_game(char_id, {})
	Game.ui_lock = 0
	var report := {"character": char_id, "plots": {}, "dead_ends": [], "slow": [], "unfinished": []}
	var mine: Array = []
	for pid in Game.plot_state:
		var who: String = String(Data.plots[pid].get("character", ""))
		if who == char_id:
			mine.append(pid)
	var step_started := {}
	for day in MAX_DAYS:
		for k in Game.needs:
			Game.needs[k] = 80.0
		for attempt in 6:
			Plots.check()
			Game.ui_lock = 0
			for pending in Plots.pending_choices():
				var st: Dictionary = pending[1]
				Plots.choose(pending[0], st["id"], _first_open(st["choices"]))
				Game.ui_lock = 0
			var pid := _current_plot(mine)
			if pid == "":
				break
			var step := Plots.current_step(pid)
			var key: String = pid + "/" + String(step.get("id", ""))
			if not step_started.has(key):
				step_started[key] = day
			elif day - int(step_started[key]) > SLOW_DAYS:
				if not report["slow"].has(key):
					report["slow"].append(key)
				_force_all(step)   # move on, so the rest of the story is still tested
				continue
			for c in step.get("conditions", []):
				# Day 184: stop when the step moves on mid-way, or the old step's story actions
				# (no longer offered) look like dead ends.
				if Plots.current_step(pid).get("id", "") != step.get("id", ""):
					break
				if not Plots._cond_ok(pid, c):
					_try(c, report, key)
		for pid in mine:
			if Game.plot_state[pid].get("done", false) and not report["plots"].has(pid):
				report["plots"][pid] = day
		if _current_plot(mine) == "":
			break
		Game.skip_days(1)
	for pid in mine:
		if not report["plots"].has(pid):
			report["unfinished"].append(pid)
	return report


## The first unfinished story of this life whose turn has come (a later chapter waits for its first).
static func _current_plot(mine: Array) -> String:
	for pid in mine:
		if Game.plot_state[pid].get("done", false):
			continue
		var after: String = String(Data.plots[pid].get("after", ""))
		if after != "" and not Game.plot_state.get(after, {}).get("done", false):
			continue
		return pid
	return ""


static func _try(c: Dictionary, report: Dictionary, where: String) -> void:
	match c.get("type", ""):
		"counter":
			var key: String = c["key"]
			if key.begins_with("sell") or key == "earned":
				if not _sell():
					_work()
			elif key.begins_with("submit:"):
				_do_special("enter_exhibition", key.substr(7))
			elif key == "novel" and Game.chapters.size() < 8:
				_do_special("write_chapter", "")   # day 194: a novel needs a full draft first
			elif key == "chapter" and Game.chapters.size() >= 8:
				_do_special("finish_novel", "")   # day 184: the draft is full; a player finishes it
			elif SPECIALS.has(key):
				_do_special(SPECIALS[key], "")
			elif key.begins_with("talk:"):
				Game.talk_to(key.substr(5))
			elif key.begins_with("visit_scene:") or key.begins_with("visit:"):
				Game.bump(key)   # walking there is the world's job; the scene itself is validated
			elif not _do_action_for(key):
				Game.bump(key, int(c.get("delta", 1)))
				var tag := where + " " + key
				if not report["dead_ends"].has(tag):
					report["dead_ends"].append(tag)
		"era":
			Game.travel_to_era(c["era"])
		"rep":   # day 184: chase reputation the way a player would: the actions that bring it
			if not _best_for("rep"):
				_work()
		"money":   # day 184: sell what you have, or work
			if not _sell():
				_work()
		"rank":   # day 189: a promotion may wait on a skill; practise it, else work
			var ranks: Array = Data.career(Game.career_id).get("ranks", [])
			var did := false
			if Game.career_rank < ranks.size():
				var need: Dictionary = ranks[Game.career_rank].get("skills", {})
				for sk in need:
					if Game.skill_level(sk) < int(need[sk]):
						did = _practise(sk)
						break
			if not did:
				_work()
		"skill":   # day 182: train the skill the way a player would
			if not _practise(c["skill"]):
				_work()
		"rel":
			Game.talk_to(c["npc"])
		"days", "total":
			pass
		"any":
			_try(c["of"][0], report, where)
		"all":
			for sub in c["of"]:
				_try(sub, report, where)
		"collection":
			_do_special("buy_cheap_art", "")
			_do_special("patron_buy", "")
		"flag":
			if not String(c["flag"]).begins_with("chose:"):
				_do_action_setting(c["flag"])
		_:
			_work()


## Does the story action (or any action counting towards `key`) and returns true if one exists.
static func _do_action_for(key: String) -> bool:
	var want := key.substr(7) if key.begins_with("action:") else ""
	for loc in Data.locations:
		for a in Game.actions_at(loc):
			# Day 184: "create:poem" wants a poem, not whatever is made first.
			var kind := key.substr(7) if key.begins_with("create:") else ""
			var hit: bool = (want != "" and a.get("id", "") == want) or a.get("counter", "") == key \
				or (key.begins_with("create") and a.has("produce") and (kind == "" or String(a["produce"].get("type", "")) == kind))
			if hit and a.get("unlock", false) and Game.action_blocker(a) != "":
				continue   # day 187: a skill unlock you don't have yet isn't an option, as for a player
			if hit:
				_perform(a)
				return true
	return false


static func _sell() -> bool:
	for loc in Data.locations:
		var here: Array = Economy.sellable_here(loc)
		if not here.is_empty():
			Economy.sell_work(int(here[0]), loc)
			Game.ui_lock = 0
			return true
	return false


static func _do_special(special: String, item: String) -> void:
	for loc in Data.locations:
		for a in Game.actions_at(loc):
			if a.get("special", "") == special or a.get("id", "") == special:
				if item == "" or a.get("item", "") == item:
					_perform(a)
					return


static func _do_action_setting(flag: String) -> void:
	for loc in Data.locations:
		for a in Game.actions_at(loc):
			if a.get("set_flags", []).has(flag):
				_perform(a)
				return


## The career's ordinary work: whatever makes things, earns or teaches, wherever it's offered.
static func _work() -> void:
	# Day 182: real work first (things that make or sell something), then anything that trains;
	# otherwise the practice actions at home, which come first in the list, crowd the work out.
	var done := 0
	var away := _unreachable_locations()
	for pass_ in 2:
		for loc in Data.locations:
			if away.has(loc):
				continue   # day 204: a player can only work where they can get to
			for a in Game.actions_at(loc):
				if done >= 3:
					return
				var makes: bool = a.has("produce") or String(a.get("id", "")).contains("sell")
				if (pass_ == 0 and makes) or (pass_ == 1 and not makes and a.has("xp")):
					if Game.action_blocker(a) == "":
						Game.do_action(a)
						Game.ui_lock = 0
						done += 1


static func _perform(a: Dictionary) -> void:
	var why := Game.action_blocker(a)
	if why != "":
		var eras: Array = a.get("requires", {}).get("eras", [])
		if not eras.is_empty() and not eras.has(Game.era_id):
			Game.travel_to_era(eras[0])
		else:
			Game.money += 100.0   # the bot isn't testing money here
			for k in Game.needs:
				Game.needs[k] = 90.0
	if Game.action_blocker(a) == "":
		Game.do_action(a)
		Game.ui_lock = 0


static func _force_all(step: Dictionary) -> void:
	for c in step.get("conditions", []):
		match c.get("type", ""):
			"counter":
				Game.bump(c["key"], int(c.get("delta", 1)))
			"rep":
				Game.reputation = maxf(Game.reputation, float(c["value"]))
			"skill":
				while Game.skill_level(c["skill"]) < int(c["level"]):
					Game.add_skill_xp(c["skill"], 200)
			"money":
				Game.money = maxf(Game.money, float(c["amount"]))
			"rel":
				Game.relationships[c["npc"]] = int(c["value"])
			"rank":
				Game.career_rank = maxi(Game.career_rank, int(c["rank"]))
			"flag":
				if not String(c["flag"]).begins_with("chose:"):
					Game.set_flag(c["flag"])
			"best":
				Game.bump("best:" + c["work"], int(c["min"]))
			"era":
				Game.travel_to_era(c["era"])
			"any":
				_force_all({"conditions": [c["of"][0]]})
			"collection":
				for i in int(c["count"]):
					Game.collection.append({"id": "bot_%d" % i})


## Day 182: the first option the bot is allowed to take (skill-locked ones may be closed).
static func _first_open(choices: Array) -> String:
	for c in choices:
		if SkillGates.choice_open(c):
			return c["id"]
	return choices[0]["id"]


## Does the best available action that trains `skill`; false if none can be done here and now.
static func _practise(skill: String) -> bool:
	var best: Dictionary = {}
	for loc in Data.locations:
		for a in Game.actions_at(loc):
			if int(a.get("xp", {}).get(skill, 0)) <= int(best.get("xp", {}).get(skill, 0)):
				continue
			if Game.action_blocker(a) != "":
				continue
			best = a
	if best.is_empty():
		return false
	for i in 3:
		_perform(best)
	return true


## Day 184: does the available action with the most of `field` (e.g. "rep") three times.
static func _best_for(field: String) -> bool:
	var best: Dictionary = {}
	for loc in Data.locations:
		for a in Game.actions_at(loc):
			if float(a.get(field, 0.0)) <= float(best.get(field, 0.0)):
				continue
			if Game.action_blocker(a) != "":
				continue
			best = a
	if best.is_empty():
		return false
	for i in 3:
		_perform(best)
	return true


## Day 204: locations in places this life can't reach right now (another life's village,
## another era's hotel). The bot stays out of them, as a player would have to.
static func _unreachable_locations() -> Dictionary:
	var ST = load("res://scripts/systems/scene_travel.gd")
	var out := {}
	for sid in Data.scenes:
		var sc: Dictionary = Data.scenes[sid]
		if not sc.has("reach") or ST.reachable(sid):
			continue
		for k in sc.get("slots", {}):
			out[String(sc["slots"][k])] = true
	return out
