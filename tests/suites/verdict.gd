extends RefCounted
## Day 244: the Saturday verdict (idea 9): one nail, five voices, a newspaper on Sunday.

const Verdict = preload("res://scripts/systems/verdict.gd")
const Table = preload("res://scripts/systems/table.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")

var t: Node
var _toasts: Array = []
var _cards: Array = []
var _papers := 0


func run(tests: Node) -> void:
	t = tests
	var a := func(s: String) -> void: _toasts.append(s)
	var b := func(x: String, y: String) -> void: _cards.append([x, y])
	var c := func() -> void: _papers += 1
	Events.toast.connect(a)
	Events.story_card.connect(b)
	Events.paper_out.connect(c)
	_judges()
	_the_week()
	_the_room()
	_what_it_changes()
	_every_page()
	_collectors()
	Events.toast.disconnect(a)
	Events.story_card.disconnect(b)
	Events.paper_out.disconnect(c)


func _work(q: int, risk: String = "own", tags: Array = [], kind: String = "painting") -> Dictionary:
	return {"type": kind, "title": "Thing of quality %d" % q, "quality": q, "value": 40.0, "era": Game.era_id, "day": Game.day, "how": {"risk": risk, "tags": tags, "subject": "view", "at": "quay", "minute": 700}, "luck": 0.4}


func _judges() -> void:
	for e in ["1872", "1874", "1887", "1925", "1929", "1947", "1971"]:
		var seen := {}
		for w in 3:
			var j := Verdict.judge(w, e)
			seen[j["id"]] = true
			t.check(not Verdict.want(j).is_empty() and String(j["likes"]) != String(j["hates"]) and (j["no"] as Array).size() == 2, "%s knows what they want" % j["name"])
			t.check(Pixel.character_frames(j["look"]).size() == 2, "%s has a face" % j["name"])
		t.check(seen.size() == 3, "three judges take turns in %s" % e)


func _the_week() -> void:
	Game.new_game("van_gogh")
	_cards.clear()
	Verdict.morning()
	t.check(_cards.is_empty() and Verdict.actions_at("cafe").is_empty(), "nothing on the first day")
	Game.day = 3
	Verdict.morning()
	t.check(_cards.size() == 1 and String(_cards[0][1]).contains("Marcelin"), "on Wednesday the nail goes up, and the first judge is named")
	t.check(Verdict.upcoming()[0] == 6, "Saturday is in the calendar")
	Game.day = 6
	Game.minute = 17 * 60
	_toasts.clear()
	Verdict.morning()
	t.check(_toasts.size() == 1 and String(_toasts[0]).contains("the country"), "Saturday morning says what the judge hopes for")
	var a: Dictionary = Verdict.actions_at("cafe")[0]
	t.check(Careers.action_blocker(a) == "You've nothing to hang", "you need something to hang")
	Game.works = [_work(44)]
	t.check(Careers.action_blocker(a) == "", "and then you can")
	Game.minute = 9 * 60
	t.check(Careers.action_blocker(a) != "", "from four o'clock")
	Game.minute = 17 * 60
	Game.do_action(a)
	t.check(Game.works.size() == 1 and Game.works[0].has("nail"), "it hangs there, and comes home")
	t.check(Careers.action_blocker(a) == "The nail has had its Saturday", "one work a week")
	Game.day = 7
	Verdict.morning()
	t.check(_papers == 1, "Sunday's paper is out")
	Game.day = 13
	t.check(Verdict.can_hang().is_empty(), "nothing hangs twice")
	Game.day = 14
	_toasts.clear()
	Verdict.morning()
	t.check(_papers == 1 and String(_toasts[0]).begins_with("Le Clou"), "a week without you is one line")
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	Game.nail = {}
	SaveLoad.from_dict(d)
	t.check(int(Game.nail["last"]["day"]) == 6 and (Game.nail["last"]["voices"] as Array).size() == 5, "the evening is saved")


## The room answers to the work, the words and the friends you have; and it isn't a formality.
func _the_room() -> void:
	var mean := func(w: Dictionary, words: String, friend: bool) -> float:
		var sum := 0.0
		for k in 120:
			Game.new_game("van_gogh")
			Game.day = 6
			Game.legacy = [_work(44), _work(44), _work(44)]
			if not friend:
				Table.leave("theo", 5)
			sum += float(Verdict.hold(w.duplicate(true), words, k)["hands"])
		return sum / 120.0
	var usual: float = mean.call(_work(44), "cheek", false)
	var hit: float = mean.call(_work(44, "own", ["fields"]), "silence", true)
	var bad: float = mean.call(_work(26, "safe"), "talk", false)
	var best: float = mean.call(_work(62, "own", ["fields", "trees"]), "silence", true)
	t.check(usual > 1.2 and usual < 3.2, "a usual work with no friends there gets a mixed answer (%.1f)" % usual)
	t.check(hit > usual + 0.8, "what the judge wants, no speeches, and a friend: better (%.1f)" % hit)
	t.check(bad < 1.6, "a poor safe one, explained: worse (%.1f)" % bad)
	t.check(best > 4.2, "and a very good Saturday is possible (%.1f)" % best)
	var tame: float = mean.call(_work(44, "safe"), "silence", false)
	var wild: float = mean.call(_work(44, "all"), "silence", false)
	t.check(absf(tame - wild) < 1.2, "neither safety nor daring is the answer every week (%.1f, %.1f)" % [tame, wild])


func _what_it_changes() -> void:
	Game.new_game("van_gogh")
	Game.day = 6
	Game.reputation = 20.0
	for n in 6:
		var w := _work(44, "all")
		var out := {"day": 6, "era": "1887", "title": w["title"], "kind": "painting", "noun": "picture", "risk": "all", "hands": n, "voices": [], "judge": "marcelin", "name": "V", "was": 40.0}
		var rep: float = Game.reputation
		var money: float = Game.money
		Verdict._settle(w, out)
		t.check((Game.reputation > rep) == (n >= 2), "%d hands: reputation" % n)
		t.check((Game.money > money) == (n > 0), "%d hands: the hat" % n)
		t.check((float(w["value"]) > 40.0) == (n >= 2), "%d hands: its price" % n)
		t.check(float(w["noticed"]) > 0.0 or n > 1, "a risk they laughed at is remembered all the same")
	var gone := _work(44, "all")
	gone["noticed"] = 8.0
	var e := Legacy.leave(gone, "gallery")
	var plain := Legacy.leave(_work(44, "all"), "gallery")
	t.check(Legacy.odds(e) == Legacy.odds(plain) + 8, "and lasts longer for it")
	var news: Array = Game.table.get("news", [])
	t.check(news.any(func(x): return int(x["by"]) == 7) and news.any(func(x): return int(x["by"]) == 4), "a good Saturday brings somebody new to your table; after a bad one a friend moves closer")
	# A judge with a cheque book.
	Game.new_game("van_gogh")
	Game.day = 13
	t.check(Verdict.judge()["id"] == "ledoux", "the second Saturday of 1887 is Madame Ledoux's")
	Game.works = [_work(90, "all", ["night", "lamps"])]
	var got := {}
	for k in 40:
		got = Verdict.hold(Game.works[0], "talk", k)
		if int(got["hands"]) >= 4 and got["voices"][4]["yes"]:
			break
	t.check(Verdict.offer(got) > float(got["value"]), "she offers more than it's worth")
	var said := Verdict.sell(got)
	t.check(Game.works.is_empty() and said.contains("Madame Ledoux") and got.has("sold"), "and takes it home: %s" % said)


## Every page that can be printed, in every year and for every kind of work, with nothing left unfilled.
func _every_page() -> void:
	var bad: Array = []
	var longest := 0
	for life in ["cezanne", "monet", "satie", "fitzgerald", "kiki", "sartre", "morrison"]:
		Game.new_game(life)
		for wk in 3:
			Game.day = 6 + wk * 7
			for kind in ["painting", "poem", "song", "manuscript", "story"]:
				for risk in ["safe", "own", "all"]:
					for q in [15, 45, 85]:
						var w := _work(q, risk, ["street"], kind)
						Game.works = [w]
						var out := Verdict.hold(w, ["silence", "talk", "cheek"][(wk + q) % 3], q + wk)
						var p := Verdict.paper(out)
						var all: String = " ".join(PackedStringArray(([p["line"], p["head"], p["next"], p["ad"], p["worth"]] + p["body"]).filter(func(s): return s != "")))
						longest = maxi(longest, " ".join(PackedStringArray(p["body"])).length())
						for v in out["voices"]:
							all += v["line"]
						if all.contains("{") or all.contains("<null>") or all.contains("  "):
							bad.append(all)
	t.check(bad.is_empty(), "every page is filled in %s" % str(bad.slice(0, 2)))
	t.check(longest < 620, "and fits its column (%d letters)" % longest)


func _collectors() -> void:
	Game.new_game("stein")
	Game.day = 6
	Game.minute = 18 * 60
	Game.set_flag("nail_up")
	Game.collection = [{"title": "Woman with a Hat", "artist": "Somebody", "value": 300.0, "bought": 100.0}]
	t.check(Verdict.can_hang().size() == 1, "a collector can hang what she's bought")
	Game.do_action(Verdict.actions_at("cafe")[0])
	var p := Verdict.paper(Game.nail["last"])
	t.check(String(p["body"][0]).contains("by somebody else"), "and the paper says so")
	t.check(Verdict.offer(Game.nail["last"]) == 0.0, "nobody buys it off the nail")
