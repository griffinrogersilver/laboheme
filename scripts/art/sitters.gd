extends RefCounted
## Day 240: what a painter sets up in the studio: a sitter, or things on a table. Drawn from a
## person's "look" (the same data as their sprite in the street) and from a short list of objects.
## These are the views; art/canvas_painter.gd turns them into paintings.

const PW := 100
const PH := 124
const SW := 128
const SH := 104
const FACE := Rect2i(26, 24, 48, 62)   # where a portrait needs the small brush
const INK := Color(0.13, 0.09, 0.12)


# --- drawing helpers -------------------------------------------------------------------------------

static func _box(img: Image, x: float, y: float, w: float, h: float, c: Color) -> void:
	img.fill_rect(Rect2i(int(x), int(y), int(w), int(h)), c)


static func _oval(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color, from: int = -999, to: int = 999) -> void:
	for y in range(maxi(int(cy - ry), from), mini(int(cy + ry), to) + 1):
		var k := 1.0 - pow((y - cy) / ry, 2.0)
		if k > 0.0:
			var half := rx * sqrt(k)
			img.fill_rect(Rect2i(roundi(cx - half), y, maxi(1, roundi(2.0 * half)), 1), c)


# --- a portrait --------------------------------------------------------------------------------------

## Head and shoulders. `turn` -1, 0 or 1: which way they look.
static func portrait(look_in: Dictionary, backdrop: Color, seed_value: int, turn: int = 0) -> Image:
	var look := look_in
	if look_in.has("by_era"):
		look = look_in.duplicate()
		look.erase("by_era")
		var over: Dictionary = look_in["by_era"].get(Game.era_id, {})
		for k in over:
			look[k] = over[k]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var img := Image.create(PW, PH, false, Image.FORMAT_RGBA8)
	for y in PH:
		_box(img, 0, y, PW, 1, backdrop.lerp(backdrop.darkened(0.35), float(y) / PH * 0.6))
	var skin := Color(look.get("skin", "#e8b896"))
	var hair := Color(look.get("hair", "#4a3020"))
	var coat := Color(look.get("coat", "#3a4a6a"))
	var shirt := Color(look.get("shirt", "#e8e0d0"))
	var marks: Array = look.get("marks", [])
	var hat := String(look.get("hat", ""))
	var dress: bool = look.get("dress", false)
	var cx := 50.0 + turn * 3
	var fy := 52.0
	_oval(img, 50, 136, 46, 48, coat)
	_oval(img, 50, 140, 30, 44, coat.darkened(0.12))
	if marks.has("stripes"):
		for y in range(94, PH, 7):
			var half := 46.0 * sqrt(maxf(0.0, 1.0 - pow((y - 136.0) / 48.0, 2.0)))
			_box(img, 50.0 - half, y, half * 2.0, 3, Color(0.93, 0.93, 0.91))
	var bob := marks.has("bob")
	if dress or bob:   # hair behind the head
		_oval(img, cx, fy - 2, 25, 30, hair)
		if bob:
			_box(img, cx - 25, fy - 4, 50, 26, hair)
		else:
			_oval(img, cx, fy - 28, 11, 9, hair)
	_box(img, cx - 9, fy + 20, 18, 20, skin.darkened(0.18))
	if dress:
		_oval(img, cx, fy + 42, 17, 10, skin)
	else:
		for i in 16:
			_box(img, cx - 11 + i * 0.45, fy + 32 + i, 22 - i * 0.9, 1, shirt)
		_box(img, cx - 3, fy + 36, 6, 14, coat.darkened(0.4))
	_oval(img, cx, fy, 20, 27, skin)
	_oval(img, cx + 9, fy + 3, 11, 23, skin.darkened(0.10))
	_oval(img, cx - 3, fy + 1, 16, 24, skin)
	if not bob:
		_oval(img, cx - 20, fy + 2, 3, 5, skin.darkened(0.08))
		_oval(img, cx + 20, fy + 2, 3, 5, skin.darkened(0.14))
	if marks.has("bald"):
		_oval(img, cx - 19, fy - 6, 5, 10, hair)
		_oval(img, cx + 19, fy - 6, 5, 10, hair)
	else:
		_oval(img, cx, fy - 14, 22, 17, hair, -999, int(fy) - 10)
		_oval(img, cx - 19, fy - 8, 5, 11, hair)
		_oval(img, cx + 19, fy - 8, 5, 11, hair)
		if bob:
			_box(img, cx - 20, fy - 16, 40, 9, hair)
			_box(img, cx - 24, fy - 10, 6, 30, hair)
			_box(img, cx + 18, fy - 10, 6, 30, hair)
		for i in 14:
			_box(img, cx - 18 + rng.randi_range(0, 35), fy - 28 + rng.randi_range(0, 13), 1, 5, hair.lightened(0.18))
	var brow := hair.darkened(0.15) if not marks.has("bald") else skin.darkened(0.4)
	for s: int in [-1, 1]:
		var ex := cx + s * 8 + turn * 2
		_box(img, ex - 4, fy - 1, 8, 4, Color(0.92, 0.9, 0.86))
		_box(img, ex - 1 + turn, fy - 1, 3, 4, INK)
		_box(img, ex - 4, fy - 2, 8, 1, skin.darkened(0.45))
		_box(img, ex - 5, fy - 7, 10, 2, brow)
		_box(img, ex - 4, fy + 3, 8, 1, skin.darkened(0.22))
	var nx := cx + turn * 3
	_box(img, nx - 1, fy + 1, 2, 10, skin.darkened(0.16))
	_box(img, nx - 3, fy + 10, 7, 2, skin.darkened(0.26))
	_box(img, nx - 2, fy + 1, 1, 9, skin.lightened(0.25))
	var lip := skin.lerp(Color(0.67, 0.2, 0.2), 0.75 if dress else 0.4)
	_box(img, cx - 6 + turn * 2, fy + 17, 12, 2, lip)
	_box(img, cx - 4 + turn * 2, fy + 19, 8, 2, lip.lightened(0.15))
	if dress:
		var rouge := skin.lerp(Color(0.84, 0.38, 0.34), 0.28)
		_oval(img, cx - 11, fy + 10, 4, 3, rouge)
		_oval(img, cx + 11, fy + 10, 4, 3, rouge)
	if look.get("beard", false):
		_oval(img, cx, fy + 17, 18, 17, hair, int(fy) + 11)
		_box(img, cx - 9, fy + 13, 18, 3, hair)
		_box(img, cx - 6 + turn * 2, fy + 17, 12, 2, lip)
		for i in 26:
			_box(img, cx - 15 + rng.randi_range(0, 29), fy + 18 + rng.randi_range(0, 13), 1, 4, hair.lightened(0.2))
	if marks.has("moustache_up"):   # waxed, the points turned up past the nose
		for i in 14:
			var rise := pow(maxf(0.0, i - 3.0), 1.7) * 0.17
			_box(img, cx + 1 + i, fy + 14 - rise, 2, 2 if i < 9 else 1, INK)
			_box(img, cx - 3 - i, fy + 14 - rise, 2, 2 if i < 9 else 1, INK)
	if marks.has("glasses"):
		var wire := Color(0.24, 0.24, 0.26)
		for s: int in [-1, 1]:
			for a in 40:
				var q := a / 40.0 * TAU
				_box(img, cx + s * 9 + turn * 2 + 7.0 * cos(q), fy + 1 + 6.0 * sin(q), 1, 1, wire)
		_box(img, cx - 2, fy, 4, 1, wire)
	if marks.has("turban"):
		var t := Color(look.get("turban", "#8a3a4a"))
		_oval(img, cx, fy - 18, 25, 17, t)
		for i in 7:
			_box(img, cx - 24 + i * 6, fy - 24 + (i % 3) * 4, 14, 2, t.lightened(0.2))
	elif marks.has("cloche"):
		var c := Color(hat if hat != "" else "#5a3a4a")
		_oval(img, cx, fy - 13, 25, 22, c, -999, int(fy) - 7)
		_box(img, cx - 26, fy - 9, 52, 4, c.darkened(0.25))
	elif hat != "":
		var hc := Color(hat)
		if hc.get_luminance() < 0.2:   # a tall hat
			_box(img, cx - 18, fy - 48, 36, 30, hc)
			_box(img, cx - 28, fy - 20, 56, 5, hc.darkened(0.25))
			_box(img, cx - 18, fy - 25, 36, 4, hc.lightened(0.16))
		else:   # a soft one with a brim
			_oval(img, cx, fy - 22, 23, 15, hc)
			_oval(img, cx, fy - 16, 33, 5, hc.darkened(0.15))
	return img


