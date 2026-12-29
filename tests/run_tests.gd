extends Node
## Headless test suite. Run from the project folder:
##   godot --headless --path . res://tests/test_runner.tscn
## Exits with code 0 when everything passes, 1 otherwise.

const Leveling = preload("res://scripts/systems/leveling.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Schedules = preload("res://scripts/systems/schedules.gd")
const WorldScript = preload("res://scripts/world/world.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Relationships = preload("res://scripts/systems/relationships.gd")
const Memoirs = preload("res://scripts/systems/memoirs.gd")
const Exhibitions = preload("res://scripts/systems/exhibitions.gd")
const Commissions = preload("res://scripts/systems/commissions.gd")
const Guide = preload("res://scripts/systems/guide.gd")
const Critics = preload("res://scripts/systems/critics.gd")
const Apprentice = preload("res://scripts/systems/apprentice.gd")
const Lives = preload("res://scripts/systems/lives.gd")
const SeasonReview = preload("res://scripts/systems/season_review.gd")
const TitleScript = preload("res://scripts/ui/title_screen.gd")
const Book = preload("res://scripts/systems/journal_book.gd")
const Collection = preload("res://scripts/systems/collection.gd")
const Calendar = preload("res://scripts/systems/calendar.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const WeatherFxScript = preload("res://scripts/world/weather_fx.gd")
const Help = preload("res://scripts/systems/help.gd")

## In the order they run. A new test function goes in here, or better, in a file of its own in
## tests/suites, which is found by itself.
const TESTS := [
	"test_data_loaded", "test_leveling_curve", "test_every_character_starts", "test_needs_and_time",
	"test_every_career_action", "test_economy_sell_and_rent", "test_plot_engine", "test_lost_hours_complete",
	"test_travel_and_bard_evolution", "test_save_roundtrip", "test_schedules_and_routes", "test_audio",
	"test_balance", "test_furniture", "test_weather", "test_relationships", "test_custom_story",
	"test_engine_balance", "test_market", "test_story_choices", "test_settings_and_input", "test_memoirs",
	"test_exhibitions", "test_commissions", "test_guide", "test_critics", "test_biography", "test_apprentice",
	"test_past_lives", "test_critic_memory", "test_loans", "test_season_review", "test_opening_stall",
	"test_lives_filter", "test_rival_entries", "test_vernissage", "test_works_advice", "test_collection_market",
	"test_rival_fame", "test_calendar", "test_codas", "test_keybinds", "test_fx_toggle", "test_pad_rebind",
	"test_life_numbers", "test_lives_numbers", "test_help", "test_save_slots", "test_action_providers",
	"test_journal_sections", "test_ui_components", "test_state_fields", "test_scene_data", "test_history",
	"test_homes", "test_era_1947", "test_picasso", "test_dali", "test_card_game", "test_history_in_eras",
	"test_hard_times", "test_scene_travel", "test_giverny", "test_montmartre", "test_auvers",
	"test_valadon_baker", "test_lautrec", "test_satie", "test_street_detail", "test_montparnasse",
	"test_les_halles", "test_latin_quarter", "test_village_detail", "test_left_bank_story", "test_prop_glow",
	"test_contact_sheets", "test_cezanne", "test_colette", "test_iron_tower", "test_after_the_fire",
	"test_guest_objectives", "test_biguine", "test_the_hanging", "test_montparnasse_1971", "test_marais",
	"test_flaneur", "test_kiki", "test_renoir", "test_life_threads", "test_later_chapters",
	"test_later_chapters_2", "test_later_chapters_3", "test_lasting_choices", "test_lasting_choices_2",
	"test_lasting_choices_3", "test_lasting_choices_4", "test_chapter_choices", "test_deeper_1", "test_deeper_2",
	"test_deeper_3", "test_deeper_4", "test_deeper_5", "test_deeper_6", "test_deeper_7", "test_kerlan",
	"test_montmartre_1925_map", "test_satie_1925", "test_life_places", "test_life_places_3", "test_life_places_4",
	"test_life_places_5", "test_skill_gates", "test_skill_unlocks", "test_learning_mood", "test_friendship_gates",
	"test_promotion_skills", "test_skill_book", "test_mentors", "test_later_chapters_day194", "test_kiki_1947",
	"test_dali_1971", "test_life_places_6", "test_life_places_7", "test_gallery", "test_street_life",
	"test_vignettes", "test_own_scenes", "test_own_life_depth", "test_routines", "test_cafe_job",
	"test_close_lines", "test_lines_by_era", "test_shadows", "test_keepsakes", "test_posters", "test_birthdays",
	"test_overheard", "test_winter_scarves", "test_favours", "test_night_shutters", "test_sunday_closing",
	"test_rain_hurry", "test_halles_dawn", "test_gossip_about_you", "test_children", "test_timelines",
	"test_terrace_drinks", "test_pets", "test_android_input", "test_ground_picture", "test_textures_are_shared",
	"test_day_238_fixes", "test_travel_places", "test_resume_file", "test_any_screen_shape", "test_touch_buttons",
	"test_sandwich_men", "test_reveillon", "test_bouquinistes_shut", "test_met_anniversaries", "test_world_soak",
	"test_river_mist", "test_barrel_organ", "test_errands_on_hud", "test_gift_likes", "test_gifts",
	"test_places_known", "test_postman", "test_diary_by_day", "test_lamp_moths", "test_vendanges",
	"test_autumn_festivals", "test_regulars", "test_chimney_smoke", "test_sunday_promenade", "test_first_met",
	"test_anglers", "test_lamp_colours", "test_evening_couples", "test_autobus", "test_weather_talk",
	"test_morning_sweepers", "test_parasols", "test_washing", "test_invitations", "test_era_fashion",
	"test_church_bells", "test_summer_boaters", "test_papers_about_you", "test_dreams", "test_season_light",
	"test_friend_greetings", "test_footprints", "test_activity_anim", "test_press", "test_seasonal_market",
	"test_letters", "test_era_looks", "test_festivals", "test_demons", "test_playthroughs",
]

var passed := 0
var failed := 0
var failures: Array = []


func _ready() -> void:
	print("=== A Portable Banquet test suite ===")
	# Day 206: unlocks and Gallery scores go to test files, never the player's own.
	SaveLoad.unlock_path = "user://unlocks_test.json"
	load("res://scripts/systems/gallery.gd").record_path = "user://gallery_test.json"
	for p in [SaveLoad.unlock_path, "user://gallery_test.json"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	# Day 248: one at a time, with a frame in between, so that what a test closed is really gone. Before,
	# every screen and map of the whole run stayed connected to the events until the very end, and
	# each new day was announced to all of them: twenty minutes for what takes a few.
	Game.set_process(false)   # and no time passes in between
	var took: Array = []
	for t in TESTS:
		var from := Time.get_ticks_msec()
		call(t)
		took.append([Time.get_ticks_msec() - from, t])
		for left in get_children():   # and what it forgot to close: two maps cost two and a half minutes
			left.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	Game.set_process(true)
	for s in load("res://tests/quick_runner.gd").suites():   # day 240: the newer suites, a file each
		var from := Time.get_ticks_msec()
		await load("res://tests/suites/%s.gd" % s).new().run(self)
		took.append([Time.get_ticks_msec() - from, "suite " + s])
	took.sort_custom(func(x, y): return x[0] > y[0])
	print("SLOWEST " + ", ".join(PackedStringArray(took.slice(0, 12).map(func(x): return "%s %.1fs" % [x[1], x[0] / 1000.0]))))
	var summary := "=== %d passed, %d failed ===" % [passed, failed]
	print(summary)
	# Also write a report file next to the project (gitignored) for tools that can't see the console.
	var f := FileAccess.open("res://test_output.txt", FileAccess.WRITE)
	if f != null:
		f.store_string(summary + "\n" + "\n".join(PackedStringArray(failures)) + "\n")
		f.close()
	get_tree().quit(1 if failed > 0 else 0)


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL: " + label)
		push_error("FAIL: " + label)
		print("FAIL: " + label)


func test_data_loaded() -> void:
	check(Data.load_errors.is_empty(), "data loads without errors " + str(Data.load_errors))
	check(Data.eras.size() == 7, "seven eras")
	check(Data.careers.size() == 6, "six careers")
	check(Data.plots.size() >= 10, "ten plots")
	check(Data.npcs_in_era("1925").size() > 5, "1925 has NPCs")


func test_leveling_curve() -> void:
	check(Leveling.level_for_xp(0) == 1, "xp 0 is level 1")
	check(Leveling.level_for_xp(Leveling.xp_for_level(5)) == 5, "threshold lands on level 5")
	check(Leveling.level_for_xp(999999) == 10, "level caps at 10")
	for l in range(1, 10):
		check(Leveling.xp_for_level(l + 1) > Leveling.xp_for_level(l), "curve increases at %d" % l)


func test_every_character_starts() -> void:
	for id in Data.character_order:
		Game.new_game(id, {"name": "Test", "career": "poet", "era": "1872"} if id == "custom" else {})
		check(Game.running, "%s starts running" % id)
		check(Data.careers.has(Game.career_id), "%s has a valid career" % id)
		check(Data.eras.has(Game.era_id), "%s has a valid era" % id)
		check(not Game.plot_state.is_empty(), "%s has active plots" % id)
		var own := false
		for pid in Game.plot_state:
			if Data.plots[pid].get("character", "") == id:
				own = true
		check(own or id == "custom", "%s has their own story" % id)
	Game.ui_lock = 0


func test_needs_and_time() -> void:
	Game.new_game("rimbaud")
	var hunger_before: float = Game.needs["hunger"]
	Game.advance_time(120)
	check(Game.needs["hunger"] < hunger_before, "hunger decays over time")
	check(Game.minute == 11 * 60, "clock advanced two hours")
	var day_before := Game.day
	Game.advance_time(24 * 60)
	check(Game.day >= day_before + 1, "day rolls over")
	for k in Game.NEED_KEYS:
		check(Game.needs[k] >= 0.0 and Game.needs[k] <= 100.0, "need %s stays in range" % k)


func test_every_career_action() -> void:
	for cid in Data.career_order:
		Game.new_game("custom", {"name": "Tester", "career": cid, "era": "1874"})
		Game.money = 5000.0
		Game.career_rank = 10
		Game.stock = 20
		for i in 8:
			Game.chapters.append(50.0)
		for loc in Data.location_order:
			for a in Careers.actions_at(loc):
				if a.get("special", "") in ["travel", "sleep", "sleep_rough"]:
					continue
				for k in Game.NEED_KEYS:
					Game.needs[k] = 90.0
				Game.minute = 9 * 60
				var before_xp := Game.count("action:" + a["id"])
				Game.do_action(a)
				var blocked := Careers.action_blocker(a) != "" and Game.count("action:" + a["id"]) == before_xp
				check(Game.count("action:" + a["id"]) > before_xp or blocked, "%s can perform %s at %s" % [cid, a["id"], loc])
	Game.ui_lock = 0


func test_economy_sell_and_rent() -> void:
	Game.new_game("custom", {"name": "Seller", "career": "painter", "era": "1872"})
	var w := Economy.create_work("painting", "painting", 30.0)
	check(Game.works.size() == 1, "work created")
	check(w["quality"] >= 1 and w["quality"] <= 100, "quality in range")
	var money_before := Game.money
	var idx: int = Economy.sellable_here("gallery")[0]
	Economy.sell_work(idx, "gallery")
	check(Game.works.is_empty(), "work sold")
	check(Game.money > money_before, "selling earns money")
	Game.money = 0.0
	Game.home_level = 1
	Game.rent_arrears = 1
	Game.day = 7
	Economy.daily_upkeep()
	Game.day = 8
	Economy.daily_upkeep()
	check(Game.home_level == 0, "two missed rents evict")


func test_plot_engine() -> void:
	Game.new_game("rimbaud")
	var step := Plots.current_step("rimbaud")
	check(step.get("id", "") == "arrive", "rimbaud starts at arrival")
	Game.talk_to("verlaine")
	check(Plots.current_step("rimbaud").get("id", "") == "boat", "talking to Verlaine advances the story")
	var acts := Careers.actions_at("cafe")
	var found := false
	for a in acts:
		if a["id"] == "rb_bateau":
			found = true
			Game.do_action(a)
	check(found, "story action appears at the café")
	check(Plots.current_step("rimbaud").get("id", "") == "zutistes", "story action advances the story")
	Game.ui_lock = 0


func test_lost_hours_complete() -> void:
	Game.new_game("custom", {"name": "Walker", "career": "painter", "era": "1887"})
	var steps: Array = Data.plots["lost_hours"]["steps"]
	# Force each step's conditions by satisfying counters directly.
	for i in steps.size():
		var st: Dictionary = Game.plot_state["lost_hours"]
		var step: Dictionary = steps[int(st["step"])]
		for c in step.get("conditions", []):
			_force(c)
		Plots.check()
	check(Game.plot_state["lost_hours"].get("done", false), "Lost Hours can be completed")
	check(Game.has_flag("clock_unlocked"), "clock unlocked by the story")
	Game.ui_lock = 0


func _force(c: Dictionary) -> void:
	match c.get("type", ""):
		"counter":
			Game.bump(c["key"], int(c.get("delta", 1)))
		"rel":
			Game.relationships[c["npc"]] = int(c["value"])
		"rep":
			Game.reputation = float(c["value"])
		"any":
			_force(c["of"][0])
		"flag":
			Game.set_flag(c["flag"])
		"rank":
			Game.career_rank = maxi(Game.career_rank, int(c["rank"]))
		"home":
			Game.home_level = maxi(Game.home_level, int(c["level"]))
		"skill":   # day 182
			Game.skills_xp[c["skill"]] = maxi(int(Game.skills_xp.get(c["skill"], 0)), Leveling.xp_for_level(int(c["level"])))


func test_travel_and_bard_evolution() -> void:
	Game.new_game("custom", {"name": "Singer", "career": "bard", "era": "1872"})
	check(Careers.display_name() == "Bard", "bard in 1872")
	Game.travel_to_era("1925")
	check(Game.era_id == "1925", "travel changes era")
	check(Careers.display_name() == "Musician", "bard becomes musician in 1925")
	Game.ui_lock = 0


func test_save_roundtrip() -> void:
	Game.new_game("monet")
	Game.money = 123.0
	Game.bump("test_counter", 7)
	var d := SaveLoad.to_dict()
	var text := JSON.stringify(d)
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(text))
	check(Game.character_id == "monet", "save restores character")
	check(is_equal_approx(Game.money, 123.0), "save restores money")
	check(Game.count("test_counter") == 7, "save restores counters")
	check(not Plots.current_step("monet").is_empty(), "save restores plot state")
	Game.ui_lock = 0
	Game.running = false


func test_schedules_and_routes() -> void:
	for id in Data.npcs:
		var n: Dictionary = Data.npcs[id]
		check(Data.schedules.has(n.get("schedule", "")), "%s has a known routine" % id)
		var present := 0
		for h in 24:
			var at := Schedules.location_at(n, h)
			check(at == "off" or Data.locations.has(at), "%s at %dh is somewhere real (%s)" % [id, h, at])
			if at != "off":
				present += 1
		check(present >= 8, "%s is out at least 8 hours a day" % id)
	check(Schedules.location_at(Data.npcs["ondine"], 3) == "horloge", "Ondine never leaves her café")
	check(Schedules.location_at(Data.npcs["lautrec"], 1) == "cabaret", "Lautrec is at the cabaret after midnight")
	check(Schedules.location_at(Data.npcs["lautrec"], 9) == "off", "Lautrec sleeps in the morning")
	# Every location can be reached from every other by walking.
	Game.new_game("custom", {"name": "Router", "career": "poet", "era": "1887"})
	var world = WorldScript.new()
	add_child(world)
	for a in world.spots:
		for b in world.spots:
			var from: Vector2i = world.spot_for("x", a)
			var to: Vector2i = world.spot_for("x", b)
			var route: Array = world.find_path(from, to)
			var ok: bool = from == to or (not route.is_empty() and route[route.size() - 1] == to)
			for t in route:
				if world.is_solid_tile(t):
					ok = false
			check(ok, "route %s -> %s is walkable" % [a, b])
	# Routines move people when the hour changes.
	Game.minute = 12 * 60 + 30
	Events.time_changed.emit()
	var moved := 0
	for n in world.npc_nodes:
		if n.loc_id == Schedules.location_at(Data.npcs[n.npc_id], 12):
			moved += 1
	check(moved == world.npc_nodes.size(), "every NPC follows its routine at noon")
	world.queue_free()
	Game.ui_lock = 0
	Game.running = false


func test_audio() -> void:
	for era in Audio.THEMES:
		var buf: PackedFloat32Array = Audio.compose_theme(era)
		check(buf.size() > Audio.RATE * 3, "%s theme is longer than 3 s" % era)
		var peak := 0.0
		var bad := false
		for v in buf:
			if is_nan(v):
				bad = true
			peak = maxf(peak, absf(v))
		check(not bad and peak > 0.1 and peak <= 1.0, "%s theme is audible and not clipped (peak %.2f)" % [era, peak])
		var wav: AudioStreamWAV = Audio.to_wav(buf, true)
		check(wav.loop_mode == AudioStreamWAV.LOOP_FORWARD and wav.data.size() == buf.size() * 2, "%s theme loops" % era)
	for s in ["click", "coin", "page", "levelup"]:
		check(Audio.make_sfx(s).size() > 100, "sound effect %s exists" % s)
	check(Audio.ambience(1.0).size() == Audio.RATE, "ambience has the right length")
	# Day 26: themes are composed on a worker thread and picked up by poll_tasks().
	Audio.request_theme("1971")
	for i in 200:
		Audio.poll_tasks()
		if Audio._music_cache.has("1971"):
			break
		OS.delay_msec(20)
	check(Audio._music_cache.has("1971"), "the 1971 theme is composed in the background")


## Day 23 balance targets (see docs/BALANCE.md): early wages are modest next to rent.
func test_balance() -> void:
	Game.new_game("custom", {"name": "Wage", "career": "poet", "era": "1872"})
	for k in Game.NEED_KEYS:
		Game.needs[k] = 80.0
	var before := Game.money
	var recite: Dictionary = {}
	for a in Careers.actions_at("cafe"):
		if a["id"] == "recite":
			recite = a
	Game.do_action(recite)
	var earned := Game.money - before
	check(earned > 0.3 and earned < 6.0, "a new poet's recital earns a few francs (%.1f)" % earned)
	check(Leveling.xp_for_level(10) == 3700, "level 10 needs 3700 XP")
	check(Careers.rank_threshold("painter", 10) == 8500, "rank 10 needs 8500 career XP")
	Game.ui_lock = 0
	Game.running = false


func test_furniture() -> void:
	Game.new_game("custom", {"name": "Nester", "career": "painter", "era": "1872"})
	Game.money = 500.0
	check(Data.furniture.size() == 6, "six furniture items")
	var q_before := Economy.sleep_quality()
	var buys := []
	for a in Careers.actions_at("home"):
		if a.get("special", "") == "buy_furniture":
			buys.append(a)
	check(buys.size() == 6, "all furniture is for sale at home")
	for a in buys:
		if a["item"] == "bed" or a["item"] == "easel":
			Game.do_action(a)
	check(Game.furniture.has("bed") and Game.furniture.has("easel"), "bought a bed and an easel")
	check(Economy.sleep_quality() > q_before, "a feather bed improves sleep")
	check(Economy.furniture_quality_bonus("painting") == 6.0, "an easel improves paintings")
	var third: Dictionary = {}
	for a in Careers.actions_at("home"):
		if a.get("item", "") == "piano":
			third = a
	check(Careers.action_blocker(third).begins_with("No room"), "a garret holds only two pieces")
	Game.home_level = 2
	check(Careers.action_blocker(third) == "", "a bigger flat has room for more")
	Game.home_level = 0
	check(Economy.furniture_quality_bonus("painting") == 0.0, "furniture does nothing while homeless")
	Game.home_level = 1
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Game.furniture.size() == 2, "furniture survives save and load")
	Game.ui_lock = 0
	Game.running = false


func test_weather() -> void:
	Game.new_game("custom", {"name": "Umbrella", "career": "painter", "era": "1874"})
	check(Weather.season() == "Spring", "the game starts in spring")
	Game.day = 15
	check(Weather.season() == "Summer", "day 15 is summer")
	Game.day = 43
	check(Weather.season() == "Winter", "day 43 is winter")
	for i in 50:
		Weather.roll_daily()
		check(Data.weather["seasons"]["Winter"].has(Game.weather), "winter weather is a winter type (%s)" % Game.weather)
	Game.day = 1
	Game.money = 100.0  # fifty winter days of heating above emptied the purse
	Game.weather = "rain"
	var plein: Dictionary = {}
	for a in Careers.actions_at("park"):
		if a["id"] == "plein_air":
			plein = a
	check(not plein.is_empty(), "plein air is offered in the park (career %s)" % Game.career_id)
	check(Careers.action_blocker(plein).begins_with("Too wet"), "rain stops plein-air painting (got '%s', ₣%d)" % [Careers.action_blocker(plein), int(Game.money)])
	var studio: Dictionary = {}
	for a in Careers.actions_at("studio"):
		if a["id"] == "paint_canvas":
			studio = a
	check(not Careers.action_blocker(studio).begins_with("Too wet"), "rain doesn't stop studio painting")
	Game.weather = "fog"
	var insp: float = Game.needs["inspiration"]
	Weather.apply_hourly(2.0)
	check(Game.needs["inspiration"] > insp, "fog is inspiring")
	Game.weather = "clear"
	check(Careers.action_blocker(plein) == "" or not Careers.action_blocker(plein).begins_with("Too wet"), "clear skies allow plein air")
	var pal := Weather.seasonal_palette({"grass": "#000000"})
	Game.day = 30
	check(Weather.seasonal_palette({"grass": "#000000"})["grass"] == "#8a7a3a", "autumn turns the grass")
	Game.weather = "snow"
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Game.weather == "snow", "weather survives save and load")
	# Day 31: era climates shift the odds.
	Game.day = 1
	Game.era_id = "1872"
	var fog1872: float = Weather.climate_weights().get("fog", 0.0)
	Game.era_id = "1925"
	var fog1925: float = Weather.climate_weights().get("fog", 0.0)
	check(fog1872 > fog1925, "1872 is foggier than 1925")
	Game.day = 15
	check(Weather.climate_weights().get("heat", 0.0) > 2.0, "1925 summers are hot")
	Game.ui_lock = 0
	Game.running = false


func test_relationships() -> void:
	Game.new_game("custom", {"name": "Heart", "career": "poet", "era": "1887"})
	# Romance is only offered with fictional adults, never with historical figures.
	for id in Data.npcs:
		var n: Dictionary = Data.npcs[id]
		if n.get("romance", false):
			check(not n.get("historical", false), "%s: romance only with fictional characters" % id)
	var opts := Relationships.options("van_gogh")
	var kinds := []
	for o in opts:
		kinds.append(o[0])
	check(not kinds.has("flirt"), "no flirting with Van Gogh")
	check(kinds.has("argue"), "you can argue art with Van Gogh")
	Relationships.act("argue", "van_gogh")
	check(Relationships.rivalry("van_gogh") == 15, "arguing starts a rivalry")
	check(Relationships.rivalry_bonus() > 0.0, "a rivalry sharpens your work")
	# Flirting is gated by friendship.
	var first := Relationships.options("lucien")
	check(first.size() > 0 and first[0][0] == "flirt" and first[0][2] == false, "flirting needs friendship first")
	Game.relationships["lucien"] = 40
	Game.romance["lucien"] = 75
	var tries := 0
	while Game.partner == "" and tries < 20:
		Relationships.act("declare", "lucien")
		Game.romance["lucien"] = 75
		tries += 1
	check(Game.partner == "lucien", "a declaration eventually succeeds")
	Game.needs["inspiration"] = 10.0
	Relationships.daily()
	check(Game.needs["inspiration"] > 10.0, "a partner is a muse")
	Game.day += 10
	Relationships.daily()
	check(Game.partner == "", "a neglected partner drifts away")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Relationships.rivalry("van_gogh") > 0, "rivalries survive save and load")
	Game.ui_lock = 0
	Game.running = false


func test_custom_story() -> void:
	for career in Data.career_order:
		Game.new_game("custom", {"name": "Nobody", "career": career, "era": "1925"})
		check(Game.plot_state.has("custom_bohemian"), "%s: the custom bohemian has their own story" % career)
		check(not Plots.current_step("custom_bohemian").is_empty(), "%s: the story has a first step" % career)
		var steps: Array = Data.plots["custom_bohemian"]["steps"]
		for i in steps.size():
			var st: Dictionary = Game.plot_state["custom_bohemian"]
			if st.get("done", false):
				break
			for c in steps[int(st["step"])].get("conditions", []):
				_force(c)
			Plots.check()
		check(Game.plot_state["custom_bohemian"].get("done", false), "%s: A Name of Your Own can be completed" % career)
	var last: Dictionary = Data.plots["custom_bohemian"]["steps"][-1]
	Game.career_id = "vendor"
	check(Plots.text(last, "outro").contains("dealer"), "the ending changes with your calling")
	Game.new_game("rimbaud")
	check(not Game.plot_state.has("custom_bohemian"), "historical characters don't get the custom story")
	Game.ui_lock = 0
	Game.running = false


## Day 30: the balance bot from tools/balance_sim.py, run against the real game systems.
## Each career lives 14 days in 1872; nobody may be evicted, go broke for good, or get rich absurdly fast.
func test_engine_balance() -> void:
	for career in Data.career_order:
		Game.new_game("custom", {"name": "Bot", "career": career, "era": "1872"})
		var start_money := Game.money
		while Game.day <= 14:
			_bot_day()
		var label := "%s after 14 days: ₣%d, rank %d" % [career, int(Game.money), Game.career_rank]
		print("  balance: " + label)
		check(Game.count("evicted") == 0, label + " — never evicted (evicted %d times, home %d, %d works unsold)" % [Game.count("evicted"), Game.home_level, Game.works.size()])
		check(Game.career_rank >= 2, label + " — made progress")
		check(Game.money < start_money + 2500.0, label + " — not absurdly rich")
		check(Game.count("hospital") == 0, label + " — stayed healthy")
	Game.ui_lock = 0
	Game.running = false


func _find(loc: String, id: String) -> Dictionary:
	for a in Careers.actions_at(loc):
		if a["id"] == id:
			return a
	return {}


func _bot_day() -> void:
	var guard := 0
	while Game.minute >= 7 * 60 and Game.minute < 23 * 60 and guard < 40:
		guard += 1
		if Game.needs["hunger"] < 45.0:
			var food := _find("market", "street_food")
			Game.do_action(food if Careers.action_blocker(food) == "" else _find("market", "haul"))
			continue
		if Game.needs["inspiration"] < 25.0:
			Game.do_action(_find("quay", "river"))
			continue
		if Game.needs["social"] < 25.0:
			Game.do_action(_find("cafe", "regulars"))
			continue
		if Game.needs["energy"] < 20.0:
			break
		for loc in ["gallery", "bookshop", "cabaret", "cafe", "market"]:
			var idx := Economy.sellable_here(loc)
			if not idx.is_empty():
				Economy.sell_work(idx[0], loc)
				break
		var best := _bot_career_action()
		Game.do_action(best if not best.is_empty() else _find("market", "haul"))
	# Sleep at home (or rough, if evicted).
	if Game.home_level > 0:
		Game.do_action(_find("home", "sleep"))
	else:
		Game.do_action(_find("park", "sleep_rough"))
	if Game.minute < 7 * 60 or Game.minute >= 23 * 60:
		Game.advance_time(60)


func _bot_career_action() -> Dictionary:
	var options := []
	for loc in Data.location_order:
		for a in Careers.actions_at(loc):
			if not a.has("career") or Careers.action_blocker(a) != "":
				continue
			# Patrons spend only from a comfortable balance.
			if Game.career_id == "patron" and Careers.cost_of(a) > 0.0 and Game.money - Careers.cost_of(a) < 150.0:
				continue
			options.append(a)
	if options.is_empty():
		return {}
	for a in options:
		if a.get("special", "") == "finish_novel":
			return a
		if Game.career_id == "vendor" and Game.stock == 0 and a.get("special", "") == "buy_stock":
			return a
	var inspired: bool = Game.needs["inspiration"] >= 30.0
	var pool := []
	for a in options:
		var makes: bool = a.has("produce") or a.get("special", "") == "write_chapter"
		if makes == inspired:
			pool.append(a)
	if pool.is_empty():
		pool = options
	var best: Dictionary = pool[0]
	for a in pool:
		if int(a.get("career_xp", 0)) > int(best.get("career_xp", 0)):
			best = a
	return best


func test_market() -> void:
	Game.new_game("custom", {"name": "Seller", "career": "painter", "era": "1874"})
	var w1 := Economy.create_work("painting", "painting", 30.0)
	var p1 := Economy.sell_price(w1, "gallery")
	for i in 8:
		Economy.create_work("painting", "painting", 30.0)
		Economy.sell_work(Game.works.size() - 1, "gallery")
	check(Economy.demand("painting") < 0.8, "selling many paintings saturates the market")
	check(Economy.sell_price(w1, "gallery") < p1, "a saturated market pays less")
	seed(31)
	for i in 20:
		Economy._market_day()
	check(Economy.demand("painting") > 0.8, "demand recovers over time")
	check(Economy.demand_word("poem") != "", "demand has a word")
	Game.market["song"] = 0.1
	Economy._shift_demand("song", 0.0)
	check(Economy.demand("song") >= Economy.DEMAND_MIN, "demand never falls below the floor")
	Game.ui_lock = 0
	Game.running = false


func test_story_choices() -> void:
	Game.new_game("monet")
	var steps: Array = Data.plots["monet"]["steps"]
	# Walk to the choice step.
	var guard := 0
	while Plots.current_step("monet").get("id", "") != "offer" and guard < 10:
		guard += 1
		for c in Plots.current_step("monet").get("conditions", []):
			_force(c)
		Plots.check()
	check(Plots.current_step("monet").get("id", "") == "offer", "Monet reaches Durand-Ruel's offer")
	check(Plots.pending_choices().size() == 1, "the offer is a pending decision")
	var money := Game.money
	var outcome := Plots.choose("monet", "offer", "sell_cheap")
	check(outcome.contains("twelve canvases"), "the choice tells its outcome")
	check(Game.money > money, "selling cheap brings money")
	check(Game.has_flag("monet:sell_cheap"), "the choice is remembered")
	check(Plots.current_step("monet").get("id", "") == "debts", "the story moves on after choosing")
	check(Plots.pending_choices().size() == 1, "the debts bring the next decision (day 161)")
	# Every choice step in every story is well formed.
	for pid in Data.plots:
		for st in Data.plots[pid]["steps"]:
			if st.has("choices"):
				check(st["choices"].size() >= 2, "%s/%s offers a real choice" % [pid, st["id"]])
	Game.ui_lock = 0
	Game.running = false


func test_settings_and_input() -> void:
	for bus in ["Music", "SFX", "Ambience"]:
		check(AudioServer.get_bus_index(bus) >= 0, "audio bus %s exists" % bus)
	check(Audio.music_player.bus == "Music", "music plays on the Music bus")
	var has_pad := false
	for ev in InputMap.action_get_events("interact"):
		if ev is InputEventJoypadButton:
			has_pad = true
	check(has_pad, "a gamepad button can interact")
	check(InputMap.has_action("settings"), "Start opens settings")
	var SettingsScript = load("res://scripts/ui/settings_menu.gd")
	var sm = SettingsScript.new()
	add_child(sm)
	sm.set_value("Music", 0.5)
	check(absf(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))) - 0.5) < 0.01, "the music slider sets the bus volume")
	var cfg := ConfigFile.new()
	check(cfg.load("user://settings.cfg") == OK and absf(float(cfg.get_value("settings", "Music", 0.0)) - 0.5) < 0.01, "settings are saved")
	sm.set_value("Music", 0.8)
	sm.close_modal()
	sm.queue_free()
	Game.ui_lock = 0


