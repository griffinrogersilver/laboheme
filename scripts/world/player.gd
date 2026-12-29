extends Node2D
## The player character: walks with WASD/arrows, interacts with E / Space.

const NameTag = preload("res://scripts/world/name_tag.gd")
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
	z_index = 2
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
	_body_language(delta)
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


# --- day 250: the body says it first --------------------------------------------------------------------------------------
# Before a bar turns red you can see it: a stomach that growls, a yawn, a shiver, shoulders that drop.

const SAYS := {"hunger": "grumble", "energy": "yawn", "social": "…", "inspiration": "hm", "health": "cough"}
const SOON := 47.0          # a bar turns orange at 40
var _body_t := 6.0
var _body_word: Label = null
var _sagging := false


## What the body has to say about it: the lowest need that's getting low, or "".
static func body_says() -> String:
	var low := ""
	var v := SOON
	for k in SAYS:
		if float(Game.needs.get(k, 100.0)) < v:
			v = float(Game.needs[k])
			low = k
	return low


func _body_language(delta: float) -> void:
	_body_t -= delta
	if _body_word != null and _body_word.visible:
		_body_word.position.y -= delta * 5.0
		_body_word.modulate.a = clampf(_body_t - 8.0, 0.0, 1.0)
		if _body_t < 8.0:
			_body_word.visible = false
	_sagging = not seated and (float(Game.needs["energy"]) < SOON - 7.0 or float(Game.needs["health"]) < SOON - 7.0)
	if not seated:
		_sprite.scale.y = 0.94 if _sagging else 1.0
		_sprite.position.x = 0.5 * signf(sin(Time.get_ticks_msec() / 60.0)) if float(Game.needs["health"]) < SOON - 7.0 else 0.0      # a shiver
	if _body_t > 0.0 or Game.ui_lock > 0:
		return
	var k := body_says()
	_body_t = 11.0
	if k == "":
		return
	if _body_word == null:
		_body_word = NameTag.speech(Color(0.95, 0.88, 0.75))
		_body_word.add_theme_font_size_override("font_size", 5)
		add_child(_body_word)
	NameTag.say_over(_body_word, String(SAYS[k]), Vector2(0, 0), 9999.0)
	_body_word.position = Vector2(-_body_word.size.x / 2.0, -28)
	_body_word.modulate.a = 1.0
	_body_word.visible = true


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
		var hand: Dictionary = world.at_hand(position)   # day 250: one answer, the same as the prompt's
		if hand.is_empty() or hand["kind"] == "later":
			return
		if hand["kind"] == "table":
			sit(world.table_layer.your_position())
			Events.location_opened.emit("your_table")
		elif hand["kind"] == "npc":
			hand["npc"].face(position)
			Events.dialogue_requested.emit(hand["npc"].npc_id)
		else:
			Events.location_opened.emit(hand["loc"])
		get_viewport().set_input_as_handled()
