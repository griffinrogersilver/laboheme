extends RefCounted
## Day 239: the pictures of the places you travel to (Brest's trawlers, the El in Chicago, the
## aqueduct at Arcueil). Each is a list of drawing steps in data/travel_props.json, so a new
## picture needs no code. Props.gd hands over any kind it doesn't know. The steps, in pixels:
##   ["r", x, y, w, h, colour]                 a rectangle
##   ["d", cx, cy, rx, ry, colour]             a disc or oval
##   ["l", x0, y0, x1, y1, colour]             a line
##   ["t", x, y, w, h, colour]                 a triangle, point up
##   ["s", x, y, w, h, colour, percent, seed]  flecks, only on what's already painted
##   ["x", times, dx, dy, [steps]]             the same steps again and again, moved along
## A colour of "#00000000" rubs out.

const PATH := "res://data/travel_props.json"

static var _kinds: Dictionary = {}


static func kinds() -> Dictionary:
	if _kinds.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_kinds = parsed.get("kinds", {}) if parsed is Dictionary else {}
	return _kinds


static func has(kind: String) -> bool:
	return kinds().has(kind)


static func size_of(kind: String) -> Vector2i:
	var s: Array = kinds()[kind]["size"]
	return Vector2i(int(s[0]), int(s[1]))


static func paint(kind: String, img: Image) -> void:
	img.fill(Color(0, 0, 0, 0))
	_steps(img, kinds()[kind]["steps"], 0, 0)


static func _put(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _steps(img: Image, steps: Array, ox: int, oy: int) -> void:
	for o in steps:
		var kind: String = o[0]
		if kind == "x":
			for i in int(o[1]):
				_steps(img, o[4], ox + int(o[2]) * i, oy + int(o[3]) * i)
			continue
		var c := Color(String(o[5]))
		var x := int(o[1]) + ox
		var y := int(o[2]) + oy
		var a := int(o[3])
		var b := int(o[4])
		match kind:
			"r":
				for yy in range(y, y + b):
					for xx in range(x, x + a):
						_put(img, xx, yy, c)
			"d":
				for yy in range(y - b, y + b + 1):
					for xx in range(x - a, x + a + 1):
						if pow((xx - x) / (a + 0.3), 2.0) + pow((yy - y) / (b + 0.3), 2.0) <= 1.0:
							_put(img, xx, yy, c)
			"l":
				var x1 := a + ox
				var y1 := b + oy
				var n := maxi(maxi(absi(x1 - x), absi(y1 - y)), 1)
				for i in n + 1:
					_put(img, floori(x + float((x1 - x) * i) / n + 0.5), floori(y + float((y1 - y) * i) / n + 0.5), c)
			"t":
				for i in b:
					var half := maxi(1, a * (i + 1) / (b * 2))
					for xx in range(x + a / 2 - half, x + a / 2 + half):
						_put(img, xx, y + i, c)
			"s":
				for yy in range(maxi(y, 0), mini(y + b, img.get_height())):
					for xx in range(maxi(x, 0), mini(x + a, img.get_width())):
						if img.get_pixel(xx, yy).a > 0.0 and ((xx * 73856093) ^ (yy * 19349663) ^ (int(o[7]) * 83492791)) / 64 % 100 < int(o[6]):
							img.set_pixel(xx, yy, c)
