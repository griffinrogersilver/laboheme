extends RefCounted
## Day 247: the rooms of the nine evenings (ui/evening_screen.gd), drawn with the canvas they're given.
## paint() draws what's behind the people and says where each of them is: {who: [x, foot, faces left,
## sits]}; front() draws what's in front of them. Everything is placed from the middle, so a wide
## phone screen only shows more wall.


static func paint(c: CanvasItem, set_id: String, s: Vector2, t: float) -> Dictionary:
	match set_id:
		"hotel": return _hotel(c, s, t)
		"gallery": return _gallery(c, s)
		"studio": return _studio(c, s, t)
		"tavern": return _tavern(c, s, t)
		"salon": return _salon(c, s)
		"cinema": return _cinema(c, s, t)
		"party": return _party(c, s, t)
		"cabaret": return _cabaret(c, s, t)
		"square": return _square(c, s, t)
	return {}


static func front(c: CanvasItem, set_id: String, s: Vector2, _t: float) -> void:
	var m := s.x / 2.0
	var f := s.y - 26.0
	match set_id:
		"studio":
			_box(c, m + 34, f - 24, 66, 5, Color(0.42, 0.28, 0.17))      # the bottles
			_box(c, m + 40, f - 19, 4, 22, Color(0.32, 0.21, 0.13))
			_box(c, m + 90, f - 19, 4, 22, Color(0.32, 0.21, 0.13))
			for i in 6:
				_box(c, m + 39 + i * 10, f - 40 + (i % 3) * 3, 5, 16 - (i % 3) * 3, [Color(0.2, 0.36, 0.22), Color(0.5, 0.12, 0.14), Color(0.72, 0.62, 0.3)][i % 3])
		"tavern":
			_table(c, m + 172, f, 74)
			_box(c, m + 160, f - 34, 5, 12, Color(0.7, 0.8, 0.5))
			_box(c, m + 184, f - 34, 5, 12, Color(0.6, 0.14, 0.16))
			c.draw_circle(Vector2(m + 173, f - 30), 3, Color(1.0, 0.85, 0.5))
		"cabaret":
			_table(c, m, f + 2, 150)
			for i in 3:
				c.draw_circle(Vector2(m - 48 + i * 48, f - 24), 7, Color(0.93, 0.91, 0.86))
				c.draw_circle(Vector2(m - 48 + i * 48, f - 24), 5, Color(0.62, 0.42, 0.2))
			_box(c, m - 22, f - 42, 5, 18, Color(0.16, 0.3, 0.2))
		"cinema":
			for i in 9:      # the row in front, from behind
				c.draw_circle(Vector2(m - 150 + i * 23, s.y - 8), 9, Color(0.05, 0.04, 0.07))
			_box(c, 0, s.y - 6, s.x, 6, Color(0.05, 0.04, 0.07))
			_box(c, m - 300, f - 24, 60, 6, Color(0.62, 0.46, 0.3))      # the table in Figueres, and the egg
			_box(c, m - 296, f - 18, 4, 20, Color(0.5, 0.36, 0.24))
			_box(c, m - 248, f - 18, 4, 20, Color(0.5, 0.36, 0.24))
			c.draw_circle(Vector2(m - 262, f - 28), 4, Color(0.97, 0.95, 0.9))
			_box(c, m - 266, f - 27, 8, 4, Color(0.4, 0.5, 0.7))
		"party":
			for i in 7:
				_box(c, m - 34 + i * 8, f - 26, 6, 3, [Color(0.9, 0.78, 0.5), Color(0.8, 0.45, 0.35), Color(0.6, 0.7, 0.4)][i % 3])
			_box(c, m - 40, f - 22, 66, 5, Color(0.5, 0.34, 0.2))
			_box(c, m - 35, f - 17, 4, 20, Color(0.4, 0.27, 0.16))
			_box(c, m + 18, f - 17, 4, 20, Color(0.4, 0.27, 0.16))


# --- pieces ---------------------------------------------------------------------------------------------------

