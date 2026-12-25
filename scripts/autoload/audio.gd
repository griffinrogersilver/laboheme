extends Node
## Procedural audio: every sound is synthesised at runtime, so the project ships no audio files.
## - One looping era theme (4 bars, composed from a seeded chord progression and scale),
##   built on a worker thread and faded in; other eras are pre-composed in the background.
## - A city ambience bed (filtered noise with a slow swell), quieter at night.
## - Short sound effects: click, coin, page, levelup.
## Press M to mute.

const RATE := 11025          # lo-fi sample rate suits the pixel look and keeps generation fast
const MUSIC_DB := -15.0
const AMBIENCE_DB := -24.0
const NIGHT_DROP_DB := -6.0

# Era themes: tempo, beats per bar, scale (semitones), root MIDI note, instrument,
# chord progression (scale degrees, one per bar), swing.
const THEMES := {
	"1872": {"bpm": 138, "beats": 3, "scale": [0, 2, 3, 5, 7, 8, 10], "root": 57, "instr": "accordion", "prog": [0, 3, 4, 0], "swing": false},
	"1874": {"bpm": 84, "beats": 4, "scale": [0, 2, 4, 5, 7, 9, 11], "root": 60, "instr": "piano", "prog": [0, 5, 3, 4], "swing": false},
	"1887": {"bpm": 150, "beats": 2, "scale": [0, 2, 4, 5, 7, 9, 11], "root": 62, "instr": "square", "prog": [0, 4, 0, 4], "swing": false},
	"1925": {"bpm": 112, "beats": 4, "scale": [0, 3, 5, 6, 7, 10], "root": 58, "instr": "piano", "prog": [0, 3, 0, 4], "swing": true},
	"1929": {"bpm": 124, "beats": 4, "scale": [0, 2, 4, 5, 7, 9, 10], "root": 60, "instr": "piano", "prog": [0, 5, 1, 4], "swing": true},   # hot jazz at the Jockey
	"1947": {"bpm": 168, "beats": 4, "scale": [0, 2, 3, 5, 7, 9, 10], "root": 55, "instr": "piano", "prog": [1, 4, 0, 5], "swing": true},   # bebop in a cellar
	"1971": {"bpm": 96, "beats": 4, "scale": [0, 3, 5, 7, 10], "root": 52, "instr": "pluck", "prog": [0, 4, 2, 3], "swing": false},
}

var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var _sfx_players: Array = []
var _sfx_index := 0
var _music_cache := {}
var _sfx_cache := {}
var _current_theme := ""
var muted := false
# Background composition (day 26): themes are built on WorkerThreadPool so entering an era never
# stalls the game. Finished streams are handed over under a mutex and picked up in _process().
var _mutex := Mutex.new()
var _finished := {}            # era -> AudioStreamWAV, written by worker tasks
var _tasks := {}               # era -> WorkerThreadPool task id
var _prefetch: Array = []      # eras still to compose quietly in the background
var _fade: Tween
var _prefetch_started := false


