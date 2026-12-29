extends RefCounted
## JSON persistence in user:// (on Windows: %APPDATA%/Godot/app_userdata/Bohemian Paris:
## the game's first name, kept in project.godot so that older saves are still found).

const SAVE_PATH := "user://save.json"
const UNLOCK_PATH := "user://unlocks.json"
static var unlock_path := UNLOCK_PATH   # tests point this elsewhere (day 206)
const FIELDS := [
	"character_id", "display_name", "career_id", "era_id", "native_era", "look",
	"day", "minute", "speed", "money", "needs", "skills_xp", "career_xp", "career_rank",
	"reputation", "home_level", "furniture", "weather", "scene_id", "market", "rent_arrears", "works", "collection", "stock", "chapters", "chapter_lines", "notebook", "sketches", "legacy", "finds", "traces", "table", "nail", "bargain", "first_steps", "followed", "hard", "last_night",
	"relationships", "romance", "rivalry", "partner", "last_seen", "memoirs", "exhibitions", "commissions", "hints_seen", "apprentice", "critic_favor", "season_base", "rival_fame", "talked_today", "counters", "flags", "plot_state", "log_lines",
]
## Game variables that are deliberately NOT saved (runtime only). Every other `var` in game.gd
## must be listed in FIELDS; a test fails otherwise, so new state can't be forgotten by saving.
const RUNTIME_ONLY := ["running", "usual_speed", "ui_lock", "sleep_quality", "_minute_accum", "weather_fx_enabled", "hints_enabled", "last_hint_at", "making_screens", "show_way", "way", "short_menus", "night_page"]
const INT_FIELDS := ["day", "minute", "career_xp", "career_rank", "home_level", "rent_arrears", "stock"]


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


# --- Resume files (day 234) --------------------------------------------------------------
## On a phone the system can close a game that's in the background at any moment. main.gd calls
## save_resume() when the app is paused, which writes the life to a file of its own beside the
## slot. Your own save in the slot is never touched: F9 and Load game still go back to it. The
## title screen offers whichever is newer. Saving by hand makes the resume file redundant, so
## that removes it.
static func resume_path(s: int) -> String:
	return "%s_%d_resume.json" % [prefix, s]


static func has_resume(s: int) -> bool:
	return FileAccess.file_exists(resume_path(s))


static func save_resume() -> bool:
	if not Game.running:
		return false
	var tmp := resume_path(slot) + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict()))
	f.close()
	# Written beside it and swapped in, so being killed halfway never leaves half a file.
	return DirAccess.rename_absolute(tmp, resume_path(slot)) == OK


static func clear_resume(s: int) -> void:
	if has_resume(s):
		DirAccess.remove_absolute(resume_path(s))


static func played_at(s: int) -> int:
	var t := 0
	for p in [path(s), resume_path(s)]:
		if FileAccess.file_exists(p):
			t = maxi(t, int(FileAccess.get_modified_time(p)))
	return t


## The file that holds the newest state of slot `s`.
static func newest_path(s: int) -> String:
	if has_resume(s) and (not has_slot(s) or FileAccess.get_modified_time(resume_path(s)) >= FileAccess.get_modified_time(path(s))):
		return resume_path(s)
	return path(s)


static func in_use(s: int) -> bool:
	return has_slot(s) or has_resume(s)


static func has_save() -> bool:
	for s in range(1, SLOTS + 1):
		if in_use(s):
			return true
	return false


## The first empty slot, or the one saved longest ago if all are full.
static func free_slot() -> int:
	var oldest := 1
	for s in range(1, SLOTS + 1):
		if not in_use(s):
			return s
		if played_at(s) < played_at(oldest):
			oldest = s
	return oldest


## The slot saved most recently, or 0 if none.
static func latest_slot() -> int:
	var best := 0
	for s in range(1, SLOTS + 1):
		if in_use(s) and (best == 0 or played_at(s) > played_at(best)):
			best = s
	return best


