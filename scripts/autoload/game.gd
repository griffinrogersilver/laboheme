extends Node
## Single source of truth for the running game. Systems in scripts/systems/ are
## stateless helpers that read and write this node.

const SmallTalk = preload("res://scripts/systems/small_talk.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const ToYou = preload("res://scripts/systems/to_you.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const TimeSys = preload("res://scripts/systems/time_system.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Leveling = preload("res://scripts/systems/leveling.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const LifeThreads = preload("res://scripts/systems/life_threads.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const SkillGates = preload("res://scripts/systems/skill_gates.gd")
const RandomEvents = preload("res://scripts/systems/random_events.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Relationships = preload("res://scripts/systems/relationships.gd")
const Memoirs = preload("res://scripts/systems/memoirs.gd")
const Guide = preload("res://scripts/systems/guide.gd")
const Nature = preload("res://scripts/systems/nature.gd")

const NEED_KEYS := ["hunger", "energy", "social", "inspiration", "health"]
const SKILL_KEYS := ["painting", "poetry", "music", "prose", "commerce", "charm"]
const GAME_MINUTES_PER_SECOND := 2.0

# --- identity ---
var character_id := ""
var display_name := ""
var career_id := ""
var era_id := ""
var native_era := ""
var look: Dictionary = {}

# --- time ---
var day := 1
var minute := 9 * 60
var usual_speed := 1.0         # what a new life starts at (Settings, "The clock")
var speed := 1.0               # how fast the clock runs by itself; 0 is stopped. See Pace
var running := false
var ui_lock := 0
var sleep_quality := 1.0
var _minute_accum := 0.0

# --- life ---
var money := 0.0
var needs := {}
var skills_xp := {}
var career_xp := 0
var career_rank := 1
var reputation := 0.0
var home_level := 1
var furniture: Array = []      # ids from data/furniture.json
var weather := "clear"        # id from data/weather.json, rolled each morning
var scene_id := "seine"       # v3.2: which scene you are in (data/scenes/), see SceneTravel
var market := {}               # work type -> demand (0.5..1.3), see Economy
var rent_arrears := 0
var works: Array = []          # [{type,title,quality,value,era,day}]
var collection: Array = []     # patron/vendor owned art [{title,artist,value,bought}]
var stock := 0                 # vendor goods
var chapters: Array = []       # writer chapter qualities in progress
var chapter_lines: Array = []  # [title, opening line] of each, see Making (day 240)
var notebook: Array = []       # lines a writer or singer has written down, see Notebook (day 240)
var sketches: Array = []       # a painter's sketchbook, see Making (day 240)
var legacy: Array = []         # works that have left your hands, see Legacy (day 241)
var finds: Array = []          # things of yours that have turned up in this era, see Legacy
var bargain: Dictionary = {}   # what your demon has offered, and a good stretch, see Bargain (day 245)
var nail: Dictionary = {}      # the Saturday verdict, see Verdict (day 244)
var table: Dictionary = {}     # who sits at your table, see Table (day 243)
var followed := ""             # the story you're following, see Goals (day 250)
var hard := ""                 # how hard Paris is, see HowHard (day 250); "" is honest
var last_night: Dictionary = {}    # how things stood when you woke, see Bedtime (day 250)
var first_steps: Dictionary = {}   # a first life learns the screen a piece at a time, see FirstSteps (day 248)
var traces: Array = []         # a tree, initials, letters: what you've left behind, see Traces
var relationships := {}
var romance := {}              # npc id -> 0..100 (fictional adults only)
var rivalry := {}              # npc id -> 0..100
var partner := ""             # npc id of your partner, if any
var rival_fame := {}            # npc id -> medals won against you, see Exhibitions (day 62)
var season_base := {}           # counters at the start of the season, see SeasonReview (day 49)
var critic_favor := {}          # era id -> -3..5, see Critics (day 47)
var apprentice := {}            # {name, since, lessons, last_lesson}, see Apprentice (day 44)
var hints_seen := {}            # guide tip id -> true (per life), see Guide (day 39)
var weather_fx_enabled := true  # from the settings menu (day 69); not part of a save
var hints_enabled := true       # from the settings menu; not part of a save
var way: Dictionary = {}        # what the arrow's helping with just now, see Ways (day 250)
var night_page := true          # three lines at bedtime (day 250); from the settings menu
var short_menus := true         # three choices, then "More" (day 250); from the settings menu
var show_way := true            # an arrow to the next thing in the story you follow (day 250); from the settings menu
var making_screens := true      # choose how you paint and write (day 240); from the settings menu
var last_hint_at := -1          # day*1440+minute of the last tip shown
var commissions: Array = []    # open requests {id, npc, type, min_q, fee, due, what}, see Commissions (day 38)
var exhibitions := {}          # exhibition id -> {work, judge_day, era}, see Exhibitions (day 37)
var memoirs := {}              # memoir id -> {day, era}, see Memoirs (day 36)
var last_seen := {}            # npc id -> day you last spent time together
var talked_today := {}
var counters := {}
var flags := {}
var plot_state := {}           # plot_id -> {step:int, base:Dictionary, done:bool}
var log_lines: Array = []


func _ready() -> void:
	_register_inputs()
	reset_state()
	Events.day_started.connect(_on_day_started)


func _on_day_started(_d: int) -> void:
	check_progress()


func _process(delta: float) -> void:
	if not running or ui_lock > 0:
		return
	_minute_accum += delta * GAME_MINUTES_PER_SECOND * speed
	if _minute_accum >= 1.0:
		var m := int(_minute_accum)
		_minute_accum -= m
		advance_time(m)


func _register_inputs() -> void:
	var binds := {
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E, KEY_SPACE, KEY_ENTER], "journal": [KEY_J, KEY_TAB],
		"speed_1": [KEY_1, KEY_MINUS], "speed_2": [KEY_2], "speed_3": [KEY_3, KEY_EQUAL], "speed_4": [KEY_4], "speed_5": [KEY_5],
		"pause": [KEY_P], "quick_save": [KEY_F5], "quick_load": [KEY_F9],
		"ui_close": [KEY_ESCAPE], "stat_hub": [KEY_H],
	}
	for action in binds:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for k in binds[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
	# Gamepad (day 34): left stick and d-pad move, A interact, Y journal, B back, Start settings,
	# shoulders change speed.
	var pad := {
		"move_up": JOY_BUTTON_DPAD_UP, "move_down": JOY_BUTTON_DPAD_DOWN,
		"move_left": JOY_BUTTON_DPAD_LEFT, "move_right": JOY_BUTTON_DPAD_RIGHT,
		"interact": JOY_BUTTON_A, "journal": JOY_BUTTON_Y, "ui_close": JOY_BUTTON_B,
		"speed_1": JOY_BUTTON_LEFT_SHOULDER, "speed_3": JOY_BUTTON_RIGHT_SHOULDER,
		"stat_hub": JOY_BUTTON_X, "pause": JOY_BUTTON_BACK,
	}
	for action in pad:
		var jb := InputEventJoypadButton.new()
		jb.button_index = pad[action]
		InputMap.action_add_event(action, jb)
	var axes := {"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
		"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0]}
	for action in axes:
		var jm := InputEventJoypadMotion.new()
		jm.axis = axes[action][0]
		jm.axis_value = axes[action][1]
		InputMap.action_add_event(action, jm)
	# Android MVP: menus on a pad. This Godot's built-in ui_accept has no pad button, so A never
	# pressed a focused menu button; add A to ui_accept, B to ui_cancel, and the d-pad and left
	# stick to ui_up/down/left/right where they're missing.
	_add_pad_button("ui_accept", JOY_BUTTON_A)
	_add_pad_button("ui_cancel", JOY_BUTTON_B)
	for ui in [["ui_up", JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0],
			["ui_left", JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.0]]:
		_add_pad_button(ui[0], ui[1])
		var has_axis := false
		for e in InputMap.action_get_events(ui[0]):
			if e is InputEventJoypadMotion and (e as InputEventJoypadMotion).axis == ui[2]:
				has_axis = true
		if not has_axis:
			var um := InputEventJoypadMotion.new()
			um.axis = ui[2]
			um.axis_value = ui[3]
			InputMap.action_add_event(ui[0], um)
	if not InputMap.has_action("settings"):
		InputMap.add_action("settings")
		var st := InputEventJoypadButton.new()
		st.button_index = JOY_BUTTON_START
		InputMap.action_add_event("settings", st)


func _add_pad_button(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for e in InputMap.action_get_events(action):
		if e is InputEventJoypadButton and (e as InputEventJoypadButton).button_index == button:
			return
	var jb := InputEventJoypadButton.new()
	jb.button_index = button
	InputMap.action_add_event(action, jb)


func reset_state() -> void:
	character_id = ""
	display_name = ""
	career_id = ""
	era_id = "1872"
	native_era = "1872"
	scene_id = "seine"
	look = {}
	day = 1
	minute = 9 * 60
	speed = usual_speed
	running = false
	ui_lock = 0
	money = 0.0
	needs = {"hunger": 80.0, "energy": 85.0, "social": 60.0, "inspiration": 55.0, "health": 90.0}
	skills_xp = {}
	for s in SKILL_KEYS:
		skills_xp[s] = 0
	career_xp = 0
	career_rank = 1
	reputation = 0.0
	home_level = 1
	furniture = []
	weather = "clear"
	market = {}
	rent_arrears = 0
	works = []
	collection = []
	stock = 0
	chapters = []
	chapter_lines = []
	notebook = []
	sketches = []
	legacy = []
	finds = []
	traces = []
	table = {}
	nail = {}
	bargain = {}
	first_steps = {}
	hard = ""
	last_night = {}
	way = {}
	followed = ""
	relationships = {}
	romance = {}
	rivalry = {}
	partner = ""
	last_seen = {}
	memoirs = {}
	exhibitions = {}
	commissions = []
	hints_seen = {}
	apprentice = {}
	critic_favor = {}
	season_base = {}
	rival_fame = {}
	last_hint_at = -1
	talked_today = {}
	counters = {}
	flags = {}
	plot_state = {}
	log_lines = []


## Starts a new life. `custom` is used only for the player-invented bohemian.
func new_game(char_id: String, custom: Dictionary = {}) -> void:
	reset_state()
	SaveLoad.slot = SaveLoad.free_slot()   # day 78: a new life gets its own save slot
	first_steps = load("res://scripts/systems/first_steps.gd").fresh()   # day 248: on for a first life
	var c: Dictionary = Data.characters.get(char_id, {})
	character_id = char_id
	display_name = custom.get("name", c.get("name", "Anonyme"))
	career_id = custom.get("career", c.get("career", "poet"))
	era_id = custom.get("era", c.get("era", "1872"))
	native_era = era_id
	look = custom.get("look", c.get("look", {}))
	var car := Data.career(career_id)
	money = float(c.get("money", car.get("start_money", 40)))
	if char_id == "custom":
		money = float(car.get("start_money", 40)) * float(Data.era(era_id).get("price_mult", 1.0))
	var start_skills: Dictionary = c.get("skills", {})
	for s in start_skills:
		skills_xp[s] = Leveling.xp_for_level(int(start_skills[s]))
	var main_skill: String = car.get("skill", "")
	if main_skill != "" and skills_xp.get(main_skill, 0) < Leveling.xp_for_level(2):
		skills_xp[main_skill] = Leveling.xp_for_level(2)
	career_rank = int(c.get("rank", 1))
	career_xp = Careers.rank_threshold(career_id, career_rank)
	reputation = float(c.get("reputation", 0))
	home_level = int(c.get("home_level", 1))
	for f in c.get("flags", []):
		flags[f] = true
	for item in c.get("collection", []):
		collection.append(item.duplicate())
	Plots.init_for_character()
	LifeThreads.init()   # day 147: the bonds, allowances and debts of this life
	Memoirs.seed_starting()
	log_event("%s arrives in Paris, %s." % [display_name, Data.era(era_id).get("name", era_id)])
	running = true
	Events.game_started.emit()
	Events.era_changed.emit(era_id)
	Events.stats_changed.emit()
	if not load("res://scripts/systems/first_steps.gd").hides("stories"):   # day 248: those wait their turn
		Plots.announce_current()


# --- time --------------------------------------------------------------------------

func advance_time(minutes: int, sleeping: bool = false) -> void:
	TimeSys.advance(minutes, sleeping)
	Events.time_changed.emit()
	Events.stats_changed.emit()


## Jumps whole days ahead (hospital stays) without decaying needs.
func skip_days(n: int) -> void:
	for i in n:
		TimeSys._new_day()
	minute = 9 * 60
	Events.time_changed.emit()
	Events.stats_changed.emit()


func clock_text() -> String:
	return TimeSys.clock_text()


# --- needs / mood -----------------------------------------------------------------

func change_need(key: String, amount: float) -> void:
	needs[key] = clampf(float(needs.get(key, 0.0)) + amount, 0.0, 100.0)


func mood() -> float:
	return Needs.mood()


# --- money ------------------------------------------------------------------------

func add_money(amount: float, reason: String = "") -> void:
	money = maxf(0.0, money + amount)
	if amount > 0.0:
		Audio.play_sfx("coin")
	if reason != "":
		Events.toast.emit("%s%s ₣  %s" % ["+" if amount >= 0 else "", Economy.fmt(amount), reason])
	Events.stats_changed.emit()


# --- skills, career ----------------------------------------------------------------

func skill_level(skill: String) -> int:
	return Leveling.level_for_xp(int(skills_xp.get(skill, 0)))


func add_skill_xp(skill: String, xp: int) -> void:
	var before := skill_level(skill)
	if xp > 0:   # day 186: mood changes how fast you learn
		xp = maxi(1, int(round(xp * float(Leveling.learning()["rate"]) * Nature.by("xp", {"skill": skill}))))
	skills_xp[skill] = int(skills_xp.get(skill, 0)) + xp
	var after := skill_level(skill)
	if after > before:
		# Day 185: say what the new level opens, Sims-style.
		var opened: Array = []
		for lv in range(before + 1, after + 1):
			for u in SkillGates.unlocks_at(skill, lv):
				opened.append("%s (%s)" % [u["label"], u["location"]])
		var msg := "%s skill rose to level %d!" % [Data.skills.get(skill, {}).get("name", skill), after]
		if not opened.is_empty():
			msg += " New: " + "; ".join(opened)
		Events.toast.emit(msg)
		# Day 189: a promotion waiting on this skill comes through now.
		Careers.add_xp(0)
		bump("skill_up:" + skill, after - before)
		Audio.play_sfx("levelup")


func add_career_xp(xp: int) -> void:
	Careers.add_xp(xp)


func career_title() -> String:
	return Careers.title()


func career_name() -> String:
	return Careers.display_name()


## Stories first, then memoirs (a finished story step can itself be a milestone).
func check_progress() -> void:
	Plots.check()
	Memoirs.check()
	Guide.check()


# --- counters, flags, log --------------------------------------------------------------

func bump(key: String, n: int = 1) -> void:
	counters[key] = int(counters.get(key, 0)) + n


func count(key: String) -> int:
	return int(counters.get(key, 0))


## Counts one more and returns what it was before: 0, 1, 2… for taking things in turn (day 248).
func next_of(key: String) -> int:
	bump(key)
	return count(key) - 1


func set_flag(f: String) -> void:
	flags[f] = true


func has_flag(f: String) -> bool:
	return flags.get(f, false)


func log_event(text: String) -> void:
	log_lines.append("Day %d — %s" % [day, text])
	if log_lines.size() > 60:
		log_lines.pop_front()


# --- actions ----------------------------------------------------------------------

## Returns "" if the action can be done now, otherwise a human-readable reason.
func action_blocker(a: Dictionary) -> String:
	return Careers.action_blocker(a)


func do_action(a: Dictionary) -> void:
	Careers.perform(a)
	check_progress()
	Events.stats_changed.emit()


func actions_at(loc_id: String) -> Array:
	return Careers.actions_at(loc_id)


# --- people -----------------------------------------------------------------------

func relationship(npc_id: String) -> int:
	return int(relationships.get(npc_id, 0))


## Talking: returns the line the NPC says.
const CLOSE_FRIEND := 50   # day 210: friendship at which people confide (lines_close)


func talk_to(npc_id: String) -> String:
	var npc: Dictionary = Data.npcs.get(npc_id, {})
	var gain := 1
	if not talked_today.has(npc_id):
		gain = 6 + int(skill_level("charm") / 2)
		talked_today[npc_id] = true
	gain = maxi(1, int(round(gain * Nature.by("friend"))))   # day 250
	relationships[npc_id] = clampi(relationship(npc_id) + gain, -100, 100)
	change_need("social", 10 * Nature.by("gain", {"need": "social"}))
	change_need("energy", Nature.plus("talk_energy"))
	add_skill_xp("charm", 3)
	bump("talk:" + npc_id)
	if count("talk:" + npc_id) == 1:   # day 221: remember where and when you met
		set_flag("met:%s:%s:%d:%s" % [npc_id, era_id, day, scene_id])
	Relationships.on_talk(npc_id)
	bump("talk_any")
	advance_time(15)
	var line := Plots.dialogue_override(npc_id)
	if line == "":
		var lines: Array = ToYou.lines_of(npc_id)   # day 151: by era
		if relationship(npc_id) >= CLOSE_FRIEND and npc.has("lines_close") and randf() < 0.5:
			lines = ToYou.lines_of(npc_id, true)   # day 210: close friends tell you things they tell nobody
		if lines.is_empty():
			lines = ["Bonjour."]
		for v in npc.get("lines_if", []):   # day 152: people remember what you chose
			if has_flag(String(v.get("flag", ""))) and (not v.has("eras") or v["eras"].has(era_id)):
				lines = v["lines"]
		line = ToYou.said(String(lines[randi() % lines.size()]))   # day 249: about you, it's said to you
		Notebook.hear(line, String(npc.get("name", npc_id)), "said")   # day 240
		if gain > 1:   # day 220: the first talk of the day may start with the weather
			var wr := SmallTalk.remark(npc_id)
			if wr != "":
				line = wr + " " + line
	check_progress()
	return line


# --- eras -------------------------------------------------------------------------

func travel_to_era(new_era: String) -> void:
	if new_era == era_id or not Data.eras.has(new_era):
		return
	era_id = new_era
	bump("travel")
	bump("visit_era:" + new_era)
	log_event("Stepped through the clock into %s." % Data.era(new_era).get("name", new_era))
	advance_time(60)
	Legacy.on_arrival(era_id)   # day 241: what of yours has turned up here
	Events.era_changed.emit(era_id)
	Events.toast.emit("You arrive in %s." % Data.era(new_era).get("name", new_era))
	check_progress()


# --- save/load --------------------------------------------------------------------

func save_game() -> bool:
	return SaveLoad.save_game()


func load_game(s: int = -1) -> bool:
	return SaveLoad.load_game(s)
