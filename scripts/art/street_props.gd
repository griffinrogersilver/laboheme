extends RefCounted
## Day 122: street furniture and traffic, era by era. Props.gd hands any kind it doesn't
## know to this file, so these pictures never touch the older ones.
## Each kind is one painter; "variant" picks the era's version where the look changed
## (poster hoardings, motor cars, the Eiffel Tower).

const T := 16
const SIZES := {
	"wallace_fountain": Vector2i(1, 2),
	"kiosk": Vector2i(2, 2),
	"vespasienne": Vector2i(1, 2),
	"metro_entrance": Vector2i(2, 2),
	"poster_wall": Vector2i(3, 2),
	"fiacre": Vector2i(3, 2),
	"horse_omnibus": Vector2i(3, 2),
	"motorcar": Vector2i(2, 1),
	"eiffel": Vector2i(3, 6),
	"war_memorial": Vector2i(2, 2),
	"pavilion": Vector2i(8, 5),
	"cart": Vector2i(2, 1),
	"crates": Vector2i(2, 1),
	"hoarding": Vector2i(6, 2),
	"crane": Vector2i(3, 6),
	"statue": Vector2i(1, 2),
	"pantheon": Vector2i(6, 6),
	"sacre_coeur": Vector2i(6, 6),
	"house_number": Vector2i(1, 1),
	"memorial_plaque": Vector2i(1, 1),   # day 210: the plaques of August 1944
	"bicycle": Vector2i(1, 1),   # day 210: riders on the road (painted facing left, like the cars)
	"triporteur": Vector2i(2, 1),
	"autobus": Vector2i(3, 2),   # day 220: the green-and-cream Paris bus with its open back platform
	"scooter": Vector2i(1, 1),
	# day 210: furniture for the walk-in interiors (academy, Drouot, printing works, backstage, hospital)
	"bed": Vector2i(1, 2),
	"chair_row": Vector2i(4, 1),
	"rostrum": Vector2i(2, 2),
	"picture_stack": Vector2i(2, 2),
	"press": Vector2i(3, 2),
	"type_case": Vector2i(2, 2),
	"paper_stack": Vector2i(1, 1),
	"desk": Vector2i(2, 1),
	"dressing_table": Vector2i(2, 2),
	"costume_rack": Vector2i(3, 2),
	"piano": Vector2i(2, 2),
	"model_stand": Vector2i(2, 2),
	"stove": Vector2i(1, 2),
	"pew": Vector2i(3, 1),
	"bullet_scars": Vector2i(2, 1),
	"tuileries_ruin": Vector2i(5, 3),   # day 210: the palace burnt in May 1871, cleared in 1883
}

const GREEN := Color(0.16, 0.30, 0.22)
const GREEN_HI := Color(0.30, 0.48, 0.34)
const IRON := Color(0.11, 0.11, 0.13)
const PAPER := Color(0.90, 0.86, 0.74)
const STONE := Color(0.76, 0.72, 0.62)


static func has(kind: String) -> bool:
	return SIZES.has(kind)


static func paint(kind: String, img: Image, rng: RandomNumberGenerator, variant: int) -> void:
	match kind:
		"wallace_fountain": _wallace(img)
		"kiosk": _kiosk(img, rng)
		"vespasienne": _vespasienne(img, rng)
		"metro_entrance": _metro(img)
		"poster_wall": _poster_wall(img, rng, variant)
		"fiacre": _fiacre(img, variant)
		"horse_omnibus": _omnibus(img, variant)
		"motorcar": _motorcar(img, variant)
		"eiffel": _eiffel(img, variant)
		"war_memorial": _war_memorial(img, variant)
		"pavilion": _pavilion(img, variant)
		"cart": _cart(img, rng)
		"crates": _crates(img, rng)
		"hoarding": _hoarding(img, rng)
		"crane": _crane(img)
		"statue": _statue(img)
		"pantheon": _pantheon(img)
		"sacre_coeur": _sacre_coeur(img)
		"house_number": _house_number(img)
		"memorial_plaque": _memorial_plaque(img)
		"bicycle": _bicycle(img, rng, variant)
		"triporteur": _triporteur(img, rng)
		"autobus": _autobus(img, variant)
		"scooter": _scooter(img, rng)
		"bed": _bed(img)
		"chair_row": _chair_row(img)
		"rostrum": _rostrum(img)
		"picture_stack": _picture_stack(img, rng)
		"press": _press(img)
		"type_case": _type_case(img, rng)
		"paper_stack": _paper_stack(img)
		"desk": _desk(img, rng)
		"dressing_table": _dressing_table(img)
		"costume_rack": _costume_rack(img, rng)
		"piano": _piano(img)
		"model_stand": _model_stand(img)
		"stove": _stove(img)
		"pew": _pew(img)
		"bullet_scars": _bullet_scars(img, rng)
		"tuileries_ruin": _tuileries_ruin(img, rng)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(maxi(y, 0), mini(y + h, img.get_height())):
		for xx in range(maxi(x, 0), mini(x + w, img.get_width())):
			img.set_pixel(xx, yy, c)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


## A Wallace fountain: four caryatids under a little iron dome, water falling in the middle.
static func _wallace(img: Image) -> void:
	_rect(img, 7, 0, 2, 3, GREEN)
	_rect(img, 4, 3, 8, 2, GREEN)
	_rect(img, 3, 5, 10, 2, GREEN.darkened(0.2))
	for x in [4, 7, 10]:
		_rect(img, x, 7, 2, 13, GREEN_HI)          # the caryatids
		_rect(img, x, 9, 2, 1, GREEN)
	for y in range(8, 22, 2):
		_px(img, 8, y, Color(0.6, 0.8, 0.95))      # the falling water
	_rect(img, 3, 20, 10, 3, GREEN)
	_rect(img, 5, 23, 6, 5, GREEN.darkened(0.15))
	_rect(img, 2, 28, 12, 3, GREEN.darkened(0.3))
	_rect(img, 2, 31, 12, 1, GREEN.darkened(0.55))