# --- things on a table ------------------------------------------------------------------------------------

const THINGS := ["jug", "apples", "bottle", "bread", "books", "lamp"]
const WALLS := ["#607f8c", "#826e54", "#463c54", "#968c6e", "#546e5a", "#7a5a50"]
const CLOTHS := ["#e2dccc", "#c8ced6", "#963c38", "#e0cca0", "#8aa0a6"]
const JUGS := ["#466878", "#c4b082", "#783c2c", "#4a6e4c"]
const FLOWERS := {"Spring": ["#966ebe", "#ece8f0", "#e6a0b4"], "Summer": ["#ecba3c", "#fae278", "#d67828", "#dc4646"],
	"Autumn": ["#d6782c", "#a83a34", "#e6c25a"], "Winter": []}


## Three things on a cloth. In winter there's nothing for the jug but leaves.
static func still_life(seed_value: int, season: String, want: Array = []) -> Image:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var img := Image.create(SW, SH, false, Image.FORMAT_RGBA8)
	var wall := Color(WALLS[rng.randi_range(0, WALLS.size() - 1)])
	var cloth := Color(CLOTHS[rng.randi_range(0, CLOTHS.size() - 1)])
	for y in SH:
		_box(img, 0, y, SW, 1, wall.lightened(0.10).lerp(wall.darkened(0.22), float(y) / SH))
	var ty := 68
	_box(img, 0, ty, SW, SH - ty, Color(0.43, 0.29, 0.17))
	_box(img, 0, ty, SW, 2, Color(0.59, 0.41, 0.25))
	for x in range(14, 112):
		var yy := ty + 3 + int(2.0 * sin(x * 0.21)) + (0 if x < 80 else (x - 80) / 3)
		_box(img, x, yy, 1, SH - yy, cloth if (x / 7) % 3 != 0 else cloth.darkened(0.13))
	var things := want.duplicate()
	while things.size() < 3:
		var t: String = THINGS[rng.randi_range(0, THINGS.size() - 1)]
		if not things.has(t):
			things.append(t)
	var places := [26, 60, 92]
	for i in 2:
		var j := rng.randi_range(i, 2)
		var swap: int = places[i]
		places[i] = places[j]
		places[j] = swap
	var flowers: Array = FLOWERS.get(season, [])
	for i in 3:
		_thing(img, String(things[i]), float(places[i]), ty, cloth, flowers, rng)
	return img


