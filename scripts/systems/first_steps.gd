extends RefCounted
## Day 248: the first steps of a first life (data/first_steps.json). One thing to do at a time, and only
## what that needs on the screen: first make something, then eat, then what people want of you, then
## your friends' table. Each part of the screen appears when it's first of use. It runs once on each
## device (or whenever somebody asks for the beginning again), can be skipped, and never bars a door:
## it only says less.
##   FirstSteps.wanted = true, then Game.new_game(id)     starts them
##   FirstSteps.hides("needs")                            is this still off the screen?
##   FirstSteps.check()                                   the id of a step just finished, or ""
## State: Game.first_steps = {on, step, frame, base: {...}}

const Making = preload("res://scripts/systems/making.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const PATH := "res://data/first_steps.json"
const DONE := "first_steps_done"        # in the unlocks file: this device has seen them
const SOON := 17 * 60 + 15              # when the table is worth walking to
const READ_FOR := 45                    # minutes after which the journal is taken as read
const SUPPERS := ["supper_in_kind", "slate_supper"]

static var wanted := false              # set just before Game.new_game by the title screen
static var frame := false               # and whether the thing in the frame has been seen (ui/prologue.gd)
static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## Has nobody on this device been through them yet?
static func is_new() -> bool:
	return not SaveLoad.unlocks().has(DONE)


## Called by Game.new_game: the state a life starts with.
static func fresh() -> Dictionary:
	var s := {"on": true, "step": 0, "frame": frame} if wanted else {}
	wanted = false
	frame = false
	Making.last_made = {}
	return s


static func on() -> bool:
	return bool(Game.first_steps.get("on", false))


static func step() -> Dictionary:
	if not on():
		return {}
	var all: Array = cfg().get("steps", [])
	var i := int(Game.first_steps.get("step", 0))
	return all[i] if i < all.size() else {}


static func hides(what: String) -> bool:
	return (step().get("hides", []) as Array).has(what)


# --- what it says -----------------------------------------------------------------------------------------

static func _by_calling(d: Dictionary) -> String:
	return String(d.get(Game.career_id, d.get("any", "")))


static func text() -> String:
	var s := step()
	if s.is_empty():
		return ""
	var t: Dictionary = s["text"]
	if t.has("early") and Game.minute < SOON:
		return String(t["early"])
	return _by_calling(t).replace("{journal}", _key("journal"))


## How one walks, for as long as that's news.
static func how() -> String:
	var h: Dictionary = step().get("how", {})
	if h.is_empty():
		return ""
	var move := ", ".join(PackedStringArray(["move_up", "move_left", "move_down", "move_right"].map(func(a): return Keybinds.label(a))))
	return String(h.get(InputMode.mode, h["keys"])).replace("{move}", move).replace("{go}", _key("interact"))


static func _key(action: String) -> String:
	return {"pad": Keybinds.pad_label(action), "touch": "A" if action == "interact" else "Y"}.get(InputMode.mode, Keybinds.label(action))


## The place to walk to, for the arrow; "" when there's nowhere in particular.
static func target() -> String:
	var s := step()
	if s.is_empty() or (s["text"].has("early") and Game.minute < SOON):
		return ""
	return _by_calling(s.get("at", {}))


## In a menu, only what this step is about; the rest can wait. The whole list comes back when the
## place has nothing to do with it.
static func only(actions: Array) -> Array:
	var few: Array = []
	match String(step().get("id", "")):
		"make":
			var id := String(step().get("only", {}).get(Game.career_id, ""))
			few = actions.filter(func(a): return a.get("id", "") == id if id != "" else Making.makes(a) != "")
		"eat":
			few = actions.filter(func(a): return float(a.get("needs", {}).get("hunger", 0.0)) > 0.0 or SUPPERS.has(String(a.get("special", ""))))
	return few if not few.is_empty() else actions


# --- how far along ------------------------------------------------------------------------------------------

static func _made() -> int:
	return Game.count("create_any") + Game.count("action:write_chapter") + Game.count("collect") + Game.count("action:buy_stock")


## Looks at how things stand. When a step has been done it moves on and returns that step's id.
static func check() -> String:
	var s := step()
	if s.is_empty():
		return ""
	var fs: Dictionary = Game.first_steps
	var now := Game.day * 1440 + Game.minute
	if not fs.has("base"):
		fs["base"] = {"hunger": float(Game.needs["hunger"]), "made": 0 if s["id"] == "make" else _made(), "at": now, "read": Game.count("read_journal"), "sat": Game.count("sat_at_table")}
	var b: Dictionary = fs["base"]
	var done := false
	match String(s["id"]):
		"make":
			done = _made() > int(b["made"])
		"eat":
			done = float(Game.needs["hunger"]) >= float(b["hunger"]) + 6.0
			b["hunger"] = minf(float(b["hunger"]), float(Game.needs["hunger"]))
		"story":
			done = Game.count("read_journal") > int(b["read"]) or now - int(b["at"]) >= READ_FOR
		"table":
			done = Game.count("sat_at_table") > int(b["sat"]) or now - int(b["at"]) >= 1440
	if not done:
		return ""
	fs["step"] = int(fs["step"]) + 1
	fs.erase("base")
	if step().is_empty():
		finish()
	return String(s["id"])


static func finish(skipped: bool = false) -> void:
	if not on():
		return
	Game.first_steps = {"on": false}
	SaveLoad.add_unlock(DONE, "", true)
	if not skipped:
		Events.toast.emit(String(cfg().get("done", "")))
	Events.stats_changed.emit()


## What was in the frame, for ui/prologue.gd: the first thing this life made (or, for somebody who buys
## pictures, bought). Empty when the frame was never seen or there's nothing to put in it.
static func in_the_frame() -> Dictionary:
	if not bool(Game.first_steps.get("frame", false)):
		return {}
	var w: Dictionary = Making.last_made
	if w.is_empty() and not Game.works.is_empty():
		w = Game.works.back()
	if not w.is_empty():
		w["first"] = true      # the exhibition of 1971 knows where it was found
		return w
	if not Game.chapter_lines.is_empty():
		var c: Array = Game.chapter_lines.back()
		return {"type": "chapter", "title": String(c[0]) if String(c[0]) != "" else "Chapter %d" % Game.chapters.size(), "text": Notebook.set_out([c[1]] if not (c[1] as Array).is_empty() else [], "own"), "era": Game.era_id}
	if not Game.collection.is_empty():
		var c: Dictionary = Game.collection.back()
		return {"type": "painting", "title": String(c["title"]), "artist": String(c["artist"]), "bought": c["bought"], "era": Game.era_id}
	return {}
