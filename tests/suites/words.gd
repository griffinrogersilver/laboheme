extends RefCounted
## Day 248, after reading a month of six lives from end to end (tests/month.gd): nothing is said twice
## when there's something else to say, and nobody says what they couldn't.

const Press = preload("res://scripts/systems/press.gd")
const Table = preload("res://scripts/systems/table.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Commissions = preload("res://scripts/systems/commissions.gd")
const Birthdays = preload("res://scripts/systems/birthdays.gd")
const History = preload("res://scripts/systems/history.gd")
const Invitations = preload("res://scripts/systems/invitations.gd")
const Weather = preload("res://scripts/systems/weather.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_papers()
	_at_the_table()
	_saturdays()
	_titles()
	_who_asks()
	_ages()
	_years_to_come()


## Real headlines in the order they happened, each once; page four in between, and nothing twice.
func _papers() -> void:
	for era in Data.era_order:
		Game.new_game("custom", {"name": "Lecteur", "career": "poet", "era": era})
		Game.reputation = 0.0
		var real: Array = []
		var small: Array = []
		var both := 0
		var list: Array = Press.cfg()["eras"][era]
		for d in range(1, 57):
			Game.day = d
			var h := Press.morning()
			if list.has(h):
				real.append(h)
				both += 1 if d % 2 == 0 else 0
			elif h != "":
				small.append(h)
		t.check(real == list, "%s: what happened, in order, once (%d)" % [era, real.size()])
		var once := {}
		for h in small:
			once[h] = true
		t.check(small.size() >= 20 and once.size() == small.size(), "%s: and nothing twice on page four in a year (%d of %d)" % [era, once.size(), small.size()])
		t.check(Press.today() == list[-1], "%s: the newsboy has the latest" % era)
	for x in Press.cfg()["page_four"]:
		t.check(int(x[0]) <= int(x[1]) and String(x[2]).length() < 170 and String(x[2]).ends_with("."), "page four: %s" % String(x[2]).left(30))


func _at_the_table() -> void:
	Game.new_game("satie")
	Game.ui_lock = 0
	for id in ["salis", "valadon", "lautrec"]:
		Game.relationships[id] = 50
		Table.seat(id)
	var heard := {}
	var twice := 0
	for d in 40:
		Game.day = 2 + d
		Game.minute = 19 * 60
		var said := Table._sit()
		t.check(not said.contains("{") and said.length() > 20, "the evening of day %d makes sense" % Game.day)
		twice += 1 if heard.has(said) else 0
		heard[said] = true
	t.check(twice == 0, "forty evenings, and no two the same")
	Table.leave("valadon", 0)
	Table.leave("lautrec", 0)
	for d in 12:
		Game.day = 60 + d
		var said := Table._sit()
		t.check(not said.contains("{") and said.contains("Salis") and not said.contains(" are "), "one friend is one friend: %s" % said.left(60))
	Game.new_game("rimbaud")
	Game.relationships["mathilde"] = 60
	Game.relationships["carjat"] = 60
	t.check(Table.wont("mathilde") and Table.wont("carjat") and Table.seat("mathilde").is_empty() and not Table.seated().has("mathilde"), "Verlaine's wife doesn't sit down with Rimbaud")
	t.check(Table._would_come() == "" or not Table.wont(Table._would_come()), "and isn't asked to")
	Game.new_game("verlaine")
	t.check(not Table.wont("carjat") and Table.seated().has("mathilde"), "with her husband it's another matter")
	Game.new_game("stein")
	Game.relationships["hemingway"] = 60
	Game.last_seen["toklas"] = 20
	for d in range(2, 20, 2):
		Game.day = d
		Table._drift()
	t.check(Table.seated().has("toklas") and not Table.seated().has("hemingway"), "nobody turns up of their own accord to turn somebody else out")


func _saturdays() -> void:
	Game.new_game("monet")
	var said := {}
	var again := 0
	for k in 7:
		Game.day = 6 + k * 7
		var out := Verdict.hold({"type": "painting", "title": "Number %d" % k, "quality": 44, "value": 40.0, "era": "1874", "day": Game.day, "how": {"risk": "own", "tags": [], "at": "quay"}, "luck": 0.4}, "silence", k)
		for v in out["voices"]:
			if v["who"] in ["painter", "butcher", "back", "friend"]:
				again += 1 if said.has(v["line"]) else 0
				said[v["line"]] = true
	t.check(again <= 2, "seven Saturdays, and hardly a remark twice (%d)" % again)
	for l in Verdict.cfg()["nobody"]:
		t.check(not String(l).contains(" his "), "the waiter may be Madame Rose: %s" % String(l).left(40))
	# what a collector paid isn't what the room thinks
	Game.new_game("stein")
	var low := 999.0
	var high := -999.0
	for i in 12:
		var q := Verdict.quality({"title": "Canvas %d" % i, "artist": "Somebody", "value": 3000.0, "bought": 100.0})
		low = minf(low, q)
		high = maxf(high, q)
	t.check(low < 40.0 and high > 55.0, "an expensive picture can be laughed at (%d to %d)" % [int(low), int(high)])


func _titles() -> void:
	Game.new_game("van_gogh")
	var used := {}
	for i in 60:
		var name := Economy._title_for("painting")
		t.check(not used.has(name), "title %d is new: %s" % [i, name])
		used[name] = true
		Game.works.append({"type": "painting", "title": name, "quality": 30, "value": 5.0, "era": "1887", "day": 1})
	t.check(Economy.PLURAL.get("story", "") == "stories", "stories, not storys")


func _who_asks() -> void:
	Game.new_game("van_gogh")
	var what := {}
	for i in 200:
		Game.commissions.clear()
		var c := Commissions.offer()
		var n: Dictionary = Data.npcs[c["npc"]]
		t.check(c["npc"] != "personne" and n.get("character", "") != "van_gogh" and not n.get("scene_only", false), "%s may ask" % n["name"])
		t.check(not n.has("requires_flag"), "%s has been met" % n["name"])
		what[c["what"]] = true
	t.check(what.size() >= 9, "and for all sorts of things (%d)" % what.size())
	Game.commissions.clear()
	Game.relationships["van_gogh"] = 90
	t.check(Invitations.closest() != "van_gogh", "nobody asks himself to supper")


func _ages() -> void:
	for x in [["van_gogh", 34], ["rimbaud", 18], ["baker", 20], ["beauvoir", 40], ["colette", 53], ["kiki", 28]]:
		Game.new_game(x[0])
		t.check(Birthdays.age() == x[1], "%s turns %d (%d)" % [x[0], x[1], Birthdays.age()])
	Game.new_game("van_gogh")
	var said: Array = []
	var hear := func(_a: String, b: String) -> void: said.append(b)
	Events.story_card.connect(hear)
	for d in range(1, 80):
		Game.day = d
		Birthdays.morning()
	Events.story_card.disconnect(hear)
	t.check(said.size() == 2 and String(said[0]).contains("34 today") and String(said[1]).contains("35 today"), "and a year later, a year more")


## What happened after the next chapter waits until the chapter has been lived.
func _years_to_come() -> void:
	for life in ["stein", "hemingway", "baker", "colette", "monet"]:
		Game.new_game(life)
		var next := ""
		for pid in Data.plots:
			if String(Data.plots[pid].get("after", "")) == life:
				next = pid
		var year := int(String(Data.plots[next]["era"]))
		Game.plot_state[life]["done"] = true
		var due: Array = History.due().filter(func(c): return c.get("after", {}).get("plot_done", "") == life)
		t.check(due.all(func(c): return int(c["year"]) <= year), "%s: nothing after %d is told before %d has been lived" % [life, year, year])
		Game.plot_state[next] = {"step": 0, "base": {}, "base_day": 1, "done": true}
		var then: int = History.due().filter(func(c): return c.get("after", {}).get("plot_done", "") == life).size()
		t.check(then > due.size() or life == "monet", "%s: and then it is" % life)
	Game.new_game("van_gogh")
	Game.plot_state["van_gogh"]["done"] = true
	t.check(not History.due().filter(func(c): return c.get("after", {}).has("plot_done")).is_empty(), "a life with one chapter is told at the end of it")
