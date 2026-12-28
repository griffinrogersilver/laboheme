extends RefCounted
## Quest engine. A plot is an ordered list of steps; each step has conditions, rewards,
## an intro shown when it begins and an outro shown when it completes.
##
## Condition types:
##   counter {key, delta}   counter rose by `delta` since the step began
##   total   {key, value}   counter is at least `value` overall
##   skill {skill, level}   rank {rank}   money {amount}   rep {value}
##   rel {npc, value}       era {era}     best {work, min}  flag {flag}
##   days {value}           days elapsed since the step began
##   home {level}           collection {count}     any {of: [conditions]}   all {of: [conditions]}
##   need_below {need, value}  (day 39, used by the guide)
const SkillGates = preload("res://scripts/systems/skill_gates.gd")

const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Gallery = preload("res://scripts/systems/gallery.gd")

static var _checking := false


static func active_plot_ids() -> Array:
	var out := []
	for pid in Data.plot_order:
		var p: Dictionary = Data.plots[pid]
		var who: String = p.get("character", "any")
		if p.get("exclude_characters", []).has(Game.character_id):
			continue
		if who == Game.character_id or who == "any":
			out.append(pid)
	return out


static func init_for_character() -> void:
	Game.plot_state = {}
	for pid in active_plot_ids():
		Game.plot_state[pid] = {"step": 0, "base": Game.counters.duplicate(), "base_day": Game.day, "done": false}


## Step text that may vary by calling: `<key>_by_career` overrides `<key>` for your career.
static func text(step: Dictionary, key: String) -> String:
	# Day 152: earlier choices change later text ("intro_if": [{"flag": "pid:choice", "text": ...}]).
	for v in step.get(key + "_if", []):
		if Game.has_flag(String(v.get("flag", ""))):
			return String(v.get("text", ""))
	var by: Dictionary = step.get(key + "_by_career", {})
	if by.has(Game.career_id):
		return by[Game.career_id]
	return step.get(key, "")


static func current_step(pid: String) -> Dictionary:
	var st: Dictionary = Game.plot_state.get(pid, {})
	if st.is_empty() or st.get("done", false):
		return {}
	var steps: Array = Data.plots[pid].get("steps", [])
	var i := int(st.get("step", 0))
	if i >= steps.size():
		return {}
	return steps[i]


## Show the opening of the character's own story, then the game's own plot.
## Day 250: a life opens with its own story; the one that belongs to everybody is told a few days on (main.gd).
static func announce_current(which: String = "mine") -> void:
	var ordered := []
	for pid in Game.plot_state:
		if Data.plots[pid].get("character", "any") == Game.character_id and which != "shared":
			ordered.push_front(pid)
		elif Data.plots[pid].get("announce_at_start", false) and which != "mine":
			ordered.append(pid)
	for pid in ordered:
		if String(Data.plots[pid].get("after", "")) != "":
			continue   # day 238: a later chapter is announced when the first one ends, not before it begins
		var step := current_step(pid)
		if not step.is_empty():
			Events.story_card.emit(Data.plots[pid]["title"] + " — " + step.get("title", ""), text(step, "intro"))
			if not step.get("choices", []).is_empty():
				Events.story_choice.emit(pid, step["id"])


static func check() -> void:
	if _checking:
		return
	_checking = true
	for pid in Game.plot_state.keys():
		var guard := 0
		while guard < 10:
			guard += 1
			var step := current_step(pid)
			if step.is_empty() or not _satisfied(pid, step):
				break
			_complete_step(pid, step)
	_checking = false


static func _satisfied(pid: String, step: Dictionary) -> bool:
	for c in step.get("conditions", []):
		if not _cond_ok(pid, c):
			return false
	return true


static func _cond_ok(pid: String, c: Dictionary) -> bool:
	var st: Dictionary = Game.plot_state[pid]
	return cond_met(c, st.get("base", {}), int(st.get("base_day", Game.day)))


## Evaluates one condition. `base` holds counter values at the start of a story step, so
## "counter" conditions measure progress since then; with an empty base they count all-time.
## Shared by stories and memoirs (day 36).
static func cond_met(c: Dictionary, base: Dictionary = {}, base_day: int = -1) -> bool:
	match c.get("type", ""):
		"counter":
			return Game.count(c["key"]) - int(base.get(c["key"], 0)) >= int(c.get("delta", 1))
		"total":
			return Game.count(c["key"]) >= int(c.get("value", 1))
		"skill":
			return Game.skill_level(c["skill"]) >= int(c["level"])
		"rank":
			return Game.career_rank >= int(c["rank"])
		"money":
			return Game.money >= float(c["amount"])
		"rep":
			return Game.reputation >= float(c["value"])
		"rel":
			return Game.relationship(c["npc"]) >= int(c["value"])
		"era":
			return Game.era_id == c["era"]
		"best":
			return Game.count("best:" + c["work"]) >= int(c["min"])
		"flag":
			return Game.has_flag(c["flag"])
		"days":
			return Game.day - (Game.day if base_day < 0 else base_day) >= int(c["value"])
		"home":
			return Game.home_level >= int(c["level"])
		"collection":
			return Game.collection.size() >= int(c["count"])
		"need_below":
			return float(Game.needs.get(c["need"], 100.0)) < float(c["value"])
		"any":
			for sub in c.get("of", []):
				if cond_met(sub, base, base_day):
					return true
			return false
		"all":
			for sub in c.get("of", []):
				if not cond_met(sub, base, base_day):
					return false
			return true
	push_warning("Unknown condition: %s" % str(c))
	return false