func _ready() -> void:
	for bus in ["Music", "SFX", "Ambience"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.volume_db = MUSIC_DB
	add_child(music_player)
	ambience_player = AudioStreamPlayer.new()
	ambience_player.bus = "Ambience"
	ambience_player.volume_db = AMBIENCE_DB
	add_child(ambience_player)
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		p.volume_db = -8.0
		add_child(p)
		_sfx_players.append(p)
	Events.era_changed.connect(play_theme)
	Events.time_changed.connect(_on_time_changed)
	Events.story_card.connect(func(_t, _b): play_sfx("page"))
	if not InputMap.has_action("mute"):
		InputMap.add_action("mute")
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_M
		InputMap.action_add_event("mute", ev)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		set_muted(not muted)


func set_muted(m: bool) -> void:
	muted = m
	AudioServer.set_bus_mute(0, muted)
	Events.toast.emit("Sound off" if muted else "Sound on")


func play_theme(era_id: String) -> void:
	if era_id == _current_theme or not THEMES.has(era_id):
		return
	_current_theme = era_id
	if _music_cache.has(era_id):
		_start_music(era_id)
	else:
		request_theme(era_id)
	if ambience_player.stream == null and not _tasks.has("_ambience"):
		_tasks["_ambience"] = WorkerThreadPool.add_task(_build_ambience, false, "ambience")
	if not _prefetch_started:
		_prefetch_started = true
		for e in THEMES:
			if e != era_id:
				_prefetch.append(e)


## Starts composing a theme on a worker thread (no-op if cached or already in progress).
func request_theme(era_id: String) -> void:
	if _music_cache.has(era_id) or _tasks.has(era_id):
		return
	_tasks[era_id] = WorkerThreadPool.add_task(_build_theme.bind(era_id), false, "compose " + era_id)


func _build_theme(era_id: String) -> void:  # runs on a worker thread
	var stream := to_wav(compose_theme(era_id), true)
	_mutex.lock()
	_finished[era_id] = stream
	_mutex.unlock()


func _build_ambience() -> void:  # runs on a worker thread
	var stream := to_wav(ambience(6.0), true)
	_mutex.lock()
	_finished["_ambience"] = stream
	_mutex.unlock()


func _process(_delta: float) -> void:
	poll_tasks()


func _exit_tree() -> void:
	# Never leave worker tasks running when the game closes.
	for key in _tasks:
		WorkerThreadPool.wait_for_task_completion(_tasks[key])
	_tasks.clear()


## Collects finished background work. Public so tests can drive it without frames.
func poll_tasks() -> void:
	for key in _tasks.keys():
		var id: int = _tasks[key]
		if not WorkerThreadPool.is_task_completed(id):
			continue
		WorkerThreadPool.wait_for_task_completion(id)
		_tasks.erase(key)
		_mutex.lock()
		var stream = _finished.get(key)
		_finished.erase(key)
		_mutex.unlock()
		if stream == null:
			continue
		if key == "_bells":
			_sfx_cache["bells"] = stream
			play_sfx("bells")
			continue
		if key == "_ambience":
			ambience_player.stream = stream
			ambience_player.play()
		else:
			_music_cache[key] = stream
			if key == _current_theme:
				_start_music(key)
	# Compose one more era quietly whenever nothing else is running.
	if _tasks.is_empty() and not _prefetch.is_empty():
		request_theme(_prefetch.pop_front())


func _start_music(era_id: String) -> void:
	music_player.stream = _music_cache[era_id]
	music_player.volume_db = -40.0
	music_player.play()
	if _fade != null and _fade.is_valid():
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(music_player, "volume_db", _target_music_db(), 1.5)


func _target_music_db() -> float:
	var night := Game.minute >= 22 * 60 or Game.minute < 6 * 60
	return MUSIC_DB + (NIGHT_DROP_DB if night else 0.0)


func play_sfx(name: String) -> void:
	if not _sfx_cache.has(name):
		var buf := make_sfx(name)
		if buf.is_empty():
			return
		_sfx_cache[name] = to_wav(buf, false)
	var p: AudioStreamPlayer = _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	p.stream = _sfx_cache[name]
	p.play()


## Day 240: a song the player wrote, from its three lines (systems/tunes.gd). The era's music
## steps back while it plays.
var _tune_player: AudioStreamPlayer = null


func play_tune(lines: Array, form: String, era_id: String) -> void:
	if _tune_player == null:
		_tune_player = AudioStreamPlayer.new()
		_tune_player.bus = "Music"
		_tune_player.volume_db = -7.0
		add_child(_tune_player)
		_tune_player.finished.connect(func() -> void: music_player.volume_db = _target_music_db())
	var tune: PackedFloat32Array = load("res://scripts/systems/tunes.gd").compose(lines, form, era_id)
	if _fade != null and _fade.is_valid():
		_fade.kill()
	music_player.volume_db = -40.0
	_tune_player.stream = to_wav(tune, false)
	_tune_player.play()


func stop_tune() -> void:
	if _tune_player != null and _tune_player.playing:
		_tune_player.stop()
		music_player.volume_db = _target_music_db()


## Day 218: the bells. The angelus rings at noon every day, and the bells ring for Mass at ten
## on Sunday mornings.
static func bell_due(minute: int, day: int) -> String:
	if minute >= 12 * 60 and minute < 12 * 60 + 10:
		return "noon:%d" % day
	if (day - 1) % 7 == 6 and minute >= 10 * 60 and minute < 10 * 60 + 10:
		return "mass:%d" % day
	return ""


var _rung := ""


## The bell takes a moment to synthesise, so the first time it's built on a worker thread and
## rings as soon as it's ready.
func _ring_bells() -> void:
	if _sfx_cache.has("bells"):
		play_sfx("bells")
	elif not _tasks.has("_bells"):
		_tasks["_bells"] = WorkerThreadPool.add_task(_build_bells)


func _build_bells() -> void:  # runs on a worker thread
	var s := to_wav(make_sfx("bells"), false)
	_mutex.lock()
	_finished["_bells"] = s
	_mutex.unlock()


func _on_time_changed() -> void:
	var due := bell_due(Game.minute, Game.day)
	if due != "" and due != _rung:
		_rung = due
		_ring_bells()
	var night := Game.minute >= 22 * 60 or Game.minute < 6 * 60
	var drop := NIGHT_DROP_DB if night else 0.0
	if _fade == null or not _fade.is_running():
		music_player.volume_db = _target_music_db()
	ambience_player.volume_db = AMBIENCE_DB + drop * 1.5


## Synthesis ---------------------------------------------------------------------------------

static func midi_hz(m: float) -> float:
	return 440.0 * pow(2.0, (m - 69.0) / 12.0)


## Composes a 4-bar looping theme for an era. Deterministic: the same era always sounds the same.
static func compose_theme(era_id: String) -> PackedFloat32Array:
	var th: Dictionary = THEMES[era_id]
	var beat_s := 60.0 / float(th["bpm"])
	var beats: int = th["beats"]
	var bars: int = th["prog"].size()
	var total := int(beat_s * beats * bars * RATE)
	var out := PackedFloat32Array()
	out.resize(total)
	var scale: Array = th["scale"]
	var root: int = th["root"]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("theme" + era_id)
	var degree := 0
	for bar in bars:
		var chord_deg: int = th["prog"][bar]
		var chord_root := root + _scale_note(scale, chord_deg)
		var bar_start := bar * beats * beat_s
		# Bass: root on beat 1, fifth on the middle beat.
		out = _add_note(out, bar_start, beat_s * 0.9, chord_root - 12, "bass", 0.55)
		if beats >= 2:
			out = _add_note(out, bar_start + beat_s * (beats / 2), beat_s * 0.9, chord_root - 5, "bass", 0.45)
		# Chord stabs (off-beats) for the waltz, music hall and jazz.
		if beats != 4 or th["swing"]:
			for b in range(1, beats):
				for iv in [0, 4 if scale.has(4) else 3, 7]:
					out = _add_note(out, bar_start + b * beat_s, beat_s * 0.5, chord_root + iv, th["instr"], 0.12)
		# Melody: one or two notes per beat, stepping through the scale near the chord.
		for b in beats:
			var subdiv := 2 if rng.randf() < 0.45 else 1
			for s in subdiv:
				if rng.randf() < 0.15:
					continue
				degree = clampi(degree + rng.randi_range(-2, 2), -2, 9)
				if s == 0 and b == 0:
					degree = chord_deg + 7 * int(rng.randf() < 0.5)
				var t := bar_start + b * beat_s
				var dur := beat_s / subdiv
				if subdiv == 2 and s == 1:
					t += dur * (1.33 if th["swing"] else 1.0)
					dur *= 0.67 if th["swing"] else 1.0
				out = _add_note(out, t, dur * 0.95, root + 12 + _scale_note(scale, degree), th["instr"], 0.32)
	out = _normalise(out, 0.8)
	return out


static func _scale_note(scale: Array, degree: int) -> int:
	var n := scale.size()
	var octave := floori(float(degree) / n)
	var idx := degree - octave * n
	return int(scale[idx]) + 12 * octave


static func _add_note(out: PackedFloat32Array, start_s: float, dur_s: float, midi: int, instr: String, amp: float) -> PackedFloat32Array:
	var f := midi_hz(midi)
	var start := int(start_s * RATE)
	var length := int(dur_s * RATE)
	var size := out.size()
	if instr == "pluck":
		return _add_pluck(out, start, length, f, amp)
	var w := TAU * f / RATE
	for i in length:
		var idx := (start + i) % size  # wrap so the loop seam is seamless
		var t := float(i) / RATE
		var v := 0.0
		match instr:
			"piano":
				v = (sin(w * i) + 0.4 * sin(2.0 * w * i) + 0.15 * sin(3.0 * w * i)) * exp(-3.2 * t)
			"accordion":
				var vib := 1.0 + 0.004 * sin(TAU * 5.5 * t)
				v = (0.6 * signf(sin(w * i * vib)) + 0.4 * sin(2.0 * w * i)) * minf(1.0, t * 30.0) * 0.6
			"square":
				v = 0.5 * signf(sin(w * i)) * exp(-4.0 * t)
			"bass":
				v = (2.0 / PI) * asin(sin(w * i)) * exp(-2.0 * t)
		# Short release so notes don't click.
		var rel := minf(1.0, float(length - i) / (0.01 * RATE))
		out[idx] += v * amp * rel
	return out


## Karplus–Strong plucked string.
static func _add_pluck(out: PackedFloat32Array, start: int, length: int, f: float, amp: float) -> PackedFloat32Array:
	var period := maxi(2, int(RATE / f))
	var ring := PackedFloat32Array()
	ring.resize(period)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f * 1000.0)
	for i in period:
		ring[i] = rng.randf_range(-1.0, 1.0)
	var size := out.size()
	for i in length:
		var a := i % period
		var b := (i + 1) % period
		var v := ring[a]
		ring[a] = 0.5 * (ring[a] + ring[b]) * 0.996
		out[(start + i) % size] += v * amp
	return out


