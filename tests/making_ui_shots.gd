extends Node
## Day 240: the making screen as a player sees it, phase by phase. Needs a window (or "gl " in .try).
## Saves to res://screenshots/ui_*.png.

const MainScene = preload("res://scenes/main.tscn")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Careers = preload("res://scripts/systems/careers.gd")

var main


func _ready() -> void:
	main = MainScene.instantiate()
	add_child(main)
	await _frames(6)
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
	var f := FileAccess.open("res://screenshots/ui_log.txt", FileAccess.WRITE)
	f.store_string("DONE\n")
	f.close()
	get_tree().quit()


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