## A one-line description of a slot for the title screen ("" if empty).
static func slot_info(s: int) -> String:
	if not in_use(s):
		return ""
	var d = JSON.parse_string(FileAccess.get_file_as_string(newest_path(s)))
	if not d is Dictionary:
		return "Slot %d: damaged save" % s
	var era: String = Data.era(String(d.get("era_id", ""))).get("name", d.get("era_id", ""))
	return "Slot %d: %s — day %d, %s" % [s, d.get("display_name", "?"), int(d.get("day", 1)), era]


static func to_dict() -> Dictionary:
	var d := {"version": 1}
	for f in FIELDS:
		d[f] = Game.get(f)
	return d


## Day 241: people whose id has changed, so older saves still know them.
const RENAMED := {"tictac": "personne"}


static func _rename(d: Dictionary) -> void:
	for was in RENAMED:
		for f in ["relationships", "romance", "rivalry", "last_seen", "talked_today"]:
			if d.get(f) is Dictionary and d[f].has(was):
				d[f][RENAMED[was]] = d[f][was]
				d[f].erase(was)
		var counts: Array = [d.get("counters")]
		if d.get("plot_state") is Dictionary:   # and what a step of a story started counting from
			for pid in d["plot_state"]:
				counts.append(d["plot_state"][pid].get("base"))
		for c in counts:
			if c is Dictionary and c.has("talk:" + was):
				c["talk:" + RENAMED[was]] = c["talk:" + was]
				c.erase("talk:" + was)
	# Day 249: the pictures a collector really owned are marked now (they stay on the wall). Stein had sold
	# her Matisse ten years before the game begins; what hung there was a Juan Gris.
	var hers: Array = Data.characters.get(String(d.get("character_id", "")), {}).get("collection", [])
	if d.get("collection") is Array and not hers.is_empty():
		for c in d["collection"]:
			if c.get("title", "") == "Woman with a Hat":
				c["title"] = "Flowers"
				c["artist"] = "Juan Gris"
			if hers.any(func(h): return h["title"] == c.get("title", "") and h["artist"] == c.get("artist", "") and h.get("real", false)):
				c["real"] = true


## Day 249: until day 248 four of your songs could have the same title, and nobody minded. Now each thing has a
## history of its own and a label in 1971, so in a save from before that the second and third get numbers.
static func _number_titles(d: Dictionary) -> void:
	if d.has("legacy") or not d.get("works") is Array:
		return
	var taken := {}
	for w in d["works"]:
		taken[String(w.get("title", ""))] = true
	var seen := {}
	for w in d["works"]:
		var title := String(w.get("title", ""))
		if seen.has(title):
			var base := title.get_slice(" No. ", 0)
			var n := 2
			while taken.has("%s No. %d" % [base, n]):
				n += 1
			title = "%s No. %d" % [base, n]
			w["title"] = title
			taken[title] = true
		seen[title] = true


static func from_dict(d: Dictionary) -> void:
	Game.reset_state()
	_rename(d)
	_number_titles(d)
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
	clear_resume(slot)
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
	_start(parsed, s)
	return true


## Day 234: the title screen's way in: slot `s` where you left off, from the resume file if
## that's newer than your own save. A damaged resume file falls back to the save.
static var waiting_since := 0      # when the life being continued was last played, for "the story so far" (day 250)


static func continue_game(s: int) -> bool:
	waiting_since = played_at(s)
	if newest_path(s) == resume_path(s):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(resume_path(s)))
		if parsed is Dictionary:
			_start(parsed, s)
			return true
		clear_resume(s)
	return load_game(s)


static func _start(d: Dictionary, s: int) -> void:
	from_dict(d)
	slot = s
	Game.running = true
	Events.game_started.emit()
	Events.era_changed.emit(Game.era_id)
	Events.stats_changed.emit()
	Events.toast.emit("Welcome back, %s." % Game.display_name)


static func unlocks() -> Array:
	if not FileAccess.file_exists(unlock_path):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(unlock_path))
	return parsed if parsed is Array else []


static func add_unlock(id: String, shown: String = "", quiet: bool = false) -> void:
	var u := unlocks()
	if u.has(id):
		return
	u.append(id)
	var f := FileAccess.open(unlock_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(u))
		f.close()
	if not quiet:
		Events.toast.emit(shown if shown != "" else "Unlocked: %s" % id)
