extends RefCounted
## Clock and calendar. One in-game day runs 24h; the waking day is normally 07:00–02:00.
## Crossing midnight triggers daily upkeep (stipends, rent, art appreciation, events).

const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const RandomEvents = preload("res://scripts/systems/random_events.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Exhibitions = preload("res://scripts/systems/exhibitions.gd")
const Commissions = preload("res://scripts/systems/commissions.gd")
const Apprentice = preload("res://scripts/systems/apprentice.gd")
const SeasonReview = preload("res://scripts/systems/season_review.gd")
const Collection = preload("res://scripts/systems/collection.gd")
const LifeThreads = preload("res://scripts/systems/life_threads.gd")

const DAY_NAMES := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
const EXHAUSTION_HOUR := 2


static func advance(minutes: int, sleeping: bool) -> void:
	var remaining := minutes
	while remaining > 0:
		var step := mini(remaining, 30)
		remaining -= step
		Needs.decay(step, sleeping)
		var before := Game.minute
		Game.minute += step
		if Game.minute >= 24 * 60:
			Game.minute -= 24 * 60
			_new_day()
		# Staying awake past 02:00 makes you collapse wherever you are.
		if not sleeping and before < EXHAUSTION_HOUR * 60 and Game.minute >= EXHAUSTION_HOUR * 60 and Game.minute < 6 * 60:
			Needs.pass_out("You collapse from exhaustion in the small hours.")
			return
		if not sleeping and Game.needs["energy"] <= 0.0:
			Needs.pass_out("You are too exhausted to stand and fall asleep on the spot.")
			return
		if Game.needs["health"] <= 0.0:
			Needs.collapse()
			return


static func _new_day() -> void:
	Game.day += 1
	Game.talked_today = {}
	Weather.roll_daily()
	Economy.daily_upkeep()
	Exhibitions.judge_day()
	Commissions.daily()
	Apprentice.daily()
	SeasonReview.daily()
	Collection.weekly()
	RandomEvents.roll_daily()
	LifeThreads.daily()
	Events.day_started.emit(Game.day)


static func weekday() -> String:
	return DAY_NAMES[(Game.day - 1) % 7]


static func clock_text() -> String:
	var h := Game.minute / 60
	var m := Game.minute % 60
	return "%s %02d:%02d" % [weekday().substr(0, 3), h, m]


static func is_night() -> bool:
	return Game.minute >= 21 * 60 or Game.minute < 6 * 60


## Minutes from now until the next 07:00.
static func minutes_until_morning() -> int:
	var target := 7 * 60
	if Game.minute < target:
		return target - Game.minute
	return 24 * 60 - Game.minute + target
