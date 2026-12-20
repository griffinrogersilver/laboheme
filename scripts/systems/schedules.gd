extends RefCounted
## NPC daily routines (data/schedules.json). Hours may wrap past midnight; "haunt" means the
## NPC's own haunt and "off" means asleep, out of the streets.


static func location_at(npc: Dictionary, hour: int) -> String:
	var routine: Array = Data.schedules.get(npc.get("schedule", "fixed"), [])
	if routine.is_empty():
		return npc.get("haunt", "cafe")
	for e in routine:
		if _in_range(hour, int(e["from"]), int(e["to"])):
			var at: String = e["at"]
			return npc.get("haunt", "cafe") if at == "haunt" else at
	return "off"


static func _in_range(hour: int, from: int, to: int) -> bool:
	if from < to:
		return hour >= from and hour < to
	return hour >= from or hour < to


## Human-readable "where to find them" for the journal.
static func describe(npc: Dictionary) -> String:
	var routine: Array = Data.schedules.get(npc.get("schedule", "fixed"), [])
	var parts := []
	for e in routine:
		var at: String = e["at"]
		if at == "off":
			continue
		var loc: String = npc.get("haunt", "cafe") if at == "haunt" else at
		parts.append("%02d–%02dh %s" % [int(e["from"]), int(e["to"]) % 24, Data.location_name(loc, Game.era_id)])
	var out := ", ".join(PackedStringArray(parts))
	var home: Dictionary = Data.npc_home(String(npc.get("id", "")))
	if home.has("address"):
		out += " · lives at " + String(home["address"])
	return out