## The same scattered number between 0 and 1 for the same thing every frame.
static func _at(i: int, salt: int) -> float:
	return fposmod(sin(i * 12.9898 + salt * 78.233) * 43758.5453, 1.0)


static func _box(c: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	c.draw_rect(Rect2(x, y, w, h), col)


static func _room(c: CanvasItem, s: Vector2, wall: Color, floor_c: Color, stripe: float = 0.0) -> float:
	var line := s.y - 58.0
	_box(c, 0, 0, s.x, line, wall)
	if stripe > 0.0:
		for x in range(0, int(s.x), 24):
			_box(c, x, 0, 12, line, wall.darkened(stripe))
	_box(c, 0, line - 5, s.x, 5, wall.darkened(0.35))
	_box(c, 0, line, s.x, s.y - line, floor_c)
	for i in 5:
		_box(c, 0, line + 6 + i * i * 3.0, s.x, 1, floor_c.darkened(0.18))
	return line


static func _picture(c: CanvasItem, x: float, y: float, w: float, h: float, seed_: int, dim: float = 0.0) -> void:
	var gold := Color(0.66, 0.5, 0.24).darkened(dim)
	_box(c, x - 3, y - 3, w + 6, h + 6, gold)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var a := Color.from_hsv(rng.randf(), 0.35, 0.72).darkened(dim)
	var b := Color.from_hsv(rng.randf(), 0.42, 0.5).darkened(dim)
	_box(c, x, y, w, h, a)
	_box(c, x, y + h * rng.randf_range(0.45, 0.7), w, h * 0.3, b)
	for i in 3:
		_box(c, x + rng.randf() * w * 0.75, y + h * rng.randf_range(0.2, 0.65), w * 0.2, h * 0.22, Color.from_hsv(rng.randf(), 0.4, 0.62).darkened(dim))


static func _lamp(c: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	for i in 5:
		var k := col
		k.a = 0.06
		c.draw_circle(at, r - i * r * 0.17, k)
	c.draw_circle(at, 4, Color(1.0, 0.93, 0.72))


static func _table(c: CanvasItem, x: float, foot: float, w: float) -> void:
	_box(c, x - w / 2, foot - 22, w, 6, Color(0.86, 0.83, 0.77))
	_box(c, x - w / 2, foot - 16, w, 2, Color(0.6, 0.55, 0.48))
	_box(c, x - 2, foot - 14, 4, 15, Color(0.16, 0.15, 0.17))
	_box(c, x - 12, foot, 24, 2, Color(0.16, 0.15, 0.17))


static func _crowd(c: CanvasItem, from: float, to: float, foot: float, n: int, col: Color, t: float) -> void:
	for i in n:
		var x := lerpf(from, to, (i + 0.5) / n) + sin(i * 7.3) * 9.0
		var y := foot + cos(i * 3.1) * 5.0 + sin(t * 1.3 + i) * 0.8
		c.draw_circle(Vector2(x, y - 44), 8, col)
		_box(c, x - 11, y - 36, 22, 36, col)


static func _window(c: CanvasItem, x: float, y: float, w: float, h: float, sky: Color, frame: Color) -> void:
	_box(c, x - 4, y - 4, w + 8, h + 8, frame)
	_box(c, x, y, w, h, sky)
	_box(c, x + w / 2 - 1, y, 2, h, frame)
	_box(c, x, y + h / 2 - 1, w, 2, frame)


# --- the nine rooms -----------------------------------------------------------------------------------------------------

static func _hotel(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.76, 0.62, 0.42), Color(0.5, 0.36, 0.24), 0.05)
	var f := s.y - 26.0
	# shutters, and the heat coming through them
	_box(c, m - 82, 24, 60, 82, Color(0.42, 0.5, 0.42))
	for i in 11:
		_box(c, m - 79, 28 + i * 7, 54, 3, Color(1.0, 0.95, 0.72))
	for i in 7:
		var y := line + 8 + i * 6
		_box(c, m - 110 - i * 5 + sin(t + i) * 1.5, y, 74, 2, Color(1.0, 0.92, 0.66, 0.3))
	# the bed
	_box(c, m + 4, line - 26, 92, 34, Color(0.42, 0.27, 0.17))
	_box(c, m + 4, line - 34, 92, 14, Color(0.93, 0.9, 0.83))
	_box(c, m + 4, line - 40, 26, 10, Color(0.97, 0.95, 0.9))
	# the door he's in front of
	_box(c, m - 214, line - 96, 58, 96, Color(0.38, 0.25, 0.16))
	_box(c, m - 208, line - 90, 46, 36, Color(0.44, 0.29, 0.19))
	_box(c, m - 208, line - 48, 46, 42, Color(0.44, 0.29, 0.19))
	c.draw_circle(Vector2(m - 164, line - 46), 3, Color(0.8, 0.65, 0.35))
	# the bag
	_box(c, m - 36, f - 16, 40, 18, Color(0.36, 0.22, 0.14))
	_box(c, m - 36, f - 11, 40, 3, Color(0.62, 0.45, 0.25))
	_box(c, m - 20, f - 20, 8, 4, Color(0.3, 0.18, 0.12))
	# a wall, and his mother on the other side of it
	_box(c, m + 122, 0, 9, s.y, Color(0.36, 0.26, 0.19))
	_box(c, m + 131, 0, s.x, line, Color(0.62, 0.54, 0.46))
	_box(c, m + 131, line - 5, s.x, 5, Color(0.42, 0.36, 0.3))
	_window(c, m + 226, 34, 34, 52, Color(0.97, 0.93, 0.76), Color(0.4, 0.3, 0.22))
	_box(c, m + 166, line - 30, 40, 38, Color(0.34, 0.22, 0.15))
	return {"verlaine": [m - 178.0, f, false, true], "rimbaud": [m - 56.0, f, true, false], "mother": [m + 190.0, f, true, true]}


static func _gallery(c: CanvasItem, s: Vector2) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.47, 0.17, 0.14), Color(0.42, 0.29, 0.19), 0.06)
	var f := s.y - 26.0
	var x := m - 300.0
	for i in 9:
		var w := 44.0 + (i * 17) % 28
		_picture(c, x, 22 + (i % 3) * 7, w, 40 + (i * 11) % 16, 40 + i, 0.12)
		x += w + 18
	for i in 4:
		_picture(c, m - 290 + i * 36 + (i / 2) * 330, line - 38, 30, 26, 80 + i, 0.25)
	for lx in [m - 180.0, m + 60.0, m + 250.0]:
		_lamp(c, Vector2(lx, 12), 88, Color(1.0, 0.8, 0.45))
	# the ladder, and one picture going up
	for k in [m - 22.0, m + 22.0]:
		c.draw_line(Vector2(k, f + 2), Vector2(lerpf(k, m, 0.55), 58), Color(0.66, 0.5, 0.3), 3.0)
	for i in 6:
		_box(c, m - 20 + i * 2, f - 14 - i * 16, 40 - i * 4, 2, Color(0.66, 0.5, 0.3))
	# three, with their faces to the wall
	for i in 3:
		_box(c, m + 196 + i * 14, f - 40 + i * 3, 44, 36, Color(0.72, 0.62, 0.46).darkened(i * 0.08))
		_box(c, m + 199 + i * 14, f - 37 + i * 3, 38, 30, Color(0.82, 0.74, 0.58).darkened(i * 0.08))
		_box(c, m + 217 + i * 14, f - 40 + i * 3, 3, 36, Color(0.6, 0.5, 0.36))
	return {"monet": [m - 168.0, f, false, false], "renoir": [m, f - 34.0, false, false], "cezanne": [m + 160.0, f, true, false]}


