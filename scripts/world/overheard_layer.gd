extends Node2D
## Day 212: shows the talk from systems/overheard.gd over two people's heads, one line every
## 2.5 seconds, when you pass within earshot.

const Overheard = preload("res://scripts/systems/overheard.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const EARSHOT := 70.0
const CLOSE := 56.0
const LINE_TIME := 2.5

var world: Node = null
var _check := 0.0
var _lines: Array = []      # the exchange being heard
var _speakers: Array = []   # [npc a, npc b]
var _t := 0.0
var _label: Label = null


func setup(w: Node) -> void:
	world = w
	z_index = 10
	_lines = []
	if _label != null:
		_label.visible = false


func speaking() -> bool:
	return not _lines.is_empty()


## Starts an exchange if two people who know each other are close together near the player.
func listen() -> bool:
	if world == null or world.player == null or speaking():
		return false
	var near := []
	for n in world.npc_nodes:
		if is_instance_valid(n) and n.visible and n.position.distance_to(world.player.position) < EARSHOT:
			near.append(n)
	for i in near.size():
		for j in range(i + 1, near.size()):
			if near[i].position.distance_to(near[j].position) > CLOSE:
				continue
			var t: Array = Overheard.next_talk(near[i].npc_id, near[j].npc_id)
			if not t.is_empty():
				_lines = t.duplicate()
				_speakers = [near[i], near[j]]
				_t = 0.0
				_show()
				return true
	# Day 213: no friends here, but perhaps two strangers talking about you.
	for i in near.size():
		for j in range(i + 1, near.size()):
			if near[i].position.distance_to(near[j].position) > CLOSE:
				continue
			if Data.npcs.get(near[i].npc_id, {}).get("historical", false) or Data.npcs.get(near[j].npc_id, {}).get("historical", false):
				continue
			var g: Array = Overheard.gossip()
			if not g.is_empty():
				_lines = g.duplicate()
				_speakers = [near[i], near[j]]
				_t = 0.0
				_show()
				return true
			return false
	return false


func _speaker_for(line: String) -> Node:
	var who := line.get_slice(":", 0).strip_edges()
	if who == "A" or who == "B":
		return _speakers[0 if who == "A" else 1] if _speakers.size() == 2 else null
	for s in _speakers:
		if is_instance_valid(s) and String(Data.npcs.get(s.npc_id, {}).get("name", "")).to_lower().contains(who.to_lower()):
			return s
	return _speakers[0] if not _speakers.is_empty() else null


func _show() -> void:
	if _lines.is_empty():
		if _label != null:
			_label.visible = false
		return
	if _label == null:
		_label = Label.new()
		_label.add_theme_font_size_override("font_size", 5)
		_label.size = Vector2(160, 8)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.z_index = 6
		_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.92))
		_label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08))
		_label.add_theme_constant_override("outline_size", 2)
		add_child(_label)
	var line := String(_lines[0])
	var s := _speaker_for(line)
	Notebook.hear(line, String(Data.npcs.get(s.npc_id, {}).get("name", "")) if s != null else "")   # day 240
	_label.text = "“%s”" % line.get_slice(":", 1).strip_edges() if line.contains(":") else line
	_label.position = (s.position if s != null else world.player.position) + Vector2(-80, -34)
	_label.visible = true


func _process(delta: float) -> void:
	if speaking():
		_t += delta
		if _t >= LINE_TIME:
			_t = 0.0
			_lines.pop_front()
			_show()
		return
	_check -= delta
	if _check <= 0.0:
		_check = 1.0
		listen()
