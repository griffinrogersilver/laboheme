extends RefCounted
## JSON persistence in user:// (on Windows: %APPDATA%/Godot/app_userdata/Bohemian Paris).

const SAVE_PATH := "user://save.json"
const UNLOCK_PATH := "user://unlocks.json"
const FIELDS := [
	"character_id", "display_name", "career_id", "era_id", "native_era", "look",
	"day", "minute", "speed", "money", "needs", "skills_xp", "career_xp", "career_rank",
	"reputation", "home_level", "furniture", "weather", "market", "rent_arrears", "works", "collection", "stock", "chapters",
	"relationships", "romance", "rivalry", "partner", "last_seen", "memoirs", "exhibitions", "commissions", "hints_seen", "apprentice", "critic_favor", "season_base", "rival_fame", "talked_today", "counters", "flags", "plot_state", "log_lines",
]
const INT_FIELDS := ["day", "minute", "speed", "career_xp", "career_rank", "home_level", "rent_arrears", "stock"]


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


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
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		Events.toast.emit("Could not save the game.")
		return false
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()
	Events.toast.emit("Game saved (day %d)." % Game.day)
	return true


static func load_game() -> bool:
	if not has_save():
		Events.toast.emit("No saved game found.")
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not parsed is Dictionary:
		Events.toast.emit("The save file is damaged.")
		return false
	from_dict(parsed)
	Game.running = true
	Events.game_started.emit()
	Events.era_changed.emit(Game.era_id)
	Events.stats_changed.emit()
	Events.toast.emit("Welcome back, %s." % Game.display_name)
	return true


static func unlocks() -> Array:
	if not FileAccess.file_exists(UNLOCK_PATH):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(UNLOCK_PATH))
	return parsed if parsed is Array else []


static func add_unlock(id: String) -> void:
	var u := unlocks()
	if u.has(id):
		return
	u.append(id)
	var f := FileAccess.open(UNLOCK_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(u))
		f.close()
	Events.toast.emit("Unlocked: %s" % id)
