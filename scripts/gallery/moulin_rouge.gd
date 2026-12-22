extends "res://scripts/gallery/art_level.gd"
## Day 206: Moulin Rouge – La Goulue (Toulouse-Lautrec's poster, 1891; public domain). A
## quadrille in poster colours: steps fall toward the dance floor line; press the matching
## direction as each one lands. The crowd behind is flat black, as on the poster.

const BPM := 132.0
const NOTES := 48
const LINE_Y := 300.0
const FALL := 1.6          # seconds a step takes to fall to the line
const WINDOW := 0.16       # seconds either side of the beat that count as a hit
const LANES := {"left": 220.0, "up": 290.0, "down": 350.0, "right": 420.0}

var notes: Array = []      # each: {time: float, lane: String, state: "wait"|"hit"|"miss"}
var hits := 0
var _last_lane := ""
var _flash := 0.0


func _setup() -> void:
	notes.clear()
	var beat := 60.0 / BPM
	var lanes := LANES.keys()
	var at := 2.0
	for i in NOTES:
		notes.append({"time": at, "lane": lanes[rng.randi() % lanes.size()], "state": "wait"})
		at += beat * (0.5 if i % 8 >= 6 else 1.0)   # two quick steps closing every eight
	time_left = minf(time_left, float(notes[-1]["time"]) + 2.0)


static func lane_of(dir: Vector2) -> String:
	if dir.length() < 0.5:
		return ""
	if absf(dir.x) > absf(dir.y):
		return "right" if dir.x > 0.0 else "left"
	return "down" if dir.y > 0.0 else "up"


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_flash = maxf(0.0, _flash - delta)
	var lane := lane_of(dir)
	var pressed := lane != "" and lane != _last_lane
	_last_lane = lane
	for n in notes:
		if n["state"] != "wait":
			continue
		var dt := float(n["time"]) - t
		if dt < -WINDOW:
			n["state"] = "miss"
		elif pressed and absf(dt) <= WINDOW and n["lane"] == lane:
			n["state"] = "hit"
			hits += 1
			_flash = 0.15
			pressed = false


func autopilot() -> Array:
	for n in notes:
		if n["state"] == "wait" and absf(float(n["time"]) - t) <= WINDOW * 0.5:
			var want: String = n["lane"]
			if want == _last_lane:
				return [Vector2.ZERO, false]   # let go so the next press counts
			var dirs := {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}
			return [dirs[want], false]
	return [Vector2.ZERO, false]


func _progress() -> float:
	return float(hits) / float(NOTES)


func _done() -> bool:
	return notes[-1]["state"] != "wait"


func _draw_level() -> void:
	# Poster colours: a yellow lamp-lit floor, red lettering, flat black crowd.
	draw_rect(Rect2(0, 0, W, H), Color("#e8d9a8"))
	draw_rect(Rect2(0, 0, W, 34), Color("#e8d9a8"))
	var font := get_theme_default_font()
	draw_string(font, Vector2(0, 60), "MOULIN ROUGE", HORIZONTAL_ALIGNMENT_CENTER, W, 30, Color("#c0281e"))
	draw_string(font, Vector2(0, 82), "CONCERT · BAL", HORIZONTAL_ALIGNMENT_CENTER, W, 12, Color("#1d1a18"))
	for i in 6:
		draw_circle(Vector2(60 + i * 104, 100), 10, Color("#f2c443"))
	var crowd := PackedVector2Array([Vector2(0, 200)])
	for x in range(0, 660, 20):
		crowd.append(Vector2(x, 170 + (x * 7) % 26))
	crowd.append(Vector2(W, 200))
	crowd.append(Vector2(W, 240))
	crowd.append(Vector2(0, 240))
	draw_colored_polygon(crowd, Color("#14110f"))
	# The dancer: white petticoats that flare on every hit.
	var flare := 10.0 + _flash * 120.0
	draw_colored_polygon(PackedVector2Array([Vector2(540, 250), Vector2(540 - flare - 18, 300), Vector2(540 + flare + 18, 300)]), Color("#fbf6ea"))
	draw_circle(Vector2(540, 232), 8, Color("#f3d3b5"))
	draw_rect(Rect2(534, 214, 12, 8), Color("#e9b234"))
	draw_line(Vector2(100, LINE_Y), Vector2(540, LINE_Y), Color("#1d1a18"), 2.0)
	var arrows := {"left": "<", "up": "^", "down": "v", "right": ">"}
	for lane in LANES:
		draw_string(font, Vector2(float(LANES[lane]) - 10, LINE_Y + 22), arrows[lane], HORIZONTAL_ALIGNMENT_CENTER, 20, 14, Color("#1d1a18"))
	for n in notes:
		if n["state"] != "wait":
			continue
		var dt := float(n["time"]) - t
		if dt > FALL:
			continue
		var y := LINE_Y - dt / FALL * 200.0
		var x: float = LANES[n["lane"]]
		draw_circle(Vector2(x, y), 9, Color("#c0281e"))
		draw_string(font, Vector2(x - 10, y + 5), arrows[n["lane"]], HORIZONTAL_ALIGNMENT_CENTER, 20, 12, Color("#fbf6ea"))
	draw_string(font, Vector2(6, 28), "%d / %d steps" % [hits, NOTES], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#1d1a18"))


func _has_encore() -> bool:
	return false   # its length is the piece itself
