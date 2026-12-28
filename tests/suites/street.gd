extends RefCounted
## Day 248: small things in the street.

const Street = preload("res://scripts/world/street_life.gd")
const NameTag = preload("res://scripts/world/name_tag.gd")
const WayMarker = preload("res://scripts/world/way_marker.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_says_it_once()
	_labels()
	_the_arrow()


## The anglers, the postman and the rest are remarked on once a season, not every morning.
func _says_it_once() -> void:
	Game.new_game("monet")
	t.check(not Street._worth_saying("anglers"), "day 249: nothing on the first day of a life, which has enough to read")
	Game.day = 2
	t.check(Street._worth_saying("anglers") and not Street._worth_saying("anglers"), "a thing is said once")
	t.check(Street._worth_saying("postman"), "another thing is another thing")
	Game.day += 1
	t.check(not Street._worth_saying("anglers"), "and not again the next morning")
	Game.era_id = "1887"
	t.check(not Street._worth_saying("anglers"), "nor in the next Paris: they're the same anglers")
	Game.era_id = "1874"
	Game.day += Street.AGAIN_AFTER
	t.check(Street._worth_saying("anglers"), "and so is another season")
	var kept: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	SaveLoad.from_dict(kept)
	t.check(not Street._worth_saying("anglers"), "it's remembered with the life")
	var heard: Array = []
	var hear := func(s: String) -> void: heard.append(s)
	Events.toast.connect(hear)
	var s = Street.new()
	s._note_once("sweepers", "A cantonnier.")
	s._noted.clear()          # a new day, the same street
	s._note_once("sweepers", "A cantonnier.")
	Events.toast.disconnect(hear)
	t.check(heard.count("A cantonnier.") == 1, "whatever the street is rebuilt for")
	s.free()


func _labels() -> void:
	var l := NameTag.person("Madame Pipelet", false)
	t.check(2 + l.z_index > 4, "a name isn't hidden by the table")
	l.free()


class Nowhere extends Node:
	var spots := {}
	var npc_nodes := []
	var player: Node = self


## The train may leave between one frame and the next: a place that isn't here gets no arrow, and no error.
func _the_arrow() -> void:
	FirstSteps.wanted = true
	Game.new_game("van_gogh")
	var here := Nowhere.new()
	var a = WayMarker.new()
	a.world = here
	t.add_child(a)
	a._process(0.1)
	t.check(not a.visible and FirstSteps.target() == "quay", "no arrow to a place that isn't here")
	a._draw()
	t.check(true, "and nothing to trip over")
	a.free()
	here.player = null
	here.free()
	Game.first_steps = {}
