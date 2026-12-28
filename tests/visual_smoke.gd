extends Node
const Leveling = preload("res://scripts/systems/leveling.gd")
## Visual smoke test: drives the real game UI and saves screenshots to res://screenshots/.
## Run this scene from the editor (F6) or:
##   godot --path . res://tests/visual_smoke.tscn
## (needs a window — not --headless — because it captures the rendered viewport).

const MainScene = preload("res://scenes/main.tscn")

var main
var log_lines: Array = []


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
	main = MainScene.instantiate()
	add_child(main)
	await _frames(8)
	await _shot("01_title")
	main.title.show_characters()
	await _shot("02_characters")
	main.title.show_custom()
	await _shot("03_custom_bohemian")

	Game.new_game("rimbaud")
	await _shot("04_story_card")
	_close_cards()
	await _shot("05_street_1872")
	main.action_menu.open_location("cafe")
	await _shot("06_cafe_menu")
	main.action_menu.close_modal()
	main.dialogue.talk("verlaine")
	await _shot("07_dialogue")
	main.dialogue.close_modal()
	_close_cards()
	main.journal.open_journal()
	await _shot("08_journal_life")
	main.journal.turn_to("you", "skills")   # day 190: the Skill book
	await _shot("08b_journal_skills")
	main.journal.turn_to("goals")
	await _shot("09_journal_stories")
	# Day 211: the Letters page, with a letter read.
	var LE = load("res://scripts/systems/letters.gd")
	var first_letters: Array = LE.mine()
	if not first_letters.is_empty():
		Game.set_flag("letter_read:" + String(first_letters[0]["id"]))
	main.journal.turn_to("memories", "letters")
	await _shot("09b_journal_letters")
	main.journal.close_modal()

	for e in ["1874", "1887", "1925", "1971"]:
		Game.travel_to_era(e)
		_close_cards()
		Game.minute = 13 * 60
		Events.time_changed.emit()
		await _shot("10_era_" + e)

	Game.minute = 23 * 60
	Events.time_changed.emit()
	await _shot("11_night_1971")

	# Day 27: weather and seasons.
	Game.minute = 14 * 60
	Game.day = 43
	Game.weather = "snow"
	Events.day_started.emit(Game.day)
	Events.time_changed.emit()
	await _frames(30)
	await _shot("16_winter_snow")
	Game.day = 29
	Game.weather = "rain"
	Events.day_started.emit(Game.day)
	Events.time_changed.emit()
	await _frames(30)
	await _shot("17_autumn_rain")
	Game.day = 1
	Game.weather = "clear"
	Events.day_started.emit(Game.day)

	Game.new_game("stein")
	_close_cards()
	main.action_menu.open_location("salon")
	await _shot("12_stein_salon_menu")
	main.action_menu.close_modal()
	main.action_menu.open_location("gallery")
	await _shot("13_stein_gallery_collection")
	main.action_menu.close_modal()

	Game.new_game("custom", {"name": "Nester", "career": "painter", "era": "1887"})
	_close_cards()
	Game.money = 500.0
	Game.furniture = ["bed", "easel"]
	main.action_menu.open_location("home")
	await _shot("15_home_furniture")
	main.action_menu.close_modal()
	# Day 33: a story choice card.
	Game.new_game("monet")
	_close_cards()
	# Day 183: walk until the decision itself (a fixed count broke when Monet's story grew).
	for i in 12:
		if main.Plots.current_step("monet").get("id", "") == "offer":
			break
		for c in main.Plots.current_step("monet").get("conditions", []):
			if c.get("type", "") == "counter":
				Game.bump(c["key"], int(c.get("delta", 1)))
			elif c.get("type", "") == "skill":   # day 182: skill gates
				Game.skills_xp[c["skill"]] = maxi(int(Game.skills_xp.get(c["skill"], 0)), Leveling.xp_for_level(int(c["level"])))
		main.Plots.check()
		_close_cards()
	Events.story_choice.emit("monet", "offer")
	await _shot("18_story_choice")
	_close_cards()
	# Day 183: the same decision with Commerce too low: the haggling option shows, locked.
	var had: int = int(Game.skills_xp.get("commerce", 0))
	Game.skills_xp["commerce"] = Leveling.xp_for_level(2)
	Events.story_choice.emit("monet", "offer")
	await _shot("18b_story_choice_locked")
	_close_cards()
	Game.skills_xp["commerce"] = had
	# Day 36: the memoirs page, with a few milestones of Monet's life written in.
	Game.bump("create_any")
	Game.bump("sell_any")
	Game.bump("travel")
	Game.check_progress()
	main.journal.open_journal()
	main.journal.turn_to("memories", "memoirs")
	await _shot("19_memoirs")
	main.journal.close_modal()
	_close_cards()
	Game.set_flag("clock_unlocked")
	main.era_menu.open_menu()
	await _shot("14_era_clock")
	main.era_menu.close_modal()
	# Day 46: the epilogue screen, shown with a record built here (never retiring for real,
	# which would write user://lives.json and set the player's save aside).
	main.title.visible = true
	main.title.show_past_lives({"name": Game.display_name, "title": "Copyist at the Louvre", "career": "Painter",
		"days": Game.day, "reputation": int(Game.reputation), "memoirs": Game.memoirs.size(),
		"biography": main.Memoirs.biography()})
	await _shot("20_epilogue")
	main.title.visible = false
	# Day 67: the controls page in Settings.
	main.settings.open_controls()
	await _shot("21_controls")
	main.settings.close_modal()
	# Day 77: the manual on the title screen.
	main.title.visible = true
	main.title.show_help()
	await _shot("22_how_to_play")
	main.title.visible = false

	# v3.1: a hand of Le Jeu des Bohèmes, with two artists on the table
	Game.money = 200.0
	main.card_table.open_table()
	main.card_table.deal()
	main.card_table._mine = {"suit": "music", "value": 12, "face": "piaf"}
	main.card_table._theirs = {"suit": "painting", "value": 13, "face": "monet"}
	main.card_table._my_view.show_card(main.card_table._mine, true)
	await _shot("23_card_table_bet")
	main.card_table.call_hand()
	await _shot("24_card_table_result")
	main.card_table.close_modal()

	# v3.2: take the train to Argenteuil (by day, then at dusk)
	Game.era_id = "1874"
	Game.minute = 11 * 60
	Game.scene_id = "argenteuil"
	Events.scene_changed.emit("argenteuil", "riverbank")
	Events.time_changed.emit()
	await _shot("25_argenteuil")
	Game.minute = 20 * 60 + 30
	Events.time_changed.emit()
	await _shot("26_argenteuil_evening")
	# and Giverny in 1925
	Game.era_id = "1925"
	Game.minute = 10 * 60
	Game.scene_id = "giverny"
	Events.scene_changed.emit("giverny", "japanese_bridge")
	Events.time_changed.emit()
	await _shot("27_giverny")
	# and Montmartre in 1887, with the Sacré-Cœur going up
	Game.era_id = "1887"
	Game.minute = 15 * 60
	Game.scene_id = "montmartre"
	Events.scene_changed.emit("montmartre", "galette")
	Events.time_changed.emit()
	await _shot("28_montmartre")
	# day 170: the same Butte in 1925: avenue Junot, rue Cortot, the basilica finished
	Game.era_id = "1925"
	main.world._on_era_changed("1925")
	Events.scene_changed.emit("montmartre", "maquis")
	Events.time_changed.emit()
	await _shot("28b_montmartre_1925")
	# day 176: the life places, as Baker after the Folies (backstage) and as Hemingway (the printer's)
	var was_char := Game.character_id
	var was_career := Game.career_id
	Game.character_id = "baker"
	Game.career_id = "bard"
	Game.bump("step_done:baker:folies")
	Game.scene_id = "backstage"
	Events.scene_changed.emit("backstage", "wings")
	Events.time_changed.emit()
	await _shot("28c_backstage_baker")
	for sc in [["printworks", "editor_office", "28d_printworks"], ["academy", "critique_room", "28e_academy"], ["salesroom", "auction_floor", "28f_drouot"], ["hospital", "visitors_bench", "28g_hospital"], ["cadaques", "llane_beach", "28h_cadaques"], ["pamplona", "cafe_iruna", "28i_pamplona"], ["riviera", "garoupe_beach", "28j_riviera"]]:
		Game.scene_id = sc[0]
		Events.scene_changed.emit(sc[0], sc[1])
		Events.time_changed.emit()
		await _shot(sc[2])
	# Day 179: life places 4 in their own eras
	for sc in [["1887", "asnieres", "la_sirene", "28k_asnieres"], ["1872", "london", "howland_street", "28l_london"], ["1947", "chicago", "polish_bar", "28m_chicago"], ["1925", "arcueil", "aqueduct", "28n_arcueil"], ["1925", "saint_bernard", "saone_bank", "28o_saint_bernard"], ["1887", "malrome", "malrome_salon", "28p_malrome"], ["1925", "belley", "hotel_pernollet", "28q_belley"], ["1947", "milandes", "milandes_chateau", "28r_milandes"], ["1971", "meurice", "tuileries", "28s_meurice"], ["1947", "vallauris", "madoura", "28t_vallauris"], ["1925", "rozven", "rozven_house", "28u_rozven"], ["1971", "brest", "brest_harbour", "28v_brest"], ["1887", "essoyes", "ource_washhouse", "28w_essoyes"]]:
		Game.era_id = sc[0]
		main.world._on_era_changed(sc[0])
		Game.scene_id = sc[1]
		Events.scene_changed.emit(sc[1], sc[2])
		Events.time_changed.emit()
		await _shot(sc[3])
	Game.character_id = was_char
	Game.career_id = was_career
	# and Auvers in 1874
	Game.era_id = "1874"
	Game.minute = 10 * 60
	Game.scene_id = "auvers"
	Events.scene_changed.emit("auvers", "hanged_man")
	Events.time_changed.emit()
	await _shot("29_auvers")
	# Day 122: street detail, era by era, with the caption beside the player.
	Game.scene_id = "seine"
	for shot in [["1925", Vector2i(27, 8), "30_street_1925"], ["1887", Vector2i(39, 6), "31_street_1887"], ["1947", Vector2i(14, 5), "32_street_1947"]]:
		Game.era_id = shot[0]
		Events.scene_changed.emit("seine", "home")
		Game.minute = 12 * 60
		Events.time_changed.emit()
		main.player.position = Vector2(shot[1] * 16) + Vector2(8, 10)
		main.player.camera.reset_smoothing()
		main.world._on_era_changed(shot[0])   # the era changed under the same scene
		await _shot(shot[2])
	Game.era_id = "1929"
	Game.minute = 21 * 60
	Game.scene_id = "montparnasse"
	Events.scene_changed.emit("montparnasse", "vavin")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(13, 6) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("33_montparnasse_1929_night")
	Game.scene_id = "les_halles"
	for shot in [["1872", 5 * 60, "34_les_halles_1872_dawn"], ["1971", 14 * 60, "35_les_halles_1971"]]:
		Game.era_id = shot[0]
		Game.minute = shot[1]
		Events.scene_changed.emit("les_halles", "halles_stop")
		Events.time_changed.emit()
		main.world._on_era_changed(shot[0])
		main.player.position = Vector2(Vector2i(22, 12) * 16) + Vector2(8, 10)
		main.player.camera.reset_smoothing()
		await _shot(shot[2])
	Game.scene_id = "seine"
	Game.era_id = "1925"
	Game.minute = 22 * 60
	Events.scene_changed.emit("seine", "home")
	main.world._on_era_changed("1925")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(40, 4) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("37_citroen_night_1925")
	Game.scene_id = "marais"
	Game.era_id = "1887"
	Game.minute = 15 * 60
	Events.scene_changed.emit("marais", "marais_stop")
	main.world._on_era_changed("1887")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(18, 6) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("38_marais_1887")
	Game.scene_id = "latin_quarter"
	Game.era_id = "1925"
	Game.minute = 11 * 60
	Events.scene_changed.emit("latin_quarter", "quarter_stop")
	main.world._on_era_changed("1925")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(15, 6) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("36_latin_quarter_1925")
	# Day 209: a summer afternoon on the Montparnasse terraces; an autumn dusk on the Seine in 1887.
	var day_was: int = Game.day
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = per + 3
	Game.weather = "clear"
	Game.era_id = "1925"
	Game.minute = 15 * 60
	Game.scene_id = "montparnasse"
	Events.scene_changed.emit("montparnasse", "vavin")
	main.world._on_era_changed("1925")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(13, 7) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("36b_montparnasse_summer_terraces")
	Game.day = 2 * per + 3
	Game.era_id = "1887"
	Game.minute = 18 * 60 + 30
	Game.scene_id = "seine"
	Events.scene_changed.emit("seine", "home")
	main.world._on_era_changed("1887")
	Events.time_changed.emit()
	await _shot("36c_seine_autumn_dusk_1887")
	Game.day = 3 * per + 3
	Game.weather = "snow"
	Game.minute = 11 * 60
	Events.time_changed.emit()
	main.world.season_layer._refresh()
	await _shot("36d_seine_winter_snow_1887")
	Game.day = day_was
	Game.weather = "clear"
	# Day 210: 1947 at half past ten (windows going out, a plaque, riders); 1872 with the Tuileries ruin.
	Game.era_id = "1947"
	Game.minute = 22 * 60 + 30
	Game.scene_id = "seine"
	Events.scene_changed.emit("seine", "home")
	main.world._on_era_changed("1947")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(22, 6) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("36e_seine_1947_late")
	Game.era_id = "1872"
	Game.minute = 11 * 60
	main.world._on_era_changed("1872")
	Events.time_changed.emit()
	main.player.position = Vector2(Vector2i(40, 6) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("36f_seine_1872_tuileries")
	Game.era_id = "1925"
	Game.weather = "rain"
	Game.minute = 15 * 60
	main.world._on_era_changed("1925")
	Events.time_changed.emit()
	main.world.season_layer._refresh()
	await _frames(20)
	main.player.position = Vector2(Vector2i(14, 6) * 16) + Vector2(8, 10)
	main.player.camera.reset_smoothing()
	await _shot("36k_seine_1925_rain")
	Game.weather = "clear"
	# Day 211: the Fourteenth of July, 1887, at night: bunting and fireworks.
	var per2 := int(Data.weather.get("days_per_season", 14))
	var day_was2: int = Game.day
	Game.day = per2 + 7
	Game.era_id = "1887"
	Game.minute = 22 * 60 + 30
	main.world._on_era_changed("1887")
	Events.time_changed.emit()
	await _frames(90)
	await _shot("36l_bastille_night_1887")
	# Day 211: a bateau-omnibus on the Seine at midday, 1887.
	Game.minute = 12 * 60
	Events.time_changed.emit()
	main.world.street_life._boat_clock = 0.0
	await _frames(240)
	if not main.world.street_life.boats.is_empty():
		var bt: Sprite2D = main.world.street_life.boats[0]["node"]
		main.player.position = Vector2(clampf(bt.position.x, 200, 560), bt.position.y - 40)
		main.player.camera.reset_smoothing()
	await _shot("36m_seine_boat_1887")
	# Day 212: a bill and a street plaque on the Seine's walls, and two friends talking.
	if not main.world.poster_layer.spots.is_empty():
		main.player.position = main.world.poster_layer.spots[0]["pos"] + Vector2(4, 16)
		main.player.camera.reset_smoothing()
	await _frames(30)
	await _shot("36n_poster_1887")
	if main.world.npc_nodes.size() >= 2:
		var na = main.world.npc_nodes[0]
		var nb = main.world.npc_nodes[1]
		na.npc_id = "van_gogh"
		nb.npc_id = "theo"
		var OHd = load("res://scripts/systems/overheard.gd").cfg()
		OHd["pairs"].append({"a": "van_gogh", "b": "theo", "era": Game.era_id, "talk": [["Theo: (smoke test line)", "Van Gogh: (smoke test reply)"]]})
		na.visible = true
		nb.visible = true
		na.position = main.player.position + Vector2(24, 0)
		nb.position = main.player.position + Vector2(44, 0)
		main.world.overheard_layer.listen()
		await _frames(20)
		OHd["pairs"].pop_back()
	await _shot("36o_overheard")
	# Day 216: children with hoops (1874, a Monday morning), café tables, then snow and footprints,
	# a shuttered street at 2 a.m., and Stein's poodle.
	var era_was3: String = Game.era_id
	var day_was3: int = Game.day
	var who_was3: String = Game.character_id
	Game.era_id = "1874"
	Game.day = 1
	Game.minute = 11 * 60
	Game.weather = "clear"
	Events.era_changed.emit("1874")
	await _frames(10)
	for i in 400:
		main.world.street_life._step_children(0.1)
	for wk in main.world.street_life.walkers:
		if wk.get("kind", "") == "child":
			(wk["node"] as Sprite2D).position = main.player.position + Vector2(30, 10)
			break
	await _frames(20)
	await _shot("36p_children_1874")
	var per3 := int(Data.weather.get("days_per_season", 14))
	Game.day = 3 * per3 + 2
	Game.weather = "snow"
	Events.time_changed.emit()
	for i in 12:
		main.player.position += Vector2(7, 0)
		main.world.footprints.step_at(main.player.position, 0.1)
	main.player.camera.reset_smoothing()
	await _frames(20)
	await _shot("36q_snow_footprints")
	Game.weather = "clear"
	Game.minute = 2 * 60
	Events.time_changed.emit()
	await _frames(20)
	await _shot("36r_shutters_2am")
	Game.minute = 12 * 60
	Game.day = day_was3
	Game.character_id = "stein"
	Game.era_id = "1929"
	Events.era_changed.emit("1929")
	await _frames(10)
	main.world._place_pet()
	await _frames(30)
	await _shot("36s_basket")
	# Day 223: winter chimney smoke at breakfast, the bus in 1929, mercury lamps in 1971, anglers.
	var per4 := int(Data.weather.get("days_per_season", 14))
	var day_was4: int = Game.day
	Game.day = 3 * per4 + 2
	Game.minute = 7 * 60 + 30
	Game.weather = "clear"
	Events.time_changed.emit()
	for i in 80:
		main.world.chimney_smoke.step(0.1)
	main.player.position = Vector2(main.player.position.x, 120)
	main.player.camera.reset_smoothing()
	await _frames(20)
	await _shot("36t_chimney_smoke_1929")
	Game.era_id = "1971"
	Events.era_changed.emit("1971")
	Game.day = per4 + 2
	Game.minute = 22 * 60 + 30
	Events.time_changed.emit()
	await _frames(30)
	await _shot("36u_mercury_lamps_1971")
	Game.minute = 20 * 60
	Events.time_changed.emit()
	for i in 600:
		main.world.street_life._step_couples(0.1)
	await _frames(20)
	await _shot("36v_couples_1971")
	Game.day = day_was4
	Game.minute = 12 * 60
	Events.time_changed.emit()
	Game.character_id = who_was3
	Game.era_id = era_was3
	Events.era_changed.emit(era_was3)
	main.world._place_pet()
	Events.time_changed.emit()
	await _frames(10)
	Game.day = day_was2
	Game.minute = 12 * 60
	Game.era_id = "1874"
	Game.scene_id = "seine"
	Events.scene_changed.emit("seine", "home")
	Game.minute = 11 * 60
	Events.time_changed.emit()

	# Day 210: a café shift and an inner-demon fight, part-way through.
	var CJ = load("res://scripts/systems/cafe_job.gd")
	Game.era_id = "1947"
	var shift = CJ.make_shift(5)
	main.ui_root.add_child(shift)
	shift.begin()
	for i in 900:
		var mv: Array = shift.autopilot()
		shift.step(1.0 / 30.0, mv[0], mv[1])
	await _shot("36g_cafe_shift_flore")
	shift.queue_free()
	var DM = load("res://scripts/systems/demons.gd")
	var char_was := Game.character_id
	Game.character_id = "van_gogh"
	Game.era_id = "1887"
	var fight = DM.make_fight(6)
	main.ui_root.add_child(fight)
	fight.begin()
	for i in 150:
		var mv2: Array = fight.autopilot()
		fight.step(1.0 / 30.0, mv2[0], mv2[1])
	await _shot("36h_demon_van_gogh")
	fight.queue_free()
	Game.character_id = char_was
	Game.era_id = "1874"
	# Day 210: the same two games opened the way the player opens them (the café's action and
	# the demon's "Face it" at home), through main.gd's host: the world waits, then pays out.
	var AP = load("res://scripts/systems/action_providers.gd")
	Game.era_id = "1947"
	var money_was := Game.money
	var shift_action: Dictionary = AP.actions_at("cafe").filter(func(a): return a["id"] == "cafe_shift")[0]
	AP.perform(shift_action)
	await _frames(3)
	print("HOST cafe opened=%s ui_lock=%d" % [main._minigame != null, Game.ui_lock])
	if main._minigame != null:
		main._minigame.begin()
		for i in 600:
			var mv3: Array = main._minigame.autopilot()
			main._minigame.step(1.0 / 30.0, mv3[0], mv3[1])
		await _shot("36i_cafe_shift_hosted")
		main._minigame.finish()
		main._minigame.leave()
		await _frames(3)
	print("HOST cafe closed=%s ui_lock=%d paid=%.1f" % [main._minigame == null, Game.ui_lock, Game.money - money_was])
	Game.character_id = "lautrec"
	Game.era_id = "1887"
	Game.set_flag("demon_near")
	var face: Array = AP.actions_at("home").filter(func(a): return a["id"] == "face_demon")
	if not face.is_empty():
		AP.perform(face[0])
		await _frames(3)
		print("HOST demon opened=%s" % [main._demon != null])
		if main._demon != null:
			await _shot("36j_demon_intro_lautrec")
			main._demon.leave()   # backing out at the intro leaves it waiting
			await _frames(3)
	print("HOST demon closed=%s ui_lock=%d still_near=%s" % [main._demon == null, Game.ui_lock, Game.has_flag("demon_near")])
	Game.flags.erase("demon_near")
	_close_cards()
	Game.character_id = char_was
	Game.era_id = "1874"
	# Day 206: a Gallery level, its intro card and half-way through play.
	var G = load("res://scripts/systems/gallery.gd")
	G.record_path = "user://gallery_smoke.json"   # the smoke run never touches real scores
	var SL = load("res://scripts/systems/save_load.gd")
	var real_unlocks: String = SL.unlock_path
	SL.unlock_path = "user://unlocks_smoke.json"
	var uf := FileAccess.open(SL.unlock_path, FileAccess.WRITE)
	uf.store_string(JSON.stringify(["gallery:van_gogh", "gallery:monet", "gallery:satie", "gallery:dali"]))
	uf.close()
	var title_was: bool = main.title.visible
	main.title.visible = true
	main.title.move_to_front()
	main.title.show_gallery()
	await _shot("39_gallery_menu")
	main.title.visible = title_was
	SL.unlock_path = real_unlocks
	var lv = G.script_for(G.work("starry_night")).new()
	lv.setup(G.work("starry_night"), 3)
	main.ui_root.add_child(lv)
	await _shot("40_gallery_intro")
	lv.queue_free()
	var shot := 41
	for w in G.works():
		var l2 = G.script_for(w).new()
		l2.setup(w, 3)
		main.ui_root.add_child(l2)
		l2.set_process(false)
		l2.begin()
		var target_t := float(w.get("seconds", 60)) * 0.3
		while l2.state == "play" and l2.t < target_t and l2._progress() < 0.5:   # mid-play, not the end card
			var a: Array = l2.autopilot()
			l2.step(1.0 / 30.0, a[0], a[1])
		if w["id"] == "gymnopedie":
			l2._player.stop()   # no sound from the smoke run
		l2.queue_redraw()
		await _shot("%d_gallery_%s" % [shot, w["id"]])
		shot += 1
		l2.queue_free()

	var f := FileAccess.open("res://screenshots/smoke_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(PackedStringArray(log_lines)) + "\nui_lock=%d\nDONE\n" % Game.ui_lock)
	f.close()
	get_tree().quit()


func _close_cards() -> void:
	main.story._queue.clear()
	main.story.close_modal()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(name: String) -> void:
	await _frames(4)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("res://screenshots/%s.png" % name)
	log_lines.append("%s ui_lock=%d era=%s" % [name, Game.ui_lock, Game.era_id])
