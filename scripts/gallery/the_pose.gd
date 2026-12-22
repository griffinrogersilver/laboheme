extends "res://scripts/gallery/art_level.gd"
## Day 206: The Pose (inspired by Kiki de Montparnasse, an original level). Kiki modelled for the
## painters and photographers of Montparnasse, and was famous for holding still and making the
## room laugh in the breaks. Hold the pose: your balance drifts and wobbles; lean against it
## to keep the marker inside the gold circle. The painters around you finish their sketches
## while you hold.

const NEED := 30.0
const ZONE := 18.0

var lean := Vector2.ZERO     # the balance marker, offset from centre
var drift := Vector2.ZERO
var held := 0.0
var _gust := 1.0


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_gust -= delta
	if _gust <= 0.0:
		_gust = rng.randf_range(0.8, 1.8)
		drift = Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(20, 40 + t)
	lean += (drift - dir * 75.0) * delta
	lean = lean.limit_length(70.0)
	if lean.length() < ZONE:
		held += delta


func autopilot() -> Array:
	var want := (lean / 25.0) + drift / 75.0
	return [want.limit_length(1.0), false]


func _progress() -> float:
	return minf(1.0, held / NEED)


func _done() -> bool:
	return held >= NEED


func _draw_level() -> void:
	draw_rect(Rect2(0, 16, W, H - 16), Color("#cfc2b0"))
	draw_rect(Rect2(0, 250, W, 110), Color("#8a6a50"))
	draw_rect(Rect2(260, 200, 120, 60), Color("#9a2a2a"))   # the dais
	var c := Vector2(320, 150) + lean * 0.4
	draw_circle(Vector2(320, 120), ZONE * 1.8, Color(0.91, 0.7, 0.2, 0.25))
	draw_arc(Vector2(320, 120), ZONE * 1.8, 0, TAU, 32, Color("#e9b234"), 1.5)
	draw_circle(Vector2(320, 120) + lean * 1.8, 4, Color("#1a1a1a"))
	draw_circle(c + Vector2(0, -28), 7, Color("#f2d8c0"))
	draw_rect(Rect2(c.x - 9, c.y - 18, 18, 22), Color("#f2d8c0"))
	draw_rect(Rect2(c.x - 9, c.y - 36, 18, 6), Color("#111111"))   # the black bob
	draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -16), c + Vector2(9, -16), c + Vector2(14, 8), c + Vector2(-14, 8)]), Color("#2a2a3a"))   # a dark slip
	draw_line(c + Vector2(-9, -14), c + Vector2(-20, -30), Color("#f2d8c0"), 3.0)
	draw_line(c + Vector2(9, -14), c + Vector2(20, -30), Color("#f2d8c0"), 3.0)
	draw_line(Vector2(c.x - 5, c.y + 4), Vector2(316, 200), Color("#f2d8c0"), 3.0)
	draw_line(Vector2(c.x + 5, c.y + 4), Vector2(324, 200), Color("#f2d8c0"), 3.0)
	var progress := held / NEED
	for i in 4:
		var ex := 70.0 + i * 160.0 if i < 2 else 70.0 + (i + 1) * 120.0
		var easel := Vector2(ex, 280)
		draw_line(easel, easel + Vector2(-12, 60), Color("#4a3424"), 2.0)
		draw_line(easel, easel + Vector2(12, 60), Color("#4a3424"), 2.0)
		draw_rect(Rect2(easel.x - 18, easel.y - 30, 36, 40), Color("#f6f0e2"))
		var lines := int(progress * 8.0)
		for k in lines:
			draw_line(easel + Vector2(-12 + k * 3, -24), easel + Vector2(-8 + k * 2, 4), Color("#3a3a3a"), 1.0)
	draw_string(get_theme_default_font(), Vector2(6, 30), "%d / %d seconds held" % [int(held), int(NEED)], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#2a2028"))
