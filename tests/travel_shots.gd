extends Node
## Day 239: the whole of every place you can travel to, in one picture each, to judge by eye.
## Run like the smoke test: echo res://tests/travel_shots.tscn > .run_scene
## Saves to res://screenshots/place_*.png and writes screenshots/travel_log.txt.

const MainScene = preload("res://scenes/main.tscn")
# scene, life, era, hour
const PLACES := [
	["arcueil", "satie", "1925", 14], ["asnieres", "van_gogh", "1887", 14], ["belley", "stein", "1925", 11],
	["brest", "kerlan", "1971", 11], ["cadaques", "dali", "1929", 12], ["chicago", "beauvoir", "1947", 21],
	["essoyes", "renoir", "1887", 14], ["london", "verlaine", "1872", 19], ["malrome", "lautrec", "1887", 14],
	["milandes", "baker", "1947", 14], ["pamplona", "hemingway", "1925", 12], ["riviera", "fitzgerald", "1925", 14],
	["rozven", "colette", "1925", 14], ["saint_bernard", "valadon", "1925", 14], ["vallauris", "picasso", "1947", 12],
]


func _ready() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await _frames(8)
	var per := int(Data.weather.get("days_per_season", 14))
	var notes: Array = []
	for p in PLACES:
		Game.new_game(p[1])
		if Game.era_id != p[2]:
			Game.travel_to_era(p[2])
		main.story._queue.clear()
		main.story.close_modal()
		Game.day = per + 3
		Game.weather = "clear"
		Game.minute = int(p[3]) * 60
		Game.scene_id = p[0]
		main.world.load_scene(p[0])
		main.world.rebuild()
		Events.time_changed.emit()
		main.ui_root.visible = false
		var cam: Camera2D = main.player.camera
		main.player.position = main.world.size_px() / 2.0
		cam.zoom = Vector2(0.8, 0.8)
		cam.reset_smoothing()
		await _frames(6)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://screenshots/place_%s.png" % p[0])
		cam.zoom = Vector2.ONE
		notes.append("%s %s props=%d" % [p[0], main.world.scene.id, main.world.scene.props.size()])
	var f := FileAccess.open("res://screenshots/travel_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(notes) + "\nDONE\n")
	f.close()
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
