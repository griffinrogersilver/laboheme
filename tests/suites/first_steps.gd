extends RefCounted
## Day 248: the first ten minutes (idea 4): the flea market, and a first life that learns the screen a
## piece at a time.

const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Making = preload("res://scripts/systems/making.gd")
const Guide = preload("res://scripts/systems/guide.gd")
const Lives = preload("res://scripts/systems/lives.gd")
const SceneMap = preload("res://scripts/world/scene_map.gd")
const Prologue = preload("res://scripts/ui/prologue.gd")
const Title = preload("res://scripts/ui/title_screen.gd")
const Hud = preload("res://scripts/ui/hud.gd")
const Menu = preload("res://scripts/ui/action_menu.gd")
const Story = preload("res://scripts/ui/story_card.gd")
const Desk = preload("res://scripts/ui/making_screen.gd")
const Exhibition = preload("res://scripts/systems/exhibition_1971.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	var unlocks := SaveLoad.unlock_path
	var lives := Lives.path
	var prefix := SaveLoad.prefix
	SaveLoad.unlock_path = "user://unlocks_first_test.json"
	Lives.path = "user://lives_first_test.json"
	SaveLoad.prefix = "user://save_first_test"
	_forget()
	var kept: bool = Game.hints_enabled
	_off_by_default()
	_every_calling()
	_one_after_another()
	_the_story_waits()
	_skipping()
	_found_again()
	await _flea_market()
	await _what_was_in_it()
	await _on_screen()
	_title()
	_forget()
	Game.hints_enabled = kept
	Game.first_steps = {}
	FirstSteps.wanted = false
	FirstSteps.frame = false
	SaveLoad.unlock_path = unlocks
	Lives.path = lives
	SaveLoad.prefix = prefix


func _forget() -> void:
	for p in [SaveLoad.unlock_path, Lives.path, SaveLoad.path(1)]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _begin(life: String, custom: Dictionary = {}, seen: bool = true) -> void:
	FirstSteps.wanted = true
	FirstSteps.frame = seen
	Game.new_game(life, custom)
	Game.weather = "clear"


func _off_by_default() -> void:
	Game.new_game("van_gogh")
	t.check(not FirstSteps.on() and FirstSteps.text() == "" and FirstSteps.target() == "" and FirstSteps.check() == "", "an ordinary life has no first steps")
	t.check(not FirstSteps.hides("needs") and not FirstSteps.hides("stories"), "and hides nothing")
	var all := Careers.actions_at("cafe")
	t.check(FirstSteps.only(all).size() == all.size(), "and its menus are whole")
	t.check(FirstSteps.is_new(), "this device hasn't seen them")
	_begin("van_gogh")
	t.check(FirstSteps.on() and not FirstSteps.wanted, "asked for, they're on, and only for that life")
	Game.new_game("monet")
	t.check(not FirstSteps.on(), "the next one is ordinary again")


## Each life in the game can take the first step on its first morning, where it's told to go.
func _every_calling() -> void:
	var spots: Dictionary = SceneMap.load_scene("seine").spots()
	var ids: Array = Data.characters.keys().filter(func(id): return id != "custom")
	for career in Data.career_order:
		ids.append("custom:" + career)
	for id in ids:
		if String(id).begins_with("custom:"):
			_begin("custom", {"name": "Somebody", "career": String(id).get_slice(":", 1), "era": "1887"})
		else:
			_begin(id)
		var at := FirstSteps.target()
		t.check(FirstSteps.text().length() > 10 and not FirstSteps.text().contains("{"), "%s is told what to do" % id)
		t.check(FirstSteps.how().length() > 10 and not FirstSteps.how().contains("{"), "%s is told how to walk" % id)
		t.check(spots.has(at) and Game.scene_id == "seine", "%s can be shown the way to %s" % [id, at])
		var all := Careers.actions_at(at)
		var few := FirstSteps.only(all)
		var ready: Array = few.filter(func(a): return Careers.action_blocker(a) == "")
		t.check(few.size() < all.size() and few.size() <= 3 and not ready.is_empty(), "%s finds one thing to do at %s (%d of %d)" % [id, at, few.size(), all.size()])
		t.check(FirstSteps.check() == "", "%s: nothing's been done yet" % id)
		if ready.is_empty():
			continue
		Game.do_action(ready[0])
		t.check(FirstSteps.check() == "make", "%s: that was the first step (%s)" % [id, ready[0]["id"]])
		var w := FirstSteps.in_the_frame()
		if Game.career_id == "vendor":
			t.check(w.is_empty(), "a crate of onions doesn't go in a frame")
		else:
			t.check(String(w.get("title", "")) != "" and String(w.get("era", "")) == Game.era_id, "%s: and there's something to put in the frame" % id)


func _one_after_another() -> void:
	_begin("van_gogh")
	t.check(FirstSteps.hides("needs") and FirstSteps.hides("money") and FirstSteps.hides("clock") and FirstSteps.hides("stories"), "at first there's only the thing to do")
	var mini_action: Dictionary = Careers.actions_at("quay").filter(func(a): return a["id"] == "plein_air")[0]
	Game.do_action(mini_action)
	t.check(FirstSteps.check() == "make" and not FirstSteps.hides("needs") and not FirstSteps.hides("money") and FirstSteps.hides("stories"), "then what you need, and what you have")
	t.check(FirstSteps.target() == "cafe" and FirstSteps.how().contains("bars"), "and where there's soup, and what those bars are")
	var food := FirstSteps.only(Careers.actions_at("cafe"))
	t.check(not food.is_empty() and food.size() < Careers.actions_at("cafe").size() and food.any(func(a): return Careers.action_blocker(a) == ""), "the café offers supper, and can be paid")
	t.check(FirstSteps.only(Careers.actions_at("gallery")).size() == Careers.actions_at("gallery").size(), "a place that has nothing to do with it is as it always was")
	Game.advance_time(30)
	t.check(FirstSteps.check() == "", "getting hungrier isn't eating")
	Game.change_need("hunger", 25.0)
	t.check(FirstSteps.check() == "eat" and not FirstSteps.hides("stories") and not FirstSteps.hides("objectives"), "then what people want of you")
	t.check(FirstSteps.text().contains(load("res://scripts/systems/keybinds.gd").label("journal")) and FirstSteps.target() == "", "the journal's key is in it")
	t.check(FirstSteps.check() == "", "it waits for the journal")
	Game.bump("read_journal")
	t.check(FirstSteps.check() == "story", "until it's opened")
	Game.minute = 14 * 60
	t.check(not FirstSteps.showing() and FirstSteps.target() == "", "in the afternoon the day's yours")
	Game.minute = 20 * 60 + 5
	t.check(FirstSteps.showing() and FirstSteps.target() == "home", "at eight somebody mentions bed")
	FirstSteps.check()
	Game.bump("action:sleep")
	t.check(FirstSteps.check() == "sleep", "and that's a day")
	# --- one new thing a day
	t.check(FirstSteps.on() and FirstSteps.step().is_empty() and not FirstSteps.showing(), "nothing more till tomorrow")
	t.check(not FirstSteps.is_open("sell") and FirstSteps.when("sell") == "From Tuesday" and FirstSteps.when("clock") == "From next Monday", "what's to come says when")
	Game.day = 2
	Game.minute = 9 * 60
	t.check(FirstSteps.is_open("sell") and FirstSteps.target() == "gallery" and String(FirstSteps.new_on(2)["id"]) == "sell", "on Tuesday you can sell it")
	t.check(FirstSteps.shut({"id": "train_x", "special": "go_scene"}) == "From Friday" and FirstSteps.shut({"id": "train_x", "special": "go_scene", "plot": "van_gogh"}) == "", "the train's on Friday, unless your story's on it")
	t.check(FirstSteps.shut_place("your_table") == "From Wednesday" and FirstSteps.shut_place("cafe") == "", "the table's on Wednesday")
	FirstSteps.check()
	Economy.sell_work(0, "gallery")
	t.check(FirstSteps.check() == "sell", "sold")
	Game.day = 3
	Game.minute = 14 * 60
	t.check(not FirstSteps.showing() and FirstSteps.shut_place("your_table") == "", "by day there's no hurry")
	Game.minute = 18 * 60
	t.check(FirstSteps.showing() and FirstSteps.target() == "your_table", "at six there is")
	# kept with the life
	var kept: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	Game.new_game("monet")
	SaveLoad.from_dict(kept)
	t.check(FirstSteps.on() and FirstSteps.target() == "your_table", "and it's all saved with the life")
	t.check(FirstSteps.is_new(), "it isn't over yet")
	FirstSteps.check()
	Game.bump("sat_at_table")
	t.check(FirstSteps.check() == "table" and FirstSteps.on() and FirstSteps.text() == "", "then there's Thursday")
	Game.day = 6
	Game.minute = 16 * 60 + 5
	t.check(FirstSteps.target() == "cafe" and FirstSteps.text().contains("nail"), "on Saturday, the nail")
	FirstSteps.check()
	Game.day = 7
	t.check(FirstSteps.check() == "nail", "or not: it'll be there next week")
	Game.day = 8
	Game.minute = 11 * 60
	FirstSteps.check()
	t.check(FirstSteps.target() == "horloge", "and in the second week, the clock")
	Game.bump("visit:horloge")
	t.check(FirstSteps.check() == "clock" and not FirstSteps.on() and FirstSteps.text() == "", "then you know your way")
	t.check(not FirstSteps.is_new(), "and so does this device")
	_forget()
	# nobody is kept at the journal, or the table, for ever
	_begin("monet")
	Game.first_steps["step"] = 2
	FirstSteps.check()
	Game.advance_time(FirstSteps.READ_FOR + 1)
	t.check(FirstSteps.check() == "story", "a journal nobody opens is left closed")
	Game.first_steps["step"] = 5
	Game.day = 3
	Game.minute = 18 * 60
	FirstSteps.check()
	Game.day = 4
	t.check(FirstSteps.check() == "table", "and so is a chair nobody takes")
	# somebody who never does any of it isn't kept waiting either
	Game.day = 30
	for k in 6:
		FirstSteps.check()
		Game.advance_time(60)
		Game.day += 3
	t.check(not FirstSteps.on() and FirstSteps.is_open("clock"), "it all opens by itself")
	_forget()
	# tips would talk over them
	Game.hints_enabled = true
	_begin("monet")
	Game.last_hint_at = -1
	Game.hints_seen = {}
	Game.advance_time(200)
	Guide.check()
	t.check(Game.hints_seen.is_empty(), "no tips while there's only one thing to do")


func _the_story_waits() -> void:
	var told: Array = []
	var hear := func(title: String, _b: String) -> void: told.append(title)
	Events.story_card.connect(hear)
	Game.new_game("van_gogh")
	t.check(not told.is_empty(), "an ordinary life begins with its story")
	told.clear()
	_begin("van_gogh")
	t.check(told.is_empty(), "a first life begins with a walk")
	Events.story_card.disconnect(hear)
	var card = Story.new()
	t.add_child(card)
	card.push("Somebody", "wants something")
	t.check(not card.is_open and card._queue.size() == 1, "what turns up meanwhile is kept")
	Game.first_steps["step"] = 2
	card.release()
	t.check(card.is_open and card._queue.is_empty(), "and told when it's time")
	card.close_modal()
	card.free()


func _skipping() -> void:
	_begin("van_gogh")
	FirstSteps.finish(true)
	t.check(not FirstSteps.on() and not FirstSteps.hides("needs") and not FirstSteps.is_new(), "somebody who knows all this can say so")
	_forget()


## The exhibition of 1971 remembers where the first one was found.
func _found_again() -> void:
	_begin("van_gogh")
	Game.do_action(Careers.actions_at("quay").filter(func(a): return a["id"] == "plein_air")[0])
	FirstSteps.check()
	var w := FirstSteps.in_the_frame()
	t.check(w.get("first", false) and Game.works[0].get("first", false), "the first one is marked")
	w["luck"] = 0.0
	w["quality"] = 5
	var hung: Array = Exhibition.items()
	t.check(hung.size() == 1 and hung[0]["first"], "and it hangs in 1971, good or not")
	hung[0]["alive"] = true
	t.check(Exhibition.label(hung[0], "Vincent").any(func(l): return String(l[0]).contains("radishes")), "with the radishes on the label")
	_begin("van_gogh", {}, false)
	Game.do_action(Careers.actions_at("quay").filter(func(a): return a["id"] == "plein_air")[0])
	FirstSteps.check()
	t.check(FirstSteps.in_the_frame().is_empty(), "somebody who never saw the frame isn't shown it")


func _press(p) -> void:
	for c in p._body.get_children():
		if c is Button:
			(c as Button).pressed.emit()
			return
	t.check(false, "there's something to press at %s" % p.stage)


func _flea_market() -> void:
	var p = Prologue.new()
	t.add_child(p)
	var picked: Array = []
	p.chosen.connect(func(life: String) -> void: picked.append(life))
	var lock: int = Game.ui_lock
	FirstSteps.frame = false
	p.begin()
	t.check(p.is_open and p.visible and Game.ui_lock == lock + 1 and p.stage == "market", "it begins at the flea market")
	_press(p)
	_press(p)
	t.check(p.stage == "wipe", "three francs")
	var n := 0
	while p.stage == "wipe" and n < 12:
		_press(p)
		n += 1
	t.check(p.stage == "cafe" and n == (Prologue.cfg()["wipe"]["found"] as Array).size() + 1 and FirstSteps.frame, "a sleeve, and somewhere dry")
	_press(p)
	_press(p)
	t.check(p.stage == "three", "three things out of the back")
	for it in Prologue.cfg()["three"]["items"]:
		t.check(Data.characters.has(it["life"]) and Prologue.cfg()["clock"]["who"].has(it["life"]), "%s is a life" % it["life"])
	p._look_at(1)
	t.check((p._body.get_node("what") as Label).text.contains("cat"), "each says what it is")
	p._choose("baker")
	t.check(p.stage == "clock" and p._scene.year == 1925 and picked.is_empty(), "the clock has thirteen numbers")
	_press(p)
	t.check(p._scene._turned >= 0.0, "and goes back")
	_press(p)
	t.check(picked == ["baker"] and not p.is_open and Game.ui_lock == lock, "to a life")
	p.begin()
	p._choose("")
	t.check(picked == ["baker", ""] and not p.is_open and Game.ui_lock == lock, "or it can be skipped")
	for at in ["market", "wipe", "cafe", "three", "clock"]:
		p.begin()
		p._go(at)
		await t.get_tree().process_frame
		p.close()
	t.check(Game.ui_lock == lock, "nothing's left locked")
	p.free()


func _what_was_in_it() -> void:
	var p = Prologue.new()
	t.add_child(p)
	var lock: int = Game.ui_lock
	var back := [0]
	p.closed.connect(func() -> void: back[0] += 1)
	var firsts := {"van_gogh": "plein_air", "verlaine": "write_verses", "colette": "write_chapter", "baker": "compose", "stein": "patron_buy", "morrison": "compose"}
	for life in firsts:
		_begin(life)
		var act: Dictionary = Careers.actions_at(FirstSteps.target()).filter(func(a): return a["id"] == firsts[life])[0]
		if Making.makes(act) in ["", "painting"]:
			Game.do_action(act)
		else:      # with a page in front of one, as a player would
			var desk = Desk.new()
			t.add_child(desk)
			desk.open_for(act)
			desk._begin("own")
			desk._finish("A First Attempt")
			desk._close()
			desk.free()
		t.check(FirstSteps.check() == "make", "%s has done something" % life)
		var w := FirstSteps.in_the_frame()
		p.reveal(w)
		t.check(p.is_open and p.stage == "reveal", "%s: 1971 has it" % life)
		_press(p)
		var said := " ".join(PackedStringArray(p._body.get_children().filter(func(c): return c is Label).map(func(c): return c.text)))
		t.check(said.contains(String(w["title"])) and not said.contains("{"), "%s: it's “%s”" % [life, w["title"]])
		t.check((p._scene._under != null) == (w["type"] == "painting"), "%s: a picture, or a page" % life)
		t.check(w["type"] == "painting" or not p._scene._page.is_empty(), "%s: with something on it" % life)
		await t.get_tree().process_frame
		_press(p)
		_press(p)
		t.check(not p.is_open and Game.ui_lock == lock, "%s: and back" % life)
	t.check(back[0] == firsts.size(), "each time")
	p.free()


## The screen has only what's needed on it.
func _on_screen() -> void:
	_begin("van_gogh")
	var h = Hud.new()
	t.add_child(h)
	h.refresh()
	t.check(h._step_box.visible and h._step.text != "" and h._how.visible, "the thing to do, and how to walk")
	t.check(not h.stat_hub.visible and not h._money.visible and not h._time_hub.visible and not h._objectives.visible, "and nothing else")
	Game.do_action(Careers.actions_at("quay").filter(func(a): return a["id"] == "plein_air")[0])
	FirstSteps.check()
	h.refresh()
	t.check(h.stat_hub.visible and h._money.visible and h._time_hub.visible and not h._objectives.visible and h._how.visible, "then the needs, the money and the clock")
	var m = Menu.new()
	t.add_child(m)
	m.open_location("cafe")
	var rows: int = m._list.get_child_count()
	t.check(rows < 12, "the café's menu is short (%d)" % rows)
	FirstSteps.finish(true)
	m.rebuild()
	h.refresh()
	await t.get_tree().process_frame
	t.check(m._list.get_child_count() == 4 and _says(m).contains("More"), "then three things, and More")
	m._show_all()
	t.check(m._list.get_child_count() > rows, "and the rest is one press away")
	t.check(not h._step_box.visible and h._objectives.visible, "and so is the screen")
	m.close_modal()
	m.free()
	h.free()
	_forget()


func _says(root: Node) -> String:
	return " ".join(PackedStringArray(root.find_children("*", "Button", true, false).map(func(b): return b.text)))


func _title() -> void:
	var names := func(s) -> Array:
		var out: Array = []
		for b in s.find_children("*", "Button", true, false):
			if not b.is_queued_for_deletion():
				out.append(b.text)
		return out
	var s = Title.new()
	t.add_child(s)
	var has: Array = names.call(s)
	t.check(has.has("Begin") and has.has("Choose whose life") and not has.has("Begin a new life") and not has.has("How it begins"), "somebody new is offered the beginning (%s)" % [has])
	s.free()
	SaveLoad.add_unlock(FirstSteps.DONE, "", true)
	s = Title.new()
	t.add_child(s)
	has = names.call(s)
	t.check(has.has("Begin a new life") and has.has("How it begins") and not has.has("Begin"), "anybody else can have it again (%s)" % [has])
	var asked := [0]
	s.prologue_wanted.connect(func() -> void: asked[0] += 1)
	for b in s.find_children("*", "Button", true, false):
		if b.text == "How it begins" and not b.is_queued_for_deletion():
			b.pressed.emit()
	t.check(asked[0] == 1, "by asking")
	s.free()
	_forget()
