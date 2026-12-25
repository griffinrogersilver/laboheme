extends RefCounted
## Action providers (decoupling pass). Systems that add their own actions to places register
## here instead of being wired into careers.gd one by one. A provider is a script with:
##   const HANDLES := ["special_a", ...]          the action "special"s it owns
##   static func actions_at(loc_id) -> Array      actions it offers at a place
##   static func blocker(a) -> String             "" if the action can run, else why not
##   static func perform(a) -> String             runs it; returns the message to show
## To add a system: write those four members and add the script to PROVIDERS. To remove one,
## delete its line. careers.gd never needs to change.

const PROVIDERS := [
	preload("res://scripts/systems/exhibitions.gd"),
	preload("res://scripts/systems/commissions.gd"),
	preload("res://scripts/systems/apprentice.gd"),
	preload("res://scripts/systems/card_game.gd"),
	preload("res://scripts/systems/cafe_job.gd"),   # day 210: the café shift, saving at a table
	preload("res://scripts/systems/scene_travel.gd"),
	preload("res://scripts/systems/life_threads.gd"),
	preload("res://scripts/systems/demons.gd"),   # day 210: facing the inner demon at home
	preload("res://scripts/systems/letters.gd"),   # day 211: reading the post at home
	preload("res://scripts/systems/seasonal_market.gd"),   # day 211: what's in season
	preload("res://scripts/systems/favours.gd"),   # day 212: favours for friends
	preload("res://scripts/systems/invitations.gd"),   # day 219: supper with friends
	preload("res://scripts/systems/gifts.gd"),   # day 226: small gifts
	preload("res://scripts/systems/legacy.gd"),   # day 241: what became of your things
	preload("res://scripts/systems/traces.gd"),   # day 241: what you leave for another year
	preload("res://scripts/systems/pay_in_kind.gd"),   # day 242: supper for a picture
	preload("res://scripts/systems/table.gd"),   # day 243: your table
	preload("res://scripts/systems/verdict.gd"),   # day 244: the Saturday verdict
	preload("res://scripts/systems/exhibition_1971.gd"),   # day 246: what's left, on one wall
	preload("res://scripts/systems/evenings.gd"),   # day 247: somebody else's chair
]


static func actions_at(loc_id: String) -> Array:
	var out := []
	for p in PROVIDERS:
		out.append_array(p.actions_at(loc_id))
	return out


static func _owner(a: Dictionary):
	var sp: String = a.get("special", "")
	for p in PROVIDERS:
		if p.HANDLES.has(sp):
			return p
	return null


static func handles(a: Dictionary) -> bool:
	return _owner(a) != null


static func blocker(a: Dictionary) -> String:
	var p = _owner(a)
	return p.blocker(a) if p != null else ""


static func perform(a: Dictionary) -> String:
	var p = _owner(a)
	return p.perform(a) if p != null else ""
