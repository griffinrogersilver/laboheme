extends RefCounted
## Day 250: a friend shows you. On the first morning of a first life somebody you'd really have known walks you
## through it: they do it, then you do it together, and next day you do it alone (data/how_to_live.json: 'hello',
## 'do', 'with', 'eat', 'bye'). It's said out loud in the street, over their head, and never holds you up.
##   Friend.id()                 who it is, or "" when nobody's showing you round
##   Friend.cue(step, there)     the lines for where you've got to, each said once: ["…"]
## world/friend_walk.gd does the walking. State: Game.first_steps.friend, .said

const Live = preload("res://scripts/systems/live.gd")


static func id() -> String:
	if not Game.first_steps.get("on", false) or Game.day != 1 or Game.scene_id != "seine" or Game.first_steps.get("gone", false):
		return ""
	var who := String(Live.mine()["friend"])
	return who if Data.npcs.has(who) and (Data.npcs[who]["eras"].has(Game.era_id) or Data.npcs[who]["eras"].has("all")) else ""


static func _said() -> Array:
	if not Game.first_steps.has("said"):
		Game.first_steps["said"] = []
	return Game.first_steps["said"]


static func _once(key: String, lines: Array) -> Array:
	if _said().has(key):
		return []
	_said().append(key)
	return lines


## 'there' is whether you're both at the place the step is about.
static func cue(step: String, there: bool) -> Array:
	var m := Live.mine()
	var by: Array = Live.cfg()["anyone_by"].get(Game.career_id, [m["do"], m["with"]]) if not Live.cfg()["lives"].has(Game.character_id) else [m["do"], m["with"]]
	match step:
		"make":
			return _once("do", by) if there else _once("hello", m["hello"])
		"eat":
			return _once("eat", [m["eat"]])
		"story":
			return _once("bye", [m["bye"]])
	return []


## They've said goodbye and gone about their day.
static func leave() -> void:
	Game.first_steps["gone"] = true
