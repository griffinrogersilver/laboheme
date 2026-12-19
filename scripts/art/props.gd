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
	"terrace": Vector2i(3, 1),
	"flower_stall": Vector2i(2, 1),
	"market_stall": Vector2i(2, 1),
	"morris_column": Vector2i(1, 2),
	"easel": Vector2i(1, 2),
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
		"terrace": _terrace(img, Color(pal.get("accent", "#a03030")), rng)
		"flower_stall": _flower_stall(img, rng)
		"market_stall": _market_stall(img, Color(pal.get("accent", "#a03030")), rng)
		"morris_column": _morris_column(img, rng)
		"easel": _easel(img, Color(pal.get("water", "#3a5a80")), rng)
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


## Day 92: café terrace — round marble tables, bentwood chairs, a glass or two.
static func _terrace(img: Image, accent: Color, rng: RandomNumberGenerator) -> void:
	var chair := Color(0.3, 0.18, 0.1)
	for tx in [8, 24, 40]:
		for c in [Vector2i(tx - 6, 7), Vector2i(tx + 4, 7)]:
			_rect(img, c.x, c.y, 3, 3, chair)
			_rect(img, c.x, c.y - 2, 3, 1, chair.darkened(0.2))
		for y in range(3, 10):
			for x in range(tx - 4, tx + 4):
				if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(tx, 6.5)) < 3.8:
					img.set_pixel(x, y, Color(0.92, 0.9, 0.86))
		_rect(img, tx, 10, 1, 4, IRON)
		_rect(img, tx - 2, 14, 5, 1, IRON)
		if rng.randf() < 0.7:
			img.set_pixel(tx - 1, 5, Color(0.6, 0.15, 0.2))   # a glass of red
		if rng.randf() < 0.5:
			img.set_pixel(tx + 1, 6, Color(0.9, 0.75, 0.3))   # absinthe or a pastis
	_rect(img, 0, 15, 48, 1, accent.darkened(0.3))          # the edge of the terrace


## A flower seller's cart: buckets of colour under a striped cloth.
static func _flower_stall(img: Image, rng: RandomNumberGenerator) -> void:
	var wood := Color(0.45, 0.3, 0.18)
	_rect(img, 1, 0, 30, 4, Color(0.3, 0.45, 0.3))
	for x in range(1, 31, 4):
		_rect(img, x, 0, 2, 4, Color(0.92, 0.9, 0.82))
	_rect(img, 2, 8, 28, 6, wood)
	_rect(img, 4, 14, 2, 2, IRON)
	_rect(img, 26, 14, 2, 2, IRON)
	for b in 5:
		var bx := 3 + b * 6
		_rect(img, bx, 9, 4, 4, Color(0.5, 0.55, 0.6))
		var hue := rng.randf()
		for i in 6:
			img.set_pixel(bx + rng.randi() % 4, 5 + rng.randi() % 4, Color.from_hsv(hue, 0.6, 0.95))
		_rect(img, bx + 1, 7, 2, 2, Color(0.3, 0.5, 0.25))


## A market trestle: awning, crates of produce.
static func _market_stall(img: Image, accent: Color, rng: RandomNumberGenerator) -> void:
	for x in 32:
		_rect(img, x, 0, 1, 5, accent if (x / 3) % 2 == 0 else Color(0.95, 0.92, 0.85))
	_rect(img, 1, 1, 1, 15, Color(0.4, 0.3, 0.2))
	_rect(img, 30, 1, 1, 15, Color(0.4, 0.3, 0.2))
	_rect(img, 2, 9, 28, 2, Color(0.55, 0.4, 0.25))
	var produce := [Color(0.85, 0.5, 0.15), Color(0.75, 0.15, 0.15), Color(0.45, 0.65, 0.25), Color(0.85, 0.8, 0.45)]
	for c in 4:
		var cx := 3 + c * 7
		_rect(img, cx, 11, 6, 4, Color(0.6, 0.45, 0.3))
		var col: Color = produce[(c + rng.randi()) % produce.size()]
		for i in 7:
			img.set_pixel(cx + rng.randi() % 6, 6 + rng.randi() % 3, col.lightened(rng.randf() * 0.2))


## A Morris column: green drum, onion cap, posters for the theatres.
static func _morris_column(img: Image, rng: RandomNumberGenerator) -> void:
	var green := Color(0.2, 0.32, 0.24)
	_rect(img, 5, 0, 6, 1, green.darkened(0.3))
	_rect(img, 4, 1, 8, 2, green)
	_rect(img, 3, 3, 10, 2, green.darkened(0.15))
	for y in range(5, 28):
		_rect(img, 3, y, 10, 1, Color(0.88, 0.85, 0.75))
	for i in 5:
		_rect(img, 3 + (i % 2) * 5, 6 + i * 4, 5, 3, Color.from_hsv(rng.randf(), 0.55, 0.8))
	_rect(img, 2, 28, 12, 4, green)
	_rect(img, 2, 31, 12, 1, green.darkened(0.4))


## Day 99: a folding easel with a canvas of the river half done.
static func _easel(img: Image, river: Color, rng: RandomNumberGenerator) -> void:
	var wood := Color(0.55, 0.38, 0.22)
	for y in range(6, 32):   # legs splay outward
		var spread := (y - 6) / 6
		img.set_pixel(clampi(7 - spread, 0, 15), y, wood)
		img.set_pixel(clampi(8 + spread, 0, 15), y, wood)
	_rect(img, 8, 14, 1, 18, wood.darkened(0.25))   # back leg
	_rect(img, 2, 3, 12, 12, Color(0.95, 0.93, 0.86))  # canvas
	_rect(img, 3, 4, 10, 4, Color(0.6, 0.72, 0.85))   # sky
	_rect(img, 3, 8, 10, 2, Color(0.55, 0.55, 0.5))   # far bank
	for x in range(3, 13):
		for y in range(10, 14):
			if rng.randf() < 0.8:
				img.set_pixel(x, y, river.lightened(rng.randf() * 0.3))
	_rect(img, 2, 15, 12, 1, wood.darkened(0.3))      # ledge
	_rect(img, 11, 26, 4, 3, Color(0.7, 0.6, 0.45))   # paint box on the ground
	img.set_pixel(12, 26, Color(0.8, 0.2, 0.2))
	img.set_pixel(13, 26, Color(0.2, 0.4, 0.8))
