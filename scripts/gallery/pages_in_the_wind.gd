extends "res://scripts/gallery/art_level.gd"
## Day 206: Pages in the Wind (inspired by Jim Morrison's last months in Paris, 1971; an original
## level: none of his words are used). Spring night in the Marais: a gust has taken a notebook's
## pages down the street. The wind turns every few seconds; read it and gather the pages before
## they blow past the end of the street.

const SPEED := 110.0
const PAGES := 18

var me := Vector2(320, 230)
var pages: Array = []      # each: {pos: Vector2, done: bool, lost: bool}
var wind := Vector2(30, 0)
var got := 0
var _turn := 3.0


func _setup() -> void:
	pages.clear()
	for i in PAGES:
		pages.append({"pos": Vector2(rng.randf_range(160, 480), rng.randf_range(120, 320)), "done": false, "lost": false})


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me = (me + dir * SPEED * delta).clamp(Vector2(12, 110), Vector2(W - 12, H - 12))
	_turn -= delta
	if _turn <= 0.0:
		_turn = rng.randf_range(2.5, 4.0)
		wind = Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(10, 24 + t * 0.4)   # the wind rises as the night goes on
	for p in pages:
		if p["done"] or p["lost"]:
			continue
		var pos: Vector2 = p["pos"]
		pos += (wind + Vector2(sin(t * 3.0 + pos.y), cos(t * 2.0 + pos.x)) * 10.0) * delta
		if pos.x < -10 or pos.x > W + 10:
			p["lost"] = true
		pos.y = clampf(pos.y, 110, H - 10)
		p["pos"] = pos
		if pos.distance_to(me) < 14.0:
			p["done"] = true
			got += 1


func autopilot() -> Array:
	var best := Vector2(-1, -1)
	var d := INF
	for p in pages:
		if not p["done"] and not p["lost"]:
			# Chase the page nearest the street's end first.
			var pos: Vector2 = p["pos"]
			var urgency := minf(pos.x, W - pos.x) * 2.0 + pos.distance_to(me)
			if urgency < d:
				d = urgency
				best = pos
	if best.x < 0.0:
		return [Vector2.ZERO, false]
	return [(best - me).normalized(), false]


func _progress() -> float:
	return float(got) / float(PAGES)


func _done() -> bool:
	for p in pages:
		if not p["done"] and not p["lost"]:
			return false
	return true


func _draw_level() -> void:
	draw_rect(Rect2(0, 16, W, H - 16), Color("#1a1c2a"))
	for x in range(0, 640, 70):
		draw_rect(Rect2(x + 2, 24, 66, 80), Color("#2c2e40"))
		for wy in [36, 64]:
			draw_rect(Rect2(x + 14, wy, 10, 16), Color("#e8c46a") if (x / 70 + wy) % 3 == 0 else Color("#3c3e54"))
			draw_rect(Rect2(x + 44, wy, 10, 16), Color("#3c3e54"))
	draw_rect(Rect2(0, 104, W, H - 104), Color("#3a3a44"))
	for i in 18:
		draw_circle(Vector2(fmod(i * 97.0, W), 112 + (i * 53) % 230), 1.5, Color("#5a5a66"))
	for x in [100.0, 330.0, 560.0]:
		draw_line(Vector2(x, 104), Vector2(x, 60), Color("#5a5a66"), 2.0)
		draw_circle(Vector2(x, 58), 5, Color("#f2d48a"))
		draw_circle(Vector2(x, 58), 26, Color(1.0, 0.85, 0.5, 0.08))
	# The wind, drawn as a few streaks across the street.
	for i in 6:
		var o := Vector2(fmod(i * 113.0 + t * wind.x * 2.0, W), 130 + i * 32)
		draw_line(o, o + wind.normalized() * 22.0, Color(1, 1, 1, 0.15), 1.0)
	for p in pages:
		if p["done"] or p["lost"]:
			continue
		var pos: Vector2 = p["pos"]
		var a := sin(t * 5.0 + pos.x) * 0.5
		var pts := PackedVector2Array()
		for c in [Vector2(-6, -8), Vector2(6, -8), Vector2(6, 8), Vector2(-6, 8)]:
			pts.append(pos + (c as Vector2).rotated(a))
		draw_colored_polygon(pts, Color("#f2ecdc"))
		draw_line(pos + Vector2(-3, -3).rotated(a), pos + Vector2(3, -3).rotated(a), Color("#7a7468"), 1.0)
		draw_line(pos + Vector2(-3, 1).rotated(a), pos + Vector2(3, 1).rotated(a), Color("#7a7468"), 1.0)
	draw_circle(me + Vector2(0, -10), 4, Color("#e2c0a0"))
	draw_rect(Rect2(me.x - 5, me.y - 6, 10, 14), Color("#4a3426"))
	draw_string(get_theme_default_font(), Vector2(6, 30), "%d / %d pages" % [got, PAGES], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
