extends "res://scripts/gallery/art_level.gd"
## Day 206: The Starry Night (Van Gogh, 1889; public domain). Paint the sky: faint guide
## lines trace the great swirl, the wind, the stars and the moon. Holding the action button
## over a guide lays a thick stroke along it. Score: how much of the sky is painted.

const BRUSH_SPEED := 170.0
const REACH := 12.0
var SWIRL: Array = [Color("#dfe8f0"), Color("#9ec3e6"), Color("#5f8fcf"), Color("#f2f0d6")]
var STAR: Array = [Color("#f6e27a"), Color("#fff6c8"), Color("#e9c54a")]

var brush := Vector2(320, 200)
var guides: Array = []      # each: {pos: Vector2, tan: Vector2, gold: bool, done: bool}
var strokes: Array = []     # each: [from, to, color]
var _texture: Array = []    # background dashes: [from, to, color]
var _painted := 0


func _setup() -> void:
	guides.clear()
	_spiral(Vector2(300, 118), 6.0, 34.0, 2.6, false)
	_spiral(Vector2(388, 128), 6.0, 26.0, 2.2, false)
	_wave(Vector2(110, 92), Vector2(540, 92), 14.0, 2.0)
	_wave(Vector2(150, 160), Vector2(600, 150), 10.0, 2.5)
	for c in [Vector2(70, 60), Vector2(150, 40), Vector2(200, 112), Vector2(250, 58), Vector2(455, 70),
			Vector2(500, 132), Vector2(560, 180), Vector2(110, 140), Vector2(420, 40)]:
		_ring(c, 9.0, true)
	_ring(Vector2(578, 58), 20.0, true)   # the moon
	_ring(Vector2(578, 58), 12.0, true)
	_texture.clear()
	for i in 520:
		var p := Vector2(rng.randf_range(0, W), rng.randf_range(16, 230))
		var a := rng.randf_range(-0.4, 0.4)
		var c := Color("#1d3a7a").lerp(Color("#3a63ad"), rng.randf())
		_texture.append([p, p + Vector2(cos(a), sin(a)) * rng.randf_range(4, 9), c])


func _spiral(c: Vector2, r0: float, r1: float, turns: float, gold: bool) -> void:
	var n := int(turns * 28)
	for i in n:
		var f := float(i) / float(n - 1)
		var a := f * turns * TAU
		var r := lerpf(r0, r1, f)
		var p := c + Vector2(cos(a), sin(a)) * r
		guides.append({"pos": p, "tan": Vector2(-sin(a), cos(a)), "gold": gold, "done": false})


func _wave(a: Vector2, b: Vector2, amp: float, waves: float) -> void:
	var n := int(a.distance_to(b) / 7.0)
	for i in n:
		var f := float(i) / float(n - 1)
		var p := a.lerp(b, f) + Vector2(0, sin(f * waves * TAU) * amp)
		var slope := cos(f * waves * TAU) * amp * waves * TAU / a.distance_to(b)
		guides.append({"pos": p, "tan": Vector2(1, slope).normalized(), "gold": false, "done": false})


func _ring(c: Vector2, r: float, gold: bool) -> void:
	var n := maxi(8, int(TAU * r / 7.0))
	for i in n:
		var a := TAU * i / n
		guides.append({"pos": c + Vector2(cos(a), sin(a)) * r, "tan": Vector2(-sin(a), cos(a)), "gold": gold, "done": false})


func _step(delta: float, dir: Vector2, act: bool) -> void:
	brush = (brush + dir * BRUSH_SPEED * delta).clamp(Vector2(0, 18), Vector2(W, H))
	if act:
		_paint_at(brush)


func _on_pointer(pos: Vector2, down: bool) -> void:
	if state == "play":
		brush = pos
		if down:
			_paint_at(pos)


func _paint_at(p: Vector2) -> void:
	for g in guides:
		if g["done"] or (g["pos"] as Vector2).distance_to(p) > REACH:
			continue
		g["done"] = true
		_painted += 1
		var pal: Array = STAR if g["gold"] else SWIRL
		var col: Color = pal[rng.randi() % pal.size()]
		var tg: Vector2 = g["tan"]
		var gp: Vector2 = g["pos"]
		strokes.append([gp - tg * 4.0, gp + tg * 4.0, col])


## The nearest unpainted guide point (for the tests' autopilot and the hint ring).
func nearest_unpainted(from: Vector2) -> Vector2:
	var best := Vector2(-1, -1)
	var d := INF
	for g in guides:
		if not g["done"]:
			var dd := (g["pos"] as Vector2).distance_squared_to(from)
			if dd < d:
				d = dd
				best = g["pos"]
	return best


func autopilot() -> Array:
	var target := nearest_unpainted(brush)
	if target.x < 0.0 or target.distance_to(brush) < 2.0:
		return [Vector2.ZERO, true]
	return [(target - brush).normalized(), true]


func _progress() -> float:
	return float(_painted) / float(maxi(1, guides.size()))


func _done() -> bool:
	return _progress() >= 0.97


func _draw_level() -> void:
	# Sky: deep blue with short dashes, then hills, the village and the cypress.
	draw_rect(Rect2(0, 0, W, 240), Color("#14306a"))
	for d in _texture:
		draw_line(d[0], d[1], d[2], 2.0)
	for g in guides:
		if not g["done"]:
			draw_rect(Rect2(g["pos"] - Vector2(1, 1), Vector2(2, 2)), Color(1, 1, 1, 0.28))
	for s in strokes:
		draw_line(s[0], s[1], s[2], 3.0)
	draw_colored_polygon(PackedVector2Array([Vector2(0, 250), Vector2(120, 222), Vector2(260, 236), Vector2(420, 214),
		Vector2(560, 230), Vector2(W, 220), Vector2(W, H), Vector2(0, H)]), Color("#1f3d5c"))
	draw_rect(Rect2(0, 270, W, 90), Color("#18304a"))
	var houses := [[150, 262, 22, 14], [180, 266, 18, 12], [214, 258, 26, 18], [250, 264, 20, 12], [290, 260, 24, 16],
		[330, 266, 18, 12], [360, 258, 28, 18], [400, 264, 22, 14], [440, 260, 20, 16], [474, 266, 26, 12]]
	for hs in houses:
		draw_rect(Rect2(hs[0], hs[1], hs[2], hs[3]), Color("#2b3d55"))
		draw_rect(Rect2(hs[0] + 4, hs[1] + 4, 3, 3), Color("#f2cf5b"))
	draw_colored_polygon(PackedVector2Array([Vector2(318, 262), Vector2(322, 214), Vector2(326, 262)]), Color("#24364e"))
	draw_colored_polygon(PackedVector2Array([Vector2(40, H), Vector2(52, 200), Vector2(62, 120), Vector2(72, 60),
		Vector2(80, 130), Vector2(94, 210), Vector2(106, H)]), Color("#1a2a1a"))
	if state == "play":
		draw_arc(brush, REACH, 0, TAU, 20, Color(1, 0.95, 0.75, 0.8), 1.0)
		draw_circle(brush, 2.0, Color("#f6e27a"))
