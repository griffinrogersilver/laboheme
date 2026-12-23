extends Node2D
## Day 214: a life's own animal (data/pets.json) trots after the player: Hemingway's cat F. Puss,
## Stein's poodle Basket, Dalí's ocelot Babou, Colette's Chartreux. Added by world.gd when the
## life (or later chapter) has one.

const PATH := "res://data/pets.json"
const KEEP := 18.0   # how close it likes to stay

static var _cfg: Dictionary = {}

var world: Node = null
var info: Dictionary = {}
var _sprite: Sprite2D
var _label: Label
var _anim := 0.0


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


## This life's pet, or {}: the life's own key in its era, or "life_era" in a later chapter.
static func mine() -> Dictionary:
	var lives: Dictionary = cfg().get("lives", {})
	var native := String(Data.characters.get(Game.character_id, {}).get("era", ""))
	if Game.era_id == native and lives.has(Game.character_id):
		return lives[Game.character_id]
	return lives.get("%s_%s" % [Game.character_id, Game.era_id], {})


func setup(w: Node, p: Dictionary) -> void:
	world = w
	info = p
	z_index = 2
	_sprite = Sprite2D.new()
	_sprite.texture = texture(p)
	_sprite.offset = Vector2(0, -3)
	add_child(Pixel.shadow_node(1.0))
	add_child(_sprite)
	_label = Label.new()
	_label.text = String(p.get("name", ""))
	_label.add_theme_font_size_override("font_size", 5)
	_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1))
	_label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.06))
	_label.add_theme_constant_override("outline_size", 2)
	_label.size = Vector2(60, 8)
	_label.position = Vector2(-30, 2)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	if world != null and world.player != null:
		position = world.player.position + Vector2(-KEEP, 4)


static func texture(p: Dictionary) -> ImageTexture:
	var img := Image.create(12, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Color(String(p.get("coat", "#808080")))
	var dark := c.darkened(0.35)
	if String(p.get("kind", "cat")) == "dog":
		for x in range(3, 10):
			for y in range(3, 6):
				img.set_pixel(x, y, c)
		for q in [Vector2i(1, 2), Vector2i(2, 2), Vector2i(1, 3), Vector2i(2, 3), Vector2i(0, 3), Vector2i(2, 1), Vector2i(1, 1), Vector2i(10, 2), Vector2i(11, 1)]:
			img.set_pixelv(q, c)   # a poodle's topknot and tail pom
		for x in [3, 4, 8, 9]:
			img.set_pixel(x, 6, dark)
			img.set_pixel(x, 7, dark)
	else:
		for x in range(3, 10):
			for y in range(4, 6):
				img.set_pixel(x, y, c)
		for q in [Vector2i(1, 3), Vector2i(2, 3), Vector2i(1, 4), Vector2i(2, 4), Vector2i(1, 2), Vector2i(2, 2)]:
			img.set_pixelv(q, c)
		for x in [3, 4, 8, 9]:
			img.set_pixel(x, 6, dark)
		for q in [Vector2i(10, 3), Vector2i(11, 2), Vector2i(11, 1)]:
			img.set_pixelv(q, c)
		if p.get("spots", false):
			for q in [Vector2i(4, 4), Vector2i(6, 5), Vector2i(8, 4), Vector2i(5, 5)]:
				img.set_pixelv(q, dark)
	img.set_pixel(1, 3, Color(0.1, 0.1, 0.1))   # an eye
	return ImageTexture.create_from_image(img)


func _process(delta: float) -> void:
	if world == null or world.player == null:
		return
	var target: Vector2 = world.player.position + Vector2(-KEEP if world.player.position.x >= position.x else KEEP, 4)
	var to := target - position
	var moving := to.length() > 3.0
	if moving:
		position += to.normalized() * minf(to.length(), maxf(30.0, to.length() * 2.5) * delta)
		_sprite.flip_h = to.x > 0.0
		_anim += delta
		_sprite.offset.y = -3.0 - (1.0 if fmod(_anim, 0.3) < 0.15 else 0.0)
	_label.visible = not moving
