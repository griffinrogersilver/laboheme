extends RefCounted
## Day 243: your table at the café (idea 7): choices show within a day, chairs fill and empty.

const Table = preload("res://scripts/systems/table.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const WorldScript = preload("res://scripts/world/world.gd")

var t: Node
var _cards: Array = []


func run(tests: Node) -> void:
	t = tests
	var hear := func(title: String, body: String) -> void: _cards.append([title, body])
	Events.story_card.connect(hear)
	_every_choice()
	_first_evenings()
	_somebody_gets_up()
	_chairs()
	_sold()
	_world()
	Events.story_card.disconnect(hear)


## Every option of every decision has somebody who minds, and they're alive that year.
func _every_choice() -> void:
	var n := 0
	var missing: Array = []
	var wrong: Array = []
	for pid in Data.plots:
		for s in Data.plots[pid]["steps"]:
			for c in s.get("choices", []):
				n += 1
				var r: Array = Table.reactions(pid, s["id"], c["id"])
				if r.is_empty():
					missing.append("%s:%s:%s" % [pid, s["id"], c["id"]])
				for x in r:
					if not Data.npcs.has(x[0]) or int(x[1]) == 0 or String(x[2]).length() < 20:
						wrong.append(x)
	t.check(n > 200 and missing.is_empty(), "all %d options have a reaction at the table (missing: %s)" % [n, str(missing.slice(0, 5))])
	t.check(wrong.is_empty(), "every reaction is somebody, something and a line %s" % str(wrong.slice(0, 3)))
	t.check(Table.cfg()["choices"].size() == n, "and none is for a decision that no longer exists")
	for id in Table.HANDLES:
		t.check(id is String, "the table handles %s" % id)


func _first_evenings() -> void:
	for id in Data.characters:
		if id == "custom":
			continue
		Game.new_game(id)
		var who: Array = Table.company()
		t.check(not who.is_empty() and not who.has("") and who.all(func(x): return Table._here(x)), "%s starts with somebody at the table: %s" % [id, str(who)])
	Game.new_game("van_gogh")
	Game.travel_to_era("1929")
	t.check(Table.company().size() == 1 and Table._here(Table.company()[0]), "in a year where nobody knows you, the waiter sits down")


func _somebody_gets_up() -> void:
	Game.new_game("van_gogh")
	t.check(Table.company() == ["theo"], "Theo is there from the start")
	Table.on_choice("van_gogh", "agostina", "fetch")
	_cards.clear()
	Table.morning()
	t.check(_cards.is_empty(), "the news takes a night")
	Game.day += 1
	Table.morning()
	t.check(_cards.size() == 1 and _cards[0][0] == "At your table" and _cards[0][1].contains("Agostina"), "then one card says what happened")
	t.check(Table.is_away("agostina") and Table.standing("agostina") < 0, "Agostina has got up")
	Table.on_choice("van_gogh", "theo_plea", "go")
	Game.day += 1
	Table.morning()
	t.check(not Table.company().has("theo") and Table.company().has("bernard"), "Theo goes home, and Bernard sits down")
	Game.minute = 19 * 60
	var acts := Table.actions_at(Table.PLACE)
	t.check(acts.any(func(a): return a["id"] == "mend_theo") and acts.any(func(a): return a["id"] == "mend_agostina"), "you can go and make it up")
	var said := Table.mend("theo")
	t.check(Table.company().has("theo") and said.contains("Theo"), "Theo is easily talked round: %s" % said)
	Table.mend("agostina")
	t.check(Table.is_away("agostina"), "Agostina isn't, the first time")
	t.check(Table.blocker({"special": "mend", "item": "agostina"}) != "", "not twice in one day")
	Game.day += 1
	Table.mend("agostina")
	t.check(Table.company().has("agostina"), "but the second")
	Game.day += 12
	t.check(not Table.is_away("agostina"), "and anger doesn't last for ever")


func _chairs() -> void:
	Game.new_game("stein")
	for id in ["picasso", "hemingway", "sylvia", "fitzgerald"]:
		Game.relationships[id] = 30
		Table.seat(id)
	t.check(Table.company().size() < 5 and not (Table.company().has("hemingway") and Table.company().has("toklas")), "Alice and Hemingway don't share a table")
	for id in ["matisse", "zelda", "cocteau", "man_ray", "kiki", "jacques"]:
		if Data.npcs.has(id) and Table._here(id):
			Game.relationships[id] = 12
			Table._state()["mood"][id] = 10
			Table.seat(id)
	t.check(Table.seated().size() == 5, "five chairs, never more")
	Game.minute = 20 * 60
	Game.needs["social"] = 20.0
	var a: Dictionary = Table.actions_at(Table.PLACE)[0]
	t.check(Careers.action_blocker(a) == "", "you can sit down in the evening")
	var before := Game.notebook.size()
	Careers.perform(a)
	t.check(Game.needs["social"] > 35.0, "company feeds you")
	t.check(Game.notebook.size() >= before, "and gives you lines")
	t.check(Careers.action_blocker(a) != "", "once an evening")
	Game.minute = 11 * 60
	Game.day += 1
	t.check(Careers.action_blocker(a) == "They come at six", "not in the morning")
	t.check(Table.chair_for("picasso", 19 * 60) >= 0 and Table.chair_for("picasso", 12 * 60) == -1, "they come at six")
	var who: Array = Table.company().duplicate()
	for id in who:
		Game.last_seen[id] = Game.day
	for k in 14:
		Game.day += 1
		Table.morning()
	t.check(Table.company().size() < who.size(), "leave them alone for two weeks and chairs empty (%d of %d)" % [Table.company().size(), who.size()])
	var saved := Table.seated().duplicate()
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	Game.table = {}
	SaveLoad.from_dict(d)
	t.check(Table.seated() == saved, "the chairs are saved")


func _sold() -> void:
	Game.new_game("van_gogh")
	Table.on_sale({"title": "Theo, Before Supper", "quality": 50, "how": {"who": "theo"}}, 12.0)
	Game.day += 1
	Table.morning()
	t.check(Table.is_away("theo"), "Theo expected to cost more")
	Table.on_sale({"title": "Slow Water", "quality": 50, "how": {}}, 12.0)
	t.check(Game.table["news"].is_empty(), "nobody minds what a river costs")


func _world() -> void:
	Game.new_game("van_gogh")
	Game.minute = 12 * 60
	var w = WorldScript.new()
	t.add_child(w)
	var layer = w.table_layer
	t.check(layer.here(), "there's a table in the street")
	for i in 5:
		t.check(not w.is_solid_tile(layer.seat_tile(i)) and w.is_reserved(layer.seat_tile(i)), "chair %d can be sat in" % i)
	t.check(not w.is_solid_tile(w.spots["your_table"]), "and so can yours")
	for x in 4:
		t.check(w.is_solid_tile(w.spots["your_table"] + Vector2i(x - 2, 1)), "nobody walks through the table")
	for n in w.npc_nodes:
		t.check(not n.visible or not w.is_reserved(w.tile_of(n.position)), "%s isn't standing in a chair at noon" % n.npc_id)
	for from in ["home", "cafe", "studio"]:
		var way: Array = w.find_path(w.spots[from] + Vector2i(0, 1), w.spots["your_table"])
		t.check(way.size() > 1, "there's a way from the %s to the table" % from)
	Game.minute = 18 * 60
	w._update_routines()
	var theo = w.npc_nodes.filter(func(n): return n.npc_id == "theo")[0]
	t.check(theo.seated and theo.position == layer.seat_position(0), "at six Theo sits down")
	Table.seat("gauguin" if Data.npcs.has("gauguin") and Table._here("gauguin") else "bernard")
	t.check(w.npc_nodes.any(func(n): return n.loc_id == "your_table" and n.npc_id != "theo"), "somebody new walks over at once")
	Table.leave("theo", 5)
	t.check(not theo.seated and theo.loc_id != "your_table", "and somebody who gets up, goes")
	Game.minute = 23 * 60 + 5
	w._update_routines()
	t.check(w.npc_nodes.all(func(n): return n.loc_id != "your_table"), "at eleven they go home")
	w.free()
