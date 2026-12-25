extends RefCounted
## Façades (day 90): whole buildings painted as one picture, so streets don't look tiled.
## A building spec comes from the scene file:
##   {"x", "y", "w", "h" (tiles), "style", "shop", "door" (tile offset of the door), "seed"}
## Styles mix the 1800s and the 1920s on the same street, as the brief asks:
##   haussmann  — cream limestone, zinc mansard with dormers, iron balconies
##   plaster    — old ochre or rose plaster, wooden shutters, clay-tile roof
##   timber     — medieval half-timbering on the old streets
##   atelier    — brick, a huge north-light studio window under the roof
##   deco       — 1920s Art Deco: stepped top, vertical fins, black-and-gold shopfront
##   cafe       — a painted wooden café front with a lettered band
##   cottage    — day 205: a low Breton granite cottage, slate roof, small shuttered windows
## Every colour and proportion is a constant or a parameter here; nothing else draws buildings.

const T := 16
const SKY := Color(0, 0, 0, 0)
const GLASS := Color(0.22, 0.29, 0.40)
const GLASS_LIT := Color(1.0, 0.83, 0.45)
const IRON := Color(0.11, 0.11, 0.13)
const RAIL := Color(0.22, 0.22, 0.25, 0.85)
const ZINC := Color(0.42, 0.47, 0.53)
const CLAY := Color(0.62, 0.33, 0.24)
const STYLE_WALLS := {
	"haussmann": ["#d9cdb2", "#cfc1a2", "#e2d6bd"],
	"plaster": ["#d2a764", "#c98f6e", "#d9b98c", "#b8a07a"],
	"timber": ["#e0d2b4", "#d8c8a0"],
	"atelier": ["#9c5a43", "#a8664a", "#8e4f3c"],
	"deco": ["#e6dccb", "#d7d0c2", "#c9c3b5"],
	"cafe": ["#cfc1a2", "#d9b98c"],
	"cottage": ["#9a9890", "#8e8c86", "#a4a098"],
	"brick": ["#8f4c3c", "#7e6a50"],   # day 239: London and Chicago
	"whitewash": ["#f4efe4", "#efe8d8"],   # day 239: the south: Cadaqués, Pamplona, the Riviera
	"stone": ["#e2d6b8", "#cdbf9f"],   # day 239: the châteaux
}
const SHUTTERS := ["#4f6b4a", "#3f5f7a", "#7a4a3a", "#56704f"]
const SHOPS := {
	"boulangerie": ["PAIN", "#c9a04a"], "librairie": ["LIVRES", "#2f4f3a"], "tabac": ["TABAC", "#8a2424"],
	"fleuriste": ["FLEURS", "#6a3a5a"], "cafe": ["CAFE", "#7a2a1e"], "bistro": ["BISTRO", "#2a3a5a"],
	"galerie": ["GALERIE", "#1e1e22"], "bal": ["BAL", "#4a1e4a"], "horlogerie": ["HEURES", "#3a3020"],
	"gare": ["GARE", "#2a3a6a"], "auberge": ["AUBERGE", "#5a3a1e"], "hotel": ["HOTEL", "#3a4a2a"],
	"dome": ["LE DOME", "#3a2a1e"], "rotonde": ["LA ROTONDE", "#8a2424"], "select": ["LE SELECT", "#2a3a5a"],
	"coupole": ["LA COUPOLE", "#7a2a1e"], "closerie": ["CLOSERIE DES LILAS", "#2f4f3a"], "jockey": ["JOCKEY", "#1e1e22"],
	"academie": ["ACADEMIE", "#3a3020"], "soupe": ["SOUPE A L OIGNON", "#5a2a1e"], "boucherie": ["BOUCHERIE", "#8a2424"],
	"cremerie": ["CREMERIE", "#4a5a7a"], "vins": ["VINS", "#5a1e2a"],
	"atelier": ["", ""], "": ["", ""],
}

static var _cache := {}


