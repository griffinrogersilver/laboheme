extends RefCounted
## Day 206: the Gallery, post-game art levels (owner's request). Finishing a character's
## story unlocks that artist's works on the title screen. Each work is a short game in
## scripts/gallery/<id>.gd. Works still under copyright get original, history-based levels
## only (owner's choice); their entries say public_domain: false.

const SaveLoad = preload("res://scripts/systems/save_load.gd")
const PATH := "res://data/gallery.json"

static var record_path := "user://gallery.json"
static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func works() -> Array:
	return cfg().get("works", [])


static func work(id: String) -> Dictionary:
	for w in works():
		if w.get("id", "") == id:
			return w
	return {}


static func unlock_key(character: String) -> String:
	return "gallery:" + character


static func is_unlocked(w: Dictionary) -> bool:
	return SaveLoad.unlocks().has(unlock_key(String(w.get("unlock_by", ""))))


static func any_unlocked() -> bool:
	for w in works():
		if is_unlocked(w):
			return true
	return false


## Called when a plot ends. A character's finished story opens that artist's works.
static func on_plot_done(pid: String) -> void:
	var character := String(Data.plots.get(pid, {}).get("character", ""))
	if character == "" or character == "any" or character == "custom":
		return
	var titles := PackedStringArray()
	for w in works():
		if w.get("unlock_by", "") == character:
			titles.append(String(w.get("title", "")))
	if titles.is_empty():
		return
	SaveLoad.add_unlock(unlock_key(character), "In the Gallery: " + ", ".join(titles))


static func script_for(w: Dictionary) -> Script:
	var path := "res://scripts/gallery/%s.gd" % w.get("id", "")
	return load(path) if ResourceLoader.exists(path) else null


static func records() -> Dictionary:
	if not FileAccess.file_exists(record_path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(record_path))
	return parsed if parsed is Dictionary else {}


static func best(id: String) -> int:
	return int(records().get(id, -1))


static func record(id: String, score: int) -> bool:
	var r := records()
	if r.has(id) and int(r[id]) >= score:
		return false
	r[id] = score
	var f := FileAccess.open(record_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(r))
		f.close()
	return true
