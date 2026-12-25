extends RefCounted
## Day 246: the exhibition of 1971 (idea 5): what's left, on one wall, with frames for what isn't.

const Show = preload("res://scripts/systems/exhibition_1971.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Traces = preload("res://scripts/systems/traces.gd")
const Lives = preload("res://scripts/systems/lives.gd")
const Screen = preload("res://scripts/ui/exhibition_screen.gd")
const Careers = preload("res://scripts/systems/careers.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_door()
	_every_life()
	_what_the_book_says()
	_a_past_life()
	await _walking_round()


## A life's worth of things, sold and given and lost.
func _live(kind: String, n: int = 14) -> void:
	var ways := ["gallery", "market", "gift", "supper", "rent", "gallery", "evicted", "painted_over", "cafe", "print", "gift", "story", "show", "kept"]
	for i in n:
		var w := {"type": kind, "title": "Thing No. %d" % (i + 1), "quality": 30 + (i * 17) % 60, "value": 20.0, "era": Game.era_id, "day": i + 1, "luck": float((i * 7) % 10) / 10.0,
			"how": {"risk": ["own", "all", "safe"][i % 3], "at": "quay", "minute": 600 + i * 30, "subject": "view", "manner": "broken", "tags": ["water"], "state": "plain"}}
		if kind != "painting":
			w["text"] = ["Noon drops its bells on everyone alike.", "Every mirror in here has seen worse."]
			w["how"]["lines"] = [["Noon drops its bells on everyone alike.", "", "city", "seen", 1], ["Every mirror in here has seen worse.", "", "drink", "seen", 1]]
			w["how"].erase("manner")
		if i < 3:
			w["nail"] = [[5, 0, 3][i], 6 + i * 7, Game.era_id]
		if ways[i % ways.size()] == "kept":
			Game.works.append(w)
		else:
			Legacy.leave(w, ways[i % ways.size()], {"loc": "gallery", "who": ""})


func _door() -> void:
	Game.new_game("monet")
	t.check(Show.actions_at("horloge").is_empty(), "no exhibition before the clock")
	Game.set_flag("clock_unlocked")
	var a: Dictionary = Show.actions_at("horloge")[0]
	t.check(Careers.action_blocker(a) != "", "nor with nothing to hang")
	_live("painting", 6)
	t.check(Careers.action_blocker(a) == "", "five things will do")
	var opened := [0]
	var f := func() -> void: opened[0] += 1
	Events.exhibition_opened.connect(f)
	Game.do_action(a)
	Events.exhibition_opened.disconnect(f)
	t.check(opened[0] == 1, "and the door opens")


func _every_life() -> void:
	var bad: Array = []
	for life in Data.characters:
		if life == "custom":
			continue
		Game.new_game(life)
		_live({"painter": "painting", "poet": "poem", "bard": "song", "writer": "story"}.get(Game.career_id, "painting"))
		var s := Show.show()
		var on: Array = s["items"]
		var kept: int = on.filter(func(i): return i["alive"]).size()
		t.check(on.size() >= 8 and on.size() <= Show.HUNG + Show.EMPTY + 3 and kept >= 1 and kept < on.size(), "%s: %d frames, %d of them empty" % [life, on.size(), on.size() - kept])
		var text := " ".join(PackedStringArray([s["others"], s["counts"], s["truth"]]))
		for i in on:
			for l in Show.label(i, s["name"]):
				text += " " + String(l[0])
			if i["alive"] and i["kind"] == "painting" and String(i.get("pic", "")) == "":
				bad.append(i["title"])
			if not i["alive"] and i.has("pic"):
				bad.append("ghost " + i["title"])
		for e in s["book"]:
			text += " %s %s" % [e[0], e[1]]
		if text.contains("{") or text.contains("<null>") or String(s["truth"]) == "":
			bad.append("%s: %s" % [life, text.substr(maxi(0, text.find("{") - 40), 90)])
		t.check((s["book"] as Array).size() >= 4 and (s["guests"] as Array).size() >= 6, "%s: a visitors' book and visitors" % life)
	t.check(bad.is_empty(), "every label is filled in %s" % str(bad.slice(0, 3)))


func _what_the_book_says() -> void:
	Game.new_game("van_gogh")
	Game.day = 40
	_live("painting")
	var facts := Show._facts(Legacy.final())
	t.check(facts.has("nail_five") and facts.has("nail_zero") and facts.has("painted_over") and facts.has("evicted"), "the book knows what happened")
	t.check(facts.has("unnamed") and not facts.has("letter") and not facts.has("tree") and not facts.has("short"), "and what didn't")
	Game.traces.append({"kind": "letter", "id": "question", "era": "1887", "day": 3})
	Game.traces.append({"kind": "tree", "id": "", "era": "1887", "day": 3})
	Game.set_flag("ending_named")
	facts = Show._facts(Legacy.final())
	t.check(facts.has("letter") and facts.has("tree") and facts.has("named"), "a letter answered, a tree, a name given back")
	var s := Show.show()
	t.check(s["guests"].has("lucie") and s["guests"].has("vial") and not s["guests"].has("personne"), "so Lucie comes, and Honorine Vial")
	var years: Array = (s["items"] as Array).map(func(i): return int(i["year"]))
	var sorted: Array = years.duplicate()
	sorted.sort()
	t.check(years == sorted, "the wall goes in order")


func _a_past_life() -> void:
	Game.new_game("lautrec")
	_live("painting", 30)
	var s := Show.pack_for_life()
	var text := JSON.stringify(s)
	t.check(text.length() < 160000, "a past life's exhibition is small enough to keep (%d KB)" % (text.length() / 1024))
	var back: Dictionary = JSON.parse_string(text)
	t.check((back["items"] as Array).size() == (s["items"] as Array).size() and Show.label(back["items"][0], back["name"]).size() >= 3, "and opens again from a file")
	var was := Lives.path
	var moved := Lives.move_save
	Lives.path = "user://lives_show_test.json"
	Lives.move_save = false
	var e: Dictionary = Lives.retire()
	t.check(e.has("show") and (Lives.all()[0]["show"]["items"] as Array).size() == (s["items"] as Array).size(), "a life that ends keeps its exhibition")
	Game.new_game("lautrec")
	t.check(not Lives.retire().has("show"), "one that made nothing hasn't got one")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Lives.path))
	Lives.path = was
	Lives.move_save = moved


func _walking_round() -> void:
	Game.new_game("satie")
	_live("song", 12)
	var scr = Screen.new()
	scr.size = Vector2(640, 360)
	t.add_child(scr)
	var lock: int = Game.ui_lock
	scr.open_show(Show.show())
	t.check(scr.is_open and Game.ui_lock == lock + 1 and scr.is_in_group("art_level"), "the room opens, and life waits")
	t.check(scr.at() == -99, "you start by the door")
	var seen := {}
	scr.me = 40.0
	while scr.me < scr._length() - 30.0:
		scr.me += 12.0
		scr._describe()
		seen[scr.at()] = true
	var n: int = (scr.data["items"] as Array).size()
	t.check(range(n).all(func(i): return seen.has(i)) and seen.has(-1) and seen.has(-2) and seen.has(-3), "past every frame, the book, the truth and the door")
	scr.me = scr._frame_x(0)
	for i in n:
		if scr.data["items"][i]["alive"]:
			scr._look_closer(i)
			t.check(scr._close != null, "you can look closer")
			scr._drop_close()
			break
	scr._way_out()
	t.check(scr._close != null, "and there's a way out")
	scr.leave()
	t.check(not scr.is_open and Game.ui_lock == lock, "life goes on")
	await t.get_tree().process_frame
	scr.free()
