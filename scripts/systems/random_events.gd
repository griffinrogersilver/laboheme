extends RefCounted
## Era-flavoured daily events. At each midnight there is a chance one fires; its card is
## shown when the UI next has a moment.

const DAILY_CHANCE := 0.4


static func roll_daily() -> void:
	if randf() > DAILY_CHANCE:
		return
	var pool := []
	var total := 0.0
	for e in Data.events:
		var eras: Array = e.get("eras", ["all"])
		if not (eras.has("all") or eras.has(Game.era_id)):
			continue
		var careers: Array = e.get("careers", [])
		if not careers.is_empty() and not careers.has(Game.career_id):
			continue
		if e.has("min_money") and Game.money < float(e["min_money"]):
			continue
		pool.append(e)
		total += float(e.get("weight", 1.0))
	if pool.is_empty():
		return
	var pick := randf() * total
	for e in pool:
		pick -= float(e.get("weight", 1.0))
		if pick <= 0.0:
			apply(e)
			return
	apply(pool[pool.size() - 1])


static func apply(e: Dictionary) -> void:
	var fx: Dictionary = e.get("effects", {})
	if fx.has("money"):
		var amt := float(fx["money"]) * float(Data.era(Game.era_id).get("price_mult", 1.0))
		Game.money = maxf(0.0, Game.money + amt)
	var nd: Dictionary = fx.get("needs", {})
	for k in nd:
		Game.change_need(k, float(nd[k]))
	if fx.has("rep"):
		Game.reputation = clampf(Game.reputation + float(fx["rep"]), 0.0, 100.0)
	var xp: Dictionary = fx.get("xp", {})
	for s in xp:
		Game.add_skill_xp(s, int(xp[s]))
	if fx.has("stock"):
		Game.stock = maxi(0, Game.stock + int(fx["stock"]))
	Game.bump("event:" + e.get("id", "?"))
	Game.log_event(e.get("title", "Something happened."))
	Events.story_card.emit(e.get("title", "News"), e.get("text", ""))
