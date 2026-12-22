extends "res://scripts/gallery/art_level.gd"
## Day 206: Chanson d'automne (Verlaine, 1866; public domain). Autumn leaves fall, each carrying
## a few words of the poem. Move along the path and catch them in the poem's order to put its
## three stanzas back together; a wrong leaf just blows away. Verlaine's own French.

const SPEED := 160.0
const CATCH_Y := 318.0
const VERSES := [
	"Les sanglots longs", "Des violons", "De l'automne", "Blessent mon cœur", "D'une langueur", "Monotone.",
	"Tout suffocant", "Et blême, quand", "Sonne l'heure,", "Je me souviens", "Des jours anciens", "Et je pleure ;",
	"Et je m'en vais", "Au vent mauvais", "Qui m'emporte", "Deçà, delà,", "Pareil à la", "Feuille morte.",
]

var me_x := 320.0
var leaves: Array = []     # each: {pos: Vector2, text: int, sway: float}
var next_line := 0
var _spawn := 0.5
var _since_needed := 0


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me_x = clampf(me_x + dir.x * SPEED * delta, 40, W - 40)
	_spawn -= delta
	if _spawn <= 0.0 and next_line < VERSES.size():
		_spawn = 0.8
		# Every third leaf at most is a stray; the line you need keeps coming.
		var needed := _since_needed >= 2 or rng.randf() < 0.45
		var idx := next_line if needed else rng.randi() % VERSES.size()
		_since_needed = 0 if idx == next_line else _since_needed + 1
		var x := rng.randf_range(50, W - 50)
		if idx == next_line and absf(x - me_x) < 110.0:
			x = fmod(x + 220.0, W - 100.0) + 50.0   # the line you need never falls into your hands
		leaves.append({"pos": Vector2(x, 30), "text": idx, "sway": rng.randf() * TAU})
	for l in leaves:
		var p: Vector2 = l["pos"]
		p.y += 70.0 * delta
		p.x += sin(t * 1.6 + float(l["sway"])) * 24.0 * delta
		l["pos"] = p
		if absf(p.y - CATCH_Y) < 10.0 and absf(p.x - me_x) < 26.0:
			if int(l["text"]) == next_line:
				next_line += 1
			l["pos"] = Vector2(p.x, H + 100)
	leaves = leaves.filter(func(l): return (l["pos"] as Vector2).y < H)


func autopilot() -> Array:
	var target := -1.0
	var best := INF
	for l in leaves:
		var p: Vector2 = l["pos"]
		if int(l["text"]) == next_line and p.y < CATCH_Y + 5.0:
			var eta := (CATCH_Y - p.y)
			if eta < best:
				best = eta
				target = p.x
	if target < 0.0 or absf(target - me_x) < 6.0:
		return [Vector2.ZERO, false]
	return [Vector2(signf(target - me_x), 0), false]


func _progress() -> float:
	return float(next_line) / float(VERSES.size())


func _done() -> bool:
	return next_line >= VERSES.size()


func _draw_level() -> void:
	draw_rect(Rect2(0, 16, W, H - 16), Color("#c9b48e"))
	draw_rect(Rect2(0, 16, W, 120), Color("#a9b4b9"))
	for x in [40.0, 150.0, 490.0, 600.0]:
		draw_rect(Rect2(x, 60, 10, 280), Color("#4a3a2c"))
		draw_line(Vector2(x + 5, 90), Vector2(x - 30, 50), Color("#4a3a2c"), 3.0)
		draw_line(Vector2(x + 5, 110), Vector2(x + 40, 70), Color("#4a3a2c"), 3.0)
	draw_rect(Rect2(0, CATCH_Y + 10, W, H - CATCH_Y - 10), Color("#8a6a48"))
	var font := get_theme_default_font()
	for l in leaves:
		var p: Vector2 = l["pos"]
		var need := int(l["text"]) == next_line
		draw_colored_polygon(PackedVector2Array([p + Vector2(-30, 0), p + Vector2(0, -9), p + Vector2(30, 0), p + Vector2(0, 9)]),
			Color("#c2541f") if need else Color("#b0843a"))
		draw_string(font, p + Vector2(-34, 3), String(VERSES[int(l["text"])]), HORIZONTAL_ALIGNMENT_CENTER, 68, 6, Color("#fff3dc"))
	draw_rect(Rect2(me_x - 30, CATCH_Y - 2, 60, 6), Color("#3a2a1c"))
	draw_circle(Vector2(me_x, CATCH_Y - 14), 5, Color("#e8c8a0"))
	# The poem as rebuilt so far, a stanza per column, on a pale card above the trees.
	if next_line > 0:
		draw_rect(Rect2(8, 22, 20 + 205 * (1 + (next_line - 1) / 6), 82), Color(1, 0.97, 0.9, 0.85))
	var y := 32.0
	for i in next_line:
		var col := i % 6
		draw_string(font, Vector2(14 + (i / 6) * 205, y + col * 12), String(VERSES[i]), HORIZONTAL_ALIGNMENT_LEFT, 200, 8, Color("#2a2028"))
