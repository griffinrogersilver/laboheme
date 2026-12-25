extends RefCounted
## Day 211: letters from the people in each life (data/letters.json): Theo's mother, Zola, Pound,
## Algren. Every few days one arrives (a line in the corner); "Read the letter from …" at home
## shows it and applies its small effect. In the life's own era only. Hooked into main.gd on
## day_started and as an action provider; remove those lines and nothing else changes.

const PATH := "res://data/letters.json"
const HANDLES := ["read_letter"]
const EVERY := 4   # days between letters
const Plots = preload("res://scripts/systems/plots.gd")

static var _cfg: Dictionary = {}


## Day 238: "Your mother" and "A student in Lyon" lose their capital inside a sentence; names keep it.
static func mid_sentence(who: String) -> String:
	for w in ["Your ", "A ", "An ", "The "]:
		if who.begins_with(w):
			return who.left(1).to_lower() + who.substr(1)
	return who


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func mine() -> Array:
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	if Game.character_id == "custom":
		native = Game.era_id   # a life of your own belongs to whichever era you chose
	if Game.era_id != native:
		return cfg().get("chapters", {}).get("%s_%s" % [Game.character_id, Game.era_id], [])   # day 211: later chapters' post
	return cfg().get("lives", {}).get(Game.character_id, [])


## The letter waiting at home, or {}.
static func waiting() -> Dictionary:
	var id := ""
	for f in Game.flags:
		if String(f).begins_with("letter_waiting:"):
			id = String(f).substr(15)
	if id == "":
		return {}
	for l in mine():
		if l["id"] == id:
			return l
	return {}


## Each morning: a new letter every few days, until there are none left.
static func morning() -> bool:
	if not waiting().is_empty() or Game.day < 2 or Game.day - Game.count("letter_last_day") < EVERY:
		return false
	for l in mine():
		if not Game.has_flag("letter_read:" + String(l["id"])):
			Game.set_flag("letter_waiting:" + String(l["id"]))
			Game.bump("letter_last_day", Game.day - Game.count("letter_last_day"))
			Events.toast.emit("A letter has come for you from %s. It's at home." % mid_sentence(String(l["from"])))
			return true
	return false


static func actions_at(loc_id: String) -> Array:
	var l := waiting()
	if loc_id != "home" or l.is_empty():
		return []
	return [{"id": "read_letter", "label": "Read the letter from %s" % mid_sentence(String(l["from"])), "special": "read_letter", "location": "home", "minutes": 15}]


static func blocker(_a: Dictionary) -> String:
	return ""


static func perform(_a: Dictionary) -> String:
	var l := waiting()
	if l.is_empty():
		return ""
	Game.flags.erase("letter_waiting:" + String(l["id"]))
	Game.set_flag("letter_read:" + String(l["id"]))
	Game.bump("letters_read")
	Plots.apply_rewards(l.get("effects", {}))
	Events.story_card.emit("A letter from %s" % mid_sentence(String(l["from"])), String(l["text"]))
	Game.log_event("A letter from %s." % mid_sentence(String(l["from"])))
	return ""
