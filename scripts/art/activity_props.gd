extends RefCounted
## Day 209: what the people of the quarter are doing while they stand about: an easel for the
## painters, a sketchbook for Lautrec, a notebook for the poets, a camera for Nadar and Man Ray,
## a glass for the café drinkers, a pipe or cigarette with a little smoke. Each is a tiny
## picture drawn here once and cached; npc.gd shows it beside a person who is idling.

const KINDS := ["easel", "sketchbook", "notebook", "book", "newspaper", "letter", "glass", "pipe", "cigarette", "camera", "guitar", "trumpet"]
## Where each picture sits relative to the person (pixels), and whether it smokes.
const OFFSET := {"easel": Vector2(11, -5), "camera": Vector2(10, -3), "guitar": Vector2(7, -2)}
const SMOKES := ["pipe", "cigarette"]

static var _cache: Dictionary = {}


static func texture(kind: String) -> ImageTexture:
	if _cache.has(kind):
		return _cache[kind]
	var size := Vector2i(12, 16) if kind == "easel" else Vector2i(8, 8)
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	match kind:
		"easel":
			var wood := Color(0.5, 0.34, 0.2)
			for y in range(2, 16):
				img.set_pixel(1 + y / 6, y, wood)
				img.set_pixel(10 - y / 6, y, wood)
			for y in range(0, 15):
				img.set_pixel(6, y, wood.darkened(0.2))
			_rect(img, 2, 2, 8, 7, Color(0.95, 0.92, 0.85))
			_rect(img, 3, 4, 3, 2, Color(0.35, 0.55, 0.75))   # a patch of sky
			_rect(img, 5, 6, 4, 2, Color(0.45, 0.62, 0.35))   # and a field
		"sketchbook":
			_rect(img, 1, 2, 6, 5, Color(0.95, 0.93, 0.86))
			_rect(img, 0, 2, 1, 5, Color(0.3, 0.2, 0.15))
			img.set_pixel(3, 4, Color(0.2, 0.2, 0.2))
			img.set_pixel(4, 3, Color(0.2, 0.2, 0.2))
		"notebook":
			_rect(img, 1, 2, 5, 5, Color(0.2, 0.2, 0.25))
			_rect(img, 2, 3, 3, 3, Color(0.85, 0.82, 0.72))
			_rect(img, 6, 1, 1, 4, Color(0.8, 0.7, 0.3))     # a pencil
		"book":
			_rect(img, 1, 2, 6, 5, Color(0.5, 0.15, 0.15))
			_rect(img, 1, 2, 6, 1, Color(0.9, 0.85, 0.7))
		"newspaper":
			_rect(img, 0, 1, 7, 6, Color(0.88, 0.86, 0.8))
			for y in [2, 4, 5]:
				_rect(img, 1, y, 5, 1, Color(0.4, 0.4, 0.4))
		"letter":
			_rect(img, 1, 2, 6, 4, Color(0.95, 0.92, 0.85))
			img.set_pixel(2, 3, Color(0.5, 0.2, 0.2))
			img.set_pixel(3, 4, Color(0.5, 0.2, 0.2))
			img.set_pixel(4, 3, Color(0.5, 0.2, 0.2))
		"glass":
			_rect(img, 3, 2, 3, 4, Color(0.55, 0.75, 0.45, 0.85))   # absinthe green, or wine
			_rect(img, 4, 6, 1, 1, Color(0.8, 0.8, 0.85))
			_rect(img, 3, 7, 3, 1, Color(0.8, 0.8, 0.85))
		"pipe":
			_rect(img, 1, 5, 4, 1, Color(0.3, 0.2, 0.12))
			_rect(img, 4, 3, 2, 3, Color(0.4, 0.26, 0.15))
		"cigarette":
			_rect(img, 1, 5, 4, 1, Color(0.95, 0.95, 0.9))
			img.set_pixel(5, 5, Color(0.9, 0.4, 0.2))
		"camera":
			_rect(img, 1, 2, 6, 4, Color(0.25, 0.18, 0.12))
			_rect(img, 3, 3, 2, 2, Color(0.5, 0.6, 0.7))
			img.set_pixel(2, 6, Color(0.25, 0.18, 0.12))
			img.set_pixel(5, 6, Color(0.25, 0.18, 0.12))
			img.set_pixel(3, 7, Color(0.25, 0.18, 0.12))
		"guitar":
			_rect(img, 1, 4, 4, 3, Color(0.7, 0.45, 0.2))
			_rect(img, 4, 1, 1, 4, Color(0.3, 0.2, 0.1))
			img.set_pixel(2, 5, Color(0.15, 0.1, 0.05))
		"trumpet":
			_rect(img, 0, 4, 5, 1, Color(0.85, 0.7, 0.25))
			_rect(img, 5, 3, 2, 3, Color(0.9, 0.75, 0.3))
	var tex := ImageTexture.create_from_image(img)
	_cache[kind] = tex
	return tex


static func offset(kind: String) -> Vector2:
	return OFFSET.get(kind, Vector2(5, -3))


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if xx >= 0 and yy >= 0 and xx < img.get_width() and yy < img.get_height():
				img.set_pixel(xx, yy, c)
