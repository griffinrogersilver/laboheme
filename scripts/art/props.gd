extends RefCounted
## Scene props (day 91+): pictures bigger than one tile, drawn over the ground.
## A prop in a scene file is {"kind", "x", "y"} with x, y the top-left tile.
## Props are only pictures: what blocks walking is still the scene map, so a
## stall or tree trunk also has a solid character in the map under it.
## Each kind is one painter function, so adding a prop never touches the others.

const T := 16
const SIZES := {   # kind -> size in tiles
	"bouquiniste": Vector2i(2, 1),
	"plane_tree": Vector2i(3, 3),
	"peniche": Vector2i(7, 2),
	"rowboat": Vector2i(2, 1),
	"bridge": Vector2i(4, 5),
	"steps": Vector2i(2, 1),
}
const IRON := Color(0.11, 0.11, 0.13)
const STONE := Color(0.78, 0.74, 0.64)

static var _cache := {}


static func size_of(kind: String) -> Vector2i:
	return SIZES.get(kind, Vector2i(1, 1))


static func texture(kind: String, pal: Dictionary, variant: int = 0) -> ImageTexture:
	var key := "%s|%d|%s" % [kind, variant, JSON.stringify(pal)]
	if _cache.has(key):
		return _cache[key]
	var s := size_of(kind) * T
	var img := Image.create(s.x, s.y, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind) + variant * 104729
	match kind:
		"bouquiniste": _bouquiniste(img, rng)
		"plane_tree": _plane_tree(img, Color(pal.get("tree", "#2f5a2a")), rng)
		"peniche": _peniche(img, rng, variant)
		"rowboat": _rowboat(img, variant)
		"bridge": _bridge(img, Color(pal.get("quay", "#9a8f80")), Color(pal.get("lamp", "#ffd890")))
		"steps": _steps(img, Color(pal.get("quay", "#9a8f80")))
		_: img.fill(Color(1, 0, 1))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(maxi(y, 0), mini(y + h, img.get_height())):
		for xx in range(maxi(x, 0), mini(x + w, img.get_width())):
			img.set_pixel(xx, yy, c)


## The green book boxes on the Seine parapet, lid propped open.
static func _bouquiniste(img: Image, rng: RandomNumberGenerator) -> void:
	var green := Color(0.17, 0.33, 0.22)
	_rect(img, 1, 0, 30, 5, green.darkened(0.2))    # open lid
	_rect(img, 2, 1, 28, 3, Color(0.85, 0.8, 0.65))  # prints pinned inside the lid
	for x in range(3, 29, 5):
		_rect(img, x, 1, 3, 3, Color(0.55 + rng.randf() * 0.3, 0.45, 0.35))
	_rect(img, 1, 5, 30, 10, green)                  # the box
	var x := 3
	while x < 29:                                     # book spines
		var w := 1 + rng.randi() % 2
		_rect(img, x, 6, w, 4, Color.from_hsv(rng.randf(), 0.45, 0.6))
		x += w + 1
	_rect(img, 1, 14, 30, 1, IRON)
	img.set_pixel(15, 11, Color(0.8, 0.7, 0.3))      # padlock


## A London plane: mottled trunk, broad canopy.
static func _plane_tree(img: Image, leaf: Color, rng: RandomNumberGenerator) -> void:
	for y in range(26, 48):
		for x in range(21, 27):
			var c := Color(0.62, 0.58, 0.45) if rng.randf() < 0.5 else Color(0.48, 0.44, 0.34)
			img.set_pixel(x, y, c)
	var center := Vector2(24, 15)
	for y in 32:
		for x in 48:
			var d := Vector2(x, y * 1.15).distance_to(center)
			var edge := 15.0 + sin(x * 0.9 + y * 0.4) * 2.0
			if d < edge:
				var c := leaf
				if d > edge - 3.0:
					c = leaf.darkened(0.3)
				elif rng.randf() < 0.18:
					c = leaf.lightened(0.25)
				elif rng.randf() < 0.12:
					c = leaf.darkened(0.15)
				img.set_pixel(x, y, c)


