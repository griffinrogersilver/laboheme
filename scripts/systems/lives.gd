extends RefCounted
## Past lives (day 46): retiring ends a life. Its biography becomes the epilogue, and a short
## record is kept in user://lives.json, shown as "Past lives" on the title screen (newest first,
## at most 30). The save is kept as user://save_retired.json rather than deleted.

const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Memoirs = preload("res://scripts/systems/memoirs.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const JournalScript = preload("res://scripts/ui/journal.gd")

const MAX_LIVES := 30
static var path := "user://lives.json"
static var retired_save_path := "user://save_retired.json"
static var move_save := true   # tests switch this off so they never touch your real save


static func all() -> Array:
	if not FileAccess.file_exists(path):
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Array else []


## Ends the current life: records it, sets the save aside, stops the game. Returns the record.
static func retire() -> Dictionary:
	var entry := {
		"name": Game.display_name, "character": Game.character_id, "career": Careers.display_name(),
		"title": Careers.title(), "era": Game.native_era, "days": Game.day, "reputation": int(Game.reputation),
		"money": int(Game.money), "memoirs": Game.memoirs.size(), "biography": Memoirs.biography(),
		"ended": Time.get_date_string_from_system(),
		# Day 66: historical characters close with what became of the real person.
		"coda": String(Data.characters.get(Game.character_id, {}).get("coda", "")),
		# Day 76: the lifetime totals, so past lives can be compared.
		"numbers": JournalScript.numbers_line(),
	}
	var show: Dictionary = load("res://scripts/systems/exhibition_1971.gd").pack_for_life()   # day 246: its exhibition stays open
	if not show.is_empty():
		entry["show"] = show
	var lives := all()
	lives.push_front(entry)
	if lives.size() > MAX_LIVES:
		lives = lives.slice(0, MAX_LIVES)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(lives, "  "))
		f.close()
	var live_path := SaveLoad.path(SaveLoad.slot)
	if move_save and FileAccess.file_exists(live_path):
		var dest := retired_save_path if SaveLoad.slot == 1 else retired_save_path.replace(".json", "_%d.json" % SaveLoad.slot)
		DirAccess.rename_absolute(live_path, dest)
	if move_save:
		SaveLoad.clear_resume(SaveLoad.slot)   # day 234: a retired life can't be resumed
	Game.log_event("Retired after %d days." % Game.day)
	Game.running = false
	Game.ui_lock = 0
	Events.game_over.emit("retired")
	return entry


## Day 54: past lives narrowed by career and/or era ("" means any).
static func filtered(career: String = "", era: String = "") -> Array:
	var out := []
	for e in all():
		if (career == "" or e.get("career", "") == career) and (era == "" or e.get("era", "") == era):
			out.append(e)
	return out


## The distinct values of one field across past lives, in first-seen order (for filter buttons).
static func values_of(field: String) -> Array:
	var out := []
	for e in all():
		var v: String = String(e.get(field, ""))
		if v != "" and not out.has(v):
			out.append(v)
	return out


## Title-screen text for one past life.
static func summary(e: Dictionary) -> String:
	var days := int(e.get("days", 0))
	var mem := int(e.get("memoirs", 0))
	return "[b]%s[/b] — %s, %s · %d %s · reputation %d · %d %s\n[i]%s[/i]" % [
		e.get("name", "?"), e.get("title", ""), e.get("career", ""), days, "day" if days == 1 else "days",
		int(e.get("reputation", 0)), mem, "memoir" if mem == 1 else "memoirs", e.get("biography", "")] + \
		("\n[color=#9a8a70]%s[/color]" % e["coda"] if String(e.get("coda", "")) != "" else "") + \
		("\n[color=#b8a888]%s[/color]" % e["numbers"] if String(e.get("numbers", "")) != "" else "")
