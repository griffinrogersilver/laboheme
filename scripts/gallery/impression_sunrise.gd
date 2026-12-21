extends "res://scripts/gallery/art_level.gd"
## Day 206: Impression, Sunrise (Monet, 1872; public domain). Row a small boat across the
## harbour of Le Havre at dawn and catch the orange glints of the rising sun on the water
## before they fade. Steamers cross slowly; touching one pushes the boat back.

const TARGET := 24
const SPEED := 110.0
const WATER_TOP := 150.0

var boat := Vector2(320, 300)
var glints: Array = []      # each: {pos: Vector2, life: float}
var steamers: Array = []    # each: {pos: Vector2, speed: float}
var caught := 0
var _spawn := 0.0
var _haze: Array = []


func _setup() -> void:
	glints.clear()
	steamers.clear()
	steamers.append({"pos": Vector2(-60, 200), "speed": 26.0})
	steamers.append({"pos": Vector2(700, 262), "speed": -20.0})
	_haze.clear()
	for i in 260:
		_haze.append([Vector2(rng.randf_range(0, W), rng.randf_range(16, H)), rng.randf_range(5, 14), rng.randf()])


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	boat = (boat + dir * SPEED * delta).clamp(Vector2(16, WATER_TOP + 10), Vector2(W - 16, H - 10))
	_spawn -= delta
	if _spawn <= 0.0 and glints.size() < 4:
		_spawn = 1.1
		glints.append({"pos": Vector2(rng.randf_range(40, W - 40), rng.randf_range(WATER_TOP + 20, H - 20)), "life": 6.0})
	for g in glints:
		g["life"] = float(g["life"]) - delta
		if (g["pos"] as Vector2).distance_to(boat) < 14.0:
			g["life"] = -1.0
			caught += 1
	glints = glints.filter(func(g): return float(g["life"]) > 0.0)
	for s in steamers:
		var p: Vector2 = s["pos"]
		p.x += float(s["speed"]) * delta
		if p.x > W + 80:
			p.x = -80
		elif p.x < -80:
			p.x = W + 80
		s["pos"] = p
		if absf(p.x - boat.x) < 34.0 and absf(p.y - boat.y) < 14.0:
			boat.y = clampf(boat.y + (20.0 if boat.y > p.y else -20.0), WATER_TOP + 10, H - 10)


func autopilot() -> Array:
	var best := Vector2(-1, -1)
	var d := INF
	for g in glints:
		var p: Vector2 = g["pos"]
		if p.distance_squared_to(boat) < d:
			d = p.distance_squared_to(boat)
			best = p
	if best.x < 0.0:
		return [Vector2.ZERO, false]
	return [(best - boat).normalized(), false]


func _progress() -> float:
	return minf(1.0, float(caught) / float(TARGET))


func _done() -> bool:
	return caught >= TARGET


func _draw_level() -> void:
	# The sun climbs and the haze warms as the level goes on.
	var dawn := clampf(t / float(work.get("seconds", 75)), 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, WATER_TOP), Color("#7d8fa0").lerp(Color("#a99a96"), dawn))
	draw_rect(Rect2(0, WATER_TOP, W, H - WATER_TOP), Color("#4f6a78").lerp(Color("#5d6f7c"), dawn))
	for h in _haze:
		var c := Color("#9fb0bb").lerp(Color("#c7a48c"), float(h[2]) * dawn)
		c.a = 0.35
		draw_line(h[0], (h[0] as Vector2) + Vector2(float(h[1]), 0), c, 2.0)
	# Cranes, masts and chimneys of the port, as blue-grey ghosts.
	var ghost := Color("#5e6f80")
	for x in [60, 90, 150, 470, 520, 590]:
		draw_line(Vector2(x, WATER_TOP), Vector2(x, WATER_TOP - 60 - (x % 30)), ghost, 2.0)
	draw_rect(Rect2(500, WATER_TOP - 30, 70, 30), ghost)
	draw_line(Vector2(540, WATER_TOP - 30), Vector2(540, WATER_TOP - 70), ghost, 3.0)
	var sun := Vector2(330, lerpf(WATER_TOP - 8, 70, dawn))
	draw_circle(sun, 11, Color("#ec5a26"))
	for i in 7:   # the sun's broken reflection
		var y := WATER_TOP + 12 + i * 22
		draw_line(Vector2(sun.x - 14 + (i % 2) * 6, y), Vector2(sun.x + 10 - (i % 3) * 4, y), Color("#ec6a2e"), 3.0)
	for g in glints:
		var a := clampf(float(g["life"]) / 2.0, 0.2, 1.0)
		var p: Vector2 = g["pos"]
		draw_line(p - Vector2(7, 0), p + Vector2(7, 0), Color(0.95, 0.45, 0.15, a), 3.0)
		draw_line(p - Vector2(3, 3), p + Vector2(4, -3), Color(1.0, 0.7, 0.3, a), 2.0)
	for s in steamers:
		var p: Vector2 = s["pos"]
		draw_rect(Rect2(p.x - 30, p.y - 6, 60, 10), Color("#2f3c4a"))
		draw_line(Vector2(p.x, p.y - 6), Vector2(p.x, p.y - 22), Color("#2f3c4a"), 4.0)
	# The boat and the rower, dark against the light.
	draw_colored_polygon(PackedVector2Array([boat + Vector2(-14, -2), boat + Vector2(14, -2), boat + Vector2(9, 4), boat + Vector2(-9, 4)]), Color("#1f2a33"))
	draw_rect(Rect2(boat.x - 3, boat.y - 12, 6, 10), Color("#1f2a33"))
	draw_line(boat + Vector2(-16, 2), boat + Vector2(16, -4), Color("#1f2a33"), 1.0)
	draw_string(get_theme_default_font(), Vector2(6, 28), "%d / %d glints" % [caught, TARGET], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
