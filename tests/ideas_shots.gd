extends Node
## Days 240 on: the screens of the ten ideas as a player sees them. Needs a window (or "gl " in .try).
## Saves to res://screenshots/ui_*.png. A file named .shots with section names, one a line, narrows it.

const SECTIONS := ["making", "legacy", "hunger", "table", "verdict", "bargain", "exhibition", "evenings", "first", "old", "journal", "street", "ways_in", "trees"]
const MainScene = preload("res://scenes/main.tscn")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Careers = preload("res://scripts/systems/careers.gd")

var main


func _ready() -> void:
	main = MainScene.instantiate()
	add_child(main)
	await _frames(6)
	var want: Array = SECTIONS
	if FileAccess.file_exists("res://.shots"):
		want = Array(FileAccess.get_file_as_string("res://.shots").strip_edges().split("\n"))
	for s in want:
		await call("_" + String(s).strip_edges())
	var f := FileAccess.open("res://screenshots/ui_log.txt", FileAccess.WRITE)
	f.store_string("DONE\n")
	f.close()
	get_tree().quit()


func _making() -> void:
	await _start("van_gogh", "quay", 17 * 60)
	await _open("quay", "plein_air")
	await _shot("ui_paint_choose")
	main.making._turn_light(1)
	main.making._begin("own")
	await _frames(40)
	await _shot("ui_paint_painting")
	main.making._finish_painting()
	await _shot("ui_paint_title")
	main.making._finish("Slow Water")
	await _shot("ui_paint_done")
	main.making._close()
	Game.relationships["theo"] = 40
	await _start("van_gogh", "studio", 11 * 60, false)
	await _open("studio", "paint_canvas")
	main.making._turn_subject(1)
	await _shot("ui_paint_studio")
	main.making._begin("all")
	main.making._finish_painting()
	main.making._finish("Theo, Before Supper")
	await _shot("ui_paint_studio_done")
	main.making._close()
	await _start("monet", "quay", 9 * 60)
	await _open("quay", "sketch")
	await _shot("ui_sketch")
	main.making._close()
	await _start("verlaine", "cafe", 21 * 60)
	for l in ["Rimbaud: You said that three absinthes ago.", "Lemerre: When do I see the new poems?", "Verlaine: When I've finished living them.", "Nina: My china is very dull."]:
		Notebook.hear(l, "")
	await _open("cafe", "write_verses")
	await _shot("ui_write_choose")
	main.making._begin("all")
	await _shot("ui_write_title")
	main.making._finish("What Verlaine Said")
	await _shot("ui_write_done")
	main.making._close()
	await _start("satie", "cafe", 22 * 60)
	await _open("cafe", "compose")
	await _shot("ui_song_choose")
	main.making._close()
	await _start("van_gogh", "quay", 15 * 60)
	for k in 7:
		load("res://scripts/systems/economy.gd").create_work("painting", "painting", 40.0, 10.0, {"risk": ["safe", "own", "all"][k % 3], "manner": ["rope", "smooth", "dots", "flat", "broken", "planes", "facets"][k], "at": ["quay", "park", "cafe", "bridge", "gallery", "easel", "terrace"][k], "tags": [], "subject": "view", "minute": 480 + k * 120, "title": ["Slow Water", "Leaves, Counted", "Everyone but Me", "Half of a Bridge", "Late, with Windows", "No Shadows Today", "The Usual Crowd"][k]})
	for i in 2:
		load("res://scripts/systems/economy.gd").create_work(["poem", "song"][i], "poetry", 40.0, 10.0, {"risk": "own", "at": "cafe", "title": ["Menus", "Bells for Everyone"][i], "lines": [["I read menus the way other men read love letters.", "", "hunger", "seen", 1], ["Noon drops its bells on everyone alike.", "", "city", "seen", 1], ["Every mirror in here has seen worse.", "", "drink", "seen", 1]]})
	main.journal.open_journal("work")
	await _shot("ui_wall")
	main.journal.close_modal()


