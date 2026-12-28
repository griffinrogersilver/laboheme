extends RefCounted
## Day 250: who's out on the pavement, and who has gone in. Everybody used to stand on the doorstep of wherever
## they were, thirteen of them outside the café at lunch, and you couldn't get at the door. Now people who work
## in a shop are in the shop; two or three others stand about outside; and the rest are inside, where the
## place's own menu lets you talk to them.
##   Whereabouts.want(npc, hour)       the place they're at, or "off"
##   Whereabouts.sort(at)              {npc: place} -> the ones who are inside, as {npc: true}
##   Whereabouts.indoors               place -> [npc ids], kept up to date by world.gd

const Schedules = preload("res://scripts/systems/schedules.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const Invitations = preload("res://scripts/systems/invitations.gd")

## How many stand about outside a door. Places in the open air have room for everybody.
const OUTSIDE := {"cafe": 3, "cabaret": 2, "market": 2, "bookshop": 2}
const FEW := 1

static var indoors := {}


## Where their day has them. Somebody else's family isn't in your room: "home" is only home to a household.
static func want(npc: Dictionary, hour: int) -> String:
	var at := Schedules.location_at(npc, hour)
	if at == "home" and not (npc.get("household", [Game.character_id]) as Array).has(Game.character_id):
		return "off"
	return at


static func works_in(npc: Dictionary, at: String) -> bool:
	return String(npc.get("schedule", "")) in ["worker", "fixed"] and String(npc.get("haunt", "")) == at


## Who's gone in. Whoever your story is looking for stays out where you can see them; after that it's a
## different few every day.
static func sort(at: Dictionary) -> Dictionary:
	var wanted := ""
	var pid := Goals.followed()
	if pid != "":
		wanted = String(Goals.place(pid).get("npc", ""))
	var by_place := {}
	for id in at:
		if at[id] != "off" and not Data.is_outdoor(at[id]):
			if not by_place.has(at[id]):
				by_place[at[id]] = []
			by_place[at[id]].append(id)
	var inside := {}
	for loc in by_place:
		var order := {}
		for id in by_place[loc]:
			var n: Dictionary = Data.npcs.get(id, {})
			order[id] = 0 if id == wanted or Invitations.expects(String(id)) else (1000 if works_in(n, String(loc)) else 1 + absi(hash("%s:%d" % [id, Game.day])) % 900)
		var line: Array = by_place[loc]
		line.sort_custom(func(a, b): return order[a] < order[b] or order[a] == order[b] and String(a) < String(b))
		var room: int = OUTSIDE.get(loc, FEW)
		for i in line.size():
			if i >= room or order[line[i]] == 1000:
				inside[line[i]] = true
	return inside


static func inside_now(loc: String) -> Array:
	return indoors.get(loc, [])
