extends RefCounted

const Nature = preload("res://scripts/systems/nature.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")
## Needs decay and their consequences. All needs run 0–100.

# Change per game hour while awake.
const AWAKE_RATES := {"hunger": -5.0, "energy": -4.5, "social": -2.5, "inspiration": -1.5}
# While sleeping: energy restores (scaled by bed quality), hunger falls slowly.
const SLEEP_RATES := {"hunger": -2.0, "energy": 12.0, "social": -0.5, "inspiration": 0.5}


static func decay(minutes: int, sleeping: bool) -> void:
	var hours := minutes / 60.0
	var rates: Dictionary = SLEEP_RATES if sleeping else AWAKE_RATES
	for k in rates:
		var r: float = rates[k]
		if r < 0.0:
			r *= HowHard.fall() * Nature.by("fall", {"need": k})   # day 250
		if sleeping and k == "energy":
			r *= Game.sleep_quality
		Game.change_need(k, r * hours)
	if not sleeping:
		Weather.apply_hourly(hours)
	# Health drifts up when you are fed and rested, down when neglected.
	var h := 0.6
	if Game.needs["hunger"] < 15.0:
		h -= 4.0
	if Game.needs["energy"] < 10.0:
		h -= 2.0
	if Game.needs["social"] < 10.0:
		h -= 0.5
	Game.change_need("health", h * hours)


static func mood() -> float:
	var total := 0.0
	for k in Game.NEED_KEYS:
		total += float(Game.needs.get(k, 0.0))
	return total / Game.NEED_KEYS.size()


static func mood_label() -> String:
	var m := mood()
	if m >= 80.0:
		return "Euphoric"
	if m >= 62.0:
		return "Content"
	if m >= 45.0:
		return "Restless"
	if m >= 28.0:
		return "Melancholy"
	return "Despairing"


## Multiplier applied to the quality of creative work.
static func work_multiplier() -> float:
	var m := 0.6 + mood() / 250.0
	if Game.needs["inspiration"] < 15.0:
		m *= 0.6
	return m


static func sleep(minutes: int, quality: float) -> void:
	Game.sleep_quality = quality
	Game.advance_time(minutes, true)
	Game.sleep_quality = 1.0


static func pass_out(message: String) -> void:
	Events.toast.emit(message)
	Game.change_need("health", -8.0)
	Game.bump("passed_out")
	Game.log_event("Passed out.")
	var mins := 6 * 60
	sleep(mins, 0.6)


static func collapse() -> void:
	Game.bump("hospital")
	Game.log_event("Collapsed and spent two days recovering at the Hôtel-Dieu.")
	Events.story_card.emit("Hôtel-Dieu", "You collapse in the street and wake in a hospital ward run by stern nuns. Two days pass. The bill takes a quarter of your money.\n\nEat. Sleep. Paris will still be here.")
	Game.money = Game.money * 0.75
	Game.needs["health"] = 55.0
	Game.needs["hunger"] = 60.0
	Game.needs["energy"] = 70.0
	Game.skip_days(2)
