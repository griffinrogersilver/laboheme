extends "res://scripts/gallery/art_level.gd"
## Day 206: Sheet Music (inspired by Josephine Baker's work for the French Resistance; an
## original level). During the war Baker carried intelligence across borders on tour, written
## in invisible ink on her sheet music. Cross the station hall to the train with the music
## case: the inspectors' lamps sweep the floor; stay out of their light. Caught in it, you
## smile, sign an autograph and start again from the door. Three stations: Paris, Lisbon,
## Marseille.

const SPEED := 95.0
const REACH := 125.0
const ROUNDS := 3
const START := Vector2(30, 240)
const TRAIN := Rect2(600, 140, 30, 200)

var me := START
var round_no := 0
var lamps: Array = []     # each: {pos: Vector2, angle: float, speed: float}
var _caught := 0.0
var autographs := 0


func _setup() -> void:
	_station()


func _station() -> void:
	me = START
	lamps.clear()
	for i in 2 + round_no:
		lamps.append({"pos": Vector2(190 + i * (360.0 / (2 + round_no)), 124 if i % 2 == 0 else 346),
			"angle": rng.randf() * TAU, "speed": rng.randf_range(0.45, 0.75) * (1 if i % 2 == 0 else -1)})


func lit(p: Vector2, ahead: float = 0.0) -> bool:
	for l in lamps:
		var rel: Vector2 = p - (l["pos"] as Vector2)
		var a := float(l["angle"]) + float(l["speed"]) * ahead
		if rel.length() < REACH and absf(wrapf(rel.angle() - a, -PI, PI)) < 0.24:
			return true
	return false


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	for l in lamps:
		l["angle"] = float(l["angle"]) + float(l["speed"]) * delta
	if _caught > 0.0:
		_caught -= delta
		if _caught <= 0.0:
			me = START
		return
	me = (me + dir * SPEED * delta).clamp(Vector2(12, 124), Vector2(W - 12, H - 12))
	if lit(me):
		_caught = 1.0
		autographs += 1
	elif TRAIN.grow(4).has_point(me):
		round_no += 1
		if round_no < ROUNDS:
			_station()


func autopilot() -> Array:
	if _caught > 0.0:
		return [Vector2.ZERO, false]
	var goal := TRAIN.get_center()
	var best := Vector2.ZERO
	var best_score := -INF
	for i in 9:
		var d := Vector2.ZERO if i == 8 else Vector2.RIGHT.rotated(TAU * i / 8.0)
		var safe := true
		for k in range(0, 6):
			if lit(me + d * SPEED * 0.1 * k, 0.1 * k + 0.05):
				safe = false
		var score := -(me + d * 20.0).distance_to(goal) - (0.0 if safe else 10000.0)
		if score > best_score:
			best_score = score
			best = d
	return [best, false]


func _progress() -> float:
	var part := 0.0
	if round_no < ROUNDS:
		part = clampf((me.x - START.x) / (TRAIN.position.x - START.x), 0.0, 0.95) / ROUNDS
	return clampf(float(round_no) / ROUNDS + part - 0.03 * autographs, 0.0, 1.0)


func _done() -> bool:
	return round_no >= ROUNDS


func _draw_level() -> void:
	var names := ["Gare Saint-Lazare, Paris", "Rossio, Lisbon", "Gare Saint-Charles, Marseille"]
	draw_rect(Rect2(0, 16, W, 104), Color("#5a5048"))
	for x in range(0, 640, 40):
		draw_line(Vector2(x, 16), Vector2(x + 20, 120), Color("#6a6058"), 2.0)
	draw_string(get_theme_default_font(), Vector2(0, 80), names[mini(round_no, ROUNDS - 1)], HORIZONTAL_ALIGNMENT_CENTER, W, 14, Color("#f0e6d0"))
	draw_rect(Rect2(0, 120, W, H - 120), Color("#3a3630"))
	draw_rect(TRAIN, Color("#2a4a3a"))
	for y in range(150, 340, 40):
		draw_rect(Rect2(TRAIN.position.x + 6, y, 18, 14), Color("#e8c46a"))
	for l in lamps:
		var p: Vector2 = l["pos"]
		var a := float(l["angle"])
		draw_colored_polygon(PackedVector2Array([p, p + Vector2.RIGHT.rotated(a - 0.24) * REACH, p + Vector2.RIGHT.rotated(a + 0.24) * REACH]),
			Color(1.0, 0.95, 0.7, 0.28))
		draw_arc(p, REACH, a - 0.24, a + 0.24, 8, Color(1.0, 0.95, 0.7, 0.4), 1.0)
		draw_circle(p, 6, Color("#1a1a1a"))
		draw_circle(p + Vector2(0, -10), 4, Color("#c8a888"))
	draw_circle(me + Vector2(0, -10), 4, Color("#8a5a3a"))
	draw_colored_polygon(PackedVector2Array([me + Vector2(-5, -6), me + Vector2(5, -6), me + Vector2(8, 8), me + Vector2(-8, 8)]), Color("#e8e0d0"))
	draw_rect(Rect2(me.x + 6, me.y - 2, 8, 6), Color("#6a3a1a"))   # the music case
	var msg := "%d / %d stations" % [round_no, ROUNDS]
	if _caught > 0.0:
		msg += "   · an inspector wants an autograph"
	draw_string(get_theme_default_font(), Vector2(6, 30), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#f0e6d0"))
