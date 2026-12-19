extends Node2D
## An inhabitant of the quarter. Follows a daily routine (data/schedules.json): walks a real
## route between doors when its routine changes, idles around its current spot, sleeps "off"
## the streets at night, and can be talked to.

const T := 16
const WANDER_SPEED := 22.0
const WALK_SPEED := 42.0

var npc_id := ""
var world  # the World node (untyped so its methods resolve at runtime)
var home := Vector2i.ZERO      # tile the NPC idles around
var loc_id := ""               # current routine location, or "off"
var path: Array = []           # tiles still to walk (route between locations)
var _hide_on_arrival := false
var _sprite: Sprite2D
var _frames: Array = []
var _target := Vector2.ZERO
var _wait := 0.0
var _anim := 0.0
var _name_label: Label
var _talk_pause := 0.0


func _ready() -> void:
	var data: Dictionary = Data.npcs.get(npc_id, {})
	_frames = Pixel.character_frames(data.get("look", {}))
	_sprite = Sprite2D.new()
	_sprite.texture = _frames[0]
	_sprite.offset = Vector2(0, -6)
	add_child(_sprite)
	_name_label = Label.new()
	_name_label.text = data.get("name", npc_id)
	_name_label.add_theme_font_size_override("font_size", 5)
	_name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.6) if data.get("historical", false) else Color(0.85, 0.9, 1))
	_name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_name_label.add_theme_constant_override("outline_size", 2)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.size = Vector2(80, 8)
	_name_label.position = Vector2(-40, -24)
	add_child(_name_label)
	z_index = 2
	_target = position
	_wait = randf_range(0.5, 3.0)


static func tile_center(t: Vector2i) -> Vector2:
	return Vector2(t * T) + Vector2(T / 2.0, T / 2.0)


## Is the NPC out in the streets (and so can be talked to)?
func is_present() -> bool:
	return visible


## Start walking a route; `hide_at_end` makes the NPC go indoors (asleep) on arrival.
func walk_route(route: Array, hide_at_end: bool) -> void:
	path = route.duplicate()
	_hide_on_arrival = hide_at_end
	_wait = 0.0
	visible = true


## Jump straight to a spot (used after long time skips such as sleeping).
func place_at(t: Vector2i, present: bool) -> void:
	path.clear()
	home = t
	position = tile_center(t)
	_target = position
	visible = present


func _process(delta: float) -> void:
	# Name tags appear only when the player is close, so crowded doorways stay readable.
	if world.player != null:
		_name_label.visible = world.player.position.distance_to(position) < 40.0
	if Game.ui_lock > 0 or not Game.running or not visible:
		return
	if _talk_pause > 0.0:
		_talk_pause -= delta
		_sprite.texture = _frames[0]
		return
	if not path.is_empty():
		_follow_path(delta)
		return
	if _wait > 0.0:
		_wait -= delta
		_sprite.texture = _frames[0]
		if _wait <= 0.0:
			_pick_target()
		return
	var to := _target - position
	if to.length() < 1.0:
		_wait = randf_range(1.5, 5.0)
		return
	var step := to.normalized() * WANDER_SPEED * delta
	var next := position + step
	if world.is_solid_at(next + Vector2(0, 4)):
		_wait = randf_range(0.5, 2.0)
		return
	_step_to(next, step, delta)


func _follow_path(delta: float) -> void:
	var goal := tile_center(path[0])
	var to := goal - position
	var dist := to.length()
	var move := WALK_SPEED * delta
	if dist <= move:
		position = goal
		var reached: Vector2i = path.pop_front()
		if path.is_empty():
			home = reached
			_target = position
			_wait = randf_range(1.0, 3.0)
			if _hide_on_arrival:
				visible = false
		return
	_step_to(position + to / dist * move, to, delta)


func _step_to(next: Vector2, dir: Vector2, delta: float) -> void:
	position = next
	_sprite.flip_h = dir.x < 0
	_anim += delta * 6.0
	_sprite.texture = _frames[int(_anim) % 2]


func _pick_target() -> void:
	for i in 8:
		var t := home + Vector2i(randi_range(-3, 3), randi_range(-1, 1))
		if not world.is_solid_tile(t):
			_target = tile_center(t)
			return
	_target = position


func face(p: Vector2) -> void:
	_sprite.flip_h = p.x < position.x
	_wait = 3.0
	_talk_pause = 3.0
