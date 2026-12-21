extends "res://scripts/gallery/art_level.gd"
## Day 206: A Dream at Portlligat (inspired by Dalí's surrealism; an original level that uses
## none of his pictures or signature images). Dalí lived and painted at Portlligat, by the
## rocks of Cap de Creus. Here the beach is the floor and the sea hangs overhead as the ceiling:
## press E to swap which one you fall toward, and steer through the air to gather the keys
## that drift between them before the dream ends.

const RUN := 120.0
const GRAVITY := 420.0
const FLOOR := 316.0
const CEILING := 56.0
const KEYS := 12

var me := Vector2(80, FLOOR)
var vy := 0.0
var up := false             # falling toward the sea overhead
var keys: Array = []        # each: Vector2, or Vector2(-1, -1) once taken
var taken := 0
var _was_down := false


func _setup() -> void:
	keys.clear()
	for i in KEYS:
		keys.append(Vector2(rng.randf_range(40, W - 40), rng.randf_range(CEILING + 40, FLOOR - 40)))


func resting() -> bool:
	return (not up and me.y >= FLOOR) or (up and me.y <= CEILING)


func _step(delta: float, dir: Vector2, act: bool) -> void:
	if act and not _was_down:
		up = not up
	_was_down = act
	me.x = clampf(me.x + dir.x * RUN * delta, 12, W - 12)
	vy += (-GRAVITY if up else GRAVITY) * delta
	me.y += vy * delta
	if me.y >= FLOOR:
		me.y = FLOOR
		vy = 0.0
	elif me.y <= CEILING:
		me.y = CEILING
		vy = 0.0
	for i in keys.size():
		var k: Vector2 = keys[i]
		if k.x >= 0.0 and k.distance_to(me) < 14.0:
			keys[i] = Vector2(-1, -1)
			taken += 1


func autopilot() -> Array:
	var target := Vector2(-1, -1)
	var d := INF
	for k in keys:
		if (k as Vector2).x >= 0.0 and absf((k as Vector2).x - me.x) < d:
			d = absf((k as Vector2).x - me.x)
			target = k
	if target.x < 0.0:
		return [Vector2.ZERO, false]
	var dx := target.x - me.x
	var flip := resting() and absf(dx) < 10.0 and not _was_down
	return [Vector2(signf(dx) if absf(dx) > 3.0 else 0.0, 0), flip]


func _progress() -> float:
	return float(taken) / float(KEYS)


func _done() -> bool:
	return taken >= KEYS


func _draw_level() -> void:
	# A long gold-and-rose sky, the sea hanging overhead, the beach and the rocks of the cape.
	for i in 12:
		draw_rect(Rect2(0, 16 + i * 26, W, 26), Color("#f2d6a2").lerp(Color("#d89a9a"), i / 11.0))
	draw_rect(Rect2(0, 16, W, CEILING - 24), Color("#2f6f8f"))
	for x in range(0, 640, 22):
		draw_line(Vector2(x, CEILING - 8), Vector2(x + 12, CEILING - 6), Color("#bfe0ea"), 1.0)
	draw_rect(Rect2(0, FLOOR + 8, W, H - FLOOR - 8), Color("#d9c08a"))
	draw_colored_polygon(PackedVector2Array([Vector2(470, FLOOR + 8), Vector2(500, 262), Vector2(540, 250), Vector2(566, 276),
		Vector2(610, 244), Vector2(640, 270), Vector2(640, FLOOR + 8)]), Color("#8a6a58"))
	# Doors standing open in the air, opening onto more sky; their own long shadows on the sand.
	for dx in [150.0, 330.0]:
		var dy := 150.0 + sin(t * 0.7 + dx) * 10.0
		draw_rect(Rect2(dx, dy, 26, 46), Color("#7a4f3a"), false, 3.0)
		draw_rect(Rect2(dx + 3, dy + 3, 20, 40), Color("#a9d4ee"))
		draw_colored_polygon(PackedVector2Array([Vector2(dx, FLOOR + 10), Vector2(dx + 26, FLOOR + 10), Vector2(dx + 110, FLOOR + 22), Vector2(dx + 84, FLOOR + 22)]), Color(0.35, 0.25, 0.2, 0.35))
	draw_circle(Vector2(560, 100), 16, Color("#fff4d8"))
	draw_rect(Rect2(557, 96, 6, 12), Color("#d89a9a"))   # a keyhole in the moon
	for k in keys:
		var p: Vector2 = k
		if p.x < 0.0:
			continue
		var bob := sin(t * 3.0 + p.x) * 3.0
		draw_circle(p + Vector2(0, bob), 4, Color("#f2c443"))
		draw_line(p + Vector2(4, bob), p + Vector2(12, bob), Color("#f2c443"), 2.0)
		draw_line(p + Vector2(10, bob), p + Vector2(10, bob + 4), Color("#f2c443"), 2.0)
	var head := Vector2(0, 8 if up else -8)
	draw_circle(me + head, 4, Color("#f0d0b0"))
	draw_rect(Rect2(me.x - 4, me.y - (0 if up else 6), 8, 8), Color("#2a2030"))
	draw_string(get_theme_default_font(), Vector2(6, 28), "%d / %d keys   · E: fall the other way" % [taken, KEYS], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#2a2030"))
