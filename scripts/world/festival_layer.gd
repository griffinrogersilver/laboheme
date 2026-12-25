extends Node2D
## Day 211: the street dressed for a festival (systems/festivals.gd): tricolour bunting across
## the street and fireworks after dark on the Fourteenth of July, confetti in the gutters at
## Mi-Carême, sprigs of lily of the valley on the First of May, a candle in the windows at
## Christmas. Drawn above the façades, like the season layer.

const T := 16
const Festivals = preload("res://scripts/systems/festivals.gd")

var world: Node = null
var rng := RandomNumberGenerator.new()
var _key := ""
var _check := 0.0
var _rockets: Array = []   # {pos, vel, life, color, burst}
var _launch := 0.0


func setup(w: Node) -> void:
	world = w
	_key = ""
	_rockets.clear()
	_refresh()


func _refresh() -> void:
	var k := "%s|%s|%d" % [Game.scene_id, Game.era_id, Game.day]
	if k != _key:
		_key = k
		queue_redraw()


func fireworks_on() -> bool:
	var h := Game.minute / 60
	return Festivals.decor() == "bunting" and (h >= 22 or h < 1)


func _process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 2.0
		_refresh()
	if not fireworks_on() and _rockets.is_empty():
		return
	if fireworks_on():
		_launch -= delta
		if _launch <= 0.0 and world != null:
			_launch = rng.randf_range(0.6, 1.4)
			# launched where the player can see them: from below the view, bursting above it
			var px: float = world.player.position.x if world.player != null else world.scene.width() * T * 0.5
			var py: float = world.player.position.y if world.player != null else world.scene.height() * T * 0.5
			var x := clampf(px + rng.randf_range(-220.0, 220.0), 20.0, world.scene.width() * T - 20.0)
			var c: Color = [Color(0.2, 0.35, 0.9), Color(0.95, 0.95, 0.95), Color(0.9, 0.2, 0.2), Color(1.0, 0.85, 0.3)][rng.randi() % 4]
			_rockets.append({"pos": Vector2(x, py + 120.0), "vel": Vector2(rng.randf_range(-10, 10), -rng.randf_range(150, 200)), "life": rng.randf_range(1.0, 1.5), "color": c, "burst": -1.0})
	for r in _rockets:
		if float(r["burst"]) < 0.0:
			r["pos"] = (r["pos"] as Vector2) + (r["vel"] as Vector2) * delta
			r["life"] = float(r["life"]) - delta
			if float(r["life"]) <= 0.0:
				r["burst"] = 0.0
		else:
			r["burst"] = float(r["burst"]) + delta
	_rockets = _rockets.filter(func(r): return float(r["burst"]) < 1.2)
	queue_redraw()


## The foot of every building standing in this era, a spot for each three tiles of its front.
func fronts() -> Array:
	var out: Array = []
	for b in world.scene.buildings:
		if b.has("eras") and not b["eras"].has(Game.era_id):
			continue
		for n in maxi(1, int(b["w"]) / 3):
			out.append({"pos": Vector2((int(b["x"]) + n * 3) * T, (int(b["y"]) + int(b["h"])) * T), "shop": String(b.get("shop", ""))})
	return out


