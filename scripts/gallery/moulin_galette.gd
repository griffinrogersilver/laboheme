extends "res://scripts/gallery/art_level.gd"
## Day 206: Bal du moulin de la Galette (Renoir, 1876; public domain). A Sunday dance in
## Montmartre under the acacias. Sunlight falls through the leaves in patches that drift across
## the floor; waltz your partner from patch to patch and keep in the light. Other couples turn
## on their own and bump you aside. Score: seconds spent dancing in the sun.

const SPEED := 90.0
const NEED := 25.0          # seconds in the light for a full score
const PATCHES := 5

var me := Vector2(320, 240)
var lit := 0.0
var patches: Array = []     # each: {pos: Vector2, vel: Vector2, r: float}
var couples: Array = []     # each: {centre: Vector2, phase: float}


func _setup() -> void:
	patches.clear()
	for i in PATCHES:
		patches.append({"pos": Vector2(rng.randf_range(80, 560), rng.randf_range(150, 320)),
			"vel": Vector2(rng.randf_range(-18, 18), rng.randf_range(-10, 10)), "r": rng.randf_range(20, 32)})
	couples.clear()
	for i in 7:
		couples.append({"centre": Vector2(rng.randf_range(60, 580), rng.randf_range(150, 320)), "phase": rng.randf() * TAU})


func in_light(p: Vector2) -> bool:
	for pa in patches:
		if (pa["pos"] as Vector2).distance_to(p) < float(pa["r"]):
			return true
	return false


func couple_pos(c: Dictionary) -> Vector2:
	var a := t * 1.3 + float(c["phase"])
	return (c["centre"] as Vector2) + Vector2(cos(a), sin(a)) * 22.0


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me = (me + dir * SPEED * delta).clamp(Vector2(20, 130), Vector2(W - 20, H - 16))
	for pa in patches:
		var p: Vector2 = (pa["pos"] as Vector2) + (pa["vel"] as Vector2) * delta
		var v: Vector2 = pa["vel"]
		if p.x < 40 or p.x > W - 40:
			v.x = -v.x
		if p.y < 140 or p.y > H - 30:
			v.y = -v.y
		pa["pos"] = p
		pa["vel"] = v
	for c in couples:
		var cp := couple_pos(c)
		if cp.distance_to(me) < 18.0:
			me += (me - cp).normalized() * 6.0
	if in_light(me):
		lit += delta


func autopilot() -> Array:
	var best := Vector2(-1, -1)
	var d := INF
	for pa in patches:
		var p: Vector2 = pa["pos"]
		if p.distance_squared_to(me) < d:
			d = p.distance_squared_to(me)
			best = p
	if best.distance_to(me) < 4.0:
		return [Vector2.ZERO, false]
	return [(best - me).normalized(), false]


func _progress() -> float:
	return minf(1.0, lit / NEED)


func _done() -> bool:
	return lit >= NEED


func _draw_level() -> void:
	# Blue-violet shade under the trees, lamps on wires, the dancers in dark coats and striped dresses.
	draw_rect(Rect2(0, 16, W, 110), Color("#5f7f6a"))
	for i in 40:
		var x := fmod(i * 61.0, W)
		draw_circle(Vector2(x, 30 + (i * 23) % 80), 14, Color("#7da07a") if i % 3 else Color("#a9c48f"))
	for x in range(30, 640, 80):
		draw_line(Vector2(x, 100), Vector2(x + 80, 100), Color("#2a2a30"), 1.0)
		draw_circle(Vector2(x + 40, 104), 5, Color("#f4ecd0"))
	draw_rect(Rect2(0, 126, W, H - 126), Color("#6f7c9a"))
	for pa in patches:
		var p: Vector2 = pa["pos"]
		draw_circle(p, float(pa["r"]), Color(1.0, 0.93, 0.72, 0.55))
		draw_circle(p + Vector2(6, -4), float(pa["r"]) * 0.5, Color(1.0, 0.97, 0.85, 0.45))
	for c in couples:
		var cp := couple_pos(c)
		draw_rect(Rect2(cp.x - 7, cp.y - 10, 6, 14), Color("#26263a"))
		draw_colored_polygon(PackedVector2Array([cp + Vector2(1, -10), cp + Vector2(6, -10), cp + Vector2(10, 5), cp + Vector2(-1, 5)]), Color("#e7b8c0"))
		draw_circle(cp + Vector2(-4, -14), 3, Color("#f0cfae"))
		draw_circle(cp + Vector2(4, -14), 3, Color("#f0cfae"))
	var glow := in_light(me)
	draw_rect(Rect2(me.x - 7, me.y - 10, 6, 14), Color("#1c1c2c"))
	draw_colored_polygon(PackedVector2Array([me + Vector2(1, -10), me + Vector2(6, -10), me + Vector2(11, 5), me + Vector2(-1, 5)]),
		Color("#f5f0ff") if glow else Color("#a8a4c8"))
	for k in 4:
		draw_line(me + Vector2(1, -6 + k * 3), me + Vector2(8, -6 + k * 3), Color("#6b7fbf"), 1.0)
	draw_circle(me + Vector2(-4, -14), 3, Color("#f0cfae"))
	draw_circle(me + Vector2(4, -14), 3, Color("#f6d9b8"))
	draw_string(get_theme_default_font(), Vector2(6, 28), "%d / %d seconds in the sun" % [int(lit), int(NEED)], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
