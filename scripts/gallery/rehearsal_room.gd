extends "res://scripts/gallery/art_level.gd"
## Day 209 (owner's pick, #14): The Rehearsal Room (inspired by Jim Morrison; an original level
## with invented music, none of his songs). A slow blues shuffle in a back room: beats fall
## toward the line; press the matching direction as each one lands, and the band plays it.

const AudioLib = preload("res://scripts/autoload/audio.gd")
const BPM := 104.0
const NOTES := 40
const LINE_Y := 300.0
const FALL := 1.6
const WINDOW := 0.16
const LANES := {"left": 220.0, "up": 290.0, "down": 350.0, "right": 420.0}
const PITCH := {"left": 40, "up": 43, "down": 45, "right": 47}   # E, G, A, B: a blues box

var notes: Array = []
var hits := 0
var _last := ""
var _flash := 0.0


func _setup() -> void:
	notes.clear()
	var beat := 60.0 / BPM
	var lanes := LANES.keys()
	var at := 2.0
	for i in NOTES:
		notes.append({"time": at, "lane": lanes[rng.randi() % lanes.size()], "state": "wait"})
		at += beat * (0.5 if i % 8 >= 6 else 1.0)   # the shuffle's two quick steps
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
	var pressed := lane != "" and lane != _last
	_last = lane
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
			_play(int(PITCH[lane]))


func _play(midi: int) -> void:
	if not is_inside_tree():
		return
	var buf := PackedFloat32Array()
	buf.resize(int(0.4 * AudioLib.RATE))
	buf = AudioLib._add_note(buf, 0.0, 0.38, midi, "pluck", 0.5)
	var p := AudioStreamPlayer.new()
	p.bus = "SFX"
	p.stream = AudioLib.to_wav(buf, false)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func autopilot() -> Array:
	for n in notes:
		if n["state"] == "wait" and absf(float(n["time"]) - t) <= WINDOW * 0.5:
			var want: String = n["lane"]
			if want == _last:
				return [Vector2.ZERO, false]
			var dirs := {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}
			return [dirs[want], false]
	return [Vector2.ZERO, false]


func _progress() -> float:
	return float(hits) / float(NOTES)


func _done() -> bool:
	return notes[-1]["state"] != "wait"


func _has_encore() -> bool:
	return false   # its length is the song itself


func _draw_level() -> void:
	# A back room: amp, drum kit, a bare bulb, egg-box foam on the walls.
	draw_rect(Rect2(0, 16, W, H - 16), Color("#2a1e1a"))
	for i in 6:
		draw_rect(Rect2(30 + i * 100, 60, 70, 110), Color("#4a3a2e"))
		for k in 4:
			draw_rect(Rect2(36 + i * 100, 66 + k * 26, 58, 18), Color("#55443a"))
	draw_rect(Rect2(0, 250, W, 110), Color("#3a2a22"))
	draw_line(Vector2(320, 16), Vector2(320, 40), Color("#1a1412"), 1.0)
	draw_circle(Vector2(320, 44), 6 + _flash * 20.0, Color("#f2d48a"))
	draw_circle(Vector2(560, 150), 40, Color("#1a1412"))
	draw_circle(Vector2(560, 150), 30, Color("#3a2a22"))
	draw_rect(Rect2(80, 150, 60, 80), Color("#6a4a2a"))
	draw_rect(Rect2(88, 160, 44, 44), Color("#2a1e18"))
	var font := get_theme_default_font()
	draw_line(Vector2(160, LINE_Y), Vector2(480, LINE_Y), Color("#e8dcc0"), 2.0)
	var arrows := {"left": "<", "up": "^", "down": "v", "right": ">"}
	for lane in LANES:
		draw_string(font, Vector2(float(LANES[lane]) - 10, LINE_Y + 22), arrows[lane], HORIZONTAL_ALIGNMENT_CENTER, 20, 14, Color("#e8dcc0"))
	for n in notes:
		if n["state"] != "wait":
			continue
		var dt := float(n["time"]) - t
		if dt > FALL:
			continue
		var x: float = LANES[n["lane"]]
		draw_circle(Vector2(x, LINE_Y - dt / FALL * 200.0), 9, Color("#d8a04a"))
	draw_string(font, Vector2(6, 30), "%d / %d beats" % [hits, NOTES], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