## The painted building, cached. `lit` is the share of windows lit (0 by day, about half in the
## evening, a few late at night); `true` means the old evening half. Each window has its own fixed
## draw, so as the share falls the same windows stay lit and the others go dark one by one.
static func building(spec: Dictionary, pal: Dictionary, lit) -> ImageTexture:
	var share: float = (0.45 if lit else 0.0) if lit is bool else float(lit)
	var key := "%s|%s|%.2f|%s|%s" % [JSON.stringify(spec), JSON.stringify(pal), share, Game.era_id if shut(share) else "", "sun" if sunday_rest() else ""]
	if _cache.has(key):
		return _cache[key]
	var w := int(spec.get("w", 4)) * T
	var h := int(spec.get("h", 5)) * T
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(spec.get("seed", int(spec.get("x", 0)) * 131 + int(spec.get("y", 0)) * 17))
	var style: String = spec.get("style", "haussmann")
	var walls: Array = STYLE_WALLS.get(style, STYLE_WALLS["haussmann"])
	var wall := Color(walls[rng.randi() % walls.size()]).lerp(Color(pal.get("wall", "#c8b89a")), 0.15)
	var shutter := Color(SHUTTERS[rng.randi() % SHUTTERS.size()])
	if spec.has("wall"):      # v3.2: a known house's own colours (Monet's pink walls, green shutters)
		wall = Color(spec["wall"])
	if spec.has("shutter"):
		shutter = Color(spec["shutter"])
	var roof_h := 22 if style != "deco" else 12
	if style == "brick":
		roof_h = 9
	elif style == "whitewash":
		roof_h = 10
	# A house with no shop has windows down to the street, in the styles that aren't Parisian.
	var plain: bool = style == "cottage" or (["brick", "whitewash", "stone"].has(style) and String(spec.get("shop", "")) == "")
	var shop_h := 22
	var foot := h - (4 if plain else shop_h)
	_fill(img, 0, roof_h, w, h - roof_h, wall, rng, 0.05)
	match style:
		"haussmann":
			_mansard(img, w, roof_h, rng)
			_floors(img, w, roof_h, h - shop_h, wall, rng, share, 11, 7, 12, true, Color(), false)
			_cornice(img, w, roof_h, wall)
		"plaster":
			_tile_roof(img, w, roof_h, rng)
			_floors(img, w, roof_h, h - shop_h, wall, rng, share, 9, 7, 13, false, shutter, true)
		"timber":
			_tile_roof(img, w, roof_h, rng)
			_timbering(img, w, roof_h, h - shop_h, rng)
			_floors(img, w, roof_h, h - shop_h, wall, rng, share, 8, 6, 14, false, shutter, false)
		"atelier":
			_tile_roof(img, w, roof_h, rng)
			_bricks(img, 0, roof_h, w, h - roof_h - shop_h, wall)
			_studio_window(img, w, roof_h, share, rng)
			_floors(img, w, roof_h + 16, h - shop_h, wall, rng, share, 10, 8, 13, false, Color(), false)
		"deco":
			_deco_top(img, w, roof_h, wall)
			_fins(img, w, roof_h, h - shop_h, wall)
			_floors(img, w, roof_h + 2, h - shop_h, wall, rng, share, 12, 8, 12, false, Color(), false)
		"cottage":   # day 205 (owner's choice for Rozven): granite and slate
			_slate_roof(img, w, roof_h, rng)
			_granite(img, 0, roof_h, w, h - roof_h, wall, rng)
			_floors(img, w, roof_h + 6, h - 4, wall, rng, share, 26, 8, 18, false, shutter, false)   # one row of shuttered windows
		"brick":   # day 239: a flat roof behind a parapet, sash windows, pale sills, chimneys
			_bricks(img, 0, roof_h, w, h - roof_h, wall)
			_rect(img, 0, 3, w, 6, wall.darkened(0.35))
			_rect(img, 0, 3, w, 2, Color(0.78, 0.74, 0.66))
			for cx in range(12, w - 10, 48):
				_rect(img, cx, 0, 8, 4, wall.darkened(0.45))
			_floors(img, w, roof_h, foot, wall, rng, share, 13, 7, 14, false, Color(0, 0, 0, 0), false)
			_sills(img, w, roof_h, foot, 13, 7, 14)
		"whitewash":   # day 239: a low tiled roof and shutters
			_tile_roof(img, w, roof_h, rng)
			_floors(img, w, roof_h, foot, wall, rng, share, 18, 7, 17, false, shutter, false)
		"stone":   # day 239: dressed stone under slate, tall windows
			_slate_roof(img, w, roof_h, rng)
			_floors(img, w, roof_h, foot, wall, rng, share, 18, 8, 20, false, shutter, false)
			_cornice(img, w, roof_h, wall)
		"cafe":
			_mansard(img, w, roof_h, rng)
			_floors(img, w, roof_h, h - shop_h, wall, rng, share, 11, 7, 12, true, Color(), false)
			_cornice(img, w, roof_h, wall)
	if not plain:   # a cottage has no shop row
		_shopfront(img, w, h, shop_h, spec, style, wall, rng, share)
	if spec.has("door"):
		_door(img, int(spec["door"]) * T, h, wall, rng)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


