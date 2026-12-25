extends RefCounted
## First-day guide (day 39): short contextual tips (data/guide.json), each shown once per life
## when its condition first holds, at most one every two game hours. Switched off with
## "Hints" in the settings menu (Game.hints_enabled).

const Plots = preload("res://scripts/systems/plots.gd")

const GAP_MINUTES := 120


static func check() -> void:
	if not Game.hints_enabled or not Game.running or Game.first_steps.get("on", false):
		return   # day 248: the first steps say one thing at a time, and it isn't this
	var now := Game.day * 1440 + Game.minute
	if Game.last_hint_at >= 0 and now - Game.last_hint_at < GAP_MINUTES:
		return
	for h in Data.guide:
		if Game.hints_seen.has(h["id"]):
			continue
		# "days" counts from the first morning of this life.
		if Plots.cond_met(h["when"], {}, 1):
			reveal(h["id"])
			return


static func reveal(id: String) -> void:
	for h in Data.guide:
		if h["id"] == id:
			Game.hints_seen[id] = true
			Game.last_hint_at = Game.day * 1440 + Game.minute
			Events.toast.emit("Tip: " + h["text"])
			return
