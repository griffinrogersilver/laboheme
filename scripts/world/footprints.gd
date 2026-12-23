extends Node2D
## Day 216: footprints. When it snows, you leave a trail of prints behind you that fade after a
## while; in the rain, wet prints that fade faster.

const STEP := 7.0
const LIFE_SNOW := 30.0
const LIFE_RAIN := 6.0

var world: Node = null
var prints: Array = []   # {pos, age, left, life}
var _last := Vector2.INF
var _left := false


func setup(w: Node) -> void:
	world = w
	prints.clear()
	_last = Vector2.INF
	queue_redraw()


func kind() -> String:
	if Game.weather == "snow":
		return "snow"
	if ["rain", "storm"].has(Game.weather):
		return "rain"
	return ""


func step_at(p: Vector2, delta: float) -> void:
	var k := kind()
	for f in prints:
		f["age"] = float(f["age"]) + delta
	prints = prints.filter(func(f): return float(f["age"]) < float(f["life"]))
	if k != "" and (_last == Vector2.INF or p.distance_to(_last) >= STEP):
		_left = not _left
		prints.append({"pos": p + Vector2(-2 if _left else 2, 0), "age": 0.0, "left": _left, "life": LIFE_SNOW if k == "snow" else LIFE_RAIN, "kind": k})
		_last = p
		if prints.size() > 120:
			prints.pop_front()
	queue_redraw()


func _process(delta: float) -> void:
	if world == null or world.player == null:
		return
	if kind() == "" and prints.is_empty():
		return
	step_at(world.player.position, delta)


func _draw() -> void:
	for f in prints:
		var a := 1.0 - float(f["age"]) / float(f["life"])
		var c := Color(0.62, 0.66, 0.78, 0.7 * a) if f["kind"] == "snow" else Color(0.18, 0.2, 0.26, 0.35 * a)
		var p: Vector2 = (f["pos"] as Vector2).floor()
		draw_rect(Rect2(p, Vector2(2, 3)), c)
