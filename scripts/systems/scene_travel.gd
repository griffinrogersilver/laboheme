extends RefCounted
## v3.2: trains out of Paris. A scene file says how to reach it:
##   "reach": {"label", "eras": [...], "fare" (francs before the era's prices), "minutes", "hint"}
## The Seine's station offers every scene reachable in this era; a country station offers the
## train back. Taking one sets Game.scene_id and emits Events.scene_changed; main.gd moves the
## world and the player. An action provider: no other file needs to know the scenes.

const HANDLES := ["go_scene"]
const HOME_SCENE := "seine"


static func fare(scene_id: String) -> float:
	var r: Dictionary = Data.scenes.get(scene_id, {}).get("reach", {})
	return snappedf(float(r.get("fare", 1.0)) * float(Data.era(Game.era_id).get("price_mult", 1.0)), 0.5)


static func reachable(scene_id: String) -> bool:
	var r: Dictionary = Data.scenes.get(scene_id, {}).get("reach", {})
	return not r.is_empty() and r.get("eras", []).has(Game.era_id)


static func actions_at(loc_id: String) -> Array:
	var out: Array = []
	if loc_id == "station" and Game.scene_id == HOME_SCENE:
		for sid in Data.scenes:
			if reachable(sid):
				var r: Dictionary = Data.scenes[sid]["reach"]
				out.append({"id": "train_" + sid, "label": r.get("label", "Train to " + sid), "special": "go_scene",
					"to": sid, "location": loc_id, "minutes": int(r.get("minutes", 60)), "cost": fare(sid),
					"needs": {"energy": -4}, "hint": r.get("hint", "")})
	elif loc_id == "country_station" and Game.scene_id != HOME_SCENE:
		var here: Dictionary = Data.scenes.get(Game.scene_id, {}).get("reach", {})
		out.append({"id": "train_paris", "label": "Take the train back to Paris", "special": "go_scene",
			"to": HOME_SCENE, "location": loc_id, "minutes": int(here.get("minutes", 60)), "cost": fare(Game.scene_id),
			"needs": {"energy": -4}})
	return out


static func blocker(a: Dictionary) -> String:
	if a["to"] != HOME_SCENE and not reachable(a["to"]):
		return "No train goes there in this era"
	return ""


static func perform(a: Dictionary) -> String:
	var to: String = a["to"]
	Game.scene_id = to
	Game.bump("visit_scene:" + to)
	Events.scene_changed.emit(to, "station" if to == HOME_SCENE else "country_station")
	return "You step off the train in %s." % Data.scenes.get(to, {}).get("name", to)