## A Davioud newspaper kiosk: onion dome, frieze, papers pegged up at the window.
static func _kiosk(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 15, 0, 2, 2, GREEN.darkened(0.3))
	_rect(img, 12, 2, 8, 2, GREEN)
	_rect(img, 8, 4, 16, 2, GREEN)
	_rect(img, 4, 6, 24, 3, GREEN.darkened(0.15))
	_rect(img, 3, 9, 26, 2, Color(0.72, 0.62, 0.32))   # the frieze
	_rect(img, 4, 11, 24, 17, GREEN)
	_rect(img, 9, 13, 14, 9, Color(0.18, 0.15, 0.12))  # the window
	for i in 5:
		_rect(img, 10 + i * 3 - (i / 3) * 9, 14 + (i / 3) * 4, 2, 3, PAPER.darkened(rng.randf() * 0.15))
	_rect(img, 5, 13, 3, 10, Color.from_hsv(rng.randf(), 0.6, 0.75))
	_rect(img, 24, 13, 3, 10, Color.from_hsv(rng.randf(), 0.6, 0.75))
	_rect(img, 3, 28, 26, 3, GREEN.darkened(0.3))
	_rect(img, 3, 31, 26, 1, GREEN.darkened(0.55))


## A vespasienne: a round iron screen on legs, a little roof, a lamp on top.
static func _vespasienne(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 7, 0, 2, 3, Color(1.0, 0.85, 0.5))
	_rect(img, 3, 3, 10, 2, GREEN.darkened(0.2))
	_rect(img, 2, 5, 12, 2, GREEN)
	_rect(img, 3, 7, 10, 17, GREEN)
	for y in range(9, 22, 4):
		_rect(img, 4, y, 8, 2, Color.from_hsv(rng.randf(), 0.4, 0.7))   # peeling bills
	_rect(img, 3, 24, 1, 6, GREEN.darkened(0.3))
	_rect(img, 12, 24, 1, 6, GREEN.darkened(0.3))
	_rect(img, 6, 26, 4, 4, Color(0.25, 0.22, 0.2))   # feet behind the screen
	_rect(img, 2, 30, 12, 2, GREEN.darkened(0.45))


## A Guimard entrance: green railings round the stair, two stalks with orange lamps,
## the METROPOLITAIN sign between them.
static func _metro(img: Image) -> void:
	_rect(img, 4, 14, 24, 16, Color(0.14, 0.13, 0.13))        # the stairwell
	for i in 5:
		_rect(img, 6, 16 + i * 3, 20, 1, Color(0.4, 0.38, 0.36))
	for x in range(3, 29, 3):
		_rect(img, x, 12, 1, 18, GREEN)                          # railings
	_rect(img, 3, 12, 26, 2, GREEN_HI)
	_rect(img, 3, 29, 26, 2, GREEN)
	for x in [2, 28]:
		_rect(img, x, 2, 2, 12, GREEN)
		_rect(img, x - 1, 0, 4, 3, Color(0.95, 0.45, 0.2))      # the lamps
	_rect(img, 5, 3, 22, 5, GREEN.darkened(0.25))
	for i in 9:
		_rect(img, 6 + i * 2 + (1 if i > 4 else 0), 5, 1, 2, Color(0.95, 0.82, 0.4))   # METROPOLITAIN


