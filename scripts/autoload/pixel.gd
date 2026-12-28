extends Node
## Runtime pixel-art generator. Every sprite and tile in the game is drawn here from
## palette-indexed strings or small procedural routines, so the project ships with no
## binary art assets.

const TILE := 16
const OUTLINE := Color(0.08, 0.06, 0.1, 1.0)

# Character template, 16x16. Legend:
#  H hat   h hair   s skin   e eye   B beard (skin if none)   w shirt/collar
#  c coat  p trousers (coat colour if dress)   b boots
const BODY := [
	"......HHHH......",
	"....HHHHHHHH....",
	"....hhhhhhhh....",
	"....hssssssh....",
	"....sesssses....",
	"....ssssssss....",
	"....sBssssBs....",
	".....sBBBBs.....",
	"......ssss......",
	"....ccwwwwcc....",
	"...cccwwwwccc...",
	"...sccccccccs...",
	"....cccccccc....",
	"....pppppppp....",
	"....ppp..ppp....",
	"....bbb..bbb....",
]
const LEGS_STEP := [
	"....pppppppp....",
	"....ppp...pp....",
	"....bbb...bb....",
]

var _cache := {}
var _people := {}   # look -> [standing, stepping]
const PEOPLE_KEPT := 400


## Day 211: a soft oval shadow under people and animals, so they stand on the street rather
## than float over it.
var _shadow: ImageTexture = null


