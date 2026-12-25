extends RefCounted
## Day 240: a tune for the words. Each of the three lines becomes a phrase: a note to a word, longer
## words held longer, the pitch wandering through the era's own scale (Audio.THEMES). The first
## phrase comes back at the end. The same lines always give the same tune, so a song that lasts can
## be heard again in 1971.

const LOW := -1
const HIGH := 8


## [[start in beats, length in beats, scale degree], ...]
static func notes(lines: Array, form: String = "own") -> Array:
	var out: Array = []
	var at := 0.0
	var texts: Array = lines.map(func(l): return String(l[0]) if l is Array else String(l))
	if texts.is_empty():
		return out
	texts.append(texts[0])
	var degree := 4
	for p in texts.size():
		var words: PackedStringArray = String(texts[p]).to_lower().split(" ", false)
		var phrase := 0.0
		for i in mini(words.size(), 9):
			var h := absi(hash(words[i]))
			var span := 1.0 if words[i].length() > 4 else 0.5
			var leap := 4 if form == "all" else (1 if form == "safe" else 2)
			degree = clampi(degree + h % (leap * 2 + 1) - leap, LOW, HIGH)
			if form == "safe" and i == 0:
				degree = [0, 2, 4, 0][p % 4]   # a tune they know starts where they expect it
			if form == "all" and h % 7 == 0:
				phrase += 0.5   # and a brave one stops for breath in the wrong place
			out.append([at + phrase, span, degree])
			phrase += span
		var bar := 4.0 * ceilf(maxf(phrase, 1.0) / 4.0)
		if not out.is_empty():
			out[-1][1] = maxf(float(out[-1][1]), bar - phrase + float(out[-1][1]))
			if p == texts.size() - 1:
				out[-1][2] = 0   # home
		at += bar
	return out


static func length_beats(list: Array) -> float:
	return 0.0 if list.is_empty() else float(list[-1][0]) + float(list[-1][1])


## The tune as sound, in the manner of an era's music.
static func compose(lines: Array, form: String, era_id: String) -> PackedFloat32Array:
	var th: Dictionary = Audio.THEMES.get(era_id, Audio.THEMES["1887"])
	var beat := 60.0 / clampf(float(th["bpm"]), 96.0, 150.0)
	var list := notes(lines, form)
	var out := PackedFloat32Array()
	out.resize(int((length_beats(list) * beat + 0.8) * Audio.RATE))
	var scale: Array = th["scale"]
	var root := int(th["root"])
	var bar := 0.0
	while bar < length_beats(list):   # a bass note under each bar
		out = Audio._add_note(out, bar * beat, beat * 1.8, root - 12, "bass", 0.4)
		out = Audio._add_note(out, (bar + 2.0) * beat, beat * 1.8, root - 5, "bass", 0.32)
		bar += 4.0
	for n in list:
		out = Audio._add_note(out, float(n[0]) * beat, float(n[1]) * beat * 0.95, root + 12 + Audio._scale_note(scale, int(n[2])), String(th["instr"]), 0.34)
	return Audio._normalise(out, 0.75)
