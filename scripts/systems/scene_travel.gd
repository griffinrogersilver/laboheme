extends RefCounted
## v3.2: trains out of Paris. A scene file says how to reach it:
##   "reach": {"label", "eras": [...], "fare" (francs before the era's prices), "minutes", "hint",
##             "from": the Paris place you leave from (default "station"),
##             "return_at": this scene's place for the way back (default "country_station"),
##             "back_label": the way-back action's label}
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
	if r.is_empty() or not r.get("eras", []).has(Game.era_id):
		return false
	# Day 175: a life place is only for the careers or lives it serves.
	# Day 179: some places exist only after a choice (Chicago, if Beauvoir went to America).
	if r.has("requires_flag") and not Game.has_flag(String(r["requires_flag"])):
		return false
	var careers: Array = r.get("careers", [])
	var lives: Array = r.get("lives", [])
	if careers.is_empty() and lives.is_empty():
		return true
	return careers.has(Game.career_id) or lives.has(Game.character_id)


static func actions_at(loc_id: String) -> Array:
	var out: Array = []
	if Game.scene_id == HOME_SCENE:
		for sid in Data.scenes:
			var r: Dictionary = Data.scenes[sid].get("reach", {})
			if reachable(sid) and String(r.get("from", "station")) == loc_id:
				out.append({"id": "train_" + sid, "label": _era_text(r, "label", "Train to " + sid), "special": "go_scene",
					"to": sid, "location": loc_id, "minutes": int(r.get("minutes", 60)), "cost": fare(sid),
					"needs": {"energy": -4}, "hint": r.get("hint", "")})
	elif Game.scene_id != HOME_SCENE and loc_id == return_at(Game.scene_id):
		var here: Dictionary = Data.scenes.get(Game.scene_id, {}).get("reach", {})
		out.append({"id": "train_paris", "label": _era_text(here, "back_label", "Take the train back to Paris"), "special": "go_scene",
			"to": HOME_SCENE, "location": loc_id, "minutes": int(here.get("minutes", 60)), "cost": fare(Game.scene_id),
			"needs": {"energy": -4}})
	return out


## Where you arrive in a scene, and leave it from.
static func return_at(scene_id: String) -> String:
	return String(Data.scenes.get(scene_id, {}).get("reach", {}).get("return_at", "country_station"))


## Where you arrive back in Paris from a scene.
static func paris_arrival(scene_id: String) -> String:
	return String(Data.scenes.get(scene_id, {}).get("reach", {}).get("from", "station"))


static func blocker(a: Dictionary) -> String:
	if a["to"] != HOME_SCENE and not reachable(a["to"]):
		return "No train goes there in this era"
	return ""


static func perform(a: Dictionary) -> String:
	var to: String = a["to"]
	var leaving := Game.scene_id
	Game.scene_id = to
	Game.bump("visit_scene:" + to)
	Events.scene_changed.emit(to, paris_arrival(leaving) if to == HOME_SCENE else return_at(to))
	return "You step off the train in %s." % Data.scenes.get(to, {}).get("name", to)


## Day 150: a reach can name its way up differently by era ("by_era": {"1925": {"label": ...}}).
static func _era_text(r: Dictionary, key: String, fallback: String) -> String:
	var life: Dictionary = r.get("by_life", {}).get(Game.character_id, {})   # day 175
	if life.has(key):
		return String(life[key])
	var over: Dictionary = r.get("by_era", {}).get(Game.era_id, {})
	return String(over.get(key, r.get(key, fallback)))