## Ideas 2 and 6: the ledger, a find, your tree, giving something away.
func _legacy() -> void:
	const Eco = preload("res://scripts/systems/economy.gd")
	const Leg = preload("res://scripts/systems/legacy.gd")
	const Tra = preload("res://scripts/systems/traces.gd")
	await _start("monet", "quay", 11 * 60)
	Game.set_flag("clock_unlocked")
	Game.set_flag("met_ondine")
	for k in 6:
		Eco.create_work("painting", "painting", 40.0, 20.0, {"risk": ["safe", "own", "all"][k % 3], "manner": ["broken", "smooth", "broken", "broken", "smooth", "broken"][k], "at": ["quay", "park", "bridge", "easel", "terrace", "cafe"][k], "tags": [], "subject": "view", "minute": 480 + k * 120, "title": ["Slow Water", "Leaves, Counted", "Half of a Bridge", "Late, with Windows", "The Usual Crowd", "Everyone but Me"][k]})
	for k in 5:
		Leg.leave(Game.works[k], ["gallery", "market", "supper", "gift", "show"][k], {"loc": ["gallery", "market", "cafe", "", "gallery"][k], "who": "renoir"})
	Game.works = Game.works.slice(5)
	Game.legacy[1]["luck"] = 0.01
	Tra.leave("tree")
	main.journal.open_journal("work")
	await _frames(2)
	main.journal.turn_to("work", "gone_0")
	await _shot("ui_legacy_wall")
	main.journal.close_modal()
	Game.relationships["renoir"] = 40
	main.dialogue.talk("renoir")
	await _shot("ui_give_button")
	main._give_work("renoir")
	await _shot("ui_give_picker")
	main.picker.close_modal()
	main.dialogue.close_modal()
	Game.travel_to_era("1971")
	main.story._queue.clear()
	main.story.close_modal()
	await _frames(4)
	var f: Dictionary = Game.finds[0]
	var tile: Vector2i = main.world._nearest_walkable(main.world.spots.get(f["at"], Vector2i(20, 6)) + Vector2i(1, 1))
	main.player.position = Vector2(tile * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _frames(20)
	await _shot("ui_find_street")
	main.find_card.open_at(String(f["at"]))
	await _shot("ui_find_card")
	main.find_card.close_modal()
	main.player.position = Vector2((main.world.spots["horloge"] + Vector2i(4, 2)) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _frames(20)
	await _shot("ui_tree_1971")
	Events.story_card.emit("Ondine's ledger", Leg.ledger())
	await _shot("ui_ledger")
	main.story._queue.clear()
	main.story.close_modal()


func _start(life: String, at: String, minute: int, fresh: bool = true) -> void:
	if fresh:
		Game.new_game(life)
	main.story._queue.clear()
	main.story.close_modal()
	Game.weather = "clear"
	Game.minute = minute
	for k in Game.needs:
		Game.needs[k] = 80.0
	Events.time_changed.emit()
	var tile: Vector2i = main.world._nearest_walkable(main.world.spots.get(at, Vector2i(20, 6)) + Vector2i(0, 1))
	main.player.position = Vector2(tile * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _frames(20)


func _open(loc: String, id: String) -> void:
	main.action_menu.open_location(loc)
	for a in Careers.actions_at(loc):
		if a.get("id", "") == id:
			main.action_menu._do(a)
	main.story._queue.clear()
	main.story.close_modal()
	await _frames(4)


func _shot(shot_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://screenshots/%s.png" % shot_name)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Idea 3: supper for a picture, and the café's wall.
func _hunger() -> void:
	const Eco = preload("res://scripts/systems/economy.gd")
	await _start("van_gogh", "cafe", 19 * 60)
	Game.money = 1.0
	Game.needs["hunger"] = 14.0
	for k in 4:
		Eco.create_work("painting", "painting", 54.0, 20.0, {"risk": ["safe", "own", "all"][k % 3], "manner": "rope", "at": ["quay", "park", "cafe", "bridge"][k], "tags": [], "subject": ["view", "things", "view", "things"][k], "minute": 600 + k * 120, "title": ["Slow Water", "Flowers for the Rent", "The Usual Crowd", "Three Things on a Cloth"][k]})
	main.action_menu.open_location("cafe")
	await _frames(4)
	main._pay_in_kind(main.PayInKind.actions_at("cafe")[0])
	main.picker._look(Game.works[1])
	await _shot("ui_supper_picker")
	main.picker._choose()
	await _shot("ui_supper_wall")
	main.action_menu.close_modal()
	# Day 249: rent day, with nothing to hang and three errands on the list
	await _start("verlaine", "cafe", 9 * 60)
	Game.day = 8
	Game.money = 2.0
	Game.works.clear()
	Game.relationships["banville"] = 60
	Game.set_flag("invite:8:banville")
	Game.set_flag("favour_asked:" + String(load("res://scripts/systems/favours.gd").mine()[1]["id"]))
	Eco._collect_rent()
	Events.stats_changed.emit()
	await _frames(20)
	await _shot("ui_rent_day")
	main.action_menu.open_location("home")
	await _frames(6)
	await _shot("ui_rent_by_hand")
	for a in Careers.actions_at("home"):
		if a.get("special", "") == "rent_by_hand":
			main.action_menu._do(a)
	main.action_menu.close_modal()
	await _frames(30)
	await _shot("ui_rent_card")
	main.story._queue.clear()
	main.story.close_modal()


## Idea 7: the table in the evening, an empty one by day, its menu, and the morning after.
func _table() -> void:
	const Tab = preload("res://scripts/systems/table.gd")
	await _start("van_gogh", "your_table", 13 * 60)
	await _shot("ui_table_day")
	for id in ["lautrec", "bernard", "agostina", "tanguy"]:
		Game.relationships[id] = 30
		Tab.seat(id)
	Game.minute = 20 * 60
	Events.time_changed.emit()
	await _frames(30)
	main.player.sit(main.world.table_layer.your_position())
	await _frames(20)
	await _shot("ui_table_evening")
	Tab.leave("agostina", 9, -15)
	Tab.leave("bernard", 9, -6)
	Events.location_opened.emit("your_table")
	await _frames(6)
	await _shot("ui_table_menu")
	main.action_menu.close_modal()
	Tab.on_choice("van_gogh", "agostina", "fetch")
	Game.day += 1
	Tab.morning()
	await _frames(6)
	await _shot("ui_table_card")
	main.story._queue.clear()
	main.story.close_modal()
	Game.new_game("fitzgerald")
	main.story._queue.clear()
	main.story.close_modal()
	for id in ["hemingway", "sylvia", "stein", "picasso"]:
		Game.relationships[id] = 30
		Tab.seat(id)
	Game.weather = "clear"
	Game.minute = 21 * 60
	Events.time_changed.emit()
	main.player.position = main.world.table_layer.your_position() + Vector2(0, -22)
	main.player.camera.reset_smoothing()
	await _frames(40)
	await _shot("ui_table_1925")


## Idea 9: Saturday at the nail, and Sunday's paper.
func _verdict() -> void:
	const Ver = preload("res://scripts/systems/verdict.gd")
	const Eco = preload("res://scripts/systems/economy.gd")
	const Tab = preload("res://scripts/systems/table.gd")
	await _start("van_gogh", "cafe", 18 * 60)
	Game.day = 6
	Game.set_flag("nail_up")
	Eco.create_work("painting", "painting", 40.0, 24.0, {"risk": "own", "manner": "rope", "at": "park", "tags": ["trees", "fields"], "subject": "view", "minute": 1100, "title": "Leaves, Counted"})
	Eco.create_work("painting", "painting", 40.0, 10.0, {"risk": "safe", "manner": "smooth", "at": "quay", "tags": ["water"], "subject": "view", "minute": 700, "title": "Slow Water"})
	var a: Dictionary = Ver.actions_at("cafe")[0]
	main._pay_in_kind(a)
	await _shot("ui_nail_picker")
	main.picker._choose()
	await _shot("ui_nail_words")
	main.nail._speak("silence")
	await _frames(50)
	await _shot("ui_nail_voices")
	for k in 8:
		if main.nail._next >= 0:
			main.nail._one_more()
	await _shot("ui_nail_total")
	main.nail._leave()
	Game.day = 7
	main.paper.open_paper(Game.nail["last"])
	await _shot("ui_paper_painting")
	main.paper.close_modal()
	await _start("verlaine", "cafe", 18 * 60)
	Game.day = 20
	Game.set_flag("nail_up")
	Eco.create_work("poem", "poetry", 40.0, 10.0, {"risk": "all", "at": "cafe", "title": "Menus", "lines": [["I read menus the way other men read love letters.", "", "hunger", "seen", 1], ["Noon drops its bells on everyone alike.", "", "city", "seen", 1], ["Every mirror in here has seen worse.", "", "drink", "seen", 1]]})
	main.nail.open_for(Ver.actions_at("cafe")[0], Game.works[-1])
	await _shot("ui_nail_poem")
	main.nail._speak("cheek")
	for k in 8:
		if main.nail._next >= 0:
			main.nail._one_more()
	await _shot("ui_nail_poem_total")
	main.nail._leave()
	main.paper.open_paper(Game.nail["last"])
	await _shot("ui_paper_poem")
	main.paper.close_modal()


## Idea 10: the offer, the night, and the morning after.
func _bargain() -> void:
	const Bar = preload("res://scripts/systems/bargain.gd")
	const Eco = preload("res://scripts/systems/economy.gd")
	await _start("van_gogh", "home", 22 * 60 + 30)
	Game.day = 9
	for k in 4:
		Eco.create_work("painting", "painting", 40.0, 12.0 - k * 3.0, {"risk": "own", "manner": "rope", "at": ["quay", "park", "bridge", "cafe"][k], "tags": [], "subject": "view", "minute": 600 + k * 120, "title": ["Slow Water", "Leaves, Counted", "Half of a Bridge", "The Usual Crowd"][k]})
	Events.location_opened.emit("home")
	Events.bargain_offered.emit()
	await _frames(30)
	await _shot("ui_bargain_offer")
	main.bargain._answer("yes")
	await _frames(40)
	await _shot("ui_bargain_night")
	main.bargain._morning()
	await _frames(60)
	await _shot("ui_bargain_day")
	main.bargain._leave()
	main.story._queue.clear()
	main.story.close_modal()
	Game.minute = 22 * 60
	Game.bargain["visits"] = 1
	main.bargain.open_offer(Bar.offer())
	await _frames(30)
	await _shot("ui_bargain_that_one")
	main.bargain._answer("friend")
	await _frames(60)
	await _shot("ui_bargain_friend")
	main.bargain._morning()
	main.bargain._leave()
	Game.minute = 22 * 60
	Game.bargain["seen"] = 3
	Eco.create_work("painting", "painting", 40.0, 9.0, {"risk": "own", "manner": "rope", "at": "park", "tags": [], "subject": "view", "minute": 600, "title": "One More"})
	main.bargain.open_offer(Bar.offer())
	main.bargain._answer("list")
	await _frames(60)
	await _shot("ui_bargain_list")
	main.bargain._morning()
	main.bargain._leave()
	await _shot("ui_bargain_truth")
	main.story._queue.clear()
	main.story.close_modal()


## Idea 5: the exhibition of 1971, and its poster.
func _exhibition() -> void:
	const Eco = preload("res://scripts/systems/economy.gd")
	const Leg = preload("res://scripts/systems/legacy.gd")
	const Ex = preload("res://scripts/systems/exhibition_1971.gd")
	const Post = preload("res://scripts/ui/exhibition_poster.gd")
	await _start("van_gogh", "horloge", 18 * 60)
	Game.set_flag("clock_unlocked")
	Game.day = 40
	var spots := ["quay", "park", "bridge", "cafe", "easel", "terrace", "gallery", "market"]
	for k in 15:
		Eco.create_work("painting", "painting", 40.0, 4.0 + (k * 7) % 30, {"risk": ["own", "all", "safe"][k % 3], "manner": ["rope", "broken", "dots", "flat"][k % 4], "at": spots[k % 8], "tags": [["water"], ["trees"], ["street"], ["night", "lamps"]][k % 4], "subject": ["view", "view", "things", "view", "self"][k % 5], "minute": 420 + k * 60, "title": ["Slow Water", "Leaves, Counted", "Three Things on a Cloth", "Late, with Windows", "Myself, Before Coffee", "Half of a Bridge", "The Usual Crowd", "Flowers for the Rent", "Everyone but Me", "Rain, and Who It Fell On", "No Shadows Today", "A Good Corner", "The Way to the Baker's", "Eleven Roofs", "Nobody Sat Down"][k]})
	for k in 13:
		var w: Dictionary = Game.works[k]
		w["day"] = k + 1
		w["luck"] = float((k * 7) % 10) / 10.0
		if k % 4 == 1:
			w["nail"] = [[5, 0, 3, 4][k / 4], 6 + k, "1887"]
		Leg.leave(w, ["gallery", "gift", "supper", "market", "gallery", "painted_over", "gift", "evicted"][k % 8], {"loc": "gallery", "who": "theo"})
	Game.works = Game.works.slice(13)
	Game.traces.append({"kind": "letter", "id": "question", "era": "1887", "day": 3})
	Game.traces.append({"kind": "tree", "id": "", "era": "1887", "day": 3})
	Game.set_flag("ending_named")
	main.exhibition.open_show(Ex.show())
	await _frames(20)
	await _shot("ui_show_door")
	for i in 3:
		main.exhibition.me = main.exhibition._frame_x([1, 4, 8][i])
		main.exhibition._cam = main.exhibition.me - 320.0
		await _frames(30)
		await _shot("ui_show_wall_%d" % i)
	for i in main.exhibition.data["items"].size():
		if main.exhibition.data["items"][i]["alive"]:
			main.exhibition._look_closer(i)
			await _shot("ui_show_close")
			main.exhibition._drop_close()
			break
	main.exhibition.me = main.exhibition._after() + 170.0
	main.exhibition._cam = main.exhibition.me - 320.0
	await _frames(30)
	await _shot("ui_show_book")
	main.exhibition.me = main.exhibition._after() + 380.0
	await _frames(40)
	await _shot("ui_show_truth")
	main.exhibition._way_out()
	await _shot("ui_show_out")
	var img: Image = await Post.paint(main, main.exhibition.data)
	if img != null:
		img.save_png("res://screenshots/ui_show_poster.png")
	main.exhibition.leave()


## Idea 8: the nine evenings, a moment from each, and the list.
func _evenings() -> void:
	const Eve = preload("res://scripts/systems/evenings.gd")
	const SL = preload("res://scripts/systems/save_load.gd")
	SL.unlock_path = "user://unlocks_shots.json"
	Eve.kept_path = "user://evenings_shots.json"
	for id in ["rimbaud", "monet", "van_gogh", "satie", "stein", "dali", "sartre"]:
		Eve.on_plot_done(id)
	main.title.show_main()
	await _shot("ui_eve_title")
	main.evenings.open_list()
	await _frames(4)
	await _shot("ui_eve_list")
	var i := 0
	for e in Eve.all():
		var chair: String = e["chairs"][i % (e["chairs"] as Array).size()]
		main.evenings.begin(e["id"], chair)
		for k in [2, 4, 5][i % 3]:
			var m: Dictionary = main.evenings._moments[main.evenings._at] if main.evenings._at >= 0 else {}
			if m.get("kind", "") == "choose" and not main.evenings._chosen.has(str(m["beat"])):
				main.evenings._choose(String(m["options"][0]["id"]))
			main.evenings._next()
		await _frames(20)
		await _shot("ui_eve_%s" % e["id"])
		i += 1
	main.evenings.begin("coat", "beauvoir")
	while main.evenings.stage == "play":
		var m: Dictionary = main.evenings._moments[main.evenings._at] if main.evenings._at >= 0 else {}
		if m.get("kind", "") == "choose" and not main.evenings._chosen.has(str(m["beat"])):
			main.evenings._choose(String(m["options"][0]["id"]))
		main.evenings._next()
	await _frames(40)
	await _shot("ui_eve_truth")
	main.evenings.leave()


## Idea 4: the title for somebody new, the flea market, and a first life up to its first supper.
func _first() -> void:
	const SL = preload("res://scripts/systems/save_load.gd")
	const LV = preload("res://scripts/systems/lives.gd")
	SL.unlock_path = "user://unlocks_first.json"
	SL.prefix = "user://first_shots_save"
	LV.path = "user://first_shots_lives.json"
	for p in [SL.unlock_path, LV.path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	Game.running = false
	main.title.visible = true
	main.title.show_main()
	await _frames(4)
	await _shot("ui_first_title")
	var pro = main.prologue
	main.title.prologue_wanted.emit()
	await _frames(30)
	await _shot("ui_first_market")
	_press(pro)
	await _frames(10)
	await _shot("ui_first_taken")
	_press(pro)
	await _frames(10)
	await _shot("ui_first_dirty")
	_press(pro)
	await _frames(12)
	await _shot("ui_first_wipe")
	for i in 3:
		await _frames(35)
		_press(pro)
	await _frames(40)
	await _shot("ui_first_wiped")
	_press(pro)
	await _frames(20)
	await _shot("ui_first_cafe")
	_press(pro)
	await _frames(20)
	await _shot("ui_first_shaken")
	_press(pro)
	await _frames(6)
	for i in 3:
		pro._look_at(i)
		await _frames(6)
		await _shot("ui_first_three_%d" % i)
	pro._choose("van_gogh")
	await _frames(20)
	await _shot("ui_first_clock")
	_press(pro)
	await _frames(200)
	await _shot("ui_first_who")
	_press(pro)
	await _frames(40)
	await _shot("ui_first_street")
	main._place_player_at("quay")
	await _frames(30)
	await _shot("ui_first_quay")
	main.action_menu.open_location("quay")
	await _frames(4)
	await _shot("ui_first_menu")
	for a in Careers.actions_at("quay"):
		if a["id"] == "plein_air":
			main.action_menu._do(a)
	await _frames(4)
	await _shot("ui_first_making")
	main.making._begin("own")
	main.making._finish_painting()
	main.making._finish("Slow Water")
	main.making._close()
	await _frames(20)
	await _shot("ui_first_reveal")
	_press(pro)
	await _frames(45)
	await _shot("ui_first_half")
	await _frames(120)
	await _shot("ui_first_clean")
	_press(pro)
	await _frames(6)
	await _shot("ui_first_closing")
	_press(pro)
	await _frames(20)
	await _shot("ui_first_eat")
	main.action_menu.open_location("cafe")
	await _frames(4)
	await _shot("ui_first_supper")
	for a in Careers.actions_at("cafe"):
		if float(a.get("needs", {}).get("hunger", 0.0)) > 0.0 and Careers.action_blocker(a) == "":
			Game.do_action(a)
			break
	main.action_menu.close_modal()
	await _frames(10)
	await _shot("ui_first_story")
	main.story.close_modal()
	main.story._queue.clear()
	Game.ui_lock = 0
	await _frames(10)
	await _shot("ui_first_journal_line")
	for life in ["colette", "baker"]:
		pro.begin()
		pro._go("cafe")
		pro._choose(life)
		_press(pro)
		await _frames(100)
		await _shot("ui_first_who_" + life)
		_press(pro)
		main._place_player_at("cafe")
		main.action_menu.open_location("cafe")
		await _frames(4)
		await _shot("ui_first_menu_" + life)
		for a in Careers.actions_at("cafe"):
			if a["id"] in ["write_chapter", "compose"]:
				main.action_menu._do(a)
		await _frames(4)
		await _shot("ui_first_making_" + life)
		main.making._begin("own")
		main.making._finish(["The Cat's Chapter", "Pink, Probably"][0 if life == "colette" else 1])
		main.making._close()
		_press(pro)
		await _frames(150)
		await _shot("ui_first_clean_" + life)
		pro._back()


## Presses the button the prologue has just put up.
func _press(pro) -> void:
	for c in pro._body.get_children():
		if c is Button:
			(c as Button).pressed.emit()
			return


## Day 249: lives begun in 0.3.0, opened in this version: the street, the journal, and what 1971 makes of them.
func _old() -> void:
	const SL = preload("res://scripts/systems/save_load.gd")
	const Ex = preload("res://scripts/systems/exhibition_1971.gd")
	SL.prefix = "user://old_shots"
	for life in ["verlaine", "monet", "satie", "stein"]:
		var f := FileAccess.open(SL.path(1), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string("res://tests/saves/0.3.0/%s.json" % life))
		f.close()
		SL.clear_resume(1)
		main.title.visible = false
		SL.continue_game(1)
		await _frames(30)
		main.story._queue.clear()
		if main.story.is_open:
			main.story.close_modal()
		await _frames(20)
		await _shot("ui_old_%s_street" % life)
		var show: Dictionary = Ex.show()
		if (show["items"] as Array).size() < 4:
			continue
		main.exhibition.open_show(show)
		for k in 2:
			main.exhibition.me = main.exhibition._frame_x([1, 6][k])
			main.exhibition._cam = main.exhibition.me - 320.0
			await _frames(30)
			await _shot("ui_old_%s_wall_%d" % [life, k])
		for i in main.exhibition.data["items"].size():
			if main.exhibition.data["items"][i]["alive"]:
				main.exhibition._look_closer(i)
				await _shot("ui_old_%s_close" % life)
				main.exhibition._drop_close()
				break
		main.exhibition.leave()


## Day 250: the journal as somebody with a pad sees it, on the first morning and a month in.
func _journal() -> void:
	const SL = preload("res://scripts/systems/save_load.gd")
	const IM = preload("res://scripts/systems/input_mode.gd")
	IM.mode = "pad"
	await _start("rimbaud", "cafe", 10 * 60)
	main.journal.open_journal()
	await _frames(4)
	await _shot("ui_j_first_front")
	main.journal.turn_to("goals")
	await _frames(4)
	await _shot("ui_j_first_goals")
	main.journal.close_modal()
	SL.prefix = "user://old_shots"
	for life in ["van_gogh", "colette", "stein"]:
		var f := FileAccess.open(SL.path(1), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string("res://tests/saves/0.3.0/%s.json" % life))
		f.close()
		SL.clear_resume(1)
		main.title.visible = false
		SL.continue_game(1)
		await _frames(20)
		main.story._queue.clear()
		if main.story.is_open:
			main.story.close_modal()
		Game.needs["hunger"] = 22.0
		main.journal.open_journal()
		await _frames(4)
		await _shot("ui_j_%s_front" % life)
		for t in [["you", ""], ["you", "hunger"], ["you", "skills"], ["goals", ""], ["work", ""], ["people", ""], ["memories", "letters"]]:
			main.journal.turn_to(t[0], t[1])
			await _frames(4)
			await _shot("ui_j_%s_%s_%s" % [life, t[0], t[1]])
		main.journal.close_modal()


## Day 250: the street, the menus and the people as somebody with a pad sees them.
func _street() -> void:
	const IM = preload("res://scripts/systems/input_mode.gd")
	const SL = preload("res://scripts/systems/save_load.gd")
	IM.mode = "pad"
	await _start("rimbaud", "cafe", 10 * 60)
	await _frames(40)
	await _shot("ui_s_first_street")
	await _open("cafe", "")
	await _frames(4)
	await _shot("ui_s_cafe")
	main.action_menu.close_modal()
	main.dialogue.talk("verlaine")
	await _frames(4)
	await _shot("ui_s_talk")
	main.dialogue.close_modal()
	main.story.push("Come, dear great soul", "Verlaine's letter said: come, dear great soul, we await you, we desire you. You have eight francs, a poem about a boat, and an address in the rue Nicolet.")
	await _frames(4)
	await _shot("ui_s_card")
	main.story.close_modal()
	SL.prefix = "user://old_shots"
	for life in ["van_gogh", "kiki"]:
		var f := FileAccess.open(SL.path(1), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string("res://tests/saves/0.3.0/%s.json" % life))
		f.close()
		SL.clear_resume(1)
		main.title.visible = false
		SL.continue_game(1)
		main.story._queue.clear()
		if main.story.is_open:
			main.story.close_modal()
		Game.needs["hunger"] = 12.0
		Events.stats_changed.emit()
		Events.toast.emit("You're hungry. Eat at the café or the market.")
		await _frames(50)
		await _shot("ui_s_%s_street" % life)
		await _open("home", "")
		await _frames(4)
		await _shot("ui_s_%s_home" % life)
		main.action_menu.close_modal()


## Day 250: the ways in: the opening pages, the first morning with a friend, three choices, a page at bedtime.
func _ways_in() -> void:
	const IM = preload("res://scripts/systems/input_mode.gd")
	const FS = preload("res://scripts/systems/first_steps.gd")
	const LC = preload("res://scripts/ui/life_card.gd")
	IM.mode = "pad"
	main.title.visible = true
	main.title.show_characters()
	await _frames(6)
	await _shot("ui_w_choose")
	FS.wanted = true
	LC.wanted = true
	Game.new_game("van_gogh")
	Game.weather = "clear"
	await _frames(6)
	for i in 3:
		await _shot("ui_w_card_%d" % i)
		if i == 2:
			main.life_card._choose("gentle")
		else:
			main.life_card._next()
		await _frames(4)
	await _shot("ui_w_card_3")
	main.life_card._next()
	await _frames(100)
	await _shot("ui_w_friend_hello")
	var goal: Vector2i = main.world.beside("quay") + Vector2i(-1, 0)
	for k in 2600:      # after him
		var way: Array = main.world.find_path(main.world.tile_of(main.player.position), goal)
		if way.is_empty() or k > 60 and main.player.position.distance_to(Vector2(goal * 16)) < 14.0:
			break
		main.player.position = main.player.position.move_toward(main.world.standing_at(way[0]), 1.1)
		await get_tree().process_frame
		if k == 150:
			await _shot("ui_w_friend_walk")
	await _frames(160)
	await _shot("ui_w_friend_quay")
	main.action_menu.open_location("quay")
	await _frames(4)
	await _shot("ui_w_quay")
	main.action_menu.close_modal()
	Game.needs["hunger"] = 22.0
	Game.needs["energy"] = 30.0
	for a in Careers.actions_at("quay"):
		if a["id"] == "plein_air":
			main.action_menu._do(a)
	await _frames(4)
	main.making._begin("own")
	await _frames(20)
	main.making._finish_painting()
	main.making._finish("The Bridge, Before Breakfast")
	await _frames(4)
	await _shot("ui_w_hungry")
	main.making._close()
	main.prologue.close()
	await _frames(30)
	await _shot("ui_w_eat")
	main.action_menu.open_location("cafe")
	await _frames(4)
	await _shot("ui_w_supper")
	main.action_menu.close_modal()
	FS.finish(true)
	main.story._queue.clear()
	main.story.close_modal()
	Game.hints_seen = {}
	Game.minute = 15 * 60
	await _frames(40)
	await _shot("ui_w_told")
	main.action_menu.open_location("cafe")
	await _frames(4)
	await _shot("ui_w_three")
	main.action_menu._show_all()
	await _frames(4)
	await _shot("ui_w_more")
	main.action_menu.close_modal()
	main.journal.open_journal("you")
	await _frames(6)
	await _shot("ui_w_how")
	main.journal._do("way:hunger")
	await _frames(40)
	await _shot("ui_w_way")
	main.journal.open_journal()
	await _frames(6)
	await _shot("ui_w_journal")
	main.journal.close_modal()
	for a in Careers.actions_at("home"):
		if a["id"] == "sleep":
			Game.do_action(a)
	await _frames(6)
	await _shot("ui_w_night")
	main.night._done()
	main.story._queue.clear()
	main.story.close_modal()
	main.night.show_page(preload("res://scripts/systems/bedtime.gd").so_far())
	await _frames(4)
	await _shot("ui_w_so_far")
	main.night._done()


## Day 251: behind, in front of and beside the trees, in every quarter that has them; and the clock stopped.
func _trees() -> void:
	const IM = preload("res://scripts/systems/input_mode.gd")
	const Pace = preload("res://scripts/systems/pace.gd")
	IM.mode = "touch"
	await _start("van_gogh", "cafe", 11 * 60)
	for spot in [["behind", Vector2(24, -14)], ["front", Vector2(24, 9)], ["beside", Vector2(38, -1)]]:
		main.world.load_scene("seine")
		main.world.rebuild()
		var tree = main.world.tall_layer.get_children().filter(func(s): return s.texture.get_width() == 48)[1]
		main.player.position = tree.position + spot[1]
		main.player.camera.reset_smoothing()
		await _frames(40)
		await _shot("ui_t_%s" % spot[0])
	Pace.choose(0.0)
	await _frames(4)
	await _shot("ui_t_paused")
	Pace.choose(1.0)
	IM.mode = "pad"
	await _frames(4)
	await _shot("ui_t_pad")
	main.settings.open_menu()
	await _frames(4)
	await _shot("ui_t_settings")
	for b in main.settings.buttons():
		if b is CheckButton:
			b.grab_focus()
	await _frames(4)
	await _shot("ui_t_settings2")
	main.settings.close_modal()
	for id in Data.scenes:
		main.world.load_scene(id)
		main.world.rebuild()
		var all: Array = main.world.tall_layer.get_children().filter(func(s): return s.texture.get_width() > 16)
		if all.is_empty() or id == "seine":
			continue
		var one = all[all.size() / 2]
		main.player.position = one.position + Vector2(one.texture.get_width() / 2.0 - 14.0, -13)
		main.player.camera.reset_smoothing()
		await _frames(40)
		await _shot("ui_t_%s" % id)