## Day 36: memoirs record lifetime milestones once, survive saving, and don't fire at birth.
func test_memoirs() -> void:
	check(Data.memoirs.size() >= 20, "at least 20 memoirs are defined (%d)" % Data.memoirs.size())
	Game.new_game("custom", {"name": "Diarist", "career": "painter", "era": "1872"})
	check(Game.memoirs.is_empty(), "a new bohemian starts with blank memoirs")
	Economy.create_work("painting", "painting", 40.0)
	Game.check_progress()
	check(Game.memoirs.has("first_work"), "the first work is remembered")
	Economy.sell_work(Game.works.size() - 1, "gallery")
	Game.check_progress()
	check(Game.memoirs.has("first_sale"), "the first sale is remembered")
	check(int(Game.memoirs["first_sale"]["day"]) == Game.day, "a memoir records the day")
	var before := Game.memoirs.size()
	Game.check_progress()
	Memoirs.record("first_sale")
	check(Game.memoirs.size() == before, "a memoir is written only once")
	Game.bump("visit_era:1872")
	Game.bump("visit_era:1874")
	Game.bump("visit_era:1887")
	Game.bump("visit_era:1925")
	Game.bump("visit_era:1929")
	Game.bump("visit_era:1947")
	Game.check_progress()
	check(not Game.memoirs.has("all_eras"), "'all' needs every part (no 1971 yet)")
	Game.bump("visit_era:1971")
	Game.check_progress()
	check(Game.memoirs.has("all_eras"), "visiting every era is remembered")
	check(Memoirs.journal_text().contains("Paid for my art"), "the journal shows written memoirs")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Game.memoirs.has("first_sale") and int(Game.memoirs["first_sale"]["day"]) == int(d["memoirs"]["first_sale"]["day"]), "memoirs survive save and load")
	Game.new_game("stein")
	check(Game.memoirs.has("rank_5") and int(Game.memoirs["rank_5"]["day"]) == 0, "Stein's rank is written in as before Paris")
	check(Memoirs.journal_text().contains("from before"), "the journal marks what was there on the first morning")
	for m in Data.memoirs:
		Plots.cond_met(m["when"])
	check(Plots.cond_met({"type": "all", "of": []}), "an empty 'all' is true")
	check(not Plots.cond_met({"type": "any", "of": []}), "an empty 'any' is false")
	Game.ui_lock = 0
	Game.running = false


## Day 37: juried exhibitions — submission window, jury verdicts, medals, refusals, saving.
func test_exhibitions() -> void:
	for era in Data.era_order:
		Game.era_id = era
		check(not Exhibitions.in_era().is_empty(), "%s has an exhibition" % era)
	Game.new_game("custom", {"name": "Exhibitor", "career": "painter", "era": "1872"})
	Game.money = 500.0
	var salon := Exhibitions.find("salon_1872")
	Game.day = Exhibitions.next_judge_day(salon) - 2
	check(Exhibitions.window_open(salon), "submissions open two days before judging")
	var act := {}
	for a in Careers.actions_at("gallery"):
		if a["id"] == "enter_salon_1872":
			act = a
	check(not act.is_empty(), "the gallery offers the Salon while submissions are open")
	check(Careers.action_blocker(act).begins_with("Needs an unsold"), "you need a painting to submit")
	Economy.create_work("painting", "painting", 40.0)
	Game.works[-1]["quality"] = 95
	Economy.create_work("painting", "painting", 40.0)
	Game.works[-1]["quality"] = 20
	check(Careers.action_blocker(act) == "", "a painting makes you eligible")
	Game.do_action(act)
	check(Game.exhibitions.has("salon_1872"), "the entry is recorded")
	check(Game.works.size() == 1 and int(Game.works[0]["quality"]) == 20, "your best painting goes to the jury")
	check(Careers.action_blocker(act) == "Already submitted", "one entry per show")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Game.exhibitions.has("salon_1872"), "a pending entry survives save and load")
	Game.reputation = 50.0
	var rep_before := Game.reputation
	Game.day = int(Game.exhibitions["salon_1872"]["judge_day"])
	Exhibitions.judge_day()
	check(Game.exhibitions.is_empty(), "the jury sits on judging day")
	check(Game.count("exhibit_accepted") == 1, "a fine painting is accepted")
	check(Game.count("exhibit_medal") == 1, "an outstanding one wins a medal")
	check(Game.count("earned_prize") > 0, "prize money is counted")
	check(Game.reputation > rep_before, "acceptance brings fame")
	# A weak painting is refused and comes back.
	Game.reputation = 0.0
	Game.day = Exhibitions.next_judge_day(salon) - 1
	Game.works.clear()
	Economy.create_work("painting", "painting", 40.0)
	Game.works[-1]["quality"] = 1
	Exhibitions.enter("salon_1872")
	Game.day += 1
	Exhibitions.judge_day()
	check(Game.count("exhibit_refused") == 1, "a weak painting is refused")
	check(Game.works.size() == 1, "a refused work is returned")
	Game.check_progress()
	check(Game.memoirs.has("hung") and Game.memoirs.has("medal") and Game.memoirs.has("refused"), "exhibitions write memoirs")
	# The Indépendants have no jury: everything hangs.
	Game.era_id = "1887"
	var ind := Exhibitions.find("independants_1887")
	Game.day = Exhibitions.next_judge_day(ind) - 1
	Game.works[0]["quality"] = 1
	Exhibitions.enter("independants_1887")
	Game.day += 1
	Exhibitions.judge_day()
	check(Game.count("exhibit_accepted") == 2, "the Indépendants hang everything")
	check(Game.count("exhibit_medal") == 1, "and give no medals")
	Game.era_id = "1872"
	Game.day = Exhibitions.next_judge_day(salon)
	check(not Exhibitions.window_open(salon) or Exhibitions.next_judge_day(salon) - Game.day <= Exhibitions.WINDOW, "the window follows the cycle")
	check(not Exhibitions.journal_lines().is_empty(), "the journal lists this era's shows")
	check(Exhibitions.journal_lines()[0].begins_with("The Salon de Paris"), "show names keep their own capitals")
	Game.ui_lock = 0
	Game.running = false


## Day 38: commissions — offers, delivery at the café, deadlines, saving.
func test_commissions() -> void:
	for career in ["painter", "poet", "bard", "writer"]:
		Game.new_game("custom", {"name": "Hire", "career": career, "era": "1874"})
		check(Commissions.work_type() != "", "%s can be commissioned" % career)
		var c := Commissions.offer()
		check(not c.is_empty() and c["type"] == Commissions.work_type(), "%s gets requests for their own kind of work" % career)
	Game.new_game("custom", {"name": "Trader", "career": "vendor", "era": "1874"})
	check(Commissions.work_type() == "", "vendors aren't commissioned")
	check(Commissions.offer().is_empty(), "so nobody asks them")
	Game.new_game("custom", {"name": "Hire", "career": "painter", "era": "1887"})
	var c := Commissions.offer()
	var npc: String = c["npc"]
	var rel_before := Game.relationship(npc)
	var act := {}
	for a in Careers.actions_at("cafe"):
		if a["id"] == "deliver_" + c["id"]:
			act = a
	check(not act.is_empty(), "the café offers the delivery")
	check(Careers.action_blocker(act).begins_with("Needs an unsold"), "you need a good enough painting")
	Economy.create_work("painting", "painting", 30.0)
	Game.works[-1]["quality"] = int(c["min_q"]) - 1
	check(Careers.action_blocker(act) != "", "a painting below the bar won't do")
	Economy.create_work("painting", "painting", 30.0)
	Game.works[-1]["quality"] = 99
	Economy.create_work("painting", "painting", 30.0)
	Game.works[-1]["quality"] = int(c["min_q"]) + 1
	var money_before := Game.money
	Game.do_action(act)
	check(Game.commissions.is_empty(), "the commission is fulfilled")
	check(Game.money > money_before, "and paid")
	check(Game.relationship(npc) >= rel_before + 10, "and the client likes you more")
	var kept := []
	for w in Game.works:
		kept.append(int(w["quality"]))
	check(kept.has(99), "your best painting is kept for the exhibitions")
	check(Game.memoirs.has("commissioned"), "the first commission is a memoir")
	check(Game.count("earned_commission") > 0, "commission fees are counted")
	# Deadlines.
	var late := Commissions.offer()
	var late_npc: String = late["npc"]
	var r := Game.relationship(late_npc)
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Game.commissions.size() == 1, "an open commission survives save and load")
	Game.day = int(Game.commissions[0]["due"]) + 1
	Commissions.daily()
	check(Commissions.find(late["id"]).is_empty(), "a missed deadline ends the request")
	check(Game.relationship(late_npc) < r, "and costs the friendship")
	for i in 10:
		Commissions.offer()
	var askers := {}
	for oc in Game.commissions:
		askers[oc["npc"]] = true
	check(askers.size() == Game.commissions.size(), "nobody has two open requests at once")
	Game.commissions.clear()
	Game.commissions.append({"id": "x", "npc": late_npc, "type": "painting", "min_q": 10, "fee": 5.0, "due": Game.day + 3, "what": "a test"})
	Game.commissions.append({"id": "y", "npc": npc, "type": "painting", "min_q": 10, "fee": 5.0, "due": Game.day + 3, "what": "a test"})
	seed(2)
	for i in 30:
		Commissions.daily()
	check(Game.commissions.size() <= int(Data.commissions["max_open"]), "no more than %d open at once" % int(Data.commissions["max_open"]))
	check(not Commissions.journal_lines().is_empty(), "the journal lists open commissions")
	Game.ui_lock = 0
	Game.running = false


## Day 39: the first-day guide shows each tip once, spaced out, and can be switched off.
func test_guide() -> void:
	Game.hints_enabled = true
	Game.new_game("custom", {"name": "Newcomer", "career": "poet", "era": "1872"})
	Game.check_progress()
	check(Game.hints_seen.has("welcome"), "a newcomer is welcomed")
	Game.needs["hunger"] = 10.0
	Game.check_progress()
	check(not Game.hints_seen.has("hungry"), "tips are spaced out")
	Game.last_hint_at = -1
	Game.check_progress()
	check(Game.hints_seen.has("hungry"), "hunger brings the food tip")
	var seen := Game.hints_seen.size()
	Game.hints_enabled = false
	Game.last_hint_at = -1
	Game.needs["energy"] = 5.0
	Game.check_progress()
	check(Game.hints_seen.size() == seen, "no tips when hints are off")
	Game.hints_enabled = true
	Game.last_hint_at = -1
	Game.check_progress()
	check(Game.hints_seen.has("tired"), "tips resume when switched back on")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Game.hints_seen.has("tired"), "seen tips survive save and load")
	Game.running = true
	for i in 40:
		Game.last_hint_at = -1
		Game.day += 1
		Game.check_progress()
	check(not Game.hints_seen.has("evicted"), "situational tips wait for their situation")
	check(Game.hints_seen.has("journal") and Game.hints_seen.has("rent"), "timed tips appear in the first days")
	check(Plots.cond_met({"type": "need_below", "need": "energy", "value": 101}), "need_below compares needs")
	Game.ui_lock = 0
	Game.running = false


## Day 42: reviews after exhibitions move demand; a refusal can become a succès de scandale.
func test_critics() -> void:
	Game.new_game("custom", {"name": "Reviewed", "career": "painter", "era": "1874"})
	var base := Economy.demand("painting")
	var t := Critics.review("painting", "medal", 0.9)
	check(Economy.demand("painting") > base, "a rave raises demand")
	check(t.contains("Louis Leroy") and t.contains("Le Charivari"), "1874's critic is Leroy in Le Charivari")
	Game.market["painting"] = 1.0
	Critics.review("painting", "refused", 0.99)
	check(Economy.demand("painting") < 1.0, "being ignored lowers demand")
	check(Game.count("scandal") == 0, "most refusals are just refusals")
	Game.market["painting"] = 1.0
	var rep := Game.reputation
	Critics.review("painting", "refused", 0.0)
	check(Game.count("scandal") == 1, "some refusals become a scandal")
	check(Economy.demand("painting") > 1.0 and Game.reputation > rep, "a scandal sells")
	Game.check_progress()
	check(Game.memoirs.has("scandal"), "a scandal is a memoir")
	for era in Data.era_order:
		Game.era_id = era
		check(Critics.review("poem", "accepted", 0.5).length() > 20, "%s has a critic" % era)
	Game.ui_lock = 0
	Game.running = false


## Day 43: the memoirs read back as a biography, era by era.
func test_biography() -> void:
	Game.new_game("custom", {"name": "Biographer", "career": "painter", "era": "1872"})
	check(not Memoirs.journal_text().contains("in the Paris of"), "no biography before anything happens")
	Game.memoirs = {"first_work": {"day": 1, "era": "1872"}, "first_sale": {"day": 2, "era": "1872"},
		"through_clock": {"day": 5, "era": "1925"}, "hung": {"day": 9, "era": "1872"}}
	var b := Memoirs.biography()
	check(b.begins_with("Biographer, painter, in the Paris of 1872."), "it opens with who and where (%s)" % b.left(60))
	check(b.contains(" They made something of their own and sold a first work."), "clauses in the same era share a sentence")
	check(b.contains(" Then, in 1925, they stepped through the café clock."), "a new era starts a new sentence")
	check(b.contains(" Back in 1872, they were accepted by a jury."), "returning to an era says so")
	check(Memoirs.journal_text().contains("Biographer, painter"), "the Memoirs page opens with the biography")
	check(Memoirs._join(["a", "b", "c", "d", "e", "f", "g"]).ends_with("and much else besides"), "long stretches are summarised")
	check(Memoirs._join(["a"]) == "a" and Memoirs._join(["a", "b"]) == "a and b", "short lists read naturally")
	Game.new_game("stein")
	check(Memoirs.biography().contains(" She had already "), "a historical life starts with what came before (%s)" % Memoirs.biography())
	Game.new_game("monet")   # day 249: he, she, or they
	Game.memoirs = {"first_work": {"day": 1, "era": "1874"}, "evicted": {"day": 15, "era": "1874"}}
	check(Memoirs.biography().begins_with("Claude Monet, painter, in the Paris of 1874. He made something of his own and was thrown out by the concierge."), "Monet is he (%s)" % Memoirs.biography())
	for id in Data.characters:
		check(id == "custom" or String(Data.characters[id].get("pronoun", "")) in ["he", "she"], "%s is he or she" % id)
	for m in Data.memoirs:
		check(not String(m["bio"]).format(Memoirs.WORDS["she"]).contains("{"), "%s: nothing left to fill in" % m["id"])
	Game.ui_lock = 0
	Game.running = false


## Day 44: apprentices — from rank 7, tuition while taught, graduation, leaving if neglected.
func test_apprentice() -> void:
	Game.new_game("custom", {"name": "Teacher", "career": "poet", "era": "1887"})
	check(_find("home", "take_apprentice").is_empty(), "no apprentice before rank 7")
	Game.career_rank = 7
	var take := _find("home", "take_apprentice")
	check(not take.is_empty() and Careers.action_blocker(take) == "", "rank 7 can take an apprentice")
	Game.do_action(take)
	check(Apprentice.has(), "the apprentice arrives")
	check(Data.apprentices["names"]["1887"].has(Game.apprentice["name"]), "with a name from the era")
	check(Game.memoirs.has("teacher"), "taking a student is a memoir")
	var money := Game.money
	Game.day += 1
	Apprentice.daily()
	check(Game.money > money, "tuition is paid while lessons are recent")
	var xp := int(Game.skills_xp.get("poetry", 0))
	for i in int(Data.apprentices["lessons_to_graduate"]):
		var l := _find("home", "give_lesson")
		check(not l.is_empty(), "a lesson is offered (%d)" % i)
		Game.needs["energy"] = 100.0
		Game.do_action(l)
	check(int(Game.skills_xp.get("poetry", 0)) > xp, "teaching sharpens your own skill")
	check(not Apprentice.has() and Game.count("apprentice_graduated") == 1, "ten lessons and they graduate")
	check(Game.memoirs.has("graduate"), "graduation is a memoir")
	Game.do_action(_find("home", "take_apprentice"))
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Apprentice.has(), "an apprentice survives save and load")
	Game.day += int(Data.apprentices["leaves_after_days"]) + 1
	Apprentice.daily()
	check(not Apprentice.has() and Game.count("apprentice_left") == 1, "a neglected apprentice leaves")
	Game.ui_lock = 0
	Game.running = false


## Day 46: retiring ends a life and keeps it among the past lives (never touching the real save).
func test_past_lives() -> void:
	var real_path: String = Lives.path
	Lives.path = "user://lives_test.json"
	Lives.move_save = false
	if FileAccess.file_exists(Lives.path):
		DirAccess.remove_absolute(Lives.path)
	check(Lives.all().is_empty(), "no past lives to begin with")
	Game.new_game("custom", {"name": "Retiree", "career": "painter", "era": "1925"})
	Game.memoirs = {"first_work": {"day": 2, "era": "1925"}}
	Game.day = 12
	var e := Lives.retire()
	check(not Game.running, "retiring ends the life")
	check(Lives.all().size() == 1 and Lives.all()[0]["name"] == "Retiree", "the life is remembered")
	check(String(e["biography"]).contains("made something of their own"), "with its biography as the epilogue")
	check(int(e["days"]) == 12 and int(e["memoirs"]) == 1, "and its days and memoirs")
	check(Lives.summary(e).contains("Retiree"), "the title screen can show it")
	for i in Lives.MAX_LIVES + 3:
		Game.new_game("custom", {"name": "Life %d" % i, "career": "poet", "era": "1872"})
		Lives.retire()
	check(Lives.all().size() == Lives.MAX_LIVES, "at most %d past lives are kept" % Lives.MAX_LIVES)
	check(Lives.all()[0]["name"] == "Life %d" % (Lives.MAX_LIVES + 2), "newest first")
	DirAccess.remove_absolute(Lives.path)
	Lives.path = real_path
	Lives.move_save = true
	Game.ui_lock = 0
	Game.running = false


## Day 47: critics remember you, era by era, and their favor nudges the jury.
func test_critic_memory() -> void:
	Game.new_game("custom", {"name": "Known", "career": "painter", "era": "1874"})
	check(Critics.favor() == 0, "critics start neutral")
	Critics.review("painting", "medal", 0.9)
	Critics.review("painting", "accepted", 0.9)
	check(Critics.favor() == 3, "praise builds favor (%d)" % Critics.favor())
	check(Critics.review("painting", "accepted", 0.9).contains("old friend"), "a friendly critic says so")
	check(Critics.favor("1887") == 0, "each era's critic has their own memory")
	for i in 10:
		Critics.review("painting", "medal", 0.9)
	check(Critics.favor() == 5, "favor is capped")
	var w := {"quality": 40, "type": "painting"}
	seed(7)
	var liked := Exhibitions.score(w)
	Game.critic_favor["1874"] = 0
	seed(7)
	check(is_equal_approx(liked - Exhibitions.score(w), 10.0), "favor adds two jury points a step")
	Game.critic_favor["1874"] = -3
	Critics.review("painting", "refused", 0.99)
	check(Critics.favor() == -3, "disfavor is floored")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Critics.favor() == -3, "favor survives save and load")
	check(Lives.summary({"name": "A", "days": 1, "memoirs": 1}).contains("1 day ·") and Lives.summary({"name": "A", "days": 1, "memoirs": 1}).contains("1 memoir"), "singulars read naturally")
	Game.ui_lock = 0
	Game.running = false


## Day 48: collectors lend a canvas to a show; it always hangs and comes home worth more.
func test_loans() -> void:
	Game.new_game("stein")
	var e := Exhibitions.find("automne_1925")
	Game.day = Exhibitions.next_judge_day(e) - 2
	Game.collection.append({"title": "Small", "artist": "A", "value": 10.0, "bought": 5.0})
	Game.collection.append({"title": "Big", "artist": "B", "value": 900.0, "bought": 100.0})
	var n := Game.collection.size()
	var lend := {}
	for a in Careers.actions_at("gallery"):
		if a["id"] == "lend_automne_1925":
			lend = a
	check(not lend.is_empty() and Careers.action_blocker(lend) == "", "a collector can lend to the Salon d'Automne")
	Game.do_action(lend)
	check(Game.collection.size() == n - 1, "the canvas leaves your walls")
	var top := 0.0
	for c in Game.collection:
		top = maxf(top, float(c["value"]))
	check(top < 900.0, "your most valuable canvas is the one lent")
	check(Careers.action_blocker(lend) == "Already submitted", "one loan per show")
	var rep := Game.reputation
	Game.day = int(Game.exhibitions["automne_1925"]["judge_day"])
	Exhibitions.judge_day()
	check(Game.collection.size() == n, "the loan comes home")
	var big := {}
	for c in Game.collection:
		if c["title"] == "Big":
			big = c
	check(float(big["value"]) > 900.0, "worth more for having been seen")
	check(Game.reputation > rep or Game.reputation >= 100.0, "lending brings fame")
	Game.check_progress()
	check(Game.memoirs.has("lender"), "a first loan is a memoir")
	Game.ui_lock = 0
	Game.running = false


## Day 49: a card sums up each season when the next begins.
func test_season_review() -> void:
	Game.new_game("custom", {"name": "Reviewer", "career": "poet", "era": "1872"})
	SeasonReview.daily()
	check(not Game.season_base.is_empty(), "the first morning takes a snapshot")
	Game.bump("create_any", 4)
	Game.bump("sell_any", 3)
	Game.bump("earned", 25)
	Game.bump("commission_done")
	Game.bump("earned_commission", 12)
	Game.bump("earned_prize", 40)
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = per
	SeasonReview.daily()
	check(Game.count("season_review") == 0, "no review in the middle of a season")
	Game.day = per + 1
	var text := SeasonReview.summary()
	check(text.begins_with("Spring is over."), "the review names the season just ended (%s)" % text.left(20))
	check(text.contains("4 works made, 3 sold, 25 ₣"), "it counts works and money")
	check(text.contains("1 commission delivered, 12 ₣ in fees"), "and commissions, in the singular, with fees")
	check(text.contains("40 ₣ in prize money"), "and prizes")
	SeasonReview.daily()
	check(Game.count("season_review") == 1, "a review on the first day of summer")
	check(SeasonReview.summary().contains("A quiet season"), "the next season starts from zero")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(int(Game.season_base.get("create_any", -1)) == 4, "the snapshot survives save and load")
	for who in [["patron", "collect", "4 pictures bought, 0 sold"], ["vendor", "stall_sales", "4 sales at your stall"]]:   # day 249
		Game.new_game("custom", {"name": "Reviewer", "career": who[0], "era": "1887"})
		SeasonReview.snapshot()
		Game.bump(who[1], 4)
		var told := SeasonReview.summary()
		check(told.contains(who[2]) and not told.contains("works made") and not told.contains("quiet"), "a %s's season is about what a %s does" % [who[0], who[0]])
		Game.season_base = {"memoirs": 0, "day": 1, "create_any": 0}   # begun in an older version
		check(not SeasonReview.summary().contains(who[2]), "and what the season didn't start by counting isn't guessed at")
	Game.ui_lock = 0
	Game.running = false


## Day 52: vendors sell to the crowd on a show's opening day — once per show, at double price.
func test_opening_stall() -> void:
	Game.new_game("custom", {"name": "Hawker", "career": "vendor", "era": "1874"})
	var e := Exhibitions.find("capucines_1874")
	Game.stock = 30
	Game.day = Exhibitions.next_judge_day(e) - 1
	var found := false
	for a in Careers.actions_at("gallery"):
		found = found or a["id"] == "opening_capucines_1874"
	check(not found, "no opening stall the day before")
	Game.day += 1
	var act := {}
	for a in Careers.actions_at("gallery"):
		if a["id"] == "opening_capucines_1874":
			act = a
	check(not act.is_empty() and Careers.action_blocker(act) == "", "the opening day offers a stall")
	var money := Game.money
	Game.do_action(act)
	check(Game.money > money and Game.stock < 30, "the crowd buys")
	var again := false
	for a in Careers.actions_at("gallery"):
		again = again or a["id"] == "opening_capucines_1874"
	check(not again, "one opening stall per show")
	check(Game.memoirs.has("opening"), "a first opening is a memoir")
	Game.new_game("custom", {"name": "Painter", "career": "painter", "era": "1874"})
	Game.stock = 10
	Game.day = Exhibitions.next_judge_day(e)
	var painter_stall := false
	for a in Careers.actions_at("gallery"):
		painter_stall = painter_stall or a["id"].begins_with("opening_")
	check(not painter_stall, "only vendors run opening stalls")
	Game.ui_lock = 0
	Game.running = false


## Day 54: past lives can be narrowed by career and era.
func test_lives_filter() -> void:
	var real_path: String = Lives.path
	Lives.path = "user://lives_filter_test.json"
	Lives.move_save = false
	if FileAccess.file_exists(Lives.path):
		DirAccess.remove_absolute(Lives.path)
	for spec in [["painter", "1872"], ["poet", "1872"], ["painter", "1925"]]:
		Game.new_game("custom", {"name": "F", "career": spec[0], "era": spec[1]})
		Lives.retire()
	check(Lives.filtered().size() == 3, "no filter shows every life")
	var painter_name: String = Lives.all()[0]["career"]
	check(Lives.filtered(painter_name).size() == 2, "filter by career")
	check(Lives.filtered("", "1872").size() == 2, "filter by era")
	check(Lives.filtered(painter_name, "1925").size() == 1, "filter by both")
	check(Lives.values_of("era") == ["1925", "1872"], "filter values in first-seen order")
	check(TitleScript._next_value(["a", "b"], "") == "a" and TitleScript._next_value(["a", "b"], "a") == "b" and TitleScript._next_value(["a", "b"], "b") == "", "filter buttons cycle through all values and back")
	check(TitleScript._next_value([], "") == "", "no values, no filter")
	DirAccess.remove_absolute(Lives.path)
	Lives.path = real_path
	Lives.move_save = true
	Game.ui_lock = 0
	Game.running = false


## Day 56: rivals enter the same shows; only one medal, and beating a rival stokes the rivalry.
func test_rival_entries() -> void:
	Game.new_game("custom", {"name": "Contender", "career": "painter", "era": "1874"})
	var e := Exhibitions.find("capucines_1874")
	Game.rivalry = {"renoir": 100, "morisot": 10, "rimbaud": 90}
	var entries := Exhibitions.rival_entries(e, "1874")
	var ids := []
	for r in entries:
		ids.append(r["id"])
	check(ids == ["renoir"], "only keen rivals of this era and craft enter (%s)" % str(ids))
	check(Exhibitions.rival_entries(Exhibitions.find("parnasse_1872"), "1872").size() == 1, "a poet rival enters the poetry call")
	Game.new_game("monet")
	Game.rivalry = {"monet": 100}
	check(Exhibitions.rival_entries(e, "1874").is_empty(), "you never compete against yourself")
	Game.new_game("custom", {"name": "Contender", "career": "painter", "era": "1874"})
	Game.rivalry = {"renoir": 100}
	Game.reputation = 0.0
	seed(3)
	for i in 80:
		Game.works.clear()
		Economy.create_work("painting", "painting", 30.0)
		Game.works[-1]["quality"] = 62
		Game.day = Exhibitions.next_judge_day(e) - 1
		Exhibitions.enter("capucines_1874")
		Game.day += 1
		Game.critic_favor = {}
		Game.rivalry["renoir"] = 100
		Exhibitions.judge_day()
	check(Game.count("rival_took_medal") > 0, "a rival sometimes takes the medal (%d)" % Game.count("rival_took_medal"))
	check(Game.count("exhibit_medal") > 0, "and sometimes you win it anyway (%d)" % Game.count("exhibit_medal"))
	check(Game.count("beat_rival") > 0, "beating a rival is counted")
	Game.check_progress()
	check(Game.memoirs.has("outshone"), "outshining a rival is a memoir")
	Game.rivalry["renoir"] = 40
	var notes := Exhibitions._rival_notes([{"id": "renoir", "name": "Renoir", "score": 10.0}], 50.0)
	check(notes.contains("outshone Renoir") and Relationships.rivalry("renoir") == 43, "beating a rival raises the rivalry")
	check(Exhibitions._rival_notes([{"id": "renoir", "name": "Renoir", "score": 90.0}], 50.0).contains("preferred their work"), "losing to a rival is noted")
	Game.ui_lock = 0
	Game.running = false


## Day 57: patrons host a vernissage for an artist they fund, at most once a week.
func test_vernissage() -> void:
	Game.new_game("stein")
	Game.money = 1000.0
	var v := _find("gallery", "vernissage")
	check(not v.is_empty(), "the gallery offers a vernissage to patrons")
	Game.counters.erase("fund_artist")
	check(Careers.action_blocker(v) == "Fund an artist first", "you need a protégé first")
	Game.bump("fund_artist")
	check(Careers.action_blocker(v) == "", "a funded artist can have an opening")
	var money := Game.money
	var rep := Game.reputation
	Game.needs["energy"] = 100.0
	Game.do_action(v)
	check(Game.money > money - 30.0 * Economy.price_mult(), "sales at the opening pay back part of the cost")
	check(Game.reputation >= rep, "an opening raises your standing")
	check(Careers.action_blocker(v).begins_with("Next vernissage"), "one vernissage a week")
	Game.day += 7
	check(Careers.action_blocker(v) == "", "and again a week later")
	Game.check_progress()
	check(Game.memoirs.has("vernissage"), "a first vernissage is a memoir")
	Game.ui_lock = 0
	Game.running = false


## Day 58: the journal says where each unsold work sells best, and what it qualifies for.
func test_works_advice() -> void:
	Game.new_game("custom", {"name": "Advised", "career": "painter", "era": "1874"})
	Economy.create_work("painting", "painting", 30.0)
	var w: Dictionary = Game.works[-1]
	var best: Array = Economy.best_buyer(w)
	check(best[0] != "" and float(best[1]) > 0.0, "a painting has a best buyer")
	for loc_id in Data.locations:
		if Data.locations[loc_id].get("buys", {}).has("painting"):
			check(Economy.sell_price(w, loc_id) <= float(best[1]), "no buyer pays more than the best (%s)" % loc_id)
	check(Book.work_advice(w).contains("best sold at the") and not Book.work_advice(w).contains("the the"), "the advice names the buyer (%s)" % Book.work_advice(w))
	check(Economy.best_buyer({"type": "nonsense", "value": 10.0})[0] == "", "unknown work has no buyer")
	var e := Exhibitions.find("capucines_1874")
	Game.day = Exhibitions.next_judge_day(e) - 2
	check(Book.work_advice(w).contains("could go to"), "an open show is suggested")
	Game.commissions = [{"id": "z", "npc": "renoir", "type": "painting", "min_q": 0, "fee": 5.0, "due": Game.day + 3, "what": "a test"}]
	check(Book.work_advice(w).contains("commission"), "a matching commission is mentioned")
	Game.commissions = []
	Game.ui_lock = 0
	Game.running = false


## Day 59: collected canvases drift in value weekly; sometimes an artist is discovered.
func test_collection_market() -> void:
	Game.new_game("stein")
	Game.collection = [{"title": "T", "artist": "A", "value": 100.0, "bought": 40.0}]
	var c: Dictionary = Game.collection[0]
	Collection.revalue(c, 0.9)
	check(float(c["value"]) >= 92.0 and float(c["value"]) <= 108.0, "a normal week moves value a little (%s)" % str(c["value"]))
	var before := float(c["value"])
	Collection.revalue(c, 0.0)
	check(is_equal_approx(float(c["value"]), snappedf(before * 3.0, 0.5)) and c["discovered"], "a discovery triples the value")
	Collection.revalue(c, 0.0)
	check(float(c["value"]) < before * 3.0 * 1.2, "an artist is only discovered once")
	Game.check_progress()
	check(Game.memoirs.has("good_eye"), "a discovery is a memoir")
	seed(11)
	Game.collection = []
	for i in 50:
		Game.collection.append({"title": "T%d" % i, "artist": "A", "value": 100.0, "bought": 50.0})
	for week in 8:
		Game.day = (week + 1) * 7
		Collection.weekly()
	var total := Economy.collection_value()
	check(total > 50 * 100.0 * 0.85 and total < 50 * 100.0 * 1.6, "weekly swings stay modest; discoveries are the rare jumps (%d)" % int(total))
	Game.day = 8
	var v := Economy.collection_value()
	Collection.weekly()
	check(is_equal_approx(Economy.collection_value(), v), "values only move on the seventh day")
	check(Book.all_text("work").contains("You paid"), "the journal shows what the collection cost")
	Game.ui_lock = 0
	Game.running = false


