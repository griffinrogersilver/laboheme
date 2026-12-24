extends Control
## Screen-space weather: rain streaks, drifting snow, fog banks and lightning flashes.
## Sits on its own CanvasLayer between the world and the UI; draws nothing in clear weather.

const Weather = preload("res://scripts/systems/weather.gd")
const COUNT := 140

var _drops: Array = []     # [Vector2 position, float speed, float phase]
var _flash := 0.0
var _kind := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in COUNT:
		_drops.append([Vector2(randf() * 640.0, randf() * 360.0), randf_range(0.7, 1.3), randf() * TAU])


func _process(delta: float) -> void:
	# Day 69: "Weather effects" can be switched off in Settings (the weather itself still applies).
	if not Game.running or not Game.weather_fx_enabled:
		visible = false
		return
	visible = true
	_kind = Weather.current().get("particles", "")
	var paused := Game.ui_lock > 0
	if not paused:
		for d in _drops:
			match _kind:
				"rain":
					d[0] += Vector2(-60.0, 260.0) * d[1] * delta
				"snow":
					d[2] += delta * 2.0
					d[0] += Vector2(sin(d[2]) * 12.0, 28.0 * d[1]) * delta
				"fog":
					d[0] += Vector2(6.0 * d[1], 0.0) * delta
			if d[0].y > size.y:
				d[0] = Vector2(randf() * (size.x + 60.0), -4.0)
			if d[0].x < -20.0:
				d[0].x += size.x + 40.0
			if d[0].x > size.x + 20.0:
				d[0].x -= size.x + 40.0
		if Weather.current().get("lightning", false) and randf() < delta * 0.08:
			_flash = 1.0
	_flash = maxf(0.0, _flash - delta * 3.0)
	queue_redraw()


func _draw() -> void:
	match _kind:
		"rain":
			for d in _drops:
				var p: Vector2 = d[0]
				draw_line(p, p + Vector2(-2.0, 7.0) * d[1], Color(0.75, 0.82, 1.0, 0.45), 1.0)
		"snow":
			for d in _drops:
				var p: Vector2 = d[0]
				draw_rect(Rect2(p.floor(), Vector2(2, 2) if d[1] > 1.0 else Vector2(1, 1)), Color(1, 1, 1, 0.85))
		"fog":
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.85, 0.87, 0.9, 0.14))
			for i in 18:
				var d: Array = _drops[i]
				var p: Vector2 = d[0]
				draw_rect(Rect2(Vector2(p.x - 60.0, p.y), Vector2(140, 22)), Color(0.9, 0.92, 0.95, 0.07))
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.35 * _flash))
