extends Node2D
## Day 243: your table outside the café (systems/table.gd): a long marble top, five chairs and yours.
## Whoever comes that evening sits down facing the street; a chair nobody sits in stays empty, where you
## can see it. By day the chairs lean on the table and wait.
##
##        [0] [1] [you] [2]
##     [3] ───────────── [4]        the slot "your_table" in the scene is your place

const T := 16
const Table = preload("res://scripts/systems/table.gd")
const SEATS := [Vector2i(-2, 0), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-3, 1), Vector2i(2, 1)]
const TOP := Rect2i(-2, 1, 4, 1)     # the tiles the table stands on, from your place

var world: Node = null
var _place := Vector2i(-1, -1)
static var _textures := {}    # painted once for each year and colour
var _top: Node2D = null       # drawn over whoever sits behind it


func setup(w: Node) -> void:
	world = w
	z_index = 1
	y_sort_enabled = true
	for c in get_children():   # at once: this runs several times a day, and a skipped week is one frame
		remove_child(c)
		c.free()
	_top = null
	_place = w.spots.get(Table.PLACE, Vector2i(-1, -1))
	if _place.x < 0:
		return
	_chairs()
	_top = Node2D.new()
	var hold := Node2D.new()      # sorted with the people: over whoever sits behind it, under whoever stands in front
	hold.z_index = 1              # this layer is already at 1, and people are at 2
	hold.position.y = _place.y * T + 27.0
	_top.position.y = -hold.position.y
	hold.add_child(_top)
	add_child(hold)
	var s := Sprite2D.new()
	s.name = "your_table"
	s.texture = _table_texture()
	s.centered = false
	s.position = Vector2((_place + TOP.position) * T) + Vector2(0, -7)
	_top.add_child(s)
	if Table.open_now():
		_glasses()


## Is there a table in this scene at all?
func here() -> bool:
	return _place.x >= 0


func seat_tile(i: int) -> Vector2i:
	return _place + SEATS[i]


## Where somebody sits: a little lower than standing, so the table hides their legs.
func seat_position(i: int) -> Vector2:
	var t := seat_tile(i)
	var p := Vector2(t * T) + Vector2(8, 11)
	if SEATS[i].y == 1:
		p += Vector2(3 if SEATS[i].x < 0 else -3, -4)
	return p


func your_position() -> Vector2:
	return Vector2(_place * T) + Vector2(8, 11)


## The people at the ends face each other; those behind look at the street, or at whoever's talking.
func faces_left(i: int) -> bool:
	return i == 4 or i == 2


## Tiles nobody else should stand about on.
func is_reserved(t: Vector2i) -> bool:
	if not here():
		return false
	if t == _place:
		return true
	for s in SEATS:
		if t == _place + s:
			return true
	return false


# --- drawing --------------------------------------------------------------------------------------

func _wood() -> Color:
	return Color(0.32, 0.2, 0.12) if int(Game.era_id) < 1900 else Color(0.76, 0.58, 0.34)   # bentwood, then rattan


func _chairs() -> void:
	var up := Table.open_now()
	for i in SEATS.size() + 1:
		var c := Sprite2D.new()
		var end: bool = i < SEATS.size() and SEATS[i].y == 1
		c.texture = _chair_texture(end)
		c.name = "chair_%d" % i
		var p: Vector2 = your_position() if i == SEATS.size() else seat_position(i)
		c.position = p + (Vector2(-5 if SEATS[i].x < 0 else 5, -1) if end else Vector2(0, -5))
		c.flip_h = end and SEATS[i].x > 0
		if not up:
			c.rotation = (0.5 if c.flip_h else -0.5) * (1.0 if end else 0.0)
			c.position += Vector2(0, -1)
		add_child(c)


func _chair_texture(end: bool) -> ImageTexture:
	var key := "chair %s %s %s" % [Game.era_id, end, world.palette.get("accent", "")]
	if not _textures.has(key):
		_textures[key] = _paint_chair(end)
	return _textures[key]


func _table_texture() -> ImageTexture:
	if not _textures.has("table"):
		_textures["table"] = _paint_table()
	return _textures["table"]


