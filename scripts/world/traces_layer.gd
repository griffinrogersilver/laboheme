extends Node2D
## Day 241: what you've left behind, drawn in the street: your tree outside the Café des Heures
## Perdues, as old as it is this year, and any picture of yours that has turned up here, leaning where
## you'd find it (systems/traces.gd, systems/legacy.gd).

const T := 16
const Traces = preload("res://scripts/systems/traces.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const Making = preload("res://scripts/systems/making.gd")
const Props = preload("res://scripts/art/props.gd")
const TREE_BESIDE := Vector2i(5, 1)     # tiles from the café's door to the tree's foot
const CLOSE := 24.0

var _notes: Array = []    # [position, caption]
var world: Node = null


func setup(w: Node) -> void:
	world = w
	z_index = 1
	y_sort_enabled = true
	for c in get_children():
		c.queue_free()
	_notes.clear()
	if w.spots.has("horloge"):
		_plant(w.spots["horloge"] + TREE_BESIDE)
	for f in Game.finds:
		if f["era"] == Game.era_id and w.spots.has(f["at"]):
			_lean(f, w.spots[f["at"]])


func _plant(tile: Vector2i) -> void:
	var now: Array = Traces.tree_now()
	if now.is_empty():
		return
	var s := Sprite2D.new()
	s.name = "your_tree"
	var foot := Vector2(tile * T) + Vector2(8, 14)
	match String(now[0]):
		"sapling", "young":
			s.texture = _small_tree(String(now[0]) == "young", Color(world.palette.get("tree", "#2f5a2a")))
			s.position = foot - Vector2(0, 7)
			s.offset.y = 7.0 - s.texture.get_height() / 2.0
		_:
			s.texture = Props.texture("plane_tree", world.palette, 1)
			var k: float = {"grown": 0.7, "old": 1.0, "ancient": 1.25}.get(String(now[0]), 1.0)
			s.scale = Vector2(k, k)
			s.position = foot - Vector2(0, 7)
			s.offset.y = 7.0 / k - 24.0
	s.z_index = 1      # with the people, who are at 2
	add_child(s)
	_notes.append([foot, String(now[1])])


static func _small_tree(staked: bool, leaf: Color) -> ImageTexture:
	var img := Image.create(12, 24 if staked else 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var h := img.get_height()
	img.fill_rect(Rect2i(5, h / 3, 1, h - h / 3), Color(0.42, 0.34, 0.24))
	if staked:
		img.fill_rect(Rect2i(8, 8, 1, 16), Color(0.55, 0.45, 0.3))
		img.fill_rect(Rect2i(5, 13, 4, 1), Color(0.8, 0.75, 0.6))
	for p in ([Vector2i(5, 1), Vector2i(3, 3), Vector2i(7, 3), Vector2i(2, 6), Vector2i(8, 6), Vector2i(5, 5), Vector2i(4, 8), Vector2i(7, 8)] if staked else [Vector2i(5, 2), Vector2i(3, 4), Vector2i(6, 4)]):
		img.fill_rect(Rect2i(p, Vector2i(2, 2)), leaf.lightened(0.12 if p.x % 2 == 0 else 0.0))
	return ImageTexture.create_from_image(img)


## A picture (or a page) against the wall beside a door.
func _lean(f: Dictionary, spot: Vector2i) -> void:
	var i := Legacy._entry_of(f)
	if i < 0:
		return
	var e: Dictionary = Game.legacy[i]
	var img: Image = null
	if Legacy.family(e) == "painting":
		if not e.has("pic"):
			e["pic"] = Making.made_up(e)
		img = Making.unpack(String(e["pic"]))
	if img == null:
		img = Image.create(8, 10, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.91, 0.87, 0.76))
		for y in range(2, 9, 2):
			img.fill_rect(Rect2i(1, y, 6 if y % 4 == 0 else 5, 1), Color(0.35, 0.3, 0.28))
	else:
		var k := 13.0 / maxf(img.get_width(), img.get_height())
		img.resize(maxi(6, int(img.get_width() * k)), maxi(6, int(img.get_height() * k)), Image.INTERPOLATE_LANCZOS)
	var framed := Image.create(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	framed.fill(Color(0.36, 0.26, 0.15))
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	framed.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ONE)
	var s := Sprite2D.new()
	s.name = "found_work"
	s.texture = ImageTexture.create_from_image(framed)
	s.rotation = -0.14
	s.position = Vector2(spot * T) + Vector2(26, 18 if not Data.is_outdoor(String(f["at"])) else 4)
	add_child(s)
	_notes.append([s.position, String(f["t"])])


## The caption for something of yours beside the player, or "".
func note_near(p: Vector2) -> String:
	for n in _notes:
		if (n[0] as Vector2).distance_to(p) < CLOSE:
			return String(n[1])
	return ""