## Day 62: rivals who take medals become famous and harder to beat.
func test_rival_fame() -> void:
	Game.new_game("custom", {"name": "Contender", "career": "painter", "era": "1874"})
	var e := Exhibitions.find("capucines_1874")
	Game.rivalry = {"renoir": 100}
	check(Exhibitions.fame("renoir") == 0 and Exhibitions.fame_bonus("renoir") == 0.0, "rivals start unknown")
	seed(3)
	for i in 80:
		Game.works.clear()
		Economy.create_work("painting", "painting", 30.0)
		Game.works[-1]["quality"] = 62
		Game.day = Exhibitions.next_judge_day(e) - 1
		Exhibitions.enter("capucines_1874")
		Game.day += 1
		Game.critic_favor = {}
		Exhibitions.judge_day()
	check(Exhibitions.fame("renoir") == Game.count("rival_took_medal") and Exhibitions.fame("renoir") > 0, "each medal a rival takes adds to their fame")
	check(Exhibitions.fame_bonus("renoir") <= 10.0, "fame's edge is capped")
	Game.rival_fame["renoir"] = 3
	seed(5)
	var famous: float = Exhibitions.rival_entries(e, "1874")[0]["score"]
	Game.rival_fame["renoir"] = 0
	seed(5)
	var unknown: float = Exhibitions.rival_entries(e, "1874")[0]["score"]
	check(is_equal_approx(famous - unknown, 6.0), "fame makes a rival stronger")
	Game.rival_fame["renoir"] = 2
	Game.relationships["renoir"] = 10
	check(Book.all_text("people").contains("★★ famous"), "the journal marks famous rivals")
	var d := SaveLoad.to_dict()
	Game.reset_state()
	SaveLoad.from_dict(JSON.parse_string(JSON.stringify(d)))
	check(Exhibitions.fame("renoir") == 2, "fame survives save and load")
	Game.ui_lock = 0
	Game.running = false


## Day 63: the journal lists what's coming up, soonest first.
func test_calendar() -> void:
	Game.new_game("custom", {"name": "Planner", "career": "painter", "era": "1874"})
	Game.day = 3
	var items := Calendar.upcoming(20)
	var texts := []
	var last := -1
	var ordered := true
	for it in items:
		texts.append(it[1])
		ordered = ordered and int(it[0]) >= last and int(it[0]) >= Game.day
		last = int(it[0])
	check(ordered, "upcoming dates are in order and not in the past")
	check(texts.has("rent is due") and int(items[texts.find("rent is due")][0]) == 8, "rent falls on day 8")
	check(texts.has("a new season begins") and int(items[texts.find("a new season begins")][0]) == 15, "the season turns on day 15")
	var any_show := false
	for t in texts:
		any_show = any_show or String(t).contains("Nadar")
	check(any_show, "this era's shows are listed")
	Game.commissions = [{"id": "q", "npc": "renoir", "type": "painting", "min_q": 10, "fee": 5.0, "due": 6, "what": "x"}]
	check(Calendar.journal_text().contains("Renoir's commission is due"), "commission deadlines are listed")
	Game.commissions = []
	check(Calendar.upcoming(2).size() == 2, "the list is capped")
	check(Book.all_text("goals").contains("Coming up"), "the Goals page shows what's coming")
	Game.ui_lock = 0
	Game.running = false


## Day 66: a retired historical life closes with what became of the real person.
func test_codas() -> void:
	var real_path: String = Lives.path
	Lives.path = "user://lives_coda_test.json"
	Lives.move_save = false
	Game.new_game("monet")
	var e := Lives.retire()
	check(String(e["coda"]).begins_with("The real Monet"), "Monet's epilogue ends with Giverny")
	check(Lives.summary(e).contains("water lilies"), "the coda appears on the past-lives line")
	Game.new_game("custom", {"name": "Nobody", "career": "poet", "era": "1872"})
	var c := Lives.retire()
	check(String(c["coda"]) == "" and not Lives.summary(c).contains("The real"), "an invented bohemian has no coda")
	DirAccess.remove_absolute(Lives.path)
	Lives.path = real_path
	Lives.move_save = true
	Game.ui_lock = 0
	Game.running = false


## Day 67: primary keys can be rebound; clashes swap; reserved keys are refused.
func test_keybinds() -> void:
	Keybinds.reset()
	check(Keybinds.primary("move_up") == KEY_W, "W walks up by default")
	check(Keybinds.rebind("move_up", KEY_I) == "", "rebinding is accepted")
	check(Keybinds.primary("move_up") == KEY_I, "I now walks up")
	var arrow := false
	for ev in InputMap.action_get_events("move_up"):
		arrow = arrow or (ev is InputEventKey and ev.physical_keycode == KEY_UP)
	check(arrow, "the arrow key still works")
	Keybinds.rebind("move_down", KEY_I)
	check(Keybinds.primary("move_down") == KEY_I and Keybinds.primary("move_up") == KEY_S, "a clash swaps the two keys")
	check(Keybinds.rebind("journal", KEY_ESCAPE) != "", "Escape is reserved")
	check(Keybinds.rebind("ui_close", KEY_Q) != "", "only listed actions can be rebound")
	var d := Keybinds.to_dict()
	check(d.size() == 2 and int(d["move_up"]) == KEY_S, "only changed keys are saved")
	Keybinds.reset()
	check(Keybinds.to_dict().is_empty() and Keybinds.primary("move_down") == KEY_S, "defaults restore everything")
	Keybinds.from_dict(d)
	check(Keybinds.primary("move_down") == KEY_I, "saved keys load back")
	Keybinds.reset()
	check(Keybinds.label("journal") == "J", "keys have readable names")
	check(Keybinds.help_text().begins_with("WASD move · E interact · J journal"), "the help line shows the default keys")
	Keybinds.rebind("journal", KEY_K)
	check(Keybinds.help_text().contains("K journal"), "the help line follows a rebind")
	Keybinds.reset()


## Day 69: weather effects can be switched off without changing the weather itself.
func test_fx_toggle() -> void:
	Game.new_game("custom", {"name": "Calm", "career": "poet", "era": "1971"})
	Game.weather = "rain"
	var fx = WeatherFxScript.new()
	add_child(fx)
	fx._process(0.016)
	check(fx.visible, "rain is drawn by default")
	Game.weather_fx_enabled = false
	fx._process(0.016)
	check(not fx.visible, "switching effects off hides them")
	check(Game.weather == "rain", "the weather itself is unchanged")
	Game.weather_fx_enabled = true
	fx.queue_free()
	Game.ui_lock = 0
	Game.running = false


## Day 71: gamepad buttons can be rebound too; clashes swap; B, Start and the d-pad are reserved.
func test_pad_rebind() -> void:
	Keybinds.reset_pad()
	check(Keybinds.pad_button("interact") == JOY_BUTTON_A and Keybinds.pad_label("interact") == "A", "A interacts by default")
	check(Keybinds.rebind_pad("interact", JOY_BUTTON_X) == "" and Keybinds.pad_label("interact") == "X", "X can take over")
	Keybinds.rebind_pad("journal", JOY_BUTTON_X)
	check(Keybinds.pad_label("journal") == "X" and Keybinds.pad_label("interact") == "Y", "a clash swaps the buttons")
	check(Keybinds.rebind_pad("journal", JOY_BUTTON_B) != "", "B is reserved for back")
	check(Keybinds.rebind_pad("journal", JOY_BUTTON_START) != "", "Start is reserved for settings")
	check(Keybinds.rebind_pad("ui_close", JOY_BUTTON_X) != "", "only listed actions can be rebound")
	var stick := false
	for ev in InputMap.action_get_events("interact"):
		stick = stick or (ev is InputEventKey)
	check(stick, "the keyboard keys are untouched")
	var d := Keybinds.pad_to_dict()
	check(d.size() == 2, "only changed buttons are saved")
	Keybinds.reset_pad()
	check(Keybinds.pad_to_dict().is_empty() and Keybinds.pad_label("journal") == "Y", "defaults restore the pad")
	Keybinds.pad_from_dict(d)
	check(Keybinds.pad_label("journal") == "X", "saved buttons load back")
	Keybinds.reset_pad()


## Day 74: the Life tab ends with lifetime totals.
func test_life_numbers() -> void:
	Game.new_game("custom", {"name": "Counter", "career": "painter", "era": "1872"})
	check(Book.life_in_numbers().contains("Nothing yet"), "a new life has no numbers")
	Game.bump("create_any", 5)
	Game.bump("sell_any", 3)
	Game.bump("exhibit_medal")
	var t := Book.life_in_numbers()
	check(t.contains("5 works made · 3 works sold") and t.contains("1 medal") and not t.contains("1 medals"), "totals appear, singular where it should be (%s)" % t)
	check(not t.contains("commissions"), "empty totals are left out")
	check(Book.all_text("you").contains("Life in numbers"), "the You page shows them")
	Game.ui_lock = 0
	Game.running = false


## Day 76: past lives keep their totals for comparison.
func test_lives_numbers() -> void:
	var real_path: String = Lives.path
	Lives.path = "user://lives_numbers_test.json"
	Lives.move_save = false
	Game.new_game("custom", {"name": "Tallied", "career": "poet", "era": "1872"})
	Game.bump("create_any", 7)
	Game.bump("exhibit_medal")
	var e := Lives.retire()
	check(String(e["numbers"]) == "7 works made · 1 medal", "the record keeps the totals (%s)" % e["numbers"])
	check(Lives.summary(e).contains("7 works made"), "the Past lives line shows them")
	Game.new_game("custom", {"name": "Idle", "career": "poet", "era": "1872"})
	var idle := Lives.retire()
	check(String(idle["numbers"]) == "", "an empty life records no totals")
	check(Lives.summary({"name": "Old", "days": 3}).contains("Old"), "records from before day 76 still show")
	DirAccess.remove_absolute(Lives.path)
	Lives.path = real_path
	Lives.move_save = true
	Game.ui_lock = 0
	Game.running = false


## Day 77: How to play is filled in from the current keys.
func test_help() -> void:
	Keybinds.reset()
	check(Data.help.size() >= 6, "the manual has its sections")
	var t := Help.text()
	check(not t.contains("{"), "every placeholder is filled")
	check(t.contains("WASD or the arrows") and t.contains("journal (J)"), "the manual names the current keys")
	Keybinds.rebind("journal", KEY_K)
	check(Help.text().contains("journal (K)"), "and follows a rebind")
	Keybinds.reset()


## Day 78: three save slots; slot 1 is the old save path; tests use their own files.
func test_save_slots() -> void:
	# The game's name changed once; the folder its saves are in must not follow it.
	check(OS.get_user_data_dir().replace("\\", "/").ends_with("Godot/app_userdata/Bohemian Paris"), "saves stay in the folder they have always been in: " + OS.get_user_data_dir())
	var real_prefix: String = SaveLoad.prefix
	check(SaveLoad.path(1) == "user://save.json" and SaveLoad.path(2) == "user://save_2.json", "slot 1 keeps the original save file")
	SaveLoad.prefix = "user://test_slot"
	for s in range(1, SaveLoad.SLOTS + 1):
		if SaveLoad.has_slot(s):
			DirAccess.remove_absolute(SaveLoad.path(s))
	check(not SaveLoad.has_save() and SaveLoad.latest_slot() == 0, "no saves to begin with")
	Game.new_game("custom", {"name": "First", "career": "poet", "era": "1872"})
	check(SaveLoad.slot == 1, "the first life goes in slot 1")
	SaveLoad.save_game()
	Game.new_game("custom", {"name": "Second", "career": "painter", "era": "1925"})
	check(SaveLoad.slot == 2, "a new life takes the next empty slot")
	Game.day = 9
	SaveLoad.save_game()
	check(SaveLoad.slot_info(2).contains("Second — day 9"), "a slot describes its life (%s)" % SaveLoad.slot_info(2))
	check(SaveLoad.slot_info(3) == "", "an empty slot says nothing")
	check(SaveLoad.load_game(1) and Game.display_name == "First" and SaveLoad.slot == 1, "any slot can be loaded")
	Game.day = 4
	SaveLoad.save_game()
	var dn := Game.display_name
	SaveLoad.load_game(2)
	check(Game.display_name == "Second" and dn == "First", "saving goes to the loaded life's slot")
	Game.new_game("custom", {"name": "Third", "career": "bard", "era": "1971"})
	SaveLoad.save_game()
	check(SaveLoad.slot == 3 and SaveLoad.has_slot(3), "three lives, three slots")
	for s in range(1, SaveLoad.SLOTS + 1):
		DirAccess.remove_absolute(SaveLoad.path(s))
	SaveLoad.prefix = real_prefix
	SaveLoad.slot = 1
	Game.ui_lock = 0
	Game.running = false


## Decoupling pass: every provider declares what it handles, and careers.gd routes to it.
func test_action_providers() -> void:
	var AP = load("res://scripts/systems/action_providers.gd")
	var seen := {}
	for p in AP.PROVIDERS:
		check(not p.HANDLES.is_empty(), "%s declares the actions it owns" % p.resource_path.get_file())
		for sp in p.HANDLES:
			check(not seen.has(sp), "%s is owned by one system only" % sp)
			seen[sp] = true
	check(AP.handles({"special": "deliver_commission"}) and not AP.handles({"special": "sleep"}), "routing by special")
	check(AP.blocker({"special": "sleep"}) == "" and AP.perform({"special": "sleep"}) == "", "unowned actions pass through")
	var src := FileAccess.get_file_as_string("res://scripts/systems/careers.gd")
	check(not src.contains("Exhibitions.") and not src.contains("Commissions.") and not src.contains("Apprentice."), "careers.gd doesn't reach into the provider systems")


## Decoupling pass: the Life tab is assembled from sections the systems provide.
func test_journal_sections() -> void:
	var JS = load("res://scripts/ui/journal_sections.gd")
	for p in JS.PAGES:
		for sec in JS.PAGES[p]:
			check("journal_section" in sec[0].get_script_method_list().map(func(m): return m["name"]), "%s provides a journal section" % sec[0].resource_path.get_file())
	Game.new_game("custom", {"name": "Sectioned", "career": "writer", "era": "1925"})
	check(Book.all_text("you").contains("Novel in progress"), "careers supply the writer's progress")
	check(not Book.all_text("work").contains("Commissions"), "an empty section is left out")
	Game.commissions = [{"id": "s", "npc": "hemingway", "type": "story", "min_q": 10, "fee": 5.0, "due": Game.day + 3, "what": "a test"}]
	check(Book.all_text("work").contains("Commissions") and Book.all_text("work").contains("a test"), "an open commission appears")
	Game.commissions = []
	var src := FileAccess.get_file_as_string("res://scripts/ui/journal.gd") + FileAccess.get_file_as_string("res://scripts/systems/journal_book.gd")
	check(not src.contains("Commissions.") and not src.contains("Apprentice.") and not src.contains("Calendar."), "journal.gd doesn't reach into those systems")
	Game.ui_lock = 0
	Game.running = false


## Polish: small UI components behave on their own.
func test_ui_components() -> void:
	var TS = load("res://scripts/ui/toast_stack.gd")
	var stack = TS.new()
	add_child(stack)
	for i in TS.MAX_VISIBLE + 3:
		stack.push("Notice %d" % i)
	check(stack.get_child_count() == TS.MAX_VISIBLE, "toasts stop at %d visible" % TS.MAX_VISIBLE)
	stack.queue_free()
	var UK = load("res://scripts/ui/ui_kit.gd")
	var sc: ScrollContainer = UK.scroll_text("[b]Hi[/b]", Vector2(200, 100))
	check(sc.custom_minimum_size == Vector2(200, 100) and sc.get_child(0) is RichTextLabel, "scroll_text builds a scrolling text page")
	sc.free()


## Guard rail: every variable in game.gd is either saved (FIELDS) or declared runtime-only, and
## everything saved is reset for a new life.
func test_state_fields() -> void:
	var listed: Array = SaveLoad.FIELDS + SaveLoad.RUNTIME_ONLY
	for p in Game.get_script().get_script_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			check(listed.has(p["name"]), "Game.%s is saved or declared runtime-only" % p["name"])
	for f in SaveLoad.FIELDS:
		check(f in Game, "saved field %s exists on Game" % f)
	var src := FileAccess.get_file_as_string("res://scripts/autoload/game.gd")
	var body := src.substr(src.find("func reset_state()"))
	body = body.substr(0, body.find("\nfunc ", 10))
	for f in SaveLoad.FIELDS:
		check(body.contains("\t%s = " % f), "reset_state() resets %s" % f)


## Day 89: scenes are data; the Seine scene loads and answers the world's questions.
func test_scene_data() -> void:
	var SM = load("res://scripts/world/scene_map.gd")
	var sc = SM.load_scene("seine")
	check(sc.width() > 0 and sc.height() > 0, "the Seine scene loads (%dx%d)" % [sc.width(), sc.height()])
	var spots: Dictionary = sc.spots()
	for loc in ["home", "cafe", "quay", "park"]:
		check(spots.has(loc), "the scene has a %s" % loc)
	check(sc.is_solid(spots["home"]) and not sc.is_solid(spots["quay"]), "doors block, the quay is walkable")
	check(sc.is_solid(Vector2i(-1, 0)), "outside the map blocks")
	check(sc.tile_at(spots["home"].x, spots["home"].y)[0] == "door", "doors draw as doors")
	# day 90: painted façades
	var F = load("res://scripts/art/facades.gd")
	check(sc.buildings.size() >= 8, "the Seine has a row of façades (%d)" % sc.buildings.size())
	var pal: Dictionary = Data.era("1872").get("palette", {})
	var styles := {}
	for b in sc.buildings:
		var tex: Texture2D = F.building(b, pal, false)
		check(tex.get_width() == int(b["w"]) * 16 and tex.get_height() == int(b["h"]) * 16, "façade %s is its size" % b["style"])
		styles[b["style"]] = true
	check(styles.size() >= 5, "1800s and 1920s styles mix on the street (%d)" % styles.size())
	var day: Image = F.building(sc.buildings[0], pal, false).get_image()
	var night: Image = F.building(sc.buildings[0], pal, true).get_image()
	var diff := 0
	for y in day.get_height():
		for x in day.get_width():
			if day.get_pixel(x, y) != night.get_pixel(x, y):
				diff += 1
	check(diff > 0, "windows light up at night")
	# day 210: windows go out one by one: every window lit late at night is lit in the evening too.
	var evening: Image = F.building(sc.buildings[0], pal, F.window_share(20 * 60)).get_image()
	var late: Image = F.building(sc.buildings[0], pal, F.window_share(3 * 60)).get_image()
	var ev_lit := 0
	var late_lit := 0
	var stray := 0
	for y in evening.get_height():
		for x in evening.get_width():
			var e := evening.get_pixel(x, y) != day.get_pixel(x, y)
			var l := late.get_pixel(x, y) != day.get_pixel(x, y)
			ev_lit += int(e)
			late_lit += int(l)
			stray += int(l and not e)
	check(ev_lit > late_lit and stray == 0, "lights go out through the night, none come on (%d > %d, %d stray)" % [ev_lit, late_lit, stray])
	check(F.window_share(12 * 60) == 0.0 and F.window_share(20 * 60) > F.window_share(23 * 60 + 30), "no lights at noon, fewer at midnight than at eight")
	# day 91: the quay's props
	var P = load("res://scripts/art/props.gd")
	var kinds := {}
	for p in sc.props:
		var ptex: Texture2D = P.texture(p["kind"], pal, int(p.get("variant", 0)))
		check(ptex.get_size() == Vector2(P.size_of(p["kind"]) * 16), "prop %s is its size" % p["kind"])
		kinds[p["kind"]] = true
	for k in ["bouquiniste", "plane_tree", "peniche", "bridge"]:
		check(kinds.has(k), "the quay has a %s" % k)
	check(sc.is_solid(Vector2i(2, 29)) and not sc.is_solid(Vector2i(21, 26)), "stalls block, the bridge is walkable")
	# day 92: street life
	for k in ["terrace", "flower_stall", "market_stall", "morris_column"]:
		check(kinds.has(k), "the street has a %s" % k)
	# day 93: day and night
	var DL = load("res://scripts/world/daylight.gd")
	var noon: Color = DL.sky(12 * 60)
	check(minf(noon.r, minf(noon.g, noon.b)) > 0.95, "noon light is near white")
	var night_sky: Color = DL.sky(0)
	check(night_sky.b > night_sky.r + 0.2, "night is Van Gogh blue, not grey")
	var dusk: Color = DL.sky(19 * 60)
	check(dusk.r > dusk.b, "golden hour on the quai is warm")
	check(DL.sky(24 * 60 + 30).is_equal_approx(DL.sky(30)), "the light curve wraps at midnight")
	# day 99: outdoor spots
	for loc in ["easel", "bookstalls", "terrace", "bridge", "flowers"]:
		check(spots.has(loc) and Data.is_outdoor(loc), "%s is an outdoor spot on the Seine" % loc)
	var plein: Dictionary = {}
	for a in Data.locations["easel"]["actions"]:
		if a["id"] == "plein_air":
			plein = a
	var pfx: Array = load("res://scripts/ui/effects.gd").of(plein)
	check(pfx[0]["key"] == "energy" and pfx[0]["delta"] < 0 and pfx[1]["key"] == "inspiration" and pfx[1]["delta"] > 0, "the easel tires you and feeds creativity")
	var was_weather: String = Game.weather
	Game.weather = "rain"
	check(Weather.blocks(plein) != "", "no painting by the river in the rain")
	Game.weather = was_weather
	check(DL.lamps(23 * 60) == 1.0 and DL.lamps(13 * 60) == 0.0, "lamps burn at night, not at noon")
	check(DL.lamps(19 * 60) > 0.0 and DL.lamps(19 * 60) < 1.0, "lamps fade up at dusk")
	var NL = load("res://scripts/world/night_lights.gd").new()
	NL.setup(sc)
	check(NL.count() >= 15, "lamps, shopfronts and terraces all glow (%d lights)" % NL.count())
	NL.set_amount(0.0)
	var none_visible := true
	for l in NL.get_children():
		if l.visible:
			none_visible = false
	check(none_visible, "no glow by day")
	NL.free()
	# day 94: fairy lights
	var FL = load("res://scripts/world/fairy_lights.gd")
	check(sc.garlands.size() >= 8, "fairy lights hang over terraces and along the quai (%d strings)" % sc.garlands.size())
	var bulbs: Array = FL.bulbs_for({"from": [0, 0], "to": [4, 0], "sag": 0.5})
	var mid: Vector2 = bulbs[bulbs.size() / 2]
	check(bulbs.size() >= 8 and mid.y > 4.0 and is_equal_approx(bulbs[0].y, 0.0), "a string of lights sags in the middle")
	var fl = FL.new()
	fl.setup(sc)
	check(fl.bulb_count() > 100, "plenty of bulbs (%d)" % fl.bulb_count())
	fl.free()
	# day 95: time hub
	var TH = load("res://scripts/ui/time_hub.gd")
	check(is_equal_approx(TH.dial_angle(12 * 60), -PI / 2.0) and is_equal_approx(TH.dial_angle(0), -PI / 2.0), "noon and midnight sit at the top of the dial")
	check(is_equal_approx(TH.dial_angle(15 * 60), 0.0), "three o'clock points right")
	check(TH.is_moon(23 * 60) and not TH.is_moon(12 * 60), "the moon by night, the sun by day")
	# day 96: stat hub
	var SP = load("res://scripts/ui/stat_pages.gd")
	check(SP.PAGES.size() == 6, "the stat hub has six pages")
	for pg in SP.PAGES:
		var rs: Array = SP.rows(pg)
		check(rs.size() >= 1 and rs.size() <= SP.MAX_ROWS, "stat page %s has 1-%d rows (%d)" % [pg, SP.MAX_ROWS, rs.size()])
		for r in rs:
			check(r.has("label") and r.has("bar") and r.has("text") and r["color"] is Color, "stat page %s rows are well formed" % pg)
	check(SP.rows("needs").size() == Game.NEED_KEYS.size(), "the needs page shows every need")
	var hub = load("res://scripts/ui/stat_hub.gd").new()
	hub.page = SP.PAGES.size() - 1
	hub.page = posmod(hub.page + 1, SP.PAGES.size())
	check(hub.page == 0, "the stat hub wraps round to Needs")
	hub.free()
	check(InputMap.has_action("stat_hub"), "H cycles the stat hub")
	# day 97: effect icons
	var FX = load("res://scripts/ui/effects.gd")
	var easel: Array = FX.of({"needs": {"energy": -12, "inspiration": 20}, "xp": {"painting": 10}, "cost": 2})
	var keys: Array = easel.map(func(e): return e["key"])
	check(keys == ["energy", "inspiration", "money", "painting"], "an easel shows energy, creativity, money and painting (%s)" % str(keys))
	check(easel[0]["delta"] < 0 and easel[1]["delta"] > 0, "tiring lowers energy, painting raises creativity")
	check(FX.of({"special": "sleep"})[0]["key"] == "energy", "sleep shows energy rising")
	var wage: Array = FX.of({"earn": {"base": 5, "per_level": 0.5, "skill": "charm"}})
	check(wage.size() == 1 and wage[0]["key"] == "money" and wage[0]["delta"] >= 5.0, "wages show money rising")
	check(FX.steps("hunger", 40) == 3 and FX.steps("hunger", 5) == 1, "big changes get three arrows")
	for k in FX.ICONS:
		var rows: Array = FX.ICONS[k]
		check(rows.size() == 7 and rows.all(func(r): return String(r).length() == 7), "icon %s is 7×7" % k)
	var no_fx := 0
	for loc in Data.locations:
		for a in Careers.actions_at(loc):
			if FX.of(a).is_empty() and not a.has("special"):
				no_fx += 1
	check(no_fx == 0, "every ordinary action shows at least one effect (%d without)" % no_fx)
	check(TH.part_of_day(7 * 60) == "Dawn" and TH.part_of_day(19 * 60) == "Evening" and TH.part_of_day(2 * 60) == "Night", "parts of the day are named")


## v3: real history cards arrive after the plot steps they follow, once, oldest first.
func test_history() -> void:
	var H = load("res://scripts/systems/history.gd")
	check(Data.history.has("stein") and Data.history.has("hemingway") and Data.history.has("world"), "history files load")
	Game.new_game("stein", {})
	Game.ui_lock = 0
	check(H.due().is_empty() or H.due().all(func(c): return c["id"].begins_with("w_")), "no Stein history before her story moves on")
	var occupation: Dictionary = H.card("stein_1940")
	check(occupation.get("year", 0) == 1940 and occupation.get("text", "").contains("Paris"), "Stein lives to see the Germans enter Paris")
	check(not H.triggered(occupation), "the occupation waits for the end of her story")
	Game.plot_state["stein"]["done"] = true
	Game.plot_state["stein_1929"] = {"step": 0, "base": {}, "base_day": 1, "done": true}   # day 248: Bilignin comes first
	var due: Array = H.due()
	var ids: Array = due.map(func(c): return c["id"])
	check(ids.has("stein_1940") and ids.has("stein_1946"), "after her story ends the war years arrive (%d cards)" % due.size())
	var years: Array = due.map(func(c): return int(c["year"]))
	var sorted_years := years.duplicate()
	sorted_years.sort()
	check(years == sorted_years, "history cards come in date order")
	check(H.deliver() == due.size() and H.due().is_empty(), "each card is shown once")
	var outcome: String = H.choose("stein_1940", "stay")
	check(outcome != "" and Game.has_flag("history:stein_1940:stay"), "a history choice records itself")
	# Hemingway's Spain only for Hemingway
	check(H.card("hem_1937").get("text", "").contains("Spain"), "Hemingway has the Spanish Civil War")
	var stein_files: Array = H.files_for_life().map(func(f): return f.get("id", ""))
	check(not stein_files.has("hemingway"), "a life sees only its own history and the world's")
	# a mid-story trigger: Verlaine's son after the 'letters' step
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	var georges: Dictionary = H.card("ver_1871")
	check(not H.triggered(georges), "Georges isn't born before his step")
	Game.plot_state["verlaine"]["step"] = 2
	check(H.triggered(georges), "Georges is born once the letters step is done")
	Game.ui_lock = 0


## v3: biographical homes.
func test_homes() -> void:
	Game.new_game("stein", {})
	Game.ui_lock = 0
	check(Data.location_name("home", "1925") == "27 rue de Fleurus", "Stein's home is 27 rue de Fleurus")
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	check(Data.location_name("home", "1925").contains("Notre-Dame-des-Champs"), "Hemingway lives over the sawmill")
	check(Data.location_name("home", "1872") == Data.era("1872").get("location_names", {}).get("home", "Home"), "away from your own era, home is the era's lodging")
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	check(Data.location_name("home", "1872").contains("rue Nicolet"), "Verlaine lives with his in-laws on rue Nicolet")
	check(String(Data.npcs["mathilde"]["home"]["address"]).contains("rue Nicolet"), "Mathilde lives at her parents' on rue Nicolet")
	check(Schedules.describe(Data.npcs["morrison"]).contains("rue Beautreillis"), "the journal says where people live")
	var count := 0
	for id in Data.npcs:
		if Data.npcs[id].has("home"):
			count += 1
	check(count == Data.npcs.size(), "every NPC has a home")
	Game.ui_lock = 0


## v3.1: Saint-Germain 1947, Beauvoir and Sartre.
func test_era_1947() -> void:
	check(Data.eras.has("1947") and Data.era_order.find("1947") == Data.era_order.find("1971") - 1, "1947 sits just before 1971")
	check(Data.location_name("cafe", "1947") == "Café de Flore", "the café in 1947 is the Flore")
	check(Data.npcs_in_era("1947").size() >= 8, "Saint-Germain has its people (%d)" % Data.npcs_in_era("1947").size())
	for id in ["beauvoir", "sartre"]:
		Game.new_game(id, {})
		Game.ui_lock = 0
		check(Game.running and Game.era_id == "1947" and Game.career_id == "writer", "%s starts as a writer in 1947" % id)
		check(Game.plot_state.has(id), "%s has their own story" % id)
	Game.new_game("beauvoir", {})
	Game.ui_lock = 0
	check(Data.location_name("home", "1947").contains("Louisiane"), "Beauvoir lives at the Hôtel La Louisiane")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["beauvoir"]["done"] = true
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("beau_1949") and ids.has("beau_1971"), "The Second Sex and the 343 follow her story")
	Game.new_game("sartre", {})
	Game.ui_lock = 0
	check(H.card("sar_1964").get("choices", []).size() == 2, "Sartre may refuse the Nobel")
	Game.ui_lock = 0


## v3.1: Picasso in 1925.
func test_picasso() -> void:
	Game.new_game("picasso", {})
	Game.ui_lock = 0
	check(Game.running and Game.era_id == "1925" and Game.career_id == "painter", "Picasso starts as a painter in 1925")
	check(Data.location_name("home", "1925") == "23 rue La Boétie", "Picasso lives at 23 rue La Boétie")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["picasso"]["done"] = true
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("pic_1937") and ids.has("pic_1940"), "Guernica and the Occupation follow his story")
	Game.ui_lock = 0


## v3.1: Montparnasse 1929 and Dalí.
func test_dali() -> void:
	check(Data.era_order.find("1929") == Data.era_order.find("1925") + 1, "1929 follows 1925")
	check(Data.location_name("salon", "1929").contains("Cyrano"), "the Surrealists meet at the Cyrano")
	Game.new_game("dali", {})
	Game.ui_lock = 0
	check(Game.running and Game.era_id == "1929" and Game.career_id == "painter", "Dalí starts as a painter in 1929")
	check(Data.npcs_in_era("1929").size() >= 8, "Montparnasse has its people")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["dali"]["done"] = true
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("dali_1936") and ids.has("w_1929") == false, "Lorca's death follows his story; the crash waits for day 10")
	Game.ui_lock = 0


