extends RefCounted
## Day 209: small scenes (later chapters too: an entry with "era" plays in that chapter) at each life's haunts (data/vignettes.json). The first time you open
## one of your places in your life's own era, a short scene plays: Verlaine promising Mathilde
## he'll come home, Van Gogh's Japanese prints on the Tambourin's walls, Beauvoir at the Flore
## at nine. Each shows once (flag "vignette:<id>") and lifts a need a little. Hooked in by one
## line in main.gd (location_opened); remove it and nothing else changes.

const PATH := "res://data/vignettes.json"
const LIFT := 6.0

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func for_life(character: String) -> Array:
	return cfg().get("lives", {}).get(character, [])


## The scene waiting at this place for the current life, or {}.
static func pending(loc_id: String) -> Dictionary:
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	for v in for_life(Game.character_id):
		# A scene belongs to the life's own era unless it names a later chapter's.
		if String(v.get("era", native)) != Game.era_id:
			continue
		if v.get("location", "") == loc_id and not Game.has_flag("vignette:" + String(v["id"])):
			return v
	return {}


## Called when a place is opened. Returns true if a scene played.
static func on_location(loc_id: String) -> bool:
	var v := pending(loc_id)
	if v.is_empty():
		return false
	Game.set_flag("vignette:" + String(v["id"]))
	var need := String(v.get("need", "inspiration"))
	if Game.needs.has(need):
		Game.needs[need] = minf(100.0, float(Game.needs[need]) + LIFT)
	Events.story_card.emit(String(v.get("title", "")), String(v.get("text", "")))
	Events.stats_changed.emit()
	return true
