extends Node2D
## Day 93: warm pools of light — every street lamp, every shop with a sign, every terrace.
## Built from the scene data; `set_amount(0..1)` fades them all (see Daylight.lamps).

const T := 16
const WARM := Color(1.0, 0.80, 0.45)
const SHOP := Color(1.0, 0.70, 0.40)
## Light pools: [colour, size in pixels, strength].
const LAMP := [WARM, 96, 0.9]
const SHOPFRONT := [SHOP, 80, 0.7]
const TERRACE := [WARM, 72, 0.6]

## Day 221: the street lamps' light by era: open gas flames (yellow-orange) to the 1880s,
## incandescent gas mantles (a greenish white) in the 1920s, warm electric bulbs by 1947 and the
## cold blue-white of mercury lamps in 1971.
static func lamp_colour(era: String) -> Color:
	var y := int(era)
	if y < 1895:
		return Color(1.0, 0.78, 0.42)
	if y < 1940:
		return Color(0.93, 0.96, 0.78)
	if y < 1960:
		return Color(1.0, 0.88, 0.66)
	return Color(0.82, 0.9, 1.0)


var _lights: Array = []
var _amount := -1.0
static var _tex: Texture2D


func setup(scene: RefCounted) -> void:
	for l in _lights:
		l.queue_free()
	_lights.clear()
	_amount = -1.0
	for y in scene.height():
		for x in scene.width():
			if scene.char_at(Vector2i(x, y)) == "L":
				_add(Vector2(x * T + 8, y * T + 3), [lamp_colour(Game.era_id), LAMP[1], LAMP[2]])
	var yours: Vector2i = scene.spots().get("your_table", Vector2i(-1, -1))   # day 243: a candle on your table
	if yours.x >= 0:
		_add(Vector2(yours * T) + Vector2(0, 20), [Color(1.0, 0.82, 0.5), 60.0, 0.55])
	for b in scene.buildings:
		if String(b.get("shop", "")) != "":
			_add(Vector2((int(b["x"]) + int(b["w"]) * 0.5) * T, (int(b["y"]) + int(b["h"])) * T - 6), SHOPFRONT)
	for p in scene.props:
		if p["kind"] == "terrace":
			_add(Vector2((int(p["x"]) + 1.5) * T, int(p["y"]) * T + 8), TERRACE)
		# Day 127: props that light up at night, in the eras they're there:
		# "glow": [[dx, dy, colour, size, strength], ...] with dx, dy in tiles from the prop's corner.
		if p.has("glow") and scene.prop_in_era(p, Game.era_id):
			for g in p["glow"]:
				_add(Vector2((int(p["x"]) + float(g[0])) * T, (int(p["y"]) + float(g[1])) * T), [Color(String(g[2])), float(g[3]), float(g[4])])


func count() -> int:
	return _lights.size()


func set_amount(a: float) -> void:
	a = clampf(a, 0.0, 1.0)
	if is_equal_approx(a, _amount):
		return
	_amount = a
	for l in _lights:
		l.visible = a > 0.01
		l.energy = a * float(l.get_meta("strength"))


func _add(pos: Vector2, kind: Array) -> void:
	var l := PointLight2D.new()
	l.texture = _glow()
	l.color = kind[0]
	l.texture_scale = float(kind[1]) / 64.0
	l.set_meta("strength", kind[2])
	l.position = pos
	l.visible = false
	add_child(l)
	_lights.append(l)


static func _glow() -> Texture2D:
	if _tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.45))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_tex = t
	return _tex
