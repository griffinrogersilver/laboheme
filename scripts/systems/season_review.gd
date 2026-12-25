extends RefCounted
## The season in review (day 49; fees and prizes counted since day 51): on the first morning of each new season a card sums up the
## one just ended — works made and sold, shows, commissions, money from sales, memoirs written.
## Counters are compared with a snapshot taken at the start of the season (Game.season_base).

const Weather = preload("res://scripts/systems/weather.gd")

const KEYS := ["create_any", "sell_any", "exhibit_accepted", "exhibit_refused", "commission_done", "earned", "earned_commission", "earned_prize",
	"collect", "commission", "sell:collection", "stall_sales", "salon"]   # day 249: what collectors and dealers do


static func snapshot() -> void:
	var base := {"memoirs": Game.memoirs.size(), "day": Game.day}
	for k in KEYS:
		base[k] = Game.count(k)
	Game.season_base = base


## Called each morning, after the day has advanced.
static func daily() -> void:
	var per := int(Data.weather.get("days_per_season", 14))
	if Game.season_base.is_empty():
		snapshot()
		return
	for k in KEYS:
		if not Game.season_base.has(k):   # day 249: a season begun in an older version
			Game.season_base[k] = Game.count(k)
	if (Game.day - 1) % per != 0 or Game.day <= 1:
		return
	var text := summary()
	snapshot()
	Events.story_card.emit("The season in review", text)
	Game.bump("season_review")


## What changed since the snapshot, in a few plain lines.
static func summary() -> String:
	var b: Dictionary = Game.season_base
	var d := {}
	for k in KEYS:
		d[k] = Game.count(k) - int(b.get(k, Game.count(k)))   # a key the season didn't start with counts from now
	var ended: String = Weather.SEASONS[(int((Game.day - 2) / int(Data.weather.get("days_per_season", 14))) + 4) % 4]
	var lines := PackedStringArray()
	lines.append("%s is over. Since day %d:" % [ended, int(b.get("day", 1))])
	var bought: int = d["collect"] + d["commission"]
	var pictures: int = bought + d["sell:collection"]
	if d["create_any"] + d["sell_any"] > 0 or not ["patron", "vendor"].has(Game.career_id):
		lines.append("• %d works made, %d sold, %s ₣ from sales" % [d["create_any"], d["sell_any"], str(d["earned"])])
	if pictures > 0:
		lines.append("• %d picture%s bought, %d sold" % [bought, "" if bought == 1 else "s", d["sell:collection"]] + (", %s ₣ from sales" % str(d["earned"]) if d["sell_any"] == 0 and d["earned"] > 0 else ""))
	if d["stall_sales"] > 0:
		lines.append("• %d sale%s at your stall" % [d["stall_sales"], "" if d["stall_sales"] == 1 else "s"])
	if d["salon"] > 0:
		lines.append("• %d evening%s at your house" % [d["salon"], "" if d["salon"] == 1 else "s"])
	if d["exhibit_accepted"] + d["exhibit_refused"] > 0:
		lines.append("• exhibitions: %d accepted, %d refused" % [d["exhibit_accepted"], d["exhibit_refused"]])
	if d["commission_done"] > 0:
		lines.append("• %d commission%s delivered, %s ₣ in fees" % [d["commission_done"], "" if d["commission_done"] == 1 else "s", str(d["earned_commission"])])
	if d["earned_prize"] > 0:
		lines.append("• %s ₣ in prize money" % str(d["earned_prize"]))
	var mem := Game.memoirs.size() - int(b.get("memoirs", 0))
	if mem > 0:
		lines.append("• %d new page%s in your memoirs" % [mem, "" if mem == 1 else "s"])
	if d["create_any"] + d["sell_any"] + pictures + d["stall_sales"] + d["salon"] == 0:
		lines.append("A quiet season. Paris will still be here.")
	return "\n".join(lines)
