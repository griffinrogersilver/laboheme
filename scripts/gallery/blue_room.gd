extends "res://scripts/gallery/art_level.gd"
## Day 206: The Blue Room (Suzanne Valadon, 1923; public domain). Finish the patterns of the
## room: the blue bedspread's leaves, the striped trousers, the wallpaper. Each gap in a pattern
## shows three motifs, left, up and right; press the direction of the one that continues the
## repeat. Wrong answers fill the gap anyway, badly. Score: gaps filled right.

const GAPS := 24
const MOTIFS := 5           # leaf, dot, stripe, lozenge, flower
const TIME_PER := 4.0

var rows: Array = []        # each: {cycle: Array[int], y: float, gap_at: int}
var gap := 0                # which gap is open
var right := 0
var choices: Array = []     # three motif ids: left, up, right
var answer := 0             # index into choices
var _last := ""
var _gap_clock := 0.0
var _history: Array = []    # [gap, was_right]


func _setup() -> void:
	rows.clear()
	for r in 3:
		var n := 2 + r          # repeats of length 2, 3, 4
		var cycle: Array = []
		for i in n:
			cycle.append((r * 2 + i) % MOTIFS)
		rows.append({"cycle": cycle, "y": 120.0 + r * 70.0})
	_open_gap()


func _expected() -> int:
	var row: Dictionary = rows[gap % rows.size()]
	var cycle: Array = row["cycle"]
	return int(cycle[(gap / rows.size() + 5) % cycle.size()])


func _open_gap() -> void:
	_gap_clock = TIME_PER
	var good := _expected()
	var pool: Array = []
	for m in MOTIFS:
		if m != good:
			pool.append(m)
	pool.shuffle()
	answer = rng.randi() % 3
	choices = []
	var k := 0
	for i in 3:
		if i == answer:
			choices.append(good)
		else:
			choices.append(pool[k])
			k += 1


func _answer(i: int) -> void:
	var ok := i == answer
	if ok:
		right += 1
	_history.append([gap, ok])
	gap += 1
	if gap < GAPS:
		_open_gap()


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	var lane := ""
	if dir.length() > 0.5:
		lane = ("right" if dir.x > 0.0 else "left") if absf(dir.x) > absf(dir.y) else ("up" if dir.y < 0.0 else "")
	var pressed := lane != "" and lane != _last
	_last = lane
	if gap >= GAPS:
		return
	if pressed:
		_answer({"left": 0, "up": 1, "right": 2}[lane])
		return
	_gap_clock -= delta
	if _gap_clock <= 0.0:
		_answer(-1)


func autopilot() -> Array:
	if _last != "" or gap >= GAPS:
		return [Vector2.ZERO, false]
	return [[Vector2.LEFT, Vector2.UP, Vector2.RIGHT][answer], false]


func _progress() -> float:
	return float(right) / float(GAPS)


func _done() -> bool:
	return gap >= GAPS


func _motif(m: int, p: Vector2, col: Color) -> void:
	match m:
		0:
			draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 0), p + Vector2(0, -6), p + Vector2(8, 0), p + Vector2(0, 6)]), col)
			draw_line(p + Vector2(-8, 0), p + Vector2(8, 0), col.darkened(0.4), 1.0)
		1:
			draw_circle(p, 5, col)
		2:
			for k in 3:
				draw_line(p + Vector2(-8, -6 + k * 6), p + Vector2(8, -6 + k * 6), col, 2.0)
		3:
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9), p + Vector2(6, 0), p + Vector2(0, 9), p + Vector2(-6, 0)]), col)
		_:
			for a in 5:
				draw_circle(p + Vector2.RIGHT.rotated(TAU * a / 5.0) * 5.0, 3, col)
			draw_circle(p, 2, Color("#e9b234"))


func _draw_level() -> void:
	# The room: a deep blue spread, a green-striped figure resting on it, books at her feet.
	draw_rect(Rect2(0, 16, W, H - 16), Color("#d9c7a0"))
	draw_rect(Rect2(0, 90, W, 230), Color("#2f5aa0"))
	draw_colored_polygon(PackedVector2Array([Vector2(380, 108), Vector2(600, 100), Vector2(610, 132), Vector2(370, 140)]), Color("#e8d6c0"))
	for k in 6:
		draw_line(Vector2(380 + k * 36, 110), Vector2(372 + k * 36, 138), Color("#5f8a4a"), 3.0)
	draw_circle(Vector2(360, 118), 12, Color("#e4c2a2"))
	draw_rect(Rect2(40, 300, 30, 10), Color("#a83a2a"))
	draw_rect(Rect2(44, 290, 26, 10), Color("#e2c35a"))
	var font := get_theme_default_font()
	var cols := [Color("#b9d0ff"), Color("#8fc27a"), Color("#f2e2b8")]
	for r in rows.size():
		var row: Dictionary = rows[r]
		var cycle: Array = row["cycle"]
		var y := float(row["y"]) + 60.0
		for i in 14:
			var x := 40.0 + i * 40.0
			var idx := i - 5
			var p := Vector2(x, y)
			if idx < 0:
				_motif(int(cycle[(i) % cycle.size()]), p, cols[r])   # the pattern as given
			else:
				var g := idx * rows.size() + r
				if g < gap:
					var ok := false
					for h in _history:
						if int(h[0]) == g:
							ok = bool(h[1])
					_motif(int(cycle[(i) % cycle.size()]) if ok else (int(cycle[(i) % cycle.size()]) + 2) % MOTIFS, p, cols[r] if ok else Color("#7a6a5a"))
				elif g == gap:
					draw_rect(Rect2(p - Vector2(12, 12), Vector2(24, 24)), Color("#e9b234"), false, 2.0)
	if gap < GAPS:
		var dirs := ["left", "up", "right"]
		for i in 3:
			var c := Vector2(240 + i * 80, 336)
			draw_rect(Rect2(c - Vector2(24, 14), Vector2(48, 28)), Color("#1f2f55"))
			_motif(int(choices[i]), c + Vector2(-8, 0), cols[gap % rows.size()])
			draw_string(font, c + Vector2(4, 4), dirs[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 6, PAPER)
	draw_string(font, Vector2(6, 30), "%d / %d right" % [right, GAPS], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#2a2028"))
