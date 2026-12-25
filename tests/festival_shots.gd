extends Node
## Day 237: pictures of the festival streets, to judge by eye. Run like the smoke test:
##   echo res://tests/festival_shots.tscn > .run_scene
## Saves to res://screenshots/fest_*.png and writes screenshots/festival_log.txt.

const MainScene = preload("res://scenes/main.tscn")
const Festivals = preload("res://scripts/systems/festivals.gd")
# name, life, era, scene, season (0-3), day in season, hour
const SHOTS := [
	["toussaint_1874", "monet", "1874", "seine", 2, 9, 11],
	["toussaint_1925", "colette", "1925", "montparnasse", 2, 9, 11],
	["catherine_1925", "picasso", "1925", "montparnasse", 2, 12, 14],
	["catherine_1971", "beauvoir", "1971", "latin_quarter", 2, 12, 14],
	["epiphany_1925", "stein", "1925", "montparnasse", 3, 5, 15],
]


func _ready() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await _frames(8)
	var per := int(Data.weather.get("days_per_season", 14))
	var notes: Array = []
	for s in SHOTS:
		Game.new_game(s[1])
		Game.travel_to_era(s[2])
		Game.scene_id = s[3]
		Game.day = int(s[4]) * per + int(s[5]) + 1
		Game.weather = "clear"
		main.world.load_scene(s[3])
		main.world.rebuild()
		var mid := Vector2(main.world.size_px()) / 2.0
		for b in main.world.scene.buildings:   # a shop front near the middle
			if String(s[0]).begins_with("epiphany") and String(b.get("shop", "")) != "boulangerie":
				continue
			var foot := Vector2((int(b["x"]) + int(b["w"]) / 2.0) * 16.0, (int(b["y"]) + int(b["h"]) + 1) * 16.0)
			if foot.distance_to(Vector2(main.world.size_px()) / 2.0) < (900.0 if String(s[0]).begins_with("epiphany") else 140.0):
				mid = foot
		var spots: Array = main.world.street_life.open_tiles.duplicate()
		spots.sort_custom(func(a, b): return (Vector2(a) * 16.0).distance_to(mid) < (Vector2(b) * 16.0).distance_to(mid))
		main.player.position = Vector2(spots[0]) * 16.0 + Vector2(8, 10)
		main.player.camera.reset_smoothing()
		Events.day_started.emit(Game.day)
		Game.minute = int(s[6]) * 60
		Events.time_changed.emit()
		if s[0] == "toussaint_1925":
			await _frames(6)
			await _shot("fest_card")
		main.story._queue.clear()
		main.story.close_modal()
		var sl = main.world.street_life
		if sl.catherinettes_out():
			sl._add_catherinettes()
			var girls: Array = sl.walkers.filter(func(w): return w.get("kind", "") == "catherinette")
			for i in girls.size():
				girls[i]["node"].position = main.player.position + Vector2(20 + 11 * i, -8)
		await _frames(4)
		await _shot("fest_" + String(s[0]))
		notes.append("%s: %s, lock %d" % [s[0], Festivals.today().get("id", "none"), Game.ui_lock])
	var f := FileAccess.open("res://screenshots/festival_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(notes) + "\nDONE\n")
	f.close()
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://screenshots/%s.png" % shot_name)
