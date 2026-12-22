extends "res://scripts/gallery/art_level.gd"
## Day 206: The Lecture (inspired by Jean-Paul Sartre's talk at the Club Maintenant, 29 October
## 1945; an original level). So many people came to hear him that the hall was jammed, chairs
## broke and he could barely reach the front. Squeeze through the crowd to the lectern: walk
## into a gap and people shuffle aside; push against someone and you stall. Three doors, three
## crowds: the street, the stairs, the hall.

const SPEED := 70.0
const ROUNDS := 3
const LECTERN := Vector2(600, 230)

var me := Vector2(40, 230)
var crowd: Array = []      # each: Vector2
var round_no := 0
var _stall := 0.0


func _setup() -> void:
	_fill()


func _fill() -> void:
	crowd.clear()
	me = Vector2(40, 230)
	var n := 40 + round_no * 15
	for i in n:
		crowd.append(Vector2(rng.randf_range(90, 560), rng.randf_range(120, 340)))


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_stall = maxf(0.0, _stall - delta)
	var speed := SPEED * (0.25 if _stall > 0.0 else 1.0)
	var next := (me + dir * speed * delta).clamp(Vector2(12, 116), Vector2(W - 12, H - 10))
	for i in crowd.size():
		var c: Vector2 = crowd[i]
		var d := c.distance_to(next)
		if d < 14.0:
			# People shuffle out of your way, sideways, a little at a time.
			var away := (c - next).normalized()
			if away == Vector2.ZERO:
				away = Vector2.UP
			crowd[i] = (c + away * 30.0 * delta).clamp(Vector2(80, 116), Vector2(570, H - 10))
			if d < 8.0:
				_stall = 0.25
	me = next
	if me.distance_to(LECTERN) < 20.0:
		round_no += 1
		if round_no < ROUNDS:
			_fill()


func autopilot() -> Array:
	var to := (LECTERN - me).normalized()
	# Lean around whoever is straight ahead.
	for c in crowd:
		var rel: Vector2 = (c as Vector2) - me
		if rel.length() < 22.0 and rel.normalized().dot(to) > 0.7:
			return [(to + Vector2(-to.y, to.x) * signf(rel.cross(to) + 0.001)).normalized(), false]
	return [to, false]


func _progress() -> float:
	var part := 0.0
	if round_no < ROUNDS:
		part = clampf((me.x - 40.0) / (LECTERN.x - 40.0), 0.0, 0.95) / ROUNDS
	return minf(1.0, float(round_no) / ROUNDS + part)


func _done() -> bool:
	return round_no >= ROUNDS


func _draw_level() -> void:
	var names := ["Boulevard Saint-Germain", "The stairs", "The hall"]
	draw_rect(Rect2(0, 16, W, 96), Color("#3a3a40"))
	draw_string(get_theme_default_font(), Vector2(0, 70), "CLUB MAINTENANT · %s" % names[mini(round_no, ROUNDS - 1)], HORIZONTAL_ALIGNMENT_CENTER, W, 14, Color("#e8dcc0"))
	draw_rect(Rect2(0, 112, W, H - 112), Color("#8a7a62"))
	# Rows of chairs, some already broken in the crush; lamps along the wall.
	for row in 4:
		for x in range(110, 560, 34):
			var y := 140 + row * 54
			var broken := (x / 34 + row + round_no) % 7 == 0
			draw_rect(Rect2(x, y, 14, 4), Color("#5a3a24"))
			draw_line(Vector2(x + 1, y + 4), Vector2(x + 1 + (6 if broken else 0), y + 12), Color("#5a3a24"), 2.0)
			draw_line(Vector2(x + 13, y + 4), Vector2(x + 13, y + 12), Color("#5a3a24"), 2.0)
	for x in range(40, 640, 150):
		draw_circle(Vector2(x, 118), 4, Color("#f2dc9a"))
		draw_circle(Vector2(x, 118), 16, Color(1, 0.9, 0.6, 0.12))
	draw_rect(Rect2(LECTERN.x - 10, LECTERN.y - 14, 20, 28), Color("#4a3624"))
	for c in crowd:
		var p: Vector2 = c
		draw_circle(p + Vector2(0, -9), 4, Color("#d8b898"))
		draw_rect(Rect2(p.x - 5, p.y - 5, 10, 13), Color("#2e2e36") if int(p.x) % 3 else Color("#4a3e36"))
	draw_circle(me + Vector2(0, -9), 4, Color("#e2c4a4"))
	draw_rect(Rect2(me.x - 5, me.y - 5, 10, 13), Color("#1a1a20"))
	draw_circle(me + Vector2(2, -9), 1.5, Color("#c8c8c8"))   # spectacles, just
	var msg := "%d / %d rooms crossed" % [round_no, ROUNDS]
	if _stall > 0.0:
		msg += "   · pardon, pardon…"
	draw_string(get_theme_default_font(), Vector2(6, 30), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#e8dcc0"))