## v3.1: Le Jeu des Bohèmes, the café card game.
func test_card_game() -> void:
	var CG = load("res://scripts/systems/card_game.gd")
	var deck: Array = CG.new_deck()
	check(deck.size() == 54, "the deck has 52 cards and two jokers (%d)" % deck.size())
	var faces := 0
	for c in deck:
		if not CG.person(c).is_empty():
			faces += 1
	check(faces == 18, "sixteen artists and two jokers have portraits (%d)" % faces)
	Game.new_game("monet", {})
	Game.ui_lock = 0
	var seven_paint := {"suit": "painting", "value": 7}
	var seven_poem := {"suit": "poetry", "value": 7}
	check(CG.value(seven_paint, "painter") == 8 and CG.value(seven_poem, "painter") == 7, "a card of your own art counts one higher")
	check(CG.compare(seven_paint, seven_poem) == 1, "Monet's painting 7 beats a poetry 7")
	check(CG.compare(seven_poem, {"suit": "music", "value": 7}) == 0, "equal cards make a bataille")
	var joker: Dictionary = {"suit": "", "value": 15, "joker": "joker_patron"}
	check(CG.career_of(joker) == "patron" and CG.person(joker)["name"] == "Gertrude Stein", "the patron joker is Gertrude Stein")
	check(CG.lesson({"suit": "music", "value": 12, "face": "piaf"}).contains("bard"), "a music card teaches the bard's life")
	var acts: Array = CG.actions_at("cafe")
	check(acts.size() == 1 and acts[0]["special"] == "card_game", "the café offers a game of cards")
	check(CG.actions_at("park").is_empty(), "no cards in the park")
	var cheap: int = CG.ante()
	Game.era_id = "1971"
	check(CG.ante() > cheap, "the ante follows the era's prices")
	Game.era_id = "1874"
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var high_calls := true
	for i in 20:
		if not CG.dealer_calls({"suit": "poetry", "value": 12}, rng):
			high_calls = false
	check(high_calls, "the house always calls with a strong card")
	var folds := 0
	for i in 200:
		if not CG.dealer_calls({"suit": "poetry", "value": 3}, rng):
			folds += 1
	check(folds > 60 and folds < 180, "the house sometimes folds a weak card (%d/200)" % folds)
	var money_before: float = Game.money
	var minute_before: int = Game.day * 1440 + Game.minute
	CG.settle(5, true)
	check(is_equal_approx(Game.money, money_before + 5.0) and Game.count("cards_won") == 1, "winning a hand pays and counts")
	check(Game.day * 1440 + Game.minute > minute_before, "a hand takes time")
	check(CG.meet({"suit": "music", "value": 12, "face": "piaf"}) and not CG.meet({"suit": "music", "value": 12, "face": "piaf"}), "you meet each artist once")
	check(CG.journal_section().contains("Édith Piaf"), "the journal lists the artists you've met")
	var shuffled: Array = CG.shuffled(rng)
	check(shuffled.size() == 54 and shuffled != deck, "the deck shuffles")
	Game.money = 100.0
	var table = load("res://scripts/ui/card_table.gd").new()
	add_child(table)
	table.open_table()
	table.deal()
	check(table.phase == 1, "dealing starts the betting")
	table.fold()
	check(table.phase == 2 and table.is_open, "folding ends the hand and you stay at the table")
	table.close_modal()
	table.queue_free()
	Game.ui_lock = 0


## v3.1: history arrives during a life too, not only after it.
func test_hard_times() -> void:
	var H = load("res://scripts/systems/history.gd")
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	var steps: Array = Data.plots["van_gogh"]["steps"]
	var idx := 0
	for i in steps.size():
		if steps[i]["id"] == "tambourin":
			idx = i
	Game.plot_state["van_gogh"] = {"step": idx + 1, "done": false}
	Game.needs["health"] = 80.0
	H.deliver()
	check(Game.has_flag("history:vg_teeth") and float(Game.needs["health"]) < 80.0, "hard times cost something: Vincent's teeth")
	Game.ui_lock = 0


func test_history_in_eras() -> void:
	var H = load("res://scripts/systems/history.gd")
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	check(not H.triggered(H.card("vg_1887")), "Japonaiserie waits for Père Tanguy")
	var steps: Array = Data.plots["van_gogh"]["steps"]
	for i in steps.size():
		if steps[i]["id"] == "tanguy":
			Game.plot_state["van_gogh"]["step"] = i + 1
	check(H.triggered(H.card("vg_1887")) and not H.triggered(H.card("vg_1888")), "mid-story history comes before the epilogue")
	Game.day = 6
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("w_1887b") and not ids.has("w_1887c"), "the city's events arrive on their day (the fire on day 6, Boulanger later)")
	var mid := 0
	for f in Data.history.values():
		for c in f.get("cards", []):
			var t: Dictionary = c.get("after", {})
			if t.has("step") or t.has("era"):
				mid += 1
	check(mid >= 20, "at least twenty history cards arrive during play (%d)" % mid)
	Game.ui_lock = 0


## v3.2: trains to the country, and Argenteuil.
func test_scene_travel() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	check(Data.scenes.has("argenteuil"), "Argenteuil loads")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	check(Game.scene_id == "seine", "a life starts by the Seine")
	var trains: Array = ST.actions_at("station").filter(func(a): return a["to"] == "argenteuil")
	check(trains.size() == 1, "in 1874 a train goes to Argenteuil")
	check(ST.actions_at("country_station").is_empty(), "no train back from Paris to Paris")
	check(float(trains[0]["cost"]) > 0.0, "the train costs a fare")
	Game.era_id = "1971"
	check(ST.actions_at("station").filter(func(a): return a["to"] == "argenteuil").is_empty(), "no train to Monet's Argenteuil in 1971")
	Game.era_id = "1874"
	var got := []
	var cb := func(sid, at): got.append([sid, at])
	Events.scene_changed.connect(cb)
	ST.perform(trains[0])
	Events.scene_changed.disconnect(cb)
	check(Game.scene_id == "argenteuil" and got.size() == 1 and got[0][1] == "country_station", "the train takes you to Argenteuil's station")
	var back: Array = ST.actions_at("country_station")
	check(back.size() == 1 and back[0]["to"] == "seine", "and there's a train back")
	var d := SaveLoad.to_dict()
	check(d.get("scene_id", "") == "argenteuil", "the scene you're in is saved")
	var SM = load("res://scripts/world/scene_map.gd")
	var arg = SM.load_scene("argenteuil")
	var spots: Dictionary = arg.spots()
	for loc in ["monet_house", "boat_studio", "poppies", "riverbank", "argenteuil_inn", "country_station"]:
		check(spots.has(loc), "Argenteuil has %s" % loc)
	check(arg.tile_at(spots["poppies"].x, spots["poppies"].y)[0] == "poppies", "the poppy fields are poppies")
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("argenteuil")
	var who: Array = w.people_here().map(func(n): return n["id"])
	check(who.has("camille") and not who.has("monet") and not who.has("verlaine"), "Camille is at home in Argenteuil; playing Monet you don't meet yourself; Paris people stay in Paris")
	check(w.want_for(Data.npcs["monet"], 10) == "boat_studio" and w.want_for(Data.npcs["monet"], 3) == "off", "Monet paints from his boat by day and sleeps at night")
	w.load_scene("seine")
	check(not w.people_here().map(func(n): return n["id"]).has("mere_lucas"), "the innkeeper stays in Argenteuil")
	w.queue_free()
	Game.scene_id = "seine"
	Game.ui_lock = 0


## v3.2: Giverny in 1925 and 1929.
func test_giverny() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("stein", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("station").map(func(a): return a["to"])
	check(to.has("giverny") and not to.has("argenteuil"), "from 1925 Paris the train goes to Giverny (%s)" % str(to))
	Game.era_id = "1887"
	check(ST.actions_at("station").filter(func(a): return a["to"] == "giverny").is_empty(), "no Giverny train in 1887: the water garden comes later")
	Game.era_id = "1925"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("giverny")
	var who: Array = w.people_here().map(func(n): return n["id"])
	check(who.has("monet_old") and who.has("clemenceau"), "in 1925 Monet and Clemenceau are at Giverny")
	Game.era_id = "1929"
	who = w.people_here().map(func(n): return n["id"])
	check(not who.has("monet_old") and who.has("blanche"), "in 1929 Monet is gone; Blanche keeps the garden")
	w.load_scene("seine")
	Game.era_id = "1925"
	check(not w.people_here().map(func(n): return n["id"]).has("monet_old"), "old Monet stays at Giverny, not in Paris")
	w.queue_free()
	var panels: Dictionary = {}
	for a in Data.locations["monet_atelier"]["actions"]:
		if a["id"] == "see_panels":
			panels = a
	check(panels.get("requires", {}).get("eras", []) == ["1925"], "the great panels are in the studio only until they leave for the Orangerie")
	var spots: Dictionary = load("res://scripts/world/scene_map.gd").load_scene("giverny").spots()
	for loc in ["giverny_house", "monet_atelier", "clos_normand", "lily_pond", "japanese_bridge", "hotel_baudy", "country_station"]:
		check(spots.has(loc), "Giverny has %s" % loc)
	Game.scene_id = "seine"
	Game.ui_lock = 0


## v3.2: Montmartre (1874, 1887), reached by omnibus.
func test_montmartre() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("station").map(func(a): return a["to"])
	check(to.has("montmartre"), "in 1887 an omnibus goes up to Montmartre")
	var bus: Dictionary = {}
	for a in ST.actions_at("station"):
		if a["to"] == "montmartre":
			bus = a
	check(String(bus["label"]).begins_with("Omnibus"), "it's an omnibus, not a train")
	var got := []
	var cb := func(sid, at): got.append(at)
	Events.scene_changed.connect(cb)
	ST.perform(bus)
	check(got == ["omnibus"], "you get off at the omnibus stop")
	var back: Array = ST.actions_at("omnibus")
	check(back.size() == 1 and String(back[0]["label"]).contains("omnibus"), "and take the omnibus back down")
	ST.perform(back[0])
	Events.scene_changed.disconnect(cb)
	check(got[1] == "station" and Game.scene_id == "seine", "back on the Seine at the station")
	check(Data.location_name("lapin", "1874").contains("Assassins") and Data.location_name("lapin", "1887").contains("Gill"), "the cabaret changes its name after André Gill's sign")
	var sc: Dictionary = Data.scenes["montmartre"]
	var scaffold_eras: Array = []
	for pr in sc["props"]:
		if pr["kind"] == "scaffold":
			scaffold_eras = pr.get("eras", [])
	check(scaffold_eras == ["1887"], "the Sacré-Cœur scaffolding stands only after building began in 1875")
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("montmartre")
	var who: Array = w.people_here().map(func(n): return n["id"])
	check(who.has("valadon") and who.has("lautrec") and not who.has("van_gogh"), "Valadon and Lautrec on the Butte; you don't meet yourself (%s)" % str(who))
	Game.era_id = "1874"
	who = w.people_here().map(func(n): return n["id"])
	check(not who.has("lautrec") and who.has("fernande"), "in 1874 the painters haven't arrived yet")
	w.queue_free()
	Game.era_id = "1887"
	Game.scene_id = "seine"
	Game.ui_lock = 0


## v3.2: Auvers-sur-Oise in Cézanne's years (1872, 1874).
func test_auvers() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	var auvers: Array = ST.actions_at("station").filter(func(a): return a["to"] == "auvers")
	check(auvers.size() == 1 and String(auvers[0]["label"]).contains("Gare du Nord"), "in 1872 a train from the Gare du Nord goes to Auvers")
	Game.era_id = "1887"
	check(ST.actions_at("station").filter(func(a): return a["to"] == "auvers").is_empty(), "no Auvers in 1887: Cézanne had long gone")
	Game.era_id = "1872"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("auvers")
	var who: Array = w.people_here().map(func(n): return n["id"])
	for id in ["cezanne", "gachet", "daubigny", "pissarro"]:
		check(who.has(id), "%s is at Auvers" % id)
	check(w.want_for(Data.npcs["cezanne"], 10) == "hanged_man", "Cézanne paints at the Hanged Man's House by day")
	w.load_scene("seine")
	check(not w.people_here().map(func(n): return n["id"]).has("cezanne"), "Cézanne stays in Auvers")
	w.queue_free()
	Game.scene_id = "seine"
	Game.ui_lock = 0


## Suzanne Valadon (1887) and Josephine Baker (1925).
func test_valadon_baker() -> void:
	var H = load("res://scripts/systems/history.gd")
	Game.new_game("valadon", {})
	Game.ui_lock = 0
	check(Game.running and Game.era_id == "1887" and Game.career_id == "painter", "Valadon starts as a painter in 1887")
	check(Data.location_name("home", "1887") == "7 rue Tourlaque", "she lives at 7 rue Tourlaque")
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("montmartre")
	check(not w.people_here().map(func(n): return n["id"]).has("valadon"), "on the Butte you don't meet yourself")
	w.queue_free()
	Game.plot_state["valadon"]["done"] = true
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("val_1890") and ids.has("val_1894"), "Degas and the 1894 Salon follow her story")
	Game.new_game("baker", {})
	Game.ui_lock = 0
	check(Game.era_id == "1925" and Game.career_id == "bard", "Josephine Baker starts on stage in 1925")
	Game.plot_state["baker"]["done"] = true
	Game.plot_state["baker_1947"] = {"step": 0, "base": {}, "base_day": 1, "done": true}
	ids = H.due().map(func(c): return c["id"])
	check(ids.has("jb_1939") and ids.has("jb_2021"), "the Resistance and the Panthéon follow her story")
	Game.scene_id = "seine"
	Game.ui_lock = 0


## Toulouse-Lautrec (1887).
func test_lautrec() -> void:
	Game.new_game("lautrec", {})
	Game.ui_lock = 0
	check(Game.era_id == "1887" and Game.career_id == "painter", "Lautrec starts as a painter in 1887")
	check(Data.location_name("home", "1887").contains("Caulaincourt"), "his studio is on rue Caulaincourt")
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("montmartre")
	var who: Array = w.people_here().map(func(n): return n["id"])
	check(who.has("valadon") and not who.has("lautrec"), "Valadon is on the Butte; you don't meet yourself")
	w.queue_free()
	var steps: Array = Data.plots["lautrec"]["steps"]
	var suz: Array = steps.filter(func(st): return st["id"] == "suzanne")
	check(suz.size() == 1 and suz[0]["conditions"][0]["key"] == "talk:valadon", "his story sends him up the hill to Valadon")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["lautrec"]["done"] = true
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("lt_1889") and ids.has("lt_1891"), "the Moulin Rouge and La Goulue follow his story")
	Game.scene_id = "seine"
	Game.ui_lock = 0


## Erik Satie (1887).
func test_satie() -> void:
	Game.new_game("satie", {})
	Game.ui_lock = 0
	check(Game.era_id == "1887" and Game.career_id == "bard", "Satie starts as a pianist in 1887")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["satie"]["done"] = true
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("es_1917") and ids.has("es_1925"), "Parade and Arcueil follow his story")
	Game.ui_lock = 0


## Day 122: street furniture blocks the way only in its era, and has a caption beside it.
func test_street_detail() -> void:
	var SceneMap = load("res://scripts/world/scene_map.gd")
	var m = SceneMap.load_scene("seine")
	check(m.solid_prop_at(Vector2i(28, 6), "1925"), "the Métro entrance blocks the pavement in 1925")
	check(not m.solid_prop_at(Vector2i(28, 6), "1872"), "and isn't there in 1872")
	check(m.solid_prop_at(Vector2i(19, 9), "1874") and not m.solid_prop_at(Vector2i(17, 9), "1947"), "fiacres in the 1870s, not after the war")
	check(m.note_near(Vector2i(28, 8), "1925").contains("Guimard"), "a caption beside the Métro")
	check(m.note_near(Vector2i(14, 5), "1925").contains("On les aura"), "the 1925 hoarding shows the old war-loan poster")
	check(m.note_near(Vector2i(14, 5), "1887").contains("Chéret"), "and Chéret's posters in 1887")
	check(m.note_near(Vector2i(47, 2), "1925").contains("CITROËN"), "the Eiffel Tower in lights")
	check(m.note_near(Vector2i(47, 2), "1872") == "", "no tower in 1872")
	check(m.note_near(Vector2i(20, 20), "1925") == "", "no caption in the middle of the river")
	var Props = load("res://scripts/art/props.gd")
	for kind in ["wallace_fountain", "kiosk", "vespasienne", "metro_entrance", "poster_wall", "fiacre", "horse_omnibus", "motorcar", "eiffel", "war_memorial", "pavilion", "cart", "crates", "hoarding", "crane", "statue"]:
		var tex = Props.texture(kind, {}, 0)
		check(tex != null and tex.get_width() == Props.size_of(kind).x * 16, "%s is painted at its size" % kind)


## Day 122: Montparnasse by Métro in the 1920s and 1947, with places that came and went.
func test_montparnasse() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("station").map(func(a): return a["to"])
	check(to.has("montparnasse"), "in 1925 the Métro goes to Vavin")
	Game.era_id = "1874"
	to = ST.actions_at("station").map(func(a): return a["to"])
	check(not to.has("montparnasse"), "but not in 1874, before the cafés")
	check(not Data.location_open("coupole", "1925") and Data.location_open("coupole", "1929"), "La Coupole opens in December 1927")
	check(Data.location_open("jockey", "1925") and not Data.location_open("jockey", "1947"), "the Jockey is gone by 1947")
	check(Data.location_open("dome", "1925"), "places without eras are always open")
	var SceneMap = load("res://scripts/world/scene_map.gd")
	var m = SceneMap.load_scene("montparnasse")
	check(m.solid_prop_at(Vector2i(24, 20), "1947") and not m.solid_prop_at(Vector2i(24, 20), "1925"), "Rodin's Balzac stands at Vavin only from 1939")
	Game.era_id = "1925"
	Game.scene_id = "montparnasse"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("montparnasse")
	check(w.location_near(Vector2(4 * 16 + 8, 5 * 16 + 8)) == "", "no door into La Coupole in 1925")
	check(w.location_near(Vector2(14 * 16 + 8, 5 * 16 + 8)) == "dome", "but the Dôme is open")
	var names: Array = w.people_here().map(func(d): return d["id"])
	check(names.has("foujita") and not names.has("calder"), "Foujita in 1925; Calder only arrives in 1926")
	w.queue_free()
	Game.scene_id = "seine"


## Day 122: Les Halles, a walk up from the quay in every era; the market until 1969, then demolition.
func test_les_halles() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("quay").map(func(a): return a["to"])
	check(to.has("les_halles"), "in 1872 you can walk up from the quay to Les Halles")
	check(ST.fare("les_halles") == 0.0, "and walking is free")
	check(Data.location_open("halles_market", "1947") and not Data.location_open("halles_market", "1971"), "the market moved to Rungis in 1969")
	check(Data.location_open("halles_site", "1971") and not Data.location_open("halles_site", "1925"), "the demolition is only in 1971")
	Game.scene_id = "les_halles"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("les_halles")
	var names: Array = w.people_here().map(func(d): return d["id"])
	check(names.has("zola") and names.has("bastien"), "Zola gathering notes among the porters in 1872")
	check(w.note_near(Vector2(10 * 16 + 8, 12 * 16 + 8)).contains("Zola"), "the pavilions' caption mentions him")
	Game.era_id = "1971"
	names = w.people_here().map(func(d): return d["id"])
	check(not names.has("bastien") and names.has("helene_halles"), "no porters left in 1971; a student watches the demolition")
	check(w.note_near(Vector2(10 * 16 + 8, 12 * 16 + 8)).contains("Rungis"), "and the caption says why")
	w.queue_free()
	Game.scene_id = "seine"


## Day 124: the Latin Quarter, across the bridge in every era.
func test_latin_quarter() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("bridge").map(func(a): return a["to"])
	check(to.has("latin_quarter"), "from the bridge you can walk up to the Latin Quarter")
	check(Data.location_open("bal_musette", "1925") and not Data.location_open("bal_musette", "1872"), "the bal musette under no. 74 in the 1920s")
	check(Data.location_name("contrescarpe_cafe", "1925") == "Café des Amateurs", "Hemingway's Café des Amateurs in 1925")
	check(Data.location_name("pantheon", "1872").contains("Sainte-Geneviève"), "still Sainte-Geneviève in 1872")
	Game.scene_id = "latin_quarter"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("latin_quarter")
	check(w.note_near(Vector2(14 * 16 + 8, 6 * 16 + 8)).contains("1922"), "no. 74 remembers the Hemingways")
	check(w.note_near(Vector2(33 * 16 + 8, 6 * 16 + 8)).contains("Verlaine"), "and rue Descartes remembers Verlaine")
	var names: Array = w.people_here().map(func(d): return d["id"])
	check(names.has("dede") and not names.has("marc_etudiant"), "the accordionist in 1925, no May '68 student")
	Game.era_id = "1887"
	check(not w.note_near(Vector2(14 * 16 + 8, 6 * 16 + 8)).contains("Hemingway"), "nobody has heard of Hemingway in 1887")
	w.queue_free()
	Game.scene_id = "seine"


## Day 125: Montmartre and the villages get their own era-by-era captions.
func test_village_detail() -> void:
	var SceneMap = load("res://scripts/world/scene_map.gd")
	var ar = SceneMap.load_scene("argenteuil")
	check(ar.note_near(Vector2i(31, 15), "1872").contains("being rebuilt"), "Argenteuil's road bridge under repair in 1872")
	check(ar.note_near(Vector2i(31, 15), "1874").contains("again and again"), "and painted over and over in 1874")
	var mm = SceneMap.load_scene("montmartre")
	check(mm.note_near(Vector2i(39, 6), "1874").contains("Commune"), "Montmartre remembers 18 March 1871")
	check(mm.note_near(Vector2i(8, 14), "1887").contains("Chat Noir"), "posters for Le Chat Noir in 1887")
	var gv = SceneMap.load_scene("giverny")
	check(gv.note_near(Vector2i(31, 3), "1929").contains("Orangerie"), "Giverny hears of the Orangerie in 1929")
	check(gv.solid_prop_at(Vector2i(33, 7), "1925"), "the war memorial stands in the way")


## Day 126: the guest story Left Bank takes you through the new quarters in 1925.
func test_left_bank_story() -> void:
	Game.new_game("baker", {})
	Game.ui_lock = 0
	check(Plots.current_step("lost_generation").get("id", "") == "letter", "anyone can start Left Bank")
	Game.talk_to("ruth")
	Game.ui_lock = 0
	check(Plots.current_step("lost_generation").get("id", "") == "vavin", "meeting Ruth leads to Montparnasse")
	var found := false
	for a in Careers.actions_at("dome"):
		if a["id"] == "lg_dome":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found, "the story's action is offered at the Dôme, out in Montparnasse")
	check(Plots.current_step("lost_generation").get("id", "") == "room", "and then a room on rue Descartes")
	Game.era_id = "1929"
	var room: Dictionary = {}
	for a in Careers.actions_at("hotel_descartes"):
		if a["id"] == "lg_room":
			room = a
	check(Careers.action_blocker(room) == "Not in this era", "the 1925 story action is greyed out in 1929")
	Game.era_id = "1925"


## Day 127: the Citroën letters, Métro lamps and kiosks light up at night, in their eras.
func test_prop_glow() -> void:
	var SceneMap = load("res://scripts/world/scene_map.gd")
	var NL = load("res://scripts/world/night_lights.gd")
	var m = SceneMap.load_scene("seine")
	var lights = NL.new()
	add_child(lights)
	Game.era_id = "1872"
	lights.setup(m)
	var old: int = lights.count()
	Game.era_id = "1925"
	lights.setup(m)
	check(lights.count() == old + 4, "1925 has the tower's letters and the Métro lamps besides (%d vs %d)" % [lights.count(), old])
	Game.era_id = "1947"
	lights.setup(m)
	check(lights.count() == old + 2, "the Citroën lights are gone by 1947; the Métro lamps remain")
	lights.queue_free()


## Day 129: the 1947 guest story Contact Sheets crosses Les Halles, the Latin Quarter and Montparnasse.
func test_contact_sheets() -> void:
	Game.new_game("beauvoir", {})
	Game.ui_lock = 0
	check(Plots.current_step("contact_sheets").get("id", "") == "flore", "anyone can start Contact Sheets")
	Game.talk_to("odile")
	Game.ui_lock = 0
	var found := false
	for a in Careers.actions_at("halles_market"):
		if a["id"] == "cs_halles":
			found = true
			check(Careers.action_blocker(a) == "", "the dawn shoot is open in 1947")
			Game.do_action(a)
	Game.ui_lock = 0
	check(found, "Odile's dawn shoot is offered at Les Halles")
	check(Plots.current_step("contact_sheets").get("id", "") == "contrescarpe", "then the students on the Contrescarpe")


## Day 130: Paul Cézanne (1872), out to Auvers beside Pissarro; you don't meet yourself there.
func test_cezanne() -> void:
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	check(Game.era_id == "1872" and Game.career_id == "painter", "Cézanne starts as a painter in 1872")
	check(Plots.current_step("cezanne").get("id", "") == "letter", "his story opens with the letter to Aix")
	Game.scene_id = "auvers"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("auvers")
	var names: Array = w.people_here().map(func(d): return d["id"])
	check(names.has("pissarro") and not names.has("cezanne"), "in Auvers you meet Pissarro, not yourself")
	w.queue_free()
	Game.scene_id = "seine"
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["cezanne"]["done"] = true
	Game.plot_state["cezanne_1874"] = {"step": 0, "base": {}, "base_day": 1, "done": true}
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("cz_1874") and ids.has("cz_1906"), "the 1874 show and his death in Aix follow his story")
	Game.ui_lock = 0


## Day 133: Colette (1925): Monte Carlo, Maurice, the end of Chéri.
func test_colette() -> void:
	Game.new_game("colette", {})
	Game.ui_lock = 0
	check(Game.era_id == "1925" and Game.career_id == "writer", "Colette starts as a writer in 1925")
	var found := false
	for a in Careers.actions_at("home"):
		if a["id"] == "co_reviews":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("colette").get("id", "") == "alone", "the Monte Carlo reviews, then writing alone")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["colette"]["done"] = true
	Game.plot_state["colette_1947"] = {"step": 0, "base": {}, "base_day": 1, "done": true}
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("co_1935") and ids.has("co_1954"), "marriage to Maurice and the Palais-Royal follow")
	Game.ui_lock = 0


## Day 134: the 1887 guest story The Iron Tower.
func test_iron_tower() -> void:
	Game.new_game("satie", {})
	Game.ui_lock = 0
	check(Plots.current_step("iron_tower").get("id", "") == "quay", "anyone can start The Iron Tower")
	Game.talk_to("theo_barrault")
	Game.ui_lock = 0
	var found := false
	for a in Careers.actions_at("cafe"):
		if a["id"] == "it_protest":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("iron_tower").get("id", "") == "strike", "the protest, then the riveters' strike (day 201)")
	Plots.choose("iron_tower", "strike", "join")
	Game.ui_lock = 0
	check(Plots.current_step("iron_tower").get("id", "") == "galette", "then Sunday at the Moulin de la Galette")


## Day 135: the 1872 guest story After the Fire.
func test_after_the_fire() -> void:
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	check(Plots.current_step("after_the_fire").get("id", "") == "stall", "anyone can start After the Fire")
	Game.talk_to("jeanne_fabre")
	Game.ui_lock = 0
	var found := false
	for a in Careers.actions_at("bridge"):
		if a["id"] == "af_ruins":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("after_the_fire").get("id", "") == "bread", "the ruins from the bridge, then bread from Les Halles")


## Day 135: unstarted guest stories show in the corner only in their own era.
func test_guest_objectives() -> void:
	Game.new_game("monet", {})
	Game.ui_lock = 0
	var lines: Array = Plots.objective_lines()
	var joined := " ".join(PackedStringArray(lines))
	check(lines[0].begins_with(Data.plots["monet"]["title"]), "your own story comes first")
	check(not joined.contains("Contact Sheets") and not joined.contains("Left Bank"), "no 1947 or 1925 guest stories in 1874")
	Game.era_id = "1947"
	joined = " ".join(PackedStringArray(Plots.objective_lines()))
	check(joined.contains("Contact Sheets"), "in 1947, Contact Sheets shows")
	Game.era_id = "1874"


## Day 137: the 1929 guest story Biguine, down in La Coupole's dance hall.
func test_biguine() -> void:
	Game.new_game("dali", {})
	Game.ui_lock = 0
	check(Plots.current_step("biguine").get("id", "") == "coupole", "anyone can start Biguine")
	Game.talk_to("leon_dorval")
	Game.ui_lock = 0
	check(Plots.current_step("biguine").get("id", "") == "dance", "meeting Léon leads to the dance floor")


## Day 138: the 1874 guest story The Hanging (not for Monet, whose own story covers the show).
func test_the_hanging() -> void:
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	check(Plots.current_step("the_hanging").get("id", "") == "frames", "anyone but Monet can start The Hanging")
	Game.talk_to("jules_frame")
	Game.ui_lock = 0
	Game.era_id = "1874"
	var found := false
	for a in Careers.actions_at("gallery"):
		if a["id"] == "th_hang":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("the_hanging").get("id", "") == "review", "hang the show, then read the review")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	check(not Game.plot_state.has("the_hanging"), "Monet doesn't get it")


## Day 139: Montparnasse in 1971, with the Tour Montparnasse going up.
func test_montparnasse_1971() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("morrison", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("station").map(func(a): return a["to"])
	check(to.has("montparnasse"), "in 1971 the Métro still goes to Vavin")
	check(Data.location_open("coupole", "1971") and not Data.location_open("jockey", "1971"), "La Coupole is still there; the Jockey isn't")
	var SceneMap = load("res://scripts/world/scene_map.gd")
	var m = SceneMap.load_scene("montparnasse")
	check(m.note_near(Vector2i(45, 17), "1971").contains("Tour Montparnasse"), "the tower going up")


## Day 141: the Marais in every era; Hugo's house a museum only from 1903.
func test_marais() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("quay").map(func(a): return a["to"])
	check(to.has("marais"), "you can walk to the Marais from the quay")
	check(not Data.location_open("maison_hugo", "1887") and Data.location_open("maison_hugo", "1925"), "Hugo's house opens as a museum in 1903")
	var SceneMap = load("res://scripts/world/scene_map.gd")
	var m = SceneMap.load_scene("marais")
	check(m.note_near(Vector2i(17, 5), "1887").contains("1885"), "in 1887 no. 6 remembers Hugo's funeral")
	check(m.note_near(Vector2i(44, 15), "1971").contains("American singer"), "in 1971 Morrison is round the corner")


## Day 142: reading street captions counts towards the flâneur memoirs, each caption once.
func test_flaneur() -> void:
	var SN = load("res://scripts/systems/street_notes.gd")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	check(SN.read("A Wallace fountain.") and not SN.read("A Wallace fountain."), "a caption counts once")
	for i in 9:
		SN.read("caption %d" % i)
	check(Game.count("captions_read") == 10, "ten captions read")
	Memoirs.check()
	check(Game.memoirs.has("flaneur"), "the Flâneur memoir")
	Game.ui_lock = 0


## Day 145: Kiki de Montparnasse (1929): the Jockey, Man Ray, the memoirs, the crowning.
func test_kiki() -> void:
	Game.new_game("kiki", {})
	Game.ui_lock = 0
	check(Game.era_id == "1929" and Game.career_id == "bard", "Kiki starts as a singer in 1929")
	var found := false
	for a in Careers.actions_at("jockey"):
		if a["id"] == "kk_sing":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("kiki").get("id", "") == "man_ray", "singing at the Jockey, then Man Ray")
	var names: Array = []
	for d in Data.npcs_in_era("1929"):
		names.append(d["id"])
	check(names.has("kiki"), "Kiki is still in 1929's people list for others to meet")
	var H = load("res://scripts/systems/history.gd")
	Game.plot_state["kiki"]["done"] = true
	Game.plot_state["kiki_1947"] = {"step": 0, "base": {}, "base_day": 1, "done": true}
	var ids: Array = H.due().map(func(c): return c["id"])
	check(ids.has("kk_1953"), "Thiais follows her story")
	Game.ui_lock = 0


