extends Node
## Root scene: builds the world, the player and every UI layer, and routes global input.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const ScreenFit = preload("res://scripts/systems/screen_fit.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const PadReplay = preload("res://scripts/systems/pad_replay.gd")
const TouchControlsScript = preload("res://scripts/ui/touch_controls.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const WorldScript = preload("res://scripts/world/world.gd")
const PlayerScript = preload("res://scripts/world/player.gd")
const StreetNotes = preload("res://scripts/systems/street_notes.gd")
const HudScript = preload("res://scripts/ui/hud.gd")
const ActionMenuScript = preload("res://scripts/ui/action_menu.gd")
const DialogueScript = preload("res://scripts/ui/dialogue_box.gd")
const StoryScript = preload("res://scripts/ui/story_card.gd")
const CardTableScript = preload("res://scripts/ui/card_table.gd")
const History = preload("res://scripts/systems/history.gd")
const SceneTravel = preload("res://scripts/systems/scene_travel.gd")
const JournalScript = preload("res://scripts/ui/journal.gd")
const EraMenuScript = preload("res://scripts/ui/era_menu.gd")
const Lives = preload("res://scripts/systems/lives.gd")
const Memoirs = preload("res://scripts/systems/memoirs.gd")
const TitleScript = preload("res://scripts/ui/title_screen.gd")
const WeatherFxScript = preload("res://scripts/world/weather_fx.gd")
const SettingsScript = preload("res://scripts/ui/settings_menu.gd")
const Vignettes = preload("res://scripts/systems/vignettes.gd")
const Routines = preload("res://scripts/systems/routines.gd")
const CafeJob = preload("res://scripts/systems/cafe_job.gd")

const Demons = preload("res://scripts/systems/demons.gd")
const Making = preload("res://scripts/systems/making.gd")
const MakingScreen = preload("res://scripts/ui/making_screen.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const FindCard = preload("res://scripts/ui/find_card.gd")
const WorkPicker = preload("res://scripts/ui/work_picker.gd")
const PayInKind = preload("res://scripts/systems/pay_in_kind.gd")
const Table = preload("res://scripts/systems/table.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")
const Bargain = preload("res://scripts/systems/bargain.gd")
const BargainScreen = preload("res://scripts/ui/bargain_screen.gd")
const Exhibition1971 = preload("res://scripts/systems/exhibition_1971.gd")
const ExhibitionScreen = preload("res://scripts/ui/exhibition_screen.gd")
const EveningScreen = preload("res://scripts/ui/evening_screen.gd")
const NailScreen = preload("res://scripts/ui/nail_screen.gd")
const PaperScreen = preload("res://scripts/ui/paper_screen.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const LifeCard = preload("res://scripts/ui/life_card.gd")
const NightPage = preload("res://scripts/ui/night_page.gd")
const Bedtime = preload("res://scripts/systems/bedtime.gd")
const Ways = preload("res://scripts/systems/ways.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const Prologue = preload("res://scripts/ui/prologue.gd")
const WayMarker = preload("res://scripts/world/way_marker.gd")
const Press = preload("res://scripts/systems/press.gd")
const Letters = preload("res://scripts/systems/letters.gd")
const Keepsakes = preload("res://scripts/systems/keepsakes.gd")
const Birthdays = preload("res://scripts/systems/birthdays.gd")
const Favours = preload("res://scripts/systems/favours.gd")
const Invitations = preload("res://scripts/systems/invitations.gd")
const Regulars = preload("res://scripts/systems/regulars.gd")
const Gifts = preload("res://scripts/systems/gifts.gd")
const Festivals = preload("res://scripts/systems/festivals.gd")

var world
var player
var ui_root: Control
var hud
var action_menu
var dialogue
var story
var card_table
var journal
var era_menu
var title
var settings
var making
var find_card
var picker
var nail
var paper
var bargain
var exhibition
var evenings
var prologue
var life_card
var night
var ending_first


func _ready() -> void:
	InputMode.start()
	if PadReplay.wanted():   # Android MVP: the emulator test's controller presses
		add_child(PadReplay.new())
	var touch := TouchControlsScript.new()   # Android MVP: on-screen buttons on a touchscreen
	touch.layout_wanted.connect(_on_touch_layout)
	add_child(touch)
	var fx_layer := CanvasLayer.new()
	fx_layer.layer = 5
	add_child(fx_layer)
	fx_layer.add_child(WeatherFxScript.new())
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = UiKit.build_theme()
	layer.add_child(ui_root)

	hud = HudScript.new()
	hud.visible = false
	ui_root.add_child(hud)
	action_menu = ActionMenuScript.new()
	ui_root.add_child(action_menu)
	dialogue = DialogueScript.new()
	ui_root.add_child(dialogue)
	journal = JournalScript.new()
	ui_root.add_child(journal)
	era_menu = EraMenuScript.new()
	ui_root.add_child(era_menu)
	title = TitleScript.new()
	ui_root.add_child(title)
	settings = SettingsScript.new()
	settings.large_text_changed.connect(_on_large_text)
	settings.steps_skipped.connect(_on_steps_skipped)
	ui_root.add_child(settings)
	card_table = CardTableScript.new()   # v3.1: the café card game
	ui_root.add_child(card_table)
	making = MakingScreen.new()   # day 240: painting what you see, writing what you heard
	ui_root.add_child(making)
	find_card = FindCard.new()   # day 241: something of yours, in another year
	ui_root.add_child(find_card)
	Events.find_opened.connect(func(id: String) -> void: find_card.open_at.call_deferred(id))
	picker = WorkPicker.new()   # day 241: choose one of your works
	ui_root.add_child(picker)
	nail = NailScreen.new()   # day 244: Saturday
	ui_root.add_child(nail)
	paper = PaperScreen.new()   # and Sunday
	ui_root.add_child(paper)
	Events.paper_out.connect(func() -> void: paper.pending = true)
	bargain = BargainScreen.new()   # day 245: late, at home
	ui_root.add_child(bargain)
	Events.bargain_offered.connect(func() -> void: bargain.open_offer.call_deferred(Bargain.offer()))
	bargain.finished.connect(func() -> void: action_menu.close_modal())
	exhibition = ExhibitionScreen.new()   # day 246: 1971
	ui_root.add_child(exhibition)
	Events.exhibition_opened.connect(func() -> void:
		action_menu.close_modal()
		exhibition.open_show.call_deferred(Exhibition1971.show()))
	exhibition.life_ended.connect(func() -> void: Lives.retire())
	title.exhibition_wanted.connect(func(show: Dictionary) -> void: exhibition.open_show(show, true))
	evenings = EveningScreen.new()   # day 247: from the title, and at Ondine's
	ui_root.add_child(evenings)
	Events.evenings_opened.connect(func() -> void:
		action_menu.close_modal()
		evenings.open_list.call_deferred())
	title.evenings_wanted.connect(func() -> void: evenings.open_list())
	evenings.closed.connect(func() -> void:
		if title.visible:
			title._focus_first())
	exhibition.closed.connect(func() -> void:
		if title.visible:
			title._focus_first())
	nail.finished.connect(func() -> void:
		if action_menu.is_open:
			action_menu.rebuild()
			action_menu._focus_first())
	dialogue.give_requested.connect(_give_work)
	action_menu.picking_requested.connect(_pay_in_kind)
	action_menu.making_requested.connect(func(a: Dictionary) -> void:
		making.world = world
		making.open_for(a))
	making.finished.connect(func() -> void:
		_check_first_steps()   # day 248: what was in the frame
		if action_menu.is_open:
			action_menu.rebuild()
			action_menu._focus_first())
	prologue = Prologue.new()   # day 248: how it begins, and an hour into the first life
	ui_root.add_child(prologue)
	title.prologue_wanted.connect(func() -> void:
		title.visible = false
		prologue.begin())
	prologue.chosen.connect(_on_prologue_chosen)
	prologue.closed.connect(func() -> void: hud.refresh())
	story = StoryScript.new()
	ui_root.add_child(story)
	life_card = LifeCard.new()   # day 250: who you are, what you want, how you live
	ui_root.add_child(life_card)
	life_card.begun.connect(_on_life_begun)
	life_card.closed.connect(func() -> void: hud.refresh())
	settings.pages_wanted.connect(func() -> void: life_card.again())
	journal.pages_wanted.connect(func() -> void: life_card.again())
	ending_first = load("res://scripts/ui/ending_first.gd").new()
	ui_root.add_child(ending_first)
	night = NightPage.new()      # and three lines at bedtime
	ui_root.add_child(night)
	night.closed.connect(func() -> void:
		story.wait = false
		story.release())
	Events.slept.connect(_on_slept)
	Events.how_asked.connect(func() -> void: journal.open_journal("you"))

	_fit_hud()
	get_viewport().size_changed.connect(_fit_hud)
	Events.game_started.connect(_on_game_started)
	Events.game_over.connect(_on_game_over)
	Events.location_opened.connect(func(id): action_menu.open_location(id))
	Events.location_opened.connect(func(id): Vignettes.on_location(id))   # day 209: scenes at the haunts
	Events.location_opened.connect(func(id): Routines.on_location(id))   # day 210: each life's daily habit
	Events.location_opened.connect(func(id): Regulars.on_location(id))   # day 222: becoming a regular
	Events.location_opened.connect(func(id): Making.on_location(id))   # day 240: learning by looking
	Events.location_opened.connect(func(id): Bargain.on_location(id))   # day 245: somebody's waiting up for you
	Events.minigame_requested.connect(_open_minigame)   # day 210: the café shift
	Events.dialogue_requested.connect(func(id): dialogue.talk(id))
	action_menu.travel_requested.connect(func(): era_menu.open_menu())
	Events.era_changed.connect(_on_era_changed)
	Events.scene_changed.connect(_on_scene_changed)
	# v3: real history arrives as plots advance and days pass.
	Events.plot_advanced.connect(func(_p, _s): History.deliver())
	Events.plot_advanced.connect(func(_p, _s): Keepsakes.check())   # day 211: keepsakes
	Events.day_started.connect(func(_d): History.deliver())
	Events.day_started.connect(func(_d) -> void:
		if FirstSteps.is_open("bad_nights"):   # day 250: not in the first week
			Demons.check())   # day 210: the inner demon comes
	Events.day_started.connect(func(_d): Press.morning())   # day 211: the morning papers
	Events.day_started.connect(func(_d): Letters.morning())   # day 211: the post
	Events.day_started.connect(func(_d): Birthdays.morning())   # day 212: your birthday
	Events.day_started.connect(func(_d): Birthdays.friends_morning())   # and your friends'
	Events.day_started.connect(func(_d): Birthdays.anniversary_morning())   # day 230: a year since you met
	Events.dialogue_requested.connect(func(id): Birthdays.on_talk(id))
	Events.dialogue_requested.connect(func(id): Gifts.on_talk(id))   # day 226
	Events.day_started.connect(func(_d) -> void:   # day 212: favours; day 219: suppers
		if FirstSteps.is_open("people"):
			Favours.morning()
			Invitations.morning())
	Events.day_started.connect(func(_d): Festivals.morning())   # day 211: the year's festivals
	Events.day_started.connect(func(d) -> void:   # day 250: Ondine's story, once you've your feet under you
		if d == (8 if FirstSteps.on() else 3) and int(Game.plot_state.get("lost_hours", {}).get("step", 1)) == 0:
			Plots.announce_current("shared"))
	Events.day_started.connect(func(_d): Legacy.morning())   # day 241: Madame Personne
	Events.day_started.connect(func(_d) -> void:
		if FirstSteps.is_open("table"):
			Table.morning())   # day 243: who comes to your table, and who doesn't
	Events.day_started.connect(func(_d): Verdict.morning())   # day 244: the nail, and Sunday's paper
	Events.day_started.connect(func(_d) -> void:
		if FirstSteps.is_open("bad_nights"):
			Bargain.morning())   # day 245: a good stretch, or a week that's owed
	Events.plot_advanced.connect(func(_p, _s): Legacy.rename())
	Events.game_started.connect(Legacy.rename)
	Events.minigame_requested.connect(_open_demon)


## Day 248: whose it was. "" is somebody else's: the whole list.
func _on_prologue_chosen(life: String) -> void:
	if life == "":
		title.visible = true
		title.show_characters()
		return
	FirstSteps.wanted = true
	LifeCard.wanted = true
	Game.new_game(life)


## Day 250: the opening pages have been read, and Paris is as hard as you asked.
func _on_life_begun() -> void:
	Bedtime.wake()
	story.wait = false
	Events.stats_changed.emit()
	if not FirstSteps.hides("stories") and story._queue.is_empty():
		Plots.announce_current()
	story.release()


## Day 250: you've slept. Three lines about yesterday, then whatever the morning brings.
func _on_slept() -> void:
	if not Game.running:
		return
	var p := Bedtime.page()
	Bedtime.wake()
	if Game.night_page and not Game.last_night.is_empty():
		action_menu.close_modal()
		night.show_page(p)


## Day 248: in a first life, has the thing to do been done?
func _check_first_steps() -> void:
	var did := FirstSteps.check()
	if did == "":
		return
	hud.refresh()
	match did:
		"make":
			var w := FirstSteps.in_the_frame()
			action_menu.close_modal()
			if not w.is_empty():
				prologue.reveal(w)
				await prologue.closed
			# idea/see-the-ending-first: and what becomes of it is up to you
			if not Game.works.is_empty():
				ending_first.open_for(Game.works.back())
		"eat":
			Plots.announce_current()   # what people want of you
			story.release()


## "I know all this", from the settings menu.
func _on_steps_skipped() -> void:
	hud.refresh()
	Plots.announce_current()
	story.release()


## Day 242: supper, or the rent, for one of your works.
func _pay_in_kind(a: Dictionary) -> void:
	if a["picks"] == "nail":   # day 244
		picker.open_for("For the nail", String(a.get("hint", "")), Verdict.can_hang(), func(w: Dictionary) -> void: nail.open_for(a, w), Verdict.note, "Hang this one")
		return
	var rent: bool = a["picks"] == "rent"
	picker.open_for("Against the rent" if rent else "For your supper",
		"The concierge will take one, if it's good enough. You won't see it again." if rent else "The patron will take one. You won't see it again, unless you come in and eat under it.",
		PayInKind.good_enough_for_rent() if rent else PayInKind.edible(),
		func(w: Dictionary) -> void:
			var with := a.duplicate(true)
			with["work"] = w
			Game.do_action(with)
			if action_menu.is_open:
				action_menu.rebuild()
				action_menu._focus_first(),
		func(w: Dictionary) -> String: return PayInKind.says(a, w), "Hand it over")


## Day 241: give a friend something you made.
func _give_work(npc_id: String) -> void:
	var who := String(Data.npcs.get(npc_id, {}).get("name", npc_id))
	picker.open_for("For %s" % who, "What you give away is looked after by somebody who'd miss it.", Game.works.duplicate(),
		func(w: Dictionary) -> void:
			dialogue.say(Legacy.give(npc_id, w)),
		func(w: Dictionary) -> String:
			var e := w.duplicate()
			e["left"] = {"way": "gift", "era": Game.era_id, "who": npc_id, "rep": int(Game.reputation), "loc": "", "day": Game.day}
			return "With %s, it %s." % [who, Legacy.word(e)], "Give this one")


func _on_touch_layout(on: bool) -> void:
	if hud != null:
		hud.set_touch_layout(on)


## Day 234: the HUD keeps clear of a phone's camera cut-out; the world still fills the screen.
func _fit_hud() -> void:
	var inset := ScreenFit.insets(get_viewport())
	hud.offset_left = inset.x
	hud.offset_right = -inset.y


func _on_game_started() -> void:
	title.visible = false
	hud.visible = true
	if world == null:
		world = WorldScript.new()
		add_child(world)
		move_child(world, 0)
		player = PlayerScript.new()
		player.world = world
		world.player = player
		world.add_child(player)
		player.setup_camera_limits(world.size_px())
		var way := WayMarker.new()   # day 248: an arrow, for a first life
		way.world = world
		world.way_marker = way
		world.add_child(way)
	world.load_scene(Game.scene_id)
	player.setup_camera_limits(world.size_px())
	world.rebuild()
	player.refresh_look()
	_place_player_at("home")
	hud.refresh()
	story.wait = false
	if LifeCard.wanted:   # day 250: somebody has just begun this one
		LifeCard.wanted = false
		story.wait = true
		life_card.begin.call_deferred()
	elif Bedtime.been_away(SaveLoad.waiting_since):   # and somebody's come back to this one
		story.wait = true
		night.show_page.call_deferred(Bedtime.so_far())
	SaveLoad.waiting_since = 0
	if Game.last_night.is_empty():
		Bedtime.wake()


## Day 46: a retired life returns to the title screen, which shows its epilogue.
func _on_game_over(_reason: String) -> void:
	hud.visible = false
	title.visible = true
	var lives: Array = Lives.all()
	title.show_past_lives(lives[0] if not lives.is_empty() else {})


func _on_era_changed(_e: String) -> void:
	if player != null:
		world.load_scene(Game.scene_id)   # a loaded save may be in the country
		if Game.scene_id != "seine":
			_place_player_at(SceneTravel.return_at(Game.scene_id))
		else:
			_place_player_at("horloge" if _arrived_by_clock() else "home")


## v3.2: you took the train. The world switches scene, then you step off at the station.
func _on_scene_changed(scene_id: String, arrive_at: String) -> void:
	if world == null:
		return
	world.load_scene(scene_id)
	player.setup_camera_limits(world.size_px())
	_place_player_at(arrive_at)


func _arrived_by_clock() -> bool:
	return action_menu.loc_id == "horloge"


func _place_player_at(loc_id: String) -> void:
	var t: Vector2i = world.spots.get(loc_id, Vector2i(20, 6))
	var p: Vector2i = world._nearest_walkable(t + Vector2i(0, 1))
	player.position = world.standing_at(p)
	player.seated = false
	player.camera.reset_smoothing()


var _looked_at := -1


func _process(_delta: float) -> void:
	if _android_log:
		_process_android_log(_delta)
	if hud == null or not hud.visible or world == null:
		return
	if Game.ui_lock > 0:
		hud.prompt.text = ""
		hud.show_note("")
		return
	if paper.pending:
		paper.open_paper(Game.nail.get("last", {}))
		return
	if FirstSteps.on():   # day 248
		_check_first_steps()
	if Game.minute != _looked_at:   # day 250: once a minute of theirs, not sixty times a second of ours
		_looked_at = Game.minute
		Ways.check()
		if Game.hints_enabled and not FirstSteps.hides("needs") and not hud.telling():
			var news := HowYouAre.news()
			if not news.is_empty():
				hud.tell(news)
	var note: String = world.note_near(player.position)
	hud.show_note(note)
	if note != "":
		StreetNotes.read(note)
	var hand: Dictionary = world.at_hand(player.position)   # day 250: a doorstep is the door's
	if hand.is_empty():
		hud.prompt.text = ""
	elif hand["kind"] == "later":
		hud.prompt.text = "%s. %s." % [Data.location_name(hand["loc"], Game.era_id), hand["text"]]
	elif hand["kind"] == "npc":
		hud.prompt.text = "%s — talk to %s" % [InputMode.interact_key(), Data.npcs.get(hand["npc"].npc_id, {}).get("name", "")]
	else:
		hud.prompt.text = "%s — %s" % [InputMode.interact_key(), Data.location_name(hand["loc"], Game.era_id)]


## Android MVP: remember whether the player is on keys, a pad or the touchscreen.
func _input(event: InputEvent) -> void:
	var was := InputMode.mode
	InputMode.note(event)
	if InputMode.mode != was and hud != null:
		hud.refresh_help()
	if _android_log and (event is InputEventKey or event is InputEventScreenTouch or event is InputEventJoypadButton) and event.is_pressed():
		print("BP: input %s" % event.as_text())


## Android MVP: a heartbeat in the device log (frames per second, whether a life is running), so
## an emulator run can tell a slow device from a stuck one.
var _android_log := OS.has_feature("android")
var _beat := 0.0


func _process_android_log(delta: float) -> void:
	_beat += delta
	if _beat >= 5.0:
		_beat = 0.0
		# Day 234: script time per frame and draw calls tell a slow game from a slow emulator GPU.
		print("BP: fps=%d running=%s ui_lock=%d cpu_ms=%.1f physics_ms=%.1f draws=%d view=%s player=%s" % [
			Engine.get_frames_per_second(), Game.running, Game.ui_lock,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			str(get_viewport().get_visible_rect().size), str(player.position.round()) if player != null else "-"])


## Android MVP: the phone's Back button (or gesture) closes what's open, like B on a pad; with
## nothing open it brings up the menu instead of quitting the game.
## Day 234: when the app goes to the background, keep your place in the resume file.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and Game.running:
		var ok := SaveLoad.save_resume()
		if _android_log:
			print("BP: paused, resume saved=%s day=%d minute=%d" % [ok, Game.day, Game.minute])
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var ev := InputEventAction.new()
		ev.action = "ui_close"
		ev.pressed = true
		Input.parse_input_event(ev)


func _unhandled_input(event: InputEvent) -> void:
	if not Game.running:
		return
	if event.is_action_pressed("quick_save"):
		Game.save_game()
	elif event.is_action_pressed("quick_load"):
		Game.load_game()
	if Game.ui_lock > 0:
		return
	if event.is_action_pressed("ui_close") or event.is_action_pressed("settings"):
		settings.open_menu()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("journal"):
		journal.open_journal()
	elif event.is_action_pressed("speed_1"):
		_set_speed(1)
	elif event.is_action_pressed("speed_2"):
		_set_speed(2)
	elif event.is_action_pressed("speed_3"):
		_set_speed(4)
	elif event.is_action_pressed("pause"):
		_set_speed(0 if Game.speed > 0 else 1)


func _set_speed(s: int) -> void:
	Game.speed = s
	hud.refresh()


func _on_large_text(on: bool) -> void:
	ui_root.theme.default_font_size = 11 if on else 9


## Day 210: a short game inside a life (the café shift). The world waits while it's open.
var _minigame = null


func _open_minigame(kind: String) -> void:
	if _minigame != null or kind != "cafe_shift":
		return
	_minigame = CafeJob.make_shift()
	Game.ui_lock += 1
	_minigame.left.connect(func(_score: int) -> void:
		Game.ui_lock = maxi(0, Game.ui_lock - 1)
		var line: String = CafeJob.settle(_minigame)
		if line != "":
			Events.toast.emit(line)
		_minigame = null
		Audio.play_theme(Game.era_id))
	ui_root.add_child(_minigame)


## Day 210: the inner-demon fight, hosted like the café shift. The world waits while it's open.
var _demon = null


func _open_demon(kind: String) -> void:
	if _demon != null or kind != "demon":
		return
	_demon = Demons.make_fight()
	Game.ui_lock += 1
	_demon.left.connect(func(_score: int) -> void:
		Game.ui_lock = maxi(0, Game.ui_lock - 1)
		Demons.settle(_demon)
		_demon = null
		Audio.play_theme(Game.era_id))
	ui_root.add_child(_demon)