## Hoardings, one per era:
## 0 the 1870s (loan bills, cafés-concerts), 1 Chéret's colour posters (1887),
## 2 1925 (the Arts Déco exhibition over a torn 1916 war-loan poster),
## 3 1929 (Cassandre-style geometry), 4 1947 (torn layers, ration notices), 5 1971 (pop colour).
static func _poster_wall(img: Image, rng: RandomNumberGenerator, variant: int) -> void:
	_rect(img, 0, 2, 48, 28, Color(0.58, 0.50, 0.40))
	_rect(img, 0, 30, 48, 2, Color(0.35, 0.30, 0.24))
	match variant:
		0:
			for i in 4:
				var x := 2 + i * 11
				_rect(img, x, 5, 10, 20, PAPER.darkened(0.05 * i))
				_rect(img, x + 1, 7, 8, 2, Color(0.15, 0.2, 0.45))
				for l in 5:
					_rect(img, x + 2, 11 + l * 3, 6 - (l % 2) * 2, 1, Color(0.2, 0.2, 0.2))
		1:
			for i in 3:
				var x := 2 + i * 15
				var bg: Color = [Color(0.95, 0.78, 0.25), Color(0.25, 0.45, 0.75), Color(0.92, 0.55, 0.25)][i]
				_rect(img, x, 4, 14, 24, bg)
				_rect(img, x + 5, 8, 4, 4, Color(0.95, 0.85, 0.75))         # a face
				_rect(img, x + 3, 12, 8, 9, Color(0.85, 0.15, 0.2))         # a skirt in motion
				_rect(img, x + 2, 19, 3, 3, Color(0.85, 0.15, 0.2))
				_rect(img, x + 2, 5, 10, 2, Color(0.15, 0.1, 0.1))
		2:
			_rect(img, 2, 6, 14, 22, Color(0.62, 0.56, 0.48))             # the faded war-loan poster
			_rect(img, 4, 10, 8, 10, Color(0.45, 0.42, 0.38))
			_rect(img, 3, 7, 10, 2, Color(0.5, 0.3, 0.28))
			for k in 6:
				_px(img, 13 + k % 3, 18 + k, Color(0.58, 0.50, 0.40))         # torn edge
			_rect(img, 17, 4, 14, 24, Color(0.12, 0.12, 0.14))
			_rect(img, 19, 7, 10, 10, Color(0.85, 0.7, 0.35))              # a sunburst
			_rect(img, 22, 17, 4, 8, Color(0.85, 0.7, 0.35))
			_rect(img, 32, 4, 14, 24, Color(0.88, 0.84, 0.76))
			_rect(img, 34, 7, 10, 3, Color(0.2, 0.2, 0.25))
			_rect(img, 36, 12, 6, 12, Color(0.65, 0.2, 0.2))
		3:
			_rect(img, 2, 4, 22, 24, Color(0.15, 0.2, 0.35))
			for k in 8:
				_rect(img, 4 + k * 2, 24 - k * 2, 3, 2 + k * 2, Color(0.75, 0.75, 0.8))   # a train in perspective
			_rect(img, 3, 5, 20, 2, Color(0.9, 0.85, 0.3))
			_rect(img, 26, 4, 20, 24, Color(0.9, 0.88, 0.82))
			_rect(img, 29, 8, 14, 14, Color(0.1, 0.1, 0.1))
			_rect(img, 31, 10, 10, 10, Color(0.85, 0.85, 0.85))            # a cinema screen
			_rect(img, 28, 24, 16, 2, Color(0.75, 0.15, 0.15))
		4:
			for i in 6:
				var x := 1 + i * 8 - rng.randi_range(0, 2)
				_rect(img, x, 4 + rng.randi_range(0, 4), 9, 20, PAPER.darkened(0.1 + rng.randf() * 0.2))
			_rect(img, 4, 7, 8, 3, Color(0.2, 0.25, 0.55))
			_rect(img, 12, 7, 6, 3, Color(0.85, 0.85, 0.85))
			_rect(img, 18, 7, 6, 3, Color(0.75, 0.15, 0.15))             # a tricolour scrap
			_rect(img, 28, 12, 12, 12, Color(0.2, 0.2, 0.2))
			for l in 4:
				_rect(img, 30, 14 + l * 2, 8, 1, PAPER)                     # a ration notice
		5:
			var cols := [Color(0.95, 0.35, 0.55), Color(0.3, 0.75, 0.55), Color(0.98, 0.8, 0.2), Color(0.45, 0.35, 0.85)]
			for i in 4:
				var x := 2 + i * 11
				_rect(img, x, 4, 10, 24, cols[i])
				_rect(img, x + 2, 8, 6, 6, cols[(i + 2) % 4])
				_rect(img, x + 3, 9, 4, 4, cols[(i + 1) % 4])
				_rect(img, x + 1, 22, 8, 3, Color(0.1, 0.1, 0.1))


static func _horse(img: Image, x: int, y: int, coat: Color) -> void:
	_rect(img, x + 2, y + 4, 11, 6, coat)          # body
	_rect(img, x, y, 4, 6, coat)                   # neck and head
	_rect(img, x - 1, y + 1, 2, 3, coat.darkened(0.2))
	_rect(img, x + 1, y - 1, 2, 2, coat.darkened(0.4))   # mane
	for lx in [3, 5, 10, 12]:
		_rect(img, x + lx, y + 10, 1, 5, coat.darkened(0.25))
	_rect(img, x + 13, y + 5, 2, 4, coat.darkened(0.4))  # tail


static func _wheel(img: Image, cx: int, cy: int, r: int, c: Color, spoke: Color) -> void:
	for a in 24:
		var ang := a * TAU / 24.0
		_px(img, cx + roundi(cos(ang) * r), cy + roundi(sin(ang) * r), c)
	for a in 4:
		var ang := a * PI / 4.0
		for k in range(1, r):
			_px(img, cx + roundi(cos(ang) * k), cy + roundi(sin(ang) * k), spoke)
			_px(img, cx - roundi(cos(ang) * k), cy - roundi(sin(ang) * k), spoke)


## A fiacre: a horse, a closed black cab and a coachman in a top hat.
static func _fiacre(img: Image, variant: int) -> void:
	_horse(img, 1, 13, Color(0.45, 0.3, 0.2) if variant == 0 else Color(0.25, 0.22, 0.2))
	_rect(img, 15, 18, 6, 1, Color(0.3, 0.25, 0.2))       # shafts
	_rect(img, 20, 8, 22, 15, Color(0.12, 0.12, 0.14))
	_rect(img, 30, 11, 8, 6, Color(0.35, 0.45, 0.55))     # window
	_rect(img, 20, 8, 22, 2, Color(0.25, 0.25, 0.28))
	_rect(img, 18, 7, 5, 4, Color(0.15, 0.15, 0.2))       # the coachman
	_rect(img, 19, 3, 3, 4, Color(0.1, 0.1, 0.1))         # his hat
	_rect(img, 19, 6, 3, 1, Color(0.85, 0.7, 0.6))
	_wheel(img, 25, 25, 5, Color(0.1, 0.1, 0.1), Color(0.75, 0.6, 0.2))
	_wheel(img, 38, 25, 6, Color(0.1, 0.1, 0.1), Color(0.75, 0.6, 0.2))


## A horse omnibus: two horses and a long box with the cheap seats on the roof.
static func _omnibus(img: Image, variant: int) -> void:
	var body: Color = [Color(0.62, 0.45, 0.2), Color(0.55, 0.2, 0.2), Color(0.25, 0.35, 0.5)][variant % 3]
	_horse(img, 0, 15, Color(0.85, 0.82, 0.78))
	_horse(img, 3, 14, Color(0.6, 0.55, 0.5))
	_rect(img, 17, 10, 30, 14, body)
	for i in 5:
		_rect(img, 19 + i * 6, 13, 4, 5, Color(0.35, 0.45, 0.55))
	_rect(img, 17, 7, 30, 3, body.darkened(0.3))               # the impériale
	for i in 6:
		_rect(img, 19 + i * 5, 3, 3, 4, Color.from_hsv(0.08 * i, 0.3, 0.4))   # passengers on top
	_rect(img, 17, 20, 30, 2, Color(0.85, 0.8, 0.6))           # the route board
	_wheel(img, 22, 26, 5, Color(0.1, 0.1, 0.1), body.darkened(0.2))
	_wheel(img, 40, 26, 5, Color(0.1, 0.1, 0.1), body.darkened(0.2))


