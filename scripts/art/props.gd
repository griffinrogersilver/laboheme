extends RefCounted
## Scene props (day 91+): pictures bigger than one tile, drawn over the ground.
## A prop in a scene file is {"kind", "x", "y"} with x, y the top-left tile.
## Props are only pictures: what blocks walking is still the scene map, so a
## stall or tree trunk also has a solid character in the map under it.
## Each kind is one painter function, so adding a prop never touches the others.

const T := 16
const StreetProps := preload("res://scripts/art/street_props.gd")
const TravelProps := preload("res://scripts/art/travel_props.gd")   # day 239: the places you travel to
const SIZES := {   # kind -> size in tiles
	"bouquiniste": Vector2i(2, 1),
	"bouquiniste_shut": Vector2i(2, 1),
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
	"station_sign": Vector2i(1, 1),
	"poplar": Vector2i(1, 3),
	"boat_studio": Vector2i(3, 2),
	"sailboat": Vector2i(2, 2),
	"rail_bridge": Vector2i(3, 6),
	"japanese_bridge": Vector2i(2, 7),
	"willow": Vector2i(3, 3),
	"rose_arch": Vector2i(1, 2),
	"windmill": Vector2i(3, 4),
	"scaffold": Vector2i(8, 6),
	"church": Vector2i(5, 6),
	"park_tree": Vector2i(2, 3),
}
## Things you can walk behind: a trunk or a post on the ground, and the rest up in the air. kind -> where each
## trunk's middle is, in pixels from the left. world/tall_layer.gd draws them, and only the trunk is in the way.
const TALL := {"plane_tree": [24], "willow": [24], "poplar": [8], "park_tree": [16], "poplar_line": [8, 24, 40],
	"olive_tree": [17], "cypress": [8], "umbrella_pine": [25], "palm": [18], "mimosa": [16], "street_lamp": [8]}
const TRUNK := Vector2(10, 5)      # a little wider than it's drawn, or feet either side of it would walk through
const LINE := Color(0.07, 0.08, 0.06)
const IRON := Color(0.11, 0.11, 0.13)
const STONE := Color(0.78, 0.74, 0.64)

static var _cache := {}


static func size_of(kind: String) -> Vector2i:
	if StreetProps.has(kind):
		return StreetProps.SIZES[kind]
	if TravelProps.has(kind):
		return TravelProps.size_of(kind)
	return SIZES.get(kind, Vector2i(1, 1))


## The parts of a tall thing that are in the way, in pixels from its top left corner.
static func trunks(kind: String) -> Array:
	var h := size_of(kind).y * T
	return TALL.get(kind, []).map(func(cx): return Rect2(cx - TRUNK.x / 2.0, h - TRUNK.y, TRUNK.x, TRUNK.y))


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
		"bouquiniste_shut": _bouquiniste_shut(img)
		"plane_tree": _plane_tree(img, Color(pal.get("tree", "#2f5a2a")), rng)
		"park_tree": _park_tree(img, Color(pal.get("tree", "#2f5a2a")), rng, variant)
		"peniche": _peniche(img, rng, variant)
		"rowboat": _rowboat(img, variant)
		"bridge": _bridge(img, Color(pal.get("quay", "#9a8f80")), Color(pal.get("lamp", "#ffd890")))
		"steps": _steps(img, Color(pal.get("quay", "#9a8f80")))
		"terrace": _terrace(img, Color(pal.get("accent", "#a03030")), rng)
		"flower_stall": _flower_stall(img, rng)
		"market_stall": _market_stall(img, Color(pal.get("accent", "#a03030")), rng)
		"morris_column": _morris_column(img, rng)
		"station_sign": _paint_station_sign(img)
		"poplar": _poplar(img, Color(pal.get("tree", "#2f5a2a")), rng)
		"boat_studio": _boat_studio(img)
		"sailboat": _sailboat(img, variant)
		"rail_bridge": _rail_bridge(img)
		"japanese_bridge": _japanese_bridge(img)
		"willow": _willow(img, Color(pal.get("tree", "#2f5a2a")), rng)
		"rose_arch": _rose_arch(img, rng)
		"windmill": _windmill(img, variant)
		"scaffold": _scaffold(img)
		"church": _church(img)
		"easel": _easel(img, Color(pal.get("water", "#3a5a80")), rng)
		_:
			if TravelProps.has(kind):
				TravelProps.paint(kind, img)
			else:
				StreetProps.paint(kind, img, rng, variant)   # day 122: street furniture
	if TALL.has(kind) and kind != "street_lamp":
		_outline(img)
		for cx in TALL[kind]:
			_shade_foot(img, int(cx))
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


