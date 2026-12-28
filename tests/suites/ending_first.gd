extends RefCounted
## See the ending first (branch idea/see-the-ending-first): three ways to let the first thing go, 1971 for each,
## and nothing done until you say so.

const Ending = preload("res://scripts/ui/ending_first.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Live = preload("res://scripts/systems/live.gd")


func run(t: Node) -> void:
	for life in ["van_gogh", "verlaine", "baker"]:
		for way in ["gift", "market", "kept"]:
			Game.new_game(life)
			Game.ui_lock = 0
			var kind: String = {"van_gogh": "painting", "verlaine": "poem", "baker": "song"}[life]
			var w: Dictionary = Economy.create_work(kind, {"painting": "painting", "poem": "poetry", "song": "music"}[kind], 20.0)
			var s = Ending.new()
			t.add_child(s)
			var done := [0]
			s.finished.connect(func() -> void: done[0] += 1)
			var money := Game.money
			s.open_for(w)
			for x in Ending.cfg()["ways"]:
				s._look(x["id"])
				var said := " ".join(PackedStringArray(s.find_children("*", "Label", true, false).map(func(l): return l.text)))
				t.check(not said.contains("{") and said.contains("1971"), "%s: 1971, if you %s" % [life, x["id"]])
				t.check(Game.works.has(w) and Game.legacy.is_empty(), "%s: only looking" % life)
				s._choose()
			t.check(s.seen.size() == 3, "all three can be seen")
			s._look(way)
			s._do(way)
			t.check(done[0] == 1 and not s.is_open and Game.ui_lock == 0, "%s: and then it's done (%s)" % [life, way])
			t.check(Game.works.has(w) == (way == "kept") and Game.legacy.size() == (0 if way == "kept" else 1), "%s: %s" % [life, "it's under the bed" if way == "kept" else "it's out in the world"])
			t.check((Game.money > money) == (way == "market"), "%s: only a stall pays" % life)
			if way == "gift":
				t.check(String(Game.legacy[0]["left"]["who"]) == String(Live.mine()["friend"]), "%s: your friend has it" % life)
			s.free()
	Game.running = false