## Day 220: the Paris bus, green below and cream above, with the open platform at the back where
## you could ride in the fresh air: 0 the 1920s Schneider, 1 the 1947 Renault TN, 2 the 1971
## Saviem, squarer and with bigger windows.
static func _autobus(img: Image, variant: int) -> void:
	var green := Color(0.18, 0.38, 0.28)
	var cream := Color(0.9, 0.86, 0.72)
	var top := 6 if variant < 2 else 4
	_rect(img, 6, top, 38, 6, cream)
	_rect(img, 6, top + 6, 38, 12 - (top - 4), green)
	_rect(img, 2, top + 6, 6, 10, green.darkened(0.15))    # the bonnet (the 1971 bus has none)
	if variant == 2:
		_rect(img, 2, top, 6, 16, cream)
	var win := 5 if variant < 2 else 7
	for i in range(0, 5):
		_rect(img, 9 + i * 7, top + 1, win, 4, Color(0.4, 0.5, 0.6))
	_rect(img, 40, top + 2, 6, 14, Color(0, 0, 0, 0))       # the open platform at the back
	_rect(img, 40, top + 14, 6, 2, green.darkened(0.3))
	_rect(img, 43, top + 2, 1, 12, Color(0.6, 0.6, 0.6))     # its rail
	_rect(img, 10, top + 9, 20, 2, Color(0.95, 0.9, 0.55))   # route board
	_wheel(img, 12, 26, 4, Color(0.05, 0.05, 0.05), Color(0.5, 0.5, 0.5))
	_wheel(img, 36, 26, 4, Color(0.05, 0.05, 0.05), Color(0.5, 0.5, 0.5))


## Motor cars: 0 a 1920s taxi, 1 a black Traction Avant (1947), 2 a 2CV (1971).
static func _motorcar(img: Image, variant: int) -> void:
	match variant:
		0:
			_rect(img, 4, 7, 24, 5, Color(0.45, 0.12, 0.12))
			_rect(img, 14, 1, 12, 7, Color(0.1, 0.1, 0.1))
			_rect(img, 16, 3, 3, 3, Color(0.4, 0.5, 0.6))
			_rect(img, 21, 3, 3, 3, Color(0.4, 0.5, 0.6))
			_rect(img, 2, 7, 4, 4, Color(0.2, 0.2, 0.22))     # bonnet
		1:
			_rect(img, 2, 7, 28, 5, Color(0.08, 0.08, 0.1))
			_rect(img, 11, 2, 13, 6, Color(0.08, 0.08, 0.1))
			_rect(img, 13, 3, 4, 3, Color(0.35, 0.42, 0.5))
			_rect(img, 18, 3, 4, 3, Color(0.35, 0.42, 0.5))
			_rect(img, 1, 8, 2, 2, Color(0.9, 0.9, 0.8))
		_:
			_rect(img, 4, 6, 24, 6, Color(0.62, 0.64, 0.66))
			_rect(img, 9, 1, 14, 6, Color(0.62, 0.64, 0.66))
			for x in range(10, 22, 2):
				_rect(img, x, 1, 1, 5, Color(0.52, 0.54, 0.56))   # the corrugations
			_rect(img, 11, 2, 4, 3, Color(0.4, 0.5, 0.6))
			_rect(img, 17, 2, 4, 3, Color(0.4, 0.5, 0.6))
	_wheel(img, 8, 12, 3, Color(0.05, 0.05, 0.05), Color(0.5, 0.5, 0.5))
	_wheel(img, 24, 12, 3, Color(0.05, 0.05, 0.05), Color(0.5, 0.5, 0.5))


## The Eiffel Tower on the skyline: 0 four piers rising (1887), 1 with the Citroën lights
## (1925–1934), 2 plain.
static func _eiffel(img: Image, variant: int) -> void:
	var c := Color(0.42, 0.30, 0.22)
	var top := 80 if variant == 0 else 2
	for y in range(top, 96):
		var t := (y - 2) / 94.0
		var half := int(2 + pow(t, 2.2) * 21)
		_px(img, 24 - half, y, c)
		_px(img, 23 + half, y, c)
		if y % 3 == 0:
			for x in range(24 - half, 24 + half):
				if (x + y) % 4 == 0:
					_px(img, x, y, c.darkened(0.2))
	if variant == 0:
		_rect(img, 12, 78, 24, 1, Color(0.55, 0.45, 0.3))     # scaffolding
		_rect(img, 20, 60, 1, 20, Color(0.3, 0.3, 0.3))       # a crane
		_rect(img, 14, 60, 14, 1, Color(0.3, 0.3, 0.3))
		return
	_rect(img, 22, 0, 4, 3, c)
	_rect(img, 18, 30, 12, 2, c)          # second platform
	_rect(img, 12, 60, 24, 2, c)          # first platform
	for x in range(14, 34):
		var dy := int(pow((x - 24) / 10.0, 2) * 8)
		_px(img, x, 86 + dy, c)           # the arch
	if variant == 1:
		for i in 7:
			_rect(img, 22, 34 + i * 3, 4, 2, Color(1.0, 0.85, 0.4))   # C I T R O Ë N


