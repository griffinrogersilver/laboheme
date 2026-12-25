extends RefCounted
## Day 245: a demon that bargains, and lies (idea 10). The lies are lies, daylight says so, and nothing
## in it goes further than a canvas.

const Bargain = preload("res://scripts/systems/bargain.gd")
const Demons = preload("res://scripts/systems/demons.gd")
const Table = preload("res://scripts/systems/table.gd")
const Making = preload("res://scripts/systems/making.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_words()
	_when()
	_one_brilliant_night()
	_that_one()
	_they_said()
	_who_waited()
	_the_list()
	_a_good_stretch()


func _work(q: int, state: String = "plain", kind: String = "painting") -> Dictionary:
	return {"type": kind, "title": "Thing %d" % q, "quality": q, "value": 20.0, "era": Game.era_id, "day": Game.day, "how": {"risk": "own", "state": state, "minute": 840, "at": "quay", "subject": "view"}, "luck": 0.4}


## Every line that can be said, for every demon, filled in; and nothing that shouldn't be there.
func _words() -> void:
	var never := ["knife", "blood", "hang yourself", "kill", "die ", "dead", "pill", "poison", "jump", "drown", "hurt you", "end it", "worthless", "rope", "gun"]
	var all := ""
	for life in Data.characters:
		if life == "custom":
			continue
		Game.new_game(life)
		Game.day = 9
		Game.works = [_work(31), _work(52), _work(40)]
		Game.relationships[Table.company()[0]] = 40
		for v in 12:
			Game.bargain["visits"] = v
			var o := Bargain.offer()
			t.check(not o.is_empty() and (o["options"] as Array).size() >= 2 and o["options"][1][0] == "no", "%s can always say no (%d)" % [life, v]) if v < 3 else null
			all += String(o["text"]) + " "
			for x in o["options"]:
				all += String(x[1]) + " "
	var c := Bargain.cfg()
	all += JSON.stringify(c["lies"]) + JSON.stringify(c["list"]["text"])
	var found: Array = never.filter(func(w): return all.to_lower().contains(w))
	t.check(found.is_empty(), "it never says anything it mustn't %s" % str(found))
	for life in ["van_gogh", "morrison"]:
		Game.new_game(life)
		t.check(not Bargain.offer().get("text", "{").contains("{") and Bargain.demon() != "", "%s's demon has a name and a sentence" % life)
	for life in ["rimbaud", "verlaine"]:
		Game.new_game(life)
		for id in ["rimbaud", "verlaine"]:
			Game.relationships[id] = 90
			Table.seat(id)
		t.check(Bargain.friend() != "" and not ["rimbaud", "verlaine"].has(Bargain.friend()), "%s calls on %s at midnight, and on nobody else" % [life, Bargain.friend()])
	t.check(String(c["help"]).contains("988") and String(c["help"]).contains("findahelpline.com"), "a help line is on the screen")


func _when() -> void:
	Game.new_game("van_gogh")
	Game.minute = 22 * 60
	t.check(not Bargain.due(), "never in the first week")
	Game.day = 9
	for k in Game.needs:
		Game.needs[k] = 30.0
	t.check(Bargain.due(), "on a low evening it comes")
	Game.minute = 15 * 60
	t.check(not Bargain.due(), "but not in the afternoon")
	Game.minute = 22 * 60
	Game.bargain["last"] = 7
	t.check(not Bargain.due(), "and not twice in a week")
	Game.bargain["last"] = 0
	for k in Game.needs:
		Game.needs[k] = 90.0
	var visits := 0
	for d in range(8, 108):
		Game.day = d
		if Bargain.due():
			visits += 1
	t.check(visits > 10 and visits < 55, "in good weeks it still tries, now and then (%d evenings in 100)" % visits)
	Game.set_flag("demon_near")
	t.check(not Bargain.due(), "it doesn't bargain on a night it means to fight")


func _one_brilliant_night() -> void:
	var worse := 0
	for k in 30:
		Game.new_game("van_gogh")
		Game.day = 9
		Game.minute = 22 * 60 + 30
		Game.works = [_work(50), _work(46), _work(48)]
		var o := Bargain.offer()
		if o["lie"] != "night":
			t.check(false, "the first offer is the night")
			return
		var said := Bargain.answer(o, "yes")
		if k == 0:
			t.check(said.contains("best thing") and Game.works.size() == 4, "at four in the morning it's the best thing you've ever made")
		var by_day := Bargain.daylight(o, "yes")
		if int(Game.works[-1]["quality"]) < 49:
			worse += 1
		if k == 0:
			t.check(Game.minute == 7 * 60 and Game.day == 10, "it takes the whole night (%d, day %d)" % [Game.minute, Game.day])
			t.check(by_day.contains("“Thing 50”") and by_day.contains("two in the afternoon"), "daylight remembers a better one, and when you made it: %s" % by_day)
			t.check(Game.needs["energy"] < 20.0 and Game.works[-1]["how"]["night"], "you're worn out, and the label will say so")
			t.check(Making.caption(Game.works[-1]).contains("Made in one night."), "and does: %s" % Making.caption(Game.works[-1]))
	t.check(worse >= 27, "one sleepless night is no better than your days (%d of 30 worse)" % worse)
	t.check(Bargain.owes() and Bargain.stretch() == 0, "and there's a week to pay")
	var before := float(Game.needs["energy"])
	Game.needs["energy"] = 80.0
	Game.day += 1
	Bargain.morning()
	t.check(Game.needs["energy"] < 70.0 and before < 20.0, "the week collects")
	for d in 6:
		Game.day += 1
		Bargain.morning()
	t.check(not Bargain.owes(), "and then it's paid")


func _that_one() -> void:
	Game.new_game("cezanne")
	Game.day = 9
	Game.minute = 22 * 60
	Game.works = [_work(31), _work(58), _work(40)]
	Game.bargain["visits"] = 1
	var o := Bargain.offer()
	t.check(o["lie"] == "that_one" and o["title"] == "Thing 58", "the one it wants gone is the best one there")
	t.check(o["options"][0][1] == "Paint over it", "for a picture")
	Bargain.answer(o, "yes")
	t.check(Game.works.size() == 2 and Game.legacy[-1]["left"]["way"] == "painted_over", "it's gone")
	t.check(Bargain.daylight(o, "yes").contains("never once asked for a bad one"), "and daylight says which it was")
	Game.works = [_work(31), _work(58), _work(40)]
	Bargain.answer(o, "no")
	t.check(Game.works.size() == 3 and Bargain.daylight(o, "no").contains("best thing in the room"), "turned to the wall, it's still there in the morning, and good")
	t.check(int(Game.bargain["seen"]) == 1, "you've caught it out once")
	Bargain.answer(o, "friend")
	t.check(Game.works.size() == 2 and Game.legacy[-1]["left"]["way"] == "gift" and Game.legacy[-1]["left"]["who"] == o["friend"], "or a friend takes it in")
	Game.works = [_work(31, "plain", "poem"), _work(58, "plain", "poem"), _work(40, "plain", "poem")]
	t.check(Bargain.offer()["options"][0][1] == "Put it in the stove", "paper burns")


func _they_said() -> void:
	Game.new_game("fitzgerald")
	Game.day = 9
	Game.minute = 22 * 60
	Game.works = [_work(31), _work(58), _work(40)]
	Game.bargain["visits"] = 5
	var o := Bargain.offer()
	t.check(o["lie"] == "they_said" and String(o["text"]).contains("looked at the clock"), "it has been counting")
	var was := Game.relationship(o["friend"])
	t.check(Bargain.answer(o, "friend").contains("I was looking at you"), "ask, and you hear what was really happening")
	t.check(Game.relationship(o["friend"]) > was, "you're closer for asking")
	Bargain.daylight(o, "friend")
	Bargain.answer(o, "yes")
	Bargain.daylight(o, "yes")
	Game.minute = 19 * 60
	t.check(Table.blocker({"special": "sit_table"}) == "You said that you were busy", "stay in, and you miss an evening")
	t.check(Game.table["news"].any(func(n): return String(n["line"]).contains("put a coat on it")), "and you were missed")


## Day 249: in the week it takes, nobody has been waiting for somebody who came.
func _who_waited() -> void:
	for came in [false, true]:
		Game.new_game("van_gogh")
		Game.day = 20
		var here: Array = Table.company()
		t.check(not here.is_empty(), "Vincent has company")
		Game.bargain = {"week_until": 20 + Bargain.WEEK - 2}
		Bargain.morning()
		if came:
			Game.set_flag("sat:20")
			for id in here:
				Game.last_seen[id] = 20
		var told: Array = []
		var f := func(_a: String, b: String) -> void: told.append(b)
		Events.story_card.connect(f)
		Game.day = 21
		Table.morning()
		Events.story_card.disconnect(f)
		var word := " ".join(PackedStringArray(told))
		t.check(word.contains("last night") if came else (word.contains("until ten") or word.contains("coldly")), "%s: %s" % ["you came" if came else "you didn't", word.left(200)])




func _the_list() -> void:
	Game.new_game("van_gogh")
	Game.day = 30
	Game.works = [_work(61, "good"), _work(52), _work(48, "starved"), _work(47), _work(45)]
	t.check(not Bargain.has_list(), "the list is no use until you've caught it lying")
	Game.bargain["seen"] = 3
	t.check(Bargain.has_list(), "three times will do")
	var o := Bargain.offer()
	t.check(o["options"][-1][0] == "list", "then you can show it the list")
	var said := Bargain.answer(o, "list")
	t.check(said.contains("Four of them came from ordinary weeks") and not said.contains("{"), "which counts your own best work: %s" % said.left(160))
	Bargain.daylight(o, "list")
	Game.day = 60
	Game.minute = 22 * 60
	for k in Game.needs:
		Game.needs[k] = 20.0
	t.check(not Bargain.due(), "and it doesn't come back to this chapter")
	t.check(Bargain.journal_section().contains("Thing 61"), "the journal keeps the list")
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	Game.bargain = {}
	SaveLoad.from_dict(d)
	t.check(Bargain.is_over(), "and so does the save")


func _a_good_stretch() -> void:
	Game.new_game("van_gogh")
	for d in 5:
		Game.bump("talk_any")
		Game.bump("action:sleep")
		Game.needs["hunger"] = 60.0
		Game.day += 1
		Bargain.morning()
	t.check(Bargain.stretch() == 5 and Bargain.stretch_bonus() == Bargain.STRETCH_BEST, "five days of sleep, supper and company")
	t.check(Bargain.stretch_line().contains("5 days"), Bargain.stretch_line())
	Game.day += 1
	Bargain.morning()
	t.check(Bargain.stretch() == 3, "one bad day doesn't undo it")
	Game.bump("passed_out")
	Game.day += 1
	Bargain.morning()
	Game.day += 1
	Bargain.morning()
	t.check(Bargain.stretch() == 0 and Bargain.stretch_bonus() == 0.0, "a bad week does")
