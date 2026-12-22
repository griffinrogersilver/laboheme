extends "res://scripts/gallery/art_level.gd"
## Day 206: Cats at Dusk (inspired by Colette, an original level). In the 1920s Colette bought a
## small house with a vineyard at Saint-Tropez, La Treille Muscate, and wrote there through the
## summers; she was never without cats. The sun is going down: carry each cat in from the vines
## and terraces before dark. A cat in your arms is calm; a cat on the ground wanders off again.

const SPEED := 105.0
const CATS := 8
const DOOR := Vector2(320, 120)

var me := Vector2(320, 150)
var cats: Array = []       # each: {pos: Vector2, state: "out"|"held"|"home", wander: Vector2}
var home := 0


func _setup() -> void:
	cats.clear()
	for i in CATS:
		cats.append({"pos": Vector2(rng.randf_range(40, 600), rng.randf_range(170, 340)), "state": "out",
			"wander": Vector2.RIGHT.rotated(rng.randf() * TAU), "coat": i % 3})


func holding() -> bool:
	for c in cats:
		if c["state"] == "held":
			return true
	return false


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me = (me + dir * SPEED * delta).clamp(Vector2(12, 120), Vector2(W - 12, H - 10))
	var carrying := holding()
	for c in cats:
		match String(c["state"]):
			"out":
				var p: Vector2 = c["pos"]
				if rng.randf() < delta * 0.6:
					c["wander"] = Vector2.RIGHT.rotated(rng.randf() * TAU)
				p = (p + (c["wander"] as Vector2) * 18.0 * delta).clamp(Vector2(30, 160), Vector2(W - 30, H - 14))
				c["pos"] = p
				if not carrying and p.distance_to(me) < 14.0:
					c["state"] = "held"
					carrying = true
			"held":
				c["pos"] = me + Vector2(8, -6)
				if me.distance_to(DOOR) < 22.0:
					c["state"] = "home"
					home += 1
					carrying = false


func autopilot() -> Array:
	var target := DOOR
	if not holding():
		var d := INF
		for c in cats:
			if c["state"] == "out" and (c["pos"] as Vector2).distance_squared_to(me) < d:
				d = (c["pos"] as Vector2).distance_squared_to(me)
				target = c["pos"]
	if target.distance_to(me) < 3.0:
		return [Vector2.ZERO, false]
	return [(target - me).normalized(), false]


func _progress() -> float:
	return float(home) / float(CATS)


func _done() -> bool:
	return home >= CATS


func _draw_level() -> void:
	var dusk := clampf(t / float(work.get("seconds", 80)), 0.0, 1.0)
	draw_rect(Rect2(0, 16, W, 90), Color("#f0b878").lerp(Color("#3a3058"), dusk))
	draw_rect(Rect2(0, 60, W, 46), Color("#3f7aa8").lerp(Color("#1f2a48"), dusk))   # the bay
	draw_rect(Rect2(0, 106, W, H - 106), Color("#b99a62").lerp(Color("#4a3e3a"), dusk))
	draw_rect(Rect2(DOOR.x - 60, 80, 120, 40), Color("#eadcc0").lerp(Color("#6a6070"), dusk))
	draw_rect(Rect2(DOOR.x - 10, 96, 20, 24), Color("#3a5a3a"))
	# A sail on the bay, the vine rows on their stakes, a cypress by the house.
	var sail := Vector2(fmod(80.0 + t * 6.0, W), 84)
	draw_colored_polygon(PackedVector2Array([sail, sail + Vector2(0, -16), sail + Vector2(10, 0)]), Color("#f4ecdc").lerp(Color("#8a8090"), dusk))
	draw_colored_polygon(PackedVector2Array([Vector2(DOOR.x + 70, 120), Vector2(DOOR.x + 76, 64), Vector2(DOOR.x + 82, 120)]), Color("#2a3a22"))
	for row in 5:
		var y := 180 + row * 34
		draw_line(Vector2(24, y + 4), Vector2(616, y + 4), Color("#6a5a3a").lerp(Color("#2a2420"), dusk), 1.0)
		for x in range(30, 620, 26):
			draw_line(Vector2(x, y + 6), Vector2(x, y - 4), Color("#5a4630"), 1.0)
			draw_circle(Vector2(x, y), 6, Color("#5f7f3a").lerp(Color("#2a3a2a"), dusk))
			if (x / 26 + row) % 4 == 0:
				draw_circle(Vector2(x + 3, y + 3), 2, Color("#5a2a5a"))   # a bunch of muscat
	for c in cats:
		if c["state"] == "home":
			continue
		var p: Vector2 = c["pos"]
		var col: Color = [Color("#d88a3a"), Color("#3a3434"), Color("#9a9aa2")][int(c["coat"])]
		draw_rect(Rect2(p.x - 6, p.y - 3, 12, 6), col)
		draw_circle(p + Vector2(7, -4), 3.5, col)
		draw_line(p + Vector2(-6, -1), p + Vector2(-11, -7), col, 1.5)
	draw_circle(me + Vector2(0, -10), 4, Color("#e8c8a8"))
	draw_rect(Rect2(me.x - 5, me.y - 6, 10, 14), Color("#e8e0f0"))
	draw_string(get_theme_default_font(), Vector2(6, 30), "%d / %d cats home" % [home, CATS], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