func _paint_chair(end: bool) -> ImageTexture:
	var w := _wood()
	var img := Image.create(12, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if end:   # from the side: the back, the seat, two legs
		img.fill_rect(Rect2i(1, 1, 2, 9), w)
		img.fill_rect(Rect2i(1, 8, 9, 2), w.lightened(0.12))
		img.fill_rect(Rect2i(1, 10, 1, 6), w.darkened(0.25))
		img.fill_rect(Rect2i(8, 10, 1, 6), w.darkened(0.25))
	else:     # from the front: a rounded back
		img.fill_rect(Rect2i(2, 0, 8, 1), w)
		img.fill_rect(Rect2i(1, 1, 10, 1), w.lightened(0.1))
		img.fill_rect(Rect2i(1, 2, 1, 12), w)
		img.fill_rect(Rect2i(10, 2, 1, 12), w)
		if int(Game.era_id) >= 1900:   # woven, two colours
			var weave := Color(world.palette.get("accent", "#a03030"))
			for y in range(2, 10):
				for x in range(2, 10):
					img.set_pixel(x, y, weave.lightened(0.15) if (x + y) % 3 == 0 else w.lightened(0.2))
		else:
			img.fill_rect(Rect2i(4, 2, 1, 8), w.darkened(0.12))
			img.fill_rect(Rect2i(7, 2, 1, 8), w.darkened(0.12))
			img.fill_rect(Rect2i(2, 9, 8, 1), w)
	return ImageTexture.create_from_image(img)


func _paint_table() -> ImageTexture:
	var w := TOP.size.x * T
	var img := Image.create(w, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var marble := Color(0.93, 0.91, 0.87)
	var iron := Color(0.13, 0.13, 0.15)
	for y in range(20, 23):   # the shadow on the paving
		img.fill_rect(Rect2i(3, y, w - 6, 1), Color(0, 0, 0, 0.22))
	for x in [w / 4, w * 3 / 4]:   # two cast-iron feet
		img.fill_rect(Rect2i(x - 1, 11, 2, 9), iron)
		img.fill_rect(Rect2i(x - 4, 20, 8, 1), iron)
		img.fill_rect(Rect2i(x - 5, 21, 3, 1), iron)
		img.fill_rect(Rect2i(x + 2, 21, 3, 1), iron)
	for y in range(0, 10):
		var inset := [3, 1, 0, 0, 0, 0, 0, 0, 1, 3][y] as int
		img.fill_rect(Rect2i(inset, y, w - inset * 2, 1), marble if y < 8 else marble.darkened(0.12))
	img.fill_rect(Rect2i(1, 10, w - 2, 1), Color(0.62, 0.5, 0.28))   # the brass edge
	img.fill_rect(Rect2i(3, 11, w - 6, 1), Color(0, 0, 0, 0.35))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1243
	for k in 9:   # veins in the marble
		var x := rng.randi_range(4, w - 9)
		var y := rng.randi_range(1, 7)
		for j in rng.randi_range(2, 5):
			img.set_pixel(x + j, clampi(y + j / 3, 1, 7), marble.darkened(0.1))
	img.fill_rect(Rect2i(w / 2 - 1, 1, 1, 8), marble.darkened(0.2))   # two tables, pushed together
	return ImageTexture.create_from_image(img)


func _glasses() -> void:
	var life = world.street_life
	var who := Table.seated()
	var top := Vector2((_place + TOP.position) * T) + Vector2(0, -7)
	var spots := [Vector2(8, 3), Vector2(24, 3), Vector2(56, 3), Vector2(4, 6), Vector2(60, 6), Vector2(40, 3)]
	for i in spots.size():
		if i < who.size() and String(who[i]) == "":
			continue
		var g := Sprite2D.new()
		g.texture = life._drink_texture(life.terrace_drink(fmod(absf(sin(Game.day * 3.7 + i * 1.9)), 1.0)))
		g.position = top + spots[i]
		_top.add_child(g)
	if Game.minute >= 19 * 60:   # a candle in a glass
		var c := ColorRect.new()
		c.color = Color(1.0, 0.86, 0.5)
		c.size = Vector2(2, 3)
		c.position = top + Vector2(31, 3)
		_top.add_child(c)
