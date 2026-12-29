extends Node2D
## Trees and lamp posts, drawn in with the people instead of on the ground (28 December: "you're not able to move
## behind the tree"). The world is y-sorted: whoever's feet are higher up the screen than a trunk is behind the tree,
## whoever's are lower is in front. What you walk behind goes half see-through, so you never lose yourself.
## Which things are tall, and where their trunks are: Props.TALL. What's in the way: SceneMap.blocks().

const Props := preload("res://scripts/art/props.gd")
const T := 16
const FEET := 7.0          # a person's position is this far above the ground they stand on
const FADED := 0.5

var world: Node = null


func _ready() -> void:
	y_sort_enabled = true


func setup(w: Node) -> void:
	world = w
	for c in get_children():
		remove_child(c)
		c.free()
	var sc = w.scene
	for p in sc.props:
		if Props.TALL.has(p["kind"]) and sc.prop_in_era(p, Game.era_id):
			_stand(String(p["kind"]), int(p.get("variant", 0)), Vector2(int(p["x"]), int(p["y"])) * T)
	for y in sc.height():
		for x in sc.width():
			if sc.is_tree(Vector2i(x, y)):
				_stand("park_tree", (x * 7 + y * 3) % 3, Vector2(x * T + 8 - Props.size_of("park_tree").x * T / 2, (y + 1 - Props.size_of("park_tree").y) * T))


func _stand(kind: String, variant: int, corner: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = Props.texture(kind, world.palette, variant)
	s.centered = false
	var h := float(Props.size_of(kind).y * T)
	s.position = corner + Vector2(0, h - FEET)      # sorted by where the trunk meets the ground
	s.offset = Vector2(0, FEET - h)
	s.z_index = 2      # with the people
	add_child(s)


## Is somebody standing here hidden by it?
static func hides(s: Sprite2D, p: Vector2) -> bool:
	return p.y < s.position.y and Rect2(s.position + s.offset, s.texture.get_size()).grow_side(SIDE_BOTTOM, -10).intersects(Rect2(p + Vector2(-5, -16), Vector2(10, 20)))


func _process(delta: float) -> void:
	if world == null or world.player == null:
		return
	for s in get_children():
		s.modulate.a = move_toward(s.modulate.a, FADED if hides(s, world.player.position) else 1.0, delta * 3.0)