## Day 146: Renoir (1874): La Loge, the show, Argenteuil beside Monet.
func test_renoir() -> void:
	Game.new_game("renoir", {})
	Game.ui_lock = 0
	check(Game.era_id == "1874" and Game.career_id == "painter", "Renoir starts as a painter in 1874")
	var found := false
	for a in Careers.actions_at("studio"):
		if a["id"] == "rn_loge":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("renoir").get("id", "") == "show", "La Loge, then the exhibition")
	Game.scene_id = "argenteuil"
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	w.load_scene("argenteuil")
	var names: Array = w.people_here().map(func(d): return d["id"])
	check(names.has("monet") and not names.has("renoir"), "at Argenteuil you paint beside Monet, not yourself")
	w.queue_free()
	Game.scene_id = "seine"


## Day 147: life threads — a bond that drifts and tells its story, letters home that bring
## the allowance, debts that grow until paid.
func test_life_threads() -> void:
	var LT = load("res://scripts/systems/life_threads.gd")
	var TS = load("res://scripts/systems/time_system.gd")
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	check(Game.relationship("rimbaud") >= 40, "Verlaine starts close to Rimbaud")
	Game.last_seen["rimbaud"] = Game.day - 10
	var before := Game.relationship("rimbaud")
	LT.daily()
	check(Game.relationship("rimbaud") < before, "stay away and the bond drifts")
	var cards := []
	var cb := func(t, _b): cards.append(t)
	Events.story_card.connect(cb)
	Game.relationships["rimbaud"] = 61
	Game.last_seen["rimbaud"] = Game.day
	LT.daily()
	check(cards.has("The boy from Charleville"), "a bond beat arrives once the friendship is close")
	LT.daily()
	check(cards.count("The boy from Charleville") == 1, "and only once")
	Events.story_card.disconnect(cb)
	Game.ui_lock = 0
	# The allowance needs a letter between payments.
	var letter := {}
	for a in Careers.actions_at("home"):
		if a.get("special", "") == "life_letter":
			letter = a
	check(not letter.is_empty(), "a letter home is offered at home")
	Game.day = 7
	var m := Game.money
	LT.daily()
	check(Game.money > m, "the first payment comes")
	Game.day = 14
	m = Game.money
	LT.daily()
	check(is_equal_approx(Game.money, m), "no letter, no money")
	Game.do_action(letter)
	Game.ui_lock = 0
	Game.day = 21
	m = Game.money
	LT.daily()
	check(Game.money > m, "write, and it comes again")
	# Monet's debts grow weekly and can be paid off.
	Game.new_game("monet", {})
	Game.ui_lock = 0
	var t: Dictionary = Data.life_threads["monet"][1]
	var owed: int = LT.debt(t)
	check(owed == 150, "Monet starts 150 ₣ in debt")
	Game.day = 7
	LT.daily()
	check(LT.debt(t) > owed, "the debt grows each week")
	Game.money = 1000.0
	var pay := {}
	for a in Careers.actions_at("home"):
		if a.get("special", "") == "life_pay":
			pay = a
	Game.do_action(pay)
	Game.ui_lock = 0
	check(LT.debt(t) == 0 and Game.count("debts_cleared") == 1, "paid off in full")
	check(LT.journal_section().contains("Camille"), "the journal shows the bond")


## Day 149: later chapters wait for the first story, then play in their own era.
func test_later_chapters() -> void:
	Game.new_game("monet", {})
	Game.ui_lock = 0
	check(Game.plot_state.has("monet_1925"), "Monet has a later chapter")
	check(not Plots._shows_now("monet_1925"), "it stays hidden until Argenteuil is finished")
	Game.plot_state["monet"]["done"] = true
	Game.bump("plot_done:monet")
	Game.era_id = "1925"
	Game.day += 1
	Plots.check()
	Game.ui_lock = 0
	check(Plots._shows_now("monet_1925"), "finished in 1874, the chapter shows in 1925")
	check(Plots.current_step("monet_1925").get("id", "") == "giverny", "arriving in 1925 opens Giverny")
	var linked: bool = Data.npcs.get("monet_old", {}).get("character", "") == "monet"
	check(linked, "old Monet at Giverny is you, so you never meet yourself")
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	Game.plot_state["cezanne"]["done"] = true
	Game.bump("plot_done:cezanne")
	Game.era_id = "1874"
	Plots.check()
	Game.ui_lock = 0
	var found := false
	for a in Careers.actions_at("gallery"):
		if a["id"] == "cz74_hung":
			found = true
			Game.do_action(a)
	Game.ui_lock = 0
	check(found and Plots.current_step("cezanne_1874").get("id", "") == "critics", "see your pictures hung, then read the papers")


## Day 150: Montmartre in 1925 for Valadon's later chapter; Colette and Picasso in 1947.
func test_later_chapters_2() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("valadon", {})
	Game.ui_lock = 0
	Game.plot_state["valadon"]["done"] = true
	Game.bump("plot_done:valadon")
	Game.era_id = "1925"
	Plots.check()
	Game.ui_lock = 0
	check(Plots.current_step("valadon_1925").get("id", "") == "cortot", "Valadon's chapter opens in 1925")
	var to: Array = ST.actions_at("station").map(func(a): return a["to"])
	check(to.has("montmartre"), "Montmartre is reachable in 1925")
	for a in ST.actions_at("station"):
		if a["to"] == "montmartre":
			check(String(a["label"]).begins_with("Métro"), "by Métro in 1925, not the omnibus")
	check(Data.location_name("maquis", "1925") == "12 rue Cortot", "the maquis slot is rue Cortot in 1925")
	var walk: Dictionary = {}
	for a in Careers.actions_at("maquis"):
		if a["id"] == "maquis_walk":
			walk = a
	check(walk.is_empty() or Careers.action_blocker(walk) == "Not in this era", "the old maquis paths are gone by 1925")
	Game.new_game("colette", {})
	Game.ui_lock = 0
	Game.plot_state["colette"]["done"] = true
	Game.bump("plot_done:colette")
	Game.era_id = "1947"
	Plots.check()
	Game.ui_lock = 0
	var wrote := 0
	for i in 3:
		for a in Careers.actions_at("home"):
			if a["id"] == "co47_write":
				Game.needs["energy"] = 100.0
				Game.do_action(a)
				wrote += 1
		Game.ui_lock = 0
	check(wrote == 3 and Plots.current_step("colette_1947").get("id", "") == "raft", "three days at the window, then the raft (day 206)")
	Plots.choose("colette_1947", "raft", "memories")
	Plots.check()
	Game.ui_lock = 0
	check(Plots.current_step("colette_1947").get("id", "") == "maurice", "after the raft's decision, Maurice")
	Game.new_game("picasso", {})
	Game.ui_lock = 0
	check(Game.plot_state.has("picasso_1947") and not Plots._shows_now("picasso_1947"), "Picasso's 1947 chapter waits for 1925")


## Day 151: life threads keep to their eras; Renoir, Verlaine, Beauvoir and Sartre go on.
func test_later_chapters_3() -> void:
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	var kinds: Array = LT.threads().map(func(t): return t.get("npc", t.get("from", "")))
	check(kinds.has("camille") and not kinds.has("blanche"), "in 1874 Monet has Camille, not Blanche")
	Game.era_id = "1925"
	kinds = LT.threads().map(func(t): return t.get("npc", t.get("from", "")))
	check(not kinds.has("camille") and kinds.has("blanche"), "in 1925 Camille is long dead; Blanche keeps house")
	check(not LT.threads().any(func(t): return t.get("kind", "") == "debt"), "no Argenteuil debts at Giverny")
	LT.daily()
	check(Game.relationship("blanche") >= 70, "a thread that starts in a later chapter sets itself up")
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	Game.era_id = "1887"
	var v87: Array = LT.threads().map(func(t): return t.get("npc", t.get("kind", "")))
	check(not v87.has("rimbaud") and not v87.has("allowance") and v87 == ["vanier"], "in 1887 his mother is dead and Rimbaud is in Africa; there's Vanier, his publisher (%s)" % [v87])
	Game.plot_state["verlaine"]["done"] = true
	Game.bump("plot_done:verlaine")
	Plots.check()
	Game.ui_lock = 0
	check(Plots.current_step("verlaine_1887").get("id", "") == "vanier", "Verlaine's 1887 chapter opens with Vanier")
	Game.new_game("beauvoir", {})
	Game.ui_lock = 0
	Game.era_id = "1971"
	check(Data.npc_home("sartre").get("address", "") == "222 boulevard Raspail", "Sartre lives on boulevard Raspail by 1971")
	var line: String = Game.talk_to("sartre")
	Game.ui_lock = 0
	check(not Data.npcs["sartre"]["lines"].has(line), "and doesn't talk as if it were 1947")
	check(LT.threads().size() == 1, "the bond with Sartre carries on into 1971")


## Day 152: choices last: threads, later chapters and what people say remember them.
func test_lasting_choices() -> void:
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	var allowance := func() -> int:
		for t in LT.threads():
			if t.get("kind", "") == "allowance":
				return int(t["amount"])
		return -1
	check(allowance.call() == 30, "the full allowance before you tell")
	Game.set_flag("cezanne:tell")
	check(allowance.call() == 15, "tell your father, and the allowance is halved for good")
	var step: Dictionary = {}
	for st in Data.plots["cezanne_1874"]["steps"]:
		if st["id"] == "arrive":
			step = st
	check(Plots.text(step, "intro").contains("half what it was"), "the 1874 chapter remembers")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	Game.set_flag("monet:hold_out")
	var line: String = Game.talk_to("camille")
	Game.ui_lock = 0
	var held: Array = []
	for v in Data.npcs["camille"]["lines_if"]:
		if v["flag"] == "monet:hold_out":
			held = v["lines"]
	check(held.has(line) or Plots.dialogue_override("camille") != "", "Camille remembers you refused to sell")


## Day 153: Rimbaud and Kiki get choices that last.
func test_lasting_choices_2() -> void:
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("kiki", {})
	Game.ui_lock = 0
	Game.plot_state["kiki"]["step"] = 1
	check(Plots.current_step("kiki").get("id", "") == "man_ray", "Kiki reaches Man Ray")
	check(Plots.pending_choices().size() == 1, "and has to choose how it ends")
	Plots.choose("kiki", "man_ray", "grace")
	Game.ui_lock = 0
	var drift := -1
	for t in LT.threads():
		if t.get("npc", "") == "man_ray":
			drift = int(t["drift"])
	check(drift == 1, "letting him go gracefully keeps the friendship")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	Game.set_flag("rimbaud:mathilde")
	var step: Dictionary = {}
	for st in Data.plots["rimbaud"]["steps"]:
		if st["id"] == "leave":
			step = st
	check(Plots.text(step, "outro").begins_with("You told him to go home"), "the ending remembers you sent him home")


## Day 154: openings and endings that follow earlier choices (Satie, Baker, Stein).
func test_lasting_choices_3() -> void:
	Game.new_game("satie", {})
	Game.ui_lock = 0
	var step: Dictionary = {}
	for st in Data.plots["satie"]["steps"]:
		if st["id"] == "gymnopedies":
			step = st
	check(Plots.text(step, "intro").begins_with("Three slow dances"), "no choice yet: the plain opening")
	Game.set_flag("satie:gymno")
	check(Plots.text(step, "intro").contains("gymnopédiste"), "call yourself a gymnopédiste, then write some")


## Day 155: more openings that follow earlier choices (Van Gogh, Hemingway, Fitzgerald, Dalí, Picasso).
func test_lasting_choices_4() -> void:
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	var step: Dictionary = {}
	for st in Data.plots["van_gogh"]["steps"]:
		if st["id"] == "south":
			step = st
	Game.set_flag("van_gogh:stay")
	check(Plots.text(step, "intro").begins_with("You kept your promise to Theo"), "staying with Theo changes how Paris ends")


## Day 157: choices inside later chapters (Monet 1925, Valadon 1925).
func test_chapter_choices() -> void:
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("valadon", {})
	Game.ui_lock = 0
	Game.era_id = "1925"
	Game.plot_state["valadon_1925"]["step"] = 2
	check(Plots.current_step("valadon_1925").get("id", "") == "maurice", "at the Maurice step")
	Plots.choose("valadon_1925", "maurice", "free")
	Game.ui_lock = 0
	var drift := -1
	for t in LT.threads():
		if t.get("npc", "") == "utrillo":
			drift = int(t["drift"])
	check(drift == 1, "leave the door open and Maurice stays closer")
	check(Game.has_flag("valadon_1925:free"), "the choice is remembered")


## Day 159: deeper first stories (Verlaine, Renoir, Colette).
func test_deeper_1() -> void:
	var ids := func(pid: String) -> Array:
		return Data.plots[pid]["steps"].map(func(st): return st["id"])
	check(ids.call("verlaine").has("corner") and ids.call("verlaine").has("periigueux"), "Verlaine sits for Fantin-Latour and Mathilde leaves him")
	check(ids.call("renoir").has("drouot"), "Renoir prepares for the Drouot auction")
	check(ids.call("colette").has("lea"), "Colette plays Léa")
	Game.new_game("renoir", {})
	Game.ui_lock = 0
	Game.plot_state["renoir"]["step"] = 1
	Plots.choose("renoir", "show", "sell")
	Game.ui_lock = 0
	check(Game.has_flag("renoir:sell"), "selling La Loge is remembered")


## Day 160: deeper first stories (Kiki, Baker).
func test_deeper_2() -> void:
	var ids := func(pid: String) -> Array:
		return Data.plots[pid]["steps"].map(func(st): return st["id"])
	check(ids.call("kiki").has("studios") and ids.call("kiki").has("broca"), "Kiki poses for painters and meets Henri Broca")
	check(ids.call("baker").has("grand_duc") and ids.call("baker").has("simenon"), "Baker hears Bricktop and meets Simenon")
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("kiki", {})
	Game.ui_lock = 0
	Game.set_flag("kiki:own")
	var rate := -1.0
	for t in LT.threads():
		if t.get("kind", "") == "debt":
			rate = float(t["interest"])
	check(is_equal_approx(rate, 0.02), "keeping your own money slows the rent debt")


## Day 161: deeper first stories (Rimbaud, Monet).
func test_deeper_3() -> void:
	var ids: Array = Data.plots["rimbaud"]["steps"].map(func(st): return st["id"])
	check(ids.find("charleville") == ids.find("leave") - 1, "Charleville comes just before leaving Paris")
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	Game.set_flag("monet:manet")
	var rate := -1.0
	for t in LT.threads():
		if t.get("kind", "") == "debt":
			rate = float(t["interest"])
	check(is_equal_approx(rate, 0.02), "Manet's loan slows the Argenteuil debts")
	check(Data.plots["monet"]["steps"].any(func(st): return st["id"] == "boat"), "Monet paints from his studio boat")


## Day 162: deeper first stories (Lautrec, Cézanne, Satie).
func test_deeper_4() -> void:
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("lautrec", {})
	Game.ui_lock = 0
	Game.set_flag("lautrec:truth")
	var needs_letter := true
	for t in LT.threads():
		if t.get("kind", "") == "allowance":
			needs_letter = bool(t["needs_letter"])
	check(not needs_letter, "tell your mother the truth and the money comes without letters")
	var last: Dictionary = Data.plots["lautrec"]["steps"][-1]
	check(last["id"] == "moulin" and String(last["outro"]).contains("Malromé"), "Lautrec's story ends with what came next")
	var sat: Array = Data.plots["satie"]["steps"].map(func(st): return st["id"])
	check(sat.find("latour") == sat.find("gymnopedies") - 1, "the poem comes just before the Gymnopédies")


## Day 163: deeper first stories (Valadon, Van Gogh, Stein).
func test_deeper_5() -> void:
	var has := func(pid: String, sid: String) -> bool:
		return Data.plots[pid]["steps"].any(func(st): return st["id"] == sid)
	check(has.call("valadon", "bathers") and has.call("van_gogh", "tanguy_portrait") and has.call("stein", "composition"), "new scenes for Valadon, Van Gogh and Stein")
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	Game.set_flag("van_gogh:leave")
	var line: String = Game.talk_to("agostina")
	Game.ui_lock = 0
	check(line.contains("kind one") or Plots.dialogue_override("agostina") != "", "Agostina remembers you left her the pictures")


## Day 165: deeper first stories (Hemingway, Fitzgerald, Picasso).
func test_deeper_6() -> void:
	var has := func(pid: String, sid: String) -> bool:
		return Data.plots[pid]["steps"].any(func(st): return st["id"] == sid)
	check(has.call("hemingway", "pound") and has.call("fitzgerald", "egorova") and has.call("picasso", "doucet"), "new scenes for Hemingway, Fitzgerald and Picasso")
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.new_game("fitzgerald", {})
	Game.ui_lock = 0
	Game.set_flag("fitzgerald:doubt")
	var drift := -1
	for t in LT.threads():
		if t.get("npc", "") == "zelda":
			drift = int(t["drift"])
	check(drift == 3, "doubting Zelda's dancing strains the marriage")


## Day 165: deeper first stories (Dalí, Beauvoir, Sartre). Every life now has fuller scenes.
func test_deeper_7() -> void:
	var has := func(pid: String, sid: String) -> bool:
		return Data.plots[pid]["steps"].any(func(st): return st["id"] == sid)
	check(has.call("dali", "noailles") and has.call("beauvoir", "tabou") and has.call("sartre", "pope"), "new scenes for Dalí, Beauvoir and Sartre")
	var step: Dictionary = Data.plots["dali"]["steps"].filter(func(st): return st["id"] == "goemans")[0]
	Game.new_game("dali", {})
	Game.ui_lock = 0
	Game.set_flag("dali:shy")
	check(Plots.text(step, "intro").contains("shy young Catalan"), "Goemans's show opens with how you behaved at the Noailles'")


## Day 169: Annie Kerlan, an invented 1960s folk singer, playable in 1971.
func test_kerlan() -> void:
	Game.new_game("kerlan", {})
	Game.ui_lock = 0
	check(Game.era_id == "1971" and Game.career_id == "bard", "Annie starts as a singer in 1971")
	check(Data.characters["kerlan"].get("invented", false), "her life is marked as invented")
	check(Plots.current_step("kerlan").get("id", "") == "cellar", "her story opens in the Contrescarpe cellar")
	var LT = load("res://scripts/systems/life_threads.gd")
	Game.set_flag("kerlan:english")
	var drift := -1
	for t in LT.threads():
		if t.get("npc", "") == "yann":
			drift = int(t["drift"])
	check(drift == 3, "singing in English for the big label strains things with Yann")


## Day 170: Montmartre has its own layout in 1925; other eras keep the old one.
func test_montmartre_1925_map() -> void:
	var SceneMap = load("res://scripts/world/scene_map.gd")
	Game.era_id = "1887"
	var old = SceneMap.load_scene("montmartre")
	check(old.char_at(Vector2i(0, 16)) == "v", "in 1887 the maquis gardens run down the slope")
	Game.era_id = "1925"
	var m = SceneMap.load_scene("montmartre")
	check(m.char_at(Vector2i(0, 16)) == "r" and m.char_at(Vector2i(10, 21)) == ".", "in 1925 villas and avenue Junot stand where the maquis was")
	check(m.spots().values().has("maquis") or m.spots().has("maquis") or m.rows[22].contains("K"), "rue Cortot's garden is still there to walk into")
	check(m.width() == old.width() and m.height() == old.height(), "same size, so everyone still finds their way")
	check(m.props.any(func(p): return p.get("kind", "") == "sacre_coeur" and SceneMap.prop_in_era(p, "1925")), "the Sacré-Cœur stands finished in 1925")
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	Game.era_id = "1887"
	w.load_scene("montmartre")
	Game.era_id = "1925"
	w._on_era_changed("1925")
	check(w.scene.char_at(Vector2i(0, 16)) == "r", "changing era redraws the Butte")
	var p := Node2D.new()
	w.player = p
	Game.era_id = "1887"
	w._on_era_changed("1887")
	p.position = Vector2(2 * w.T + 8, 17 * w.T + 8)   # the old gardens, a house in 1925
	Game.era_id = "1925"
	w._on_era_changed("1925")
	check(not w.is_solid_at(p.position), "the player is never left standing inside a new wall")
	w.player = null
	p.free()
	w.queue_free()


## Day 171: Satie's later chapter, 1925.
func test_satie_1925() -> void:
	Game.new_game("satie", {})
	Game.ui_lock = 0
	check(Game.plot_state.has("satie_1925") and not Plots._shows_now("satie_1925"), "Satie's 1925 chapter waits for his first story")
	Game.plot_state["satie"]["done"] = true
	Game.bump("plot_done:satie")
	Game.era_id = "1925"
	Plots.check()
	Game.ui_lock = 0
	check(Plots.current_step("satie_1925").get("id", "") == "relache", "in 1925 it opens with Relâche")
	var last: Dictionary = Data.plots["satie_1925"]["steps"][-1]
	Game.set_flag("satie_1925:key")
	check(Plots.text(last, "outro").contains("Milhaud already knew"), "the ending remembers who had the key")


## Day 174: every life's stories can be played through by a bot; report dead ends and slow steps.
func test_playthroughs() -> void:
	var PT = load("res://tests/playthrough.gd")
	check(PT != null and PT.can_instantiate(), "the playthrough bot loads")
	if PT == null or not PT.can_instantiate():
		return
	for cid in Data.characters:
		if cid == "custom" or Data.characters[cid].get("hidden", false):
			continue
		var r: Dictionary = PT.run(cid)
		print("PLAYTHROUGH %s days=%s slow=%s dead=%s unfinished=%s" % [cid, str(r["plots"]), str(r["slow"]), str(r["dead_ends"]), str(r["unfinished"])])
		check(r["unfinished"].is_empty(), "%s: every story can be finished" % cid)


## Day 175: life places — backstage for singers, the printing works for writers and poets.
func test_life_places() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	var SceneMap = load("res://scripts/world/scene_map.gd")
	Game.new_game("baker", {})
	Game.ui_lock = 0
	var to: Array = ST.actions_at("cabaret").map(func(a): return a["to"])
	check(to.has("backstage"), "a singer can go backstage from the cabaret")
	check(not ST.reachable("printworks"), "but the printing works isn't hers")
	check(Data.location_name("stage", "1925") == "The Théâtre des Champs-Élysées", "Baker's stage is the Champs-Élysées at first")
	Game.bump("step_done:baker:folies")
	check(Data.location_name("stage", "1925") == "The Folies Bergère", "and the Folies Bergère once she tops the bill there")
	var m = SceneMap.load_scene("backstage")
	check(m.props.any(func(p): return p.get("lives", []).has("baker") and SceneMap.prop_in_era(p, "1925")), "her Folies poster is up backstage")
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	check(ST.reachable("printworks") and not ST.reachable("backstage"), "a writer goes to the printer's, not backstage")
	check(Data.location_name("editor_office", "1925").contains("Three Mountains"), "Hemingway's editor is Bill Bird's press")
	Game.new_game("satie", {})
	Game.ui_lock = 0
	Game.era_id = "1925"
	check(Data.location_name("stage", "1925") == "The Théâtre des Champs-Élysées", "Satie's 1925 stage is where Relâche opened")
	Game.era_id = "1887"
	check(Data.location_name("stage", "1887") == "Le Chat Noir's stage", "and in 1887 it's the Chat Noir")
	# the academy for painters (and Valadon, who posed there), Drouot for patrons, dealers, Monet and Renoir
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	check(ST.reachable("academy") and not ST.reachable("salesroom"), "Van Gogh can walk to the academy, not to Drouot")
	check(Data.location_name("critique_room", "1887") == "Cormon's Saturday critique", "and it's Cormon's studio")
	Game.new_game("stein", {})
	Game.ui_lock = 0
	check(ST.reachable("salesroom") and not ST.reachable("academy"), "Stein goes to the auction rooms")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	check(ST.reachable("salesroom") and ST.reachable("academy"), "Monet can go to both: he sold at Drouot in 1875")
	# day 177: the places have their people, by era
	var World = load("res://scripts/world/world.gd")
	var w = World.new()
	add_child(w)
	Game.era_id = "1874"
	w.load_scene("salesroom")
	var ids: Array = w.people_here().map(func(d): return d["id"])
	check(ids.has("pillet") and ids.has("durand_ruel"), "the auctioneer and Durand-Ruel are at Drouot in 1874")
	Game.era_id = "1947"
	w.load_scene("seine")
	w.load_scene("printworks")
	ids = w.people_here().map(func(d): return d["id"])
	check(ids.has("gallimard") and not ids.has("pillet"), "Gallimard at the printer's in 1947, and nobody from another era")
	w.queue_free()


## Day 178: places from the lives themselves: the hospital, Cadaqués, Pamplona.
func test_life_places_3() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	check(ST.reachable("pamplona") and not ST.reachable("cadaques"), "Hemingway can take the train to Pamplona, not to Cadaqués")
	check(Data.plots["hemingway"]["steps"].any(func(st): return st["id"] == "pamplona"), "and his story sends him there")
	Game.new_game("dali", {})
	Game.ui_lock = 0
	check(ST.reachable("cadaques") and not ST.reachable("pamplona"), "Dalí goes home to Cadaqués")
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	check(not ST.reachable("hospital"), "Verlaine in 1872 has no hospital to go to")
	Game.era_id = "1887"
	check(ST.reachable("hospital") and Data.location_name("ward", "1887") == "The ward at Broussais", "in 1887 he has Broussais")
	Game.new_game("satie", {})
	Game.ui_lock = 0
	Game.era_id = "1925"
	check(ST.reachable("hospital") and Data.location_name("ward", "1925") == "A private room at Saint-Joseph", "Satie's last hospital is Saint-Joseph")


## Day 179: life places 4. Asnières, London, the Riviera, and Chicago only if Beauvoir went.
func test_life_places_4() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	check(ST.reachable("asnieres") and not ST.reachable("london"), "Van Gogh can walk out to Asnières")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	check(ST.reachable("london"), "Rimbaud can take the boat train to London")
	check(Data.plots["verlaine"]["steps"][-1]["id"] == "london", "and Verlaine's story ends there")
	Game.new_game("fitzgerald", {})
	Game.ui_lock = 0
	check(ST.reachable("riviera") and not ST.reachable("chicago"), "Fitzgerald can go south to the Riviera")
	Game.new_game("beauvoir", {})
	Game.ui_lock = 0
	check(not ST.reachable("chicago"), "Chicago waits until Beauvoir decides to go to America")
	Game.set_flag("beauvoir:go")
	check(ST.reachable("chicago"), "after she goes, she can fly back to Chicago")
	Game.new_game("beauvoir", {})
	Game.ui_lock = 0
	Game.set_flag("beauvoir:stay")
	check(not ST.reachable("chicago"), "if she stays in Paris, there is no Chicago")


## Day 181: life places 5. Arcueil, Saint-Bernard, Malromé, Belley.
func test_life_places_5() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	for pair in [["satie", "1925", "arcueil"], ["valadon", "1925", "saint_bernard"], ["lautrec", "1887", "malrome"], ["stein", "1925", "belley"]]:
		Game.new_game(pair[0], {})
		Game.ui_lock = 0
		Game.era_id = pair[1]
		check(ST.reachable(pair[2]), "%s can go to %s" % [pair[0], pair[2]])
	Game.new_game("monet", {})
	Game.ui_lock = 0
	check(not ST.reachable("malrome") and not ST.reachable("belley"), "and Monet can't")


## Day 182: skill gates, Sims-style. A locked option can't be taken until the skill is there;
## story steps wait on the right skill; every skill can be practised at home.
func test_skill_gates() -> void:
	var SG = load("res://scripts/systems/skill_gates.gd")
	Game.new_game("lautrec", {})
	Game.ui_lock = 0
	check(SG.met({"painting": 5}) and not SG.met({"painting": 6}), "Lautrec starts at Painting 5")
	check(SG.missing({"painting": 6}) == "Painting 6 (you: 5)", "a locked option says what it needs and where you are")
	check(SG.text({"charm": 4, "prose": 3}) == "Charm 4, Prose 3", "requirements read naturally")
	var step: Dictionary = {}
	for st in Data.plots["lautrec"]["steps"]:
		if st["id"] == "brussels":
			step = st
	var centre: Dictionary = step["choices"].filter(func(c): return c["id"] == "centre")[0]
	check(not SG.choice_open(centre), "the Les XX option is locked at Painting 5")
	Game.skills_xp["painting"] = Leveling.xp_for_level(6)
	check(SG.choice_open(centre), "and opens at Painting 6")
	# the engine refuses a locked choice even if asked directly
	Game.new_game("lautrec", {})
	Game.ui_lock = 0
	check(Plots.choose("lautrec", "brussels", "centre") == "", "a locked or not-yet-reached choice does nothing")
	# step gates
	var gated := 0
	for pid in Data.plots:
		for st in Data.plots[pid]["steps"]:
			for c in st.get("conditions", []):
				if c.get("type", "") == "skill":
					gated += 1
	check(gated >= 60, "stories gate on skills throughout (%d gates)" % gated)
	# practice at home for every skill
	for s in Game.SKILL_KEYS:
		var found := false
		for a in Game.actions_at("home"):
			if int(a.get("xp", {}).get(s, 0)) > 0:
				found = true
		check(found, "%s can be practised at home" % s)
	# the journal shows your level against the gate
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	check(Plots.cond_progress("hemingway", {"type": "skill", "skill": "prose", "level": 6, "label": "Prose level 6"}).ends_with("(you: 4)"), "the journal shows where you are")


## Day 185: skill unlocks open at levels 3, 5 and 7 of every skill, hidden until you're close.
func test_skill_unlocks() -> void:
	var SG = load("res://scripts/systems/skill_gates.gd")
	for s in Game.SKILL_KEYS:
		var lv: Array = SG.all_unlocks().filter(func(u): return u["skill"] == s).map(func(u): return u["level"])
		check(lv.has(3) and lv.has(5) and lv.has(7), "%s opens something at 3, 5 and 7" % s)
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	var col: Dictionary = {}
	var ghost: Dictionary = {}
	for a in Game.actions_at("bookshop"):
		if a["id"] == "prose_column":
			col = a
	for a in Game.actions_at("home"):
		if a["id"] == "prose_ghost":
			ghost = a
	check(Careers.action_blocker(col) == "", "Hemingway (Prose 4) can write a column")
	check(not SG.unlock_visible(ghost), "ghost-writing (Prose 7) is hidden three levels away")
	Game.skills_xp["prose"] = Leveling.xp_for_level(5)
	check(SG.unlock_visible(ghost) and Careers.action_blocker(ghost) != "", "at Prose 5 it shows, locked")
	Game.skills_xp["prose"] = Leveling.xp_for_level(7)
	check(Careers.action_blocker(ghost) == "", "and opens at Prose 7")
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	var salon: Dictionary = {}
	for a in Game.actions_at("salon"):
		if a["id"] == "charm_court":
			salon = a
	for a in Game.actions_at("cafe"):
		if a["id"] == "charm_court":
			salon = a
	check(not SG.unlock_visible(salon), "Van Gogh (Charm 1) doesn't see holding court (Charm 7) at all")
	check(SG.next_unlock("charm").get("level", 0) == 3, "his next Charm unlock is at 3")
	check(SG.unlocks_at("charm", 3).size() >= 1, "level 3 opens something")


## Day 186: mood changes how fast you learn.
func test_learning_mood() -> void:
	Game.new_game("monet")
	Game.ui_lock = 0
	Game.needs["inspiration"] = 50.0
	Game.needs["energy"] = 80.0
	Game.needs["hunger"] = 80.0
	check(Leveling.learning()["rate"] == 1.0, "an ordinary day: normal learning")
	var x0 := int(Game.skills_xp.get("prose", 0))
	Game.add_skill_xp("prose", 40)
	check(int(Game.skills_xp["prose"]) - x0 == 40, "40 xp is 40 xp")
	Game.needs["inspiration"] = 90.0
	x0 = int(Game.skills_xp["prose"])
	Game.add_skill_xp("prose", 40)
	check(int(Game.skills_xp["prose"]) - x0 == 50, "inspired: a quarter more")
	Game.needs["inspiration"] = 50.0
	Game.needs["energy"] = 10.0
	Game.needs["hunger"] = 5.0
	x0 = int(Game.skills_xp["prose"])
	Game.add_skill_xp("prose", 40)
	check(int(Game.skills_xp["prose"]) - x0 == 24, "exhausted and hungry: much less")
	check(String(Leveling.learning()["why"]).contains("exhausted"), "and the game says why")


