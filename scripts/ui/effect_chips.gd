extends Control
## Day 97: a row of little icons with arrows — up for what an action raises, down for what
## it lowers, one to three arrows by how much. Hover for the exact numbers.

const Effects = preload("res://scripts/ui/effects.gd")

const CELL := 13          # width per effect
const UP := Color(0.55, 0.85, 0.45)
const DOWN := Color(0.9, 0.4, 0.35)

var effects: Array = []
var max_shown := 6


func set_effects(e: Array) -> void:
	effects = e
	custom_minimum_size = Vector2(CELL * mini(e.size(), max_shown) + 2, 12)
	tooltip_text = Effects.summary(e)
	mouse_filter = Control.MOUSE_FILTER_PASS
	queue_redraw()


func _draw() -> void:
	var y0 := (size.y - 8.0) / 2.0
	for i in mini(effects.size(), max_shown):
		var e: Dictionary = effects[i]
		var x0 := 1.0 + i * CELL
		var rows: Array = Effects.ICONS[Effects.icon_key(e["key"])]
		var c := Effects.color(e["key"])
		for ry in rows.size():
			var r: String = rows[ry]
			for rx in r.length():
				if r[rx] == "#":
					draw_rect(Rect2(x0 + rx, y0 + ry, 1, 1), c)
		var up: bool = float(e["delta"]) > 0.0
		for s in int(e["steps"]):
			var ax := x0 + 8.0
			var ay := y0 + (s * 3.0 if up else 6.0 - s * 3.0)
			var col := UP if up else DOWN
			if up:
				draw_colored_polygon(PackedVector2Array([Vector2(ax, ay + 2), Vector2(ax + 4, ay + 2), Vector2(ax + 2, ay)]), col)
			else:
				draw_colored_polygon(PackedVector2Array([Vector2(ax, ay), Vector2(ax + 4, ay), Vector2(ax + 2, ay + 2)]), col)
