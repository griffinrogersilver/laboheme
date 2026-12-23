extends Node2D
## Day 229: mist on the river. On autumn and winter mornings, and on cool spring dawns, a low
## mist lies on the water and the banks, and burns off by mid-morning.

const T := 16
var world: Node = null
var water: Array = []
var _t := 0.0


func setup(w: Node) -> void:
	world = w
	z_index = 1
	water.clear()
	if world == null or world.scene == null:
		return
	for y in world.scene.height():
		for x in world.scene.width():
			if world.scene.tile_at(x, y)[0] == "water":
				water.append(Vector2i(x, y))
	queue_redraw()


## 0 to 1: how thick the mist is now.
func thickness() -> float:
	if water.is_empty() or ["rain", "storm"].has(Game.weather):
		return 0.0
	var per := int(Data.weather.get("days_per_season", 14))
	var season := int((Game.day - 1) / per) % 4
	if season == 1:
		return 0.0
	var h := float(Game.minute) / 60.0
	var top := 0.8 if season != 0 else 0.5
	if h < 5.0 or h >= 11.0:
		return 0.0
	if h < 8.0:
		return top
	return top * (11.0 - h) / 3.0   # burning off


func _process(delta: float) -> void:
	var k := thickness()
	if k <= 0.0:
		if _t != 0.0:
			_t = 0.0
			queue_redraw()
		return
	_t += delta
	queue_redraw()


func _draw() -> void:
	var k := thickness()
	if k <= 0.0:
		return
	for t in water:
		var wob := sin(_t * 0.4 + t.x * 0.6 + t.y * 1.3)
		var a := k * (0.22 + 0.1 * wob)
		draw_rect(Rect2(Vector2(t * T) + Vector2(wob * 3.0, -4), Vector2(T, T + 4)), Color(0.9, 0.92, 0.96, a))
