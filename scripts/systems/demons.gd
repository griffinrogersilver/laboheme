extends RefCounted
## Day 210: each life's inner demon (data/demons.json): despair, doubt, the bottle, loneliness,
## made into something you can fight (scripts/minigames/demon_fight.gd). It comes once at a
## turning point of the story ("after": a plot step) and again on a bad night (mood under 30, at
## most once every five days). When it comes, a card says so and "Face <name>" appears at home.
## Winning lifts inspiration and energy; losing never kills: you collapse, someone comes, and
## the night is lost. Methods of self-harm are never shown. Hooked in from main.gd (day_started
## and the minigame host) and as an action provider; remove those lines and nothing else changes.

const PATH := "res://data/demons.json"
const HANDLES := ["face_demon"]
const Fight = preload("res://scripts/minigames/demon_fight.gd")
const BAD_MOOD := 30.0
const COOLDOWN := 5
const AT_BAY := 3   # day 211: beat it three times and the bad nights stop bringing it back

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## The demon of the life being played: a later chapter's own ("chapters", by plot id) when you
## are in one, otherwise the life's own.
static func key() -> String:
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	if Game.era_id != native:
		var pid := "%s_%s" % [Game.character_id, Game.era_id]
		if cfg().get("chapters", {}).has(pid):
			return pid
	return Game.character_id


static func mine() -> Dictionary:
	var k := key()
	if cfg().get("chapters", {}).has(k):
		return cfg()["chapters"][k]
	return cfg().get("demons", {}).get(k, {})


static func wins() -> int:
	return Game.count("demon_wins:" + key())


static func is_near() -> bool:
	return Game.has_flag("demon_near")


## Called each morning: does the demon come tonight?
static func check() -> bool:
	var d := mine()
	if d.is_empty() or is_near():
		return false
	var due := false
	var a: Dictionary = d.get("after", {})
	var story_flag := "demon_story:" + key()
	if not Game.has_flag(story_flag) and Game.count("step_done:%s:%s" % [a.get("plot", ""), a.get("step", "")]) > 0:
		Game.set_flag(story_flag)
		due = true
	elif Game.mood() < BAD_MOOD and Game.day - Game.count("demon_last_day") >= COOLDOWN and wins() < AT_BAY:
		due = true
	if not due:
		return false
	Game.set_flag("demon_near")
	Game.bump("demon_last_day", Game.day - Game.count("demon_last_day"))
	Events.story_card.emit(String(d.get("name", "")), "%s\n\nIt's waiting at home. Face it when you're ready." % d.get("intro", ""))
	return true


static func actions_at(loc_id: String) -> Array:
	if loc_id != "home" or not is_near():
		return []
	return [{"id": "face_demon", "label": "Face %s" % mine().get("name", "it"), "special": "face_demon", "location": "home", "minutes": 0,
		"hint": "Dodge what it says; hold E to answer with %s." % mine().get("weapon", "your work")}]


static func blocker(_a: Dictionary) -> String:
	return ""


static func perform(_a: Dictionary) -> String:
	Events.minigame_requested.emit("demon")
	return ""


static func make_fight(seed_value: int = 0):
	var d := mine()
	var lv = Fight.new()
	lv.keep_record = false
	var again := wins() > 0
	lv.back_to = "your room"
	lv.setup({"id": "demon_" + Game.character_id, "title": String(d.get("name", "")), "name": d.get("name", ""),
		"artist": Data.characters.get(Game.character_id, {}).get("name", ""), "year": Data.era(Game.era_id).get("name", ""),
		"kind": "a hard night" if not again else "it's back, and stronger", "seconds": 75, "whispers": d.get("whispers", []), "weapon": d.get("weapon", ""),
		"friend": d.get("friend", ""), "look": Data.characters.get(Game.character_id, {}).get("look", {}),
		"blurb": String(d.get("intro", "")),
		"how": "Move to dodge what it whispers. Hold E to answer with %s. When a blue light appears (%s), go to it: it will shield you for a while." % [d.get("weapon", ""), d.get("friend", "a friend")],
		"about": String(cfg().get("help_line", ""))}, seed_value, mini(2, wins()))
	return lv


## After the fight: what it cost or gave, and the card that says so.
static func settle(lv) -> void:
	var d := mine()
	if lv.state == "intro":
		return   # backed out before it began: it's still waiting at home
	Game.flags.erase("demon_near")
	if lv.won():
		Game.bump("demons_faced")
		Game.bump("demon_wins:" + key())
		Game.change_need("inspiration", 15.0)
		Game.change_need("energy", 10.0)
		var text := String(d.get("win", ""))
		if wins() == AT_BAY:
			text += "\n\nThe third time, it doesn't come back so easily. It isn't gone; it never quite goes. But you know its voice now, and you know what answers it."
			Game.change_need("inspiration", 10.0)
			Game.reputation = clampf(Game.reputation + 2.0, 0.0, 100.0)
		elif wins() > 1:
			text += "\n\nIt came back stronger this time. You were stronger too."
		Events.story_card.emit(String(d.get("name", "")), text)
	else:
		Game.bump("demons_hard_nights")
		Game.advance_time(8 * 60)   # the night is lost...
		Game.needs["energy"] = minf(float(Game.needs.get("energy", 0.0)), 30.0)   # ...and you wake worn out
		Game.change_need("social", 10.0)   # but someone came
		Events.story_card.emit(String(d.get("name", "")), "%s\n\n%s" % [d.get("lose", ""), cfg().get("help_line", "")])
	Events.stats_changed.emit()