## Day 187: decisions can also open with friendship ("rel:zola": 40).
func test_friendship_gates() -> void:
	var SG = load("res://scripts/systems/skill_gates.gd")
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	Game.relationships["zola"] = 10
	check(not SG.met({"rel:zola": 40}), "not yet close enough to Zola")
	check(SG.missing({"rel:zola": 40}) == "Friendship with Émile Zola 40 (you: 10)", "the lock says who and how close")
	Game.relationships["zola"] = 45
	check(SG.met({"rel:zola": 40}), "close enough now")
	var opts: Array = []
	for st in Data.plots["cezanne"]["steps"]:
		if st["id"] == "letter":
			opts = st["choices"]
	var loan: Dictionary = opts.filter(func(c): return c["id"] == "zola_loan")[0]
	check(SG.choice_open(loan), "so Zola's loan is on offer")
	check(SG.story_needs().keys().all(func(k): return not String(k).begins_with("rel:")), "friendships stay off the Skills page")


## Day 189: promotions need skills, Sims-style, and wait until you have them.
func test_promotion_skills() -> void:
	Game.new_game("rimbaud", {})   # poet, rank 2, Poetry 4, Charm 1
	Game.ui_lock = 0
	Careers.add_xp(Careers.rank_threshold("poet", 3) - Game.career_xp)
	check(Game.career_rank == 3, "rank 3 needs Poetry 2: Rimbaud has it")
	Careers.add_xp(Careers.rank_threshold("poet", 4) - Game.career_xp)
	check(Game.career_rank == 3, "rank 4 needs Charm 2: the promotion waits")
	check(Careers.promotion_waiting(), "the game knows it's waiting")
	check(Careers.promotion_blocker() == "Charm 2 (you: 1)", "and says what for")
	check(Game.has_flag("promo_wait:3"), "and told the player once")
	Game.add_skill_xp("charm", Leveling.xp_for_level(2) - int(Game.skills_xp.get("charm", 0)))
	check(Game.career_rank == 4, "the moment Charm reaches 2, the promotion comes through")
	for cid in Data.careers:
		var ranks: Array = Data.career(cid).get("ranks", [])
		check(ranks.size() >= 4 and ranks[3].get("skills", {}).size() == 2, "%s rank 4 needs craft and a second skill" % cid)
	for ch in Data.characters:
		var c: Dictionary = Data.characters[ch]
		if c.get("career", "") == "" or not c.has("rank"):
			continue
		var r: Dictionary = Data.career(c["career"])["ranks"][int(c["rank"]) - 1]
		var ok := true
		for sk in r.get("skills", {}):
			if int(c.get("skills", {}).get(sk, 0)) < int(r["skills"][sk]):
				ok = false
		check(ok, "%s already has the skills for the rank they start at" % ch)


## Day 190: the Skill book (the journal's Skills tab) gathers everything about skills.
func test_skill_book() -> void:
	var SB = load("res://scripts/systems/skill_book.gd")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	var t: String = SB.text()
	check(t.contains("Skill book") and t.contains("Poetry") and t.contains("Charm"), "every skill is in the book")
	check(t.contains("✓ 3 Write verses to order"), "Rimbaud (Poetry 4) has opened verses to order")
	check(t.contains("🔒 7 Write the long poem"), "and sees the long poem still locked")
	Careers.add_xp(Careers.rank_threshold("poet", 4) - Game.career_xp)
	check(SB.text().contains("your next promotion needs 2"), "a waiting promotion shows under Charm")
	check(SB.text().contains("xp to"), "with how far to the next level")


## Day 191: mentors. A friend who teaches gives a lesson: once a day, never past their level.
func test_mentors() -> void:
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	Game.relationships["pissarro"] = 10
	var opt: Array = Relationships.options("pissarro").filter(func(o): return o[0] == "lesson")
	check(opt.size() == 1 and not opt[0][2] and opt[0][3] == "needs friendship 30", "Pissarro teaches friends only")
	Game.relationships["pissarro"] = 40
	opt = Relationships.options("pissarro").filter(func(o): return o[0] == "lesson")
	check(opt[0][2], "a friend can ask for a lesson")
	var before := int(Game.skills_xp.get("painting", 0))
	Relationships.act("lesson", "pissarro")
	check(int(Game.skills_xp["painting"]) > before, "the lesson teaches painting")
	opt = Relationships.options("pissarro").filter(func(o): return o[0] == "lesson")
	check(not opt[0][2] and opt[0][3] == "one lesson a day", "one lesson a day")
	Game.day += 1
	Game.skills_xp["painting"] = Leveling.xp_for_level(8)
	opt = Relationships.options("pissarro").filter(func(o): return o[0] == "lesson")
	check(not opt[0][2] and opt[0][3] == "nothing left to teach you", "nobody teaches past their own level")
	var teachers := 0
	for n in Data.npcs:
		if Data.npcs[n].has("teaches"):
			teachers += 1
	check(teachers >= 15, "plenty of teachers across the eras (%d)" % teachers)


## Day 194: later chapters 3. Rimbaud 1874, Hemingway 1929, Fitzgerald 1929, Stein 1929, Baker 1947.
func test_later_chapters_day194() -> void:
	for pair in [["rimbaud_1874", "rimbaud", "1874"], ["hemingway_1929", "hemingway", "1929"], ["fitzgerald_1929", "fitzgerald", "1929"], ["stein_1929", "stein", "1929"], ["baker_1947", "baker", "1947"]]:
		var p: Dictionary = Data.plots[pair[0]]
		check(p.get("character", "") == pair[1] and p.get("after", "") == pair[1] and p.get("era", "") == pair[2], "%s follows %s's first story, in %s" % pair)
	check(not Data.npcs["verlaine"]["eras"].has("1874"), "Verlaine is in prison in 1874, not in Paris or London")
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("baker", {})
	Game.ui_lock = 0
	Game.era_id = "1947"
	check(ST.reachable("milandes"), "Baker can go to Les Milandes in 1947")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	Game.era_id = "1874"
	check(ST.reachable("london"), "and Rimbaud back to London in 1874")


## Day 201: Kiki's later chapter, 1947 (Queen without a Court; creative choice #8).
func test_kiki_1947() -> void:
	var p: Dictionary = Data.plots["kiki_1947"]
	check(p["character"] == "kiki" and p["after"] == "kiki" and p["era"] == "1947", "Kiki's later chapter follows her first story, in 1947")
	check(Data.npcs["odile"]["eras"].has("1947"), "the photographer Odile is there to meet her")
	check(not Data.npcs["man_ray"]["eras"].has("1947"), "Man Ray is in Hollywood, not Paris, in 1947")


## Day 202: Dalí's later chapter, 1971, and the Meurice (creative choice #9).
func test_dali_1971() -> void:
	var p: Dictionary = Data.plots["dali_1971"]
	check(p["character"] == "dali" and p["after"] == "dali" and p["era"] == "1971", "Dalí's later chapter follows his first story, in 1971")
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("dali", {})
	Game.ui_lock = 0
	Game.era_id = "1971"
	check(ST.reachable("meurice"), "Dalí can go to the Meurice in 1971")
	Game.new_game("kerlan", {})
	Game.ui_lock = 0
	check(not ST.reachable("meurice"), "but it's his place, not Annie Kerlan's")


## Day 203: life places 6. Vallauris, Rozven, and Brest only if Annie goes home.
func test_life_places_6() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("picasso", {})
	Game.ui_lock = 0
	Game.era_id = "1947"
	check(ST.reachable("vallauris"), "Picasso can go to Vallauris in 1947")
	Game.new_game("colette", {})
	Game.ui_lock = 0
	check(ST.reachable("rozven"), "Colette can go to Rozven")
	Game.new_game("kerlan", {})
	Game.ui_lock = 0
	check(not ST.reachable("brest"), "Brest waits until Annie decides to go home")
	Game.set_flag("kerlan:go")
	check(ST.reachable("brest"), "and then she can take the train home")


## Day 204: Essoyes for Renoir in 1887; Pamplona and the Riviera open in 1929 too.
func test_life_places_7() -> void:
	var ST = load("res://scripts/systems/scene_travel.gd")
	Game.new_game("renoir", {})
	Game.ui_lock = 0
	Game.era_id = "1887"
	check(ST.reachable("essoyes"), "Renoir can go to Aline's village in 1887")
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	Game.era_id = "1929"
	check(ST.reachable("pamplona"), "Hemingway can go back to Pamplona in 1929")
	Game.new_game("fitzgerald", {})
	Game.ui_lock = 0
	Game.era_id = "1929"
	check(ST.reachable("riviera"), "and the Fitzgeralds to the Riviera")


## Day 206: the Gallery. Works load, each has a level that plays to the end headless, a
## finished life unlocks its artist's works, and scores keep the best.
func test_gallery() -> void:
	var G = load("res://scripts/systems/gallery.gd")
	var SL = load("res://scripts/systems/save_load.gd")
	check(G.works().size() >= 1, "the Gallery has works")
	for w in G.works():
		check(Data.characters.has(w.get("unlock_by", "")), "gallery %s unlocks from a real life" % w["id"])
		var sc: Script = G.script_for(w)
		check(sc != null, "gallery %s has a level" % w["id"])
	# Unlocking: finishing van Gogh's story opens The Starry Night.
	G.on_plot_done("lost_hours")      # an "any" story unlocks nothing
	check(not SL.unlocks().any(func(u): return String(u).begins_with("gallery:lost")), "a story for anyone opens no gallery work")
	G.on_plot_done("van_gogh")
	check(G.is_unlocked(G.work("starry_night")), "finishing van Gogh's story opens The Starry Night")
	# Records keep the best score only.
	G.record_path = "user://test_gallery.json"
	if FileAccess.file_exists(G.record_path):
		DirAccess.remove_absolute(G.record_path)
	check(G.record("starry_night", 40) and G.best("starry_night") == 40, "a first score is kept")
	check(not G.record("starry_night", 30) and G.best("starry_night") == 40, "a lower score doesn't replace the best")
	# Every level plays to its end headless: its autopilot does well, standing still doesn't.
	for w in G.works():
		var lv = G.script_for(w).new()
		lv.setup(w, 7)
		check(lv.state == "intro" and lv._progress() == 0.0, "gallery %s starts on its intro card" % w["id"])
		lv.begin()
		var ticks := 0
		while lv.state == "play" and ticks < 30 * 200:
			var a: Array = lv.autopilot()
			lv.step(1.0 / 30.0, a[0], a[1])
			ticks += 1
		check(lv.state == "end", "gallery %s ends" % w["id"])
		check(lv.score >= 60, "gallery %s: a good player scores well (%d%% in %.0f s)" % [w["id"], lv.score, lv.t])
		print("GALLERY %s score=%d time=%.1f" % [w["id"], lv.score, lv.t])
		check(lv.can_encore() == (lv.score >= 80 and lv._has_encore()), "gallery %s: an encore is offered after a good score" % w["id"])
		if lv.get("me") is Vector2:
			lv._pointer = (lv.me as Vector2) + Vector2(100, 0)
			check(lv.pointer_dir().x > 0.9, "gallery %s: the mouse leads the way" % w["id"])
		var enc = G.script_for(w).new()
		enc.setup(w, 7, 2)
		var plain = G.script_for(w).new()
		plain.setup(w, 7, 0)
		check(not enc._has_encore() or enc.time_left < plain.time_left, "gallery %s: an encore gives less time" % w["id"])
		plain.free()
		enc.free()
		var idle = G.script_for(w).new()
		idle.setup(w, 7)
		idle.begin()
		var n := 0
		while idle.state == "play" and n < 30 * 200:
			idle.step(1.0 / 30.0, Vector2.ZERO, false)
			n += 1
		check(idle.state == "end" and idle.score < 50, "gallery %s: standing still scores little (%d%%)" % [w["id"], idle.score])
		lv.free()
		idle.free()
	DirAccess.remove_absolute(G.record_path)
	G.record_path = "user://gallery_test.json"