## A long river barge with a cabin and washing on a line.
static func _peniche(img: Image, rng: RandomNumberGenerator, variant: int) -> void:
	var hull: Color = [Color(0.2, 0.2, 0.22), Color(0.35, 0.18, 0.14), Color(0.16, 0.24, 0.32)][variant % 3]
	var w := img.get_width()
	for y in range(14, 28):
		var inset := maxi(0, (y - 22)) * 2
		_rect(img, 3 + inset, y, w - 6 - inset * 2, 1, hull)
	_rect(img, 3, 14, w - 6, 2, Color(0.75, 0.62, 0.3))   # gunwale stripe
	_rect(img, 8, 16, w - 40, 6, Color(0.45, 0.35, 0.25))  # cargo hatch
	_rect(img, w - 30, 4, 20, 10, Color(0.85, 0.82, 0.74))  # wheelhouse
	_rect(img, w - 30, 2, 20, 2, hull.lightened(0.2))
	for x in range(w - 28, w - 12, 5):
		_rect(img, x, 6, 3, 4, Color(0.25, 0.32, 0.45))
	_rect(img, 12, 4, 1, 12, IRON)                          # mast for the washing line
	for x in range(13, w - 30):
		img.set_pixel(x, 5, IRON)
		if x % 6 == 0:
			_rect(img, x, 6, 3, 4, Color.from_hsv(rng.randf(), 0.3, 0.9))
	_rect(img, w - 14, 0, 3, 4, Color(0.15, 0.15, 0.15))    # stove pipe


static func _rowboat(img: Image, variant: int) -> void:
	var wood := Color(0.5, 0.33, 0.2) if variant % 2 == 0 else Color(0.25, 0.4, 0.5)
	for y in range(4, 13):
		var inset := absi(y - 8)
		_rect(img, 2 + inset, y, 28 - inset * 2, 1, wood)
	_rect(img, 6, 7, 20, 3, wood.lightened(0.25))
	_rect(img, 14, 3, 1, 11, Color(0.4, 0.3, 0.2))   # oars
	_rect(img, 18, 3, 1, 11, Color(0.4, 0.3, 0.2))


## A stone bridge seen from above: pale deck, parapets, a lamp at each end.
static func _bridge(img: Image, quay: Color, lamp: Color) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var deck := STONE.lerp(quay, 0.35)
	_rect(img, 0, 0, w, h, deck)
	for y in range(0, h, 8):
		_rect(img, 4, y, w - 8, 1, deck.darkened(0.08))
	_rect(img, 0, 0, 4, h, STONE.darkened(0.15))      # parapets
	_rect(img, w - 4, 0, 4, h, STONE.darkened(0.15))
	_rect(img, 0, 0, 1, h, STONE.darkened(0.4))
	_rect(img, w - 1, 0, 1, h, STONE.darkened(0.4))
	for y in range(10, h - 6, 20):                     # pier bulges
		_rect(img, 0, y, 4, 6, STONE.darkened(0.25))
		_rect(img, w - 4, y, 4, 6, STONE.darkened(0.25))
	for p in [Vector2i(1, 2), Vector2i(w - 4, 2), Vector2i(1, h - 6), Vector2i(w - 4, h - 6)]:
		_rect(img, p.x, p.y, 3, 3, IRON)
		img.set_pixel(p.x + 1, p.y + 1, lamp)


## Stone steps down from the quay into the river.
static func _steps(img: Image, quay: Color) -> void:
	for i in 4:
		var c := STONE.lerp(quay, 0.5).darkened(i * 0.12)
		_rect(img, 2, i * 4, 28, 4, c)
		_rect(img, 2, i * 4 + 3, 28, 1, c.darkened(0.25))
	_rect(img, 1, 0, 1, 16, IRON)
	_rect(img, 30, 0, 1, 16, IRON)