static func _studio(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.3, 0.27, 0.31), Color(0.33, 0.24, 0.18))
	var f := s.y - 26.0
	# the big window, with Montmartre's lights in it
	_window(c, m + 60, 10, 190, 78, Color(0.09, 0.11, 0.22), Color(0.2, 0.17, 0.18))
	for i in 16:
		_box(c, m + 64 + _at(i, 3) * 180.0, 50 + _at(i, 4) * 34.0, 2, 2, Color(1.0, 0.85, 0.5, 0.55 + 0.45 * sin(t * 1.5 + i)))
	for i in 5:
		_picture(c, m - 100 + i * 30, 18 + (i % 2) * 34, 22, 26, 130 + i, 0.3)
	_crowd(c, m - 70, m + 150, line + 6, 9, Color(0.15, 0.13, 0.18), t)
	# the corner, the lamp, the canvas
	_lamp(c, Vector2(m - 262, 34), 110, Color(1.0, 0.8, 0.42))
	_box(c, m - 296, f - 62, 62, 48, Color(0.86, 0.68, 0.2))
	_box(c, m - 296, f - 36, 62, 22, Color(0.3, 0.42, 0.62))
	for i in 9:
		_box(c, m - 292 + i * 6, f - 58 + (i * 7) % 20, 5, 2, Color(0.98, 0.86, 0.4))
	_box(c, m - 296, f - 14, 62, 2, Color(0.4, 0.3, 0.2))
	# the divan
	_box(c, m + 156, f - 26, 104, 20, Color(0.5, 0.2, 0.2))
	_box(c, m + 236, f - 44, 24, 24, Color(0.56, 0.24, 0.23))
	return {"van_gogh": [m - 176.0, f, true, true], "lautrec": [m - 8.0, f, false, false], "valadon": [m + 200.0, f - 6.0, true, true]}