## Day 209: street life. Passers-by, traffic and pigeons in every era, the right vehicles for
## the time, fewer people at night, and pigeons that scatter.
func test_street_life() -> void:
	for era in ["1872", "1971"]:
		Game.new_game("custom", {"name": "Flâneur", "career": "poet", "era": era})
		Game.ui_lock = 0
		Game.minute = 12 * 60
		Game.weather = "clear"
		var world = WorldScript.new()
		add_child(world)
		var sl = world.street_life
		check(sl.walkers.size() > 0 and sl.birds.size() > 0, "%s: people and pigeons on the street at noon" % era)
		for w in sl.walkers:
			check(not world.is_solid_at(w["node"].position), "%s: a passer-by stands on open ground" % era)
			break
		var kinds: Array = sl.cfg.get("vehicles", []).map(func(v): return v[0])
		if era == "1872":
			check(not kinds.has("motorcar"), "no motor cars in 1872")
		if era == "1971":
			check(not kinds.has("fiacre") and not kinds.has("horse_omnibus"), "no horse cabs in 1971")
		var day := sl.target_passers() as int
		Game.minute = 2 * 60
		check(sl.target_passers() < day, "%s: fewer people out at 2 a.m." % era)
		Game.minute = 12 * 60
		Game.weather = "rain"
		check(sl.target_passers() < day, "%s: fewer people out in the rain" % era)
		Game.weather = "clear"
		# A pigeon scatters when you walk up to it.
		var b: Dictionary = sl.birds[0]
		var fake := Node2D.new()
		fake.position = b["node"].position
		world.player = fake
		sl._step_birds(0.1)
		check(float(b["fly"]) > 0.0, "%s: pigeons take off when you come close" % era)
		for i in 20:
			sl._process(0.1)
		check(sl.walkers.size() <= sl.target_passers() + sl.cfg.get("passers", 0), "%s: the street doesn't overfill" % era)
		world.player = null
		fake.free()
		# Street trades: the right ones for the era, by day.
		var tk: Array = sl.trades.map(func(t): return t["kind"])
		check(tk.size() <= 2, "%s: at most two traders in a street" % era)
		if era == "1872":
			check(not tk.has("guitarist") and not tk.has("accordion"), "1872 has barrel organs, not guitars")
		world.queue_free()
	Game.ui_lock = 0
	# Day 209: terraces fill in summer and empty in the rain; the lamplighter comes out at dusk.
	Game.new_game("custom", {"name": "Flâneur", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	var w4 = WorldScript.new()
	add_child(w4)
	var per4 := int(Data.weather.get("days_per_season", 14))
	Game.minute = 14 * 60
	Game.day = per4 + 1
	Game.weather = "clear"
	var summer: float = w4.street_life.terrace_share()
	Game.weather = "rain"
	check(w4.street_life.terrace_share() < summer, "café terraces empty in the rain")
	Game.weather = "clear"
	Game.day = 3 * per4 + 1
	check(w4.street_life.terrace_share() < summer, "and in winter")
	Game.day = 1
	Game.minute = 19 * 60
	w4.street_life._step_lamplighter(0.1)
	var lamps_here := false
	for y in w4.scene.height():
		for x in w4.scene.width():
			if w4.scene.tile_at(x, y)[0] == "lamp":
				lamps_here = true
	check(not lamps_here or not w4.street_life.lamplighter.is_empty(), "a lamplighter comes out at dusk in 1887")
	Game.minute = 12 * 60
	w4.queue_free()
	# Day 211: the night streets.
	Game.new_game("custom", {"name": "Noctambule", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	var w6 = WorldScript.new()
	add_child(w6)
	Game.minute = 23 * 60 + 30
	var seen_reveller := false
	for i in 3000:
		w6.street_life._step_night(0.1)
		if w6.street_life.walkers.any(func(wk): return wk.get("kind", "") == "reveller"):
			seen_reveller = true
			break
	var kinds6: Array = w6.street_life.walkers.map(func(wk): return wk.get("kind", ""))
	check(seen_reveller and kinds6.count("patrol") == 2, "at half past eleven: revellers, and two policemen (%s)" % [kinds6])
	for i in 100:
		w6.street_life._step_night(0.1)
	check(w6.street_life.walkers.map(func(wk): return wk.get("kind", "")).count("patrol") == 2, "one patrol a night")
	check(w6.street_life.police_word() == "gardiens de la paix", "in 1887 they're gardiens de la paix")
	Game.minute = 23 * 60 + 30
	for i in 3000:
		if w6.street_life.animals.any(func(a): return a["kind"] == "rat"):
			break
		w6.street_life._step_night(0.1)
	check(w6.street_life.animals.any(func(a): return a["kind"] == "rat"), "the rats come out after dark")
	Game.minute = 12 * 60
	w6.street_life._clear_rats()
	check(not w6.street_life.animals.any(func(a): return a["kind"] == "rat"), "and they're gone by day")
	Game.minute = 12 * 60
	w6.queue_free()
	# Day 211: boats on the river.
	Game.new_game("custom", {"name": "Marinier", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	var w8 = WorldScript.new()
	add_child(w8)
	w8.load_scene("seine")
	if not w8.street_life.river_lanes.is_empty():
		for i in 600:
			w8.street_life._step_boats(0.1)
			if not w8.street_life.boats.is_empty():
				break
		check(not w8.street_life.boats.is_empty() and w8.street_life.boats[0]["kind"] == "omnibus", "a bateau-omnibus on the Seine in 1887")
	else:
		check(false, "the Seine scene has a river to sail on")
	w8.queue_free()
		# Day 210: umbrellas go up in the rain.
	Game.new_game("custom", {"name": "Flâneur", "career": "poet", "era": "1925"})
	Game.ui_lock = 0
	var w5 = WorldScript.new()
	add_child(w5)
	Game.weather = "clear"
	w5.street_life._check_umbrellas()
	var shown := func() -> int:
		var n := 0
		for wk in w5.street_life.walkers:
			var u = (wk["node"] as Node).get_node_or_null("umbrella")
			if u != null and u.visible:
				n += 1
		return n
	var dry: int = shown.call()
	Game.weather = "rain"
	w5.street_life._check_umbrellas()
	check(dry == 0 and (shown.call() > 0 or w5.street_life.walkers.is_empty()), "umbrellas go up when it rains (%d)" % shown.call())
	Game.weather = "clear"
	w5.queue_free()
	# Day 209: the season on the ground follows the calendar and the weather.
	Game.new_game("custom", {"name": "Flâneur", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	var w3 = WorldScript.new()
	add_child(w3)
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = 2 * per + 1
	w3.season_layer._refresh()
	check(w3.season_layer.season() == "autumn" and w3.season_layer._flying.size() > 0, "leaves blow along the street in autumn")
	Game.day = 3 * per + 1
	Game.weather = "snow"
	w3.season_layer._refresh()
	check(w3.season_layer.season() == "winter" and w3.season_layer._flying.is_empty(), "no leaves in the snow")
	Game.day = 1
	Game.weather = "clear"
	w3.queue_free()
	# Day 209: people do things while they stand about, and put them away to walk.
	var AP = load("res://scripts/art/activity_props.gd")
	for k in AP.KINDS:
		check(AP.texture(k) != null, "the %s picture draws" % k)
	Game.new_game("custom", {"name": "Flâneur", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	var w2 = WorldScript.new()
	add_child(w2)
	var painter = null
	for n in w2.npc_nodes:
		if n.activity == "easel" or n.activity == "sketchbook":
			painter = n
			break
	check(painter != null, "someone in 1887 is sketching or painting")
	if painter != null:
		painter.path = [Vector2i(1, 1)]
		painter._wait = 0.0
		painter._show_activity(0.1)
		check(not painter._activity.visible, "the easel goes away while they walk")
		painter.path = []
		painter._wait = 2.0
		painter._show_activity(0.1)
		check(painter._activity.visible, "and comes out when they stop")
	w2.queue_free()


## Day 209: scenes at the haunts. Each life has some, each at a real place in its own era,
## each shown once, never in another era.
func test_demons() -> void:
	var DM = load("res://scripts/systems/demons.gd")
	for id in Data.character_order:
		if id != "custom":
			check(DM.cfg().get("demons", {}).has(id), "%s has an inner demon to face" % id)
	Game.new_game("van_gogh", {})
	Game.ui_lock = 0
	check(not DM.check() and DM.actions_at("home").is_empty(), "no demon on a good day")
	Game.bump("step_done:van_gogh:theo_plea")
	check(DM.check() and DM.is_near() and DM.actions_at("home").size() == 1, "after Theo's plea, Melancholy comes, and waits at home")
	Game.ui_lock = 0
	var backed = DM.make_fight(776)
	DM.settle(backed)
	check(DM.is_near(), "backing out before the fight begins leaves it waiting at home")
	backed.free()
	var lv = DM.make_fight(777)
	lv.begin()
	var guard := 0
	while lv.state == "play" and guard < 4000:
		var mv: Array = lv.autopilot()
		lv.step(1.0 / 30.0, mv[0], mv[1])
		guard += 1
	check(lv.won(), "the demon can be beaten (%d%%, %d hearts left)" % [int(lv._progress() * 100.0), lv.hearts])
	var insp := float(Game.needs["inspiration"])
	DM.settle(lv)
	check(not DM.is_near() and float(Game.needs["inspiration"]) > insp and Game.count("demons_faced") == 1, "beating it lifts you")
	Game.ui_lock = 0
	Game.set_flag("demon_near")
	var idle = DM.make_fight(778)
	idle.begin()
	for i in 2400:
		idle.step(1.0 / 30.0, Vector2.ZERO, false)
	check(not idle.won() and idle.state == "end", "standing still, you lose the night")
	var day_before := Game.day
	var minute_before := Game.minute
	DM.settle(idle)
	check(Game.count("demons_hard_nights") == 1 and float(Game.needs["energy"]) <= 30.0 and (Game.day > day_before or Game.minute != minute_before), "a lost night costs energy and time, and nothing worse")
	lv.free()
	idle.free()
	# it comes back stronger; three wins keep it at bay on bad nights
	Game.new_game("satie", {})
	Game.ui_lock = 0
	for rn in 3:
		Game.set_flag("demon_near")
		var f2 = DM.make_fight(800 + rn)
		check(f2.hard == rn, "round %d is harder (hard %d)" % [rn + 1, f2.hard])
		f2.begin()
		var g2 := 0
		while f2.state == "play" and g2 < 5000:
			var m3: Array = f2.autopilot()
			f2.step(1.0 / 30.0, m3[0], m3[1])
			g2 += 1
		check(f2.won(), "and it can still be beaten (round %d)" % [rn + 1])
		DM.settle(f2)
		f2.free()
		Game.ui_lock = 0
	Game.flags.erase("demon_near")
	Game.day += 10
	for n in Game.needs:
		Game.needs[n] = 5.0
	check(DM.wins() == 3 and not DM.check(), "after three wins, a bad night doesn't bring it back")
	Game.ui_lock = 0
	# later chapters have their own demon
	Game.new_game("monet", {})
	Game.ui_lock = 0
	Game.era_id = "1925"
	check(DM.key() == "monet_1925" and DM.mine().get("name", "") == "The Dimming", "in 1925 Monet's demon is the dimming of his eyes")
	Game.bump("step_done:monet_1925:studio")
	check(DM.check() and DM.is_near(), "it comes after the days in the big studio")
	Game.ui_lock = 0


func test_era_looks() -> void:
	var look: Dictionary = Data.characters["picasso"]["look"]
	Game.era_id = "1925"
	var young: Image = Pixel.character_frames(look)[0].get_image()
	Game.era_id = "1947"
	var old: Image = Pixel.character_frames(look)[0].get_image()
	check(young.get_pixel(7, 1) != old.get_pixel(7, 1), "Picasso is bald by 1947")
	check(old.get_pixel(4, 10).r > 0.9 and young.get_pixel(4, 10).r < 0.5, "and wears a striped shirt at Vallauris")
	Game.era_id = "1874"


func test_letters() -> void:
	var LE = load("res://scripts/systems/letters.gd")
	for id in Data.character_order:
		if id != "custom":
			check(LE.cfg().get("lives", {}).get(id, []).size() >= 2, "%s gets letters" % id)
	Game.new_game("cezanne", {})
	Game.ui_lock = 0
	Game.day = 1
	check(not LE.morning(), "no post on the first morning")
	Game.day = 5
	check(LE.morning() and not LE.waiting().is_empty() and LE.actions_at("home").size() == 1, "a letter comes, and waits at home")
	var money := Game.money
	var first: String = LE.waiting()["id"]
	LE.perform({})
	check(LE.waiting().is_empty() and Game.has_flag("letter_read:" + first), "reading it clears it")
	var JN = load("res://scripts/systems/journal_book.gd")
	check(JN.all_text("memories").contains(String(LE.cfg()["lives"]["cezanne"][0]["text"]).substr(0, 20)), "and it's kept in the journal's Letters page")
	Game.day = 6
	check(not LE.morning(), "the next one waits a few days")
	Game.day = 9
	check(LE.morning() and String(LE.waiting()["id"]) != first, "then another, a different one")
	LE.perform({})
	check(Game.money > money, "your father's allowance arrives with the post")
	Game.era_id = "1874"
	check(LE.mine().size() == 2 and String(LE.mine()[0]["from"]) == "Camille Pissarro", "in 1874 Cézanne's post is his chapter's own")
	Game.era_id = "1929"
	check(LE.mine().is_empty(), "and none in an era that isn't his")

func test_festivals() -> void:
	var FE = load("res://scripts/systems/festivals.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	Game.new_game("custom", {"name": "Fêtard", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	Game.day = per + 6 + 1   # summer, day 6
	check(FE.today().get("id", "") == "bastille" and FE.decor() == "bunting", "the Fourteenth of July in 1887")
	check(FE.morning(), "and a card in the morning")
	Game.era_id = "1874"
	check(FE.today().is_empty(), "not a national holiday until 1880")
	Game.era_id = "1947"
	Game.day = 3 * per + 3 + 1
	check(FE.today().get("id", "") == "christmas", "Christmas in winter")
	Game.day = 2
	check(FE.today().is_empty(), "an ordinary spring day")
	var w7 = WorldScript.new()
	add_child(w7)
	Game.day = per + 6 + 1
	Game.minute = 22 * 60 + 30
	for i in 120:
		w7.festival_layer._process(0.05)
	check(w7.festival_layer.fireworks_on() and not w7.festival_layer._rockets.is_empty(), "fireworks after dark on the Fourteenth")
	w7.queue_free()
	Game.day = 1
	Game.minute = 12 * 60
	Game.ui_lock = 0


func test_seasonal_market() -> void:
	var SM = load("res://scripts/systems/seasonal_market.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	Game.new_game("custom", {"name": "Gourmand", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	Game.day = 3 * per + 2
	var a: Array = SM.actions_at("market")
	check(a.size() == 1 and String(a[0]["label"]).begins_with("Oysters"), "oysters at the market in winter")
	Game.money = 10.0
	Game.needs["hunger"] = 30.0
	check(SM.perform(a[0]).contains("oysters") and float(Game.needs["hunger"]) > 30.0 and Game.money < 10.0, "and they feed you")
	Game.day = 1
	check(String(SM.actions_at("market")[0]["label"]).begins_with("Asparagus"), "asparagus in spring")
	Game.ui_lock = 0


func test_press() -> void:
	var PR = load("res://scripts/systems/press.gd")
	for era in Data.eras:
		check(PR.cfg().get("eras", {}).get(era, []).size() >= 6, "the papers have news in %s" % era)
	Game.new_game("custom", {"name": "Lecteur", "career": "poet", "era": "1887"})
	Game.ui_lock = 0
	Game.day = 1
	var a: String = PR.morning()
	check(a != "" and PR.today() == a, "the first headline on the first morning")
	check(String(Game.log_lines.back()).contains("papers"), "and it goes in the log")
	Game.day = 5
	check(PR.morning() != a and PR.today() != a, "and the next one a few days later")
	Game.day = 1
	Game.ui_lock = 0


func test_lines_by_era() -> void:
	Game.new_game("custom", {"name": "Habitué", "career": "poet", "era": "1971"})
	Game.ui_lock = 0
	var later: Array = Data.npcs["mere_josette"]["lines_by_era"]["1971"]
	var heard := false
	for i in 30:
		Game.relationships["mere_josette"] = 0
		if later.has(Game.talk_to("mere_josette")):
			heard = true
	check(heard, "in 1971 Mère Josette talks about Les Halles moving to Rungis")
	Game.ui_lock = 0
func test_shadows() -> void:
	var sh: ImageTexture = Pixel.shadow()
	var img := sh.get_image()
	check(img.get_pixel(6, 2).a > 0.1 and img.get_pixel(0, 0).a == 0.0, "a soft oval shadow, clear at the corners")
	var node: Sprite2D = Pixel.shadow_node()
	check(node.show_behind_parent and node.texture == sh, "drawn behind whoever stands on it")
	node.free()


func test_close_lines() -> void:
	Game.new_game("custom", {"name": "Ami", "career": "painter", "era": "1887"})
	Game.ui_lock = 0
	Game.era_id = "1887"
	var close: Array = Data.npcs["tanguy"]["lines_close"]
	var heard_close := false
	for i in 40:
		Game.relationships["tanguy"] = 10
		if close.has(Game.talk_to("tanguy")):
			heard_close = true
	check(not heard_close, "strangers don't confide")
	for i in 40:
		Game.relationships["tanguy"] = 80
		if close.has(Game.talk_to("tanguy")):
			heard_close = true
	check(heard_close, "close friends tell you things they tell nobody")
	Game.ui_lock = 0


func test_cafe_job() -> void:
	var CJ = load("res://scripts/systems/cafe_job.gd")
	for era in Data.eras:
		Game.new_game("custom", {"name": "Garçon", "career": "poet", "era": era})
		Game.ui_lock = 0
		var ids: Array = CJ.actions_at("cafe").map(func(a): return a["id"])
		check(ids.has("cafe_shift") and ids.has("cafe_write") and ids.has("cafe_talk"), "the café has work and a table to save at in %s" % era)
	Game.new_game("custom", {"name": "Garçon", "career": "poet", "era": "1947"})
	Game.ui_lock = 0
	check(CJ.cafe_name() == "Café de Flore", "in 1947 the café is the Flore")
	var lv = CJ.make_shift(4242)
	lv.begin()
	var guard := 0
	while lv.state == "play" and guard < 20000:
		var mv: Array = lv.autopilot()
		lv.step(1.0 / 30.0, mv[0], mv[1])
		guard += 1
	check(lv.served >= 8, "a good waiter serves most of a shift (%d of %d)" % [lv.served, lv.target])
	check(not lv.can_encore(), "a shift offers no encore, so the end card always goes back to the café")
	var idle = CJ.make_shift(4242)
	idle.begin()
	for i in 2700:
		idle.step(1.0 / 30.0, Vector2.ZERO, false)
	check(idle.served == 0 and idle.lost > 0, "nobody is served if you stand still, and customers walk out")
	var money := Game.money
	var hunger := float(Game.needs["hunger"])
	Game.needs["hunger"] = 40.0
	var line: String = CJ.settle(lv)
	check(Game.money > money and float(Game.needs["hunger"]) > 40.0 and line.contains("₣"), "a shift pays wages and tips, and the staff meal fills you")
	check(Game.count("cafe_shifts") == 1, "shifts are counted")
	check(not CJ.head_waiter() and CJ.wage() == 4.0, "a new waiter earns the ordinary wage")
	Game.bump("cafe_shifts", 4)
	check(CJ.head_waiter() and CJ.wage() > 4.0 and String(CJ.actions_at("cafe")[0]["label"]).begins_with("Work a shift as head waiter"), "after five shifts, head waiter")
	var famous_seen := false
	for sd in 12:
		var fl = CJ.make_shift(9000 + sd)
		fl.begin()
		var g := 0
		while fl.state == "play" and g < 4000:
			var m2: Array = fl.autopilot()
			fl.step(1.0 / 30.0, m2[0], m2[1])
			g += 1
		if String(fl.famous_served) != "":
			famous_seen = true
			check(["Sartre", "Simone de Beauvoir", "Camus"].has(fl.famous_served), "at the Flore in 1947, the famous are the Flore's (%s)" % fl.famous_served)
		fl.free()
		if famous_seen:
			break
	check(famous_seen, "sometimes someone famous sits at your table")
	var real_prefix: String = SaveLoad.prefix
	SaveLoad.prefix = "user://test_cafe_slot"
	var msg: String = CJ.perform({"special": "cafe_write"})
	check(msg.contains("Flore") and FileAccess.file_exists(SaveLoad.path(SaveLoad.slot)), "writing at your table saves the game")
	var t1: String = CJ.perform({"special": "cafe_talk"})
	var t2: String = CJ.perform({"special": "cafe_talk"})
	check(t1.contains("\"") and t1 != t2, "the regular has a different piece of gossip each time")
	SaveLoad.prefix = real_prefix
	lv.free()
	idle.free()
	Game.ui_lock = 0


func test_routines() -> void:
	var R = load("res://scripts/systems/routines.gd")
	var lives := {}
	for h in R.cfg().get("habits", []):
		lives[h["life"]] = true
	for id in Data.character_order:
		if id != "custom":
			check(lives.has(id), "%s has a daily habit" % id)
	check(R.in_hours(23, 22, 3) and R.in_hours(1, 22, 3) and not R.in_hours(12, 22, 3), "habits wrap past midnight")
	Game.new_game("monet", {})
	Game.ui_lock = 0
	Game.minute = 6 * 60
	check(not R.habit_here("easel").is_empty(), "Monet's first light, at the easel at six")
	Game.minute = 15 * 60
	check(R.habit_here("easel").is_empty(), "but not at three in the afternoon")
	Game.minute = 6 * 60
	var rep := Game.reputation
	check(R.on_location("easel") and not R.on_location("easel"), "a habit counts once a day")
	for i in 6:
		Game.day += 1
		Game.ui_lock = 0
		R.on_location("easel")
	check(Game.count("routine:monet_first_light") == 7 and Game.reputation > rep, "seven days and it's yours")
	Game.ui_lock = 0
	Game.era_id = "1925"
	Game.minute = 5 * 60
	check(R.habit_here("easel").is_empty() and not R.habit_here("lily_pond").is_empty(), "in 1925 the habit moves to the lily pond")
	Game.ui_lock = 0


func test_own_life_depth() -> void:
	var DM = load("res://scripts/systems/demons.gd")
	var LE = load("res://scripts/systems/letters.gd")
	var R = load("res://scripts/systems/routines.gd")
	Game.new_game("custom", {"name": "Moi", "career": "painter", "era": "1925"})
	Game.ui_lock = 0
	check(DM.mine().get("name", "") == "Self-doubt", "a life of your own has a demon too")
	check(LE.mine().size() >= 3, "and letters from home, in whichever era you chose")
	Game.minute = 7 * 60
	check(not R.habit_here("quay").is_empty(), "and a morning walk by the river")
	Game.minute = 12 * 60
	Game.ui_lock = 0


func test_own_scenes() -> void:
	var V = load("res://scripts/systems/vignettes.gd")
	for era in Data.eras:
		Game.new_game("custom", {"name": "Moi", "career": "painter", "era": era})
		Game.ui_lock = 0
		var n := 0
		for v in V.for_life("custom"):
			if String(v.get("era", "")) == era:
				n += 1
		check(n >= 4, "a life of your own has scenes in %s too (%d)" % [era, n])
	Game.new_game("custom", {"name": "Moi", "career": "painter", "era": "1887"})
	Game.ui_lock = 0
	check(not V.pending("galette").is_empty() and V.pending("galette")["title"] == "The Galette", "in 1887 the Galette has a scene for you")
	Game.ui_lock = 0


func test_vignettes() -> void:
	var V = load("res://scripts/systems/vignettes.gd")
	for id in Data.character_order:
		if id == "custom":
			continue
		check(V.for_life(id).size() >= 3, "%s has scenes at their haunts" % id)
		for sc in V.for_life(id):
			check(Data.locations.has(sc["location"]), "%s scene at a real place (%s)" % [id, sc["location"]])
	Game.new_game("verlaine", {})
	Game.ui_lock = 0
	var v: Dictionary = V.pending("salon")
	check(not v.is_empty(), "Verlaine has a scene at Nina de Villard's")
	var before := float(Game.needs["inspiration"])
	check(V.on_location("salon") and float(Game.needs["inspiration"]) >= before, "it plays and lifts the mood")
	check(not V.on_location("salon"), "and only once")
	Game.ui_lock = 0
	Game.era_id = "1925"
	check(V.pending("home").is_empty(), "no 1872 scenes in 1925")
	Game.era_id = "1887"
	check(not V.pending("bookshop").is_empty(), "Verlaine's 1887 chapter has its own scene at Vanier's")
	Game.ui_lock = 0


func test_keepsakes() -> void:
	var KS = load("res://scripts/systems/keepsakes.gd")
	for id in Data.character_order:
		if id != "custom":
			check(KS.cfg().get("lives", {}).get(id, []).size() >= 2, "%s has keepsakes" % id)
	Game.new_game("beauvoir", {})
	check(KS.kept().is_empty() and KS.check() == 0, "none at the start")
	var k: Dictionary = KS.mine()[0]
	Game.bump("step_done:beauvoir:" + String(k["after"]))
	check(KS.check() == 1 and KS.kept().size() == 1, "finishing that step brings the keepsake")
	check(KS.check() == 0, "only once")
	var JN = load("res://scripts/systems/journal_book.gd")
	check(JN.all_text("memories").contains(String(k["name"])), "the journal keeps it")
	Game.new_game("custom", {})
	check(KS.mine().size() == 4 and JN.all_text("memories").contains("Nothing yet"), "a life of your own has keepsakes to come")
	Game.bump("step_done:custom_bohemian:sale")
	check(KS.check() == 1 and String(KS.kept()[0]["name"]) == "The first franc", "the first franc, kept in a matchbox")
	Game.new_game("monet", {})
	Game.era_id = "1925"
	check(KS.plot_id() == "monet_1925" and KS.mine().size() == 1, "Monet at Giverny has a keepsake of his own")
	Game.bump("step_done:monet_1925:lenses")
	check(KS.check() == 1 and String(KS.kept()[0]["name"]) == "New spectacles", "the spectacles after the operation")


func test_activity_anim() -> void:
	var npc = load("res://scripts/world/npc.gd").new()
	var sprite := Sprite2D.new()
	npc.set("_sprite", sprite)
	var prop := Sprite2D.new()
	npc.set("_activity", prop)
	npc.add_child(sprite)
	npc.add_child(prop)
	npc.activity = "guitar"
	var bobbed := false
	for i in 20:
		npc._animate_activity(0.05, true)
		bobbed = bobbed or sprite.position.y < 0.0
	check(bobbed and npc.get("_note") != null and npc.get("_note").visible, "a musician taps a foot and notes rise")
	npc._animate_activity(0.05, false)
	check(sprite.position.y == 0.0 and not npc.get("_note").visible, "walking, the music stops")
	npc.activity = "camera"
	npc.set("_act_t", 8.95)
	npc._animate_activity(0.06, true)
	check(prop.modulate.r > 1.0, "a camera flashes now and then")
	npc.free()


func test_posters() -> void:
	var PL = load("res://scripts/world/poster_layer.gd")
	for e in Data.eras:
		check(PL.for_era(String(e)).size() >= 4, "bills on the walls in %s" % e)
	Game.new_game("lautrec", {})
	var w = WorldScript.new()
	add_child(w)
	check(not w.poster_layer.spots.is_empty(), "Montmartre's walls have bills")
	var spot: Dictionary = w.poster_layer.spots[0]
	var titles := []
	for p in PL.for_era("1887"):
		titles.append(p["text"])
	check(titles.has(spot["poster"]["text"]), "and they're bills of 1887")
	check(not w.poster_layer.near(spot["pos"] + Vector2(4, 14)).is_empty(), "stand by one to read it")
	check(w.poster_layer.columns.is_empty() or String(w.poster_layer.columns[0]["text"]).contains("Tosca"), "the Morris column has what's on in 1887")
	check(w.poster_layer.slates.is_empty() or PL.cfg()["plats"][Game.era_id].has(w.poster_layer.slates[0]["text"]), "the plat du jour chalked outside the café")
	check(not w.poster_layer.plaques.is_empty() and PL.cfg()["plaques"].get(Game.scene_id, []).has(w.poster_layer.plaques[0]["name"]), "blue plaques name the quarter's streets (%s)" % Game.scene_id)
	var pl: Dictionary = w.poster_layer.plaques[0]
	check(String(w.poster_layer.near(pl["pos"] + Vector2(6, 20)).get("text", "")) == pl["name"], "and you can read them")
	Game.scene_id = "london"
	w.poster_layer._place()
	check(w.poster_layer.spots.is_empty() and w.poster_layer.plaques.is_empty(), "no Paris bills in London")
	w.queue_free()


func test_birthdays() -> void:
	var BD = load("res://scripts/systems/birthdays.gd")
	check(BD.game_date(7, 14) == ["Summer", 6] and BD.game_date(12, 25) == ["Winter", 3] and BD.game_date(1, 1) == ["Winter", 4], "real dates land where the festivals do")
	check(BD.game_date(3, 1) == ["Spring", 0] and BD.game_date(5, 31)[0] == "Spring", "spring is March to May")
	Game.new_game("rimbaud", {})
	Game.ui_lock = 0
	check(BD.age() == 18, "Rimbaud turns eighteen in 1872")
	var per := int(Data.weather.get("days_per_season", 14))
	var gd: Array = BD.game_date(10, 20)
	Game.day = 2 * per + int(gd[1]) + 1
	var social := float(Game.needs["social"])
	check(BD.is_today() and BD.morning(), "a card on his birthday")
	check(float(Game.needs["social"]) > social and not BD.morning(), "friends come round, once")
	Game.day = 3
	check(not BD.is_today(), "not on other days")
	Game.new_game("morrison", {})
	check(BD.mine().is_empty(), "Morrison never sees his December birthday in 1971")
	Game.new_game("hemingway", {})
	var per2 := int(Data.weather.get("days_per_season", 14))
	var gz: Array = BD.game_date(7, 24)
	Game.day = per2 + int(gz[1]) + 1
	check(BD.friends_today().has("zelda") and BD.friends_morning() >= 1, "Zelda's birthday in July")
	var rz := Game.relationship("zelda")
	check(BD.on_talk("zelda") and Game.relationship("zelda") > rz and not BD.on_talk("zelda"), "wish her well, once")
	check(not BD.on_talk("stein"), "not Gertrude's birthday")
	Game.day = 1


func test_overheard() -> void:
	var OH = load("res://scripts/systems/overheard.gd")
	Game.new_game("beauvoir", {})
	Game.ui_lock = 0
	check(not OH.pair("beauvoir", "sartre").is_empty() and OH.pair("sartre", "rimbaud").is_empty(), "pairs who know each other, in their era")
	var w = WorldScript.new()
	add_child(w)
	check(w.npc_nodes.size() >= 2, "people about")
	if w.player == null:
		var pl := Node2D.new()
		pl.position = Vector2(200, 200)
		w.add_child(pl)
		w.player = pl
	var a = w.npc_nodes[0]
	var b = w.npc_nodes[1]
	a.npc_id = "sartre"
	b.npc_id = "beauvoir"
	a.visible = true
	b.visible = true
	a.position = w.player.position + Vector2(20, 0)
	b.position = w.player.position + Vector2(40, 0)
	check(w.overheard_layer.listen() and w.overheard_layer.speaking(), "passing two friends, you hear them")
	var n: int = OH.pair("sartre", "beauvoir")["talk"].size()
	for i in 200:
		w.overheard_layer._process(0.1)
		if not w.overheard_layer.speaking():
			break
	check(not w.overheard_layer.speaking(), "the exchange ends")
	for i in n:
		w.overheard_layer._lines = []
		w.overheard_layer.listen()
	w.overheard_layer._lines = []
	check(not w.overheard_layer.listen(), "each exchange is heard once a day")
	check(Book.all_text("memories").contains("Overheard"), "the journal notes who you overheard")
	b.position = w.player.position + Vector2(-200, 0)
	Game.day += 1
	check(not w.overheard_layer.listen(), "not when they're apart")
	w.queue_free()
	Game.day = 1


func test_winter_scarves() -> void:
	var per := int(Data.weather.get("days_per_season", 14))
	var look := {"coat": "#3a4a6a", "skin": "#e8b896"}
	Game.day = 2
	var spring: Image = Pixel.character_frames(look)[0].get_image()
	Game.day = 3 * per + 2
	var winter: Image = Pixel.character_frames(look)[0].get_image()
	check(spring.get_pixel(6, 8) != winter.get_pixel(6, 8) and winter.get_pixel(10, 9).a > 0.0, "a scarf round the neck in winter")
	check(not look.has("marks"), "without changing the look itself")
	Game.day = 1


func test_favours() -> void:
	var FV = load("res://scripts/systems/favours.gd")
	for id in Data.character_order:
		if id != "custom":
			check(FV.cfg().get("lives", {}).get(id, []).size() >= 2, "%s's friends ask favours" % id)
	Game.new_game("monet", {})
	Game.ui_lock = 0
	Game.day = 2
	check(not FV.morning(), "nobody asks on day two")
	Game.day = 7
	check(FV.morning() and not FV.active().is_empty(), "Camille asks a favour")
	var f: Dictionary = FV.active()
	check(FV.actions_at(String(f["at"])).size() == 1 and FV.actions_at("salon").is_empty(), "it's done at one place")
	Game.money = 0
	check(FV.blocker({}) != "", "the grocer needs paying with money you have")
	Game.money = 50
	var rel := Game.relationship("camille")
	FV.perform({})
	check(FV.active().is_empty() and Game.relationship("camille") > rel and Game.money < 50, "doing it brings you closer, at a cost")
	var JN = load("res://scripts/systems/journal_book.gd")
	check(JN.all_text("memories").contains("(done)"), "the journal remembers")
	Game.day = 9
	check(not FV.morning(), "the next one waits a few days")
	Game.era_id = "1929"
	check(FV.mine().is_empty(), "none where Monet has no chapter")
	Game.era_id = "1925"
	check(FV.mine().size() == 1 and String(FV.mine()[0]["from"]) == "Blanche", "at Giverny Blanche asks one")
	Game.set_flag("favour_asked:monet_1925_fav")
	var rep0 := Game.reputation
	FV.perform({})
	check(Game.reputation > rep0 and Game.has_flag("favours_all:monet:1925"), "every favour done: people know they can count on you")
	for e in Data.eras:
		Game.new_game("custom", {"name": "Moi", "career": "poet", "era": String(e)})
		check(FV.mine().size() >= 2, "a life of your own gets favours in %s" % e)
	Game.day = 1


func test_night_shutters() -> void:
	var FC = load("res://scripts/art/facades.gd")
	var spec := {"x": 0, "y": 0, "w": 4, "h": 5, "style": "haussmann", "shop": "boulangerie", "seed": 7}
	var pal := {}
	Game.era_id = "1887"
	var day: Image = FC.building(spec, pal, 0.0).get_image()
	var night: Image = FC.building(spec, pal, 0.05).get_image()
	var hgt: int = day.get_height()
	var p := Vector2i(5, hgt - 6)
	check(day.get_pixelv(p) != night.get_pixelv(p), "the baker's windows are boarded up at night")
	check(not FC.iron_shutters("1887") and FC.iron_shutters("1925"), "wooden boards in 1887, iron shutters in 1925")
	Game.era_id = "1925"
	var night25: Image = FC.building(spec, pal, 0.05).get_image()
	check(night25.get_pixelv(p) != night.get_pixelv(p), "and they look different")
	var cafe := spec.duplicate()
	cafe["shop"] = "cafe"
	check(FC.building(cafe, pal, 0.05).get_image().get_pixelv(p) != Color(0.42, 0.44, 0.46), "the café stays open")


func test_sunday_closing() -> void:
	var FC = load("res://scripts/art/facades.gd")
	var spec := {"x": 0, "y": 0, "w": 4, "h": 5, "style": "haussmann", "shop": "librairie", "seed": 9}
	var p := Vector2i(5, 5 * 16 - 6)
	Game.era_id = "1925"
	Game.day = 20
	var sat: Image = FC.building(spec, {}, 0.0).get_image()
	Game.day = 21
	check(FC.sunday_rest(), "day 21 is a Sunday")
	var sun: Image = FC.building(spec, {}, 0.0).get_image()
	check(sat.get_pixelv(p) != sun.get_pixelv(p), "the bookshop is shut all Sunday in 1925")
	Game.era_id = "1887"
	check(not FC.sunday_rest(), "but open on Sundays before the 1906 law")
	Game.day = 1


func test_rain_hurry() -> void:
	Game.new_game("custom", {"name": "Pluie", "career": "poet", "era": "1925"})
	var w = WorldScript.new()
	add_child(w)
	Game.weather = "clear"
	var sl = w.street_life
	for i in 30:
		sl._add_walker(true)
	var bare: Dictionary = {}
	for wk in sl.walkers:
		if (wk["node"] as Node).get_node_or_null("umbrella") == null and wk.get("kind", "") == "":
			bare = wk
			break
	check(not bare.is_empty(), "some people go out without an umbrella")
	check(sl.hurry(bare) == 1.0, "no hurry in the sun")
	Game.weather = "rain"
	sl._check_umbrellas()
	check(sl.hurry(bare) > 1.0 and (bare["node"] as Node).get_node("paper").visible, "in the rain they hurry, a newspaper over their heads")
	Game.weather = "clear"
	w.queue_free()


func test_halles_dawn() -> void:
	Game.new_game("custom", {"name": "Fort", "career": "poet", "era": "1887"})
	Game.scene_id = "les_halles"
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.minute = 12 * 60
	var noon: int = sl.target_passers()
	Game.minute = 5 * 60
	check(sl.halles_rush() and sl.target_passers() > noon, "Les Halles is busiest before dawn")
	var porter := false
	for i in 2000:
		sl._step_halles(0.1)
		if sl.walkers.any(func(wk): return wk.get("kind", "") == "porter" and (wk["node"] as Node).get_node_or_null("crate") != null):
			porter = true
			break
	check(porter, "porters trot by under their crates")
	Game.era_id = "1971"
	check(not sl.halles_rush(), "the market has gone to Rungis by 1971")
	Game.minute = 10 * 60
	check(sl.halles_works(), "and the workmen take down the pavilions")
	Game.minute = 12 * 60
	Game.scene_id = "seine"
	w.queue_free()
func test_gossip_about_you() -> void:
	var OH = load("res://scripts/systems/overheard.gd")
	Game.new_game("custom", {"name": "Lucienne", "career": "painter", "era": "1925"})
	Game.reputation = 5
	Game.works.append({"type": "painting", "title": "Rain on the Rue Vavin", "quality": 72, "value": 40, "era": "1925", "day": 1})
	check(OH.gossip().is_empty(), "nobody talks about an unknown")
	Game.reputation = 30
	var g: Array = OH.gossip()
	check(g.size() == 2 and (String(g[0]) + String(g[1])).contains("Rain on the Rue Vavin"), "with a name, strangers talk about your best picture")
	check(OH.gossip().is_empty(), "once a day")
	Game.era_id = "1929"
	Game.day += 1
	check(OH.gossip().is_empty(), "and only about work done in this era")
	Game.day = 1


func test_children() -> void:
	Game.new_game("custom", {"name": "Gamin", "career": "poet", "era": "1874"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.weather = "clear"
	Game.day = 1   # a Monday
	Game.minute = 11 * 60
	check(sl.children_out(), "in 1874, before school was compulsory, children are out all day")
	var kid := false
	for i in 2000:
		sl._step_children(0.1)
		if sl.walkers.any(func(wk): return wk.get("kind", "") == "child" and (wk["node"] as Node).get_node_or_null("toy") != null):
			kid = true
			break
	check(kid, "a child bowls a hoop down the street")
	Game.weather = "snow"
	check(sl.children_out() and sl._snowball_texture() != null, "and in the snow, snowballs")
	Game.weather = "clear"
	Game.era_id = "1925"
	check(not sl.children_out(), "in 1925 they're at school on a Monday morning")
	Game.day = 4
	check(sl.children_out(), "but Thursday is their day off")
	Game.day = 1
	Game.minute = 17 * 60
	check(sl.children_out(), "and they're out after school")
	Game.minute = 12 * 60
	w.queue_free()
func test_timelines() -> void:
	var TL = load("res://scripts/systems/timelines.gd")
	for id in Data.character_order:
		if id != "custom":
			check(TL.cfg().get("lives", {}).get(id, []).size() >= 4, "%s has a real timeline" % id)
	Game.new_game("van_gogh", {})
	var t: String = TL.text()
	check(t.contains("1887 — you are here") and t.find("1886") < t.find("you are here") and t.find("1888") > t.find("you are here"), "Vincent's Paris years, with Arles still ahead")
	Game.new_game("custom", {"name": "X", "career": "poet", "era": "1887"})
	check(TL.text() == "", "a life of your own makes its own timeline")


func test_terrace_drinks() -> void:
	Game.new_game("custom", {"name": "Buveur", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.minute = 9 * 60
	check(["coffee", "croissant"].has(sl.terrace_drink(0.5)), "coffee in the morning")
	Game.minute = 18 * 60
	var green := false
	for i in 20:
		green = green or sl.terrace_drink(i / 20.0) == "absinthe"
	check(green, "absinthe at the green hour in 1887")
	Game.era_id = "1925"
	var any := false
	for i in 20:
		any = any or sl.terrace_drink(i / 20.0) == "absinthe"
	check(not any, "none after the 1915 ban")
	Game.minute = 12 * 60
	w.queue_free()
func test_pets() -> void:
	var PS = load("res://scripts/world/pet.gd")
	Game.new_game("stein", {})
	check(PS.mine().is_empty(), "no Basket yet in 1925")
	Game.era_id = "1929"
	check(String(PS.mine().get("name", "")) == "Basket", "Basket the poodle in 1929")
	var w = WorldScript.new()
	add_child(w)
	if w.player == null:
		var pl := Node2D.new()
		pl.position = Vector2(200, 200)
		w.add_child(pl)
		w.player = pl
	w._place_pet()
	check(w.pet != null, "Basket comes along")
	w.player.position += Vector2(120, 0)
	for i in 120:
		w.pet._process(0.05)
	check(w.pet.position.distance_to(w.player.position) < 30.0, "and keeps up with you")
	w.queue_free()
	Game.new_game("rimbaud", {})
	check(PS.mine().is_empty(), "Rimbaud has no dog")


func test_friend_greetings() -> void:
	var GL = load("res://scripts/world/greet_layer.gd")
	Game.new_game("custom", {"name": "Odette Morel", "career": "poet", "era": "1925"})
	check(GL.greeting("margot", 9 * 60) == "", "strangers don't greet you")
	Game.relationships["margot"] = 30
	check(GL.greeting("margot", 9 * 60) == "Bonjour, Odette!", "a friend says good morning, by your first name")
	check(GL.greeting("margot", 20 * 60).begins_with("Bonsoir"), "and good evening")
	Game.relationships["margot"] = 60
	check(GL.greeting("margot", 9 * 60).length() > "Bonjour, Odette!".length(), "a close friend says more")
	Game.rivalry["margot"] = 40
	check(GL.SNUBS.has(GL.greeting("margot", 9 * 60)), "a rival snubs you")
	Game.rivalry.erase("margot")
	Game.romance["margot"] = 50
	check(GL.greeting("margot", 9 * 60).begins_with("Odette!"), "a sweetheart is glad to see you")
	Game.romance.erase("margot")
	var w = WorldScript.new()
	add_child(w)
	if w.player == null:
		var pl := Node2D.new()
		pl.position = Vector2(200, 200)
		w.add_child(pl)
		w.player = pl
	var n = w.npc_nodes[0]
	n.npc_id = "margot"
	n.visible = true
	n.position = w.player.position + Vector2(10, 0)
	check(w.greet_layer.look() != "", "passing her, she greets you")
	check(w.greet_layer.look() == "", "once a day")
	w.queue_free()
func test_footprints() -> void:
	var FP = load("res://scripts/world/footprints.gd").new()
	add_child(FP)
	Game.weather = "clear"
	FP.step_at(Vector2(0, 0), 0.1)
	FP.step_at(Vector2(20, 0), 0.1)
	check(FP.prints.is_empty(), "no prints on a dry day")
	Game.weather = "snow"
	for i in 10:
		FP.step_at(Vector2(i * 8, 0), 0.1)
	check(FP.prints.size() >= 9, "a trail in the snow")
	check(FP.prints[0]["left"] != FP.prints[1]["left"], "left, right, left")
	FP.step_at(Vector2(80, 0), 40.0)
	check(FP.prints.size() <= 1, "and they fade")
	Game.weather = "clear"
	FP.queue_free()


func test_dreams() -> void:
	var DR = load("res://scripts/systems/dreams.gd")
	for id in Data.character_order:
		check(DR.cfg().get("lives", {}).get(id, []).size() >= 3, "%s dreams" % id)
	Game.new_game("dali", {})
	var seen := 0
	var first := ""
	for d in range(1, 10):
		Game.day = d
		var t: String = DR.tonight()
		if t != "":
			seen += 1
			if first == "":
				first = t
	check(seen == 3, "one night in three")
	check(DR.cfg()["lives"]["dali"].has(first), "his own dreams")
func test_season_light() -> void:
	var DL = load("res://scripts/world/daylight.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = 1
	var spring: float = DL.lamps(20 * 60 + 30)
	Game.day = per + 1
	check(DL.lamps(20 * 60 + 30) < spring, "summer evenings stay light longer")
	check(DL.lamps(13 * 60) == 0.0 and DL.sky(12 * 60).r > 0.95, "noon is noon all year")
	Game.day = 3 * per + 1
	check(DL.lamps(18 * 60 + 15) > 0.5, "winter dark by a quarter past six")
	check(DL.lamps(7 * 60) > 0.0, "and still dark-ish at seven in the morning")
	Game.day = 1


func test_papers_about_you() -> void:
	var PR = load("res://scripts/systems/press.gd")
	Game.new_game("custom", {"name": "Lucienne Vauclair", "career": "painter", "era": "1947"})
	Game.reputation = 10
	check(PR.about_you() == "", "nobody writes about you yet")
	Game.reputation = 45
	var a: String = PR.about_you()
	check(a.contains("Lucienne Vauclair") and PR.morning().contains("Combat"), "then the papers notice you, Combat in 1947")
	Game.reputation = 65
	check(PR.about_you() == "", "a column needs a work to write about")
	Game.works.append({"type": "painting", "title": "Cellar Light", "quality": 60, "value": 30, "era": "1947", "day": 1})
	check(PR.about_you().contains("Cellar Light"), "a whole column on your picture")
	check(PR.about_you() == "", "each only once")


func test_summer_boaters() -> void:
	Game.new_game("custom", {"name": "Canotier", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = per + 2
	check(sl.boater_summer(), "boater weather in summer 1887")
	var straw := 0
	for i in 200:
		if String(sl.random_look().get("hat", "")) == "#d8c078":
			straw += 1
	check(straw > 10, "straw boaters on the street (%d)" % straw)
	Game.era_id = "1947"
	check(not sl.boater_summer(), "gone by 1947")
	Game.day = 1
	w.queue_free()


func test_church_bells() -> void:
	var AU = load("res://scripts/autoload/audio.gd")
	check(AU.make_sfx("bells").size() > 11025 * 4, "a church bell, three strokes")
	check(AU.bell_due(12 * 60 + 2, 3) == "noon:3", "the angelus at noon")
	check(AU.bell_due(10 * 60 + 1, 7) == "mass:7" and AU.bell_due(10 * 60 + 1, 3) == "", "bells for Mass at ten on Sunday only")
	check(AU.bell_due(15 * 60, 3) == "", "quiet in the afternoon")


func test_era_fashion() -> void:
	Game.new_game("custom", {"name": "Modiste", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	var expect := {"1872": "bustle", "1887": "bustle", "1925": "cloche", "1929": "cloche", "1947": "newlook", "1971": "mini"}
	for e in expect:
		Game.era_id = e
		check(sl.era_fashion() == expect[e], "%s dresses: %s" % [e, expect[e]])
	var base := {"coat": "#6a3a5a", "skin": "#e8c4a4", "dress": true}
	var plain: Image = Pixel.character_frames(base)[0].get_image()
	for m in ["bustle", "cloche", "newlook", "mini"]:
		var l := base.duplicate()
		l["marks"] = [m]
		check(Pixel.character_frames(l)[0].get_image().get_data() != plain.get_data(), "the %s changes the silhouette" % m)
	Game.era_id = "1887"
	w.queue_free()


func test_invitations() -> void:
	var IV = load("res://scripts/systems/invitations.gd")
	Game.new_game("custom", {"name": "Convive", "career": "poet", "era": "1947"})
	Game.day = 10
	check(not IV.morning(), "no friends, no suppers")
	Game.relationships["gaston"] = 50
	check(IV.morning() and String(IV.today().get("npc", "")) == "gaston", "Gaston asks you to supper")
	var at: String = IV.today()["at"]
	Game.minute = 15 * 60
	check(IV.actions_at(at).is_empty(), "not till seven")
	Game.minute = 20 * 60
	check(IV.actions_at(at).size() == 1, "at eight, supper is on")
	IV.perform({})
	check(Game.relationship("gaston") > 50 and IV.today().is_empty(), "you go, and you're closer")
	Game.day = 15
	check(IV.morning(), "another invitation days later")
	var rel := Game.relationship("gaston")
	Game.day = 16
	IV.morning()
	check(Game.relationship("gaston") < rel, "missing it stings a little")
	Game.minute = 12 * 60
	Game.day = 1


func test_parasols() -> void:
	Game.new_game("custom", {"name": "Ombrelle", "career": "poet", "era": "1874"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = per + 3
	Game.minute = 14 * 60
	Game.weather = "clear"
	check(sl.parasol_weather(), "a sunny summer afternoon in 1874")
	for i in 40:
		sl._add_walker(true)
	sl._check_parasols()
	var shown := 0
	for wk in sl.walkers:
		var ps = (wk["node"] as Node).get_node_or_null("parasol")
		if ps != null and ps.visible:
			shown += 1
	check(shown > 0, "parasols up (%d)" % shown)
	Game.weather = "rain"
	check(not sl.parasol_weather(), "not in the rain")
	Game.weather = "clear"
	Game.era_id = "1947"
	check(not sl.parasol_weather(), "out of fashion by 1947")
	Game.day = 1
	Game.minute = 12 * 60
func test_washing() -> void:
	Game.new_game("lautrec", {})
	Game.scene_id = "montmartre"
	var w = WorldScript.new()
	add_child(w)
	check(not w.poster_layer.washing.is_empty(), "washing hung out in Montmartre")
	Game.weather = "clear"
	Game.minute = 11 * 60
	check(w.poster_layer.washing_out(), "on a dry morning")
	Game.weather = "rain"
	check(not w.poster_layer.washing_out(), "taken in when it rains")
	Game.weather = "clear"
	Game.minute = 12 * 60
	Game.scene_id = "seine"
	w.queue_free()


func test_weather_talk() -> void:
	var ST = load("res://scripts/systems/small_talk.gd")
	Game.new_game("custom", {"name": "Bavard", "career": "poet", "era": "1925"})
	Game.weather = "clear"
	check(ST.remark("margot") == "", "nothing to say about a clear day")
	Game.weather = "snow"
	var any := false
	for d in range(1, 5):
		Game.day = d
		var r: String = ST.remark("margot")
		any = any or ST.REMARKS["snow"].has(r)
	check(any, "snow gets talked about")
	Game.weather = "clear"
	Game.day = 1
func test_morning_sweepers() -> void:
	Game.new_game("custom", {"name": "Matinal", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.weather = "clear"
	Game.minute = 7 * 60
	check(sl.sweeping_hour(), "the gutters are swept in the early morning")
	var found := false
	for i in 1000:
		sl._step_sweepers(0.1)
		if sl.walkers.any(func(wk): return wk.get("kind", "") == "sweeper" and (wk["node"] as Node).get_node_or_null("broom") != null):
			found = true
			break
	check(found, "a cantonnier with his broom")
	Game.minute = 12 * 60
	check(not sl.sweeping_hour(), "done by noon")
	w.queue_free()


func test_autobus() -> void:
	var SP = load("res://scripts/art/street_props.gd")
	var img := Image.create(48, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	SP.paint("autobus", img, RandomNumberGenerator.new(), 0)
	check(img.get_pixel(20, 14).a > 0.0 and img.get_pixel(20, 6).r > 0.8, "a green-and-cream bus")
	var SLd: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/street_life.json"))
	var kinds := []
	for v in SLd["eras"]["1887"]["vehicles"]:
		kinds.append(v[0])
	check(not kinds.has("autobus"), "no motor buses in 1887")


func test_lamp_colours() -> void:
	var NL = load("res://scripts/world/night_lights.gd")
	var gas: Color = NL.lamp_colour("1872")
	var mantle: Color = NL.lamp_colour("1925")
	var mercury: Color = NL.lamp_colour("1971")
	check(gas.r > gas.b + 0.4, "gas flames burn yellow in 1872")
	check(mantle.g > gas.g, "the gas mantles of the 1920s are whiter")
	check(mercury.b > mercury.r, "mercury lamps are blue-white in 1971")
func test_evening_couples() -> void:
	Game.new_game("custom", {"name": "Amoureux", "career": "poet", "era": "1925"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	var per := int(Data.weather.get("days_per_season", 14))
	Game.day = per + 2
	Game.weather = "clear"
	Game.minute = 20 * 60
	check(sl.strolling_hour(), "a fine summer evening")
	var pair := false
	for i in 2000:
		sl._step_couples(0.1)
		if sl.walkers.filter(func(wk): return wk.get("kind", "") == "couple").size() >= 2:
			pair = true
			break
	check(pair, "a couple strolls by")
	Game.weather = "rain"
	check(not sl.strolling_hour(), "not in the rain")
	Game.weather = "clear"
	Game.day = 1
	Game.minute = 12 * 60
	w.queue_free()


func test_first_met() -> void:
	Game.new_game("hemingway", {})
	Game.ui_lock = 0
	Game.day = 4
	Game.talk_to("sylvia")
	var JN = load("res://scripts/systems/journal_book.gd")
	var t: String = JN.met_text("sylvia")
	check(t.begins_with("first met in 1925, on day 4"), "the journal remembers meeting Sylvia (%s)" % t)
	Game.day = 9
	Game.talk_to("sylvia")
	check(JN.met_text("sylvia") == t, "only the first time counts")
	Game.day = 1
func test_anglers() -> void:
	Game.new_game("custom", {"name": "Pecheur", "career": "poet", "era": "1874"})
	Game.weather = "clear"
	Game.minute = 10 * 60
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	sl._place_anglers()
	check(sl.water_tiles.is_empty() or not sl.anglers.is_empty(), "anglers on the bank by the Seine")
	Game.weather = "rain"
	sl._place_anglers()
	check(sl.anglers.is_empty(), "gone home in the rain")
	Game.weather = "clear"
	Game.minute = 12 * 60
	w.queue_free()


func test_chimney_smoke() -> void:
	Game.new_game("custom", {"name": "Fumee", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var cs = w.chimney_smoke
	var per := int(Data.weather.get("days_per_season", 14))
	check(not cs.stacks.is_empty(), "chimneys on the roofs")
	Game.day = 2
	Game.minute = 12 * 60
	check(cs.intensity() == 0.0, "no fires lit on a spring day")
	Game.day = 3 * per + 2
	Game.minute = 7 * 60
	check(cs.intensity() == 1.0, "every stove going on a winter morning")
	for i in 60:
		cs.step(0.1)
	check(not cs.puffs.is_empty(), "smoke rises")
func test_sunday_promenade() -> void:
	Game.new_game("custom", {"name": "Flaneur", "career": "poet", "era": "1925"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.weather = "clear"
	Game.minute = 15 * 60
	Game.day = 6
	var sat: int = sl.target_passers()
	Game.day = 7
	check(sl.sunday_afternoon() and sl.target_passers() > sat, "more people out on a Sunday afternoon")
	Game.day = 1
	Game.minute = 12 * 60
	w.queue_free()


func test_regulars() -> void:
	var RG = load("res://scripts/systems/regulars.gd")
	Game.new_game("custom", {"name": "Habitue", "career": "poet", "era": "1929"})
	check(RG.on_location("market") == "", "nobody's a regular at the market")
	for i in 9:
		RG.on_location("coupole")
	check(not RG.is_regular("coupole"), "not after nine visits")
	check(RG.on_location("coupole").contains("regular"), "the tenth makes you a regular")
	var social := float(Game.needs["social"])
	Game.day += 1
	check(RG.on_location("coupole") != "" and float(Game.needs["social"]) > social, "they nod as you come in")
	check(RG.on_location("coupole") == "", "once a day")
	Game.era_id = "1947"
	check(not RG.is_regular("coupole"), "a new era, a new start")
	Game.day = 1


func test_vendanges() -> void:
	var FE = load("res://scripts/systems/festivals.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	Game.new_game("custom", {"name": "Vigneron", "career": "poet", "era": "1947"})
	Game.day = 2 * per + 5 + 1
	check(String(FE.today().get("id", "")) == "vendanges", "the Montmartre grape harvest in October 1947")
	Game.era_id = "1929"
	check(FE.today().is_empty(), "no harvest before the vineyard was planted in 1933")
	Game.day = 1


## Day 236: All Saints', Saint Catherine's Day and Epiphany, on their real dates.
func test_autumn_festivals() -> void:
	var FE = load("res://scripts/systems/festivals.gd")
	var BD = load("res://scripts/systems/birthdays.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	var start := {"Spring": 0, "Summer": 1, "Autumn": 2, "Winter": 3}
	Game.new_game("custom", {"name": "Midinette", "career": "poet", "era": "1925"})
	Game.ui_lock = 0
	for row in [["toussaint", 11, 1], ["sainte_catherine", 11, 25], ["epiphany", 1, 6]]:
		var gd: Array = BD.game_date(row[1], row[2])
		Game.day = int(start[gd[0]]) * per + int(gd[1]) + 1
		check(String(FE.today().get("id", "")) == row[0], "%s falls on its real date" % row[0])
	Game.day = 2 * per + 9 + 1
	Game.needs["social"] = 50.0
	FE.morning()
	check(is_equal_approx(float(Game.needs["social"]), 50.0), "All Saints' is no party")
	check(FE.remembered() == "", "your own bohemian has no one in the books to remember")
	Game.character_id = "colette"
	check(FE.remembered().contains("Sido"), "Colette remembers Sido")
	Game.day = 1
	check(FE.remembered() == "", "only on the day")
	Game.character_id = "custom"
	var wf = WorldScript.new()
	add_child(wf)
	wf.load_scene("montparnasse")
	var shops: Array = wf.festival_layer.fronts().map(func(s): return s["shop"])
	check(shops.has("boulangerie"), "there's a baker's window for the galette in Montparnasse")
	check(not shops.has("coupole"), "and nothing stands at La Coupole before it was built")
	wf.queue_free()
	Game.day = 2 * per + 12 + 1
	Game.minute = 14 * 60
	Game.weather = "clear"
	Game.scene_id = "seine"
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	check(sl.catherinettes_out(), "the catherinettes are out in Paris in the afternoon")
	sl._add_catherinettes()
	var girls: Array = sl.walkers.filter(func(x): return x.get("kind", "") == "catherinette")
	check(girls.size() == 3 and girls.all(func(g): return g["node"].has_node("hat")), "three of them, each with her hat")
	check(girls[0]["path"] == girls[2]["path"], "going the same way")
	Game.scene_id = "london"
	check(not sl.catherinettes_out(), "but not in London")
	Game.scene_id = "seine"
	Game.era_id = "1887"
	check(FE.today().is_empty(), "the hats belong to the twentieth century here")
	Game.era_id = "1925"
	Game.minute = 22 * 60
	sl._step_catherinettes(0.1)
	check(girls.all(func(g): return g["path"].is_empty()), "and by ten they have gone in to dance")
	w.queue_free()
	Game.day = 1
	Game.minute = 12 * 60
	Game.ui_lock = 0
	Game.running = false


func test_lamp_moths() -> void:
	Game.new_game("custom", {"name": "Papillon", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var lm = w.lamp_moths
	var per := int(Data.weather.get("days_per_season", 14))
	Game.weather = "clear"
	Game.day = per + 2
	Game.minute = 23 * 60
	check(lm.lamps.is_empty() or (lm.active() and lm.moth_positions().size() == lm.lamps.size() * 3), "moths round every lamp on a summer night")
	Game.minute = 12 * 60
	check(not lm.active(), "none by day")
	Game.day = 3 * per + 2
	Game.minute = 23 * 60
	check(not lm.active(), "none in winter")
	Game.day = 1
	Game.minute = 12 * 60
	w.queue_free()


func test_postman() -> void:
	Game.new_game("custom", {"name": "Facteur", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.minute = 9 * 60
	var found := false
	for i in 1000:
		sl._step_postman(0.1)
		if sl.walkers.any(func(wk): return wk.get("kind", "") == "postman" and (wk["node"] as Node).get_node_or_null("satchel") != null):
			found = true
			break
	check(found, "the postman's morning round")
	Game.minute = 16 * 60
	check(sl.post_hour(), "and an afternoon round in 1887")
	Game.era_id = "1971"
	check(not sl.post_hour(), "but only mornings in 1971")
	Game.minute = 12 * 60
	w.queue_free()
func test_diary_by_day() -> void:
	Game.new_game("custom", {"name": "Diariste", "career": "poet", "era": "1887"})
	Game.log_lines.clear()
	Game.day = 2
	Game.log_event("Bought bread.")
	Game.day = 3
	Game.log_event("Met a painter.")
	Game.log_event("Wrote a poem.")
	var JN = load("res://scripts/systems/journal_book.gd")
	var t: String = JN.diary_text()
	check(t.find("Day 3 · Wednesday") < t.find("Day 2 · Tuesday") and t.find("Wrote a poem") < t.find("Bought bread"), "the diary shows the newest day first, under its heading")
	Game.day = 1


func test_places_known() -> void:
	Game.new_game("custom", {"name": "Habitant", "career": "poet", "era": "1887"})
	var JN = load("res://scripts/systems/journal_book.gd")
	check(JN.places().is_empty(), "nowhere yet")
	Game.bump("visit:cafe", 5)
	Game.bump("visit:market", 2)
	var t: String = "\n".join(PackedStringArray(JN.places()))
	check(t.contains("5 visits") and t.find("5 visits") < t.find("2 visits"), "your places, most visited first")


func test_gifts() -> void:
	var GF = load("res://scripts/systems/gifts.gd")
	Game.new_game("custom", {"name": "Donateur", "career": "poet", "era": "1925"})
	Game.money = 10
	var a: Array = GF.actions_at("flowers")
	check(a.size() == 1 and String(a[0]["label"]).contains("violets"), "violets to give at the flower cart")
	GF.perform(a[0])
	check(GF.carrying() == "a bunch of violets" and Game.money < 10, "you carry them")
	check(GF.actions_at("bookstalls").is_empty(), "one gift at a time")
	var rel := Game.relationship("margot")
	check(GF.on_talk("margot") and Game.relationship("margot") > rel and GF.carrying() == "", "Margot is touched")
	Game.money = 0
	check(GF.blocker(GF.actions_at("market")[0]) != "", "no money, no oranges")


func test_errands_on_hud() -> void:
	var HUD = load("res://scripts/ui/hud.gd")
	Game.new_game("monet", {})
	check(HUD.errand_lines().is_empty(), "nothing to do yet")
	Game.set_flag("favour_asked:monet_0")
	Game.set_flag("gift:a bag of oranges")
	var l: Array = HUD.errand_lines()
	check(l.size() == 2 and String(l[0]).begins_with("Favour for Camille") and String(l[1]).contains("oranges"), "the favour and the gift show under the goals")
func test_gift_likes() -> void:
	var GF = load("res://scripts/systems/gifts.gd")
	Game.new_game("custom", {"name": "Donateur", "career": "poet", "era": "1925"})
	Game.set_flag("gift:a bag of oranges")
	var r1 := Game.relationship("ruth")
	GF.on_talk("ruth")
	var plain := Game.relationship("ruth") - r1
	Game.set_flag("gift:an old book of poems")
	var r2 := Game.relationship("sylvia")
	GF.on_talk("sylvia")
	check(Game.relationship("sylvia") - r2 > plain, "Sylvia Beach loves a book more than Ruth loves oranges")
	for k in GF.LIKES:
		for id in GF.LIKES[k]:
			check(Data.npcs.has(id), "%s is someone in the game" % id)


func test_barrel_organ() -> void:
	var AU = load("res://scripts/autoload/audio.gd")
	var buf: PackedFloat32Array = AU.make_sfx("barrel_organ")
	var loud := 0.0
	for i in range(0, buf.size(), 97):
		loud = maxf(loud, absf(buf[i]))
	check(buf.size() > 11025 * 5 and loud > 0.05, "the organ grinder's waltz plays")


## Day 229: a soak test. Every era, on the Seine, through a whole day and night in each season and
## kind of weather, driving every street-life step and layer: nothing may error (CI fails on any
## script error), and the street keeps its people within bounds.
func test_world_soak() -> void:
	var per := int(Data.weather.get("days_per_season", 14))
	for e in Data.eras:
		Game.new_game("custom", {"name": "Soak", "career": "poet", "era": String(e)})
		Game.ui_lock = 0
		Game.scene_id = "seine"
		var w = WorldScript.new()
		add_child(w)
		if w.player == null:
			var pl := Node2D.new()
			pl.position = Vector2(200, 200)
			w.add_child(pl)
			w.player = pl
		var most := 0
		for season in 4:
			Game.day = season * per + 1 + (season * 3) % 7
			Game.weather = ["clear", "rain", "snow", "fog", "heat", "storm"][(season + int(String(e)) ) % 6]
			for hour in range(0, 24, 2):
				Game.minute = hour * 60 + 15
				for i in 10:
					w.street_life._process(0.2)
					for layer in [w.poster_layer, w.overheard_layer, w.greet_layer, w.footprints, w.chimney_smoke, w.lamp_moths, w.river_mist, w.festival_layer]:
						if layer != null and layer.has_method("_process"):
							layer._process(0.2)
				most = maxi(most, w.street_life.walkers.size())
				w.player.position += Vector2(9, 0)
		check(most < 80, "the street in %s stays sane all year (at most %d people)" % [e, most])
		remove_child(w)
		w.free()   # at once, so the soak doesn't pile deferred calls on the message queue
	Game.weather = "clear"
	Game.minute = 12 * 60
	Game.day = 1
func test_river_mist() -> void:
	Game.new_game("custom", {"name": "Brume", "career": "poet", "era": "1874"})
	Game.scene_id = "seine"
	var w = WorldScript.new()
	add_child(w)
	var rm = w.river_mist
	var per := int(Data.weather.get("days_per_season", 14))
	Game.weather = "clear"
	Game.day = 2 * per + 2
	Game.minute = 7 * 60
	check(rm.water.is_empty() or rm.thickness() > 0.5, "mist on the Seine on an autumn morning")
	Game.minute = 10 * 60
	check(rm.water.is_empty() or (rm.thickness() > 0.0 and rm.thickness() < 0.5), "burning off by ten")
	Game.minute = 13 * 60
	check(rm.thickness() == 0.0, "gone by lunch")
	Game.day = per + 2
	Game.minute = 7 * 60
	check(rm.thickness() == 0.0, "no mist on summer mornings")
	Game.day = 1
	Game.minute = 12 * 60
	w.queue_free()


func test_bouquinistes_shut() -> void:
	var PR = load("res://scripts/art/props.gd")
	var open_img: Image = PR.texture("bouquiniste", {}).get_image()
	var shut_img: Image = PR.texture("bouquiniste_shut", {}).get_image()
	check(open_img.get_size() == shut_img.get_size() and open_img.get_pixel(5, 2) != shut_img.get_pixel(5, 2), "the bouquinistes' boxes close for the night")
func test_met_anniversaries() -> void:
	var BD = load("res://scripts/systems/birthdays.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	Game.new_game("hemingway", {})
	Game.day = 3
	Game.talk_to("sylvia")
	Game.relationships["sylvia"] = 40
	Game.day = 3 + per * 4
	check(BD.anniversaries() == ["sylvia"], "a year since you met Sylvia")
	check(BD.anniversary_morning() == 1 and Game.relationship("sylvia") > 40, "and the friendship warms")
	Game.day = 4 + per * 4
	check(BD.anniversaries().is_empty(), "only on the day")
	Game.day = 1


func test_sandwich_men() -> void:
	Game.new_game("custom", {"name": "Reclame", "career": "poet", "era": "1887"})
	var w = WorldScript.new()
	add_child(w)
	var sl = w.street_life
	Game.weather = "clear"
	Game.minute = 11 * 60
	var found := false
	for i in 2000:
		sl._step_sandwich(0.1)
		if sl.walkers.any(func(wk): return wk.get("kind", "") == "sandwich" and (wk["node"] as Node).get_node_or_null("board") != null):
			found = true
			break
	check(found, "a sandwich-man between his boards")
	Game.era_id = "1971"
	check(not sl.sandwich_era(), "gone by 1971")
	Game.minute = 12 * 60
	w.queue_free()
func test_reveillon() -> void:
	var IV = load("res://scripts/systems/invitations.gd")
	var per := int(Data.weather.get("days_per_season", 14))
	Game.new_game("custom", {"name": "Noel", "career": "poet", "era": "1925"})
	Game.relationships["margot"] = 30
	Game.relationships["jacques"] = 45
	Game.day = 3 * per + 3
	check(IV.christmas_eve(), "the day before Christmas")
	Game.bump("invite_last_day", Game.day - 1)
	check(IV.morning() and String(IV.today()["npc"]) == "jacques", "your closest friend asks you to the réveillon")
	Game.minute = 21 * 60
	IV.perform({})
	check(Game.relationship("jacques") > 45, "and you go")
	Game.minute = 12 * 60
	Game.day = 1


## Android MVP: prompts follow the input in use, the touch controls press the same actions, and
## the phone's Back button behaves like B.
func test_android_input() -> void:
	var IM = load("res://scripts/systems/input_mode.gd")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	pad.pressed = true
	IM.note(pad)
	check(IM.mode == "pad" and IM.interact_key() == "A", "on a pad the prompt says A")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	IM.note(touch)
	check(IM.mode == "touch" and IM.interact_key() == "Tap A", "on a touchscreen, tap A")
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	IM.note(key)
	check(IM.interact_key() == "E", "on a keyboard, E")
	var tc = load("res://scripts/ui/touch_controls.gd").new()
	add_child(tc)
	var actions := []
	for b in tc.buttons:
		actions.append(b.action)
		check(InputMap.has_action(b.action), "the %s button presses a real action" % b.action)
	check(actions.size() == 7 and actions.has("interact") and actions.has("move_left") and actions.has("ui_close"), "a d-pad and A, B, Y on screen")
	check(not tc.visible or DisplayServer.is_touchscreen_available(), "only on a touchscreen")
	tc.queue_free()
	var pg: String = FileAccess.get_file_as_string("res://project.godot")
	check(pg.contains("config/quit_on_go_back=false") and pg.contains('rendering_method.mobile="gl_compatibility"'), "Back doesn't quit, and phones use the compatibility renderer")
	var ep: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	check(ep.contains('platform="Android"') and ep.contains("architectures/arm64-v8a=true"), "an Android export preset for arm64 phones")
	var a_accepts := false
	for e in InputMap.action_get_events("ui_accept"):
		a_accepts = a_accepts or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A)
	check(a_accepts, "A on a pad presses the focused menu button")
	var pad_down := InputEventJoypadButton.new()
	pad_down.button_index = JOY_BUTTON_DPAD_DOWN
	pad_down.pressed = true
	check(pad_down.is_action("ui_down"), "and the d-pad moves between buttons")
	var TS = load("res://scripts/ui/title_screen.gd")
	var ts = TS.new()
	add_child(ts)
	ts.show_characters()
	var fb = TS.first_button(ts._content)
	check(fb != null and String(fb.text) != "Back", "on the character page a pad starts on a life, not on Back")
	ts.queue_free()
	var KB = load("res://scripts/systems/keybinds.gd")
	check(KB.help_text("pad").contains("Start  menu") and KB.help_text("touch").contains("A  do") and KB.help_text().contains("interact"), "the help line names the controls in use")
	var PRP = load("res://scripts/systems/pad_replay.gd")
	check(not PRP.wanted(), "the pad replay only runs when the emulator test asks for it")
	check(PRP.BUTTONS["A"] == JOY_BUTTON_A and PRP.BUTTONS["START"] == JOY_BUTTON_START, "it presses real pad buttons")


## Day 234: a phone can close the game in the background, so pausing keeps your place in a file of
## its own, and never writes over the player's save.
func test_resume_file() -> void:
	var real_prefix: String = SaveLoad.prefix
	SaveLoad.prefix = "user://test_resume"
	for s in range(1, SaveLoad.SLOTS + 1):
		SaveLoad.clear_resume(s)
		if SaveLoad.has_slot(s):
			DirAccess.remove_absolute(SaveLoad.path(s))
	Game.running = false
	check(not SaveLoad.save_resume() and not SaveLoad.has_save(), "nothing to keep on the title screen")
	Game.new_game("custom", {"name": "Nomade", "career": "poet", "era": "1887"})
	Game.day = 6
	check(SaveLoad.save_resume() and SaveLoad.has_resume(1) and not SaveLoad.has_slot(1), "pausing writes the resume file, not the slot")
	check(SaveLoad.has_save() and SaveLoad.latest_slot() == 1 and SaveLoad.slot_info(1).contains("day 6"), "and the title offers it")
	check(SaveLoad.free_slot() == 2, "a new life won't take a slot that's only been paused")
	Game.day = 99
	check(SaveLoad.continue_game(1) and Game.day == 6 and Game.running, "Continue goes back to where you left off")
	SaveLoad.save_game()
	check(SaveLoad.has_slot(1) and not SaveLoad.has_resume(1), "saving by hand makes the resume file redundant")
	Game.day = 8
	SaveLoad.save_resume()
	check(SaveLoad.load_game(1) and Game.day == 6, "F9 still loads your own save")
	check(SaveLoad.continue_game(1) and Game.day == 8, "Continue takes the newer one")
	var f := FileAccess.open(SaveLoad.resume_path(1), FileAccess.WRITE)
	f.store_string("{ half a fi")
	f.close()
	check(SaveLoad.continue_game(1) and Game.day == 6, "a damaged resume file falls back to your save")
	SaveLoad.clear_resume(1)
	DirAccess.remove_absolute(SaveLoad.path(1))
	SaveLoad.prefix = real_prefix
	SaveLoad.slot = 1
	Game.ui_lock = 0
	Game.running = false


## Day 234: the HUD, the title and the levels on a wide phone and on a squarer tablet.
func test_any_screen_shape() -> void:
	var SF = load("res://scripts/systems/screen_fit.gd")
	check(SF.from_safe_area(Rect2(90, 0, 2190, 1080), Vector2(2280, 1080), Vector2(760, 360)).is_equal_approx(Vector2(30, 0)), "a camera cut-out on the left keeps 30 units clear")
	check(SF.from_safe_area(Rect2(0, 0, 0, 0), Vector2(2280, 1080), Vector2(760, 360)) == Vector2.ZERO, "no safe area reported, nothing kept clear")
	Game.new_game("custom", {"name": "Ecran", "career": "poet", "era": "1887"})
	var hud_script = load("res://scripts/ui/hud.gd")
	var level_script = load("res://scripts/minigames/cafe_shift.gd")
	for dims in [Vector2(640, 360), Vector2(800, 360), Vector2(640, 480)]:
		var frame := Control.new()
		frame.size = dims
		add_child(frame)
		var h = hud_script.new()
		frame.add_child(h)
		var all := Rect2(Vector2.ZERO, dims)
		for c in [h.prompt, h.stat_hub, h._toasts]:
			check(all.encloses(c.get_rect()), "%s fits a %s screen (%s)" % [c.get_class(), dims, c.get_rect()])
		check(absf(h.prompt.get_rect().get_center().x - dims.x / 2.0) < 1.0, "the prompt is in the middle")
		h.set_touch_layout(true)
		check(all.encloses(h.stat_hub.get_rect()) and h.stat_hub.get_rect().end.y < dims.y - 120.0, "the stat hub moves above the d-pad")
		h.set_touch_layout(false)
		var lv = level_script.new()
		frame.add_child(lv)
		check(lv.size == Vector2(640, 360) and lv.position == (dims - Vector2(640, 360)) / 2.0, "a level sits in the middle of a %s screen (%s)" % [dims, lv.position])
		frame.free()
	Game.running = false
	Game.ui_lock = 0


func test_touch_buttons() -> void:
	var tc = load("res://scripts/ui/touch_controls.gd").new()
	add_child(tc)
	var view: Vector2 = tc.get_viewport().get_visible_rect().size
	for b in tc.buttons:
		check(Rect2(Vector2.ZERO, view).encloses(Rect2(b.position, Vector2(tc.R, tc.R) * 2.0)), "%s is on the screen" % b.action)
		check(tc.over_button(b.position + Vector2(tc.R, tc.R)), "a tap on %s belongs to the button, not what's under it" % b.action)
		for o in tc.buttons:
			check(o == b or o.position.distance_to(b.position) > tc.R * 2.0, "%s and %s don't overlap" % [b.action, o.action])
	check(not tc.over_button(view / 2.0), "a tap in the middle goes through")
	tc.queue_free()
	var UK = load("res://scripts/ui/ui_kit.gd")
	var root := VBoxContainer.new()
	var inner := VBoxContainer.new()
	var first := Button.new()
	var back := Button.new()
	inner.add_child(first)
	root.add_child(inner)
	root.add_child(back)
	add_child(root)
	check(UK.first_button(root) == first, "a pad starts on the first choice in a menu, not on Back")
	root.queue_free()


## Day 235: the one-picture ground is the same, pixel for pixel, as the tiles it replaces.
func test_ground_picture() -> void:
	var SM = load("res://scripts/world/scene_map.gd")
	var pal: Dictionary = Data.era("1887").get("palette", {})
	for id in ["seine", "giverny", "backstage"]:
		var sc = SM.load_scene(id)
		var img: Image = Pixel.ground(sc.width(), sc.height(), pal, sc.tile_at).get_image()
		check(img != null and img.get_size() == Vector2i(sc.width(), sc.height()) * 16, "%s: the ground covers the scene" % id)
		var wrong := 0
		for y in sc.height():
			for x in sc.width():
				var t: Array = sc.tile_at(x, y)
				var one: Image = Pixel._tile_images[Pixel._tile_key(t[0], pal, t[1])]
				if img.get_region(Rect2i(x * 16, y * 16, 16, 16)).get_data() != one.get_data():
					wrong += 1
		check(wrong == 0, "%s: every tile is where it was (%d wrong)" % [id, wrong])
	var w = load("res://scripts/world/world.gd").new()
	w._ground = Pixel.ground(1, 1, pal, func(_x, _y): return ["grass", 0])
	w.palette = pal
	check(w._ground == null, "a new season's palette repaints the ground")
	w.free()


## Day 237: a long session mustn't fill the phone's memory with copies of the same pictures.
func test_textures_are_shared() -> void:
	Game.new_game("custom", {"name": "Pigeon", "career": "poet", "era": "1887"})
	var sl = load("res://scripts/world/street_life.gd").new()
	add_child(sl)
	check(sl._umbrella_texture(1) == sl._umbrella_texture(1) and sl._umbrella_texture(1) != sl._umbrella_texture(2), "umbrellas of a pattern share one picture")
	check(sl._animal_texture("dog", 0) == sl._animal_texture("dog", 0) and sl._animal_texture("dog", 0) != sl._animal_texture("cat", 0), "so do dogs, but not with cats")
	var birds := {}
	for i in 40:
		birds[sl._bird_texture()] = true
	check(birds.size() <= 2, "forty pigeons, two pictures at most")
	check(sl._trade_texture("glazier") == sl._trade_texture("glazier"), "and the street traders")
	var mine: Array = Pixel.character_frames({"coat": "#123456"})
	for i in Pixel.PEOPLE_KEPT + 50:
		Pixel.character_frames({"coat": "#%06x" % (i * 97 + 1)})
	check(Pixel._people.size() <= Pixel.PEOPLE_KEPT, "the crowd's pictures are kept to a limit (%d)" % Pixel._people.size())
	check(mine[0].get_width() > 0 and Pixel.character_frames({"coat": "#123456"})[0].get_image().get_data() == mine[0].get_image().get_data(), "and anyone painted again looks the same")
	sl.queue_free()
	Game.ui_lock = 0
	Game.running = false


## Day 238: what the festival pictures showed up.
func test_day_238_fixes() -> void:
	var LE = load("res://scripts/systems/letters.gd")
	check(LE.mid_sentence("Your mother") == "your mother" and LE.mid_sentence("Abel") == "Abel" and LE.mid_sentence("A student in Lyon") == "a student in Lyon", "only names keep their capital inside a sentence")
	var cards: Array = []
	var catch := func(title: String, _body: String) -> void: cards.append(title)
	Events.story_card.connect(catch)
	Game.new_game("colette")
	var later: String = Data.plots["colette_1947"]["title"]
	check(cards.any(func(t): return t.begins_with(Data.plots["colette"]["title"])), "a life opens with its own story")
	check(not cards.any(func(t): return t.begins_with(later)), "and doesn't give away the later chapter")
	cards.clear()
	Plots._announce_later_chapters("colette")
	check(cards.any(func(t): return t.begins_with(later)), "which is announced when the first one ends")
	Events.story_card.disconnect(catch)
	var hub = load("res://scripts/ui/time_hub.gd").new()
	add_child(hub)
	for h in [6, 10, 14, 19, 23]:
		Game.minute = h * 60
		hub.refresh()
		check(hub._part.position.x + hub._part.get_minimum_size().x <= hub.SIZE.x - 1.0 and hub._part.position.x >= hub._time.position.x + hub._time.get_minimum_size().x, "\"%s\" fits beside the time" % hub._part.text)
	hub.queue_free()
	Game.new_game("lautrec")
	Game.minute = 12 * 60
	Game.ui_lock = 0
	Game.running = false


## Day 239: the places you travel to are furnished, with pictures of their own.
func test_travel_places() -> void:
	var TP = load("res://scripts/art/travel_props.gd")
	var PR = load("res://scripts/art/props.gd")
	check(TP.kinds().size() >= 60, "the travel pictures load (%d)" % TP.kinds().size())
	var empty: Array = []
	for k in TP.kinds():
		var img: Image = PR.texture(k, {}).get_image()
		if img.get_size() != TP.size_of(k) * 16 or img.get_used_rect().get_area() < 20:
			empty.append(k)
	check(empty.is_empty(), "every one paints something, at its size (%s)" % ", ".join(empty))
	var bare: Array = []
	for id in ["arcueil", "asnieres", "belley", "brest", "cadaques", "chicago", "essoyes", "london", "malrome", "milandes", "pamplona", "riviera", "rozven", "saint_bernard", "vallauris"]:
		if Data.scenes[id].get("props", []).size() < 15:
			bare.append(id)
	check(bare.is_empty(), "no place is left bare (%s)" % ", ".join(bare))
	check(PR.size_of("rail_bridge") == Vector2i(3, 6) and PR.size_of("warship") == Vector2i(12, 4), "sizes come from whichever painter knows the picture")
	Game.new_game("dali")
	Game.ui_lock = 0
	Game.minute = 11 * 60
	Game.weather = "clear"
	var w = WorldScript.new()
	add_child(w)
	w.load_scene("seine")
	w.rebuild()
	w.load_scene("cadaques")
	w.rebuild()
	var sl = w.street_life
	check(not sl.walkers.is_empty(), "there are people about in Cadaqués, on the sand and the lanes")
	check(sl.anglers.all(func(a): return not w.is_solid_at(a.position - Vector2(0, 5))), "and nobody fishing from the middle of the sea")
	w.load_scene("pamplona")
	w.rebuild()
	check(sl.open_tiles.size() > 100 and not sl.open_tiles.any(func(t): return Rect2i(34, 2, 12, 8).has_point(t)), "nobody strolls through the bullring")
	w.queue_free()
	Game.running = false
	var FA = load("res://scripts/art/facades.gd")
	var looks := {}
	for st in ["brick", "whitewash", "stone", "plaster"]:
		looks[FA.building({"x": 0, "y": 0, "w": 8, "h": 5, "style": st, "seed": 1}, {}, 0.0).get_image().get_data()] = true
	check(looks.size() == 4, "the new wall styles each look different")
