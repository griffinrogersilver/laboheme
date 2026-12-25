extends RefCounted
## Day 241: what survives, and what turns up again in another year (ideas 2 and 6).

const Legacy = preload("res://scripts/systems/legacy.gd")
const Traces = preload("res://scripts/systems/traces.gd")
const Making = preload("res://scripts/systems/making.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Aging = preload("res://scripts/art/aging.gd")
const Sitters = preload("res://scripts/art/sitters.gd")
const WorldScript = preload("res://scripts/world/world.gd")
const FindCard = preload("res://scripts/ui/find_card.gd")
const Picker = preload("res://scripts/ui/work_picker.gd")

var t: Node
var _n := 0


func run(tests: Node) -> void:
	t = tests
	_data()
	_odds()
	_time()
	_ways()
	_finds()
	_personne()
	_plate()
	_giving()
	_traces()
	_saves()
	_story()
	await _on_screen()


func _work(kind: String = "painting", q: int = 50, risk: String = "own") -> Dictionary:
	_n += 1
	return {"type": kind, "title": "Work %d" % _n, "quality": q, "value": 10.0, "era": Game.era_id, "day": Game.day, "how": {"risk": risk}, "luck": 0.5}


func _data() -> void:
	var c := Legacy.cfg()
	for fam in ["painting", "paper", "song", "manuscript"]:
		t.check((c["alive"][fam] as Array).size() >= 4 and (c["lost"][fam] as Array).size() >= 4, "%s has ways to last and to be lost" % fam)
		for era in Data.era_order:
			for way in c["ways"]:
				var e := {"type": {"painting": "painting", "paper": "poem", "song": "song", "manuscript": "manuscript"}[fam], "title": "x", "luck": 0.3, "left": {"era": era, "way": way}}
				for alive in [true, false]:
					var s := Legacy.story(e, alive)
					t.check(String(s["t"]) != "" and not String(s["t"]).contains("{"), "%s from %s, %s: there's something to say" % [fam, era, way])
		for f in c["finds"][fam]:
			t.check(Data.eras.has(f["era"]) and Data.locations.has(f["at"]) and Data.location_open(f["at"], f["era"]), "a find at a real place: %s %s" % [f["era"], f["at"]])
	for era in Data.era_order:
		if era != "1872":
			t.check(c["buy_back"].has(era), "there's a price in %s" % era)


func _odds() -> void:
	Game.new_game("van_gogh")
	Game.reputation = 10.0
	var sold := Legacy.leave(_work(), "gallery", {"loc": "gallery"})
	var stall := Legacy.leave(_work(), "market", {"loc": "market"})
	t.check(Legacy.odds(sold) > Legacy.odds(stall) + 15, "a dealer keeps things better than a stall (%d, %d)" % [Legacy.odds(sold), Legacy.odds(stall)])
	var tame := Legacy.leave(_work("painting", 50, "safe"), "gallery")
	var bold := Legacy.leave(_work("painting", 50, "all"), "gallery")
	t.check(Legacy.odds(bold) > Legacy.odds(sold) and Legacy.odds(sold) > Legacy.odds(tame), "what surprised people is remembered; what pleased them is not")
	var fine := Legacy.leave(_work("painting", 90), "gallery")
	t.check(Legacy.odds(fine) > Legacy.odds(sold) + 8, "being good helps, but it isn't everything")
	Game.relationships["theo"] = 10
	var gift := Legacy.leave(_work(), "gift", {"who": "theo"})
	var before := Legacy.odds(gift)
	Game.relationships["theo"] = 90
	t.check(Legacy.odds(gift) > before + 12, "a gift lasts as well as the friendship")
	t.check(Legacy.odds(Legacy.leave(_work(), "burnt")) == 0 and Legacy.odds(Legacy.leave(_work(), "plate")) == 100, "ashes are ashes, and Ondine's nail holds")
	Game.set_flag("ending_named")
	t.check(Legacy.odds(sold) > 46, "with Honorine Vial looking after things, everything lasts better")
	t.check(Legacy.word(sold) != "" and Legacy.did(sold).contains("1887"), "and it can be put into words: %s It %s." % [Legacy.did(sold), Legacy.word(sold)])


func _time() -> void:
	Game.new_game("monet")
	var hits := {"1887": 0, "1925": 0, "1971": 0}
	var back := false
	for i in 300:
		var e := _work()
		e["luck"] = i / 300.0
		e["left"] = {"way": "gallery", "era": "1874", "rep": 10}
		var was := true
		for era in ["1887", "1925", "1947", "1971"]:
			var now := Legacy.alive_in(e, era)
			back = back or (now and not was)
			was = now
			if hits.has(era) and now:
				hits[era] += 1
	t.check(not back, "nothing comes back from the dead")
	t.check(hits["1887"] > hits["1925"] and hits["1925"] > hits["1971"] and hits["1971"] > 40, "the longer it is, the fewer are left (%s)" % str(hits))


func _ways() -> void:
	Game.new_game("van_gogh")
	Economy.create_work("painting", "painting", 40.0)
	Economy.sell_work(0, "gallery")
	t.check(Game.legacy.size() == 1 and Game.legacy[0]["left"]["way"] == "gallery" and Game.legacy[0].has("luck"), "selling a picture sends it out into the world")
	Economy.create_work("poem", "poetry", 14.0)
	Economy.sell_work(0, "cafe")
	t.check(Game.legacy[1]["left"]["way"] == "print", "a poem sold is a poem printed")
	Economy.create_work("painting", "painting", 40.0)
	Careers._consume_work("painting")
	t.check(Game.legacy.size() == 3 and Game.legacy[2]["left"]["way"] == "story", "one traded for paint goes too")
	Economy.create_work("painting", "painting", 40.0)
	Economy._lose_on_the_landing()
	t.check(Game.works.is_empty() and Game.legacy[3]["left"]["way"] == "evicted", "an eviction costs you one")
	for i in Legacy.KEPT + 5:
		var w := _work()
		w["luck"] = float(i % 20) / 20.0   # some lucky, some not, every time the test runs
		Legacy.leave(w, "market")
	t.check(Game.legacy.size() == Legacy.KEPT, "the ledger is only so long")
	var ends := Legacy.final()
	t.check(ends.size() == Game.legacy.size() and ends.any(func(x): return x["alive"]) and ends.any(func(x): return not x["alive"]), "in the end some last and some don't")
	Economy.create_work("painting", "painting", 40.0)
	t.check(Legacy.final().size() == Game.legacy.size() + 1, "what's still in your room counts as well")


func _finds() -> void:
	Game.new_game("monet")
	Game.set_flag("clock_unlocked")
	for i in 6:
		var e := _work()
		e["luck"] = 0.01 * i
		Legacy.leave(e, "gallery", {"loc": "gallery"})
	Game.travel_to_era("1971")
	t.check(Game.finds.size() > 0 and Game.finds.size() <= Legacy.FINDS, "in 1971 something of yours has turned up (%d)" % Game.finds.size())
	var f: Dictionary = Game.finds[0]
	var at: String = f["at"]
	t.check(Careers.actions_at(at).any(func(a): return a["id"] == "find_work"), "and you can go and look at it")
	Game.money = 1.0
	var n := Game.legacy.size()
	t.check(Legacy.settle_find(at, "buy").begins_with("They want more") and Game.legacy.size() == n, "you can't buy it back for one franc")
	Game.money = 500.0
	Legacy.settle_find(at, "buy")
	t.check(Game.legacy.size() == n - 1 and Game.works.size() == 1 and Game.works[0]["era"] == "1874" and Game.money < 500.0, "with money you can, and it's yours again")
	if Game.finds.size() > 0:
		var g: Dictionary = Game.finds[0]
		var i := Legacy._entry_of(g)
		var was := Legacy.odds(Game.legacy[i])
		Legacy.settle_find(g["at"], "tell")
		t.check(Legacy.odds(Game.legacy[i]) > was + 15, "telling them what it is gives it a better chance")
	Game.travel_to_era("1874")
	t.check(Game.finds.is_empty(), "nothing turns up before you've made it")
	t.check(Legacy.ledger() != "" and Careers.actions_at("horloge").any(func(a): return a["id"] == "ask_after"), "Ondine keeps the ledger")


func _personne() -> void:
	Game.new_game("van_gogh")
	Game.set_flag("clock_unlocked")
	for i in 5:
		var w := _work("painting", 30 + i)
		w["day"] = 1
		Game.works.append(w)
	Game.day = 10
	Legacy.morning()
	t.check(Game.works.size() == 5, "she doesn't come for what's new")
	Game.day = 30
	Legacy.morning()
	t.check(Game.works.size() == 4 and Game.legacy[-1]["left"]["way"] == "taken" and int(Game.legacy[-1]["quality"]) == 30, "she comes for what nobody has looked at")
	Legacy.morning()
	t.check(Game.works.size() == 4, "and not twice in a week")
	Game.day = 60
	Game.relationships["personne"] = 40
	Legacy.morning()
	t.check(Game.works.size() == 5 and not Game.legacy.any(func(e): return e["left"]["way"] == "taken"), "a friend of hers gets things back")


func _plate() -> void:
	for named in [true, false]:
		Game.new_game("van_gogh")
		Game.works = [_work("painting", 40), _work("painting", 82), _work("painting", 60)]
		Legacy.hang_on_the_nail(named)
		var e: Dictionary = Game.legacy[-1]
		t.check(int(e["quality"]) == 82 and e["left"]["way"] == "plate" and Game.works.size() == 2 and e.has("by") == named, "the best goes on the nail, under %s name" % ("her" if named else "your"))
		t.check(Legacy.alive_in(e, "1971"), "and is safe there")
	Game.set_flag("ending_named")
	Legacy.rename()
	t.check(Data.npcs["personne"]["name"] == "Honorine Vial", "she has her name back")
	Game.new_game("van_gogh")
	Legacy.rename()
	t.check(Data.npcs["personne"]["name"] == "Madame Personne", "but not in the next life")


func _giving() -> void:
	Game.new_game("van_gogh")
	t.check(Legacy.can_give("theo") != "", "nothing to give yet")
	Game.works = [_work("painting", 70)]
	Game.relationships["theo"] = 20
	var line := Legacy.give("theo", Game.works[0])
	t.check(line != "" and Game.works.is_empty() and Game.relationship("theo") > 28 and Game.legacy[-1]["left"]["who"] == "theo", "a picture given is a friendship kept: %s" % line)
	Game.works = [_work()]
	t.check(Legacy.can_give("theo") != "" and Legacy.give("theo", Game.works[0]) == "", "not every day")


func _traces() -> void:
	Game.new_game("monet")
	t.check(Traces.actions_at("horloge").is_empty(), "nothing to leave until the clock is open")
	Game.set_flag("clock_unlocked")
	t.check(Traces.actions_at("horloge").size() == 1 and Traces.actions_at("bookstalls").size() == 3, "a tree to plant, a letter to hide")
	Traces.leave("tree")
	Traces.leave("initials")
	Traces.leave("letter", "question")
	t.check(Traces.leave("tree") == "" and Game.traces.size() == 3, "once each")
	t.check(String(Traces.tree_now()[0]) == "sapling", "it's only a stick this year")
	var sizes: Array = []
	for era in ["1887", "1925", "1947", "1971"]:
		Game.travel_to_era(era)
		sizes.append(String(Traces.tree_now()[0]))
		t.check(Traces.actions_at("cafe").any(func(a): return a["id"] == "find_initials"), "%s: your initials are there" % era)
		t.check(Traces.answers().size() >= sizes.size(), "%s: somebody has answered your letter" % era)
		Traces.find("initials")
		Traces.find("letter")
		t.check(Traces.find("tree") != "", "%s: you can sit by your tree" % era)
	t.check(sizes[0] == "young" and sizes[3] == "ancient", "the tree grows (%s)" % str(sizes))
	t.check(Traces.answers().size() == 5, "by 1971 five hands have written under yours")
	Game.travel_to_era("1872")
	t.check(Traces.tree_now().is_empty(), "before you planted it there's no tree")
	Game.new_game("kerlan")
	Game.set_flag("clock_unlocked")
	t.check(Traces.actions_at("horloge").is_empty(), "in 1971 there's no later year to find it in")
	for k in Traces.cfg()["letter"]["kinds"]:
		for era in ["1874", "1887", "1925", "1929", "1947", "1971"]:
			t.check(String(k["answers"].get(era, "")) != "", "letter %s has an answer in %s" % [k["id"], era])


func _saves() -> void:
	Game.new_game("monet")
	Game.set_flag("clock_unlocked")
	Legacy.leave(_work(), "gallery", {"loc": "gallery"})
	Traces.leave("tree")
	Game.relationships["tictac"] = 12
	Game.counters["talk:tictac"] = 2
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	Game.reset_state()
	SaveLoad.from_dict(d)
	t.check(Game.legacy.size() == 1 and Game.legacy[0]["left"]["era"] == "1874" and Game.traces.size() == 1, "the ledger and the tree survive a save")
	t.check(Game.relationship("personne") == 12 and Game.count("talk:personne") == 2 and not Game.relationships.has("tictac"), "an older save's grey gentleman becomes Madame Personne")
	t.check(Legacy.odds(Game.legacy[0]) > 0, "and the odds still work out")


func _story() -> void:
	t.check(Data.npcs.has("personne") and not Data.npcs.has("tictac"), "Madame Personne has the part")
	Game.new_game("custom", {"name": "Walker", "career": "painter", "era": "1887", "look": {}})
	Game.works = [_work("painting", 75)]
	Game.set_flag("clock_unlocked")
	Game.plot_state["lost_hours"]["step"] = Data.plots["lost_hours"]["steps"].size() - 1
	var act := {}
	for a in Careers.actions_at("horloge"):
		if a["id"] == "lh_free":
			act = a
	t.check(not act.is_empty(), "the plate waits at the café")
	Game.minute = 10 * 60
	Careers.perform(act)
	Plots.check()
	t.check(Game.has_flag("ending_named") and Game.plot_state["lost_hours"].get("done", false) and Game.legacy[-1].get("by", "") == "Honorine Vial", "cutting her name ends the story")


func _on_screen() -> void:
	var fresh := Sitters.still_life(1, "Summer")
	var old := Aging.age(fresh, 97, 3, 0.8)
	t.check(old.get_size() == fresh.get_size() and old.get_data() != fresh.get_data(), "a hundred years show")
	t.check(Aging.age(fresh, 97, 3, 0.8).get_data() == old.get_data(), "and always the same way")
	Game.new_game("monet")
	Game.set_flag("clock_unlocked")
	Traces.leave("tree")
	var e := _work()
	e["luck"] = 0.0
	Legacy.leave(e, "gallery", {"loc": "gallery"})
	Game.travel_to_era("1971")
	var w = WorldScript.new()
	t.add_child(w)
	t.check(w.traces_layer.get_node_or_null("your_tree") != null, "your tree stands in the street")
	t.check(w.traces_layer.get_node_or_null("found_work") != null or not w.spots.has(String(Game.finds[0]["at"])), "and your picture leans where you'll find it")
	var tree: Vector2 = Vector2((w.spots["horloge"] + w.traces_layer.TREE_BESIDE) * 16) + Vector2(8, 14)
	t.check(String(w.note_near(tree)).contains("plane tree"), "with a caption")
	w.queue_free()
	var card = FindCard.new()
	t.add_child(card)
	card.open_at(String(Game.finds[0]["at"]))
	t.check(card.is_open, "the card opens on what you found")
	card._settle(String(Game.finds[0]["at"]), "tell")
	t.check(not card.is_open and Game.finds.is_empty(), "and closes when you've decided")
	card.queue_free()
	var pick = Picker.new()
	t.add_child(pick)
	var got: Array = []
	pick.open_for("Which?", "One of these.", [_work(), _work("poem")], func(x): got.append(x))
	pick._choose()
	t.check(got.size() == 1 and not pick.is_open, "the picker hands back one work")
	pick.queue_free()
	await t.get_tree().process_frame
