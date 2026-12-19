extends CanvasLayer
## Day 94: strings of fairy lights over the terraces and along the quai, lamp to lamp.
## They sit on their own canvas layer so the night tint doesn't dim the bulbs — they hang
## above passers-by and glow from dusk (see Daylight.lamps). Strings come from the scene's
## "garlands": [{"from": [x, y], "to": [x, y], "sag": tiles}] in tile units.

const T := 16.0
const SPACING := 7.0      # pixels between bulbs
const WIRE := Color(0.12, 0.1, 0.08, 0.8)
const BULBS := [Color(1.0, 0.86, 0.5), Color(1.0, 0.95, 0.75), Color(1.0, 0.6, 0.35), Color(0.95, 0.85, 0.4)]
const TWINKLE_EVERY := 0.3

var _drawer: Node2D
var _strings: Array = []   # each: Array of Vector2 bulb positions (pixels)
var _amount := 0.0
var _t := 0.0
var _phase := 0


func _ready() -> void:
	layer = 1
	follow_viewport_enabled = true
	_drawer = Node2D.new()
	_drawer.draw.connect(_paint)
	add_child(_drawer)


func setup(scene: RefCounted, origin: Vector2 = Vector2.ZERO) -> void:
	_strings.clear()
	for g in scene.garlands:
		_strings.append(bulbs_for(g))
	if _drawer:
		_drawer.position = origin
		_drawer.queue_redraw()


func bulb_count() -> int:
	var n := 0
	for s in _strings:
		n += s.size()
	return n


## Bulb positions along a sagging string (a parabola is close enough to a catenary).
static func bulbs_for(g: Dictionary) -> Array:
	var a := Vector2(g["from"][0], g["from"][1]) * T
	var b := Vector2(g["to"][0], g["to"][1]) * T
	var sag := float(g.get("sag", 0.4)) * T
	var n := maxi(2, int(a.distance_to(b) / SPACING))
	var out: Array = []
	for i in n + 1:
		var t := float(i) / float(n)
		out.append(a.lerp(b, t) + Vector2(0, sag * 4.0 * t * (1.0 - t)))
	return out


func set_amount(a: float) -> void:
	a = clampf(a, 0.0, 1.0)
	if is_equal_approx(a, _amount):
		return
	_amount = a
	if _drawer:
		_drawer.queue_redraw()


func _process(delta: float) -> void:
	if _amount <= 0.01:
		return
	_t += delta
	if _t >= TWINKLE_EVERY:
		_t = 0.0
		_phase += 1
		_drawer.queue_redraw()


func _paint() -> void:
	if _amount <= 0.01:
		return
	for s in _strings:
		for i in range(1, s.size()):
			_drawer.draw_line(s[i - 1], s[i], Color(WIRE, WIRE.a * _amount), 1.0)
		for i in s.size():
			var c: Color = BULBS[i % BULBS.size()]
			var flicker := 0.75 if (i * 7 + _phase) % 11 == 0 else 1.0
			var p: Vector2 = s[i] + Vector2(0, 1.5)
			_drawer.draw_circle(p, 3.0, Color(c, 0.18 * _amount * flicker))
			_drawer.draw_circle(p, 1.2, Color(c, _amount * flicker))
