extends "res://scripts/gallery/art_level.gd"
## Day 210: a shift waiting tables at the era's café (the Café de Flore in 1947 and 1971): a light
## diner-dash. Customers sit down; walk up to take the order, fetch it from the zinc when the
## patron puts it out, carry it to the table, and come back for the bill. Everything happens by
## walking up to it. Patience runs down at each table: the quicker you are, the bigger the tip.
## The score is the share of the shift's target served; CafeJob turns it into wages and tips.

const TABLES := [Vector2(110, 130), Vector2(220, 130), Vector2(330, 130), Vector2(440, 130),
	Vector2(110, 265), Vector2(220, 265), Vector2(330, 265), Vector2(440, 265)]
const ZINC := Vector2(560, 200)      # where you pick up at the counter
const REACH := 30.0
const SPEED := 150.0
const TRAY := 3
const PATIENCE := {"order": 15.0, "food": 20.0, "eat": 5.0, "pay": 14.0}

var me := Vector2(500, 200)
var tables: Array = []      # one per TABLES entry: {state, patience, look, item}
var kitchen: Array = []     # orders being made: {table, ready_in}
var on_zinc: Array = []       # orders waiting on the zinc (table indices)
var tray: Array = []        # table indices whose orders you carry
var served := 0
var lost := 0
var tips := 0.0
var target := 10
var _spawn := 1.0
var _looks: Array = []
var menu: Array = ["coffee"]
var famous_served := ""      # day 211: someone famous sat at one of your tables, and you served them
var _famous_left: Array = []


## No encores: the shift's end card goes straight back to the café (the host listens for `left`).
func _has_encore() -> bool:
	return false


func _setup() -> void:
	target = 10 + hard * 2
	menu = work.get("menu", ["coffee", "wine"])
	_famous_left = (work.get("famous", []) as Array).duplicate()
	for i in TABLES.size():
		tables.append({"state": "empty", "patience": 0.0, "look": {}, "item": "", "famous": ""})


func _progress() -> float:
	return clampf(float(served) / float(target), 0.0, 1.0)


func _done() -> bool:
	return served >= target and tray.is_empty()


func _step(delta: float, dir: Vector2, _act: bool) -> void:
	me += dir.limit_length(1.0) * SPEED * delta
	me = me.clamp(Vector2(20, 60), Vector2(600, 340))
	# new customers, a little more often as the shift goes on
	_spawn -= delta
	if _spawn <= 0.0:
		_spawn = rng.randf_range(3.0, 5.5) * (1.0 - minf(0.4, t / 200.0)) * pow(0.85, hard)
		var free: Array = []
		for i in tables.size():
			if tables[i]["state"] == "empty":
				free.append(i)
		if not free.is_empty():
			var i: int = free[rng.randi() % free.size()]
			tables[i] = {"state": "order", "patience": PATIENCE["order"], "look": _random_look(), "item": menu[rng.randi() % menu.size()], "famous": ""}
			if famous_served == "" and not _famous_left.is_empty() and t > 15.0 and rng.randf() < 0.25:
				tables[i]["famous"] = _famous_left.pop_at(rng.randi() % _famous_left.size())
				tables[i]["patience"] = PATIENCE["order"] * 1.3
	# the patron makes the orders
	for k in kitchen:
		k["ready_in"] = float(k["ready_in"]) - delta
		if float(k["ready_in"]) <= 0.0:
			on_zinc.append(int(k["table"]))
	kitchen = kitchen.filter(func(k): return float(k["ready_in"]) > 0.0)
	# tables lose patience
	for i in tables.size():
		var tb: Dictionary = tables[i]
		if tb["state"] == "empty":
			continue
		tb["patience"] = float(tb["patience"]) - delta
		if float(tb["patience"]) <= 0.0:
			if tb["state"] == "eat":
				tb["state"] = "pay"
				tb["patience"] = PATIENCE["pay"]
			else:
				_leave(i, false)
	# walking up to things does them
	if me.distance_to(ZINC) < REACH:
		while not on_zinc.is_empty() and tray.size() < TRAY:
			tray.append(on_zinc.pop_front())
	for i in tables.size():
		if me.distance_to(TABLES[i]) >= REACH:
			continue
		var tb: Dictionary = tables[i]
		match String(tb["state"]):
			"order":
				tb["state"] = "food"
				tb["patience"] = PATIENCE["food"]
				kitchen.append({"table": i, "ready_in": rng.randf_range(2.0, 3.5)})
			"food":
				if tray.has(i):
					tray.erase(i)
					tb["state"] = "eat"
					tb["patience"] = PATIENCE["eat"]
			"pay":
				tips += 0.15 + 0.35 * clampf(float(tb["patience"]) / PATIENCE["pay"], 0.0, 1.0)
				if String(tb.get("famous", "")) != "":
					famous_served = String(tb["famous"])
					tips += 1.0   # a famous customer tips like one, sometimes
				served += 1
				_leave(i, true)


func _leave(i: int, paid: bool) -> void:
	if not paid:
		lost += 1
		tray.erase(i)
		on_zinc.erase(i)
		kitchen = kitchen.filter(func(k): return int(k["table"]) != i)
	tables[i] = {"state": "empty", "patience": 0.0, "look": {}, "item": "", "famous": ""}


func _random_look() -> Dictionary:
	if _looks.is_empty():
		_looks = work.get("looks", [{}])
	var l: Dictionary = (_looks[rng.randi() % _looks.size()] as Dictionary).duplicate()
	return l


