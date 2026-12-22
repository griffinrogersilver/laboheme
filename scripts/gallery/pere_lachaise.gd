extends "res://scripts/gallery/art_level.gd"
## Day 209 (owner's pick, #14): Dawn at Père-Lachaise (inspired by Jim Morrison; an original
## level). Walk the cemetery paths at first light in 1971 and find the graves Paris visits;
## stand beside a headstone a moment to read it. Every grave here is real and was there in 1971.

const SPEED := 90.0
const READ := 1.0
const GRAVES := [["Molière", 1673], ["La Fontaine", 1695], ["Chopin", 1849], ["Balzac", 1850],
	["Delacroix", 1863], ["Corot", 1875], ["Oscar Wilde", 1900], ["Apollinaire", 1918],
	["Colette", 1954], ["Édith Piaf", 1963]]

var me := Vector2(40, 320)
var graves: Array = []     # each: {pos: Vector2, name, year, read: float, found: bool}
var found := 0
var last := ""


func _setup() -> void:
	graves.clear()
	for i in GRAVES.size():
		var p := Vector2(70 + (i % 5) * 120 + rng.randf_range(-20, 20), 90 + (i / 5) * 140 + rng.randf_range(0, 60))
		graves.append({"pos": p, "name": GRAVES[i][0], "year": GRAVES[i][1], "read": 0.0, "found": false})


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me = (me + dir * SPEED * delta).clamp(Vector2(12, 50), Vector2(W - 12, H - 12))
	for gr in graves:
		if gr["found"]:
			continue
		if (gr["pos"] as Vector2).distance_to(me) < 22.0:
			gr["read"] = float(gr["read"]) + delta
			if float(gr["read"]) >= READ:
				gr["found"] = true
				found += 1
				last = "%s (d. %d)" % [gr["name"], int(gr["year"])]
		else:
			gr["read"] = 0.0


func autopilot() -> Array:
	var best := Vector2(-1, -1)
	var d := INF
	for gr in graves:
		if not gr["found"] and (gr["pos"] as Vector2).distance_squared_to(me) < d:
			d = (gr["pos"] as Vector2).distance_squared_to(me)
			best = gr["pos"]
	if best.x < 0.0 or best.distance_to(me) < 6.0:
		return [Vector2.ZERO, false]
	return [(best - me).normalized(), false]


func _progress() -> float:
	return float(found) / float(GRAVES.size())


func _done() -> bool:
	return found >= GRAVES.size()


func _draw_level() -> void:
	var dawn := clampf(t / float(work.get("seconds", 90)), 0.0, 1.0)
	draw_rect(Rect2(0, 16, W, H - 16), Color("#3c4660").lerp(Color("#8c8ca0"), dawn))
	for x in range(0, 640, 60):
		draw_line(Vector2(x, 40), Vector2(x + 30, H), Color(1, 1, 1, 0.05), 14.0)
	for i in 26:
		draw_circle(Vector2((i * 97) % 640, 60 + (i * 53) % 290), 10, Color("#2f4a32"))
	var font := get_theme_default_font()
	for gr in graves:
		var p: Vector2 = gr["pos"]
		var c := Color("#c9c2b0") if gr["found"] else Color("#8a857a")
		draw_rect(Rect2(p.x - 8, p.y - 18, 16, 20), c)
		draw_circle(p + Vector2(0, -18), 8, c)
		if not gr["found"] and float(gr["read"]) > 0.0:
			draw_arc(p + Vector2(0, -24), 12, -PI / 2, -PI / 2 + TAU * float(gr["read"]) / READ, 16, GOLD, 2.0)
		if gr["found"]:
			draw_string(font, p + Vector2(-40, 14), String(gr["name"]), HORIZONTAL_ALIGNMENT_CENTER, 80, 7, PAPER)
	draw_circle(me + Vector2(0, -10), 4, Color("#e2c0a0"))
	draw_rect(Rect2(me.x - 5, me.y - 6, 10, 14), Color("#4a3426"))
	draw_string(font, Vector2(6, 30), "%d / %d graves   %s" % [found, GRAVES.size(), last], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