## Day 230: the same green box, lid down and padlocked, at night.
static func _bouquiniste_shut(img: Image) -> void:
	var green := Color(0.17, 0.33, 0.22)
	_rect(img, 1, 4, 30, 2, green.lightened(0.1))   # the closed lid
	_rect(img, 1, 6, 30, 9, green)
	_rect(img, 1, 14, 30, 1, IRON)
	_rect(img, 14, 7, 3, 3, Color(0.75, 0.65, 0.3))   # the padlock
	img.set_pixel(15, 7, Color(0.2, 0.2, 0.2))


## A dark line round everything painted so far, so a tree doesn't melt into the paving behind it.
static func _outline(img: Image) -> void:
	var was: Image = img.duplicate()
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			if was.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and was.get_pixelv(q).a > 0.5:
					img.set_pixel(x, y, LINE)
					break


## The shadow on the ground round a trunk.
static func _shade_foot(img: Image, cx: int) -> void:
	var h := img.get_height()
	for y in range(h - 5, h):
		for x in range(maxi(0, cx - 9), mini(img.get_width(), cx + 9)):
			if pow((x - cx + 0.5) / 9.0, 2.0) + pow((y - h + 2.5) / 2.6, 2.0) <= 1.0 and img.get_pixel(x, y).a == 0.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0.32))


## Leaves in overlapping rounds, [x, y, radius]: lit from the top left, dark underneath.
static func _crown(img: Image, rounds: Array, leaf: Color, rng: RandomNumberGenerator) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var best := 99.0
			var lit := 0.0
			for r in rounds:
				var d := Vector2(x + 0.5 - r[0], (y + 0.5 - r[1]) * 1.1)
				var k := d.length() / float(r[2])
				if k < best:
					best = k
					lit = (-d.x * 0.5 - d.y) / float(r[2])
			if best > 1.0:
				continue
			var c := leaf.lightened(0.10)
			if lit > 0.45:
				c = leaf.lightened(0.30)
			elif lit < -0.45:
				c = leaf.darkened(0.28)
			var f := rng.randf()
			if f < 0.12:
				c = c.lightened(0.16)
			elif f < 0.24:
				c = c.darkened(0.14)
			img.set_pixel(x, y, c)


## A London plane: patchy bark, broad canopy.
static func _plane_tree(img: Image, leaf: Color, rng: RandomNumberGenerator) -> void:
	for y in range(24, 48):
		var half := 4 if y >= 46 else 3
		for x in range(24 - half, 24 + half):
			var c := Color(0.42, 0.32, 0.22)
			if x < 23 - half + 2:
				c = Color(0.56, 0.45, 0.31)
			elif x >= 24 + half - 2:
				c = Color(0.29, 0.21, 0.15)
			if rng.randf() < 0.16:
				c = Color(0.70, 0.63, 0.47)
			img.set_pixel(x, y, c)
	_crown(img, [[24, 13, 12], [12, 18, 10], [36, 18, 10], [24, 21, 11]], leaf, rng)


## Day 250: a tree in a square or along an avenue. It used to be one tile high, no taller than the people.
static func _park_tree(img: Image, leaf: Color, rng: RandomNumberGenerator, variant: int) -> void:
	for y in range(26, 48):
		for x in range(14, 18):
			img.set_pixel(x, y, Color(0.50, 0.37, 0.25) if x == 14 else (Color(0.27, 0.19, 0.13) if x == 17 else Color(0.38, 0.27, 0.18)))
	_crown(img, [[[16, 12, 10], [10, 20, 9], [22, 20, 9]], [[16, 13, 11], [11, 21, 9], [22, 18, 9]], [[15, 11, 9], [16, 20, 13]]][variant % 3], leaf, rng)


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


## v3.2: the cab stand for the Gare Saint-Lazare — a blue enamel sign with a little train.
static func _paint_station_sign(img: Image) -> void:
	_rect(img, 7, 6, 2, 10, IRON)
	_rect(img, 1, 0, 14, 7, Color(0.15, 0.25, 0.55))
	_rect(img, 2, 1, 12, 5, Color(0.2, 0.32, 0.65))
	_rect(img, 4, 2, 6, 2, Color(0.95, 0.95, 0.9))       # carriage
	_rect(img, 10, 2, 2, 2, Color(0.95, 0.95, 0.9))      # engine
	img.set_pixel(5, 4, Color(0.95, 0.95, 0.9))
	img.set_pixel(9, 4, Color(0.95, 0.95, 0.9))
	img.set_pixel(11, 1, Color(0.85, 0.85, 0.85))       # smoke