# --- helpers ---------------------------------------------------------------------------

static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(maxi(y, 0), mini(y + h, img.get_height())):
		for xx in range(maxi(x, 0), mini(x + w, img.get_width())):
			img.set_pixel(xx, yy, c)


static func _fill(img: Image, x: int, y: int, w: int, h: int, base: Color, rng: RandomNumberGenerator, amount: float) -> void:
	for yy in range(y, mini(y + h, img.get_height())):
		for xx in range(x, mini(x + w, img.get_width())):
			var r := rng.randf()
			img.set_pixel(xx, yy, base.lightened(0.08) if r < amount else (base.darkened(0.08) if r < amount * 2.0 else base))


static func _mansard(img: Image, w: int, roof_h: int, rng: RandomNumberGenerator) -> void:
	var zinc := ZINC.lerp(Color(0.5, 0.52, 0.58), rng.randf() * 0.5)
	for y in roof_h:
		var inset := int((roof_h - y) * 0.25)
		for x in range(inset, w - inset):
			img.set_pixel(x, y, zinc.darkened(0.12) if x % 4 == 0 else zinc)
	# dormers
	var x := 6 + rng.randi() % 4
	while x < w - 10:
		_rect(img, x, 8, 7, 12, Color(0.85, 0.82, 0.76))
		_rect(img, x + 2, 11, 3, 7, GLASS)
		_rect(img, x - 1, 6, 9, 2, zinc.darkened(0.25))
		x += 16 + rng.randi() % 6
	# chimneys
	for i in 1 + rng.randi() % 2:
		var cx := 4 + rng.randi() % maxi(1, w - 10)
		_rect(img, cx, 0, 4, 6, Color(0.6, 0.38, 0.3))
		_rect(img, cx, 0, 4, 1, Color(0.35, 0.25, 0.2))


static func _tile_roof(img: Image, w: int, roof_h: int, rng: RandomNumberGenerator) -> void:
	var clay := CLAY.lerp(Color(0.5, 0.3, 0.25), rng.randf() * 0.6)
	for y in roof_h:
		for x in w:
			var c := clay
			if y % 3 == 2:
				c = clay.darkened(0.25)
			elif (x + (y / 3) * 2) % 5 == 0:
				c = clay.darkened(0.12)
			img.set_pixel(x, y, c)
	_rect(img, 0, roof_h - 1, w, 1, Color(0.2, 0.15, 0.12))
	var cx := 3 + rng.randi() % maxi(1, w - 8)
	_rect(img, cx, 1, 3, 5, Color(0.55, 0.38, 0.3))


static func _cornice(img: Image, w: int, y: int, wall: Color) -> void:
	_rect(img, 0, y, w, 2, wall.lightened(0.15))
	_rect(img, 0, y + 2, w, 1, wall.darkened(0.25))


