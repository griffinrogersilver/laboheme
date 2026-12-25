extends RefCounted
## The collection's market (day 59): every seventh morning each canvas you own swings in
## value (−8%…+8%), and now and then (2% a week) its artist is "discovered" and the canvas is
## suddenly worth three times as much. The slow upward trend comes from the daily appreciation
## in Economy.daily_upkeep; day 61 made this swing even so the two don't add up twice.

const DISCOVERY_CHANCE := 0.02


static func weekly() -> void:
	if Game.collection.is_empty() or Game.day % 7 != 0:
		return
	for c in Game.collection:
		revalue(c, randf())


## `roll` decides a discovery (tests pass one in). Returns the change in value.
static func revalue(c: Dictionary, roll: float) -> float:
	var before := float(c["value"])
	if roll < DISCOVERY_CHANCE and not c.get("discovered", false):
		c["value"] = snappedf(before * 3.0, 0.5)
		c["discovered"] = true
		Game.bump("discovery")
		Events.toast.emit("Collectors are suddenly talking about %s. Your “%s” is worth %s ₣." % [c["artist"], c["title"], load("res://scripts/systems/economy.gd").fmt(c["value"])])
		Game.log_event("%s was discovered; “%s” tripled in value." % [c["artist"], c["title"]])
	else:
		c["value"] = maxf(1.0, snappedf(before * randf_range(0.92, 1.08), 0.5))
	return float(c["value"]) - before