static func _tavern(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.34, 0.22, 0.15), Color(0.27, 0.18, 0.12), 0.07)
	var f := s.y - 26.0
	_window(c, m - 60, 20, 92, 66, Color(0.13, 0.17, 0.3), Color(0.24, 0.15, 0.1))
	for i in 26:   # snow
		var y := fposmod(_at(i, 1) * 64.0 + t * (9.0 + i % 5), 64.0)
		_box(c, m - 58 + _at(i, 2) * 86.0 + sin(t + i) * 2.0, 21 + y, 2, 2, Color(1, 1, 1, 0.85))
	for i in 7:
		_box(c, m + 82 + i * 16, 44, 8, 20, [Color(0.2, 0.36, 0.22), Color(0.6, 0.45, 0.2), Color(0.45, 0.14, 0.14)][i % 3].darkened(0.15))
	_box(c, m + 74, 64, 122, 4, Color(0.5, 0.35, 0.2))
	_lamp(c, Vector2(m + 172, 18), 100, Color(1.0, 0.76, 0.4))
	_lamp(c, Vector2(m - 190, 26), 80, Color(1.0, 0.76, 0.4))
	_crowd(c, m - 40, m + 90, line + 4, 4, Color(0.17, 0.11, 0.09), t)
	# the piano
	_box(c, m - 262, f - 62, 72, 62, Color(0.14, 0.09, 0.08))
	_box(c, m - 196, f - 36, 22, 6, Color(0.93, 0.91, 0.86))
	_box(c, m - 262, f - 66, 76, 5, Color(0.2, 0.13, 0.11))
	_box(c, m - 246, f - 86, 24, 20, Color(0.93, 0.9, 0.82))
	return {"satie": [m - 148.0, f, true, true], "valadon": [m + 128.0, f, false, true], "banker": [m + 222.0, f, true, true]}


