extends RefCounted
## Seasons and weather (data/weather.json). Seasons last `days_per_season` days, starting in
## spring. Each morning the weather is rolled from the season's weights. Weather changes needs
## hour by hour, can stop outdoor work, and drives the on-screen rain, snow and fog.

const SEASONS := ["Spring", "Summer", "Autumn", "Winter"]


static func season() -> String:
	var per := int(Data.weather.get("days_per_season", 14))
	return SEASONS[int((Game.day - 1) / per) % 4]


static func current() -> Dictionary:
	return Data.weather.get("types", {}).get(Game.weather, {})


static func label() -> String:
	return "%s · %s" % [season(), current().get("name", Game.weather)]


## The season's weather odds, multiplied by the era's climate (data/eras.json "climate").
static func climate_weights() -> Dictionary:
	var base: Dictionary = Data.weather.get("seasons", {}).get(season(), {})
	var climate: Dictionary = Data.era(Game.era_id).get("climate", {})
	var out := {}
	for k in base:
		out[k] = float(base[k]) * float(climate.get(k, 1.0))
	return out


static func roll_daily() -> void:
	var weights := climate_weights()
	var total := 0.0
	for k in weights:
		total += float(weights[k])
	if total <= 0.0:
		Game.weather = "clear"
		return
	var pick := randf() * total
	var chosen := "clear"
	for k in weights:
		pick -= float(weights[k])
		if pick <= 0.0:
			chosen = k
			break
	var changed := chosen != Game.weather
	Game.weather = chosen
	Game.bump("weather:" + chosen)
	var t: String = current().get("toast", "")
	if changed and t != "":
		Events.toast.emit(t)
	# Winter heating: firewood costs a little each day unless you own a stove.
	if season() == "Winter" and Game.home_level > 0 and not Game.furniture.has("stove"):
		var cost := float(Data.weather.get("winter_heating", 1.0)) * float(Data.era(Game.era_id).get("price_mult", 1.0))
		Game.money = maxf(0.0, Game.money - cost)


## Needs change per waking hour from today's weather.
static func apply_hourly(hours: float) -> void:
	var h: Dictionary = current().get("hourly", {})
	for k in h:
		Game.change_need(k, float(h[k]) * hours)


static func outdoor_blocked() -> bool:
	return current().get("outdoor_work", true) == false


## Returns a reason when today's weather stops this action, else "".
static func blocks(a: Dictionary) -> String:
	if not outdoor_blocked():
		return ""
	if a.get("weather", "") == "dry":
		return "Not in this weather (%s)" % current().get("name", "")
	if not (a.has("produce") or a.has("earn")):
		return ""
	var at: String = a.get("location", "")
	if Data.is_outdoor(at):
		return "Too wet or cold to work outdoors (%s)" % current().get("name", "")
	return ""


## The era palette adjusted for the season (greener summers, autumn leaves, snowy winters).
static func seasonal_palette(base: Dictionary) -> Dictionary:
	var pal := base.duplicate()
	var tweak: Dictionary = Data.weather.get("season_palette", {}).get(season(), {})
	for k in tweak:
		if k != "tint_mul":
			pal[k] = tweak[k]
	return pal


static func tint_multiplier() -> Color:
	var tweak: Dictionary = Data.weather.get("season_palette", {}).get(season(), {})
	var c := Color(tweak.get("tint_mul", "#ffffff"))
	var dark := float(current().get("dark", 0.0))
	if current().get("particles", "") == "rain":
		dark = maxf(dark, 0.12)
	return c.darkened(dark)
