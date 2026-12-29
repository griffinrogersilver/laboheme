extends RefCounted
## How fast the clock runs by itself (28 December: "we want to add more options"). Everything you do takes the time it
## says it takes, at any of these: painting for three hours is three hours. This is only the time that goes by while you
## walk about and look, and paused, none does: you can still walk, read, talk and work.
##   Pace.step(1), Pace.step(-1)     the next one up or down
##   Pace.toggle()                   paused, or back to what it was
## State: Game.speed, saved with the life.

const ALL := [[0.0, "Paused"], [0.25, "Slow"], [0.5, "Easy"], [1.0, "Normal"], [2.0, "Fast"], [4.0, "Very fast"]]

static var _before := 1.0


## Where we are in the list: the nearest, so a life saved at any speed has a name.
static func at(speed: float = -1.0) -> int:
	var v := Game.speed if speed < 0.0 else speed
	var best := 0
	for i in ALL.size():
		if absf(float(ALL[i][0]) - v) < absf(float(ALL[best][0]) - v):
			best = i
	return best


static func name_of(speed: float = -1.0) -> String:
	return String(ALL[at(speed)][1])


static func paused() -> bool:
	return Game.speed <= 0.0


static func choose(speed: float) -> void:
	if Game.speed > 0.0:
		_before = Game.speed
	Game.speed = speed
	if speed <= 0.0 and Game.hints_enabled and not Game.hints_seen.has("paused"):
		Game.hints_seen["paused"] = true
		Events.toast.emit("The clock's stopped. You can still walk, read and talk; time only passes when you do something.")
	Events.stats_changed.emit()


static func step(d: int) -> void:
	choose(float(ALL[clampi(at() + d, 0, ALL.size() - 1)][0]))


static func toggle() -> void:
	choose(_before if paused() else 0.0)
