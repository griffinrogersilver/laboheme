extends "res://scripts/gallery/art_level.gd"
## Day 206: A Table at the Flore (inspired by Simone de Beauvoir; an original level). In the cold
## winters of the Occupation the Café de Flore had a stove, and Beauvoir wrote there all day. Keep
## your pen moving: hold E to write. Acquaintances cross the room to your table; turn to face one
## (press toward them) and they nod and leave. Anyone who reaches you stops the writing a while.

const PAGES_NEED := 30.0
const TABLE := Vector2(320, 230)

var pages := 0.0
var visitors: Array = []    # each: {pos: Vector2, from: Vector2}
var _spawn := 2.0
var _stopped := 0.0
var facing := Vector2.ZERO


func _step(delta: float, dir: Vector2, act: bool) -> void:
	_stopped = maxf(0.0, _stopped - delta)
	if dir.length() > 0.5:
		facing = dir.normalized()
	_spawn -= delta
	if _spawn <= 0.0:
		_spawn = rng.randf_range(1.8, 3.2)
		var side := rng.randi() % 4
		var from: Vector2 = [Vector2(-10, rng.randf_range(120, 330)), Vector2(W + 10, rng.randf_range(120, 330)),
			Vector2(rng.randf_range(40, 600), 110), Vector2(rng.randf_range(40, 600), H + 10)][side]
		visitors.append({"pos": from})
	for v in visitors:
		var p: Vector2 = v["pos"]
		var to_me := TABLE - p
		p += to_me.normalized() * 55.0 * delta
		v["pos"] = p
		if facing != Vector2.ZERO and facing.dot((p - TABLE).normalized()) > 0.85 and p.distance_to(TABLE) < 170.0:
			v["gone"] = true
		elif p.distance_to(TABLE) < 18.0:
			v["gone"] = true
			_stopped = 2.0
	visitors = visitors.filter(func(v): return not v.get("gone", false))
	if act and _stopped <= 0.0:
		pages += delta


func autopilot() -> Array:
	var near := Vector2(-1, -1)
	var d := INF
	for v in visitors:
		var p: Vector2 = v["pos"]
		if p.distance_to(TABLE) < 170.0 and p.distance_to(TABLE) < d:
			d = p.distance_to(TABLE)
			near = p
	if near.x >= 0.0:
		return [(near - TABLE).normalized(), true]
	return [Vector2.ZERO, true]


func _progress() -> float:
	return minf(1.0, pages / PAGES_NEED)


func _done() -> bool:
	return pages >= PAGES_NEED


func _draw_level() -> void:
	draw_rect(Rect2(0, 16, W, 92), Color("#d8c9a8"))
	draw_string(get_theme_default_font(), Vector2(0, 74), "CAFÉ DE FLORE", HORIZONTAL_ALIGNMENT_CENTER, W, 22, Color("#2e4a36"))
	draw_rect(Rect2(0, 108, W, H - 108), Color("#7a5c40"))
	for x in range(0, 640, 32):
		draw_line(Vector2(x, 108), Vector2(x, H), Color("#6c5038"), 1.0)
	# Mirrors and moleskin banquettes along the back, round marble tables about the room.
	for x in range(20, 620, 120):
		draw_rect(Rect2(x, 112, 90, 26), Color("#b8c4c8"))
		draw_rect(Rect2(x, 112, 90, 26), Color("#8a6a3a"), false, 2.0)
	draw_rect(Rect2(0, 138, W, 10), Color("#7a2a2a"))
	for tp in [Vector2(90, 190), Vector2(180, 300), Vector2(470, 300), Vector2(520, 220), Vector2(110, 320)]:
		draw_circle(tp, 13, Color("#e2ddd2"))
		draw_circle(tp + Vector2(-18, 4), 5, Color("#3a2a20"))
		draw_circle(tp + Vector2(18, 4), 5, Color("#3a2a20"))
		draw_rect(Rect2(tp.x - 2, tp.y - 10, 4, 6), Color("#f4f0e4"))   # a coffee cup
	var waiter := Vector2(320 + sin(t * 0.5) * 220.0, 168)
	draw_circle(waiter + Vector2(0, -10), 4, Color("#e2c4a4"))
	draw_rect(Rect2(waiter.x - 5, waiter.y - 6, 10, 14), Color("#141414"))
	draw_rect(Rect2(waiter.x - 5, waiter.y + 2, 10, 6), Color("#f4f0e4"))   # the long apron
	draw_rect(Rect2(570, 140, 30, 50), Color("#2a2a2a"))   # the stove
	draw_line(Vector2(585, 140), Vector2(585, 110), Color("#2a2a2a"), 4.0)
	draw_circle(Vector2(585, 176), 6, Color("#e8762a"))
	for v in visitors:
		var p: Vector2 = v["pos"]
		draw_circle(p + Vector2(0, -10), 4, Color("#e2c4a4"))
		draw_rect(Rect2(p.x - 5, p.y - 6, 10, 14), Color("#3a3a4a"))
	draw_circle(TABLE, 22, Color("#e8e2d2"))
	for i in mini(12, int(pages / 2.5)):
		draw_rect(Rect2(TABLE.x - 12 + i, TABLE.y - 8 - i, 12, 16), Color("#fbf8ee"))
	draw_circle(TABLE + Vector2(0, 26), 6, Color("#e8c8a8"))
	draw_rect(Rect2(TABLE.x - 6, TABLE.y + 30, 12, 14), Color("#5a2a3a"))
	if facing != Vector2.ZERO:
		draw_line(TABLE + Vector2(0, 26), TABLE + Vector2(0, 26) + facing * 30.0, Color(1, 0.9, 0.6, 0.6), 2.0)
	var msg := "%d / %d pages" % [int(pages), int(PAGES_NEED)]
	if _stopped > 0.0:
		msg += "   · someone wants to talk"
	draw_string(get_theme_default_font(), Vector2(6, 30), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#2a2028"))
