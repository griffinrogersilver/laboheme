extends Node2D
## An inhabitant of the quarter. Follows a daily routine (data/schedules.json): walks a real
## route between doors when its routine changes, idles around its current spot, sleeps "off"
## the streets at night, and can be talked to.

const T := 16
const WANDER_SPEED := 22.0
const WALK_SPEED := 42.0
const WITH_YOU := 76.0         # day 250: showing you round, a little quicker than you walk

const NameTag = preload("res://scripts/world/name_tag.gd")
const ActivityProps = preload("res://scripts/art/activity_props.gd")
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
var activity := ""             # day 209: what they're doing while they stand about
var _activity: Sprite2D
var _smoke: Sprite2D
var _smoke_t := 0.0
var led := false               # showing you round (friend_walk.gd): their own day can wait
var busy := false              # doing it first, for you to see
var inside := false            # day 250: gone in; the place's menu has them
var seated := false            # day 243: in a chair at your table
const SEATED := 0.88           # as the terraces draw their customers


func _ready() -> void:
	var data: Dictionary = Data.npcs.get(npc_id, {})
	_frames = Pixel.character_frames(data.get("look", {}))
	_sprite = Sprite2D.new()
	_sprite.texture = _frames[0]
	_sprite.offset = Vector2(0, -6)
	add_child(Pixel.shadow_node())   # day 211
	add_child(_sprite)
	_name_label = NameTag.person(data.get("name", npc_id), data.get("historical", false))
	add_child(_name_label)
	z_index = 2
	activity = String(data.get("activity", ""))
	if ActivityProps.KINDS.has(activity):
		_activity = Sprite2D.new()
		_activity.texture = ActivityProps.texture(activity)
		_activity.position = ActivityProps.offset(activity)
		_activity.visible = false
		add_child(_activity)
		if ActivityProps.SMOKES.has(activity):
			var puff := Image.create(3, 3, false, Image.FORMAT_RGBA8)
			puff.fill(Color(0.85, 0.85, 0.85, 0.7))
			_smoke = Sprite2D.new()
			_smoke.texture = ImageTexture.create_from_image(puff)
			add_child(_smoke)
	_target = position
	_wait = randf_range(0.5, 3.0)


static func tile_center(t: Vector2i) -> Vector2:
	return Vector2(t * T) + Vector2(T / 2.0, T / 2.0)


## Is the NPC out in the streets (and so can be talked to)?
func is_present() -> bool:
	return visible


## Start walking a route; `hide_at_end` makes the NPC go indoors (asleep) on arrival.
func walk_route(route: Array, hide_at_end: bool) -> void:
	stand()
	path = route.duplicate()
	_hide_on_arrival = hide_at_end
	_wait = 0.0
	visible = true


## Jump straight to a spot (used after long time skips such as sleeping).
## Day 243: sits down at `at` and stays there until the next walk.
func sit(at: Vector2, left: bool) -> void:
	path.clear()
	seated = true
	visible = true
	position = at
	_target = at
	_sprite.texture = _frames[0]
	_sprite.scale.y = SEATED
	_sprite.flip_h = left
	if _activity != null:
		_activity.visible = false
	if _smoke != null:
		_smoke.visible = false


func stand() -> void:
	if seated:
		seated = false
		_sprite.scale.y = 1.0
		_sprite.position.y = 0.0


func place_at(t: Vector2i, present: bool) -> void:
	stand()
	path.clear()
	home = t
	position = tile_center(t)
	_target = position
	visible = present


## Close by, and not printed over somebody closer (day 250).
func _shows_name() -> bool:
	if led:
		return true
	var me: Vector2 = world.player.position
	if me.distance_to(position) >= 40.0:
		return false
	var near = world.npc_near(me)
	if near == null or near == self:
		return true
	return not seated and (absf(near.position.x - position.x) > 48.0 or absf(near.position.y - position.y) > 10.0)


func _process(delta: float) -> void:
	# Name tags appear only when the player is close, so crowded doorways stay readable.
	if world.player != null:
		_name_label.visible = _shows_name()
	if Game.ui_lock > 0 or not Game.running or not visible:
		return
	if seated:   # leaning in to say something, now and then
		_act_t += delta
		_sprite.position.y = -1.0 if fmod(_act_t + hash(npc_id) % 7, 5.0) < 0.35 else 0.0
		return
	_show_activity(delta)
	if led and path.is_empty():
		_sprite.texture = _frames[int(Time.get_ticks_msec() / 260) % 2 if busy else 0]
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


## Day 209: the easel, sketchbook, glass or pipe shows only while the person stands still.
func is_idle() -> bool:
	return path.is_empty() and (_wait > 0.0 or _talk_pause > 0.0)


func _show_activity(delta: float) -> void:
	if _activity == null:
		return
	var idle := is_idle()
	_activity.visible = idle
	_activity.position = ActivityProps.offset(activity) * Vector2(-1 if _sprite.flip_h else 1, 1)
	_animate_activity(delta, idle)
	if _smoke != null:
		_smoke_t = fmod(_smoke_t + delta, 2.0)
		_smoke.visible = idle
		_smoke.position = _activity.position + Vector2(2, -4 - _smoke_t * 6.0)
		_smoke.modulate.a = 1.0 - _smoke_t / 2.0


## Day 211: small movements while people do their thing: musicians tap a foot and notes rise,
## readers turn the page, drinkers lift the glass, photographers' flashes go off.
var _act_t := 0.0
var _note: Label = null


func _animate_activity(delta: float, idle: bool) -> void:
	_act_t += delta
	_sprite.position.y = 0.0
	_activity.modulate = Color(1, 1, 1)
	if not idle:
		if _note != null:
			_note.visible = false
		return
	match activity:
		"guitar", "trumpet":
			_sprite.position.y = -1.0 if fmod(_act_t, 0.5) < 0.25 else 0.0
			if _note == null:
				_note = Label.new()
				_note.text = "♪"
				_note.add_theme_font_size_override("font_size", 6)
				_note.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
				add_child(_note)
			var k := fmod(_act_t, 1.6) / 1.6
			_note.visible = true
			_note.position = _activity.position + Vector2(4.0 + sin(_act_t * 3.0) * 2.0, -10.0 - k * 10.0)
			_note.modulate.a = 1.0 - k
		"newspaper", "book", "letter", "notebook", "sketchbook":
			_activity.position.y += -1.0 if fmod(_act_t, 7.0) < 0.3 else 0.0   # turning the page
		"glass":
			_activity.position.y += -3.0 if fmod(_act_t, 6.0) < 0.6 else 0.0   # a sip
		"camera":
			if fmod(_act_t, 9.0) < 0.12:
				_activity.modulate = Color(2.0, 2.0, 1.8)   # the flash
		"easel":
			_sprite.position.y = -0.5 if fmod(_act_t, 2.2) < 0.2 else 0.0   # stepping back to look


func _follow_path(delta: float) -> void:
	var goal := tile_center(path[0])
	var to := goal - position
	var dist := to.length()
	var move := (WITH_YOU if led else WALK_SPEED) * delta
	if dist <= move:
		position = goal
		var reached: Vector2i = path.pop_front()
		if path.is_empty():
			home = reached
			_target = position
			_wait = randf_range(1.0, 3.0)
			if _hide_on_arrival:
				visible = false
			else:
				world.take_seat(self)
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
		if not world.is_solid_tile(t) and not world.is_reserved(t):
			_target = tile_center(t)
			return
	_target = position


func face(p: Vector2) -> void:
	_sprite.flip_h = p.x < position.x
	if seated:
		return
	_wait = 3.0
	_talk_pause = 3.0
