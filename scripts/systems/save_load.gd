extends RefCounted
## JSON persistence in user:// (on Windows: %APPDATA%/Godot/app_userdata/Bohemian Paris).

const SAVE_PATH := "user://save.json"
const UNLOCK_PATH := "user://unlocks.json"
static var unlock_path := UNLOCK_PATH   # tests point this elsewhere (day 206)
const FIELDS := [
	"character_id", "display_name", "career_id", "era_id", "native_era", "look",
	"day", "minute", "speed", "money", "needs", "skills_xp", "career_xp", "career_rank",
	"reputation", "home_level", "furniture", "weather", "scene_id", "market", "rent_arrears", "works", "collection", "stock", "chapters",
	"relationships", "romance", "rivalry", "partner", "last_seen", "memoirs", "exhibitions", "commissions", "hints_seen", "apprentice", "critic_favor", "season_base", "rival_fame", "talked_today", "counters", "flags", "plot_state", "log_lines",
]
## Game variables that are deliberately NOT saved (runtime only). Every other `var` in game.gd
## must be listed in FIELDS; a test fails otherwise, so new state can't be forgotten by saving.
const RUNTIME_ONLY := ["running", "ui_lock", "sleep_quality", "_minute_accum", "weather_fx_enabled", "hints_enabled", "last_hint_at"]
const INT_FIELDS := ["day", "minute", "speed", "career_xp", "career_rank", "home_level", "rent_arrears", "stock"]


# --- Save slots (day 78) -----------------------------------------------------------------
## Three slots. Slot 1 is the original user://save.json, so saves from before day 78 load as-is.
## Tests point `prefix` elsewhere so they never touch a player's saves.
const SLOTS := 3
static var prefix := "user://save"
static var slot := 1


static func path(s: int) -> String:
	return prefix + ".json" if s == 1 else "%s_%d.json" % [prefix, s]


static func has_slot(s: int) -> bool:
	return FileAccess.file_exists(path(s))


static func has_save() -> bool:
	for s in range(1, SLOTS + 1):
		if has_slot(s):
			return true
	return false


## The first empty slot, or the one saved longest ago if all are full.
static func free_slot() -> int:
	var oldest := 1
	for s in range(1, SLOTS + 1):
		if not has_slot(s):
			return s
		if FileAccess.get_modified_time(path(s)) < FileAccess.get_modified_time(path(oldest)):
			oldest = s
	return oldest


## The slot saved most recently, or 0 if none.
static func latest_slot() -> int:
	var best := 0
	for s in range(1, SLOTS + 1):
		if has_slot(s) and (best == 0 or FileAccess.get_modified_time(path(s)) > FileAccess.get_modified_time(path(best))):
			best = s
	return best


## A one-line description of a slot for the title screen ("" if empty).
static func slot_info(s: int) -> String:
	if not has_slot(s):
		return ""
	var d = JSON.parse_string(FileAccess.get_file_as_string(path(s)))
	if not d is Dictionary:
		return "Slot %d: damaged save" % s
	var era: String = Data.era(String(d.get("era_id", ""))).get("name", d.get("era_id", ""))
	return "Slot %d: %s — day %d, %s" % [s, d.get("display_name", "?"), int(d.get("day", 1)), era]


static func to_dict() -> Dictionary:
	var d := {"version": 1}
	for f in FIELDS:
		d[f] = Game.get(f)
	return d


static func from_dict(d: Dictionary) -> void:
	Game.reset_state()
	for f in FIELDS:
		if d.has(f):
			var v = d[f]
			if INT_FIELDS.has(f):
				v = int(v)
			Game.set(f, v)
	# JSON turns ints into floats; normalise the ones used as integers.
	for k in Game.counters.keys():
		Game.counters[k] = int(Game.counters[k])
	for k in Game.skills_xp.keys():
		Game.skills_xp[k] = int(Game.skills_xp[k])
	for table in [Game.relationships, Game.romance, Game.rivalry, Game.last_seen]:
		for k in table.keys():
			table[k] = int(table[k])
	for pid in Game.plot_state.keys():
		var st: Dictionary = Game.plot_state[pid]
		st["step"] = int(st.get("step", 0))
		st["base_day"] = int(st.get("base_day", 1))
		var base: Dictionary = st.get("base", {})
		for k in base.keys():
			base[k] = int(base[k])


static func save_game() -> bool:
	var f := FileAccess.open(path(slot), FileAccess.WRITE)
	if f == null:
		Events.toast.emit("Could not save the game.")
		return false
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()
	Events.toast.emit("Game saved in slot %d (day %d)." % [slot, Game.day])
	return true


## Loads slot `s`, or the current slot when -1 (F9), falling back to the latest save.
static func load_game(s: int = -1) -> bool:
	if s < 0:
		s = slot if has_slot(slot) else latest_slot()
	if s <= 0 or not has_slot(s):
		Events.toast.emit("No saved game found.")
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path(s)))
	if not parsed is Dictionary:
		Events.toast.emit("The save file is damaged.")
		return false
	from_dict(parsed)
	slot = s
	Game.running = true
	Events.game_started.emit()
	Events.era_changed.emit(Game.era_id)
	Events.stats_changed.emit()
	Events.toast.emit("Welcome back, %s." % Game.display_name)
	return true


static func unlocks() -> Array:
	if not FileAccess.file_exists(unlock_path):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(unlock_path))
	return parsed if parsed is Array else []


static func add_unlock(id: String, shown: String = "") -> void:
	var u := unlocks()
	if u.has(id):
		return
	u.append(id)
	var f := FileAccess.open(unlock_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(u))
		f.close()
	Events.toast.emit(shown if shown != "" else "Unlocked: %s" % id)
