extends Node2D
## Day 209: the season on the ground. Autumn leaves in the gutters and a few blowing along,
## snow on the roofs all winter and on the cobbles when it has been snowing, blossom petals
## under the trees in spring. Drawn over the street and the façades, under the people; it
## redraws itself when the season, the weather or the scene changes. Looks only.

const T := 16
const Weather = preload("res://scripts/systems/weather.gd")

var world
var _key := ""
var _flying: Array = []    # drifting autumn leaves: {pos: Vector2, vel: Vector2, col: Color}
var _check := 0.0


func _ready() -> void:
	z_index = 0


func setup(w) -> void:
	world = w
	_key = ""
	_refresh()


func season() -> String:
	return String(Weather.season()).to_lower()


func _refresh() -> void:
	if world == null or world.scene == null:
		return
	var key := "%s|%s|%s|%s" % [world.scene.id, Game.era_id, season(), Game.weather]
	if key == _key:
		return
	_key = key
	_flying.clear()
	if season() == "autumn":
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(key)
		for i in 10:
			_flying.append({"pos": Vector2(rng.randf_range(0, world.scene.width() * T), rng.randf_range(0, world.scene.height() * T)),
				"vel": Vector2(rng.randf_range(12, 26), rng.randf_range(-4, 8)), "col": _leaf(rng)})
	queue_redraw()


func _process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 2.0
		_refresh()
	if _flying.is_empty() or world == null:
		return
	var w: float = world.scene.width() * T
	for l in _flying:
		var p: Vector2 = l["pos"] + (l["vel"] as Vector2) * delta + Vector2(0, sin(p_time() + (l["pos"] as Vector2).x) * 6.0 * delta)
		if p.x > w + 8:
			p.x = -8
		l["pos"] = p
	queue_redraw()


func p_time() -> float:
	return Time.get_ticks_msec() / 1000.0


func _leaf(rng: RandomNumberGenerator) -> Color:
	return [Color(0.8, 0.45, 0.15), Color(0.65, 0.3, 0.12), Color(0.85, 0.65, 0.2), Color(0.55, 0.35, 0.18)][rng.randi() % 4]


## Ground tiles that take a scatter: open street, quay and grass.
func _ground_tiles() -> Array:
	var out: Array = []
	var sc = world.scene
	for y in sc.height():
		for x in sc.width():
			var kind: String = sc.tile_at(x, y)[0]
			if not sc.is_solid(Vector2i(x, y)) and ["street", "quay", "grass", "floor", "pavement", "kerb"].has(kind):
				out.append(Vector2i(x, y))
	return out


func _draw() -> void:
	if world == null or world.scene == null:
		return
	var s := season()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(_key)
	if s == "winter":
		# Snow lies on every roof all winter: a white cap along each building's top edge.
		for b in world.scene.buildings:
			var x0 := int(b["x"]) * T
			var y0 := int(b["y"]) * T
			var bw := int(b.get("w", 4)) * T
			draw_rect(Rect2(x0, y0, bw, 3), Color(0.96, 0.97, 1.0))
			for i in range(0, bw, 5):
				draw_rect(Rect2(x0 + i, y0 + 3, 2, rng.randi_range(0, 2)), Color(0.96, 0.97, 1.0))
		if Game.weather == "snow":
			for t in _ground_tiles():
				# A dusting, not slabs: a few soft drifts and loose flecks between the cobbles.
				var base := Vector2(t * T)
				if rng.randf() < 0.3:
					# A little pixel drift caught against the cobbles: light on top, shadow below.
					var p := (base + Vector2(rng.randi_range(1, 8), rng.randi_range(4, 12))).floor()
					var w := rng.randi_range(5, 8)
					draw_rect(Rect2(p + Vector2(2, 0), Vector2(w - 4, 1)), Color(1.0, 1.0, 1.0))
					draw_rect(Rect2(p + Vector2(0, 1), Vector2(w, 1)), Color(0.94, 0.95, 0.99))
					draw_rect(Rect2(p + Vector2(1, 2), Vector2(w - 2, 1)), Color(0.78, 0.8, 0.88))
				for k in rng.randi_range(1, 4):
					draw_rect(Rect2(base + Vector2(rng.randi_range(0, 15), rng.randi_range(0, 15)), Vector2(1, 1)), Color(0.96, 0.97, 1.0, 0.8))
	if ["rain", "storm"].has(Game.weather):
		# Day 210: puddles in the gutters and on the quays, the sky caught in them.
		for t in _ground_tiles():
			if world.scene.tile_at(t.x, t.y)[0] != "grass" and rng.randf() < 0.07:
				var p := (Vector2(t * T) + Vector2(rng.randi_range(1, 7), rng.randi_range(5, 12))).floor()
				var w := rng.randi_range(6, 9)
				draw_rect(Rect2(p + Vector2(1, 0), Vector2(w - 2, 1)), Color(0.28, 0.32, 0.4, 0.85))
				draw_rect(Rect2(p + Vector2(0, 1), Vector2(w, 2)), Color(0.32, 0.37, 0.46, 0.85))
				draw_rect(Rect2(p + Vector2(2, 1), Vector2(3, 1)), Color(0.6, 0.66, 0.75, 0.8))   # the sky in it
	if s == "autumn":
		for t in _ground_tiles():
			if rng.randf() < 0.22:
				for k in rng.randi_range(1, 3):
					var p := Vector2(t * T) + Vector2(rng.randf_range(1, 14), rng.randf_range(1, 14))
					draw_rect(Rect2(p, Vector2(2, 1)), _leaf(rng))
		for l in _flying:
			draw_rect(Rect2(l["pos"], Vector2(2, 2)), l["col"])
	elif s == "spring":
		for t in _ground_tiles():
			if world.scene.tile_at(t.x, t.y)[0] == "grass" and rng.randf() < 0.15:
				var p := Vector2(t * T) + Vector2(rng.randf_range(1, 14), rng.randf_range(1, 14))
				draw_rect(Rect2(p, Vector2(1, 1)), Color(0.98, 0.8, 0.86))
				draw_rect(Rect2(p + Vector2(3, 2), Vector2(1, 1)), Color(0.98, 0.9, 0.92))