## Short progress text for one condition, used by the journal.
static func cond_progress(pid: String, c: Dictionary) -> String:
	var ok := _cond_ok(pid, c)
	var mark := "[x]" if ok else "[ ]"
	var st: Dictionary = Game.plot_state[pid]
	var base: Dictionary = st.get("base", {})
	var label: String = c.get("label", "")
	if label == "":
		label = _auto_label(c)
	var extra := ""
	match c.get("type", ""):
		"counter":
			extra = " (%d/%d)" % [mini(Game.count(c["key"]) - int(base.get(c["key"], 0)), int(c.get("delta", 1))), int(c.get("delta", 1))]
		"total":
			extra = " (%d/%d)" % [mini(Game.count(c["key"]), int(c.get("value", 1))), int(c.get("value", 1))]
		"rel":
			extra = " (%d/%d)" % [Game.relationship(c["npc"]), int(c["value"])]
		"days":
			extra = " (%d/%d)" % [mini(Game.day - int(st.get("base_day", Game.day)), int(c["value"])), int(c["value"])]
		"skill":
			extra = " (you: %d)" % Game.skill_level(c["skill"])
	return "%s %s%s" % [mark, label, extra]


static func _auto_label(c: Dictionary) -> String:
	match c.get("type", ""):
		"skill":
			return "Reach %s level %d" % [Data.skills.get(c["skill"], {}).get("name", c["skill"]), int(c["level"])]
		"rank":
			return "Reach career rank %d" % int(c["rank"])
		"money":
			return "Have %d ₣" % int(c["amount"])
		"rep":
			return "Reputation %d" % int(c["value"])
		"rel":
			return "Friendship with %s" % Data.npcs.get(c["npc"], {}).get("name", c["npc"])
		"era":
			return "Be in %s" % Data.era(c["era"]).get("name", c["era"])
		"best":
			return "Create a %s of quality %d+" % [c["work"], int(c["min"])]
		"days":
			return "Let days pass"
		"home":
			return "Improve your lodgings"
		"collection":
			return "Own %d works of art" % int(c["count"])
	return str(c.get("key", c.get("type", "?")))


static func _complete_step(pid: String, step: Dictionary) -> void:
	var plot: Dictionary = Data.plots[pid]
	apply_rewards(step.get("rewards", {}))
	Game.bump("plot_step")
	Game.bump("step_done:%s:%s" % [pid, step.get("id", "")])   # day 175: places remember events
	Game.log_event("%s: %s" % [plot["title"], step.get("title", "")])

	var st: Dictionary = Game.plot_state[pid]
	st["step"] = int(st["step"]) + 1
	st["base"] = Game.counters.duplicate()
	st["base_day"] = Game.day
	var steps: Array = plot.get("steps", [])
	var body: String = text(step, "outro")
	if int(st["step"]) >= steps.size():
		st["done"] = true
		Game.bump("plot_done:" + pid)
		Gallery.on_plot_done(pid)   # day 206: a finished life opens its art
		load("res://scripts/systems/evenings.gd").on_plot_done(pid)   # day 247: and an evening from it
		Events.story_card.emit(plot["title"] + " — " + step.get("title", ""), body + "\n\n— " + plot.get("ending_title", "The End") + " —")
		_announce_later_chapters(pid)
	else:
		var nxt: Dictionary = steps[int(st["step"])]
		if body != "":
			body += "\n\n"
		body += "NEXT: " + nxt.get("title", "") + "\n" + text(nxt, "intro")
		Events.story_card.emit(plot["title"] + " — " + step.get("title", ""), body)
		if not nxt.get("choices", []).is_empty():
			Events.story_choice.emit(pid, nxt["id"])
	Events.plot_advanced.emit(pid, int(st["step"]))