## Money for the shift: a day's wage, more for a full shift, plus the tips.
func earnings() -> float:
	return snappedf(float(work.get("wage", 3.0)) * (0.5 + 0.5 * _progress()) + tips, 0.1)


# --- drawing -------------------------------------------------------------------------------

func _draw_level() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.36, 0.24, 0.16))   # the floorboards
	for x in range(0, int(W), 40):
		draw_line(Vector2(x, 50), Vector2(x, H), Color(0.3, 0.2, 0.13), 1.0)
	draw_rect(Rect2(0, 0, W, 50), Color(0.55, 0.45, 0.32))   # the wall, mirrors, the café's name
	for x in range(20, 520, 100):
		draw_rect(Rect2(x, 8, 70, 34), Color(0.72, 0.78, 0.8, 0.7))
	var font := get_theme_default_font()
	draw_string(font, Vector2(0, 30), String(work.get("cafe", "")), HORIZONTAL_ALIGNMENT_RIGHT, W - 10, 11, GOLD)
	# the zinc
	draw_rect(Rect2(575, 70, 50, 270), Color(0.65, 0.66, 0.68))
	draw_rect(Rect2(575, 70, 4, 270), Color(0.85, 0.86, 0.88))
	draw_texture_rect(Pixel.character_frames({"coat": "#f0f0f0", "hair": "#2a2a2a", "beard": true})[0], Rect2(588, 170, 32, 32), false)
	for j in on_zinc.size():
		_draw_item(Vector2(585, 100 + j * 14), String(tables[int(on_zinc[j])]["item"]))
	# tables and customers
	for i in TABLES.size():
		var p: Vector2 = TABLES[i]
		draw_circle(p, 14, Color(0.85, 0.83, 0.78))
		draw_circle(p, 12, Color(0.75, 0.72, 0.66))
		var tb: Dictionary = tables[i]
		if tb["state"] == "empty":
			continue
		draw_texture_rect(Pixel.character_frames(tb["look"])[0], Rect2(p + Vector2(-16, -48), Vector2(32, 32)), false)
		if String(tb.get("famous", "")) != "":
			draw_string(font, p + Vector2(-60, 22), String(tb["famous"]), HORIZONTAL_ALIGNMENT_CENTER, 120, 8, GOLD)
		var frac := clampf(float(tb["patience"]) / float(PATIENCE.get(String(tb["state"]), 10.0)), 0.0, 1.0)
		var bar := Color(0.35, 0.75, 0.35).lerp(Color(0.85, 0.25, 0.2), 1.0 - frac)
		draw_rect(Rect2(p.x - 14, p.y - 54, 28, 3), Color(0, 0, 0, 0.5))
		if tb["state"] != "eat":
			draw_rect(Rect2(p.x - 14, p.y - 54, 28 * frac, 3), bar)
		match String(tb["state"]):
			"order":
				draw_string(font, p + Vector2(10, -24), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, GOLD)
			"food":
				_draw_item(p + Vector2(12, -30), String(tb["item"]), 0.5)
			"eat":
				_draw_item(p + Vector2(-4, -6), String(tb["item"]))
			"pay":
				draw_string(font, p + Vector2(10, -24), "₣", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GOLD)
	# you, in the long white apron, with the tray
	draw_texture_rect(Pixel.character_frames({"coat": "#1a1a1a", "shirt": "#f4f4f4", "pants": "#f0f0f0"})[0], Rect2(me + Vector2(-16, -24), Vector2(32, 32)), false)
	for j in tray.size():
		_draw_item(me + Vector2(-10 + j * 8, -32), String(tables[int(tray[j])]["item"]))
	draw_string(font, Vector2(8, H - 8), "served %d / %d   tips %.1f ₣   walked out %d" % [served, target, tips, lost], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PAPER)


func _draw_item(at: Vector2, item: String, alpha: float = 1.0) -> void:
	var c: Color = {"coffee": Color(0.35, 0.2, 0.1), "creme": Color(0.8, 0.65, 0.45), "chocolate": Color(0.4, 0.22, 0.12),
		"wine": Color(0.55, 0.08, 0.15), "absinthe": Color(0.55, 0.8, 0.35), "beer": Color(0.9, 0.7, 0.2),
		"cocktail": Color(0.9, 0.4, 0.5), "bread": Color(0.85, 0.65, 0.35), "croissant": Color(0.9, 0.7, 0.35),
		"omelette": Color(0.98, 0.85, 0.3)}.get(item, Color(0.8, 0.8, 0.8))
	c.a = alpha
	draw_rect(Rect2(at, Vector2(6, 6)), c)
	draw_rect(Rect2(at + Vector2(0, 6), Vector2(6, 1)), Color(0.95, 0.95, 0.95, alpha))   # saucer


# --- the test player -------------------------------------------------------------------------

func autopilot() -> Array:
	var goal := Vector2(-1, -1)
	if not tray.is_empty():
		goal = TABLES[int(tray[0])]
	elif not on_zinc.is_empty():
		goal = ZINC
	else:
		var best := 1e9
		for i in tables.size():
			var st := String(tables[i]["state"])
			if st == "order" or st == "pay":
				var d := me.distance_to(TABLES[i])
				if d < best:
					best = d
					goal = TABLES[i]
	if goal.x < 0.0:
		goal = Vector2(500, 200)
	var to := goal - me
	return [Vector2.ZERO if to.length() < 6.0 else to.normalized(), false]
