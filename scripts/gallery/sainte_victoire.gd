extends "res://scripts/gallery/art_level.gd"
## Day 206: Mont Sainte-Victoire (Cézanne, painted again and again, 1880s–1906; public domain).
## Build the mountain from patches of colour, as Cézanne did. Each cell of the canvas wants one
## colour (sky, mountain, ochre field or pine); the brush carries one colour at a time. Put it
## down (E or click) on a cell that wants it. A wrong patch costs a little. Score: the canvas
## filled, less the mistakes.

const COLS := 12
const ROWS := 6
const CELL := Vector2(44, 40)
const ORIGIN := Vector2(56, 70)
const SPEED := 180.0

var COLOURS: Array = [Color("#9cc3d8"), Color("#8a8fc0"), Color("#d9a05b"), Color("#4f7d55")]
var want: Array = []        # [row][col] -> colour index
var filled: Array = []      # [row][col] -> bool
var brush := Vector2(320, 200)
var carrying := 0
var placed := 0
var wrong := 0
var _was_down := false
var _shake := 0.0


func _setup() -> void:
	want.clear()
	filled.clear()
	for r in ROWS:
		var row_w: Array = []
		var row_f: Array = []
		for c in COLS:
			var x := (c + 0.5) / float(COLS)
			var ridge := 1.2 + 2.3 * exp(-pow((x - 0.62) / 0.18, 2.0)) + 0.8 * exp(-pow((x - 0.3) / 0.2, 2.0))
			var k := 0
			if r >= 4.0 - ridge and r < 4:
				k = 1
			elif r >= 4:
				k = 3 if (c + r) % 3 == 0 else 2
			row_w.append(k)
			row_f.append(false)
		want.append(row_w)
		filled.append(row_f)
	carrying = _next_colour()


func _next_colour() -> int:
	var left := [0, 0, 0, 0]
	for r in ROWS:
		for c in COLS:
			if not filled[r][c]:
				left[int(want[r][c])] += 1
	var options: Array = []
	for k in 4:
		if left[k] > 0:
			options.append(k)
	return int(options[rng.randi() % options.size()]) if not options.is_empty() else 0


func cell_at(p: Vector2) -> Vector2i:
	var q := (p - ORIGIN) / CELL
	if q.x < 0 or q.y < 0 or q.x >= COLS or q.y >= ROWS:
		return Vector2i(-1, -1)
	return Vector2i(int(q.x), int(q.y))


func _step(delta: float, dir: Vector2, act: bool) -> void:
	_shake = maxf(0.0, _shake - delta)
	brush = (brush + dir * SPEED * delta).clamp(Vector2(10, 20), Vector2(W - 10, H - 10))
	if act and not _was_down:
		_place()
	_was_down = act


func _on_pointer(pos: Vector2, _down: bool) -> void:
	if state == "play":
		brush = pos


func _place() -> void:
	var cell := cell_at(brush)
	if cell.x < 0 or filled[cell.y][cell.x]:
		return
	if int(want[cell.y][cell.x]) == carrying:
		filled[cell.y][cell.x] = true
		placed += 1
		carrying = _next_colour()
	else:
		wrong += 1
		_shake = 0.3


func autopilot() -> Array:
	var best := Vector2(-1, -1)
	var d := INF
	for r in ROWS:
		for c in COLS:
			if not filled[r][c] and int(want[r][c]) == carrying:
				var centre := ORIGIN + CELL * Vector2(c + 0.5, r + 0.5)
				if centre.distance_squared_to(brush) < d:
					d = centre.distance_squared_to(brush)
					best = centre
	if best.x < 0.0:
		return [Vector2.ZERO, false]
	if best.distance_to(brush) < 8.0:
		return [Vector2.ZERO, not _was_down]
	return [(best - brush).normalized(), false]


func _progress() -> float:
	return clampf((float(placed) - 0.5 * wrong) / float(COLS * ROWS), 0.0, 1.0)


func _done() -> bool:
	return placed >= COLS * ROWS


func _draw_level() -> void:
	draw_rect(Rect2(0, 16, W, H - 16), Color("#e9e2cf"))
	for r in ROWS:
		for c in COLS:
			var rect := Rect2(ORIGIN + CELL * Vector2(c, r), CELL)
			var col: Color = COLOURS[int(want[r][c])]
			if filled[r][c]:
				# A patch: a few slanted strokes, as in his late canvases.
				draw_rect(rect, col.darkened(0.08))
				for k in 4:
					var o := rect.position + Vector2(6 + k * 9, 6)
					draw_line(o + Vector2(0, 26), o + Vector2(8, 0), col.lightened(0.15), 4.0)
			else:
				draw_rect(rect, Color(col, 0.18))
				draw_rect(rect, Color(0.5, 0.45, 0.38, 0.35), false, 1.0)
	var off := Vector2(sin(_shake * 60.0) * 3.0, 0) if _shake > 0.0 else Vector2.ZERO
	draw_circle(brush + off, 9, COLOURS[carrying])
	draw_arc(brush + off, 10, 0, TAU, 20, Color("#3a3028"), 1.5)
	draw_string(get_theme_default_font(), Vector2(6, 30), "%d / %d patches   · %d wrong" % [placed, COLS * ROWS, wrong], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#3a3028"))
