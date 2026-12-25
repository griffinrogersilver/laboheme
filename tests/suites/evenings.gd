extends RefCounted
## Day 247: the same night from the other chair (idea 8).

const Evenings = preload("res://scripts/systems/evenings.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Screen = preload("res://scripts/ui/evening_screen.gd")
const Sets = preload("res://scripts/art/evening_sets.gd")
const Careers = preload("res://scripts/systems/careers.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	var was := Evenings.kept_path
	var unlocks := SaveLoad.unlock_path
	Evenings.kept_path = "user://evenings_test.json"
	SaveLoad.unlock_path = "user://unlocks_evenings_test.json"
	for p in [Evenings.kept_path, SaveLoad.unlock_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	_whole()
	_opens()
	_what_you_did_is_what_they_see()
	await _played_through()
	for p in [Evenings.kept_path, SaveLoad.unlock_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	Evenings.kept_path = was
	SaveLoad.unlock_path = unlocks


## Every life of the game has an evening; every chair sees every moment.
func _whole() -> void:
	for id in Data.characters:
		if id != "custom":
			t.check(not Evenings.of_life(id).is_empty(), "%s has an evening" % id)
	for e in Evenings.all():
		var chairs: Array = e["chairs"]
		var says := ""
		for c in chairs:
			var p := Evenings.person(e, c)
			t.check(p["name"] != c and not p["look"].is_empty(), "%s: %s has a name and a face" % [e["id"], c])
			var ms := Evenings.moments(e["id"], c)
			t.check(ms.size() >= 8 and ms.any(func(m): return m["kind"] == "choose") and ms[-1]["kind"] == "see", "%s from %s: a beginning, a choice and an end" % [e["id"], c])
			t.check(ms.all(func(m): return m["kind"] == "choose" or String(m["text"]).length() > 3), "%s from %s: nothing is blank" % [e["id"], c])
			var aloud := " ".join(PackedStringArray(ms.filter(func(m): return m["kind"] == "say").map(func(m): return m["text"])))
			t.check(says == "" or says == aloud, "%s: what's said is the same from every chair" % e["id"])
			says = aloud
			for who in chairs:
				if who != c:
					t.check(JSON.stringify(ms) != JSON.stringify(Evenings.moments(e["id"], who)), "%s: %s and %s don't have the same evening" % [e["id"], c, who])
		t.check(String(e["truth"]).length() > 200 and String(e["invented"]) != "" and String(e["both"]) != "", "%s says what really happened" % e["id"])


func _opens() -> void:
	t.check(not Evenings.any_open() and Evenings.actions_at("horloge").is_empty(), "none is open to begin with")
	Evenings.on_plot_done("lost_hours")
	t.check(not Evenings.any_open(), "the café's story isn't a life")
	Evenings.on_plot_done("rimbaud")
	t.check(Evenings.is_open("brussels") and not Evenings.is_open("nadar"), "finish Rimbaud's life and Brussels opens")
	t.check(Evenings.who_opens(Evenings.evening("brussels")) == "Arthur Rimbaud or Paul Verlaine", "either of them would do")
	Game.new_game("van_gogh")
	var a: Dictionary = Evenings.actions_at("horloge")[0]
	t.check(Careers.action_blocker(a) == "", "you can sit in on it at Ondine's")
	SaveLoad.add_unlock("gallery:monet", "", true)   # day 249: Monet's life, finished in a version without evenings
	t.check(Evenings.is_open("nadar") and not Evenings.is_open("flame"), "a life finished long ago has its evening too")
	var said := [0]
	var f := func(_s: String) -> void: said[0] += 1
	Events.toast.connect(f)
	Evenings.on_plot_done("monet")
	Events.toast.disconnect(f)
	t.check(said[0] == 1 and SaveLoad.unlocks().has("evening:nadar"), "and finishing it now still says so")


func _what_you_did_is_what_they_see() -> void:
	var beat := -1
	for i in Evenings.evening("brussels")["beats"].size():
		if Evenings.evening("brussels")["beats"][i].get("do", "") == "rimbaud":
			beat = i
			break
	var before := Evenings.moments("brussels", "verlaine")
	t.check(before.any(func(m): return String(m.get("text", "")).contains("“Twenty francs,” says Rimbaud")), "left to himself he asks for the fare")
	Evenings.keep("brussels", "rimbaud", {str(beat): "strap"})
	var after := Evenings.moments("brussels", "verlaine")
	t.check(after.any(func(m): return String(m.get("text", "")).contains("does up the strap")) and not after.any(func(m): return String(m.get("text", "")).contains("“Twenty francs,” says")), "but from Verlaine's chair he does what you did")
	t.check(after.any(func(m): return String(m.get("text", "")).contains("for him to say something rude")), "and Verlaine makes something else of it")
	t.check(Evenings.played("brussels", "rimbaud") and not Evenings.all_chairs("brussels"), "one chair down, two to go")
	Evenings.keep("brussels", "verlaine", {})
	Evenings.keep("brussels", "mother", {})
	t.check(Evenings.all_chairs("brussels"), "and from every chair")


## The screen goes from the list to the end of every evening, from every chair, and life waits.
func _played_through() -> void:
	Game.new_game("van_gogh")
	for id in ["monet", "van_gogh", "satie", "stein", "dali", "sartre", "baker", "morrison"]:
		Evenings.on_plot_done(id)
	var scr = Screen.new()
	scr.size = Vector2(640, 360)
	t.add_child(scr)
	var lock: int = Game.ui_lock
	scr.open_list()
	t.check(Game.ui_lock == lock + 1 and scr.stage == "list", "the list opens")
	for e in Evenings.all():
		t.check(Evenings.is_open(e["id"]), "%s is open" % e["id"])
		for c in e["chairs"]:
			scr.begin(e["id"], c)
			var steps := 0
			while scr.stage == "play" and steps < 60:
				steps += 1
				var m: Dictionary = scr._moments[scr._at] if scr._at >= 0 else {}
				if m.get("kind", "") == "choose" and not scr._chosen.has(str(m["beat"])):
					scr._choose(String(m["options"][steps % 3]["id"]))
				else:
					scr._next()
			t.check(scr.stage == "truth" and steps < 40, "%s from %s reaches the end (%d steps)" % [e["id"], c, steps])
			var tall: float = scr._body.get_combined_minimum_size().y
			t.check(tall <= 150.0, "%s from %s: the last page fits (%d)" % [e["id"], c, int(tall)])
		t.check(Evenings.all_chairs(e["id"]), "%s has been seen from every chair" % e["id"])
	scr.leave()
	t.check(Game.ui_lock == lock, "life goes on")
	await t.get_tree().process_frame
	scr.free()
