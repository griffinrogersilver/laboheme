extends RefCounted
## Money: works of art as goods, selling, weekly rent, stipends, collections.

const Nature = preload("res://scripts/systems/nature.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Relationships = preload("res://scripts/systems/relationships.gd")
const Making = preload("res://scripts/systems/making.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const HOME_NAMES := ["No fixed abode", "Attic garret", "Two-room flat", "Studio apartment"]
const HOME_RENT_FACTOR := [0.0, 1.0, 1.9, 3.4]
const HOME_SLEEP_QUALITY := [0.55, 0.85, 1.0, 1.15]
## Global income dial, tuned by tools/balance_sim.py (day 23): with 0.3 a new painter in 1872
## earns ~16 ₣/day against 18 ₣/week rent, and no career earns more than ~2.5x another.
const INCOME_SCALE := 0.3


static func fmt(amount: float) -> String:
	return str(int(round(absf(amount)))) if absf(amount) >= 1.0 or amount == 0.0 else "%.1f" % absf(amount)


static func price_mult() -> float:
	return float(Data.era(Game.era_id).get("price_mult", 1.0))


## Day 242: the concierge reads the papers. Each rank after the first puts the rent up by this much,
## so money still matters once you have a name (tuned with tools/balance_sim.py, docs/BALANCE.md).
const RENT_PER_RANK := 0.18


static func weekly_rent() -> float:
	var base := float(Data.era(Game.era_id).get("rent", 20))
	return base * HOME_RENT_FACTOR[Game.home_level] * (1.0 + RENT_PER_RANK * (Game.career_rank - 1)) * HowHard.rent() * Nature.by("rent")


static func home_name() -> String:
	return HOME_NAMES[Game.home_level]


static func sleep_quality() -> float:
	var q: float = HOME_SLEEP_QUALITY[Game.home_level]
	if Game.home_level > 0:
		q += float(furniture_effect("sleep"))
	return q


## Furniture ---------------------------------------------------------------------------------
const FURNITURE_SLOTS := [0, 2, 4, 6]


static func furniture_slots() -> int:
	return FURNITURE_SLOTS[Game.home_level]


## Sum of a numeric furniture effect over owned items (only while you have a home).
static func furniture_effect(key: String) -> float:
	if Game.home_level <= 0:
		return 0.0
	var total := 0.0
	for id in Game.furniture:
		var fx: Dictionary = Data.furniture.get(id, {}).get("effects", {})
		total += float(fx.get(key, 0.0))
	return total


static func furniture_quality_bonus(skill: String) -> float:
	if Game.home_level <= 0:
		return 0.0
	var total := 0.0
	for id in Game.furniture:
		var q: Dictionary = Data.furniture.get(id, {}).get("effects", {}).get("quality", {})
		total += float(q.get(skill, 0.0))
	return total


static func furniture_cost(id: String) -> float:
	return float(Data.furniture.get(id, {}).get("cost", 0.0)) * price_mult()


static func upgrade_cost() -> float:
	var costs := [40.0, 120.0, 300.0]
	if Game.home_level >= 3:
		return -1.0
	return float(costs[Game.home_level]) * price_mult()


## Market demand (day 32) ----------------------------------------------------------------------
## Each work type has a demand level (0.5–1.3, normally 1.0). Your sales saturate the market,
## rival artists of the era sell too, and demand recovers a little every day.
const DEMAND_MIN := 0.5
const DEMAND_MAX := 1.3
## Day 35 retune: 0.15 recovery / 0.06 per sale held a one-sale-a-day painter at ~0.6 demand
## and got them evicted; now one sale a day settles near 0.87, flooding still bites.
const MARKET_RECOVERY := 0.3
const SALE_HIT := 0.04
const SKILL_TO_WORK := {"painting": "painting", "poetry": "poem", "music": "song", "prose": "manuscript"}


static func demand(work_type: String) -> float:
	return float(Game.market.get(work_type, 1.0))


static func demand_word(work_type: String) -> String:
	var d := demand(work_type)
	if d >= 1.1:
		return "strong"
	if d >= 0.9:
		return "steady"
	if d >= 0.7:
		return "weak"
	return "glutted"


static func _shift_demand(work_type: String, delta: float) -> void:
	Game.market[work_type] = clampf(demand(work_type) + delta, DEMAND_MIN, DEMAND_MAX)


const PLURAL := {"story": "stories"}


static func _market_day() -> void:
	# Recovery toward normal.
	for t in Game.market.keys():
		Game.market[t] = demand(t) + (1.0 - demand(t)) * MARKET_RECOVERY
	# Rival artists of this era sell their own work.
	for n in Data.npcs_in_era(Game.era_id):
		if not n.get("rival", false) or n.get("character", "") == Game.character_id or randf() > 0.25:
			continue
		var wt: String = SKILL_TO_WORK.get(Relationships._rival_skill(n["id"]), "painting")
		_shift_demand(wt, -0.02)
		Game.bump("rival_sale")
		if int(Game.rivalry.get(n["id"], 0)) >= 15:
			Events.toast.emit("Your rival %s sold a %s — buyers have one less reason to buy yours." % [n["name"], wt])
	# A good market day now and then.
	if randf() < 0.15:
		var lucky: String = ["painting", "poem", "song", "manuscript", "story"][randi() % 5]
		_shift_demand(lucky, 0.15)
		Events.toast.emit("Collectors are hungry for %s this week." % PLURAL.get(lucky, lucky + "s"))


## Creates a work of the given type using the player's skill, mood and inspiration. Day 240: a plan
## (systems/making.gd) says how it was made: what was risked decides how far luck can carry it.
static func create_work(work_type: String, skill: String, base_value: float, bonus: float = 0.0, plan: Dictionary = {}) -> Dictionary:
	var lvl := Game.skill_level(skill)
	var made: Dictionary = Making.effects(plan)
	bonus += float(Nature.quality(work_type, plan)[0])
	bonus += furniture_quality_bonus(skill)
	bonus += Relationships.rivalry_bonus()
	bonus += float(made["bonus"])
	bonus += load("res://scripts/systems/bargain.gd").stretch_bonus()   # day 245: sleep, supper and company
	var luck := randf_range(-float(made["spread"]), float(made["spread"]))
	var q := (12.0 + lvl * 7.5 + Game.career_rank * 1.5 + bonus) * Needs.work_multiplier()
	q += luck
	q = clampf(q, 1.0, 100.0)
	var value := INCOME_SCALE * base_value * (q / 50.0) * (1.0 + (Game.career_rank - 1) * 0.18) \
		* price_mult() * (1.0 + Game.reputation / 150.0) * float(made["sale"])
	var w := {
		"type": work_type,
		"title": String(plan["title"]) if plan.has("title") else _title_for(work_type),
		"quality": int(q),
		"value": snappedf(value, 0.5),
		"era": Game.era_id,
		"day": Game.day,
	}
	Making.remember(w, plan, luck)
	Game.works.append(w)
	Game.bump("create:" + work_type)
	Game.bump("create_any")
	if int(q) >= 70:
		Game.bump("masterwork")
	var best_key := "best:" + work_type
	if int(q) > Game.count(best_key):
		Game.counters[best_key] = int(q)
	return w


static func _title_for(work_type: String) -> String:
	var titles: Array = []
	for cid in Data.careers:
		var t: Dictionary = Data.careers[cid].get("titles", {})
		if t.has(work_type):
			titles = t[work_type]
			break
	if titles.is_empty():
		return "Untitled"
	# Day 248: a title nothing of yours has yet; and when they've all been used, the next number of one.
	var used := {}
	titles = titles.map(func(x): return String(x).replace("{name}", Game.display_name))
	for w in Game.works + Game.legacy + Game.collection:
		used[String(w.get("title", ""))] = true
	var fresh: Array = titles.filter(func(x): return not used.has(x))
	if not fresh.is_empty():
		return String(fresh[randi() % fresh.size()])
	var base: String = titles[randi() % titles.size()]
	var n := 2
	while used.has("%s No. %d" % [base, n]):
		n += 1
	return "%s No. %d" % [base, n]


static func quality_word(q: int) -> String:
	if q >= 85:
		return "a masterpiece"
	if q >= 65:
		return "excellent"
	if q >= 45:
		return "accomplished"
	if q >= 25:
		return "promising"
	return "clumsy"


static func sell_price(w: Dictionary, loc_id: String) -> float:
	var loc: Dictionary = Data.locations.get(loc_id, {})
	var factor := float(loc.get("buys", {}).get(w["type"], 0.0))
	var charm_bonus := 1.0 + Game.skill_level("charm") * 0.03 + Game.skill_level("commerce") * 0.03
	return snappedf(float(w["value"]) * factor * charm_bonus * demand(w["type"]) * Nature.by("sell", {"kind": w["type"]}), 0.5)


## Day 58: where a work sells best today, as [location id, price] ("" if nowhere buys it).
static func best_buyer(w: Dictionary) -> Array:
	var best := ["", 0.0]
	for loc_id in Data.locations:
		if Data.locations[loc_id].get("buys", {}).has(w["type"]):
			var p := sell_price(w, loc_id)
			if p > float(best[1]):
				best = [loc_id, p]
	return best


static func sellable_here(loc_id: String) -> Array:
	var out := []
	var buys: Dictionary = Data.locations.get(loc_id, {}).get("buys", {})
	for i in Game.works.size():
		var w: Dictionary = Game.works[i]
		if buys.has(w["type"]):
			out.append(i)
	return out


static func sell_work(index: int, loc_id: String) -> void:
	if index < 0 or index >= Game.works.size():
		return
	var w: Dictionary = Game.works[index]
	var price := sell_price(w, loc_id)
	Game.works.remove_at(index)
	Legacy.leave(w, Legacy.way_of_sale(loc_id, w), {"loc": loc_id})   # day 241
	load("res://scripts/systems/table.gd").on_sale(w, price)   # day 243: people like to know what they fetched
	_shift_demand(w["type"], -SALE_HIT)
	Game.add_money(price, "for “%s”" % w["title"])
	Game.reputation = minf(100.0, Game.reputation + (0.5 + w["quality"] / 40.0) * Nature.by("rep"))
	Game.bump("sell:" + w["type"])
	Game.bump("sell_any")
	Game.bump("earned", int(price))
	Game.log_event("Sold “%s” for %s ₣." % [w["title"], fmt(price)])
	Game.advance_time(20)


## Patron / dealer collections ----------------------------------------------------------

static func buy_for_collection(title: String, artist: String, price: float) -> void:
	Game.money -= price
	Game.collection.append({"title": title, "artist": artist, "value": price, "bought": price})
	Game.bump("collect")


static func collection_value() -> float:
	var total := 0.0
	for c in Game.collection:
		total += float(c["value"])
	return total


static func sell_from_collection(index: int) -> void:
	if index < 0 or index >= Game.collection.size():
		return
	var c: Dictionary = Game.collection[index]
	Game.collection.remove_at(index)
	var price := float(c["value"]) * demand("painting")
	_shift_demand("painting", -0.04)
	Game.add_money(price, "selling %s's “%s”" % [c["artist"], c["title"]])
	Game.bump("sell:collection")
	Game.bump("earned", int(price))
	Game.advance_time(30)


## Day 241: an eviction puts everything on the landing. One work doesn't make it to the street.
static func _lose_on_the_landing() -> void:
	if Game.works.is_empty():
		return
	var i := randi() % Game.works.size()
	var w: Dictionary = Game.works[i]
	Game.works.remove_at(i)
	Legacy.leave(w, "evicted", {"loc": "home"})
	Events.toast.emit("“%s” was on the landing. It isn't now." % w["title"])


## Daily upkeep at midnight ---------------------------------------------------------------

static func daily_upkeep() -> void:
	# Stipends (family money, allowances, journalism retainers).
	var stipend := float(Data.characters.get(Game.character_id, {}).get("daily_income", 0.0))
	stipend += float(Data.career(Game.career_id).get("daily_income", 0.0)) * Game.career_rank
	if stipend > 0.0:
		Game.money += stipend * price_mult()
	# Art appreciates; patrons' eyes make it appreciate faster.
	var eye := 0.004 + Game.skill_level("commerce") * 0.0015
	if Game.career_id == "patron":
		eye += 0.004
	for c in Game.collection:
		c["value"] = snappedf(float(c["value"]) * (1.0 + eye + randf_range(-0.004, 0.006)), 0.5)
	# Furniture: morning inspiration from books and a piano, warmth from the stove.
	if Game.home_level > 0:
		for id in Game.furniture:
			var daily: Dictionary = Data.furniture.get(id, {}).get("effects", {}).get("daily", {})
			for k in daily:
				Game.change_need(k, float(daily[k]))
	Relationships.daily()
	Nature.morning()
	_market_day()
	# Fame fades a little if you are idle.
	Game.reputation = maxf(0.0, Game.reputation - 0.15)
	# Rent is due every 7th day.
	if Game.day % 7 == 1 and Game.day > 1 and Game.home_level > 0:
		_collect_rent()


static func _collect_rent() -> void:
	var rent := weekly_rent()
	if Game.money >= rent:
		Game.money -= rent
		Game.rent_arrears = 0
		Events.toast.emit("Rent paid: %s ₣ to the concierge." % fmt(rent))
		Game.log_event("Paid %s ₣ rent." % fmt(rent))
	elif HowHard.first("rent"):   # day 250: the first time can't hurt
		HowHard.used("rent")
		Events.story_card.emit("The concierge, on the stairs", "It's Monday, and the rent is %s ₣. You have %s ₣.\n\nShe looks at you, and at your shoes. “This once,” she says. “After this it's twice late, and out you go.”%s" % [fmt(rent), fmt(Game.money),
			"" if HowHard.puts_you_out(99) else " She has never put anybody out. She doesn't like it known."])
		Game.log_event("The concierge let the rent go, once.")
	else:
		Game.rent_arrears += 1
		if HowHard.puts_you_out(Game.rent_arrears):
			Game.home_level = 0
			Game.rent_arrears = 0
			Game.bump("evicted")
			_lose_on_the_landing()
			Game.log_event("Evicted by the concierge.")
			Events.story_card.emit("Evicted!", "The concierge has had enough. Your few belongings are on the landing and the lock has been changed.\n\nYou can sleep rough on a park bench, or save up and rent a garret again at your old door.")
		else:
			Events.toast.emit(("You can't pay the rent (%s ₣). “Next week,” says the concierge, “or the landing.” %s" % [fmt(rent), load("res://scripts/systems/pay_in_kind.gd").hint()]).strip_edges())   # day 249: there's a way out for everybody
			Game.log_event("Missed the rent.")