static func _thing(img: Image, what: String, cx: float, ty: int, cloth: Color, flowers: Array, rng: RandomNumberGenerator) -> void:
	match what:
		"jug":
			var c := Color(JUGS[rng.randi_range(0, JUGS.size() - 1)])
			var by := ty + 14.0
			for n in (34 if not flowers.is_empty() else 12):
				var a := rng.randf_range(-2.7, -0.45)
				var r := rng.randf_range(8.0, 33.0)
				var f := Vector2(cx + cos(a) * r * 0.95, by - 28 + sin(a) * r * 0.95)
				for k in 8:
					var q := Vector2(cx, by - 26).lerp(f, k / 8.0)
					_box(img, q.x, q.y, 1, 2, Color(0.23, 0.36, 0.19))
				var fc := Color(flowers[rng.randi_range(0, flowers.size() - 1)]) if not flowers.is_empty() else Color(0.24, 0.39, 0.2)
				_oval(img, f.x, f.y, rng.randi_range(3, 5), rng.randi_range(3, 4), fc)
				_oval(img, f.x + 1, f.y + 1, 1.5, 1.5, fc.darkened(0.35))
			_oval(img, cx, by + 1, 14, 3, cloth.darkened(0.4))
			_oval(img, cx, by - 13, 12, 14, c)
			_box(img, cx - 6, by - 29, 12, 10, c)
			_box(img, cx - 8, by - 30, 16, 3, c.lightened(0.18))
			_oval(img, cx + 5, by - 12, 5, 11, c.darkened(0.22))
			_oval(img, cx - 5, by - 15, 2.4, 5, c.lightened(0.4))
		"apples":
			var by := ty + 20.0
			for p: Vector2 in [Vector2(-13, 0), Vector2(1, 2), Vector2(12, -1), Vector2(-5, -9), Vector2(6, -9)]:
				var c := Color(["#c43a28", "#d6962c", "#7e9638", "#ce602c"][rng.randi_range(0, 3)])
				var x := cx + p.x
				var y := by + p.y
				_oval(img, x + 2, y + 7, 8, 2.4, cloth.darkened(0.35))
				_oval(img, x, y, 7, 7, c)
				_oval(img, x + 2, y + 2, 4.6, 4.4, c.darkened(0.22))
				_oval(img, x - 2, y - 3, 2, 2, c.lightened(0.5))
				_box(img, x, y - 8, 1, 3, Color(0.23, 0.16, 0.11))
		"bottle":
			var by := ty + 12.0
			var c := Color(["#28402e", "#3a2822", "#425460"][rng.randi_range(0, 2)])
			_oval(img, cx + 2, by + 1, 10, 3, cloth.darkened(0.35))
			_box(img, cx - 7, by - 32, 14, 33, c)
			_oval(img, cx, by - 32, 7, 6, c)
			_box(img, cx - 2, by - 49, 5, 16, c)
			_box(img, cx - 3, by - 51, 6, 3, Color(0.66, 0.51, 0.33))
			_box(img, cx - 5, by - 22, 10, 11, Color(0.88, 0.82, 0.69))
			_box(img, cx - 5, by - 35, 1, 30, c.lightened(0.45))
			_box(img, cx + 4, by - 30, 3, 29, c.darkened(0.3))
		"bread":
			var by := ty + 20.0
			_oval(img, cx + 2, by + 5, 21, 4, cloth.darkened(0.35))
			_oval(img, cx, by, 20, 8, Color(0.75, 0.49, 0.25))
			_oval(img, cx - 2, by - 2, 16, 5, Color(0.84, 0.6, 0.34))
			for i in 5:
				_box(img, cx - 13 + i * 7, by - 5, 2, 7, Color(0.93, 0.77, 0.51))
		"books":
			var by := ty + 18.0
			var covers := ["#963c2c", "#3c5478", "#ceb05a", "#506446", "#b4a082"]
			var first := rng.randi_range(0, 4)
			for j in 3:
				var c := Color(covers[(first + j * 2) % 5])
				_box(img, cx - 16 + j * 2, by - 6 * j, 30 - j * 3, 6, c)
				_box(img, cx - 16 + j * 2, by - 6 * j, 30 - j * 3, 1, c.lightened(0.2))
				_box(img, cx + 11 - j, by - 6 * j + 1, 3, 4, Color(0.91, 0.87, 0.77))
		_:   # an oil lamp, lit
			var by := ty + 13.0
			_box(img, cx - 7, by - 4, 14, 5, Color(0.59, 0.45, 0.21))
			_box(img, cx - 2, by - 16, 4, 12, Color(0.69, 0.54, 0.26))
			_oval(img, cx, by - 20, 8, 6, Color(0.77, 0.61, 0.31))
			_box(img, cx - 4, by - 44, 8, 20, Color(0.93, 0.89, 0.77))
			_oval(img, cx, by - 34, 4, 8, Color(1.0, 0.86, 0.51))
			_oval(img, cx, by - 33, 2, 5, Color(1.0, 0.98, 0.86))
