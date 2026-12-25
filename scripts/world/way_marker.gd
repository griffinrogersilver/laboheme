extends Node2D
## Day 248: a small gold arrow over the place the first steps are sending you, or, when that's off the
## screen, at the edge of it, pointing the way (systems/first_steps.gd). Gone once you know your way.

const T := 16
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const GOLD := Color(1.0, 0.82, 0.36)

var world: Node = null
var _t := 0.0


func _ready() -> void:
	z_index = 9


func _process(delta: float) -> void:
	_t += delta
	var loc := FirstSteps.target()
	visible = loc != "" and world != null and world.player != null and world.spots.has(loc) and Game.ui_lock == 0
	if visible:
		queue_redraw()


func _draw() -> void:
	var loc := FirstSteps.target()
	if world == null or world.player == null or not world.spots.has(loc):
		return   # the train left between one look and the next
	var to := Vector2(world.spots[loc] * T) + Vector2(8, 0)
	var cam: Camera2D = world.player.camera
	var half := get_viewport_rect().size / cam.zoom / 2.0
	var mid := cam.get_screen_center_position()
	var room := Rect2(mid - half, half * 2.0).grow_individual(-16, -34, -16, -42)   # clear of the words at the top and the prompt below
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
