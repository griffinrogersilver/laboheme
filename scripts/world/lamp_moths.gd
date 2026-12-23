extends Node2D
## Day 224: on warm nights, moths circle the street lamps.

const T := 16
var world: Node = null
var lamps: Array = []   # lamp positions in world pixels
var _t := 0.0


func setup(w: Node) -> void:
	world = w
	z_index = 3
	lamps.clear()
	if world == null or world.scene == null:
		return
	for y in world.scene.height():
		for x in world.scene.width():
			if world.scene.char_at(Vector2i(x, y)) == "L":
				lamps.append(Vector2(x * T + 8, y * T - 2))
	queue_redraw()


func active() -> bool:
	var per := int(Data.weather.get("days_per_season", 14))
	var season := int((Game.day - 1) / per) % 4
	var h := Game.minute / 60
	return (season == 1 or (season == 0 and h >= 22)) and (h >= 21 or h < 4) and not ["rain", "storm"].has(Game.weather)


func _process(delta: float) -> void:
	if not active():
		if _t != 0.0:
			_t = 0.0
			queue_redraw()
		return
	_t += delta
	queue_redraw()


func moth_positions() -> Array:
	var out := []
	for i in lamps.size():
		var c: Vector2 = lamps[i]
		for k in 3:
			var a := _t * (2.2 + k * 0.7) + i * 1.3 + k * 2.1
			out.append(c + Vector2(cos(a) * (4.0 + k * 1.5), sin(a * 1.3) * (3.0 + k)))
	return out


func _draw() -> void:
	if not active():
		return
	for p in moth_positions():
		draw_rect(Rect2((p as Vector2).floor(), Vector2(1, 1)), Color(0.95, 0.92, 0.8, 0.9))
