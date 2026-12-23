extends Node2D
## Day 211: bills pasted on the ground floor of the façades (data/posters.json): Chocolat Menier,
## Le Chat Noir, the Revue Nègre, Le Tabou. Which bill goes where is fixed by the scene and era.
## Stand by one to read it. Drawn above the façades, like the season layer.

const T := 16
const PATH := "res://data/posters.json"
const W := 8
const H := 11

static var _cfg: Dictionary = {}

var world: Node = null
var spots: Array = []   # {pos: Vector2 (top-left), poster: Dictionary}
var _key := ""
var _label: Label = null
var _check := 0.0


static func cfg() -> Dictionary:
	if _cfg.is_empty() and FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_cfg = parsed if parsed is Dictionary else {}
	return _cfg


static func for_era(era: String) -> Array:
	return cfg().get("eras", {}).get(era, [])


func setup(w: Node) -> void:
	world = w
	_key = ""
	_place()


## One bill on every other building, on its lowest row, where the wall meets the street.
func _place() -> void:
	var k := "%s|%s" % [Game.scene_id, Game.era_id]
	if k == _key or world == null:
		return
	_key = k
	spots.clear()
	var bills := for_era(Game.era_id)
	if bills.is_empty():
		queue_redraw()
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash(k)
	var i := 0
	for b in world.scene.buildings:
		i += 1
		if int(b["w"]) < 2 or i % 2 == 0:
			continue
		var tx := int(b["x"]) + r.randi_range(0, int(b["w"]) - 1)
		var ty := int(b["y"]) + int(b.get("h", 1)) - 1
		spots.append({"pos": Vector2(tx * T + (T - W) / 2.0, ty * T + 3), "poster": bills[r.randi() % bills.size()]})
	queue_redraw()


## The bill the player is standing by, or {}.
func near(p: Vector2) -> Dictionary:
	for s in spots:
		if (s["pos"] as Vector2 + Vector2(W / 2.0, H)).distance_to(p) < 18.0:
			return s["poster"]
	return {}


func _process(delta: float) -> void:
	_check -= delta
	if _check > 0.0:
		return
	_check = 0.25
	_place()
	if world == null or world.player == null:
		return
	var p := near(world.player.position)
	if p.is_empty():
		if _label != null:
			_label.visible = false
		return
	if _label == null:
		_label = Label.new()
		_label.add_theme_font_size_override("font_size", 8)
		_label.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
		_label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		_label.add_theme_constant_override("outline_size", 3)
		add_child(_label)
	_label.text = "%s — %s" % [p["text"], p["sub"]]
	_label.position = world.player.position + Vector2(-60, -40)
	_label.visible = true


func _draw() -> void:
	for s in spots:
		var pos: Vector2 = s["pos"]
		var p: Dictionary = s["poster"]
		var bg := Color(String(p.get("bg", "#f0e6c8")))
		var fg := Color(String(p.get("fg", "#202020")))
		draw_rect(Rect2(pos + Vector2(1, 1), Vector2(W, H)), Color(0, 0, 0, 0.25))   # paste shadow
		draw_rect(Rect2(pos, Vector2(W, H)), bg)
		draw_rect(Rect2(pos + Vector2(1, 1), Vector2(W - 2, 2)), fg)                  # the title
		draw_rect(Rect2(pos + Vector2(2, 5), Vector2(W - 4, 3)), fg.lerp(bg, 0.5))    # a picture
		draw_rect(Rect2(pos + Vector2(1, H - 2), Vector2(W - 2, 1)), fg)              # small print
		draw_line(pos + Vector2(W - 1, 0), pos + Vector2(W, 2), bg.darkened(0.3), 1.0) # a peeling corner
