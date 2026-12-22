extends "res://scripts/gallery/art_level.gd"
## Day 206: Market Day, 1937 (inspired by Picasso's Guernica; an original level that copies
## nothing from the mural). Monday 26 April 1937 was market day in Gernika. When the church
## bell sounds the alarm, gather the people from the stalls and lead them to the shelters
## (refugios). The level shows no planes and no harm: only the town, the people, the bell.
## Grey, black and white, as the news photographs that reached Picasso in Paris were.

const SPEED := 100.0
const PEOPLE := 16
const SHELTERS := [Vector2(40, 120), Vector2(600, 130), Vector2(320, 330)]

var me := Vector2(320, 210)
var people: Array = []      # each: {pos: Vector2, state: "stall"|"follow"|"safe"}
var safe := 0
var _bell := 0.0


func _setup() -> void:
	people.clear()
	for i in PEOPLE:
		var p := Vector2(rng.randf_range(90, 550), rng.randf_range(110, 300))
		people.append({"pos": p, "state": "stall"})


func followers() -> Array:
	return people.filter(func(p): return p["state"] == "follow")


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_bell += delta
	me = (me + dir * SPEED * delta).clamp(Vector2(16, 100), Vector2(W - 16, H - 16))
	var ahead := me
	for p in people:
		var pos: Vector2 = p["pos"]
		if p["state"] == "stall" and pos.distance_to(me) < 18.0:
			p["state"] = "follow"
		if p["state"] == "follow":
			if pos.distance_to(ahead) > 14.0:
				pos += (ahead - pos).normalized() * minf(SPEED * 1.15 * delta, pos.distance_to(ahead) - 14.0)
			p["pos"] = pos
			ahead = pos
			for sh in SHELTERS:
				if pos.distance_to(sh) < 22.0:
					p["state"] = "safe"
					safe += 1
					break


func autopilot() -> Array:
	var f := followers().size()
	var target := Vector2(-1, -1)
	var d := INF
	if f < 5:
		for p in people:
			if p["state"] == "stall" and (p["pos"] as Vector2).distance_squared_to(me) < d:
				d = (p["pos"] as Vector2).distance_squared_to(me)
				target = p["pos"]
	if target.x < 0.0:
		if f == 0:
			return [Vector2.ZERO, false]
		d = INF
		for sh in SHELTERS:
			if (sh as Vector2).distance_squared_to(me) < d:
				d = (sh as Vector2).distance_squared_to(me)
				target = sh
	return [(target - me).normalized(), false]


func _progress() -> float:
	return float(safe) / float(PEOPLE)


func _done() -> bool:
	return safe >= PEOPLE


func _draw_level() -> void:
	draw_rect(Rect2(0, 0, W, H), Color("#8a8a86"))
	draw_rect(Rect2(0, 16, W, 76), Color("#4a4a48"))
	for x in range(0, 640, 58):
		draw_rect(Rect2(x + 6, 34, 46, 58), Color("#6e6e6a"))
		draw_rect(Rect2(x + 22, 66, 12, 26), Color("#2a2a28"))
	# The church and its bell, swinging while the alarm sounds.
	draw_rect(Rect2(296, 4, 48, 88), Color("#d8d8d2"))
	var swing := sin(_bell * 6.0) * 5.0
	draw_circle(Vector2(320 + swing, 26), 7, Color("#2a2a28"))
	# The oak of Gernika, where the Basque assemblies met for centuries; it came through the day.
	draw_rect(Rect2(560, 196, 10, 40), Color("#3a3a38"))
	draw_circle(Vector2(565, 186), 22, Color("#5a5a56"))
	draw_circle(Vector2(552, 196), 14, Color("#6a6a66"))
	draw_circle(Vector2(580, 194), 15, Color("#4e4e4a"))
	# Market stalls, with cattle pens at the edge of the square.
	for x in range(100, 260, 30):
		draw_line(Vector2(x, 320), Vector2(x, 340), Color("#4a4a48"), 2.0)
	draw_line(Vector2(100, 326), Vector2(250, 326), Color("#4a4a48"), 2.0)
	for i in 6:
		var x := 110 + i * 76
		draw_rect(Rect2(x, 150 + (i % 2) * 70, 40, 16), Color("#bdbdb6"))
		draw_line(Vector2(x, 150 + (i % 2) * 70), Vector2(x + 40, 150 + (i % 2) * 70), Color("#2a2a28"), 2.0)
	var font := get_theme_default_font()
	for sh in SHELTERS:
		draw_rect(Rect2(sh.x - 16, sh.y - 12, 32, 24), Color("#1c1c1a"))
		draw_string(font, Vector2(sh.x - 30, sh.y - 16), "refugio", HORIZONTAL_ALIGNMENT_CENTER, 60, 7, Color("#f0f0ea"))
	for p in people:
		if p["state"] == "safe":
			continue
		var pos: Vector2 = p["pos"]
		draw_circle(pos + Vector2(0, -7), 3.5, Color("#f0f0ea"))
		draw_rect(Rect2(pos.x - 4, pos.y - 4, 8, 11), Color("#3a3a38") if p["state"] == "stall" else Color("#f0f0ea"))
	draw_circle(me + Vector2(0, -7), 4, Color("#f0f0ea"))
	draw_rect(Rect2(me.x - 5, me.y - 4, 10, 12), Color("#141412"))
	draw_string(font, Vector2(6, 28), "%d / %d in the shelters" % [safe, PEOPLE], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#141412"))
