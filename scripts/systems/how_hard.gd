extends RefCounted
## Day 250: How hard should Paris be? Asked once, at the start of a life, and changed in Settings whenever you
## like (data/how_hard.json). And the first time free: the first supper, the first late rent and the first
## Saturday on the nail can't hurt you, so each rule is met before it bites.
##   HowHard.level()            {name, fall, rent, late, free, says} for this life
##   HowHard.first("supper")    is that one still free?
##   HowHard.used("supper")     it isn't any more
## State: Game.hard ("" is honest, the game as it always was) and flags "free:<what>".

const PATH := "res://data/how_hard.json"
const SUPPERS := ["meal", "street_food", "coffee"]      # what the house gives a new face at the café

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func id() -> String:
	return Game.hard if cfg()["levels"].has(Game.hard) else String(cfg()["usual"])


static func level() -> Dictionary:
	return cfg()["levels"][id()]


static func fall() -> float:
	return float(level()["fall"])


static func rent() -> float:
	return float(level()["rent"])


## May the concierge put you out, after this many Mondays?
static func puts_you_out(late: int) -> bool:
	var most := int(level()["late"])
	return most > 0 and late >= most


static func first(what: String) -> bool:
	return bool(level()["free"]) and Game.has_flag("newcomer") and not Game.has_flag("free:" + what)


static func used(what: String) -> void:
	Game.set_flag("free:" + what)


## The first plat du jour of a life, at the café it begins beside.
static func is_free(a: Dictionary) -> bool:
	return String(a.get("id", "")) == "meal" and first("supper")
