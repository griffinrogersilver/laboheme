extends Node2D
## Day 216: friends say hello. Pass within a few steps of someone who counts you a friend
## (friendship 25+) and they greet you by name, once a day: "Bonjour" before six in the evening,
## "Bonsoir" after; close friends (50+) add something warmer. Day 217: rivals snub you, and a
## sweetheart is glad to see you.

const NEAR := 34.0
const FRIEND := 25
const CLOSE := 50
const SNUBS := ["Oh. It's you.", "Still painting, are we?", "I saw your last effort. Brave.", "Hm.", "Don't let me keep you."]
const SWEET := ["There you are. I missed you.", "Walk with me later?", "I kept you a seat.", "You came!"]
const RIVAL_AT := 25
const LOVE_AT := 30
const WARM := ["Come and sit with me later.", "I was hoping I'd see you.", "You look tired. Eat something.", "Any news?", "There you are!"]

var world: Node = null
var _check := 0.0
var _label: Label = null
var _speaker: Node = null
var _t := 0.0


func setup(w: Node) -> void:
	world = w
	z_index = 10
	if _label != null:
		_label.visible = false


static func greeting(npc_id: String, minute: int) -> String:
	var rel := Game.relationship(npc_id)
	var first := String(Game.display_name).get_slice(" ", 0)
	# Day 217: a rival snubs you; a sweetheart is glad to see you.
	if int(Game.rivalry.get(npc_id, 0)) >= RIVAL_AT:
		return SNUBS[(hash(npc_id) + Game.day) % SNUBS.size()]
	if int(Game.romance.get(npc_id, 0)) >= LOVE_AT:
		return "%s! %s" % [first, SWEET[(hash(npc_id) + Game.day) % SWEET.size()]]
	if rel < FRIEND:
		return ""
	var hello := "Bonjour" if minute < 18 * 60 else "Bonsoir"
	var s := "%s, %s!" % [hello, first]
	if rel >= CLOSE:
		s += " " + WARM[(hash(npc_id) + Game.day) % WARM.size()]
	return s


## Greets you if a friend is near and hasn't today. Returns the line, or "".
func look() -> String:
	if world == null or world.player == null:
		return ""
	for n in world.npc_nodes:
		if not is_instance_valid(n) or not n.visible or n.position.distance_to(world.player.position) > NEAR:
			continue
		var key := "greeted:%s:%d" % [n.npc_id, Game.day]
		if Game.has_flag(key):
			continue
		var g := greeting(n.npc_id, Game.minute)
		if g == "":
			continue
		Game.set_flag(key)
		_show(n, g)
		return g
	return ""


func _show(n: Node, text: String) -> void:
	if _label == null:
		_label = Label.new()
		_label.add_theme_font_size_override("font_size", 5)
		_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
		_label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		_label.add_theme_constant_override("outline_size", 2)
		_label.size = Vector2(160, 8)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(_label)
	_speaker = n
	_label.text = "“%s”" % text
	_label.visible = true
	_t = 3.0


func _process(delta: float) -> void:
	if _t > 0.0:
		_t -= delta
		if is_instance_valid(_speaker):
			_label.position = _speaker.position + Vector2(-80, -40)
		if _t <= 0.0:
			_label.visible = false
		return
	_check -= delta
	if _check <= 0.0:
		_check = 0.7
		look()
