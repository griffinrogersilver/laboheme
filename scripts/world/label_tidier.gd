extends Node
## Day 250: the names over the doors, kept legible. They used to run off the edge of the map ("o the country")
## and into each other ("…Campagne-Première Salon of…"). Five times a second: no name leaves the map, a name
## that would touch one nearer to you waits, and the place you're being sent to is in gold.

const NameTag = preload("res://scripts/world/name_tag.gd")
const GOLD := Color(1.0, 0.80, 0.34)
const EVERY := 0.2

var world: Node = null
var _t := 0.0


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0 or world == null or world.player == null:
		return
	_t = EVERY
	tidy(world._labels, world.player.position, world.way_marker.loc() if world.way_marker != null else "")


## Where the words themselves are; the label's box is wider.
static func words_of(l: Label) -> Rect2:
	var f := l.get_theme_font("font")
	var size := f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_CENTER, l.size.x, l.get_theme_font_size("font_size"))
	var y := l.position.y if l.vertical_alignment == VERTICAL_ALIGNMENT_TOP else l.position.y + l.size.y - size.y
	return Rect2(Vector2(l.position.x + (l.size.x - size.x) / 2.0, y), size)


static func keep_on(l: Label, width: float) -> void:
	var r := words_of(l)
	if r.position.x < 3.0:
		l.position.x += 3.0 - r.position.x
	elif r.end.x > width - 3.0:
		l.position.x -= r.end.x - (width - 3.0)


static func tidy(labels: Array, me: Vector2, wanted: String) -> void:
	var near: Array = labels.filter(func(l): return is_instance_valid(l))
	var how_far := func(l) -> float: return -1.0 if l.get_meta("loc", "") == wanted else words_of(l).get_center().distance_to(me)
	near.sort_custom(func(a, b): return how_far.call(a) < how_far.call(b))
	var taken: Array = []
	for l in near:
		var r := words_of(l).grow_individual(3, 0, 3, 0)
		var free := not taken.any(func(o): return (o as Rect2).intersects(r))
		l.visible = free
		if free:
			taken.append(r)
		l.add_theme_color_override("font_color", GOLD if l.get_meta("loc", "") == wanted else NameTag.PLACE_COLOR)
