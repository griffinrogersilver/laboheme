extends Node2D
## Day 222: smoke from the chimneys. In winter, and on autumn mornings, grey puffs rise from the
## roofs and drift with the wind; more at breakfast and supper time, when the stoves are lit.

const T := 16
var world: Node = null
var stacks: Array = []   # chimney tops in world pixels
var puffs: Array = []    # {pos, age, life, size}
var rng := RandomNumberGenerator.new()


func setup(w: Node) -> void:
	world = w
	z_index = 1
	stacks.clear()
	puffs.clear()
	if world == null or world.scene == null:
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash(Game.scene_id + "chimneys")
	for b in world.scene.buildings:
		if String(b.get("style", "")) == "deco":
			continue
		for i in maxi(1, int(b["w"]) / 4):
			stacks.append(Vector2((int(b["x"]) + r.randf_range(0.5, int(b["w"]) - 0.5)) * T, int(b["y"]) * T + 2))
	queue_redraw()


## How smoky it is now, 0 to 1.
func intensity() -> float:
	var per := int(Data.weather.get("days_per_season", 14))
	var season := int((Game.day - 1) / per) % 4
	var h := float(Game.minute) / 60.0
	var mealtime := (h >= 6.0 and h < 9.0) or (h >= 18.0 and h < 21.0)
	if season == 3:
		return 1.0 if mealtime else 0.6
	if season == 2 and h < 10.0:
		return 0.5
	return 0.0


func step(delta: float) -> void:
	var k := intensity()
	for p in puffs:
		p["age"] = float(p["age"]) + delta
		p["pos"] = (p["pos"] as Vector2) + Vector2(5.0, -9.0) * delta
	puffs = puffs.filter(func(p): return float(p["age"]) < float(p["life"]))
	if k > 0.0 and not stacks.is_empty():
		for s in stacks:
			if rng.randf() < delta * 0.9 * k:
				puffs.append({"pos": s, "age": 0.0, "life": rng.randf_range(2.5, 4.0), "size": rng.randf_range(2.0, 3.5)})
	queue_redraw()


func _process(delta: float) -> void:
	if world == null or (intensity() == 0.0 and puffs.is_empty()):
		return
	step(delta)


func _draw() -> void:
	for p in puffs:
		var t := float(p["age"]) / float(p["life"])
		var r := float(p["size"]) * (1.0 + t * 1.5)
		draw_circle(p["pos"], r, Color(0.72, 0.72, 0.76, 0.45 * (1.0 - t)))
