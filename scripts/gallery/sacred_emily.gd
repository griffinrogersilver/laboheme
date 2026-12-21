extends "res://scripts/gallery/art_level.gd"
## Day 206: "Rose is a rose is a rose is a rose" (Gertrude Stein, from Sacred Emily, 1913;
## public domain). A word snake: the three words lie on the page; eat the one that comes next
## in the line and the sentence grows behind you. Eat the wrong one and it scatters elsewhere.
## The line twice over: Stein liked to say it was the first time in a hundred years a rose was red.

const GRID := Vector2i(30, 15)
const CELL := 20.0
const ORIGIN := Vector2(20, 44)
const STEP := 0.14          # seconds per move
const LINE := ["Rose", "is", "a", "rose", "is", "a", "rose", "is", "a", "rose"]

var body: Array = []        # Vector2i cells, head first
var heading := Vector2i(1, 0)
var words: Dictionary = {}  # "rose" / "is" / "a" -> Vector2i
var eaten := 0
var misses := 0
var _clock := 0.0


func needed() -> String:
	return String(LINE[eaten % LINE.size()]).to_lower()


func total() -> int:
	return LINE.size() * 2


func _setup() -> void:
	body = [Vector2i(6, 7), Vector2i(5, 7), Vector2i(4, 7)]
	heading = Vector2i(1, 0)
	words.clear()
	for w in ["rose", "is", "a"]:
		_place(w)


func _place(w: String) -> void:
	for tries in 200:
		var c := Vector2i(rng.randi() % GRID.x, rng.randi() % GRID.y)
		if body.has(c) or words.values().has(c):
			continue
		words[w] = c
		return


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	var want := heading
	if absf(dir.x) > 0.5:
		want = Vector2i(int(signf(dir.x)), 0)
	elif absf(dir.y) > 0.5:
		want = Vector2i(0, int(signf(dir.y)))
	if want != -heading:
		heading = want
	_clock += delta
	if _clock < STEP:
		return
	_clock -= STEP
	var head: Vector2i = body[0] + heading
	head = Vector2i(posmod(head.x, GRID.x), posmod(head.y, GRID.y))
	body.push_front(head)
	var grew := false
	for w in words.keys():
		if words[w] == head:
			if w == needed():
				eaten += 1
				grew = true
			else:
				misses += 1
			_place(String(w))
	if not grew:
		body.pop_back()


func autopilot() -> Array:
	var target: Vector2i = words[needed()]
	var head: Vector2i = body[0]
	var dx := posmod(target.x - head.x + GRID.x / 2, GRID.x) - GRID.x / 2
	var dy := posmod(target.y - head.y + GRID.y / 2, GRID.y) - GRID.y / 2
	var want := Vector2.ZERO
	if dx != 0 and Vector2i(int(signf(dx)), 0) != -heading:
		want = Vector2(signf(dx), 0)
	elif dy != 0 and Vector2i(0, int(signf(dy))) != -heading:
		want = Vector2(0, signf(dy))
	elif dx != 0:
		want = Vector2(0, 1)   # turn aside first, then come round
	elif dy != 0:
		want = Vector2(1, 0)
	# Don't steer into the words that aren't wanted.
	var nxt: Vector2i = head + (Vector2i(int(want.x), int(want.y)) if want != Vector2.ZERO else heading)
	nxt = Vector2i(posmod(nxt.x, GRID.x), posmod(nxt.y, GRID.y))
	for w in words.keys():
		if w != needed() and words[w] == nxt:
			want = Vector2(-want.y, want.x) if want != Vector2.ZERO else Vector2(-heading.y, heading.x)
	return [want, false]


func _progress() -> float:
	return clampf((float(eaten) - 0.5 * misses) / float(total()), 0.0, 1.0)


func _done() -> bool:
	return eaten >= total()


func _draw_level() -> void:
	draw_rect(Rect2(0, 16, W, H - 16), Color("#efe6d2"))
	draw_rect(Rect2(ORIGIN, Vector2(GRID) * CELL), Color("#f7f1e3"))
	var font := get_theme_default_font()
	for w in words.keys():
		var c: Vector2i = words[w]
		var p := ORIGIN + Vector2(c) * CELL
		var need: bool = w == needed()
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(CELL - 2, CELL - 2)), Color("#c43a4a") if w == "rose" else Color("#3a4a6a"))
		if need:
			draw_rect(Rect2(p, Vector2(CELL, CELL)), Color("#e9b234"), false, 2.0)
		draw_string(font, p + Vector2(0, 14), String(w), HORIZONTAL_ALIGNMENT_CENTER, CELL, 7, Color("#fff8ea"))
	for i in body.size():
		var c: Vector2i = body[i]
		var p := ORIGIN + Vector2(c) * CELL
		draw_rect(Rect2(p + Vector2(2, 2), Vector2(CELL - 4, CELL - 4)), Color("#2a2420") if i == 0 else Color("#6a5a4a"))
	var said := PackedStringArray()
	for i in eaten:
		said.append(String(LINE[i % LINE.size()]))
	draw_string(font, Vector2(6, 30), " ".join(said) + ("…" if eaten < total() else "."), HORIZONTAL_ALIGNMENT_LEFT, W - 12, 8, Color("#2a2420"))
