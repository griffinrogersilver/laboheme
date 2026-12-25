extends RefCounted
## v3: the real history around each life. Cards in data/history/<id>.json are shown as
## "the years pass" story cards once their trigger is met:
##   after: {"plot": id, "step": step_id}   — once that plot step is complete
##   after: {"plot_done": id}               — once that plot has ended
##   after: {"era": id, "day": n}           — on or after day n in that era (data/history/world.json)
## A card may offer choices [{id, label, outcome, rewards}]: the person's real choice is
## always among them, and outcome texts say what really happened.
## Day 210: a card may carry "effects" (the same shape as plot rewards), applied when it's shown:
## the hard times of a life (hunger, the slump, the colour bill, the cold) cost something.
## Each card is shown once per life (flag "history:<id>"); a choice sets "history:<id>:<choice>".
## A character's file is used only for that character; world.json is for everyone.

const Plots = preload("res://scripts/systems/plots.gd")


static func files_for_life() -> Array:
	var out: Array = []
	if Data.history.has(Game.character_id):
		out.append(Data.history[Game.character_id])
	if Data.history.has("world"):
		out.append(Data.history["world"])
	return out


static func seen_flag(card_id: String) -> String:
	return "history:" + card_id


static func triggered(card: Dictionary) -> bool:
	var t: Dictionary = card.get("after", {})
	if t.has("plot_done"):
		return bool(Game.plot_state.get(t["plot_done"], {}).get("done", false)) and not _still_to_come(card, String(t["plot_done"]))
	if t.has("plot"):
		var st: Dictionary = Game.plot_state.get(t["plot"], {})
		if st.is_empty():
			return false
		if bool(st.get("done", false)):
			return true
		var steps: Array = Data.plots.get(t["plot"], {}).get("steps", [])
		for i in steps.size():
			if steps[i].get("id", "") == t.get("step", ""):
				return int(st.get("step", 0)) > i
		return false
	if t.has("era"):
		return Game.era_id == t["era"] and Game.day >= int(t.get("day", 1))
	return false


## Day 248: a life with a later chapter used to read about its own funeral before that chapter began. What
## happened after the year of the next chapter waits until the chapter has been lived.
static func _still_to_come(card: Dictionary, plot_id: String) -> bool:
	for pid in Data.plots:
		var p: Dictionary = Data.plots[pid]
		if String(p.get("after", "")) == plot_id and p.get("character", "") == Game.character_id and not bool(Game.plot_state.get(pid, {}).get("done", false)):
			return int(card.get("year", 0)) > int(String(p.get("era", "9999")))
	return false


## Cards ready to show now, oldest year first.
static func due() -> Array:
	var out: Array = []
	for f in files_for_life():
		for c in f.get("cards", []):
			if not Game.has_flag(seen_flag(c["id"])) and triggered(c):
				out.append(c)
	out.sort_custom(func(a, b): return int(a.get("year", 0)) < int(b.get("year", 0)))
	return out


## Marks due cards seen and sends them to the story card queue.
static func deliver() -> int:
	var cards := due()
	for c in cards:
		Game.set_flag(seen_flag(c["id"]))
		if c.has("effects"):
			Plots.apply_rewards(c["effects"])
		Game.log_event("%s: %s" % [c.get("date", ""), c.get("title", "")])
		Events.history_card.emit(c["id"])
	return cards.size()


static func card(card_id: String) -> Dictionary:
	for f in Data.history.values():
		for c in f.get("cards", []):
			if c["id"] == card_id:
				return c
	return {}


static func heading(c: Dictionary) -> String:
	return "%s — %s" % [c.get("date", ""), c.get("title", "")]


## Applies a choice; returns its outcome text.
static func choose(card_id: String, choice_id: String) -> String:
	var c := card(card_id)
	for o in c.get("choices", []):
		if o["id"] == choice_id:
			Game.set_flag("%s:%s" % [seen_flag(card_id), choice_id])
			Plots.apply_rewards(o.get("rewards", {}))
			Events.stats_changed.emit()
			return o.get("outcome", "")
	return ""