## A war memorial: a stone stele with the names, a wreath, a tricolour ribbon.
## 0 1914–18 only; 1 with the names of 1939–45 added below.
static func _war_memorial(img: Image, variant: int) -> void:
	_rect(img, 10, 0, 12, 4, STONE.darkened(0.1))
	_rect(img, 8, 4, 16, 20, STONE)
	_rect(img, 10, 6, 12, 2, STONE.darkened(0.35))
	for l in 5:
		_rect(img, 10, 10 + l * 2, 12 - (l % 2) * 3, 1, STONE.darkened(0.45))
	if variant == 1:
		_rect(img, 10, 21, 12, 1, STONE.darkened(0.6))
	_rect(img, 4, 24, 24, 4, STONE.darkened(0.15))
	_rect(img, 2, 28, 28, 4, STONE.darkened(0.3))
	for a in 16:
		var ang := a * TAU / 16.0
		_px(img, 16 + roundi(cos(ang) * 4), 26 + roundi(sin(ang) * 2), Color(0.2, 0.4, 0.2))   # wreath
	_rect(img, 13, 28, 2, 3, Color(0.2, 0.25, 0.6))
	_rect(img, 15, 28, 2, 3, Color(0.9, 0.9, 0.9))
	_rect(img, 17, 28, 2, 3, Color(0.75, 0.15, 0.15))


## One of Baltard's market pavilions at Les Halles: iron and glass. 0 working; 1 stripped
## for demolition (1971).
static func _pavilion(img: Image, variant: int) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var iron := Color(0.22, 0.27, 0.27)
	var glass := Color(0.58, 0.68, 0.72)
	var wall := Color(0.70, 0.58, 0.46)
	var gone := Color(0, 0, 0, 0)
	if variant == 1:
		glass = gone
		wall = gone
	_rect(img, 16, 2, w - 32, 3, iron)
	_rect(img, 16, 5, w - 32, 14, glass)              # the raised lantern
	for x in range(16, w - 16, 6):
		_rect(img, x, 5, 1, 14, iron)
	_rect(img, 0, 19, w, 2, iron)
	_rect(img, 2, 21, w - 4, 6, glass.darkened(0.15) if variant == 0 else gone)   # the low glass roof
	for x in range(2, w - 2, 8):
		_rect(img, x, 21, 1, 6, iron)
	_rect(img, 0, 27, w, 3, iron)                       # the gutter
	_rect(img, 2, 30, w - 4, h - 32, wall)              # brick base and glass louvres above it
	for x in range(2, w - 2, 16):
		_rect(img, x, 30, 2, h - 30, iron)               # cast-iron columns
		if variant == 0:
			_rect(img, x + 4, 32, 8, 10, glass.darkened(0.3))       # louvred windows
			for k in 4:
				_rect(img, x + 4, 33 + k * 2, 8, 1, iron)
			_rect(img, x + 5, 48, 6, h - 50, Color(0.38, 0.28, 0.2))  # arched opening, lamplit
			_rect(img, x + 6, 46, 4, 2, Color(0.38, 0.28, 0.2))
	_rect(img, 0, 44, w, 2, iron)
	_rect(img, 0, h - 2, w, 2, iron.darkened(0.3))
	if variant == 1:
		for k in 10:
			_rect(img, 20 + k * 9, 32 + (k * 7) % 30, 6, 2, iron.lightened(0.2))   # fallen girders


## A barrow of vegetables.
static func _cart(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 2, 5, 26, 6, Color(0.5, 0.36, 0.22))
	for i in 9:
		var c: Color = [Color(0.85, 0.5, 0.15), Color(0.35, 0.6, 0.25), Color(0.75, 0.2, 0.2), Color(0.9, 0.85, 0.6)][rng.randi_range(0, 3)]
		_rect(img, 3 + i * 3, 2 + rng.randi_range(0, 2), 3, 3, c)
	_rect(img, 28, 7, 4, 1, Color(0.4, 0.3, 0.2))
	_wheel(img, 8, 12, 3, Color(0.2, 0.15, 0.1), Color(0.4, 0.3, 0.2))


## Stacked crates and baskets.
static func _crates(img: Image, rng: RandomNumberGenerator) -> void:
	for i in 4:
		var x := 1 + i * 8
		_rect(img, x, 6, 7, 9, Color(0.62, 0.5, 0.32))
		_rect(img, x, 6, 7, 1, Color(0.45, 0.35, 0.22))
		_rect(img, x + 1, 3, 5, 3, Color.from_hsv(rng.randf_range(0.0, 0.3), 0.6, 0.75))


## A plank hoarding around a building site, with bills on it.
static func _hoarding(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 0, 6, img.get_width(), 24, Color(0.45, 0.38, 0.28))
	for x in range(0, img.get_width(), 6):
		_rect(img, x, 6, 1, 24, Color(0.35, 0.29, 0.2))
	for i in 7:
		_rect(img, 3 + i * 13, 10 + rng.randi_range(0, 5), 9, 11, Color.from_hsv(rng.randf(), 0.5, 0.85))
	_rect(img, 0, 30, img.get_width(), 2, Color(0.25, 0.2, 0.15))


## A tower crane over a building site.
static func _crane(img: Image) -> void:
	var y := Color(0.85, 0.65, 0.15)
	for yy in range(4, 96, 4):
		_rect(img, 22, yy, 4, 1, y)
	_rect(img, 22, 4, 1, 92, y)
	_rect(img, 25, 4, 1, 92, y)
	_rect(img, 0, 4, 48, 2, y)
	_rect(img, 40, 6, 6, 5, Color(0.3, 0.3, 0.3))   # counterweight
	_rect(img, 6, 6, 1, 30, Color(0.2, 0.2, 0.2))   # cable
	_rect(img, 4, 36, 5, 3, Color(0.2, 0.2, 0.2))


## A bronze statue on a plinth.
static func _statue(img: Image) -> void:
	var bronze := Color(0.28, 0.32, 0.26)
	_rect(img, 6, 1, 4, 4, bronze)
	_rect(img, 4, 5, 8, 12, bronze)
	_rect(img, 3, 7, 2, 6, bronze.darkened(0.2))
	_rect(img, 5, 17, 6, 4, bronze.darkened(0.1))
	_rect(img, 2, 21, 12, 9, STONE)
	_rect(img, 1, 30, 14, 2, STONE.darkened(0.3))