## v3.2: a Lombardy poplar, tall and thin, as on the banks at Argenteuil.
static func _poplar(img: Image, leaf: Color, rng: RandomNumberGenerator) -> void:
	_rect(img, 7, 40, 2, 8, Color(0.4, 0.3, 0.2))
	for y in range(2, 42):
		var half := 1.0 + 5.0 * sin(PI * float(y - 2) / 40.0)
		for x in range(int(8 - half), int(8 + half)):
			var c := leaf if rng.randf() > 0.2 else leaf.lightened(0.2)
			if x < 8 - half + 1:
				c = leaf.darkened(0.25)
			img.set_pixel(clampi(x, 0, 15), y, c)


## v3.2: Monet's floating studio — a rowing boat with a little wooden cabin and a striped awning.
static func _boat_studio(img: Image) -> void:
	var hull := Color(0.2, 0.32, 0.25)
	for y in range(18, 28):
		var inset := maxi(0, y - 23) * 2
		_rect(img, 2 + inset, y, 44 - inset * 2, 1, hull)
	_rect(img, 2, 18, 44, 2, Color(0.82, 0.78, 0.68))        # gunwale
	_rect(img, 12, 6, 22, 12, Color(0.5, 0.36, 0.22))         # cabin
	_rect(img, 10, 4, 26, 3, Color(0.25, 0.4, 0.3))           # roof
	for x in range(10, 36, 4):
		_rect(img, x, 7, 2, 2, Color(0.92, 0.9, 0.84))         # awning fringe
	_rect(img, 16, 9, 6, 5, Color(0.6, 0.72, 0.85))           # window
	_rect(img, 25, 10, 5, 8, Color(0.3, 0.2, 0.12))           # door
	_rect(img, 38, 12, 1, 7, Color(0.55, 0.4, 0.25))          # an easel on deck
	_rect(img, 36, 11, 5, 4, Color(0.95, 0.93, 0.86))


## v3.2: a racing sailboat of the Argenteuil regattas.
static func _sailboat(img: Image, variant: int) -> void:
	var hull: Color = [Color(0.92, 0.92, 0.9), Color(0.25, 0.3, 0.5), Color(0.6, 0.25, 0.2)][variant % 3]
	_rect(img, 4, 24, 24, 4, hull)
	_rect(img, 7, 28, 18, 1, hull.darkened(0.3))
	_rect(img, 15, 2, 1, 22, Color(0.4, 0.3, 0.2))           # mast
	for y in range(3, 22):                                    # mainsail
		var w := int(float(y - 2) * 0.55)
		_rect(img, 16, y, w, 1, Color(0.97, 0.96, 0.92))
	for y in range(8, 22):                                    # jib
		var w2 := int(float(y - 7) * 0.4)
		_rect(img, 14 - w2, y, w2, 1, Color(0.95, 0.93, 0.88))


## v3.2: the iron railway bridge across the Seine, on stone piers.
static func _rail_bridge(img: Image) -> void:
	var iron := Color(0.32, 0.34, 0.36)
	_rect(img, 4, 0, 40, 96, Color(0, 0, 0, 0))
	_rect(img, 6, 0, 36, 96, iron)
	_rect(img, 8, 0, 32, 96, Color(0.45, 0.46, 0.48))
	for y in range(0, 96, 8):
		_rect(img, 6, y, 36, 1, iron.darkened(0.3))
	_rect(img, 22, 0, 4, 96, Color(0.3, 0.25, 0.2))           # the track
	for y in range(30, 96, 32):                               # stone piers
		_rect(img, 2, y, 44, 8, Color(0.7, 0.66, 0.58))
		_rect(img, 2, y + 7, 44, 1, Color(0.5, 0.46, 0.4))


## v3.2: Monet's green Japanese footbridge over the lily pond, hung with wisteria.
static func _japanese_bridge(img: Image) -> void:
	var green := Color(0.25, 0.55, 0.4)
	var h := img.get_height()
	_rect(img, 4, 0, 24, h, Color(0.55, 0.42, 0.28))          # deck
	for y in range(0, h, 4):
		_rect(img, 4, y, 24, 1, Color(0.45, 0.33, 0.2))
	_rect(img, 2, 0, 3, h, green)                              # rails
	_rect(img, 27, 0, 3, h, green)
	for y in range(6, h, 14):                                  # wisteria
		for i in 10:
			var x := 1 + (i * 7) % 30
			img.set_pixel(x, y + (i % 5), Color(0.68, 0.55, 0.85))
			img.set_pixel(x, y + (i % 5) + 1, Color(0.58, 0.45, 0.78))


