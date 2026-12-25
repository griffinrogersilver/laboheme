extends RefCounted
## Day 248: the pictures of the beginning (ui/prologue.gd): the stall in the rain, the thing in the frame
## before and after a sleeve, Ondine's counter, three things out of the back of a frame, and the clock.

const Evenings = preload("res://scripts/art/evening_sets.gd")
const ME := {"skin": "#e8c0a0", "hair": "#4a3420", "coat": "#c8a848", "shirt": "#e8e0d0", "hat": "#c8a848"}
const DEALER := {"skin": "#d8a080", "hair": "#8a8078", "coat": "#4a4a40", "shirt": "#a8a090", "hat": "#3a3a36", "beard": true}
const ONDINE := {"skin": "#e8b896", "hair": "#c8c4bc", "coat": "#3a4a5a", "shirt": "#e8e0d0", "dress": true}

static var _old: ImageTexture = null


static func _box(c: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	c.draw_rect(Rect2(x, y, w, h), col)


static func _person(c: CanvasItem, look: Dictionary, x: float, foot: float, left: bool, tint: Color = Color(1, 1, 1), big: float = 64.0) -> void:
	c.draw_circle(Vector2(x, foot), big * 0.2, Color(0, 0, 0, 0.2))
	c.draw_set_transform(Vector2(x, foot), 0.0, Vector2(-1.0 if left else 1.0, 1.0))
	c.draw_texture_rect(Pixel.character_frames(look)[0], Rect2(-big / 2, -big * 0.97, big, big), false, tint)
	c.draw_set_transform(Vector2.ZERO)


static func market(c: CanvasItem, s: Vector2, t: float, taken: bool) -> void:
	var m := s.x / 2.0
	var f := s.y - 24.0
	var wet := Color(0.62, 0.66, 0.72)
	_box(c, 0, 0, s.x, s.y, Color(0.55, 0.6, 0.66))
	for i in int(s.x / 54.0) + 2:      # the backs of houses
		var h := 74.0 + (i * 37) % 48
		_box(c, i * 54.0 - 12, f - 60 - h, 52, h + 20, Color(0.46, 0.49, 0.55).lightened((i % 3) * 0.04))
		for k in 6:
			_box(c, i * 54.0 - 5 + (k % 3) * 15, f - 50 - h + (k / 3) * 26, 7, 11, Color(0.38, 0.41, 0.47))
	_box(c, 0, f - 44, s.x, s.y, Color(0.4, 0.41, 0.43))
	for i in 9:
		_box(c, (i * 97.0) - 20, f - 30 + (i * 13) % 34, 54, 3, Color(0.55, 0.6, 0.66, 0.5))
	# other stalls
	for x in [m - 262.0, m + 236.0]:
		_stall(c, x, f - 40, 110, [Color(0.5, 0.42, 0.36), Color(0.72, 0.68, 0.6)], 0.72)
	# ours
	_stall(c, m + 6, f - 14, 250, [Color(0.72, 0.32, 0.18), Color(0.88, 0.76, 0.55)], 1.0)
	var y := f - 54.0
	# junk: a lamp, a clock that has stopped, plates, a doll's arm, books, a birdcage, an iron
	_box(c, m - 96, y - 32, 4, 32, Color(0.62, 0.5, 0.28))
	c.draw_colored_polygon(PackedVector2Array([Vector2(m - 106, y - 28), Vector2(m - 82, y - 28), Vector2(m - 88, y - 46), Vector2(m - 100, y - 46)]), Color(0.86, 0.56, 0.3))
	c.draw_circle(Vector2(m - 62, y - 12), 11, Color(0.5, 0.38, 0.24))
	c.draw_circle(Vector2(m - 62, y - 12), 8, Color(0.9, 0.87, 0.78))
	c.draw_line(Vector2(m - 62, y - 12), Vector2(m - 62, y - 18), Color(0.15, 0.12, 0.12), 1.0)
	for i in 5:
		_box(c, m - 42, y - 4 - i * 4, 24, 3, [Color(0.5, 0.2, 0.2), Color(0.24, 0.34, 0.44), Color(0.6, 0.52, 0.32)][i % 3])
	c.draw_circle(Vector2(m + 4, y - 14), 13, Color(0.7, 0.66, 0.56), false, 1.0)
	for i in 5:
		c.draw_line(Vector2(m - 6 + i * 5, y), Vector2(m - 6 + i * 5, y - 24), Color(0.7, 0.66, 0.56), 1.0)
	_box(c, m + 26, y - 8, 20, 8, Color(0.3, 0.3, 0.33))
	c.draw_arc(Vector2(m + 36, y - 8), 7, PI, TAU, 8, Color(0.3, 0.3, 0.33), 2.0)
	# the tray of radishes, and what's under it
	var tilt := 0.0 if taken else -0.12
	if not taken:
		c.draw_set_transform(Vector2(m + 92, y - 6), 0.05)
		_box(c, -32, -5, 64, 9, Color(0.42, 0.3, 0.16))
		_box(c, -28, -4, 56, 6, Color(0.3, 0.27, 0.24))
		c.draw_set_transform(Vector2.ZERO)
		var glow := 0.35 + 0.35 * sin(t * 3.4)
		c.draw_rect(Rect2(m + 56, y - 17, 72, 18), Color(1.0, 0.84, 0.4, glow), false, 1.0)
	c.draw_set_transform(Vector2(m + 90, y - (4.0 if taken else 13.0)), tilt)
	_box(c, -26, -3, 52, 5, Color(0.6, 0.46, 0.28))
	for i in 11:
		c.draw_circle(Vector2(-22 + i * 4.4, -6 - (i * 5) % 4), 3, Color(0.84, 0.18, 0.32))
		_box(c, -23 + i * 4.4, -13 - (i * 7) % 5, 2, 6, Color(0.3, 0.55, 0.24))
	c.draw_set_transform(Vector2.ZERO)
	_person(c, DEALER, m - 20, f - 44, false, wet.lightened(0.25), 58.0)
	_box(c, m - 122, y, 250, 5, Color(0.42, 0.3, 0.2))
	_box(c, m - 122, y + 5, 250, 30, Color(0.34, 0.24, 0.17))
	_person(c, ME, m + 158, f + 8, true, Color(0.95, 0.95, 1.0))
	if taken:
		c.draw_set_transform(Vector2(m + 132, f - 24), -0.1)
		_box(c, -22, -17, 44, 34, Color(0.42, 0.3, 0.16))
		_box(c, -18, -13, 36, 26, Color(0.3, 0.27, 0.24))
		c.draw_set_transform(Vector2.ZERO)
	# an umbrella
	var u := Vector2(m + 162, f - 62)
	c.draw_colored_polygon(PackedVector2Array([u + Vector2(-30, 6), u + Vector2(-20, -8), u + Vector2(0, -14), u + Vector2(20, -8), u + Vector2(30, 6), u + Vector2(15, 2), u + Vector2(0, 6), u + Vector2(-15, 2)]), Color(0.16, 0.17, 0.2))
	c.draw_line(u, u + Vector2(0, 40), Color(0.3, 0.25, 0.2), 1.5)
	for i in 90:     # rain, on everything equally
		var x := Evenings._at(i, 7) * (s.x + 60.0)
		var fall := fposmod(Evenings._at(i, 8) * s.y + t * (230.0 + i % 40), s.y)
		c.draw_line(Vector2(x - fall * 0.12, fall), Vector2(x - fall * 0.12 - 1.2, fall + 9.0), Color(0.85, 0.9, 1.0, 0.32), 1.0)


static func _stall(c: CanvasItem, x: float, foot: float, w: float, cols: Array, k: float) -> void:
	for px in [x - w / 2, x + w / 2 - 4]:
		_box(c, px, foot - 104 * k, 4, 104 * k, Color(0.34, 0.27, 0.2))
	var n := int(w / 18.0)
	for i in n:
		_box(c, x - w / 2 - 6 + i * (w + 12) / n, foot - 118 * k, (w + 12) / n + 1, 20 * k, cols[i % 2])
		c.draw_circle(Vector2(x - w / 2 - 6 + (i + 0.5) * (w + 12) / n, foot - 98 * k), (w + 12) / n / 2.0, cols[i % 2])
	if k < 0.9:
		_box(c, x - w / 2, foot - 32, w, 30, Color(0.36, 0.32, 0.3))
		for i in 6:
			_box(c, x - w / 2 + 6 + i * 16, foot - 40 - (i * 5) % 9, 10, 10 + (i * 5) % 9, Color(0.5, 0.47, 0.44).darkened((i % 3) * 0.1))


# --- the thing in the frame -------------------------------------------------------------------------------------------

static func frame_rect(s: Vector2) -> Rect2:
	var h := s.y - 46.0
	var w := h * 1.4
	return Rect2((s.x - w) / 2.0, 22.0, w, h)


static func table(c: CanvasItem, s: Vector2) -> void:
	_box(c, 0, 0, s.x, s.y, Color(0.34, 0.25, 0.19))
	for i in int(s.y / 26.0) + 1:
		_box(c, 0, i * 26.0, s.x, 1, Color(0.26, 0.19, 0.14))


## What's left of it: brown, and a corner of blue with three strokes in it. Painted once.
static func remains() -> ImageTexture:
	if _old != null:
		return _old
	var img := Image.create(168, 120, false, Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.seed = 1971
	noise.frequency = 0.035
	var fine := FastNoiseLite.new()
	fine.seed = 71
	fine.frequency = 0.21
	for y in 120:
		for x in 168:
			var n := noise.get_noise_2d(x, y)
			var g := fine.get_noise_2d(x, y)
			var col := Color(0.47, 0.38, 0.27).lerp(Color(0.24, 0.18, 0.14), clampf(0.5 + n * 1.3, 0.0, 1.0)).lightened(g * 0.09 + 0.02)
			var corner := Vector2(x - 128, y - 30).length() + n * 34.0
			if corner < 34.0:
				var stroke := sin((y + x * 0.35) * 0.55 + g * 3.0)
				col = Color(0.24, 0.4, 0.66).lerp(Color(0.55, 0.7, 0.82), clampf(stroke, 0.0, 1.0)).lerp(col, clampf((corner - 20.0) / 14.0, 0.0, 1.0))
			if n > 0.36:
				col = Color(0.62, 0.55, 0.43)     # bare ground
			img.set_pixel(x, y, col)
	for k in 3:   # three strokes nobody puts there by accident
		for i in 16:
			for d in 3:
				img.set_pixel(118 + i, 22 + k * 7 + int(sin(i * 0.4) * 2.0) + d, Color(0.95, 0.83, 0.42).darkened(d * 0.12))
	_old = ImageTexture.create_from_image(img)
	return _old


static func _moulding(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(Rect2(r.position + Vector2(4, 6), r.size).grow(12), Color(0, 0, 0, 0.3))
	c.draw_rect(r.grow(12), Color(0.36, 0.26, 0.13))
	c.draw_rect(r.grow(9), Color(0.58, 0.44, 0.22))
	c.draw_rect(r.grow(4), Color(0.4, 0.3, 0.15))


## The frame close to, with `wiped` bands of dirt gone: [[band, how far], …].
static func frame(c: CanvasItem, r: Rect2, wiped: Array, _t: float) -> void:
	_moulding(c, r)
	c.draw_texture_rect(remains(), r, false)
	var bands := 4
	var h := r.size.y / bands
	var sleeve := Vector2(-1, -1)
	for b in bands:
		var gone := 0.0
		for w in wiped:
			if int(w[0]) == b:
				gone = float(w[1])
				if gone < 1.0:
					sleeve = Vector2(r.position.x + r.size.x * gone, r.position.y + (b + 0.5) * h)
		var x := r.position.x + r.size.x * gone
		var y := r.position.y + b * h
		if gone < 1.0:
			c.draw_rect(Rect2(x, y, r.end.x - x, h + 0.5), Color(0.17, 0.14, 0.12))
			for i in 26:
				var px := r.position.x + Evenings._at(i, 20 + b) * r.size.x
				if px > x + 8.0:
					c.draw_circle(Vector2(px, y + Evenings._at(i, 30 + b) * h), 3.0 + 5.0 * Evenings._at(i, 40 + b), Color(0.24, 0.2, 0.17, 0.55))
	if sleeve.x >= 0.0:
		var cuff := sleeve + Vector2(16, 10)
		for k in [[42.0, Color(0.5, 0.41, 0.16)], [36.0, Color(0.78, 0.66, 0.28)]]:
			c.draw_line(cuff, cuff + Vector2(150, 240), k[1], k[0])
			c.draw_circle(cuff, k[0] / 2.0, k[1])
		c.draw_line(cuff + Vector2(-9, 15), cuff + Vector2(17, -2), Color(0.62, 0.51, 0.2), 3.0)
		for k in 4:     # fingers, holding the sleeve down over the heel of the hand
			c.draw_circle(sleeve + Vector2(-7.0 + k * 7.0, -9.0 - (k % 3) * 2.0), 5.0, Color(0.91, 0.75, 0.63))
	for k in 3:     # what used to be glass
		c.draw_line(r.position + Vector2(r.size.x * (0.2 + k * 0.03), 0), r.position + Vector2(r.size.x * (0.05 + k * 0.06), r.size.y * 0.5), Color(1, 1, 1, 0.06), 6.0)
	c.draw_line(r.position + Vector2(r.size.x * 0.7, r.size.y), r.position + Vector2(r.size.x * 0.55, r.size.y * 0.6), Color(1, 1, 1, 0.22), 1.0)
	c.draw_line(r.position + Vector2(r.size.x * 0.55, r.size.y * 0.6), r.position + Vector2(r.size.x * 0.62, r.size.y * 0.42), Color(1, 1, 1, 0.22), 1.0)


## The same frame with the glass clean: a picture, or a page with its lines legible again.
static func revealed(c: CanvasItem, r: Rect2, picture: Texture2D, title: String, lines: Array, notes: Array, k: float, t: float) -> void:
	for i in 6:
		c.draw_circle(r.get_center(), r.size.x * (0.5 + i * 0.09), Color(1.0, 0.84, 0.5, 0.05 * k))
	_moulding(c, r)
	if picture != null:
		var s := Vector2(picture.get_size())
		var z := maxf(r.size.x / s.x, r.size.y / s.y)
		var part := r.size / z
		c.draw_texture_rect_region(picture, r, Rect2((s - part) / 2.0, part))
	else:
		c.draw_rect(r, Color(0.92, 0.88, 0.77))
		var font := ThemeDB.fallback_font
		c.draw_string(font, r.position + Vector2(20, 30), title, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 34, 14, Color(0.2, 0.15, 0.14))
		var y := 52.0
		for l in lines:
			if y < r.size.y - 10:
				c.draw_string(font, r.position + Vector2(20, y), String(l), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 34, 10, Color(0.28, 0.22, 0.2))
			y += 18.0
		_the_rest(c, r, y, notes)
	if k < 1.0:      # the dirt goes in blotches, not all at once
		c.draw_texture_rect(remains(), r, false, Color(1, 1, 1, clampf(1.25 - k * 1.5, 0.0, 1.0)))
		for i in 60:
			var gone := Evenings._at(i, 50)
			if gone > k:
				c.draw_circle(r.position + Vector2(Evenings._at(i, 51), Evenings._at(i, 52)) * r.size, 16.0 * (1.0 - k * 0.5), Color(0.2, 0.16, 0.13, 0.5 * (1.0 - k)))
	elif sin(t * 0.9) > 0.92:
		c.draw_line(r.position + Vector2(r.size.x * 0.15, 2), r.position + Vector2(r.size.x * 0.02, r.size.y * 0.4), Color(1, 1, 1, 0.25), 3.0)


## Under the words: a stave with the tune on it, or line after line in a hand nobody can read.
static func _the_rest(c: CanvasItem, r: Rect2, y: float, notes: Array) -> void:
	var ink := Color(0.28, 0.22, 0.2)
	if not notes.is_empty():
		for row in 2:
			var top := y + 6.0 + row * 38.0
			if top + 26.0 > r.size.y:
				return
			for i in 5:
				c.draw_line(r.position + Vector2(20, top + i * 5.0), r.position + Vector2(r.size.x - 18, top + i * 5.0), Color(ink, 0.45), 1.0)
			var some: Array = notes.slice(row * 14, row * 14 + 14)
			for i in some.size():
				var p := r.position + Vector2(30.0 + i * (r.size.x - 62.0) / 14.0, top + 17.0 - int(some[i][2]) * 1.6)
				c.draw_circle(p, 2.6, ink)
				c.draw_line(p + Vector2(2.2, 0), p + Vector2(2.2, -13), ink, 1.0)
		return
	var n := 0
	while y < r.size.y - 14.0:
		var at := r.position + Vector2(20, y - 3.0)
		var long := (r.size.x - 44.0) * (0.96 if n % 4 != 3 else 0.55)
		var x := 0.0
		while x < long:
			var word := 9.0 + float((n * 31 + int(x) * 7) % 22)
			for i in int(word / 3.0):
				var up := float((n * 13 + int(x) + i * 5) % 5) - 2.0
				c.draw_line(at + Vector2(x + i * 3.0, up * 0.7), at + Vector2(x + i * 3.0 + 2.6, -up * 0.8 - 1.0), Color(ink, 0.62), 1.0)
			x += word + 5.0
		y += 15.0
		n += 1


# --- the café -----------------------------------------------------------------------------------------------------------------

static func cafe(c: CanvasItem, s: Vector2, t: float, me: bool, shaken: bool) -> void:
	var m := s.x / 2.0
	var f := s.y - 20.0
	_box(c, 0, 0, s.x, s.y, Color(0.42, 0.29, 0.22))
	for x in range(0, int(s.x), 26):
		_box(c, x, 0, 13, s.y, Color(0.45, 0.31, 0.23))
	for i in 12:       # pale places, where pictures used to be
		var w := 26.0 + (i * 13) % 26
		_box(c, m - 296 + i * 50.0, 16 + (i % 3) * 32, w, 22 + (i * 7) % 12, Color(0.6, 0.46, 0.36))
	c.draw_circle(Vector2(m, 80), 3, Color(0.75, 0.75, 0.78))
	_dial(c, Vector2(m + 214, 74), 40.0, t * 0.2)
	for i in 5:
		c.draw_circle(Vector2(m - 40, 10), 150.0 - i * 24.0, Color(1.0, 0.8, 0.45, 0.05))
	_person(c, ONDINE, m - 60, f - 16, false, Color(1, 1, 1), 76.0)
	_box(c, 0, f - 34, s.x, 7, Color(0.62, 0.47, 0.3))
	_box(c, 0, f - 27, s.x, 60, Color(0.32, 0.21, 0.15))
	for i in 9:
		_box(c, i * 78.0 + 8, f - 20, 62, 30, Color(0.36, 0.24, 0.17))
	if me:
		var jig := sin(t * 30.0) * 2.0 if shaken and fmod(t, 1.4) < 0.4 else 0.0
		c.draw_set_transform(Vector2(m - 8 + jig, f - 58), 0.12 if shaken else -0.05)
		_box(c, -34, -26, 68, 52, Color(0.36, 0.26, 0.13))
		_box(c, -30, -22, 60, 44, Color(0.55, 0.42, 0.21))
		c.draw_texture_rect(remains(), Rect2(-26, -18, 52, 36), false)
		c.draw_set_transform(Vector2.ZERO)
		if shaken:
			_box(c, m + 34, f - 40, 18, 10, Color(0.93, 0.9, 0.8))
			_box(c, m + 60, f - 39, 20, 9, Color(0.62, 0.74, 0.88))
			c.draw_arc(Vector2(m + 100, f - 34), 12, PI * 1.05, PI * 1.8, 10, Color(0.95, 0.6, 0.7), 3.0)
		_person(c, ME, m + 118, f + 10, true)


## Three things out of the back of a frame, on the counter: a bill, a blue page, a feather.
static func three(c: CanvasItem, s: Vector2, t: float, looking: int) -> void:
	_box(c, 0, 0, s.x, s.y, Color(0.4, 0.28, 0.19))
	for i in int(s.y / 30.0) + 1:
		_box(c, 0, i * 30.0, s.x, 1, Color(0.32, 0.22, 0.15))
	var m := s.x / 2.0
	var y := s.y / 2.0 + 2.0
	var font := ThemeDB.fallback_font
	for i in 3:
		var x := m + (i - 1) * 190.0
		var up := 7.0 if i == looking else 0.0
		if i == looking:
			for k in 5:
				c.draw_circle(Vector2(x, y), 104.0 - k * 16.0, Color(1.0, 0.84, 0.5, 0.05))
		var dim := Color(1, 1, 1) if i == looking else Color(0.74, 0.72, 0.74)
		c.draw_set_transform(Vector2(x, y - up), [-0.07, 0.05, 0.0][i])
		match i:
			0:
				_box(c, -46, -60, 98, 128, Color(0, 0, 0, 0.18))
				_box(c, -50, -64, 98, 128, Color(0.93, 0.89, 0.77) * dim)
				c.draw_string(font, Vector2(-42, -46), "J. TANGUY", HORIZONTAL_ALIGNMENT_LEFT, 84, 9, Color(0.25, 0.18, 0.14))
				c.draw_string(font, Vector2(-42, -34), "couleurs · rue Clauzel", HORIZONTAL_ALIGNMENT_LEFT, 84, 6, Color(0.35, 0.27, 0.22))
				for k in 6:
					_box(c, -42, -24 + k * 12, 8, 8, [Color(0.2, 0.36, 0.68), Color(0.92, 0.76, 0.2), Color(0.2, 0.36, 0.68), Color(0.92, 0.76, 0.2), Color(0.24, 0.5, 0.36), Color(0.92, 0.76, 0.2)][k] * dim)
					_box(c, -30, -21 + k * 12, 44 - (k * 9) % 20, 1, Color(0.35, 0.27, 0.22))
					_box(c, 26, -21 + k * 12, 12, 1, Color(0.35, 0.27, 0.22))
				c.draw_string(font, Vector2(-42, 58), "1887", HORIZONTAL_ALIGNMENT_LEFT, 84, 8, Color(0.25, 0.18, 0.14))
			1:
				_box(c, -44, -58, 98, 124, Color(0, 0, 0, 0.18))
				_box(c, -48, -62, 98, 124, Color(0.66, 0.77, 0.9) * dim)
				for k in 9:
					var w := 78.0 - (k * 17) % 34
					for j in int(w / 7.0):
						c.draw_line(Vector2(-38 + j * 7, -48 + k * 12), Vector2(-34 + j * 7, -51 + k * 12 + (j * k) % 4), Color(0.2, 0.2, 0.42), 1.0)
					if k == 2 or k == 6:
						c.draw_line(Vector2(-38, -49 + k * 12), Vector2(-38 + w, -50 + k * 12), Color(0.2, 0.2, 0.42), 2.0)
				for p in [Vector2(6, 22), Vector2(22, 4), Vector2(30, 34)]:     # the cat
					c.draw_circle(p, 5, Color(0.3, 0.28, 0.34, 0.6))
					for q in 3:
						c.draw_circle(p + Vector2(-5 + q * 5, -7), 2, Color(0.3, 0.28, 0.34, 0.6))
			2:
				var sway := sin(t * 1.6) * 0.07
				c.draw_set_transform(Vector2(x, y - up + 52), 0.35 + sway)
				for k in 24:
					var a := k / 23.0
					var reach := 24.0 * sin(PI * (0.12 + a * 0.82))
					for d in [-1.0, 1.0]:
						c.draw_line(Vector2(0, -a * 112.0), Vector2(d * reach, -a * 112.0 - 14.0 + sin(t * 3.0 + k) * 1.2), (Color(0.96, 0.6, 0.72) if k % 3 != 0 else Color(1.0, 0.76, 0.84)) * dim, 3.0)
				c.draw_line(Vector2(0, 12), Vector2(0, -112), Color(0.98, 0.9, 0.9), 1.5)
		c.draw_set_transform(Vector2.ZERO)


## A clock with thirteen numbers.
static func _dial(c: CanvasItem, at: Vector2, r: float, turn: float) -> void:
	c.draw_circle(at, r + 6, Color(0.36, 0.25, 0.14))
	c.draw_circle(at, r + 3, Color(0.7, 0.54, 0.28))
	c.draw_circle(at, r, Color(0.95, 0.92, 0.84))
	var font := ThemeDB.fallback_font
	var fs := int(maxf(5.0, r * 0.19))
	for i in 13:
		var a := -PI / 2.0 + (i + 1) * TAU / 13.0
		var p := at + Vector2(cos(a), sin(a)) * r * 0.8
		c.draw_string(font, p + Vector2(-fs, fs * 0.36), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, fs * 2, fs, Color(0.2, 0.16, 0.15))
	for h in [[turn, 0.62, 2.0], [turn / 13.0, 0.42, 3.5]]:
		var a: float = -PI / 2.0 + h[0]
		c.draw_line(at, at + Vector2(cos(a), sin(a)) * r * h[1], Color(0.15, 0.12, 0.12), h[2])
	c.draw_circle(at, 3, Color(0.15, 0.12, 0.12))


## `turned`: seconds since it began to go back, or less than nothing while it hasn't.
static func clock(c: CanvasItem, s: Vector2, t: float, turned: float, year: int) -> void:
	_box(c, 0, 0, s.x, s.y, Color(0.2, 0.14, 0.12))
	var mid := s / 2.0
	for i in 6:
		c.draw_circle(mid, 190.0 - i * 26.0, Color(1.0, 0.8, 0.45, 0.05))
	var k := clampf(turned / 2.6, 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	_dial(c, mid, minf(86.0, s.y / 2.0 - 16.0), 0.6 + floorf(t) * TAU / 60.0 * float(turned < 0.0) - k * TAU * 9.0)
	var shown := int(round(lerpf(1971.0, float(year), k)))
	c.draw_string(ThemeDB.fallback_font, Vector2(mid.x + 110, mid.y + 12), str(shown), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1.0, 0.86, 0.5))
