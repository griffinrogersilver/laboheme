extends "res://scripts/gallery/art_level.gd"
## Day 206: Le Bateau ivre (Rimbaud, 1871; public domain). You are the drunken boat, freed
## of its haulers, drifting down the river and out to sea. Steer between rocks and ice; pass
## through the glowing words to gather the poem's lines (Rimbaud's own French, with a plain
## English gloss written for the game). Score: words gathered, less what the rocks cost.

const LANES := 5
const SPEED := 150.0       # how fast the world scrolls toward the boat
const WORDS := 16
const LINES := [
	["Comme je descendais des Fleuves impassibles,", "As I went down the unmoved rivers,"],
	["Je ne me sentis plus guidé par les haleurs :", "I no longer felt the haulers' ropes guiding me:"],
	["Et dès lors, je me suis baigné dans le Poème", "And from then on I bathed in the Poem"],
	["De la Mer,", "of the Sea,"],
]

var lane := 2
var boat_x := 320.0
var things: Array = []    # each: {x: float, lane: int, kind: "rock"|"word"}
var gathered := 0
var knocks := 0
var _cool := 0.0
var _hold := false
var _ahead := 0.0


func _lane_y(l: int) -> float:
	return 120.0 + l * 46.0


func _setup() -> void:
	things.clear()
	var x := 700.0
	var words := 0
	while words < WORDS:
		x += rng.randf_range(70, 130)
		var l := rng.randi() % LANES
		if rng.randf() < 0.45:
			things.append({"x": x, "lane": l, "kind": "word"})
			words += 1
		else:
			things.append({"x": x, "lane": l, "kind": "rock"})
			if rng.randf() < 0.4:
				things.append({"x": x, "lane": (l + 2) % LANES, "kind": "rock"})
	time_left = minf(time_left, (x - boat_x) / SPEED + 3.0)


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_cool = maxf(0.0, _cool - delta)
	if absf(dir.y) > 0.5:
		if not _hold:
			lane = clampi(lane + (1 if dir.y > 0.0 else -1), 0, LANES - 1)
		_hold = true
	else:
		_hold = false
	_ahead += SPEED * delta
	for th in things:
		th["x"] = float(th["x"]) - SPEED * delta
		if int(th["lane"]) != lane or absf(float(th["x"]) - boat_x) > 12.0:
			continue
		if th["kind"] == "word":
			gathered += 1
			th["kind"] = "taken"
		elif th["kind"] == "rock" and _cool <= 0.0:
			knocks += 1
			_cool = 0.6
	things = things.filter(func(th): return float(th["x"]) > -40.0)


func autopilot() -> Array:
	# Head for the nearest word ahead; dodge a rock in this lane; let go between moves.
	if _hold:
		return [Vector2.ZERO, false]
	var target := lane
	var nearest := INF
	var rock_here := false
	for th in things:
		var dx := float(th["x"]) - boat_x
		if dx < 0.0 or dx > 140.0:
			continue
		if th["kind"] == "word" and dx < nearest:
			nearest = dx
			target = int(th["lane"])
		if th["kind"] == "rock" and int(th["lane"]) == lane and dx < 60.0:
			rock_here = true
	if rock_here and target == lane:
		target = lane + (1 if lane < LANES - 1 else -1)
	if target == lane:
		return [Vector2.ZERO, false]
	return [Vector2(0, 1 if target > lane else -1), false]


func line_count() -> int:
	return mini(LINES.size(), gathered * LINES.size() / WORDS)


func _progress() -> float:
	return clampf((float(gathered) - 0.5 * knocks) / float(WORDS), 0.0, 1.0)


func _done() -> bool:
	for th in things:
		if th["kind"] == "word":
			return false
	return true


func _draw_level() -> void:
	# The river widens into the sea: green banks give way to open blue as the poem goes on.
	var sea := clampf(t / maxf(1.0, float(work.get("seconds", 80)) * 0.6), 0.0, 1.0)
	draw_rect(Rect2(0, 0, W, H), Color("#2c5a5f").lerp(Color("#15365e"), sea))
	var bank := Color("#3f6a32").lerp(Color("#15365e"), sea)
	draw_rect(Rect2(0, 16, W, 70 - sea * 60), bank)
	draw_rect(Rect2(0, H - 50 + sea * 40, W, 50), bank)
	for i in 30:
		var x := fmod(i * 53.0 - _ahead * 0.6, W + 40.0) - 20.0
		draw_line(Vector2(x, 110 + (i * 37) % 230), Vector2(x + 14, 110 + (i * 37) % 230), Color(1, 1, 1, 0.18), 1.0)
	var font := get_theme_default_font()
	for th in things:
		var p := Vector2(float(th["x"]), _lane_y(int(th["lane"])))
		if th["kind"] == "rock":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-12, 8), p + Vector2(-6, -9), p + Vector2(5, -11), p + Vector2(13, 8)]),
				Color("#cfe4ee") if sea > 0.5 else Color("#4b4a44"))
		elif th["kind"] == "word":
			draw_circle(p, 9, Color(1.0, 0.86, 0.45, 0.85))
			draw_string(font, p + Vector2(-8, 4), "~", HORIZONTAL_ALIGNMENT_CENTER, 16, 10, Color("#5a3a10"))
	var b := Vector2(boat_x, _lane_y(lane))
	if _cool > 0.0 and int(_cool * 20.0) % 2 == 0:
		b.y += 2.0
	draw_colored_polygon(PackedVector2Array([b + Vector2(-16, -2), b + Vector2(16, -4), b + Vector2(10, 6), b + Vector2(-12, 6)]), Color("#6a4a2a"))
	draw_line(b + Vector2(0, -2), b + Vector2(0, -26), Color("#3a2a1a"), 2.0)
	draw_colored_polygon(PackedVector2Array([b + Vector2(1, -25), b + Vector2(14, -8), b + Vector2(1, -6)]), Color("#d8cfb8"))
	var shown := line_count()
	for i in shown:
		draw_string(font, Vector2(14, 300 + i * 14 - shown * 14 + 40), "%s   %s" % [LINES[i][0], LINES[i][1]], HORIZONTAL_ALIGNMENT_LEFT, W - 28, 7, Color(1, 0.95, 0.8, 0.9))
	draw_string(font, Vector2(6, 28), "%d / %d words" % [gathered, WORDS], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)


func _has_encore() -> bool:
	return false   # its length is the piece itself
