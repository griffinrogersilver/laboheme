extends "res://scripts/gallery/art_level.gd"
## Day 210: a life's inner demon as a fight (data/demons.json). The demon drifts above you and
## sends its whispers down at you: the things despair and doubt say. Dodge them; hold E to send
## back what the person really had (colour, a line of verse, a chord), and pick up the friend's
## light when it appears: it shields you for a while. Nothing here is a weapon against yourself,
## and losing never kills: you collapse, and someone comes (Demons.settle).

const HEARTS := 5
const DEMON_HP := 26.0

var me := Vector2(320, 300)
var demon := Vector2(320, 90)
var demon_hp := DEMON_HP
var max_hp := DEMON_HP   # day 211: it comes back stronger each time you beat it (hard 0–2)
var hearts := HEARTS
var whispers: Array = []   # {pos, vel, text}
var lights: Array = []     # {pos}
var ally := Vector2(-1, -1)
var shield := 0.0
var _whisper_in := 1.2
var _fire_in := 0.0
var _ally_in := 9.0
var _hurt := 0.0


func _setup() -> void:
	max_hp = DEMON_HP + 8.0 * hard
	demon_hp = max_hp


func _has_encore() -> bool:
	return false


func _progress() -> float:
	return 1.0 - demon_hp / max_hp


func _done() -> bool:
	return demon_hp <= 0.0 or hearts <= 0


func won() -> bool:
	return demon_hp <= 0.0


func _step(delta: float, dir: Vector2, act: bool) -> void:
	me += dir.limit_length(1.0) * 170.0 * delta
	me = me.clamp(Vector2(20, 170), Vector2(620, 345))
	demon.x = 320.0 + sin(t * 0.7) * 200.0
	demon.y = 90.0 + sin(t * 1.3) * 20.0
	shield = maxf(0.0, shield - delta)
	_hurt = maxf(0.0, _hurt - delta)
	# the whispers
	_whisper_in -= delta
	if _whisper_in <= 0.0:
		_whisper_in = maxf(0.5, (1.3 - t / 80.0) * pow(0.85, hard))
		var lines: Array = work.get("whispers", ["..."])
		var aim := (me - demon).normalized().rotated(rng.randf_range(-0.25, 0.25))
		whispers.append({"pos": demon + Vector2(0, 18), "vel": aim * rng.randf_range(85.0, 120.0), "text": lines[rng.randi() % lines.size()]})
	for w in whispers:
		w["pos"] = (w["pos"] as Vector2) + (w["vel"] as Vector2) * delta
		if (w["pos"] as Vector2).distance_to(me) < 16.0:
			w["gone"] = true
			if shield <= 0.0 and _hurt <= 0.0:
				hearts -= 1
				_hurt = 0.8
	whispers = whispers.filter(func(w): return not w.get("gone", false) and (w["pos"] as Vector2).y < 370.0 and (w["pos"] as Vector2).x > -40.0 and (w["pos"] as Vector2).x < 680.0)
	# your light, sent back up
	_fire_in -= delta
	if act and _fire_in <= 0.0:
		_fire_in = 0.3
		lights.append({"pos": me + Vector2(0, -12)})
	for l in lights:
		l["pos"] = (l["pos"] as Vector2) + (demon - (l["pos"] as Vector2)).normalized() * 260.0 * delta
		if (l["pos"] as Vector2).distance_to(demon) < 26.0:
			l["gone"] = true
			demon_hp -= 1.0
	lights = lights.filter(func(l): return not l.get("gone", false))
	# the friend's light
	_ally_in -= delta
	if _ally_in <= 0.0 and ally.x < 0.0:
		ally = Vector2(rng.randf_range(60, 580), rng.randf_range(220, 330))
	if ally.x >= 0.0 and me.distance_to(ally) < 20.0:
		shield = 5.0
		ally = Vector2(-1, -1)
		_ally_in = 12.0


func _draw_level() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.05, 0.09))
	var font := get_theme_default_font()
	# the demon: a shape of smoke with two pale eyes, its name above it
	var fade := clampf(demon_hp / max_hp, 0.15, 1.0)
	for i in 7:
		var off := Vector2(sin(t * 2.0 + i) * 14.0, cos(t * 1.7 + i * 2.0) * 9.0)
		draw_circle(demon + off, 26.0 - i * 2.0, Color(0.18, 0.12, 0.22, 0.35 * fade))
	draw_circle(demon + Vector2(-8, -3), 3, Color(0.85, 0.85, 0.75, fade))
	draw_circle(demon + Vector2(8, -3), 3, Color(0.85, 0.85, 0.75, fade))
	draw_string(font, Vector2(0, 40), String(work.get("name", "")), HORIZONTAL_ALIGNMENT_CENTER, W, 11, Color(0.7, 0.6, 0.8, fade))
	draw_rect(Rect2(220, 46, 200, 3), Color(0.2, 0.15, 0.25))
	draw_rect(Rect2(220, 46, 200.0 * demon_hp / max_hp, 3), Color(0.55, 0.4, 0.65))
	# the whispers
	for w in whispers:
		draw_string(font, (w["pos"] as Vector2) + Vector2(-60, 0), String(w["text"]), HORIZONTAL_ALIGNMENT_CENTER, 120, 7, Color(0.75, 0.7, 0.8))
		draw_circle(w["pos"], 3, Color(0.4, 0.3, 0.5))
	# your light
	for l in lights:
		draw_circle(l["pos"], 4, Color(1.0, 0.85, 0.45))
		draw_circle(l["pos"], 7, Color(1.0, 0.85, 0.45, 0.25))
	if ally.x >= 0.0:
		draw_circle(ally, 8.0 + sin(t * 5.0) * 2.0, Color(0.6, 0.85, 1.0, 0.5))
		draw_string(font, ally + Vector2(-60, -12), String(work.get("friend", "a friend")), HORIZONTAL_ALIGNMENT_CENTER, 120, 7, Color(0.7, 0.9, 1.0))
	# you
	if shield > 0.0:
		draw_circle(me, 16, Color(0.6, 0.85, 1.0, 0.25))
	if _hurt <= 0.0 or int(t * 12.0) % 2 == 0:
		draw_texture_rect(Pixel.character_frames(work.get("look", {}))[0], Rect2(me + Vector2(-16, -24), Vector2(32, 32)), false)
	for i in HEARTS:
		draw_circle(Vector2(16 + i * 12, H - 12), 4, Color(0.85, 0.35, 0.35) if i < hearts else Color(0.25, 0.2, 0.22))
	draw_string(font, Vector2(0, H - 8), "hold E: %s" % work.get("weapon", ""), HORIZONTAL_ALIGNMENT_RIGHT, W - 10, 8, GOLD)


func autopilot() -> Array:
	# step sideways away from the nearest whisper, go for the friend's light, keep firing
	var move := Vector2.ZERO
	var nearest := 1e9
	for w in whispers:
		var d := (w["pos"] as Vector2).distance_to(me)
		if d < 70.0 and d < nearest:
			nearest = d
			move = Vector2(signf(me.x - (w["pos"] as Vector2).x + 0.01), 0.3)
	if move == Vector2.ZERO and ally.x >= 0.0:
		move = (ally - me).normalized()
	if move == Vector2.ZERO:
		move = Vector2(signf(demon.x - me.x) * 0.5, signf(300.0 - me.y) * 0.3)
	return [move, true]
