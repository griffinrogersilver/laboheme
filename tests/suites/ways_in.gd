extends RefCounted
## Day 250: the ways in. A gift and a challenge for each life, how hard Paris is, the first time free, three
## choices and then More, asking the way, the opening pages, a friend on the first morning, a page at bedtime.

const Nature = preload("res://scripts/systems/nature.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Useful = preload("res://scripts/systems/useful.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const Ways = preload("res://scripts/systems/ways.gd")
const Live = preload("res://scripts/systems/live.gd")
const Friend = preload("res://scripts/systems/friend.gd")
const Bedtime = preload("res://scripts/systems/bedtime.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const Making = preload("res://scripts/systems/making.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Card = preload("res://scripts/ui/life_card.gd")
const Night = preload("res://scripts/ui/night_page.gd")
const Menu = preload("res://scripts/ui/action_menu.gd")
const Player = preload("res://scripts/world/player.gd")
const WorldScript = preload("res://scripts/world/world.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	var unlocks := SaveLoad.unlock_path
	SaveLoad.unlock_path = "user://unlocks_ways_test.json"
	_natures()
	_how_hard()
	_the_first_time()
	_three_choices()
	_the_way()
	_the_cost_of_it()
	_bedtime()
	await _pages()
	await _the_friend()
	SaveLoad.unlock_path = unlocks
	Game.first_steps = {}
	Game.way = {}
	Game.ui_lock = 0
	Game.running = false


func _begin(life: String) -> void:
	Game.new_game(life)
	Game.ui_lock = 0
	Game.weather = "clear"


func _natures() -> void:
	for id in Data.characters:
		_begin(id) if id != "custom" else Game.new_game("custom", {"name": "Nobody", "career": "poet", "era": "1887"})
		var g := Nature.gift()
		var c := Nature.challenge()
		t.check(g.get("name", "") != "" and c.get("name", "") != "" and g["because"].length() > 20 and c["because"].length() > 20, "%s has a gift and a challenge, and a reason for each" % id)
		t.check(not String(g["says"]).contains("%") and String(g["says"]).length() < 90 and String(c["says"]).length() < 90, "%s's are said shortly" % id)
	_begin("van_gogh")
	var paint: Dictionary = Careers.actions_at("quay").filter(func(a): return a["id"] == "plein_air")[0]
	var his := Careers.minutes_of(paint)
	var hunger := Nature.by("fall", {"need": "hunger"})
	_begin("cezanne")
	t.check(his < int(paint["minutes"]) and Careers.minutes_of(paint) > int(paint["minutes"]), "Van Gogh's quick (%d) and Cézanne's slow (%d)" % [his, Careers.minutes_of(paint)])
	t.check(hunger > 1.0 and Nature.by("fall", {"need": "hunger"}) == 1.0, "and it's Van Gogh who forgets to eat")
	t.check(float(Nature.quality("painting", {})[0]) > 0.0 and float(Nature.quality("poem", {})[0]) == 0.0, "Cézanne's eye is for pictures")
	_begin("monet")
	t.check(float(Nature.quality("painting", {"at": "quay"})[0]) > 0.0 and float(Nature.quality("painting", {"at": "studio"})[0]) == 0.0, "Monet's is for the open air")
	var usual := float(Data.era("1874").get("rent", 20))
	t.check(Economy.weekly_rent() > usual * 1.2 * Economy.HOME_RENT_FACTOR[Game.home_level], "and he can't afford his house")
	_begin("hemingway")
	t.check(float(Nature.quality("story", {"minute": 9 * 60})[0]) > 0.0 and float(Nature.quality("story", {"minute": 15 * 60})[0]) == 0.0, "Hemingway's best before noon")
	_begin("kiki")
	t.check(float(Nature.quality("song", {"minute": 9 * 60})[0]) < 0.0, "Kiki isn't")
	_begin("rimbaud")
	t.check(float(Nature.quality("poem", {"risk": "all"})[0]) > 0.0 and float(Nature.quality("poem", {"risk": "safe"})[0]) == 0.0 and Nature.by("friend") < 1.0, "Rimbaud risks everything, friends included")
	_begin("verlaine")
	var dry := float(Nature.quality("poem", {})[0])
	Game.weather = "rain"
	t.check(float(Nature.quality("poem", {})[0]) > dry, "Verlaine likes the rain")
	_begin("sartre")
	Game.money = 400.0
	Nature.morning()
	t.check(Game.money < 400.0 and Game.money > 300.0, "Sartre wakes up poorer")
	Game.money = 40.0
	Nature.morning()
	t.check(Game.money == 40.0, "but never with nothing")
	_begin("valadon")
	Game.reputation = 5.0
	var low := Nature.by("sell", {"kind": "painting"})
	Game.reputation = 60.0
	t.check(low < 1.0 and Nature.by("sell", {"kind": "painting"}) == 1.0, "Valadon's name catches up with her work")
	_begin("lautrec")
	var health: float = Game.needs["health"]
	Game.do_action(Careers.actions_at("cafe").filter(func(a): return a["id"] == "wine")[0])
	t.check(Game.needs["health"] < health - 5.0, "one more glass costs Lautrec something")
	_begin("picasso")
	t.check(float(Nature.quality("painting", {"manner": "planes"})[0]) == 0.0, "Picasso's first is all right")
	Game.works.append({"type": "painting", "title": "x", "quality": 40, "value": 5.0, "how": {"manner": "planes"}})
	t.check(float(Nature.quality("painting", {"manner": "planes"})[0]) < 0.0 and float(Nature.quality("painting", {"manner": "flat"})[0]) == 0.0, "the same again bores him")


func _how_hard() -> void:
	var fell := {}
	for id in HowHard.cfg()["order"]:
		_begin("theo_nobody" if false else "monet")
		Game.hard = "" if id == "honest" else id
		Game.needs["hunger"] = 80.0
		Needs.decay(600, false)
		fell[id] = 80.0 - float(Game.needs["hunger"])
	t.check(fell["gentle"] < fell["honest"] and fell["honest"] < fell["hard"], "you get hungry more slowly in a gentle Paris %s" % [fell])
	_begin("monet")
	t.check(HowHard.id() == "honest" and HowHard.fall() == 1.0, "a life from before is as it was")
	for id in ["gentle", "honest"]:
		_begin("monet")
		Game.hard = "" if id == "honest" else id
		for k in 5:
			Game.money = 0.0
			Economy._collect_rent()
		t.check((Game.home_level > 0) == (id == "gentle"), "%s: %s" % [id, "nobody's put out" if id == "gentle" else "miss it and you are"])
	Game.hard = "gentle"
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	_begin("renoir")
	SaveLoad.from_dict(d)
	t.check(Game.hard == "gentle", "it's saved with the life")
	d.erase("hard")
	d.erase("last_night")
	SaveLoad.from_dict(d)
	t.check(HowHard.id() == "honest", "and an old save has no opinion")


func _the_first_time() -> void:
	_begin("monet")
	var meal: Dictionary = Careers.actions_at("cafe").filter(func(a): return a["id"] == "meal")[0]
	t.check(Careers.cost_of(meal) > 0.0 and not HowHard.first("supper"), "a life from before pays for its supper")
	Game.set_flag("newcomer")
	Game.money = 0.0
	Game.needs["hunger"] = 20.0
	t.check(Careers.action_blocker(meal) == "" and Careers.describe(meal).contains("free"), "a new face eats free, even with nothing")
	Game.do_action(meal)
	t.check(float(Game.needs["hunger"]) > 60.0 and Careers.action_blocker(meal) != "", "once")
	Game.money = 0.0
	Economy._collect_rent()
	t.check(Game.rent_arrears == 0, "the first late rent is let go")
	Economy._collect_rent()
	t.check(Game.rent_arrears == 1, "the next one isn't")
	var rep := Game.reputation
	t.check(HowHard.first("nail"), "the first Saturday's still to come")
	Game.works.append({"type": "painting", "title": "A Bad One", "quality": 3, "value": 6.0, "era": Game.era_id, "day": 1})
	var out := {"hands": 0, "risk": "all", "day": 6, "era": Game.era_id}
	Verdict._settle(Game.works.back(), out)
	t.check(Game.reputation >= rep and float(Game.works.back()["value"]) >= 6.0 and out.get("first", false), "no hands at all, and no harm done")
	rep = Game.reputation
	Verdict._settle(Game.works.back(), {"hands": 0, "risk": "own", "day": 13, "era": Game.era_id})
	t.check(Game.reputation < rep, "the second Saturday can hurt")
	_begin("monet")
	Game.set_flag("newcomer")
	Game.hard = "hard"
	t.check(not HowHard.first("supper"), "and on hard, nothing's free")


func _three_choices() -> void:
	_begin("monet")
	var menu = Menu.new()
	t.add_child(menu)
	for loc in ["home", "cafe", "studio", "gallery", "market", "quay", "bookshop"]:
		menu.open_location(loc)
		var rows: Array = menu._rows()
		var n: int = menu._list.get_child_count()
		if rows.size() > Useful.SHOW + 1:
			t.check(n == Useful.SHOW + 1, "%s: three things, and More (%d of %d)" % [loc, n, rows.size()])
			menu._show_all()
			t.check(menu.find_children("*", "Button", true, false).size() == rows.size() + 1, "%s: and then all of them, and Leave" % loc)
		else:
			t.check(n >= rows.size(), "%s: a short list is just a list" % loc)
		menu.close_modal()
	Game.short_menus = false
	menu.open_location("home")
	t.check(menu._list.get_child_count() > 6, "or all of it at once, if you'd rather")
	Game.short_menus = true
	menu.close_modal()
	menu.free()
	# and they're the right three
	var best := func(loc: String) -> String:
		var top := ""
		var s := -INF
		for a in Careers.actions_at(loc):
			var u: Array = Useful.of(a)
			if float(u[0]) > s:
				s = float(u[0])
				top = String(a["id"])
		return top
	Game.needs["hunger"] = 15.0
	t.check(best.call("cafe") in ["meal", "coffee"], "hungry, at the café, it's food (%s)" % best.call("cafe"))
	Game.needs["hunger"] = 90.0
	Game.minute = 22 * 60
	t.check(best.call("home") == "sleep", "at ten at night, at home, it's bed")
	Game.minute = 10 * 60
	Game.needs["energy"] = 90.0
	t.check(best.call("quay") == "plein_air", "in the morning, by the river, it's the easel (%s)" % best.call("quay"))
	_begin("lautrec")
	t.check(best.call("studio") == "paint_canvas" or Goals.wants(Careers.actions_at("studio").filter(func(a): return a["id"] == best.call("studio"))[0]), "and where the story wants something, that (%s)" % best.call("studio"))
	# every life's next goal, if it's something done in a place, is among that place's three
	for id in Data.characters:
		if id == "custom":
			continue
		_begin(id)
		var pid := Goals.followed()
		for loc in ["cafe", "home", "studio", "quay", "cabaret", "bookshop", "gallery", "salon", "market"]:
			var acts: Array = Careers.actions_at(loc).filter(func(a): return Careers.action_blocker(a) == "")
			var asked: Array = acts.filter(func(a): return Goals.wants(a, pid))
			if asked.is_empty():
				continue
			acts.sort_custom(func(a, b): return float(Useful.of(a)[0]) > float(Useful.of(b)[0]))
			t.check(acts.slice(0, 3).any(func(a): return Goals.wants(a, pid)), "%s: what the story wants is in the first three at the %s" % [id, loc])


func _the_way() -> void:
	for id in ["van_gogh", "colette", "morrison", "stein"]:
		_begin(id)
		Game.money = 30.0
		for k in Game.NEED_KEYS:
			for n in Game.NEED_KEYS:
				Game.needs[n] = 60.0
			Game.needs[k] = 12.0
			var w := Ways.to(k)
			t.check(not w.is_empty() and Goals.in_scene(String(w["loc"]), "seine") and String(w["text"]).length() > 8, "%s: there's a way to more %s (%s)" % [id, k, w.get("text", "")])
	_begin("van_gogh")
	Game.money = 0.0
	Game.needs["hunger"] = 10.0
	Game.works.append({"type": "painting", "title": "Something Blue", "quality": 40, "value": 12.0, "era": "1887", "day": 1})
	t.check(Ways.start("hunger") and Game.way["loc"] == "cafe" and Ways.title() == "Food", "with nothing in your pocket, it's supper for a picture")
	Ways.check()
	t.check(not Game.way.is_empty(), "it stays till you've eaten")
	Game.change_need("hunger", 40.0)
	Ways.check()
	t.check(Game.way.is_empty(), "and then it lets go")
	t.check(Ways.start("rent") and Game.way["loc"] == "gallery", "short of the rent, it's the gallery")
	Game.advance_time(60 * (Ways.HOURS + 1))
	Ways.check()
	t.check(Game.way.is_empty(), "it doesn't nag")
	# each thing that happens to you is explained once
	_begin("van_gogh")
	Game.needs["hunger"] = 10.0
	Game.needs["inspiration"] = 60.0
	var s := HowYouAre.news()
	t.check(s["id"] == "hunger_bad" and String(s["does"]) != "" and String(s["helps"]) != "", "the first time you're starving, somebody says what that means")
	t.check(HowYouAre.news().is_empty(), "once")


func _the_cost_of_it() -> void:
	_begin("van_gogh")
	Game.needs = {"hunger": 12.0, "energy": 45.0, "social": 40.0, "inspiration": 45.0, "health": 60.0}
	var m := Needs.work_multiplier()
	var c := Making.what_it_cost(Game.needs, m, 30)
	t.check(c["why"] == "You were hungry" and int(c["quality"]) > 33, "painted hungry, it says so, and what it would have been (%s)" % [c])
	Game.needs = {"hunger": 90.0, "energy": 90.0, "social": 90.0, "inspiration": 90.0, "health": 90.0}
	t.check(Making.what_it_cost(Game.needs, Needs.work_multiplier(), 40).is_empty(), "and says nothing when there's nothing to say")
	t.check(Player.body_says() == "", "a body that's well keeps quiet")
	Game.needs["energy"] = 44.0
	t.check(Player.body_says() == "energy" and HowYouAre.need("energy")["state"] == HowYouAre.FINE, "it yawns before the bar turns")


func _bedtime() -> void:
	_begin("van_gogh")
	Bedtime.wake()
	Game.do_action(Careers.actions_at("quay").filter(func(a): return a["id"] == "plein_air")[0])
	Game.day = 2
	var p := Bedtime.page()
	t.check(p["title"] == "Monday night" and p["lines"].size() == 3, "three lines at bedtime")
	t.check(String(p["lines"][0][1]).contains(String(Game.works.back()["title"])), "what you made (%s)" % p["lines"][0][1])
	for l in p["lines"]:
		t.check(String(l[1]).length() > 5 and String(l[1]).length() < 200 and not String(l[1]).contains("{"), "%s: %s" % [l[0], l[1]])
	for id in Data.characters:
		if id != "custom":
			_begin(id)
			Bedtime.wake()
			Game.day = 2
			for q in [Bedtime.page(), Bedtime.so_far()]:
				t.check(q["lines"].all(func(l): return String(l[1]).length() > 4 and not String(l[1]).contains("{")), "%s: %s" % [id, q["title"]])
	t.check(Bedtime.been_away(int(Time.get_unix_time_from_system()) - 3 * 86400) and not Bedtime.been_away(int(Time.get_unix_time_from_system()) - 3600) and not Bedtime.been_away(0), "three days is away; an hour isn't")
	var n = Night.new()
	t.add_child(n)
	var lock: int = Game.ui_lock
	n.show_page(Bedtime.so_far())
	t.check(n.is_open and n.find_children("*", "Button", true, false).size() == 1, "one button")
	n._done()
	t.check(not n.is_open and Game.ui_lock == lock, "and out")
	n.free()


func _pages() -> void:
	for id in Data.characters:
		if id == "custom":
			Game.new_game("custom", {"name": "Nobody", "career": "vendor", "era": "1947"})
		else:
			_begin(id)
		Game.ui_lock = 0
		var c = Card.new()
		t.add_child(c)
		var begun := [0]
		c.begun.connect(func() -> void: begun[0] += 1)
		c.begin()
		var words := 0
		for k in c._pages():
			await t.get_tree().process_frame
			await t.get_tree().process_frame
			var said := " ".join(PackedStringArray(c.find_children("*", "Label", true, false).map(func(l): return l.text)))
			words = maxi(words, said.split(" ").size())
			t.check(not said.contains("{") and c.panel.size.y <= 340.0, "%s, page %d: fits (%d high)" % [id, k + 1, int(c.panel.size.y)])
			if k == 2:
				c._choose("gentle")
			else:
				c._next()
		t.check(begun[0] == 1 and not c.is_open and Game.ui_lock == 0 and Game.hard == "gentle" and Game.has_flag("newcomer"), "%s: and then it begins" % id)
		t.check(words < 110, "%s: no page is a lecture (%d words)" % [id, words])
		c.free()
	# skipping still asks how hard
	_begin("monet")
	var c = Card.new()
	t.add_child(c)
	c.begin()
	c.skip()
	t.check(c.page == 2 and c.is_open, "B skips to the choice")
	c.skip()
	t.check(c.is_open and c.page == 2, "but not past it")
	c.guided = true
	c._choose("honest")
	t.check(Game.hard == "" and FirstSteps.on(), "and you can ask to be shown round")
	c.skip()
	t.check(not c.is_open, "then you're out")
	c.again()
	t.check(c._pages() == 3, "read again, it doesn't ask")
	for k in 3:
		c._next()
	t.check(not c.is_open and Game.ui_lock == 0, "and closes")
	c.free()


func _the_friend() -> void:
	for id in Data.characters:
		var life: String = id
		if life == "custom":
			Game.new_game("custom", {"name": "Nobody", "career": "bard", "era": "1929"})
		else:
			_begin(life)
		t.check(Friend.id() == "", "%s: nobody shows you round unless you ask" % life)
		FirstSteps.start()
		var who := Friend.id()
		t.check(who != "" and Data.npcs[who].get("character", "") != life, "%s is shown round by %s" % [life, who])
		t.check(Friend.cue("make", false).size() == 2 and Friend.cue("make", false).is_empty(), "%s: hello, once" % life)
		t.check(Friend.cue("make", true).size() == 2 and Friend.cue("eat", true).size() == 1 and Friend.cue("story", true).size() == 1, "%s: they do it, you do it, supper, goodbye" % life)
	# and in the street
	_begin("van_gogh")
	FirstSteps.start()
	Game.minute = 9 * 60
	var w = WorldScript.new()
	t.add_child(w)
	var p = Player.new()
	p.world = w
	w.player = p
	w.add_child(p)
	p.position = w.standing_at(w._nearest_walkable(w.spots["home"] + Vector2i(0, 1)))
	var f = w.friend_walk
	for k in 5:
		f._process(0.4)
	var theo = f._npc
	t.check(theo != null and theo.npc_id == "theo" and theo.visible and theo.led and theo.position.distance_to(p.position) < 90.0, "Theo's at the door")
	t.check(f._label.visible and f._label.text.contains("Vincent"), "and says good morning")
	var quay: Vector2 = Vector2(w.beside("quay") * 16) + Vector2(8, 8)
	for k in 4000:
		f._process(1.0 / 30.0)
		theo._process(1.0 / 30.0)
		if theo.position.distance_to(p.position) > 56.0:
			var way: Array = w.find_path(w.tile_of(p.position), w.tile_of(theo.position))
			if not way.is_empty():
				p.position = p.position.move_toward(w.standing_at(way[0]), 2.2)
		if theo.position.distance_to(quay) < 12.0:
			break
	t.check(theo.position.distance_to(quay) < 20.0, "he walks you to the river (%s)" % theo.position)
	t.check(p.position.distance_to(theo.position) < 110.0, "and never gets far ahead")
	Game.minute = 14 * 60
	w._last_hour = -1
	w._update_routines()
	t.check(theo.led and theo.position.distance_to(quay) < 30.0, "his own day waits")
	Friend.leave()
	for k in 3:
		f._process(0.4)
	t.check(not theo.led and theo.loc_id == "gallery", "then he goes to work")
	w.free()
