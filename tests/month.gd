extends Node
## Day 248: a month of a life, as the player is told it: every notice, card, paper and offer with its day
## and hour, in screenshots/month_<life>.txt. It checks nothing; it's for reading. An ordinary player:
## makes something most days, eats, talks to two people, follows the story, sits at the table, hangs a
## thing on the nail, and says no to the demon every other time.
##   echo res://tests/month.tscn > .run_scene        or in .try; lives, one a line, in .shots

const MainScene = preload("res://scenes/main.tscn")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Making = preload("res://scripts/systems/making.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")
const Bargain = preload("res://scripts/systems/bargain.gd")
const Demons = preload("res://scripts/systems/demons.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Lives = preload("res://scripts/systems/lives.gd")
const Bot = preload("res://tests/playthrough.gd")
const LIVES := ["van_gogh", "colette", "baker", "rimbaud", "stein", "morrison"]
const DAYS := 28

## A fight that went well.
class Won extends RefCounted:
	var state := "end"
	func won() -> bool:
		return true

var main
var told: Array = []           # [day, minute, kind, text]
var _today := 0
var _slept := false


func _ready() -> void:
	SaveLoad.unlock_path = "user://unlocks_month.json"
	SaveLoad.prefix = "user://month_save"
	Lives.path = "user://month_lives.json"
	main = MainScene.instantiate()
	add_child(main)
	await get_tree().process_frame
	Game.set_process(false)
	Events.toast.connect(func(s: String) -> void: _note("  ", s))
	Events.story_card.connect(func(a: String, b: String) -> void: _note("CARD", "%s | %s" % [a, b.replace("\n", " ")]))
	Events.history_card.connect(func(id: String) -> void: _note("HISTORY", id))
	Events.story_choice.connect(func(p: String, s: String) -> void: _note("CHOICE", "%s %s" % [p, s]))
	Events.paper_out.connect(func() -> void: _note("PAPER", " ".join(PackedStringArray(Verdict.paper(Game.nail["last"])["body"]))))
	Events.bargain_offered.connect(_offered)
	Events.minigame_requested.connect(func(k: String) -> void: _note("GAME", k))
	var want: Array = LIVES
	if FileAccess.file_exists("res://.shots"):
		want = Array(FileAccess.get_file_as_string("res://.shots").strip_edges().split("\n"))
	for life in want:
		_month(String(life).strip_edges())
		await get_tree().process_frame
	get_tree().quit()


func _note(kind: String, text: String) -> void:
	told.append([Game.day, Game.minute, kind, text])


func _offered() -> void:
	var o: Dictionary = Bargain.offer()
	var what: String = "yes" if Game.day % 2 == 0 else "no"
	_note("OFFER", "%s -> %s: %s" % [str(o.get("text", o)).replace("\n", " "), what, Bargain.answer(o, what).replace("\n", " ")])
	_note("DAYLIGHT", Bargain.daylight(o, what).replace("\n", " "))
	_slept = true


func _tidy() -> void:
	main.story._queue.clear()
	for m in [main.story, main.action_menu, main.dialogue, main.journal, main.paper, main.nail, main.find_card, main.picker, main.bargain, main.making]:
		if m.is_open:
			m.close_modal()
	main.paper.pending = false
	Game.ui_lock = 0


func _until(minute: int) -> void:
	if Game.day == _today and Game.minute < minute:
		Game.advance_time(minute - Game.minute)
	_tidy()


func _go(loc: String) -> void:
	Events.location_opened.emit(loc)
	_tidy()


func _eat(loc: String) -> void:
	for a in Careers.actions_at(loc):
		if float(a.get("needs", {}).get("hunger", 0.0)) >= 20.0 and not a.has("picks") and Careers.action_blocker(a) == "":
			Game.do_action(a)
			_tidy()
			return


func _rest() -> void:
	for a in Careers.actions_at("home"):
		if a.get("id", "") == "nap" and Careers.action_blocker(a) == "":
			Game.do_action(a)
			_tidy()
			return


func _make(k: int) -> void:
	for loc in ["studio", "quay", "cafe", "home", "park", "bookshop"]:
		for a in Careers.actions_at(loc):
			if (Making.makes(a) != "" or a.get("id", "") == "patron_buy") and Careers.action_blocker(a) == "":
				_go(loc)
				a["plan"] = Making.plan_default(a)
				a["plan"]["risk"] = ["own", "own", "all", "own", "safe"][k % 5]
				Game.do_action(a)
				_tidy()
				return


func _month(life: String) -> void:
	seed(hash(life))
	told.clear()
	if life.begins_with("custom:"):   # day 249: a life of your own, "custom:poet:1887"
		Game.new_game("custom", {"name": "Dominique Vidal", "career": life.get_slice(":", 1), "era": life.get_slice(":", 2)})
	elif life.begins_with("save:"):   # day 249: a life begun in an earlier version, "save:0.3.0/van_gogh"
		_open(life.substr(5))
	else:
		Game.new_game(life)
	_tidy()
	var who: String = Game.character_id
	var people: Array = Data.npcs_in_era(Game.era_id).filter(func(n): return not n.get("scene_only", false) and n.get("character", "") != who and n["id"] != "personne").map(func(n): return n["id"])
	var mine: Array = Game.plot_state.keys().filter(func(p): return Data.plots[p].get("character", "") == who)
	for d in DAYS:
		_today = Game.day
		_slept = false
		_until(8 * 60 + 30)
		_go("home")
		if Game.rent_arrears > 0:   # day 249: does what the concierge suggests
			for a in Careers.actions_at("home"):
				if String(a.get("special", "")).begins_with("rent_") and Careers.action_blocker(a) == "":
					_note("RENT", String(a["label"]))
					Game.do_action(a)
					_tidy()
					break
		_go("cafe")
		_eat("cafe")
		_make(d)
		for i in 2:
			Events.dialogue_requested.emit(people[(d * 2 + i * 3) % people.size()])
			_tidy()
		var pid: String = Bot._current_plot(mine)
		if pid != "":
			for c in Plots.current_step(pid).get("conditions", []):
				if not Plots._cond_ok(pid, c):
					Bot._try(c, {"dead_ends": []}, pid)
					_tidy()
					break
		for waiting in Plots.pending_choices():
			Plots.choose(waiting[0], waiting[1]["id"], Bot._first_open(waiting[1]["choices"]))
			_tidy()
		_until(13 * 60)
		_eat("market")
		if d % 3 == 1 and float(Game.needs["energy"]) > 60.0:
			_make(d + 3)
		elif float(Game.needs["energy"]) < 45.0:
			_rest()
		if Game.works.size() > 2:
			Bot._sell()
			_tidy()
		if float(Game.needs["inspiration"]) < 45.0:
			for a in Careers.actions_at("quay"):
				if a.get("id", "") == "river":
					Game.do_action(a)
					_tidy()
		_until(18 * 60 + 30)
		if Verdict.is_saturday():
			for a in Verdict.actions_at("cafe"):
				if Careers.action_blocker(a) == "":
					Game.do_action(a)
					_tidy()
		_go("your_table")
		for a in Careers.actions_at("your_table"):
			if a.get("id", "") == "sit_table" and Careers.action_blocker(a) == "":
				Game.do_action(a)
				_tidy()
				break
		_eat("cafe")
		_until(22 * 60 + 15)
		if Game.day * 1440 + Game.minute > 0:
			Events.location_opened.emit("home")
			_tidy()
		if Demons.is_near():
			_note("DEMON", "at home, waiting; and beaten")
			Demons.settle(Won.new())
			_tidy()
		for a in Careers.actions_at("home"):
			if a.get("id", "") == "sleep" and not _slept and Careers.action_blocker(a) == "":
				Game.do_action(a)
				_tidy()
				break
	_write(life)


func _open(which: String) -> void:
	var f := FileAccess.open(SaveLoad.path(1), FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string("res://tests/saves/%s.json" % which))
	f.close()
	SaveLoad.clear_resume(1)
	SaveLoad.continue_game(1)


func _write(life: String) -> void:
	var out: Array = []
	var counts := {}
	var cards := 0
	for x in told:
		out.append("D%-2d %02d:%02d %-7s %s" % [x[0], int(x[1]) / 60, int(x[1]) % 60, x[2], x[3]])
		counts[x[3]] = int(counts.get(x[3], 0)) + 1
		cards += 1 if x[2] != "  " else 0
	var most: Array = counts.keys()
	most.sort_custom(func(a, b): return counts[a] > counts[b])
	var head: Array = ["%s: day %d, %s ₣, rank %d, reputation %d, %d works, %d gone; %d notices and %d cards" % [life, Game.day, Economy.fmt(Game.money), Game.career_rank, int(Game.reputation), Game.works.size(), Game.legacy.size(), told.size() - cards, cards]]
	for m in most.slice(0, 14):
		if counts[m] > 2:
			head.append("   x%d  %s" % [counts[m], String(m).left(150)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://screenshots"))
	var f := FileAccess.open("res://screenshots/month_%s.txt" % life.replace(":", "_").replace("/", "_"), FileAccess.WRITE)
	f.store_string("\n".join(PackedStringArray(head + [""] + out)) + "\n")
	f.close()
