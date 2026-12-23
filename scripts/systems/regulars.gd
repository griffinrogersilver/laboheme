extends RefCounted
## Day 222: becoming a regular. After your tenth visit to a café, cabaret or bistro in an era,
## you're one of its regulars: the waiter knows your usual, and the first visit each day lifts
## your spirits a little. Hooked into main.gd on location_opened.

const AFTER := 10
const KINDS := ["cafe", "cabaret", "terrace", "dome", "rotonde", "select", "coupole", "closerie", "jockey", "soupe", "halles_bistro", "contrescarpe_cafe", "lapin", "galette", "bal_musette", "arcueil_cafe", "argenteuil_inn", "london_pub", "horloge"]
const LIFT := 6.0


static func is_regular(loc_id: String) -> bool:
	return Game.has_flag("regular:%s:%s" % [Game.era_id, loc_id])


static func on_location(loc_id: String) -> String:
	if not KINDS.has(loc_id):
		return ""
	var name := Data.location_name(loc_id, Game.era_id)
	if is_regular(loc_id):
		var key := "regular_day:%s:%d" % [loc_id, Game.day]
		if not Game.has_flag(key):
			Game.set_flag(key)
			Game.change_need("social", LIFT)
			return "At %s they nod as you come in." % name
		return ""
	Game.bump("era_visit:%s:%s" % [Game.era_id, loc_id])
	if Game.count("era_visit:%s:%s" % [Game.era_id, loc_id]) >= AFTER:
		Game.set_flag("regular:%s:%s" % [Game.era_id, loc_id])
		Game.bump("regular_places")
		var msg := "You're a regular at %s now. They bring your usual without asking." % name
		Events.toast.emit(msg)
		Game.log_event(msg)
		return msg
	return ""