## Rows of windows between y0 and y1. Spacing and size vary by style.
static func _floors(img: Image, w: int, y0: int, y1: int, wall: Color, rng: RandomNumberGenerator, lit: float,
		pitch: int, win_w: int, floor_h: int, balcony: bool, shutter: Color, crooked: bool) -> void:
	var y := y0 + 3
	while y + floor_h - 2 <= y1:
		var x := (w % pitch) / 2 + (pitch - win_w) / 2
		while x + win_w <= w - 1:
			var jitter := (rng.randi() % 3 - 1) if crooked else 0
			var glow := rng.randf() < lit   # always drawn, so each window keeps its own place in the evening
			var wy := y + jitter
			var wh := floor_h - 5
			_rect(img, x - 1, wy - 1, win_w + 2, wh + 2, wall.darkened(0.3))
			_rect(img, x, wy, win_w, wh, GLASS_LIT if glow else GLASS)
			_rect(img, x + win_w / 2, wy, 1, wh, wall.darkened(0.35))   # glazing bar
			if glow:
				_rect(img, x, wy + wh - 2, win_w, 2, GLASS_LIT.darkened(0.15))
			if shutter.a > 0.0:
				_rect(img, x - 3, wy, 2, wh, shutter)
				_rect(img, x + win_w + 1, wy, 2, wh, shutter)
			if balcony:   # a light wrought-iron rail: one bar and alternate balusters
				_rect(img, x - 1, wy + wh, win_w + 2, 1, RAIL)
				for bx in range(x - 1, x + win_w + 1, 2):
					img.set_pixel(clampi(bx, 0, w - 1), wy + wh + 1, RAIL)
			x += pitch
		y += floor_h


## Day 239: a pale stone sill under each sash window (the same spacing as _floors).
static func _sills(img: Image, w: int, y0: int, y1: int, pitch: int, win_w: int, floor_h: int) -> void:
	var y := y0 + 3
	while y + floor_h - 2 <= y1:
		var x := (w % pitch) / 2 + (pitch - win_w) / 2
		while x + win_w <= w - 1:
			_rect(img, x - 1, y + floor_h - 5, win_w + 2, 1, Color(0.8, 0.76, 0.68))
			x += pitch
		y += floor_h


static func _timbering(img: Image, w: int, y0: int, y1: int, rng: RandomNumberGenerator) -> void:
	var beam := Color(0.32, 0.2, 0.13)
	for y in range(y0, y1, 14):
		_rect(img, 0, y, w, 2, beam)
	for x in range(0, w, 12):
		_rect(img, x, y0, 2, y1 - y0, beam)
		for i in 10:
			var dy := y0 + 2 + i
			if dy < y1:
				img.set_pixel(clampi(x + 2 + i, 0, w - 1), dy, beam)


static func _bricks(img: Image, x0: int, y0: int, w: int, h: int, base: Color) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			var row := (y - y0) / 3
			if (y - y0) % 3 == 2 or (x + (3 if row % 2 else 0)) % 7 == 6:
				img.set_pixel(x, y, base.darkened(0.25))


## Day 205: rough granite blocks of uneven size, the Breton way.
static func _granite(img: Image, x0: int, y0: int, w: int, h: int, base: Color, rng: RandomNumberGenerator) -> void:
	var y := y0
	while y < y0 + h:
		var bh := 4 + rng.randi() % 3
		var x := x0 - rng.randi() % 6
		while x < x0 + w:
			var bw := 6 + rng.randi() % 7
			var c := base.lerp(Color(0.62, 0.6, 0.55), rng.randf() * 0.4).darkened(rng.randf() * 0.12)
			_rect(img, x, y, bw - 1, bh - 1, c)
			_rect(img, x + bw - 1, y, 1, bh, base.darkened(0.35))
			x += bw
		_rect(img, x0, y + bh - 1, w, 1, base.darkened(0.35))
		y += bh


