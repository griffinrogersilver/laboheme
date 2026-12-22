extends "res://scripts/gallery/art_level.gd"
## Day 206: A Spanish Dispatch (inspired by Hemingway's reporting from Madrid, 1937–38; an
## original level, not the novel). Correspondents lived at the Hotel Florida and filed their
## stories from the Telefónica building up the Gran Vía, a street so often shelled that
## Madrileños called it shell avenue. Carry each dispatch from the hotel to the censors'
## office. A whistle and a ring on the ground warn where a shell will land; if you're caught
## you dive for a doorway, unhurt, and the pages scatter: back to the hotel for a fresh copy.

const SPEED := 105.0
const TARGET := 5
const HOTEL := Rect2(14, 150, 56, 70)
const TELEFONICA := Rect2(572, 120, 56, 100)
const WARN := 1.4          # seconds between the whistle and the burst
const RADIUS := 26.0

var me := Vector2(60, 200)
var carrying := true
var filed := 0
var shells: Array = []     # each: {pos: Vector2, clock: float}  (clock < 0: warning; 0..0.8 dust)
var _next := 1.0
var _scatter := 0.0


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_scatter = maxf(0.0, _scatter - delta)
	me = (me + dir * SPEED * delta).clamp(Vector2(20, 110), Vector2(W - 20, 300))
	_next -= delta
	if _next <= 0.0:
		_next = rng.randf_range(0.45, 0.9)
		var near := Vector2(clampf(me.x + rng.randf_range(-90, 160), 110, 540), rng.randf_range(130, 290))
		shells.append({"pos": near, "clock": -WARN})
	for s in shells:
		var was := float(s["clock"])
		s["clock"] = was + delta
		if was < 0.0 and float(s["clock"]) >= 0.0 and (s["pos"] as Vector2).distance_to(me) < RADIUS and carrying:
			carrying = false
			_scatter = 1.2
	shells = shells.filter(func(s): return float(s["clock"]) < 0.8)
	if not carrying and HOTEL.grow(6).has_point(me):
		carrying = true
	if carrying and TELEFONICA.grow(6).has_point(me):
		filed += 1
		carrying = false


func autopilot() -> Array:
	var goal := (TELEFONICA.get_center() if carrying else HOTEL.get_center())
	var best := Vector2.ZERO
	var best_score := -INF
	for i in 9:
		var d := Vector2.ZERO if i == 8 else Vector2.RIGHT.rotated(TAU * i / 8.0)
		var p := me + d * SPEED * 0.3
		var score := -p.distance_to(goal)
		for s in shells:
			if float(s["clock"]) < 0.0 and (s["pos"] as Vector2).distance_to(p) < RADIUS + 10.0:
				score -= 1000.0
		if score > best_score:
			best_score = score
			best = d
	return [best, false]


func _progress() -> float:
	return minf(1.0, float(filed) / float(TARGET))


func _done() -> bool:
	return filed >= TARGET


func _draw_level() -> void:
	# The Gran Vía: grey façades, sandbagged doorways, a pale winter sky.
	draw_rect(Rect2(0, 16, W, 90), Color("#b9b6ad"))
	for x in range(0, 640, 64):
		draw_rect(Rect2(x + 4, 30, 56, 76), Color("#8e8a80"))
		for wy in [40, 62, 84]:
			draw_rect(Rect2(x + 12, wy, 8, 12), Color("#4a4842"))
			draw_rect(Rect2(x + 40, wy, 8, 12), Color("#4a4842"))
	draw_rect(Rect2(0, 106, W, 210), Color("#6f6b62"))
	draw_rect(Rect2(0, 316, W, 44), Color("#8e8a80"))
	for x in range(30, 640, 90):
		draw_rect(Rect2(x, 310, 30, 8), Color("#a89a74"))   # sandbags
	draw_rect(HOTEL, Color("#9a7a5a"))
	draw_rect(TELEFONICA, Color("#c9c0aa"))
	# The Telefónica, Madrid's first skyscraper (1929), stepped like a New York tower.
	draw_rect(Rect2(TELEFONICA.position.x + 6, 70, 44, 50), Color("#c9c0aa"))
	draw_rect(Rect2(TELEFONICA.position.x + 14, 40, 28, 30), Color("#d4cbb4"))
	draw_rect(Rect2(TELEFONICA.position.x + 22, 22, 12, 18), Color("#ddd4be"))
	for wy in range(76, 116, 8):
		draw_line(Vector2(TELEFONICA.position.x + 10, wy), Vector2(TELEFONICA.position.x + 46, wy), Color("#a89f8a"), 1.0)
	var font := get_theme_default_font()
	draw_string(font, HOTEL.position + Vector2(0, -4), "Hotel Florida", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, PAPER)
	draw_string(font, TELEFONICA.position + Vector2(-60, 8), "Telefónica", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, PAPER)
	for s in shells:
		var p: Vector2 = s["pos"]
		var c := float(s["clock"])
		if c < 0.0:
			var k := 1.0 + c / WARN
			draw_arc(p, RADIUS, 0, TAU, 28, Color(0.95, 0.85, 0.6, 0.3 + 0.6 * k), 1.5)
			draw_arc(p, RADIUS * (1.0 - k), 0, TAU, 20, Color(0.95, 0.85, 0.6, 0.6), 1.0)
		else:
			draw_circle(p, RADIUS * (0.6 + c), Color(0.78, 0.74, 0.66, 0.8 - c))   # dust, nothing worse
	draw_circle(me + Vector2(0, -10), 4, Color("#e0b894"))
	draw_rect(Rect2(me.x - 5, me.y - 6, 10, 14), Color("#5a4a36"))
	if carrying:
		draw_rect(Rect2(me.x + 4, me.y - 4, 7, 9), Color("#f4efe2"))
	if _scatter > 0.0:
		for i in 5:
			draw_rect(Rect2(me.x - 20 + i * 9, me.y - 20 + (i % 2) * 8 - (1.2 - _scatter) * 10.0, 6, 8), Color("#f4efe2"))
	var hint := "%d / %d dispatches filed%s" % [filed, TARGET, "" if carrying else "   · back to the hotel for a fresh copy"]
	draw_string(font, Vector2(6, 28), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#1d1a18"))
