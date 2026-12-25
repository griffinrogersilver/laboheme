extends RefCounted
## Day 219: invitations. Now and then a good friend (friendship 40+) asks you to supper at their
## haunt that evening. Go between seven and eleven for a meal, company and a closer friendship;
## miss it and they're a little hurt. Hooked into main.gd on day_started and as an action provider.

const Table = preload("res://scripts/systems/table.gd")
const HANDLES := ["accept_invite"]
const FRIEND := 40
const EVERY := 5
const FROM := 19 * 60
const UNTIL := 23 * 60
const MISSED := 3
const WARM := 6
const DISHES := {
	"1872": "a pot-au-feu", "1874": "a blanquette", "1887": "onion soup and bread",
	"1925": "a choucroute", "1929": "steak and frites", "1947": "whatever the ration book allows",
	"1971": "couscous from rue Mouffetard",
}


## Day 231: Christmas Eve (the day before the game's Christmas, Winter day 3) is the réveillon:
## your closest friend always asks you, whatever the date of the last supper, and there are
## oysters and a bûche de Noël.
const REVEILLON_FRIEND := 25


## Day 249: supper is somewhere with a kitchen: the friend's own haunt if one can eat there, a place of
## their own ("supper" in npcs.json: Tanguy feeds painters at the back of the shop), or the café.
const TABLES := ["cafe", "cabaret", "salon", "horloge"]


static func place(id: String) -> String:
	var n: Dictionary = Data.npcs.get(id, {})
	var haunt := String(n.get("haunt", ""))
	return String(n.get("supper", haunt if haunt in TABLES else "cafe"))


## Is somebody sitting somewhere this evening, waiting for you?
static func expects(id: String, minute: int = -1) -> bool:
	var m := Game.minute if minute < 0 else minute
	return m >= FROM - 60 and m < UNTIL and String(today().get("npc", "")) == id


static func christmas_eve() -> bool:
	var per := int(Data.weather.get("days_per_season", 14))
	var d := Game.day - 1
	return int(d / per) % 4 == 3 and d % per == 2


static func closest() -> String:
	var best := ""
	for id in Game.relationships:
		var n: Dictionary = Data.npcs.get(id, {})
		if n.get("character", "") == Game.character_id and Game.character_id != "":
			continue   # one doesn't ask oneself
		if Game.relationship(id) >= REVEILLON_FRIEND and n.get("eras", []).has(Game.era_id) and String(n.get("haunt", "")) not in ["", "home"] and not Table.is_cross(id) and not Table.not_yet(id) and not Table.wont(id):
			if best == "" or Game.relationship(id) > Game.relationship(best):
				best = id
	return best


static func friends() -> Array:
	var out := []
	for id in Game.relationships:
		var n: Dictionary = Data.npcs.get(id, {})
		if n.get("character", "") == Game.character_id and Game.character_id != "":
			continue
		if Game.relationship(id) >= FRIEND and n.get("eras", []).has(Game.era_id) and String(n.get("haunt", "")) not in ["", "home"] and not Table.is_cross(id) and not Table.not_yet(id) and not Table.wont(id):
			out.append(id)
	out.sort()
	return out


## Today's invitation as {npc, at}, or {}.
static func today() -> Dictionary:
	for f in Game.flags:
		var s := String(f)
		if s.begins_with("invite:%d:" % Game.day):
			var id := s.get_slice(":", 2)
			return {"npc": id, "at": place(id)}
	return {}


static func morning() -> bool:
	# Yesterday's invitation, if you didn't go, stings a little.
	for f in Game.flags.duplicate():
		var s := String(f)
		if s.begins_with("invite:%d:" % (Game.day - 1)):
			var id := s.get_slice(":", 2)
			Game.relationships[id] = clampi(Game.relationship(id) - MISSED, -100, 100)
			Game.flags.erase(f)
	if christmas_eve() and closest() != "":
		var c := closest()
		Game.set_flag("invite:%d:%s" % [Game.day, c])
		Game.set_flag("reveillon:%d" % Game.day)
		Events.toast.emit("%s asks you to the réveillon tonight, %s, from seven." % [Table.name_of(c), where(c)])
		return true
	var fs := friends()
	if fs.is_empty() or Game.day - Game.count("invite_last_day") < EVERY:
		return false
	var id: String = fs[(Game.day + fs.size()) % fs.size()]
	Game.set_flag("invite:%d:%s" % [Game.day, id])
	Game.bump("invite_last_day", Game.day - Game.count("invite_last_day"))
	Events.toast.emit("%s asks you to supper this evening, %s, from seven." % [Table.name_of(id), where(id)])
	return true


## "at the Café de Flore", "at the back of the shop".
static func where(id: String) -> String:
	return String(Data.npcs.get(id, {}).get("supper_at", Data.at_place(place(id), Game.era_id)))


static func actions_at(loc_id: String) -> Array:
	var inv := today()
	if inv.is_empty() or String(inv["at"]) != loc_id or Game.minute < FROM or Game.minute >= UNTIL:
		return []
	return [{"id": "accept_invite", "label": "Supper with %s" % Table.name_of(inv["npc"]), "special": "accept_invite", "location": loc_id, "minutes": 120}]


static func blocker(_a: Dictionary) -> String:
	return ""


static func perform(_a: Dictionary) -> String:
	var inv := today()
	if inv.is_empty():
		return ""
	var id := String(inv["npc"])
	Game.flags.erase("invite:%d:%s" % [Game.day, id])
	Game.relationships[id] = clampi(Game.relationship(id) + WARM, -100, 100)
	Game.change_need("hunger", 45.0)
	Game.change_need("social", 30.0)
	Game.bump("suppers")
	var dish := String(DISHES.get(Game.era_id, "supper"))
	if Game.has_flag("reveillon:%d" % Game.day):
		Game.change_need("social", 20.0)
		Events.story_card.emit("The réveillon with %s" % Table.name_of(id), "Oysters, a goose if anyone could find one, a bûche de Noël, and midnight bells across the roofs.")
		return ""
	Events.story_card.emit("Supper with %s" % Table.name_of(id), "%s, a bottle, and talk until the candle gutters." % dish.capitalize())
	return ""
