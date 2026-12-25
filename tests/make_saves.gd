extends Node
## Day 249: plays 27 lives from 1 to 61 days each and writes the save a player would have, in
## screenshots/save_<life>.txt. When a version has been handed out, run this in that version and put the
## saves in tests/saves/<version>/<life>.json: tests/suites/old_saves.gd then opens every one of them in
## every later version. (0.3.0's were made this way, in the commit it was built from.)
##   echo res://tests/make_saves.tscn > .run_scene        or in .try
const Bot = preload("res://tests/playthrough.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const LIVES := ["rimbaud", "verlaine", "monet", "renoir", "van_gogh", "lautrec", "valadon", "cezanne", "satie", "stein", "hemingway", "fitzgerald", "colette", "baker", "picasso", "kiki", "dali", "beauvoir", "sartre", "morrison", "kerlan",
	"custom:poet:1872", "custom:painter:1887", "custom:writer:1925", "custom:bard:1929", "custom:vendor:1947", "custom:patron:1971"]
const DAYS := [23, 9, 40, 16, 5, 61, 30, 12, 2, 37, 55, 1]


func _ready() -> void:
	SaveLoad.unlock_path = "user://unlocks_old.json"
	SaveLoad.prefix = "user://old_save"
	await get_tree().process_frame
	Game.set_process(false)
	DirAccess.make_dir_recursive_absolute("res://screenshots")
	for i in LIVES.size():
		_play(LIVES[i], DAYS[i % DAYS.size()], i)
		await get_tree().process_frame
	get_tree().quit()


func _play(life: String, days: int, i: int) -> void:
	seed(4000 + i)
	if life.begins_with("custom:"):
		Game.new_game("custom", {"name": "Dominique Vidal", "career": life.get_slice(":", 1), "era": life.get_slice(":", 2)})
	else:
		Game.new_game(life)
	Game.ui_lock = 0
	var mine: Array = []
	for pid in Game.plot_state:
		if String(Data.plots[pid].get("character", "")) == life.get_slice(":", 0):
			mine.append(pid)
	var people: Array = Data.npcs_in_era(Game.era_id)
	var report := {"dead_ends": []}
	for d in days:
		for k in Game.needs:
			Game.needs[k] = maxf(float(Game.needs[k]), 62.0)
		for attempt in 3:
			Plots.check()
			Game.ui_lock = 0
			for pending in Plots.pending_choices():
				Plots.choose(pending[0], pending[1]["id"], Bot._first_open(pending[1]["choices"]))
				Game.ui_lock = 0
			var pid: String = Bot._current_plot(mine)
			if pid == "":
				break
			var step: Dictionary = Plots.current_step(pid)
			for c in step.get("conditions", []):
				if Plots.current_step(pid).get("id", "") != step.get("id", ""):
					break
				if not Plots._cond_ok(pid, c):
					Bot._try(c, report, pid)
		Bot._work()
		if d % 3 == 0:
			Bot._sell()
		if not people.is_empty():
			Game.talk_to(people[(d * 2 + i) % people.size()]["id"])
			Game.talk_to(people[(d * 5 + 1) % people.size()]["id"])
		Game.ui_lock = 0
		Game.skip_days(1)
	var f := FileAccess.open("res://screenshots/save_%s.txt" % life.replace(":", "_"), FileAccess.WRITE)
	f.store_string(JSON.stringify(SaveLoad.to_dict()))
	f.close()
	print("%s: day %d, %s, %d works, %d ₣" % [life, Game.day, Game.era_id, Game.works.size(), int(Game.money)])