## Day 205: a steep slate roof, blue-grey, with one granite chimney at the gable.
static func _slate_roof(img: Image, w: int, roof_h: int, rng: RandomNumberGenerator) -> void:
	var slate := Color(0.27, 0.3, 0.36).lerp(Color(0.32, 0.34, 0.4), rng.randf())
	for y in roof_h:
		for x in w:
			var c := slate
			if y % 3 == 2:
				c = slate.darkened(0.25)
			elif (x + (y / 3) * 3) % 6 == 0:
				c = slate.darkened(0.15)
			img.set_pixel(x, y, c)
	_rect(img, 3, 0, 6, roof_h - 4, Color(0.55, 0.54, 0.5))
	_rect(img, 3, 0, 6, 2, Color(0.35, 0.34, 0.32))


static func _studio_window(img: Image, w: int, y: int, lit: float, rng: RandomNumberGenerator) -> void:
	var x0 := 4
	var ww := w - 8
	_rect(img, x0 - 1, y + 1, ww + 2, 13, IRON)
	var glow := rng.randf() < minf(1.0, lit * 1.5)   # painters work late
	for x in range(x0, x0 + ww):
		for yy in range(y + 2, y + 13):
			var bar := (x - x0) % 5 == 4 or (yy - y - 2) % 5 == 4
			img.set_pixel(x, yy, IRON if bar else (GLASS_LIT if glow else GLASS.lightened(0.1)))


static func _deco_top(img: Image, w: int, h: int, wall: Color) -> void:
	# stepped Art Deco parapet against the sky
	var steps := [0, 3, 6]
	for i in steps.size():
		var inset: int = steps[i] * 2
		_rect(img, inset, steps[i], w - inset * 2, h - steps[i], wall.lightened(0.05))
	_rect(img, 0, h - 2, w, 2, Color(0.75, 0.62, 0.3))   # gilt band


static func _fins(img: Image, w: int, y0: int, y1: int, wall: Color) -> void:
	for x in range(3, w - 2, 10):
		_rect(img, x, y0, 2, y1 - y0, wall.darkened(0.12))


## Day 212: late at night the shops are shut: wooden panels over the windows in the 19th
## century, rolled-down iron shutters from the 1900s. Cafés, bistros and dance halls stay open.
const CLOSING := ["boulangerie", "librairie", "tabac", "fleuriste", "galerie", "horlogerie", "boucherie", "cremerie", "vins"]


## Day 212: from the law of 1906 on the weekly day of rest, the bookshops, galleries and
## watchmakers keep their shutters down all Sunday. Bakers, florists, butchers and tabacs still
## open, as they did.
const SUNDAY_SHUT := ["librairie", "galerie", "horlogerie"]


static func sunday_rest() -> bool:
	return (Game.day - 1) % 7 == 6 and int(Game.era_id) >= 1906


static func shut(share: float) -> bool:
	return share > 0.0 and share <= 0.15


static func iron_shutters(era: String) -> bool:
	return int(era) >= 1900


static func _shutter_over(img: Image, x: int, y: int, w: int, h: int, era: String) -> void:
	if iron_shutters(era):
		_rect(img, x, y, w, h, Color(0.42, 0.44, 0.46))
		for yy in range(y, y + h, 2):
			_rect(img, x, yy, w, 1, Color(0.33, 0.35, 0.37))   # the ribs of the rolled iron
		_rect(img, x, y + h - 1, w, 1, Color(0.2, 0.2, 0.22))
	else:
		var board := Color(0.28, 0.32, 0.22)
		_rect(img, x, y, w, h, board)
		for xx in range(x + 2, x + w, 3):
			_rect(img, xx, y, 1, h, board.darkened(0.3))      # boards put up for the night
		_rect(img, x, y + h / 2, w, 1, Color(0.55, 0.45, 0.25))  # the iron bar across