func shadow() -> ImageTexture:
	if _shadow != null:
		return _shadow
	var img := Image.create(12, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 4:
		for x in 12:
			var dx := (x - 5.5) / 6.0
			var dy := (y - 1.5) / 2.0
			var d := dx * dx + dy * dy
			if d < 1.0:
				img.set_pixel(x, y, Color(0.05, 0.04, 0.08, 0.28 * (1.0 - d * 0.6)))
	_shadow = ImageTexture.create_from_image(img)
	return _shadow


## A shadow node to put under a sprite whose feet are at `y`.
func shadow_node(y: float = 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = shadow()
	s.position = Vector2(0, y)
	s.show_behind_parent = true
	s.name = "shadow"
	return s


func character_frames(look_in: Dictionary) -> Array:
	# Day 211: a look can change with the era ("by_era": {"1947": {...}}): Picasso bald and in a
	# Breton shirt at Vallauris, Monet's beard gone white at Giverny.
	var look := look_in
	if look_in.has("by_era"):
		look = look_in.duplicate()
		look.erase("by_era")
		var over: Dictionary = look_in["by_era"].get(Game.era_id, {})
		for k in over:
			look[k] = over[k]
	# Day 212: everyone wraps up in winter, a scarf in a colour of their own.
	if _winter():
		if look == look_in:
			look = look_in.duplicate()
		var marks: Array = (look.get("marks", []) as Array).duplicate()
		if not marks.has("scarf"):
			marks.append("scarf")
		look["marks"] = marks
	var key := JSON.stringify(look)
	if _people.has(key):
		return _people[key]
	# Day 237: passers-by are made up at random, so this would grow for as long as you play. Past
	# the limit it starts afresh; anyone still on screen keeps their own pictures.
	if _people.size() >= PEOPLE_KEPT:
		_people.clear()
	var a := _paint_body(BODY, look)
	var step: Array = BODY.duplicate()
	step[13] = LEGS_STEP[0]
	step[14] = LEGS_STEP[1]
	step[15] = LEGS_STEP[2]
	var b := _paint_body(step, look)
	var frames := [a, b]
	_people[key] = frames
	return frames


func _winter() -> bool:
	var per := int(Data.weather.get("days_per_season", 14))
	return int((Game.day - 1) / per) % 4 == 3


func _paint_body(template: Array, look: Dictionary) -> ImageTexture:
	var skin := Color(look.get("skin", "#e8b896"))
	var hair := Color(look.get("hair", "#4a3020"))
	var coat := Color(look.get("coat", "#3a4a6a"))
	var shirt := Color(look.get("shirt", "#e8e0d0"))
	var pants := Color(look.get("pants", "#2a2a35"))
	var boots := Color(look.get("boots", "#1a1414"))
	var hat_hex: String = look.get("hat", "")
	var beard: bool = look.get("beard", false)
	var dress: bool = look.get("dress", false)
	var img := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in TILE:
		var row: String = template[y]
		if dress and y >= 13 and y <= 14:
			row = "....cccccccc...."
		for x in TILE:
			var ch := row[x]
			var c := Color(0, 0, 0, 0)
			match ch:
				".":
					continue
				"H":
					if hat_hex != "":
						c = Color(hat_hex)
					elif y >= 1:
						c = hair
					else:
						continue
				"h":
					c = hair
				"s":
					c = skin
				"e":
					c = Color(0.1, 0.08, 0.12)
				"B":
					c = hair.darkened(0.1) if beard else skin
				"w":
					c = shirt
				"c":
					c = coat
				"p":
					c = coat.darkened(0.15) if dress else pants
				"b":
					c = boots
				_:
					continue
			img.set_pixel(x, y, c)
	_marks(img, look, skin, hair, coat)
	_outline(img)
	return ImageTexture.create_from_image(img)


## Day 210: the details that make a famous face recognisable at sixteen pixels ("marks" in a look):
## glasses (Sartre, Satie, Lautrec's pince-nez), Dalí's waxed moustache, a bobbed fringe (Kiki,
## Colette), Beauvoir's turban, Lautrec's cane, Satie's umbrella.
func _marks(img: Image, look: Dictionary, skin: Color, hair: Color, coat: Color) -> void:
	var dark := Color(0.12, 0.1, 0.1)
	for m in look.get("marks", []):
		match String(m):
			"glasses":
				# round wire rims around each eye, the eyes still showing through
				for p in [Vector2i(4, 4), Vector2i(6, 4), Vector2i(9, 4), Vector2i(11, 4), Vector2i(5, 3), Vector2i(10, 3), Vector2i(5, 5), Vector2i(10, 5)]:
					img.set_pixelv(p, Color(0.43, 0.43, 0.47))
			"moustache_up":
				for x in range(6, 10):
					img.set_pixel(x, 6, dark)
				img.set_pixel(5, 5, dark)   # the waxed points, turned up
				img.set_pixel(10, 5, dark)
			"bob":
				for x in range(5, 11):
					img.set_pixel(x, 3, hair)   # a straight fringe
				for y in range(2, 6):
					img.set_pixel(3, y, hair)
					img.set_pixel(12, y, hair)
			"turban":
				var t := Color(look.get("turban", "#8a3a4a"))
				for y in range(0, 3):
					for x in range(3, 13):
						if img.get_pixel(x, y).a > 0.0 or (y >= 1 and x >= 4 and x <= 11):
							img.set_pixel(x, y, t if (x + y) % 3 != 0 else t.lightened(0.2))
			"stripes":
				for y in [10, 12]:   # the marinière: white bands across the shirt and coat
					for x in range(3, 13):
						if img.get_pixel(x, y).a > 0.0 and img.get_pixel(x, y) != skin:
							img.set_pixel(x, y, Color(0.95, 0.95, 0.95))
			"bald":
				for y in range(0, 2):   # hair only at the sides now
					for x in range(4, 12):
						if img.get_pixel(x, y).a > 0.0:
							img.set_pixel(x, y, skin)
				for x in range(5, 11):
					img.set_pixel(x, 2, skin)
			"scarf":
				var sc := Color.from_hsv(fmod(coat.h + 0.45, 1.0), 0.55, 0.7)
				for x in range(5, 11):
					img.set_pixel(x, 8, sc if x % 2 == 0 else sc.darkened(0.15))
				img.set_pixel(10, 9, sc)    # the loose end
				img.set_pixel(10, 10, sc.darkened(0.15))
			# Day 219: the silhouette of each era's dresses.
			"bustle":   # 1870s–80s: the skirt gathered out behind
				var bc := coat.darkened(0.12)
				for q in [Vector2i(12, 11), Vector2i(12, 12), Vector2i(13, 12), Vector2i(12, 13), Vector2i(13, 13), Vector2i(12, 14)]:
					img.set_pixelv(q, bc)
			"cloche":   # 1920s: a bell-shaped hat pulled down to the eyebrows
				var hc := Color(look.get("hat", "#5a3a4a"))
				for y in range(0, 4):
					for x in range(4, 12):
						if y == 0 and (x < 5 or x > 10):
							continue
						img.set_pixel(x, y, hc if y < 3 else hc.darkened(0.2))
				img.set_pixel(3, 3, hc.darkened(0.2))
				img.set_pixel(12, 3, hc.darkened(0.2))
			"newlook":  # 1947: Dior's narrow waist and full skirt
				for x in range(3, 13):
					img.set_pixel(x, 13, coat)
					img.set_pixel(x, 14, coat.darkened(0.08))
				img.set_pixel(4, 12, Color(0, 0, 0, 0))
				img.set_pixel(11, 12, Color(0, 0, 0, 0))
			"mini":     # 1971: a short skirt, and legs
				for x in [5, 6, 9, 10]:
					img.set_pixel(x, 14, skin)
				for x in [4, 7, 8, 11]:
					img.set_pixel(x, 14, Color(0, 0, 0, 0))
			"cane":
				for y in range(9, 16):
					img.set_pixel(13, y, Color(0.35, 0.22, 0.12))
				img.set_pixel(12, 9, Color(0.35, 0.22, 0.12))
			"umbrella":
				for y in range(7, 16):
					img.set_pixel(2, y, dark)
				img.set_pixel(1, 15, dark)   # the hook at the bottom, rolled tight
				img.set_pixel(3, 8, dark)
				img.set_pixel(3, 10, dark)


func _outline(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var src: Image = img.duplicate()
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				continue
			var touch := false
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h and src.get_pixel(nx, ny).a > 0.0:
					touch = true
					break
			if touch:
				img.set_pixel(x, y, OUTLINE)


## Tiles ------------------------------------------------------------------------------

var _tile_images := {}   # the same keys as _cache, kept so ground() needn't read them back


func tile(kind: String, pal: Dictionary, variant: int = 0) -> ImageTexture:
	var key := _tile_key(kind, pal, variant)
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind) + variant * 7919
	match kind:
		"street":
			_cobbles(img, Color(pal.get("street", "#6b6560")), rng)
		"pavement":   # day 250: flagstones, where the doors are
			_flags(img, Color(pal.get("street", "#6b6560")), rng, variant)
		"kerb":
			_flags(img, Color(pal.get("street", "#6b6560")), rng, variant)
			_kerb(img, Color(pal.get("street", "#6b6560")))
		"quay":
			_cobbles(img, Color(pal.get("quay", "#9a8f80")), rng)
		"grass":
			_speckle(img, Color(pal.get("grass", "#4f7a3a")), rng, 0.12)
		"water":
			_water(img, Color(pal.get("water", "#3a5a80")), rng, variant)
		"wall":
			_wall(img, Color(pal.get("wall", "#c8b89a")), rng, variant)
		"roof":
			_roof(img, Color(pal.get("roof", "#5a6070")))
		"door":
			_door(img, Color(pal.get("wall", "#c8b89a")), Color(pal.get("door", "#4a2e1e")))
		"awning":
			_awning(img, Color(pal.get("wall", "#c8b89a")), Color(pal.get("accent", "#a03030")))
		"tree":
			_speckle(img, Color(pal.get("grass", "#4f7a3a")), rng, 0.12)
			_tree(img, Color(pal.get("tree", "#2f5a2a")))
		"lamp":
			if variant == 1:   # day 250: on the pavement
				_flags(img, Color(pal.get("street", "#6b6560")), rng, 0)
			else:
				_cobbles(img, Color(pal.get("street", "#6b6560")), rng)
			_lamp(img, Color(pal.get("lamp", "#ffd890")))
		"bench":
			_speckle(img, Color(pal.get("grass", "#4f7a3a")), rng, 0.12)
			_bench(img)
		"floor":
			_floor(img, Color(pal.get("floor", "#7a5a3a")))
		"boards":   # day 176: long floorboards for interiors
			_boards(img, Color(pal.get("boards", "#8a6440")), rng, variant)
		"stage":   # day 176: pale stage boards
			_boards(img, Color(pal.get("stage", "#b08a58")), rng, variant)
		"inner_wall":   # day 176: a plain painted interior wall with a skirting board
			_inner_wall(img, Color(pal.get("inner_wall", "#4a3a3a")))
		"sand":   # day 179: a beach (Cadaqués, La Garoupe, Asnières towpath)
			_speckle(img, Color(pal.get("sand", "#d8c490")), rng, 0.08)
			for i in 3 + variant:
				img.set_pixel(rng.randi_range(1, 14), rng.randi_range(1, 14), Color(0.62, 0.55, 0.42))
		"path":   # v3.2: a country lane of packed earth
			_speckle(img, Color(pal.get("quay", "#9a8f80")).lerp(Color(0.62, 0.5, 0.34), 0.55), rng, 0.1)
		"poppies":   # v3.2: Monet's poppy fields
			_speckle(img, Color(pal.get("grass", "#4f7a3a")).lerp(Color(0.6, 0.62, 0.3), 0.3), rng, 0.14)
			for i in 6 + variant * 2:
				var px := rng.randi_range(1, 14)
				var py := rng.randi_range(1, 14)
				img.set_pixel(px, py, Color(0.86, 0.16, 0.12))
				img.set_pixel(px, py - 1, Color(0.7, 0.1, 0.08))
		"lilies":   # v3.2: Monet's water-lily pond
			_water(img, Color(pal.get("water", "#3a5a80")).lerp(Color(0.25, 0.45, 0.35), 0.45), rng, variant)
			for i in 2 + variant:
				var cx := rng.randi_range(3, 12)
				var cy := rng.randi_range(3, 12)
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						if dx * dx + dy * dy <= 5 and not (dx == 1 and dy == -1):
							img.set_pixel(cx + dx, cy + dy, Color(0.3, 0.55, 0.3))
				img.set_pixel(cx, cy, Color(0.95, 0.75, 0.85) if i % 2 == 0 else Color(0.98, 0.95, 0.9))
		"wheat":   # v3.2: a wheat field on the plateau above Auvers
			_speckle(img, Color(0.82, 0.68, 0.32), rng, 0.18)
			for i in 10:
				var wx := rng.randi_range(0, 15)
				var wy := rng.randi_range(2, 15)
				img.set_pixel(wx, wy, Color(0.92, 0.8, 0.42))
				img.set_pixel(wx, wy - 1, Color(0.7, 0.56, 0.24))
		"rails":   # v3.2: a country railway line across a lane
			_speckle(img, Color(0.5, 0.44, 0.36), rng, 0.1)
			for x in TILE:
				img.set_pixel(x, 4, Color(0.3, 0.3, 0.32))
				img.set_pixel(x, 11, Color(0.3, 0.3, 0.32))
				if x % 4 == 0:
					for y in range(3, 13):
						img.set_pixel(x, y, Color(0.4, 0.3, 0.2))
		"flowers":   # v3.2: a cottage flowerbed
			_speckle(img, Color(pal.get("grass", "#4f7a3a")), rng, 0.12)
			for i in 9:
				img.set_pixel(rng.randi_range(1, 14), rng.randi_range(1, 14), Color.from_hsv(rng.randf(), 0.55, 0.95))
		_:
			img.fill(Color(1, 0, 1))
			img.fill(Color(1, 0, 1))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	_tile_images[key] = img
	return tex


## Day 235: a whole scene's ground as one picture. Drawing it tile by tile took 1,152 draws a
## frame, which a phone feels. "tile_at" gives [kind, variant] for a tile.
func ground(width: int, height: int, pal: Dictionary, tile_at: Callable) -> ImageTexture:
	return ImageTexture.create_from_image(ground_image(width, height, pal, tile_at))


func ground_image(width: int, height: int, pal: Dictionary, tile_at: Callable) -> Image:
	var out := Image.create(width * TILE, height * TILE, false, Image.FORMAT_RGBA8)
	var seen := {}   # working out the cache key means printing the palette, so once per kind
	for y in height:
		for x in width:
			var t: Array = tile_at.call(x, y)
			if not seen.has(t):
				tile(t[0], pal, t[1])
				seen[t] = _tile_images[_tile_key(t[0], pal, t[1])]
			out.blit_rect(seen[t], Rect2i(0, 0, TILE, TILE), Vector2i(x, y) * TILE)
	return out


func _tile_key(kind: String, pal: Dictionary, variant: int) -> String:
	return "tile:%s:%d:%s" % [kind, variant, JSON.stringify(pal)]
func _speckle(img: Image, base: Color, rng: RandomNumberGenerator, amount: float) -> void:
	for y in TILE:
		for x in TILE:
			var c := base
			var r := rng.randf()
			if r < amount:
				c = base.lightened(0.15)
			elif r < amount * 2.0:
				c = base.darkened(0.15)
			img.set_pixel(x, y, c)


func _cobbles(img: Image, base: Color, rng: RandomNumberGenerator) -> void:
	_speckle(img, base, rng, 0.08)
	var mortar := base.darkened(0.3)
	for y in TILE:
		for x in TILE:
			var row := y / 4
			var off := 2 if row % 2 == 1 else 0
			if y % 4 == 3 or (x + off) % 5 == 4:
				img.set_pixel(x, y, mortar)


## Day 250: the pavement in front of the shops: big smooth stones, a little lighter than the road.
func _flags(img: Image, base: Color, rng: RandomNumberGenerator, variant: int) -> void:
	var stone := base.lerp(Color("#a89c8a"), 0.34)
	_speckle(img, stone, rng, 0.03)
	var joint := stone.darkened(0.16)
	for x in TILE:
		img.set_pixel(x, 7, joint)
		img.set_pixel(x, 15, joint)
	for y in 7:
		img.set_pixel([4, 9, 14][variant % 3], y, joint)
		img.set_pixel([12, 1, 6][variant % 3], y + 8, joint)


func _kerb(img: Image, base: Color) -> void:
	var stone := base.lerp(Color("#cfc4b0"), 0.55)
	for x in TILE:
		img.set_pixel(x, 11, base.darkened(0.12))
		img.set_pixel(x, 12, stone.lightened(0.12))
		img.set_pixel(x, 13, stone if x % 8 != 7 else stone.darkened(0.2))
		img.set_pixel(x, 14, stone.darkened(0.12))
		img.set_pixel(x, 15, base.darkened(0.42))      # the gutter


func _water(img: Image, base: Color, rng: RandomNumberGenerator, variant: int) -> void:
	_speckle(img, base, rng, 0.05)
	var hi := base.lightened(0.3)
	for i in 4:
		var y := (i * 4 + variant * 2) % TILE
		var x0 := rng.randi_range(0, 10)
		for x in range(x0, min(x0 + 4, TILE)):
			img.set_pixel(x, y, hi)


func _wall(img: Image, base: Color, rng: RandomNumberGenerator, variant: int) -> void:
	_speckle(img, base, rng, 0.04)
	if variant % 2 == 0:
		# tall Haussmann window with shutters
		var glass := Color(0.25, 0.32, 0.45)
		var frame := base.darkened(0.35)
		for y in range(3, 13):
			for x in range(5, 11):
				var edge := x == 5 or x == 10 or y == 3 or y == 12
				img.set_pixel(x, y, frame if edge else glass)
		for y in range(3, 13):
			img.set_pixel(4, y, Color(0.3, 0.4, 0.3))
			img.set_pixel(11, y, Color(0.3, 0.4, 0.3))
		for x in range(4, 12):
			img.set_pixel(x, 13, Color(0.15, 0.15, 0.18))  # iron balcony rail


func _roof(img: Image, base: Color) -> void:
	for y in TILE:
		for x in TILE:
			var c := base
			if x % 4 == 0:
				c = base.darkened(0.2)
			if y < 2:
				c = base.lightened(0.15)
			img.set_pixel(x, y, c)
	# chimney pot
	for y in range(4, 9):
		for x in range(10, 13):
			img.set_pixel(x, y, Color(0.55, 0.35, 0.28))


func _door(img: Image, wall: Color, door: Color) -> void:
	img.fill(wall)
	for y in range(2, TILE):
		for x in range(3, 13):
			var c := door
			if x == 3 or x == 12 or y == 2:
				c = door.darkened(0.35)
			elif x == 8:
				c = door.darkened(0.2)
			img.set_pixel(x, y, c)
	img.set_pixel(10, 9, Color(0.9, 0.8, 0.3))
	img.set_pixel(6, 9, Color(0.9, 0.8, 0.3))


func _awning(img: Image, wall: Color, accent: Color) -> void:
	img.fill(wall)
	for y in range(0, 8):
		for x in TILE:
			img.set_pixel(x, y, accent if (x / 2) % 2 == 0 else Color(0.95, 0.92, 0.85))
	for x in TILE:
		if x % 2 == 0:
			img.set_pixel(x, 8, accent.darkened(0.2))
	# small café table
	for x in range(5, 11):
		img.set_pixel(x, 12, Color(0.85, 0.85, 0.85))
	img.set_pixel(7, 13, Color(0.2, 0.2, 0.2))
	img.set_pixel(7, 14, Color(0.2, 0.2, 0.2))


func _tree(img: Image, leaf: Color) -> void:
	var trunk := Color(0.35, 0.24, 0.16)
	for y in range(10, 16):
		img.set_pixel(7, y, trunk)
		img.set_pixel(8, y, trunk)
	var center := Vector2(7.5, 6)
	for y in range(0, 12):
		for x in TILE:
			var d := Vector2(x, y).distance_to(center)
			if d < 6.2:
				var c := leaf
				if d > 4.8:
					c = leaf.darkened(0.25)
				elif (x + y) % 5 == 0:
					c = leaf.lightened(0.2)
				img.set_pixel(x, y, c)


func _lamp(img: Image, light: Color) -> void:
	var iron := Color(0.12, 0.13, 0.15)
	for y in range(4, 16):
		img.set_pixel(8, y, iron)
	for y in range(1, 5):
		for x in range(6, 11):
			img.set_pixel(x, y, light if (x > 6 and x < 10 and y > 1) else iron)
	img.set_pixel(7, 15, iron)
	img.set_pixel(9, 15, iron)


func _bench(img: Image) -> void:
	var wood := Color(0.45, 0.3, 0.18)
	var iron := Color(0.15, 0.15, 0.18)
	for x in range(2, 14):
		img.set_pixel(x, 7, wood)
		img.set_pixel(x, 9, wood)
		img.set_pixel(x, 10, wood.darkened(0.2))
	for y in range(10, 14):
		img.set_pixel(3, y, iron)
		img.set_pixel(12, y, iron)


## Day 176: floorboards 4 px wide running across the tile, joints far apart, a little grain.
func _boards(img: Image, base: Color, rng: RandomNumberGenerator, variant: int) -> void:
	for y in TILE:
		var row := y / 4
		var shade := base.darkened(0.06 * ((row + variant) % 3))
		var joint := (row * 7 + variant * 5) % TILE
		for x in TILE:
			var c := shade
			if y % 4 == 3:
				c = base.darkened(0.3)
			elif x == joint:
				c = base.darkened(0.22)
			elif rng.randf() < 0.06:
				c = shade.darkened(0.08)
			img.set_pixel(x, y, c)


## Day 176: a plain interior wall: flat paint, a lighter rail near the top, a dark skirting below.
func _inner_wall(img: Image, base: Color) -> void:
	for y in TILE:
		for x in TILE:
			var c := base
			if y == 3:
				c = base.lightened(0.18)
			elif y >= TILE - 3:
				c = base.darkened(0.35)
			img.set_pixel(x, y, c)


func _floor(img: Image, base: Color) -> void:
	for y in TILE:
		for x in TILE:
			var c := base
			if y % 4 == 0:
				c = base.darkened(0.25)
			elif (x + (y / 4) * 5) % 8 == 0:
				c = base.darkened(0.15)
			img.set_pixel(x, y, c)


## Furniture icons ---------------------------------------------------------------------------
## Legend: w wood  d dark wood  c cloth  p pillow  m metal  k keys  b books (varied)  g glass/ink
const FURNITURE := {
	"bed": [
		"................", "................", "................", "................",
		"................", "dd..............", "dd..............", "ddpppp..........",
		"ddppppcccccccccd", "ddcccccccccccccd", "dddddddddddddddd", "dwwwwwwwwwwwwwwd",
		"d..............d", "d..............d", "................", "................"],
	"easel": [
		".......d........", "......ddd.......", "......d.d.......", ".....cccccc.....",
		".....cgggcc.....", ".....cgcgcc.....", ".....cccccc.....", ".....dddddd.....",
		".....d..d.d.....", "....d...d..d....", "....d...d..d....", "...d....d...d...",
		"...d....d...d...", "..d.....d....d..", "..d...........d.", "................"],
	"desk": [
		"................", "................", "...........m....", "..........mgm...",
		"....gg.....m....", "....g......m....", "dddddddddddddddd", "dwwwwwwwwwwwwwwd",
		"dw.mm.wwddddddwd", "dwwwwwwwd....dwd", "dw.mm.wwd....dwd", "dwwwwwwwd....dwd",
		"dd.....dd....ddd", "dd.....dd....ddd", "dd.....dd....ddd", "................"],
	"piano": [
		"................", "................", "dddddddddddddd..", "dwwwwwwwwwwwwd..",
		"dw..gggg....wd..", "dw..gggg....wd..", "dwwwwwwwwwwwwd..", "dddddddddddddd..",
		"kkkkkkkkkkkkkk..", "kdkdkkdkdkdkkd..", "dwwwwwwwwwwwwd..", "dwwwwwwwwwwwwd..",
		"dd..........dd..", "dd..........dd..", "dd..........dd..", "................"],
	"bookshelf": [
		"dddddddddddddddd", "dbbbcbbgbbbcbbbd", "dbbbcbbgbbbcbbbd", "dbbbcbbgbbbcbbbd",
		"dddddddddddddddd", "dcbbbgbbbcbbgbbd", "dcbbbgbbbcbbgbbd", "dcbbbgbbbcbbgbbd",
		"dddddddddddddddd", "dbgbbbcbbbbgbcbd", "dbgbbbcbbbbgbcbd", "dbgbbbcbbbbgbcbd",
		"dddddddddddddddd", "dd............dd", "dd............dd", "................"],
	"stove": [
		"..........mm....", "..........mm....", "..........mm....", "..........mm....",
		"..mmmmmmmmmmmm..", "..mmmmmmmmmmmm..", "..mddddddddddm..", "..mdggggggggdm..",
		"..mdgcgcgcgcdm..", "..mdggggggggdm..", "..mddddddddddm..", "..mmmmmmmmmmmm..",
		"..m..........m..", "..m..........m..", "................", "................"],
}


func furniture_icon(id: String) -> ImageTexture:
	var key := "furniture:" + id
	if _cache.has(key):
		return _cache[key]
	var rows: Array = FURNITURE.get(id, [])
	var img := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := {
		"w": Color(0.62, 0.42, 0.24), "d": Color(0.36, 0.22, 0.14), "c": Color(0.78, 0.25, 0.25),
		"p": Color(0.95, 0.93, 0.88), "m": Color(0.35, 0.36, 0.4), "k": Color(0.95, 0.95, 0.9),
		"g": Color(0.98, 0.7, 0.25),
	}
	var book_cols := [Color(0.6, 0.2, 0.2), Color(0.2, 0.35, 0.6), Color(0.25, 0.5, 0.3), Color(0.7, 0.6, 0.3)]
	for y in mini(rows.size(), TILE):
		var row: String = rows[y]
		for x in mini(row.length(), TILE):
			var ch := row[x]
			if ch == ".":
				continue
			var c: Color = book_cols[(x + y / 4) % 4] if ch == "b" else pal.get(ch, Color(1, 0, 1))
			img.set_pixel(x, y, c)
	_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex
