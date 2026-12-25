extends RefCounted
## Day 249: lives begun in an earlier version. tests/saves/<version>/ holds saves that version wrote
## itself, 27 lives from 1 to 160 days in. Each has to open, keep what it had, and go on: an update
## must never cost anybody a life.

const SaveLoad = preload("res://scripts/systems/save_load.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const Show = preload("res://scripts/systems/exhibition_1971.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")
const Bargain = preload("res://scripts/systems/bargain.gd")
const PayInKind = preload("res://scripts/systems/pay_in_kind.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Table = preload("res://scripts/systems/table.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Season = preload("res://scripts/systems/season_review.gd")
const Bot = preload("res://tests/playthrough.gd")
const DIR := "res://tests/saves"

var t: Node


func run(tests: Node) -> void:
	t = tests
	var was: String = SaveLoad.prefix
	SaveLoad.prefix = "user://old_saves_test"
	var n := 0
	for version in DirAccess.get_directories_at(DIR):
		for f in DirAccess.get_files_at(DIR + "/" + version):
			if f.ends_with(".json"):
				_one("%s/%s" % [version, f.get_basename()])
				n += 1
	t.check(n >= 27, "%d old lives" % n)
	SaveLoad.clear_resume(1)
	DirAccess.remove_absolute(SaveLoad.path(1))
	SaveLoad.prefix = was


func _one(which: String) -> void:
	var raw := FileAccess.get_file_as_string("%s/%s.json" % [DIR, which])
	var d: Dictionary = JSON.parse_string(raw)
	var f := FileAccess.open(SaveLoad.path(1), FileAccess.WRITE)
	f.store_string(raw)
	f.close()
	SaveLoad.clear_resume(1)
	t.check(SaveLoad.continue_game(1) and Game.running, which + " opens")
	t.check(Game.character_id == d["character_id"] and Game.day == int(d["day"]) and Game.era_id == d["era_id"] and is_equal_approx(Game.money, float(d["money"])) \
		and Game.works.size() == d["works"].size() and Game.collection.size() == d["collection"].size(), which + " is where it was left")
	t.check(not FirstSteps.on() and not FirstSteps.hides("needs"), which + ": nobody shows you how to walk")
	Game.ui_lock = 0
	_what_was_made(which)
	_the_season(which)
	_a_fortnight(which)


## Things made before the ten ideas can do what things made since can.
func _what_was_made(which: String) -> void:
	for c in Game.collection:
		if c.get("artist", "") in ["Henri Matisse", "Pablo Picasso", "Paul Cézanne", "Juan Gris"]:
			t.check(c.get("real", false) and c["title"] != "Woman with a Hat", "%s: “%s” is a real picture, and stays on the wall" % [which, c["title"]])
	var had := Game.works.size()
	var titles := {}
	for w in Game.works:
		titles[w["title"]] = true
	t.check(titles.size() == had, "%s: every one of %d things has a title of its own" % [which, had])
	for w in Verdict.can_hang().slice(0, 2):
		var v: Array = Verdict.hold(w, "talk")["voices"]
		t.check(v.size() == 5 and v.all(func(x): return String(x["line"]) != "" and not String(x["line"]).contains("{")), "%s: five people have something to say about “%s”" % [which, w.get("title", "?")])
	if had < 6:
		return
	Legacy.leave(Game.works.pop_back(), "gallery", {"loc": "gallery", "who": ""})
	Legacy.leave(Game.works.pop_back(), "gift", {"who": "concierge"})
	Game.needs["hunger"] = 20.0
	var show := Show.show()
	t.check(int(show["made"]) == had and not (show["items"] as Array).is_empty(), "%s: %d things, and all of them count in 1971" % [which, had])
	var said := {}
	for it in show["items"]:
		if it["alive"]:
			t.check(String(it.get("pic", "")) != "" or (it.get("text", []) as Array).size() >= 3, "%s: “%s” has something to show" % [which, it["title"]])
			for l in it.get("text", []).slice(0, 1):
				said[l] = int(said.get(l, 0)) + 1
	t.check(said.values().all(func(n): return n == 1), "%s: no two of them begin the same" % which)
	var twice: Dictionary = Show.show()
	t.check(JSON.stringify(twice["items"]) == JSON.stringify(show["items"]), "%s: and they're the same when you go round again" % which)


## The first season to end after an update counts what's been done since.
func _the_season(which: String) -> void:
	if not Game.season_base.is_empty():
		Season.daily()
		Game.bump("collect", 3)
		t.check(Season.summary().contains("3 pictures bought"), "%s: a collector's season is a collector's, even begun before" % which)
		Game.counters["collect"] = Game.count("collect") - 3


func _a_fortnight(which: String) -> void:
	for i in 14:
		for k in Game.needs:
			Game.needs[k] = maxf(float(Game.needs[k]), 60.0)
		for loc in Data.locations:
			for a in Careers.actions_at(loc):
				Careers.action_blocker(a)
		for a in Careers.actions_at("your_table") + Careers.actions_at("cafe"):
			if a.get("id", "") in ["sit_table", "hang_nail"] and Careers.action_blocker(a) == "":
				Game.do_action(a)
				Game.ui_lock = 0
		Plots.check()
		for pending in Plots.pending_choices():
			Plots.choose(pending[0], pending[1]["id"], Bot._first_open(pending[1]["choices"]))
		Game.ui_lock = 0
		Game.skip_days(1)
	var again: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	var day: int = Game.day
	SaveLoad.from_dict(again)
	t.check(Game.day == day and Game.works.size() == again["works"].size() and Game.legacy.size() == again["legacy"].size(), which + " goes on, and can be saved again")