static func apply_rewards(r: Dictionary) -> void:
	if r.has("money"):
		Game.money = maxf(0.0, Game.money + float(r["money"]))
	if r.has("rep"):
		Game.reputation = clampf(Game.reputation + float(r["rep"]), 0.0, 100.0)
	var xp: Dictionary = r.get("xp", {})
	for s in xp:
		Game.add_skill_xp(s, int(xp[s]))
	if r.has("career_xp"):
		Game.add_career_xp(int(r["career_xp"]))
	var nd: Dictionary = r.get("needs", {})
	for k in nd:
		Game.change_need(k, float(nd[k]))
	for f in r.get("flags", []):
		Game.set_flag(f)
	var rel: Dictionary = r.get("relationships", {})
	for npc in rel:
		Game.relationships[npc] = clampi(Game.relationship(npc) + int(rel[npc]), -100, 100)
	if r.has("work"):
		var w: Dictionary = r["work"].duplicate()
		w["era"] = Game.era_id
		w["day"] = Game.day
		Game.works.append(w)
	if r.get("clear_chapters", false):
		Game.chapters.clear()
	if r.has("unlock"):
		SaveLoad.add_unlock(r["unlock"])


## Story choices (day 33) ------------------------------------------------------------------------
## A step with "choices" completes when one is picked: each choice has id, label, text (the
## outcome), rewards and flags. Picking sets flag "<plot>:<choice id>" and "chose:<plot>:<step>".

static func choice_flag(pid: String, step_id: String) -> String:
	return "chose:%s:%s" % [pid, step_id]


static func pending_choices() -> Array:
	var out := []
	for pid in Game.plot_state:
		var step := current_step(pid)
		if not step.get("choices", []).is_empty() and not Game.has_flag(choice_flag(pid, step["id"])):
			out.append([pid, step])
	return out


static func choose(pid: String, step_id: String, choice_id: String) -> String:
	var step := current_step(pid)
	if step.get("id", "") != step_id:
		return ""
	for c in step.get("choices", []):
		if c["id"] == choice_id:
			if not SkillGates.choice_open(c):
				return ""   # day 182: a skill-locked option can't be taken yet
			apply_rewards(c.get("rewards", {}))
			Game.set_flag("%s:%s" % [pid, choice_id])
			Game.set_flag(choice_flag(pid, step_id))
			Game.bump("choice")
			Game.log_event("%s: chose “%s”." % [Data.plots[pid]["title"], c.get("label", choice_id)])
			var outcome: String = c.get("text", "")
			load("res://scripts/systems/table.gd").on_choice(pid, step_id, choice_id)   # day 243: they'll hear of it
			check()
			Events.stats_changed.emit()
			return outcome
	return ""


## If a current step scripts a line for this NPC, the NPC says that instead.
static func dialogue_override(npc_id: String) -> String:
	for pid in Game.plot_state:
		var step := current_step(pid)
		var d: Dictionary = step.get("dialogue", {})
		if d.has(npc_id):
			return d[npc_id]
	return ""


## Day 135: a guest story set in one era ("era" on the plot) stays off the HUD until you're in
## that era or have started it, so the corner shows what you can do now. The journal lists all.
static func _shows_now(pid: String) -> bool:
	# Day 149: a later chapter ("after": story id) waits until that story is finished.
	var after: String = Data.plots[pid].get("after", "")
	if after != "" and not Game.plot_state.get(after, {}).get("done", false):
		return false
	var era: String = Data.plots[pid].get("era", "")
	if era == "" or era == Game.era_id:
		return true
	return int(Game.plot_state.get(pid, {}).get("step", 0)) > 0


static func objective_lines() -> Array:
	# Your own story first, then the game's own plot, then guest stories.
	var ordered := []
	for pid in Game.plot_state:
		if Data.plots[pid].get("character", "any") == Game.character_id:
			ordered.push_front(pid)
		elif Data.plots[pid].get("announce_at_start", false):
			ordered.append(pid)
	for pid in Game.plot_state:
		if not ordered.has(pid):
			ordered.append(pid)
	var out := []
	for pid in ordered:
		var step := current_step(pid)
		if step.is_empty():
			continue
		if not _shows_now(pid):
			continue
		var obj := text(step, "objective")
		out.append("%s: %s" % [Data.plots[pid]["title"], obj if obj != "" else step.get("title", "")])
	return out


## Day 149: finishing a story tells you where your life goes on, if it has a later chapter.
static func _announce_later_chapters(done_pid: String) -> void:
	for pid in Game.plot_state:
		var p: Dictionary = Data.plots[pid]
		if p.get("after", "") == done_pid:
			var era_name: String = Data.era(String(p.get("era", ""))).get("name", p.get("era", ""))
			Events.toast.emit("Your story goes on in %s: “%s”. Travel there through the café clock." % [era_name, p.get("title", pid)])
			var step := current_step(pid)
			var intro := text(step, "intro")
			if intro != "":
				Events.story_card.emit(String(p["title"]) + " — " + String(step.get("title", "")), intro)
