extends RefCounted
## Commissions (day 38): people in this era ask for a specific work by a deadline, for a fee.
## Requests arrive some mornings (people you know are likelier to ask), are delivered at the
## café with an unsold work of the right kind and quality, and pay money, friendship and a
## little fame. Missing a deadline costs the friendship. Settings in data/commissions.json.

const Economy = preload("res://scripts/systems/economy.gd")

## Action provider (see action_providers.gd).
const HANDLES := ["deliver_commission"]


static func perform(a: Dictionary) -> String:
	return deliver(a.get("item", ""))


## The kind of work this career makes, or "" (vendors and patrons aren't commissioned).
static func work_type() -> String:
	for a in Data.career(Game.career_id).get("actions", []):
		if a.has("produce"):
			return a["produce"]["type"]
	return ""


static func daily() -> void:
	var cfg: Dictionary = Data.commissions
	# Overdue requests lapse.
	for c in Game.commissions.duplicate():
		if Game.day > int(c["due"]):
			Game.commissions.erase(c)
			Game.relationships[c["npc"]] = clampi(Game.relationship(c["npc"]) - 5, -100, 100)
			Game.bump("commission_missed")
			Events.toast.emit("%s gave up waiting for the %s." % [_npc_name(c["npc"]), c["type"]])
			Game.log_event("Missed a commission for %s." % _npc_name(c["npc"]))
	if work_type() == "" or Game.commissions.size() >= int(cfg.get("max_open", 2)):
		return
	if randf() < float(cfg.get("daily_chance", 0.3)):
		offer()


## Creates a request from someone in this era. Returns it, or {} if nobody is around.
static func offer() -> Dictionary:
	var cfg: Dictionary = Data.commissions
	var t := work_type()
	var people := []
	var known := []
	for n in Data.npcs_in_era(Game.era_id):
		if n.get("character", "") == Game.character_id or _has_request_from(n["id"]):
			continue
		# Day 248: not somebody you've no way of having met, and not the woman who tidies things away.
		if n["id"] == "personne" or n.get("scene_only", false) or (n.has("requires_flag") and not Game.has_flag(String(n["requires_flag"]))):
			continue
		people.append(n["id"])
		if Game.relationship(n["id"]) >= 10:
			known.append(n["id"])
	if t == "" or people.is_empty():
		return {}
	var npc: String = (known if not known.is_empty() and randf() < 0.7 else people).pick_random()
	var skill_lvl := Game.skill_level(Data.career(Game.career_id).get("skill", ""))
	var min_q := clampi(18 + skill_lvl * 6 + randi_range(-4, 6), 15, 90)
	var fee := float(cfg["base_fee"].get(t, 12)) * Economy.price_mult() * (0.6 + min_q / 50.0)
	var span: Array = cfg.get("days_to_deliver", [3, 6])
	var c := {"id": "c%d_%d" % [Game.day, Game.count("commission_offer")], "npc": npc, "type": t,
		"min_q": min_q, "fee": snappedf(fee, 0.5), "due": Game.day + randi_range(int(span[0]), int(span[1])),
		"what": (cfg["requests"].get(t, ["a piece of work"]) as Array).pick_random()}
	Game.commissions.append(c)
	Game.bump("commission_offer")
	Events.toast.emit("Commission: %s asks for %s (by day %d)." % [_npc_name(npc), c["what"], c["due"]])
	Game.log_event("%s commissioned %s." % [_npc_name(npc), c["what"]])
	return c


static func _has_request_from(npc: String) -> bool:
	for c in Game.commissions:
		if c["npc"] == npc:
			return true
	return false


static func _npc_name(id: String) -> String:
	return Data.npcs.get(id, {}).get("name", id)


static func find(id: String) -> Dictionary:
	for c in Game.commissions:
		if c["id"] == id:
			return c
	return {}


## The weakest unsold work that still meets the request (keep your best for exhibitions), or -1.
static func matching_work(c: Dictionary) -> int:
	var pick := -1
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if w["type"] == c["type"] and int(w["quality"]) >= int(c["min_q"]):
			if pick < 0 or int(w["quality"]) < int(Game.works[pick]["quality"]):
				pick = i
	return pick


static func actions_at(loc_id: String) -> Array:
	var out := []
	if loc_id != "cafe":
		return out
	for c in Game.commissions:
		out.append({"id": "deliver_" + c["id"], "label": "Deliver to %s: %s (quality %d+, %s ₣, by day %d)" % [_npc_name(c["npc"]), c["what"], int(c["min_q"]), Economy.fmt(float(c["fee"])), int(c["due"])],
			"location": loc_id, "minutes": 30, "special": "deliver_commission", "item": c["id"],
			"hint": "Hands over your weakest unsold %s that meets the request." % c["type"]})
	return out


static func blocker(a: Dictionary) -> String:
	var c := find(a.get("item", ""))
	if c.is_empty():
		return "No longer wanted"
	if matching_work(c) < 0:
		return "Needs an unsold %s of quality %d+" % [c["type"], int(c["min_q"])]
	return ""


static func deliver(id: String) -> String:
	var c := find(id)
	var idx := matching_work(c)
	var w: Dictionary = Game.works[idx]
	Game.works.remove_at(idx)
	load("res://scripts/systems/legacy.gd").leave(w, "commission", {"who": c["npc"]})   # day 241
	Game.commissions.erase(c)
	Game.add_money(float(c["fee"]), "commission from %s" % _npc_name(c["npc"]))
	Game.relationships[c["npc"]] = clampi(Game.relationship(c["npc"]) + 10, -100, 100)
	Game.reputation = minf(100.0, Game.reputation + 1.5)
	Game.bump("commission_done")
	Game.bump("earned_commission", int(float(c["fee"])))
	Game.bump("sell_any")
	Game.log_event("Delivered “%s” to %s." % [w["title"], _npc_name(c["npc"])])
	return "%s is delighted with “%s”." % [_npc_name(c["npc"]), w["title"]]


## Journal section (see scripts/ui/journal_sections.gd).
static func journal_section() -> String:
	var lines := journal_lines()
	return "" if lines.is_empty() else "[b]Commissions[/b]\n" + "\n".join(PackedStringArray(lines))


static func journal_lines() -> Array:
	var out := []
	for c in Game.commissions:
		out.append("%s: %s, quality %d+, %s ₣, by day %d (deliver at the café)" % [_npc_name(c["npc"]), c["what"], int(c["min_q"]), Economy.fmt(float(c["fee"])), int(c["due"])])
	return out