## The Panthéon: portico, drum, dome and lantern, in pale stone.
static func _pantheon(img: Image) -> void:
	var st := Color(0.86, 0.83, 0.74)
	var sh := st.darkened(0.22)
	_rect(img, 44, 0, 8, 6, sh)                     # the lantern
	_rect(img, 46, 6, 4, 3, st)
	for y in range(9, 34):
		var half := int(sqrt(maxf(0.0, 1.0 - pow((33 - y) / 25.0, 2))) * 22)
		_rect(img, 48 - half, y, half * 2, 1, Color(0.55, 0.6, 0.62) if y % 4 else Color(0.48, 0.53, 0.55))   # lead dome
	_rect(img, 24, 34, 48, 4, sh)
	_rect(img, 26, 38, 44, 18, st)                   # the drum with its colonnade
	for x in range(28, 70, 4):
		_rect(img, x, 38, 2, 18, sh)
	_rect(img, 4, 56, 88, 6, sh)
	_rect(img, 8, 62, 80, 28, st)                    # the body
	_rect(img, 24, 50, 48, 6, st)                    # the pediment
	for k in 6:
		_rect(img, 30 + k * 2, 50 - k, 36 - k * 4, 1, st)
	for x in range(26, 72, 6):
		_rect(img, x, 62, 3, 26, sh.lightened(0.1))  # portico columns
	_rect(img, 44, 74, 8, 14, Color(0.2, 0.18, 0.16))   # the door
	_rect(img, 4, 88, 88, 8, sh)


## Day 170: the Sacré-Cœur, finished (consecrated 1919): white travertine, a tall central dome,
## two small domes on the front, and the square bell tower behind.
static func _sacre_coeur(img: Image) -> void:
	var st := Color(0.95, 0.94, 0.90)
	var sh := st.darkened(0.16)
	var dark := Color(0.22, 0.2, 0.2)
	_rect(img, 74, 14, 12, 48, sh)                   # the campanile behind
	_rect(img, 76, 6, 8, 8, st)
	_rect(img, 79, 2, 2, 4, sh)
	_rect(img, 46, 0, 4, 6, sh)                      # lantern on the great dome
	_rect(img, 44, 6, 8, 4, st)
	for y in range(10, 36):                          # the great dome, egg-shaped
		var half := int(sqrt(maxf(0.0, 1.0 - pow((35 - y) / 26.0, 2))) * 18)
		_rect(img, 48 - half, y, half * 2, 1, st if y % 5 else sh)
	_rect(img, 28, 36, 40, 14, st)                   # the drum
	for x in range(30, 66, 5):
		_rect(img, x, 38, 2, 9, dark)                 # its windows
	for cx in [18, 78]:                              # the two small front domes
		_rect(img, cx - 1, 30, 2, 4, sh)
		for y in range(34, 48):
			var hw := int(sqrt(maxf(0.0, 1.0 - pow((47 - y) / 14.0, 2))) * 9)
			_rect(img, cx - hw, y, hw * 2, 1, st)
	_rect(img, 6, 48, 84, 34, st)                    # the body
	_rect(img, 6, 48, 84, 2, sh)
	for k in 3:                                      # the three arches of the porch
		_rect(img, 22 + k * 20, 60, 12, 22, sh)
		_rect(img, 24 + k * 20, 64, 8, 18, dark)
	_rect(img, 0, 82, 96, 14, sh)                    # the steps


## A blue enamel house number plate by a door.
static func _house_number(img: Image) -> void:
	_rect(img, 4, 5, 8, 6, Color(0.95, 0.95, 0.95))
	_rect(img, 5, 6, 6, 4, Color(0.15, 0.25, 0.55))
	_rect(img, 7, 7, 2, 2, Color(0.95, 0.95, 0.95))


## Day 210: a small marble plaque by a door, with a tricolour ribbon and a few flowers below.
static func _memorial_plaque(img: Image) -> void:
	_rect(img, 4, 2, 8, 6, Color(0.88, 0.86, 0.82))
	_rect(img, 4, 2, 8, 1, Color(0.7, 0.68, 0.64))
	for y in [4, 6]:
		_rect(img, 5, y, 6, 1, Color(0.35, 0.33, 0.32))   # the lettering
	_rect(img, 6, 9, 1, 3, Color(0.15, 0.3, 0.65))   # the ribbon
	_rect(img, 7, 9, 1, 3, Color(0.95, 0.95, 0.95))
	_rect(img, 8, 9, 1, 3, Color(0.8, 0.15, 0.15))
	_px(img, 5, 12, Color(0.85, 0.2, 0.3))   # flowers
	_px(img, 9, 12, Color(0.95, 0.85, 0.3))
	_px(img, 10, 11, Color(0.85, 0.2, 0.3))


## Day 210: pockmarks in the stone from the street fighting of August 1944.
static func _bullet_scars(img: Image, rng: RandomNumberGenerator) -> void:
	for i in 14:
		var x := rng.randi_range(2, 29)
		var y := rng.randi_range(1, 11)
		_px(img, x, y, Color(0.25, 0.22, 0.2, 0.75))
		_px(img, x + 1, y, Color(0.45, 0.42, 0.38, 0.55))
		_px(img, x, y + 1, Color(0.9, 0.88, 0.82, 0.45))   # the chipped edge catches the light