static func _salon(c: CanvasItem, s: Vector2) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.83, 0.79, 0.7), Color(0.45, 0.31, 0.2))
	var f := s.y - 26.0
	for i in 17:
		var row := i / 6
		_picture(c, m - 292 + (i % 6) * 100 + row * 26, 6 + row * 42, 46 + (i * 13) % 22, 30, 210 + i, 0.04)
	# the big one over her chair: a woman with a fan
	_box(c, m - 172, 8, 60, 76, Color(0.66, 0.5, 0.24))
	_box(c, m - 168, 12, 52, 68, Color(0.4, 0.48, 0.52))
	c.draw_circle(Vector2(m - 142, 34), 9, Color(0.86, 0.72, 0.6))
	_box(c, m - 156, 44, 28, 36, Color(0.3, 0.36, 0.44))
	_box(c, m - 138, 52, 14, 10, Color(0.75, 0.36, 0.28))
	# the stove
	_box(c, m + 262, line - 66, 36, 74, Color(0.16, 0.15, 0.17))
	_box(c, m + 270, line - 34, 20, 14, Color(0.95, 0.5, 0.2))
	_box(c, m + 276, 0, 8, line - 66, Color(0.16, 0.15, 0.17))
	# her chair
	_box(c, m - 178, f - 62, 72, 60, Color(0.42, 0.24, 0.16))
	_box(c, m - 172, f - 56, 60, 34, Color(0.56, 0.33, 0.22))
	# Alice, in the doorway, with the cakes
	_box(c, m - 296, line - 94, 50, 100, Color(0.24, 0.19, 0.17))
	c.draw_circle(Vector2(m - 270, line - 48), 8, Color(0.4, 0.33, 0.3))
	_box(c, m - 281, line - 40, 22, 46, Color(0.34, 0.28, 0.32))
	return {"stein": [m - 142.0, f - 4.0, false, true], "fitzgerald": [m + 20.0, f, true, false], "hemingway": [m + 142.0, f, true, false]}


static func _cinema(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var f := s.y - 26.0
	_box(c, 0, 0, s.x, s.y, Color(0.09, 0.07, 0.11))
	# the screen, seen from the side: light, a moon, a cloud going across it
	var flick := 0.9 + 0.1 * sin(t * 21.0) * sin(t * 13.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(m - 190, 30), Vector2(m + 128, 26), Vector2(m + 128, s.y - 46), Vector2(m - 190, 34)]), Color(0.8, 0.84, 0.92, 0.07 * flick))
	_box(c, m + 40, 18, 116, 92, Color(0.82, 0.84, 0.86) * Color(flick, flick, flick, 1))
	_box(c, m + 40, 18, 116, 92, Color(0.12, 0.13, 0.17, 0.55))
	c.draw_circle(Vector2(m + 98, 52), 17, Color(0.93, 0.94, 0.95))
	var k := fposmod(t * 9.0, 170.0)
	_box(c, clampf(m + 26 + k, m + 40, m + 156), 48, clampf(minf(k, 170.0 - k), 0.0, 50.0), 5, Color(0.28, 0.3, 0.36))
	for i in 3:
		_box(c, m + 44 + fposmod(i * 41.0 + t * 60.0, 108.0), 18, 1, 92, Color(1, 1, 1, 0.16))
	# rows of people
	_crowd(c, m - 170, m + 30, f - 6, 8, Color(0.14, 0.12, 0.17), 0.0)
	# two seats: his, and one with a card on it
	for x in [m - 104.0, m - 46.0]:
		_box(c, x - 22, f - 34, 44, 36, Color(0.42, 0.13, 0.15))
	_box(c, m - 56, f - 30, 20, 10, Color(0.94, 0.92, 0.86))
	# behind the screen
	_box(c, m + 170, 0, s.x, s.y, Color(0.14, 0.11, 0.1))
	_box(c, m + 164, 0, 6, s.y, Color(0.24, 0.18, 0.15))
	_lamp(c, Vector2(m + 262, 44), 70, Color(1.0, 0.7, 0.35))
	_box(c, m + 252, f - 24, 36, 26, Color(0.32, 0.21, 0.14))
	c.draw_colored_polygon(PackedVector2Array([Vector2(m + 268, f - 24), Vector2(m + 280, f - 58), Vector2(m + 300, f - 46)]), Color(0.72, 0.56, 0.28))
	# Figueres, a long way to the left
	_box(c, 0, 0, m - 212, s.y, Color(0.56, 0.42, 0.3))
	_box(c, 0, s.y - 58, m - 212, 58, Color(0.42, 0.28, 0.2))
	_box(c, m - 212, 0, 8, s.y, Color(0.05, 0.04, 0.06))
	_lamp(c, Vector2(m - 266, 30), 74, Color(1.0, 0.85, 0.5))
	c.draw_string(ThemeDB.fallback_font, Vector2(m - 306, 14), "FIGUERES", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(1, 1, 1, 0.6))
	c.draw_string(ThemeDB.fallback_font, Vector2(m - 196, 14), "PARIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(1, 1, 1, 0.4))
	return {"picasso": [m - 104.0, f, false, true], "dali": [m - 236.0, f, true, true], "bunuel": [m + 214.0, f, true, false]}


static func _party(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.44, 0.36, 0.32), Color(0.38, 0.26, 0.18), 0.05)
	var f := s.y - 26.0
	_window(c, m + 60, 18, 70, 74, Color(0.1, 0.12, 0.22), Color(0.72, 0.68, 0.6))
	_box(c, m + 90, 58, 3, 34, Color(0.05, 0.05, 0.08))
	c.draw_circle(Vector2(m + 91, 56), 5, Color(1.0, 0.86, 0.55))
	for i in 22:    # paper chains
		var x := m - 300 + i * 28.0
		c.draw_circle(Vector2(x, 10 + absf(sin(i * 0.52)) * 12.0), 4, [Color(0.8, 0.3, 0.28), Color(0.9, 0.75, 0.3), Color(0.35, 0.55, 0.5)][i % 3])
	_lamp(c, Vector2(m - 40, 22), 120, Color(1.0, 0.8, 0.5))
	_crowd(c, m - 130, m + 40, line + 5, 7, Color(0.24, 0.18, 0.18), t)
	# the door
	_box(c, m - 268, line - 96, 52, 98, Color(0.76, 0.72, 0.64))
	_box(c, m - 262, line - 90, 40, 86, Color(0.68, 0.64, 0.56))
	c.draw_circle(Vector2(m - 226, line - 44), 3, Color(0.72, 0.58, 0.3))
	# the piano with the glasses on it, and somebody with a trumpet
	_box(c, m + 168, f - 58, 96, 56, Color(0.13, 0.1, 0.1))
	_box(c, m + 162, f - 62, 108, 5, Color(0.2, 0.15, 0.14))
	for i in 5:
		_box(c, m + 176 + i * 16, f - 72, 4, 10, Color(0.8, 0.86, 0.88, 0.7))
	c.draw_circle(Vector2(m + 236, f - 98), 9, Color(0.2, 0.16, 0.18))
	_box(c, m + 224, f - 90, 24, 30, Color(0.2, 0.16, 0.18))
	_box(c, m + 206, f - 96, 22, 4, Color(0.85, 0.68, 0.3))
	return {"camus": [m - 176.0, f, false, false], "sartre": [m - 62.0, f, true, false], "beauvoir": [m + 120.0, f, true, false]}


