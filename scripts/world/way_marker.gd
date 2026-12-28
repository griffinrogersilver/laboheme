extends Node2D
## Day 248: a small gold arrow over the place the first steps are sending you, or, when that's off the
## screen, at the edge of it, pointing the way (systems/first_steps.gd).
## Day 250: and after that, over the next thing in the story you're following (systems/goals.gd). People
## liked being pointed at the café. If it's a person, it's over their head. Settings can switch it off.

const T := 16
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const GOLD := Color(1.0, 0.82, 0.36)
const EVERY := 0.5          # how often it asks where; working that out takes a moment

var world: Node = null
var _t := 0.0
var _ask := 0.0
var _loc := ""
var _who := ""


func _ready() -> void:
	z_index = 9


## The place being pointed at, for its name to be in gold.
func loc() -> String:
	return _loc


func ask() -> void:
	_loc = ""
	_who = ""
	if not Game.way.is_empty():      # you asked the way to something (systems/ways.gd)
		_loc = Game.way["loc"] if world != null and world.spots.has(Game.way["loc"]) else ""
		return
	if FirstSteps.on():
		_loc = FirstSteps.target()
		if _loc == "" and FirstSteps.hides("objectives"):
			return
	if _loc == "" and Game.show_way:
		var pid := Goals.followed()
		if pid != "":
			_loc = Goals.walk_to(pid)
			_who = String(Goals.place(pid).get("npc", ""))
	if world == null or not world.spots.has(_loc):
		_loc = ""


func _process(delta: float) -> void:
	_t += delta
	_ask -= delta
	if _ask <= 0.0:
		_ask = EVERY
		ask()
	visible = world != null and world.player != null and Game.ui_lock == 0 and target() != Vector2.INF
	if visible:
		queue_redraw()


## Where the arrow's point goes, or INF when there's nowhere in particular.
func target() -> Vector2:
	if world == null:
		return Vector2.INF
	if _who != "":
		for n in world.npc_nodes:
			if is_instance_valid(n) and n.npc_id == _who and n.visible:
				return n.position + Vector2(0, -16)
	if _loc != "" and world.spots.has(_loc):   # the train may have left between one look and the next
		return Vector2(world.spots[_loc] * T) + Vector2(8, 0)
	return Vector2.INF


func _draw() -> void:
	var to := target()
	if to == Vector2.INF or world.player == null:
		return
	if to.distance_to(world.player.position) < 26.0:
		return   # you're there
	var cam: Camera2D = world.player.camera
	var half := get_viewport_rect().size / cam.zoom / 2.0
	var mid := cam.get_screen_center_position()
	var room := Rect2(mid - half, half * 2.0).grow_individual(-16, -40, -16, -46)   # clear of the words at the top and the prompt below
	if room.has_point(to):
		_arrow(to + Vector2(0, -8.0 - absf(sin(_t * 4.0)) * 4.0), PI / 2.0)
	else:
		var at := to.clamp(room.position, room.end)
		_arrow(at, (to - at).angle())


func _arrow(at: Vector2, angle: float) -> void:
	draw_set_transform(at, angle)
	for o in [[2.0, Color(0, 0, 0, 0.7)], [0.0, GOLD]]:
		var g: float = o[0]
		draw_colored_polygon(PackedVector2Array([Vector2(7 + g, 0), Vector2(-3 - g, -6 - g), Vector2(-1, 0), Vector2(-3 - g, 6 + g)]), o[1])
	draw_set_transform(Vector2.ZERO)
