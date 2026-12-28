extends Node2D
## The player character: walks with WASD/arrows, interacts with E / Space.

const SPEED := 64.0
const FEET := [Vector2(-4, 4), Vector2(4, 4), Vector2(-4, 7), Vector2(4, 7)]

var world  # the World node (untyped so its methods resolve at runtime)
var _sprite: Sprite2D
var _frames: Array = []
var _anim := 0.0
var camera: Camera2D
var seated := false      # day 250: in a chair, until you move


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.offset = Vector2(0, -6)
	add_child(Pixel.shadow_node())   # day 211
	add_child(_sprite)
	camera = Camera2D.new()
	camera.zoom = Vector2(2, 2)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)
	z_index = 3
	refresh_look()


func setup_camera_limits(size_px: Vector2) -> void:
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(size_px.x)
	camera.limit_bottom = int(size_px.y)


func refresh_look() -> void:
	_frames = Pixel.character_frames(Game.look)
	_sprite.texture = _frames[0]


func _process(delta: float) -> void:
	if Game.ui_lock > 0 or not Game.running:
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir == Vector2.ZERO:
		_sprite.texture = _frames[0]
		return
	if seated or _blocked(position):
		get_up()
	var step := dir * SPEED * delta
	# Slide along walls: try each axis independently.
	if not _blocked(position + Vector2(step.x, 0)):
		position.x += step.x
	if not _blocked(position + Vector2(0, step.y)):
		position.y += step.y
	if dir.x != 0.0:
		_sprite.flip_h = dir.x < 0.0
	_anim += delta * 8.0
	_sprite.texture = _frames[int(_anim) % 2]


## Day 243: down in your chair until you move.
func sit(at: Vector2) -> void:
	position = at
	seated = true
	_sprite.scale.y = 0.88


## Day 250: up, and clear of whatever you were in. A chair puts your feet under the table, and nothing
## walks out of something solid: for a week nobody who sat down could leave. So before any step, if your
## feet are in anything at all, you're put back on the nearest open ground.
func get_up() -> void:
	seated = false
	_sprite.scale.y = 1.0
	if _blocked(position):
		var t: Vector2i = world.tile_of(position)
		if world.is_solid_tile(t):
			t = world._nearest_walkable(t)
		position = world.standing_at(t)


func _blocked(p: Vector2) -> bool:
	for f in FEET:
		if world.is_solid_at(p + f):
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if Game.ui_lock > 0 or not Game.running:
		return
	if event.is_action_pressed("interact"):
		if world.at_your_table(position):   # day 243: your own chair comes before the neighbours
			sit(world.table_layer.your_position())
			Events.location_opened.emit("your_table")
			get_viewport().set_input_as_handled()
			return
		var npc = world.npc_near(position)
		if npc != null:
			npc.face(position)
			Events.dialogue_requested.emit(npc.npc_id)
			get_viewport().set_input_as_handled()
			return
		var loc: String = world.location_near(position)
		if loc != "":
			Events.location_opened.emit(loc)
			get_viewport().set_input_as_handled()