static func _shopfront(img: Image, w: int, h: int, shop_h: int, spec: Dictionary, style: String, wall: Color, rng: RandomNumberGenerator, lit: float) -> void:
	var shop: String = spec.get("shop", "")
	var y := h - shop_h
	var info: Array = SHOPS.get(shop, ["", ""])
	var paint := Color(info[1]) if String(info[1]) != "" else wall.darkened(0.2)
	if style == "deco":
		paint = Color(0.08, 0.08, 0.09)
	_rect(img, 0, y, w, shop_h, paint)
	_rect(img, 0, y, w, 7, paint.darkened(0.25))       # sign band
	if style == "deco":
		_rect(img, 0, y + 6, w, 1, Color(0.8, 0.66, 0.3))
	if String(info[0]) != "":
		var txt: String = info[0]
		var tw := txt.length() * 4 - 1
		_text(img, (w - tw) / 2, y + 1, txt, Color(0.95, 0.85, 0.5) if style != "deco" else Color(0.85, 0.72, 0.35))
	# display windows
	var glow := lit >= 0.3 and String(info[0]) != ""   # shops stay lit in the evening, dark late
	var x := 3
	while x + 10 <= w - 3:
		_rect(img, x, y + 9, 10, shop_h - 11, GLASS_LIT.darkened(0.1) if glow else GLASS.lightened(0.05))
		_display(img, x, y + 9, 10, shop_h - 11, shop, rng)
		_rect(img, x + 4, y + 9, 1, shop_h - 11, paint.darkened(0.3))
		if (shut(lit) and CLOSING.has(shop)) or (sunday_rest() and SUNDAY_SHUT.has(shop)):
			_shutter_over(img, x, y + 9, 10, shop_h - 11, Game.era_id)
		x += 14
	# Day 209: a striped awning over the food shops and cafés, and the tabac's red "carotte".
	if ["boulangerie", "fleuriste", "cremerie", "boucherie", "vins", "bistro"].has(shop):
		for ax in range(0, w):
			_rect(img, ax, y + 7, 1, 2, paint.lightened(0.35) if (ax / 3) % 2 == 0 else Color(0.95, 0.92, 0.85))
	if shop == "tabac":
		var cx := w - 6
		for i in 4:
			_rect(img, cx - i, y - 8 + i, 1 + i * 2, 1, Color(0.8, 0.12, 0.1))
			_rect(img, cx - i, y - 1 - i, 1 + i * 2, 1, Color(0.8, 0.12, 0.1))
	_rect(img, 0, h - 1, w, 1, Color(0.15, 0.12, 0.1))


## Day 209: what sits in a shop's window: loaves, book spines, flowers, cheeses, bottles,
## a clock face, a framed picture. Drawn small, low in the glass, from the shop's kind.
static func _display(img: Image, x: int, y: int, w: int, h: int, shop: String, rng: RandomNumberGenerator) -> void:
	var base := y + h - 4
	match shop:
		"boulangerie":
			for i in 2:
				_rect(img, x + 1 + i * 5, base, 4, 2, Color(0.82, 0.6, 0.28))
				_rect(img, x + 2 + i * 5, base - 1, 2, 1, Color(0.9, 0.72, 0.38))
			_rect(img, x + 1, base + 2, 8, 1, Color(0.6, 0.45, 0.25))
		"librairie":
			for i in 8:
				var c: Color = [Color(0.5, 0.15, 0.15), Color(0.2, 0.3, 0.5), Color(0.75, 0.65, 0.35), Color(0.2, 0.4, 0.25)][rng.randi() % 4]
				_rect(img, x + 1 + i, base - rng.randi_range(0, 2), 1, 4, c)
		"fleuriste":
			for i in 6:
				var c: Color = [Color(0.9, 0.3, 0.35), Color(0.95, 0.85, 0.3), Color(0.95, 0.95, 0.95), Color(0.6, 0.35, 0.75)][rng.randi() % 4]
				img.set_pixel(x + 1 + rng.randi_range(0, 7), base - rng.randi_range(0, 2), c)
			_rect(img, x + 1, base + 1, 8, 2, Color(0.3, 0.5, 0.25))
		"cremerie":
			for i in 2:
				_rect(img, x + 1 + i * 5, base, 4, 3, Color(0.95, 0.85, 0.45))
				img.set_pixel(x + 2 + i * 5, base + 1, Color(0.85, 0.7, 0.3))
		"vins", "bistro":
			for i in 4:
				_rect(img, x + 1 + i * 2, base - 2, 1, 5, Color(0.25, 0.35, 0.2) if i % 2 == 0 else Color(0.4, 0.1, 0.15))
				img.set_pixel(x + 1 + i * 2, base - 3, Color(0.3, 0.25, 0.2))
		"boucherie":
			_rect(img, x + 1, y + 2, 8, 1, Color(0.6, 0.6, 0.62))
			for i in 3:
				_rect(img, x + 2 + i * 3, y + 3, 2, 3, Color(0.75, 0.3, 0.3))
		"horlogerie":
			_rect(img, x + 3, base - 4, 5, 5, Color(0.95, 0.92, 0.82))
			img.set_pixel(x + 5, base - 3, Color(0.1, 0.1, 0.1))
			img.set_pixel(x + 5, base - 2, Color(0.1, 0.1, 0.1))
			img.set_pixel(x + 6, base - 2, Color(0.1, 0.1, 0.1))
		"galerie":
			_rect(img, x + 2, base - 5, 6, 5, Color(0.75, 0.6, 0.3))
			_rect(img, x + 3, base - 4, 4, 3, [Color(0.3, 0.45, 0.7), Color(0.75, 0.45, 0.3), Color(0.4, 0.6, 0.35)][rng.randi() % 3])
		"tabac":
			_rect(img, x + 1, base, 8, 2, Color(0.75, 0.6, 0.4))
			for i in 3:
				_rect(img, x + 2 + i * 2, base - 2, 1, 2, Color(0.9, 0.88, 0.82))
		"cafe", "dome", "rotonde", "select", "coupole", "closerie", "soupe":
			# Lace half-curtains on a brass rod.
			_rect(img, x, y + h / 2, w, 1, Color(0.8, 0.65, 0.3))
			for i in range(0, w, 2):
				_rect(img, x + i, y + h / 2 + 1, 1, h / 2 - 1, Color(0.95, 0.93, 0.88, 0.85))


