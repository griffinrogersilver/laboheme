extends "res://scripts/gallery/art_level.gd"
## Day 206: Gymnopédie No. 1 (Satie, 1888; public domain). Play the melody: the left hand
## sways on its own (a low note, then a soft chord, in slow 3/4); each melody note drifts in
## from the right, and pressing E as it reaches the line plays it. Score: notes played in time.
## The opening phrase, played twice: "Lent et douloureux".

const AudioLib = preload("res://scripts/autoload/audio.gd")
const BPM := 72.0
const WINDOW := 0.22
const LINE_X := 160.0
const SPAN := 3.0   # seconds a note takes to cross to the line
# [beat, midi, beats long]; beats count from the first bar of the left hand.
const PHRASE := [[13, 78, 1], [14, 81, 1], [15, 79, 1], [16, 78, 1], [17, 73, 1], [18, 71, 1],
	[19, 73, 1], [20, 74, 1], [21, 69, 3], [24, 66, 9]]
const PHRASE_BEATS := 36

var notes: Array = []   # each: {time: float, midi: int, len: float, state: String}
var hits := 0
var _was_down := false
var _player: AudioStreamPlayer
var _ripples: Array = []


func _beat() -> float:
	return 60.0 / BPM


func _setup() -> void:
	notes.clear()
	for rep in 2:
		for n in PHRASE:
			notes.append({"time": (int(n[0]) + rep * PHRASE_BEATS) * _beat(), "midi": int(n[1]),
				"len": int(n[2]) * _beat(), "state": "wait"})
	time_left = float(notes[-1]["time"]) + 4.0


func _ready() -> void:
	super._ready()
	_player = AudioStreamPlayer.new()
	_player.bus = "Music"
	add_child(_player)
	_player.stream = AudioLib.to_wav(left_hand(), false)


## The accompaniment: bass on beat 1, chord on beat 2, alternating G major 7 and D major 7.
func left_hand() -> PackedFloat32Array:
	var total_beats := PHRASE_BEATS * 2 + 3
	var out := PackedFloat32Array()
	out.resize(int(total_beats * _beat() * AudioLib.RATE))
	var bars := total_beats / 3
	for bar in bars:
		var start := bar * 3 * _beat()
		var g := bar % 2 == 0
		out = AudioLib._add_note(out, start, _beat() * 0.95, 43 if g else 38, "piano", 0.35)
		for m in ([59, 62, 66] if g else [57, 61, 66]):
			out = AudioLib._add_note(out, start + _beat(), _beat() * 1.9, m, "piano", 0.16)
	return AudioLib._normalise(out, 0.5)


func begin() -> void:
	super.begin()
	if _player != null:
		Audio.music_player.stop()
		_player.play()


func leave() -> void:
	if _player != null:
		_player.stop()
	Audio.play_theme("1887")
	super.leave()


func _step(delta: float, _dir: Vector2, act: bool) -> void:
	var pressed := act and not _was_down
	_was_down = act
	for r in _ripples:
		r[1] = float(r[1]) + delta
	_ripples = _ripples.filter(func(r): return float(r[1]) < 1.5)
	for n in notes:
		if n["state"] != "wait":
			continue
		var dt := float(n["time"]) - t
		if dt < -WINDOW:
			n["state"] = "miss"
		elif pressed and absf(dt) <= WINDOW:
			n["state"] = "hit"
			hits += 1
			pressed = false
			_ripples.append([int(n["midi"]), 0.0])
			if _player != null and _player.playing:
				var buf := PackedFloat32Array()
				buf.resize(int(float(n["len"]) * AudioLib.RATE))
				buf = AudioLib._add_note(buf, 0.0, float(n["len"]) * 0.98, int(n["midi"]), "piano", 0.4)
				var one := AudioStreamPlayer.new()
				one.bus = "Music"
				one.stream = AudioLib.to_wav(buf, false)
				add_child(one)
				one.finished.connect(one.queue_free)
				one.play()


func autopilot() -> Array:
	for n in notes:
		if n["state"] == "wait" and absf(float(n["time"]) - t) <= WINDOW * 0.5:
			return [Vector2.ZERO, not _was_down]
	return [Vector2.ZERO, false]


func _progress() -> float:
	return float(hits) / float(notes.size())


func _done() -> bool:
	return notes[-1]["state"] != "wait" and t > float(notes[-1]["time"]) + 2.0


func _draw_level() -> void:
	# A pale, still room: grey-green wall, a long staff, notes drifting in like dancers.
	draw_rect(Rect2(0, 0, W, H), Color("#d9dccf"))
	draw_rect(Rect2(0, 250, W, 110), Color("#c5c8b8"))
	for i in 5:
		draw_line(Vector2(40, 120 + i * 14), Vector2(W - 40, 120 + i * 14), Color("#7d8478"), 1.0)
	draw_line(Vector2(LINE_X, 100), Vector2(LINE_X, 200), Color("#3d4a5a"), 2.0)
	for r in _ripples:
		var a := 1.0 - float(r[1]) / 1.5
		draw_arc(Vector2(LINE_X, _note_y(int(r[0]))), 8.0 + float(r[1]) * 40.0, 0, TAU, 32, Color(0.24, 0.29, 0.35, a), 1.5)
	for n in notes:
		var dt := float(n["time"]) - t
		if dt > SPAN or dt < -1.0:
			continue
		var x := LINE_X + dt / SPAN * (W - 40 - LINE_X)
		var y := _note_y(int(n["midi"]))
		var col := Color("#3d4a5a") if n["state"] == "wait" else (Color("#a8b6c4") if n["state"] == "hit" else Color("#b9a8a0"))
		draw_line(Vector2(x, y), Vector2(x + float(n["len"]) / SPAN * (W - 40 - LINE_X), y), Color(col, 0.35), 4.0)
		draw_circle(Vector2(x, y), 5, col)
	var font := get_theme_default_font()
	draw_string(font, Vector2(0, 70), "Lent et douloureux", HORIZONTAL_ALIGNMENT_CENTER, W, 12, Color("#5a6470"))
	draw_string(font, Vector2(6, 28), "%d / %d notes" % [hits, notes.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#3d4a5a"))
	# Two figures sway to the left hand's beat.
	var sway := sin(t * TAU / (3.0 * _beat())) * 4.0
	for fx in [460.0, 520.0]:
		draw_circle(Vector2(fx + sway, 252), 6, Color("#8a8f86"))
		draw_line(Vector2(fx + sway, 258), Vector2(fx, 300), Color("#8a8f86"), 3.0)


func _note_y(midi: int) -> float:
	return 190.0 - (midi - 64) * 4.0


func _has_encore() -> bool:
	return false   # its length is the piece itself
