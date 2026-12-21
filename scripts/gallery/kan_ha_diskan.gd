extends "res://scripts/gallery/art_level.gd"
## Day 206: Kan ha diskan (Annie Kerlan, the game's invented folk singer; her song is the game's
## own). Breton call-and-response singing for a fest-noz: the caller sings a phrase of notes;
## answer it back, note for note, with the four directions. Each round the phrase grows by one.

const ROUNDS := 8
const NOTE_TIME := 0.5
const PITCHES := [67, 69, 71, 74]   # up, right, down, left as G A B D
const DIRS := ["up", "right", "down", "left"]

var phrase: Array = []     # indexes into DIRS
var phase := "call"        # call → answer
var heard := 0             # notes the player has answered in this round
var rounds_won := 0
var mistakes := 0
var _clock := 0.0
var _last := ""
var _flash := -1


func _setup() -> void:
	phrase = [rng.randi() % 4, rng.randi() % 4]
	phase = "call"
	_clock = 0.0


static func dir_name(dir: Vector2) -> String:
	if dir.length() < 0.5:
		return ""
	if absf(dir.x) > absf(dir.y):
		return "right" if dir.x > 0.0 else "left"
	return "down" if dir.y > 0.0 else "up"


func calling_note() -> int:
	return int(_clock / NOTE_TIME) if phase == "call" else -1


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	_clock += delta
	if phase == "call":
		var n := calling_note()
		if n != _flash and n < phrase.size():
			_flash = n
			_play(int(phrase[n]))
		if _clock >= NOTE_TIME * (phrase.size() + 0.5):
			phase = "answer"
			heard = 0
			_flash = -1
		_last = dir_name(dir)
		return
	var dn := dir_name(dir)
	var pressed := dn != "" and dn != _last
	_last = dn
	if not pressed:
		return
	var i := DIRS.find(dn)
	_play(i)
	if i == int(phrase[heard]):
		heard += 1
		if heard >= phrase.size():
			rounds_won += 1
			phrase.append(rng.randi() % 4)
			phase = "call"
			_clock = -0.6
	else:
		mistakes += 1
		phase = "call"     # the caller sings it again
		_clock = -0.6
		if mistakes % 2 == 0:
			phrase.resize(maxi(2, phrase.size() - 1))


func _play(i: int) -> void:
	if not is_inside_tree():
		return
	var lib = load("res://scripts/autoload/audio.gd")
	var buf := PackedFloat32Array()
	buf.resize(int(0.4 * lib.RATE))
	buf = lib._add_note(buf, 0.0, 0.38, int(PITCHES[i]), "accordion", 0.4)
	var p := AudioStreamPlayer.new()
	p.bus = "SFX"
	p.stream = lib.to_wav(buf, false)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func autopilot() -> Array:
	if phase != "answer":
		return [Vector2.ZERO, false]
	if _last != "":
		return [Vector2.ZERO, false]
	var v := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
	return [v[int(phrase[heard])], false]


func _progress() -> float:
	return clampf((float(rounds_won) - 0.25 * mistakes) / ROUNDS, 0.0, 1.0)


func _done() -> bool:
	return rounds_won >= ROUNDS


func _draw_level() -> void:
	# A barn at night, strings of bulbs, dancers' linked arms in a ring.
	draw_rect(Rect2(0, 16, W, H - 16), Color("#1e2a24"))
	draw_rect(Rect2(0, 260, W, 100), Color("#5a4632"))
	for i in 14:
		var a := TAU * i / 14.0 + t * 0.4
		var p := Vector2(320, 300) + Vector2(cos(a) * 180.0, sin(a) * 30.0)
		draw_circle(p + Vector2(0, -16), 4, Color("#e2c4a4"))
		draw_rect(Rect2(p.x - 4, p.y - 12, 8, 14), Color("#2a2a3a") if i % 2 else Color("#7a2a2a"))
	var centre := Vector2(320, 150)
	var offs := [Vector2(0, -50), Vector2(60, 0), Vector2(0, 50), Vector2(-60, 0)]
	var cols := [Color("#e9b234"), Color("#c0281e"), Color("#3a7ab0"), Color("#5f9a4a")]
	var lit := -1
	if phase == "call":
		var n := calling_note()
		if n >= 0 and n < phrase.size():
			lit = int(phrase[n])
	elif _last != "":
		lit = DIRS.find(_last)
	for i in 4:
		var c: Color = cols[i]
		draw_circle(centre + offs[i], 20, c if i == lit else c.darkened(0.6))
	var font := get_theme_default_font()
	draw_string(font, Vector2(0, 240), "the caller sings…" if phase == "call" else "your answer: %d / %d" % [heard, phrase.size()],
		HORIZONTAL_ALIGNMENT_CENTER, W, 9, PAPER)
	draw_string(font, Vector2(6, 30), "%d / %d phrases" % [rounds_won, ROUNDS], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, PAPER)