## City ambience: low-passed noise with a slow swell, like distant traffic and voices.
static func ambience(seconds: float) -> PackedFloat32Array:
	var n := int(seconds * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1872
	var lp := 0.0
	for i in n:
		lp += 0.04 * (rng.randf_range(-1.0, 1.0) - lp)
		var swell := 0.6 + 0.4 * sin(TAU * float(i) / n)  # one swell per loop: seamless
		out[i] = lp * swell
	out = _normalise(out, 0.6)
	return out


static func make_sfx(name: String) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	match name:
		"click":
			out.resize(int(0.035 * RATE))
			for i in out.size():
				out[i] = 0.5 * signf(sin(TAU * 1400.0 * i / RATE)) * exp(-90.0 * float(i) / RATE)
		"coin":
			out.resize(int(0.22 * RATE))
			for i in out.size():
				var t := float(i) / RATE
				var f := 988.0 if t < 0.07 else 1319.0
				out[i] = 0.5 * sin(TAU * f * t) * exp(-10.0 * t)
		"page":
			out.resize(int(0.25 * RATE))
			var rng := RandomNumberGenerator.new()
			rng.seed = 7
			var lp := 0.0
			for i in out.size():
				var t := float(i) / out.size()
				lp += 0.3 * (rng.randf_range(-1.0, 1.0) - lp)
				out[i] = lp * sin(PI * t) * 0.7
		"barrel_organ":   # day 228: a few bars of a waltz on a street organ, reedy and a little wheezy
			out.resize(int(5.2 * RATE))
			var tune := [67, 72, 76, 79, 77, 76, 74, 71, 74, 77, 76, 74, 72, 76, 72, 67, 72, 0]
			var beat := 0.28
			for i in tune.size():
				if int(tune[i]) > 0:
					out = _add_note(out, i * beat, beat * 0.9, int(tune[i]), "accordion", 0.3)
				if i % 3 == 0:
					out = _add_note(out, i * beat, beat * 0.8, 48 + (0 if (i / 6) % 2 == 0 else 7), "bass", 0.35)
				else:
					out = _add_note(out, i * beat, beat * 0.5, 64 + (0 if (i / 6) % 2 == 0 else 2), "accordion", 0.12)
		"bells":   # day 218: a church bell, three strokes, with a bell's out-of-tune partials
			out.resize(int(4.5 * RATE))
			var partials := [[0.5, 0.35], [1.0, 0.5], [1.19, 0.3], [1.5, 0.22], [2.0, 0.18], [2.51, 0.1], [3.0, 0.06]]
			for k in 3:
				var start := int(k * 1.3 * RATE)
				for i in range(start, out.size()):
					var t := float(i - start) / RATE
					var s := 0.0
					for p in partials:
						s += float(p[1]) * sin(TAU * 392.0 * float(p[0]) * t) * exp(-t * (1.2 + float(p[0]) * 0.6))
					out[i] += 0.28 * s
		"levelup":
			out.resize(int(0.6 * RATE))
			for k in 4:
				out = _add_note(out, k * 0.1, 0.3, 72 + [0, 4, 7, 12][k], "piano", 0.3)
	return out


static func _normalise(buf: PackedFloat32Array, peak: float) -> PackedFloat32Array:
	var m := 0.0001
	for v in buf:
		m = maxf(m, absf(v))
	var k := peak / m
	for i in buf.size():
		buf[i] *= k
	return buf


static func to_wav(buf: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = buf.size()
	return w