static func _door(img: Image, x0: int, h: int, wall: Color, rng: RandomNumberGenerator) -> void:
	var wood := Color(0.28, 0.17, 0.11).lerp(Color(0.2, 0.25, 0.3), rng.randf() * 0.5)
	_rect(img, x0 + 3, h - 15, 10, 15, wood)
	_rect(img, x0 + 2, h - 16, 12, 1, wood.darkened(0.4))
	_rect(img, x0 + 7, h - 15, 1, 15, wood.darkened(0.3))
	img.set_pixel(x0 + 6, h - 7, Color(0.9, 0.78, 0.3))
	img.set_pixel(x0 + 9, h - 7, Color(0.9, 0.78, 0.3))


# --- a 3×5 pixel alphabet for shop signs ------------------------------------------------
const GLYPHS := {
	"A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
	"E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
	"I": "111010010010111", "L": "100100100100111", "N": "110101101101101", "O": "010101101101010",
	"P": "110101110100100", "R": "110101110101101", "S": "011100010001110", "T": "111010010010010",
	"U": "101101101101111", "V": "101101101101010", "X": "101101010101101", " ": "000000000000000",
	"M": "101111111101101", "K": "101101110101101", "J": "001001001101010", "Y": "101101010010010",
	"W": "101101111111101", "Z": "111001010100111", "Q": "010101101110011",
}


static func _text(img: Image, x0: int, y0: int, text: String, c: Color) -> void:
	for i in text.length():
		var g: String = GLYPHS.get(text[i], GLYPHS[" "])
		for p in 15:
			if g[p] == "1":
				var px := x0 + i * 4 + p % 3
				var py := y0 + p / 3
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					img.set_pixel(px, py, c)


## Day 210: the share of windows lit at a given minute. Lamps go on from six, most of the street
## is lit after supper, then the windows go out one by one; a few early risers before dawn.
static func window_share(minute: int) -> float:
	var h := float(minute) / 60.0
	if h < 1.0:
		return 0.15
	if h < 5.0:
		return 0.05
	if h < 6.5:
		return 0.12
	if h < 18.0:
		return 0.0
	if h < 19.0:
		return 0.25
	if h < 22.0:
		return 0.5
	if h < 23.0:
		return 0.35
	return 0.22
