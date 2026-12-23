extends RefCounted
## Day 220: small talk. On days with weather worth mentioning, the first thing people say to you
## that day is often about it, before the rest. Called from Game.talk_to.

const REMARKS := {
	"rain": ["What weather! You're soaked.", "Come in out of the rain.", "It's raining on the just and the unjust alike."],
	"storm": ["Did you hear that thunder?", "Stay inside tonight, the gutters will run like rivers."],
	"snow": ["Snow! Paris looks like a cake.", "Mind the ice on the steps.", "My fingers are frozen. Let's find a stove."],
	"fog": ["You can't see the other side of the street.", "A real pea-souper today."],
	"heat": ["What heat! Even the Seine looks tired.", "Too hot to work. Too hot to do anything."],
}


## A weather remark for the first talk of the day with someone, about one time in two, or "".
static func remark(npc_id: String) -> String:
	var w := Game.weather
	var list: Array = REMARKS.get(w, [])
	if list.is_empty() or posmod(hash(npc_id) + Game.day, 2) != 0:
		return ""
	return String(list[posmod(hash(npc_id) + Game.day, list.size())])
