extends Node2D
## Day 250: the friend who shows you round on the first morning (systems/friend.gd). They wait at your door, walk
## a few steps ahead to wherever the first thing is done, stop when you stop, do it first themselves, and stand by
## while you do it. After supper they say goodbye and go about their own day.

const Friend = preload("res://scripts/systems/friend.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const NameTag = preload("res://scripts/world/name_tag.gd")
const T := 16
const AHEAD := 72.0        # how far in front they'll get before they wait for you
const EVERY := 0.35

var world: Node = null
var _npc: Node2D = null
var _label: Label
var _lines: Array = []
var _t := 0.0              # what's left of the line being said
var _think := 0.0


func _ready() -> void:
	z_index = 11
	_label = NameTag.speech(Color(1.0, 0.95, 0.82))
	_label.visible = false
	add_child(_label)


func speaking() -> bool:
	return _t > 0.0 or not _lines.is_empty()


## The person themselves, if they're in the street already; otherwise they've come specially.
func _fetch(id: String) -> Node2D:
	for n in world.npc_nodes:
		if is_instance_valid(n) and n.npc_id == id:
			return n
	world._spawn_one(Data.npcs[id], Game.minute / 60)
	var n: Node2D = world.npc_nodes.back()
	return n if n.npc_id == id else null


func _process(delta: float) -> void:
	if world == null or world.player == null or not Game.running:
		return
	_say(delta)
	_think -= delta
	if _think > 0.0 or Game.ui_lock > 0:
		return
	_think = EVERY
	var id := Friend.id()
	if id == "":
		if _npc != null and is_instance_valid(_npc):
			_let_go()
		_npc = null
		return
	if _npc == null or not is_instance_valid(_npc):
		_npc = _fetch(id)
		if _npc == null:
			return
		_npc.led = true
		_npc.inside = false
		_npc.place_at(world._nearest_walkable(world.tile_of(world.player.position) + Vector2i(2, 1)), true)
	_lead()


func _lead() -> void:
	var step := String(FirstSteps.step().get("id", ""))
	var loc := FirstSteps.target()
	var me: Vector2 = world.player.position
	var stand: Vector2i = world.tile_of(_npc.position)
	if loc != "" and world.spots.has(loc):
		stand = world.beside(loc)
	var there: bool = loc != "" and _npc.position.distance_to(Vector2(stand * T) + Vector2(8, 8)) < 20.0 and me.distance_to(_npc.position) < 64.0
	_lines.append_array(Friend.cue(step, there))
	if step == "story" or step == "sleep":
		if not speaking():
			Friend.leave()
		return
	_npc.busy = there and speaking()
	if there or speaking() and me.distance_to(_npc.position) > 40.0:
		_npc.path.clear()
		_npc.home = world.tile_of(_npc.position)
		return
	if me.distance_to(_npc.position) > AHEAD and _npc.position.distance_to(Vector2(stand * T)) < me.distance_to(Vector2(stand * T)):
		_npc.path.clear()      # ahead of you: they wait
		_npc.home = world.tile_of(_npc.position)
		return
	if _npc.path.is_empty() and world.tile_of(_npc.position) != stand:
		_npc.walk_route(world.find_path(world.tile_of(_npc.position), stand), false)


func _say(delta: float) -> void:
	if _t > 0.0:
		_t -= delta
		if _npc != null and is_instance_valid(_npc):
			NameTag.say_over(_label, _label.text, _npc.position, world.scene.width() * float(T))
		if _t <= 0.0:
			_label.visible = false
		return
	if _lines.is_empty() or _npc == null or not is_instance_valid(_npc) or Game.ui_lock > 0:
		return
	var line := String(_lines.pop_front())
	_label.text = "“%s”" % line
	_label.visible = true
	_t = 2.2 + line.length() * 0.045      # long enough to read it out


func _let_go() -> void:
	_npc.led = false
	_npc.busy = false
	_label.visible = false
	world._last_hour = -1
	world._update_routines()