func _draw() -> void:
	if world == null:
		return
	var d := Festivals.decor()
	var r2 := RandomNumberGenerator.new()
	r2.seed = hash(_key)
	match d:
		"bunting":
			for b in world.scene.buildings:
				var y := int(b["y"]) * T + 6
				var x0 := int(b["x"]) * T
				var x1 := (int(b["x"]) + int(b["w"])) * T
				draw_line(Vector2(x0, y), Vector2(x1, y + 3), Color(0.25, 0.22, 0.2), 1.0)
				var i := 0
				for x in range(x0 + 3, x1 - 3, 6):
					var c: Color = [Color(0.15, 0.3, 0.7), Color(0.95, 0.95, 0.95), Color(0.85, 0.15, 0.15)][i % 3]
					var yy := y + 3.0 * float(x - x0) / float(maxi(1, x1 - x0))
					draw_colored_polygon(PackedVector2Array([Vector2(x, yy), Vector2(x + 4, yy), Vector2(x + 2, yy + 5)]), c)
					i += 1
		"confetti":
			for n in 260:
				var p := Vector2(r2.randf() * world.scene.width() * T, r2.randf() * world.scene.height() * T)
				var t := Vector2i(int(p.x / T), int(p.y / T))
				if not world.scene.is_solid(t):
					draw_rect(Rect2(p.floor(), Vector2(1, 1)), Color.from_hsv(r2.randf(), 0.7, 1.0))
		"muguet":
			for b in world.scene.buildings:
				if r2.randf() < 0.35:
					var p := Vector2((int(b["x"]) + 1) * T + r2.randi_range(0, 8), (int(b["y"]) + int(b["h"])) * T + 2)
					draw_rect(Rect2(p, Vector2(1, 4)), Color(0.25, 0.55, 0.25))
					draw_rect(Rect2(p + Vector2(-1, 1), Vector2(3, 2)), Color(0.98, 0.98, 0.95))
		"christmas":
			for b in world.scene.buildings:
				if r2.randf() < 0.4:
					var p := Vector2((int(b["x"]) + r2.randi_range(1, maxi(1, int(b["w"]) - 2))) * T + 7, (int(b["y"]) + 2) * T + 8)
					draw_rect(Rect2(p, Vector2(1, 2)), Color(1.0, 0.85, 0.45))
					draw_rect(Rect2(p + Vector2(0, -1), Vector2(1, 1)), Color(1.0, 0.6, 0.2))
		"toussaint":
			# Day 236: flowers for the dead at the doors: pots of chrysanthemums once they became
			# the custom (1919), wreaths of immortelles before that.
			for spot in fronts():
				if spot["shop"] != "fleuriste" and r2.randf() >= 0.3:
					continue
				var p: Vector2 = spot["pos"] + Vector2(r2.randi_range(0, 20), -5)   # against the wall, behind the café tables
				if int(Game.era_id) >= 1919:
					for k in 3:
						var q := p + Vector2(k * 6, r2.randi_range(0, 1))
						var c: Color = [Color(0.95, 0.8, 0.25), Color(0.97, 0.96, 0.9), Color(0.72, 0.32, 0.2)][r2.randi() % 3]
						draw_rect(Rect2(q + Vector2(1, 3), Vector2(3, 2)), Color(0.55, 0.3, 0.2))
						draw_rect(Rect2(q, Vector2(5, 3)), c)
						draw_rect(Rect2(q + Vector2(1, 2), Vector2(1, 1)), Color(0.25, 0.4, 0.2))
				else:
					draw_arc(p + Vector2(4, 1), 3.0, 0.0, TAU, 12, Color(0.88, 0.72, 0.25), 1.5)
		"galette":
			# Day 236: a galette in the window, with a gold paper crown standing on it: in every
			# baker's, and in some of the cafés.
			for spot in fronts():
				var shop: String = spot["shop"]
				if shop == "boulangerie" or (["cafe", "bistro", "dome", "select", "rotonde"].has(shop) and r2.randf() < 0.4):
					var p: Vector2 = spot["pos"] + Vector2(9, -7)
					draw_rect(Rect2(p, Vector2(9, 2)), Color(0.8, 0.55, 0.25))
					draw_rect(Rect2(p + Vector2(1, -1), Vector2(7, 1)), Color(0.92, 0.72, 0.38))
					for k in 3:
						draw_rect(Rect2(p + Vector2(2 + k * 2, -4), Vector2(1, 2)), Color(1.0, 0.85, 0.3))
					draw_rect(Rect2(p + Vector2(2, -2), Vector2(5, 1)), Color(1.0, 0.85, 0.3))
	for r in _rockets:
		var c: Color = r["color"]
		if float(r["burst"]) < 0.0:
			draw_rect(Rect2((r["pos"] as Vector2).floor(), Vector2(1, 2)), Color(1, 0.9, 0.7))
		else:
			var k := float(r["burst"])
			c.a = clampf(1.0 - k / 1.2, 0.0, 1.0)
			for a in 12:
				var dir := Vector2.RIGHT.rotated(TAU * a / 12.0)
				draw_rect(Rect2(((r["pos"] as Vector2) + dir * (8.0 + k * 26.0) + Vector2(0, k * k * 10.0)).floor(), Vector2(1, 1)), c)