static func _cabaret(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var line := _room(c, s, Color(0.23, 0.12, 0.27), Color(0.3, 0.19, 0.18))
	var f := s.y - 26.0
	for i in 12:     # the curtain
		_box(c, m - 132 + i * 22, 0, 22, line - 14, Color(0.55, 0.15, 0.2).darkened(0.18 if i % 2 == 0 else 0.0))
	_box(c, m - 148, line - 16, 296, 18, Color(0.46, 0.32, 0.18))
	c.draw_circle(Vector2(m + 86, line - 34), 17, Color(0.88, 0.85, 0.78))
	c.draw_circle(Vector2(m + 86, line - 34), 13, Color(0.72, 0.2, 0.22))
	c.draw_string(ThemeDB.fallback_font, Vector2(m - 60, 30), "Joséphine", HORIZONTAL_ALIGNMENT_CENTER, 120, 14, Color(1.0, 0.84, 0.42, 0.85 + 0.15 * sin(t * 3.0)))
	for i in 9:      # lanterns, half of them out by now
		var at := Vector2(m - 288 + i * 72, 30 + absf(sin(i * 1.1)) * 14.0)
		c.draw_circle(at, 9, Color(0.95, 0.62, 0.25) if i % 2 == 0 else Color(0.4, 0.26, 0.2))
		if i % 2 == 0:
			_lamp(c, at, 46, Color(1.0, 0.66, 0.3))
	for i in 4:      # chairs on tables
		var x: float = [m - 270, m - 206, m + 206, m + 270][i]
		_table(c, x, line + 14, 40)
		_box(c, x - 10, line - 22, 3, 14, Color(0.6, 0.44, 0.26))
		_box(c, x + 7, line - 22, 3, 14, Color(0.6, 0.44, 0.26))
	return {"colette": [m - 78.0, f - 4.0, false, true], "baker": [m, f - 10.0, false, true], "kiki": [m + 78.0, f - 4.0, true, true]}


static func _square(c: CanvasItem, s: Vector2, t: float) -> Dictionary:
	var m := s.x / 2.0
	var f := s.y - 26.0
	var line := s.y - 58.0
	for i in 8:
		_box(c, 0, i * line / 8.0, s.x, line / 8.0 + 1, Color(0.95, 0.72, 0.5).lerp(Color(0.42, 0.48, 0.66), 1.0 - i / 7.0))
	for i in int(s.x / 62.0) + 2:    # brick and stone, slate roofs, arcades
		var x := fposmod(m, 62.0) - 62.0 + i * 62.0
		_box(c, x, 30, 60, 18, Color(0.3, 0.32, 0.4))
		_box(c, x + 24, 34, 11, 12, Color(0.95, 0.85, 0.6))
		_box(c, x, 48, 60, line - 48, Color(0.68, 0.36, 0.28))
		for k in [2, 28, 54]:
			_box(c, x + k, 48, 4, line - 48, Color(0.86, 0.79, 0.66))
		for k in 2:
			_box(c, x + 11 + k * 25, 56, 11, 20, Color(0.98, 0.86, 0.6) if (i * 3 + k) % 4 != 0 else Color(0.28, 0.3, 0.38))
		c.draw_circle(Vector2(x + 30, line - 24), 19, Color(0.22, 0.18, 0.2))
		_box(c, x + 11, line - 24, 38, 24, Color(0.22, 0.18, 0.2))
	_box(c, 0, line, s.x, s.y - line, Color(0.74, 0.65, 0.5))
	_box(c, 0, line, s.x, 9, Color(0.36, 0.48, 0.28))
	for x in [m - 262.0, m - 150.0, m + 160.0, m + 270.0]:   # clipped limes
		_box(c, x - 4, line - 44, 8, 52, Color(0.36, 0.26, 0.18))
		_box(c, x - 34, line - 100, 68, 60, Color(0.3, 0.44, 0.24))
		_box(c, x - 28, line - 95, 56, 24, Color(0.38, 0.53, 0.29))
	# the fountain
	_box(c, m + 60, line - 12, 62, 14, Color(0.7, 0.67, 0.6))
	_box(c, m + 86, line - 36, 10, 24, Color(0.76, 0.73, 0.66))
	for i in 6:
		var a := fposmod(t * 1.6 + i / 6.0, 1.0)
		for d in [-1.0, 1.0]:
			c.draw_circle(Vector2(m + 91 + d * a * 22.0, line - 38 + a * a * 30.0 - sin(a * PI) * 8.0), 1.4, Color(0.88, 0.95, 1.0, 0.8))
	# the bench
	_box(c, m - 112, f - 26, 150, 6, Color(0.32, 0.42, 0.3))
	_box(c, m - 112, f - 48, 150, 5, Color(0.32, 0.42, 0.3))
	_box(c, m - 112, f - 39, 150, 5, Color(0.32, 0.42, 0.3))
	for x in [m - 104.0, m + 26.0]:
		_box(c, x, f - 50, 4, 52, Color(0.18, 0.2, 0.19))
	# a dog, asleep
	_box(c, m + 62, f - 7, 26, 8, Color(0.55, 0.4, 0.26))
	_box(c, m + 84, f - 9, 9, 7, Color(0.6, 0.44, 0.29))
	# a guitar case, open, with four hundred records in it
	_box(c, m + 22, f - 6, 30, 7, Color(0.22, 0.17, 0.16))
	return {"morrison": [m - 78.0, f - 4.0, false, true], "kerlan": [m + 4.0, f - 4.0, true, true]}