## Day 210: the burnt-out shell of the Tuileries Palace: blackened walls, empty windows, no roof.
static func _tuileries_ruin(img: Image, rng: RandomNumberGenerator) -> void:
	var stone := Color(0.62, 0.58, 0.52)
	var soot := Color(0.22, 0.2, 0.19)
	_rect(img, 2, 14, 76, 34, stone)
	_rect(img, 30, 6, 20, 42, stone)   # the central pavilion
	for x in range(5, 76, 7):
		for y in [18, 30]:
			_rect(img, x, y, 4, 7, soot)   # empty windows
			_rect(img, x, y - 2, 4, 2, soot.lightened(0.15))   # scorch above
	_rect(img, 37, 36, 6, 12, soot)   # the gaping door
	for x in range(2, 78):   # broken top edge, no roof
		var top := 14 if (x < 30 or x >= 50) else 6
		for k in rng.randi_range(0, 4):
			_px(img, x, top + k, Color(0, 0, 0, 0))
		if rng.randf() < 0.4:
			_px(img, x, top + 4, soot)
	for i in 30:   # smoke stains
		_px(img, rng.randi_range(2, 77), rng.randi_range(14, 46), soot.lightened(0.25))


# --- Day 210: interior furniture --------------------------------------------------------------
const WOOD := Color(0.42, 0.28, 0.16)
const WOOD_HI := Color(0.56, 0.4, 0.24)
const LINEN := Color(0.93, 0.92, 0.88)


## An iron hospital bed with white sheets, seen from above, head to the wall.
static func _bed(img: Image) -> void:
	_rect(img, 2, 1, 12, 30, IRON)
	_rect(img, 3, 2, 10, 28, LINEN)
	_rect(img, 4, 3, 8, 5, Color(1, 1, 1))   # pillow
	_rect(img, 3, 12, 10, 18, Color(0.82, 0.84, 0.88))   # grey blanket
	_rect(img, 3, 12, 10, 1, LINEN)


## A row of bentwood chairs facing the rostrum.
static func _chair_row(img: Image) -> void:
	for i in 5:
		var x := 2 + i * 12
		_rect(img, x, 5, 9, 7, WOOD)
		_rect(img, x + 1, 6, 7, 5, WOOD_HI)
		_rect(img, x, 2, 9, 2, WOOD.darkened(0.2))   # the back rail


## The auctioneer's rostrum: a raised desk with a gavel.
static func _rostrum(img: Image) -> void:
	_rect(img, 2, 8, 28, 22, WOOD)
	_rect(img, 2, 8, 28, 3, WOOD_HI)
	_rect(img, 6, 14, 20, 12, WOOD.darkened(0.15))
	_rect(img, 20, 4, 6, 3, WOOD.darkened(0.3))   # gavel
	_rect(img, 22, 7, 2, 2, WOOD.darkened(0.3))


## Framed pictures leaning against the wall, waiting for the sale.
static func _picture_stack(img: Image, rng: RandomNumberGenerator) -> void:
	for i in 3:
		var x := 2 + i * 9
		var h := rng.randi_range(18, 26)
		var y := 30 - h
		_rect(img, x, y, 12, h, Color(0.7, 0.55, 0.2))   # gilt frame
		var c := Color.from_hsv(rng.randf(), 0.35, 0.6)
		_rect(img, x + 2, y + 2, 8, h - 4, c)
		_rect(img, x + 2, y + h / 2, 8, 2, c.lightened(0.3))


## An iron hand press with its platen and a sheet on the bed.
static func _press(img: Image) -> void:
	_rect(img, 4, 4, 40, 24, IRON)
	_rect(img, 8, 8, 32, 16, Color(0.25, 0.25, 0.27))
	_rect(img, 14, 10, 20, 12, LINEN)   # the sheet
	_rect(img, 16, 12, 16, 1, Color(0.2, 0.2, 0.2))
	_rect(img, 16, 15, 12, 1, Color(0.2, 0.2, 0.2))
	_rect(img, 40, 0, 3, 14, IRON)   # the bar
	_rect(img, 38, 0, 7, 2, Color(0.55, 0.55, 0.58))


## Type cases: a cabinet of little compartments full of lead letters.
static func _type_case(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 1, 2, 30, 28, WOOD)
	for y in range(4, 28, 4):
		for x in range(3, 29, 4):
			_rect(img, x, y, 3, 3, Color(0.45, 0.45, 0.5).lightened(rng.randf() * 0.2))


static func _paper_stack(img: Image) -> void:
	for i in 5:
		_rect(img, 2 + (i % 2), 12 - i * 2, 12, 2, LINEN.darkened(i * 0.04))
	_rect(img, 3, 3, 10, 1, Color(0.35, 0.35, 0.35))


## A desk with a lamp, papers and an inkwell.
static func _desk(img: Image, _rng: RandomNumberGenerator) -> void:
	_rect(img, 1, 3, 30, 11, WOOD)
	_rect(img, 1, 3, 30, 2, WOOD_HI)
	_rect(img, 5, 6, 8, 5, LINEN)
	_rect(img, 14, 7, 7, 4, LINEN.darkened(0.08))
	_rect(img, 24, 4, 4, 4, Color(0.25, 0.45, 0.3))   # green lamp shade
	_px(img, 26, 8, Color(1.0, 0.9, 0.5))
	_rect(img, 21, 9, 2, 2, Color(0.1, 0.1, 0.15))   # inkwell


## A dressing table with a mirror ringed in bulbs.
static func _dressing_table(img: Image) -> void:
	_rect(img, 3, 1, 26, 16, Color(0.85, 0.8, 0.6))
	_rect(img, 6, 3, 20, 12, Color(0.7, 0.8, 0.88))   # the glass
	_rect(img, 8, 5, 6, 2, Color(0.9, 0.95, 1.0))
	for x in range(4, 29, 4):
		_px(img, x, 1, Color(1, 0.95, 0.7))
		_px(img, x, 16, Color(1, 0.95, 0.7))
	_rect(img, 1, 18, 30, 10, WOOD)
	_rect(img, 6, 20, 3, 3, Color(0.85, 0.3, 0.4))   # rouge, powder
	_rect(img, 12, 20, 4, 3, Color(0.95, 0.9, 0.85))


