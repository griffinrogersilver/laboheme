extends RefCounted
## The collection's market (day 59): every seventh morning each canvas you own drifts in
## value (−5%…+12%, on average a slow rise, as art does), and now and then (2% a week) its
## artist is "discovered" and the canvas is suddenly worth three times as much.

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
		Events.toast.emit("Collectors are suddenly talking about %s. Your “%s” is worth %s ₣." % [c["artist"], c["title"], str(c["value"])])
		Game.log_event("%s was discovered; “%s” tripled in value." % [c["artist"], c["title"]])
	else:
		c["value"] = maxf(1.0, snappedf(before * randf_range(0.95, 1.12), 0.5))
	return float(c["value"]) - before