## v3.2: a weeping willow trailing into the pond.
static func _willow(img: Image, leaf: Color, rng: RandomNumberGenerator) -> void:
	_rect(img, 22, 30, 4, 18, Color(0.38, 0.3, 0.2))
	var c := Vector2(24, 18)
	for y in 44:
		for x in 48:
			var d := Vector2(x, y).distance_to(c)
			if d < 20.0 and (y > 6 or d < 14.0) and rng.randf() < 0.85:
				var col := leaf.lightened(0.15) if (x + y * 3) % 5 == 0 else leaf
				if y > 30 and x % 3 != 0:
					continue                                       # trailing strands
				img.set_pixel(x, y, col)


## v3.2: an iron arch of climbing roses over the garden's central alley.
static func _rose_arch(img: Image, rng: RandomNumberGenerator) -> void:
	var iron := Color(0.25, 0.4, 0.3)
	_rect(img, 2, 4, 1, 28, iron)
	_rect(img, 13, 4, 1, 28, iron)
	for x in range(2, 14):
		img.set_pixel(x, 4 + absi(x - 8) / 3, iron)
	for i in 24:
		var x := rng.randi_range(0, 15)
		var y := rng.randi_range(0, 20)
		img.set_pixel(x, y, Color(0.9, 0.35, 0.45) if i % 3 else Color(0.3, 0.55, 0.3))


## v3.2: a Montmartre windmill — a wooden post mill on a stone base, its sails crossed.
static func _windmill(img: Image, variant: int) -> void:
	var wood := Color(0.45, 0.32, 0.2) if variant % 2 == 0 else Color(0.38, 0.28, 0.2)
	_rect(img, 14, 40, 20, 24, Color(0.72, 0.68, 0.6))        # stone base
	_rect(img, 14, 63, 20, 1, Color(0.5, 0.46, 0.4))
	_rect(img, 12, 18, 24, 24, wood)                           # the mill body
	_rect(img, 12, 14, 24, 5, wood.darkened(0.25))             # roof
	_rect(img, 21, 30, 6, 10, Color(0.25, 0.18, 0.12))         # door
	_rect(img, 34, 34, 10, 2, wood.darkened(0.3))              # the tail pole
	var hub := Vector2(24, 22)
	for k in 4:                                                # four lattice sails
		var a := PI / 4.0 + k * PI / 2.0
		var dir := Vector2.from_angle(a)
		for t in range(2, 24):
			var p := hub + dir * t
			var side := Vector2(-dir.y, dir.x)
			for w in range(0, 5):
				var q := p + side * w
				if q.x >= 0 and q.x < 48 and q.y >= 0 and q.y < 64:
					img.set_pixel(int(q.x), int(q.y), Color(0.85, 0.8, 0.68) if (t + w) % 3 else wood)
	img.set_pixel(24, 22, IRON)


## v3.2: the Sacré-Cœur going up: stone walls inside timber scaffolding (begun 1875).
static func _scaffold(img: Image) -> void:
	var stone := Color(0.9, 0.88, 0.82)
	var timber := Color(0.5, 0.38, 0.25)
	_rect(img, 10, 40, 108, 56, stone)                         # walls so far
	for x in range(18, 110, 16):
		_rect(img, x, 52, 6, 14, Color(0.55, 0.55, 0.6))       # arched openings
	_rect(img, 40, 20, 48, 20, stone.darkened(0.05))           # the base of the dome
	for x in range(6, 124, 12):
		_rect(img, x, 12, 2, 84, timber)                       # poles
	for y in range(14, 96, 12):
		_rect(img, 6, y, 118, 1, timber)                        # ledgers
	_rect(img, 100, 0, 2, 40, timber)                          # a crane
	_rect(img, 84, 2, 30, 2, timber)
	_rect(img, 86, 4, 1, 14, IRON)


## v3.2: the village church of Auvers, grey stone with a square tower.
static func _church(img: Image) -> void:
	var stone := Color(0.72, 0.7, 0.64)
	_rect(img, 4, 40, 72, 52, stone)                            # nave
	_rect(img, 2, 32, 76, 10, Color(0.36, 0.38, 0.44))          # slate roof
	_rect(img, 28, 4, 24, 40, stone.darkened(0.05))             # tower
	_rect(img, 26, 0, 28, 6, Color(0.36, 0.38, 0.44))           # tower roof
	for x in [33, 43]:
		_rect(img, x, 12, 4, 10, Color(0.2, 0.2, 0.25))         # belfry openings
	for x in range(10, 72, 14):
		_rect(img, x, 52, 6, 16, Color(0.35, 0.4, 0.6))        # tall windows
		_rect(img, x + 2, 50, 2, 2, Color(0.35, 0.4, 0.6))
	_rect(img, 34, 72, 12, 20, Color(0.3, 0.22, 0.15))         # west door
	_rect(img, 4, 91, 72, 1, stone.darkened(0.3))