## A rail of costumes: spangles, feathers, a striped jacket.
static func _costume_rack(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 2, 3, 44, 2, IRON)
	_rect(img, 2, 3, 2, 26, IRON)
	_rect(img, 44, 3, 2, 26, IRON)
	var cols := [Color(0.8, 0.15, 0.2), Color(0.95, 0.8, 0.3), Color(0.2, 0.3, 0.7), Color(0.1, 0.1, 0.1), Color(0.9, 0.9, 0.9), Color(0.5, 0.2, 0.6)]
	for i in 6:
		var x := 6 + i * 6
		var c: Color = cols[i]
		_rect(img, x, 5, 5, rng.randi_range(14, 20), c)
		if rng.randf() < 0.5:
			_px(img, x + 2, 8, Color(1, 1, 0.8))   # a spangle


## An upright piano and its stool.
static func _piano(img: Image) -> void:
	_rect(img, 1, 2, 30, 20, Color(0.15, 0.1, 0.08))
	_rect(img, 3, 4, 26, 4, Color(0.25, 0.18, 0.12))
	_rect(img, 3, 14, 26, 5, Color(0.95, 0.93, 0.88))   # the keys
	for x in range(4, 29, 3):
		_rect(img, x, 14, 1, 3, Color(0.1, 0.1, 0.1))
	_rect(img, 10, 24, 12, 6, WOOD)   # the stool


## The model's stand: a low platform with a drape and a cushion.
static func _model_stand(img: Image) -> void:
	_rect(img, 1, 8, 30, 22, WOOD)
	_rect(img, 1, 8, 30, 2, WOOD_HI)
	_rect(img, 4, 11, 24, 15, Color(0.55, 0.15, 0.2))   # the drape
	_rect(img, 18, 13, 8, 5, Color(0.8, 0.65, 0.3))   # cushion


## A cast-iron stove with its pipe going up the wall.
static func _stove(img: Image) -> void:
	_rect(img, 6, 0, 3, 14, IRON)
	_rect(img, 2, 14, 12, 16, IRON)
	_rect(img, 4, 18, 8, 6, Color(0.85, 0.35, 0.1))   # the fire behind the mica
	_rect(img, 5, 19, 6, 1, Color(1, 0.75, 0.3))


## A chapel pew.
static func _pew(img: Image) -> void:
	_rect(img, 1, 2, 46, 4, WOOD.darkened(0.2))
	_rect(img, 1, 6, 46, 7, WOOD)
	_rect(img, 1, 6, 46, 1, WOOD_HI)



# --- Day 210: two and three wheels ---------------------------------------------------------------
static func _rider(img: Image, rng: RandomNumberGenerator, x: int, y: int) -> void:
	var coat := Color.from_hsv(rng.randf(), 0.35, rng.randf_range(0.25, 0.55))
	_rect(img, x, y, 4, 5, coat)   # body, leaning forward
	_rect(img, x - 1, y + 1, 2, 2, coat)   # arm to the bars
	_rect(img, x + 1, y - 3, 3, 3, Color(0.9, 0.75, 0.6))   # head
	if rng.randf() < 0.6:
		_rect(img, x + 1, y - 4, 3, 1, Color(0.2, 0.18, 0.16))   # a cap or a beret
	_rect(img, x + 1, y + 5, 2, 3, coat.darkened(0.3))   # leg to the pedal


## A bicycle with its rider, facing left. Variant 1 has a basket and a baguette.
static func _bicycle(img: Image, rng: RandomNumberGenerator, variant: int) -> void:
	_wheel(img, 3, 12, 3, IRON, Color(0.5, 0.5, 0.52))
	_wheel(img, 12, 12, 3, IRON, Color(0.5, 0.5, 0.52))
	_rect(img, 4, 10, 8, 1, Color(0.15, 0.3, 0.5))   # the frame
	_rect(img, 3, 8, 1, 4, IRON)   # fork and bars
	_rect(img, 2, 7, 3, 1, IRON)
	_rider(img, rng, 7, 4)
	if variant == 1:
		_rect(img, 0, 8, 3, 2, Color(0.6, 0.45, 0.25))   # basket
		_rect(img, 0, 6, 1, 3, Color(0.85, 0.65, 0.35))   # the baguette


## A delivery tricycle: a box on two front wheels, the rider behind.
static func _triporteur(img: Image, rng: RandomNumberGenerator) -> void:
	_rect(img, 1, 3, 13, 8, Color(0.75, 0.2, 0.15))   # the box, painted with the shop's colour
	_rect(img, 2, 5, 11, 1, Color(0.95, 0.85, 0.5))
	_wheel(img, 4, 12, 3, IRON, Color(0.5, 0.5, 0.52))
	_wheel(img, 11, 12, 3, IRON, Color(0.5, 0.5, 0.52))
	_wheel(img, 26, 12, 3, IRON, Color(0.5, 0.5, 0.52))
	_rect(img, 14, 10, 12, 1, IRON)
	_rider(img, rng, 20, 4)


## A scooter with its rider.
static func _scooter(img: Image, rng: RandomNumberGenerator) -> void:
	var body: Color = [Color(0.55, 0.75, 0.8), Color(0.85, 0.8, 0.6), Color(0.7, 0.2, 0.2)][rng.randi() % 3]
	_wheel(img, 3, 13, 2, IRON, Color(0.5, 0.5, 0.52))
	_wheel(img, 12, 13, 2, IRON, Color(0.5, 0.5, 0.52))
	_rect(img, 2, 8, 2, 4, body)   # the front shield
	_rect(img, 4, 11, 7, 2, body)
	_rect(img, 9, 8, 5, 4, body)   # the rear cowl
	_rect(img, 2, 6, 3, 1, IRON)
	_rider(img, rng, 8, 3)
