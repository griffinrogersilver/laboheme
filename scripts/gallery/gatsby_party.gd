extends "res://scripts/gallery/art_level.gd"
## Day 206: The Great Gatsby (Fitzgerald, 1925; public domain in the US since 2021, and in
## Europe since 2011). A summer party on the lawn at West Egg: drift through the dancers,
## stop beside guests to overhear what they say about their host (each rumour written for the
## game), then walk down to the dock where a green light burns across the bay.

const SPEED := 95.0
const LISTEN := 1.2        # seconds beside a guest to hear their rumour
const DOCK := Vector2(560, 318)
const RUMOURS := [
	"They say he was a German spy in the war.",
	"Somebody told me he was at Oxford.",
	"He's a cousin of a king, I heard.",
	"He made it all in drugstores.",
	"Nobody has ever seen him at his own party.",
	"He bought the house just to be across the water from someone.",
	"He was in the army, an officer.",
	"His shirts come from England.",
	"Bootlegger. Everyone knows.",
	"He's never once had a drink here himself.",
]

var me := Vector2(80, 200)
var guests: Array = []     # each: {pos, home, rumour: int, heard: bool, listen: float}
var heard := 0
var at_dock := false
var last_rumour := ""


func _setup() -> void:
	guests.clear()
	for i in RUMOURS.size():
		var home := Vector2(140 + (i % 5) * 80 + rng.randf_range(-15, 15), 120 + (i / 5) * 90 + rng.randf_range(-15, 15))
		guests.append({"pos": home, "home": home, "rumour": i, "heard": false, "listen": 0.0, "phase": rng.randf() * TAU})


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me = (me + dir * SPEED * delta).clamp(Vector2(10, 40), Vector2(W - 10, H - 10))
	for g in guests:
		var home: Vector2 = g["home"]
		g["pos"] = home + Vector2(cos(t * 1.7 + float(g["phase"])), sin(t * 2.3 + float(g["phase"]))) * 14.0
		if g["heard"]:
			continue
		if (g["pos"] as Vector2).distance_to(me) < 20.0:
			g["listen"] = float(g["listen"]) + delta
			if float(g["listen"]) >= LISTEN:
				g["heard"] = true
				heard += 1
				last_rumour = RUMOURS[int(g["rumour"])]
		else:
			g["listen"] = 0.0
	if heard >= RUMOURS.size() and me.distance_to(DOCK) < 16.0:
		at_dock = true


func autopilot() -> Array:
	var target := DOCK
	var d := INF
	for g in guests:
		if not g["heard"] and (g["pos"] as Vector2).distance_squared_to(me) < d:
			d = (g["pos"] as Vector2).distance_squared_to(me)
			target = g["pos"]
	if me.distance_to(target) < 6.0:
		return [Vector2.ZERO, false]
	return [(target - me).normalized(), false]


func _progress() -> float:
	return 0.85 * float(heard) / float(RUMOURS.size()) + (0.15 if at_dock else 0.0)


func _done() -> bool:
	return at_dock


func _draw_level() -> void:
	# Night lawn, strings of lamps, the house glowing behind, the bay and its green light.
	draw_rect(Rect2(0, 0, W, H), Color("#0e1a2b"))
	draw_rect(Rect2(0, 16, W, 50), Color("#f0d48a"))
	for x in range(20, 640, 44):
		draw_rect(Rect2(x, 24, 22, 30), Color("#fff3c4"))
	draw_rect(Rect2(0, 66, W, 230), Color("#24442c"))
	draw_rect(Rect2(0, 296, W, 64), Color("#10233d"))
	for i in 15:
		var x := 20.0 + i * 43.0
		draw_line(Vector2(x, 70), Vector2(x + 43, 70), Color("#e9c46a"), 1.0)
		draw_circle(Vector2(x, 72), 2.5, [Color("#f2c443"), Color("#e86a5a"), Color("#7ab6e8")][i % 3])
	draw_rect(Rect2(DOCK.x - 6, 290, 12, 34), Color("#6a5236"))
	var pulse := 0.6 + 0.4 * sin(t * 2.0)
	draw_circle(Vector2(620, 316), 3.0, Color(0.3, 1.0, 0.45, pulse))
	draw_circle(Vector2(620, 316), 8.0, Color(0.3, 1.0, 0.45, 0.15 * pulse))
	var font := get_theme_default_font()
	for g in guests:
		var p: Vector2 = g["pos"]
		var c := Color("#c9b78a") if g["heard"] else Color("#f6e9c9")
		draw_circle(p + Vector2(0, -8), 4, c)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-5, -4), p + Vector2(5, -4), p + Vector2(7, 8), p + Vector2(-7, 8)]),
			[Color("#b23a48"), Color("#e0b84a"), Color("#3a6ea5"), Color("#e8e2d0")][int(g["rumour"]) % 4])
		if not g["heard"] and float(g["listen"]) > 0.0:
			draw_arc(p + Vector2(0, -8), 9, -PI / 2, -PI / 2 + TAU * float(g["listen"]) / LISTEN, 16, GOLD, 1.5)
	draw_circle(me + Vector2(0, -8), 4, Color("#f3d3b5"))
	draw_colored_polygon(PackedVector2Array([me + Vector2(-5, -4), me + Vector2(5, -4), me + Vector2(5, 8), me + Vector2(-5, 8)]), Color("#f4f4f0"))
	if last_rumour != "":
		draw_string(font, Vector2(0, 340), "“%s”" % last_rumour, HORIZONTAL_ALIGNMENT_CENTER, W, 9, PAPER)
	var hint := "%d / %d rumours" % [heard, RUMOURS.size()]
	if heard >= RUMOURS.size() and not at_dock:
		hint += "   · now go down to the dock"
	draw_string(font, Vector2(6, 30), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#2a1e10"))   # dark on the lamp-lit house
