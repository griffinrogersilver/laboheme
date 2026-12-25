extends Node
## Day 240: eye-level views and every manner of painting them, on contact sheets, to judge by eye.
## Run: echo res://tests/making_shots.tscn > .run_scene
## Saves to res://screenshots/make_*.png and writes screenshots/making_log.txt.

const MainScene = preload("res://scenes/main.tscn")
const Composer = preload("res://scripts/art/view_composer.gd")
const Painter = preload("res://scripts/art/canvas_painter.gd")
const Sitters = preload("res://scripts/art/sitters.gd")
const Weather = preload("res://scripts/systems/weather.gd")
# life, era, scene, location, hour, weather
const VIEWS := [
	["monet", "1874", "seine", "quay", 14, "clear"], ["van_gogh", "1887", "seine", "park", 11, "clear"],
	["van_gogh", "1887", "asnieres", "asnieres_bank", 14, "clear"], ["monet", "1874", "argenteuil", "poppies", 13, "clear"],
	["monet", "1925", "giverny", "lily_pond", 8, "clear"], ["lautrec", "1887", "montmartre", "galette", 21, "clear"],
	["picasso", "1925", "montparnasse", "rotonde", 20, "clear"], ["dali", "1929", "cadaques", "llane_beach", 19, "clear"],
	["cezanne", "1872", "auvers", "wheat_fields", 16, "cloudy"], ["renoir", "1874", "seine", "cafe", 18, "clear"],
	["valadon", "1887", "seine", "quay", 22, "clear"], ["lautrec", "1887", "backstage", "stage", 20, "clear"],
	["monet", "1874", "seine", "quay", 9, "fog"], ["cezanne", "1874", "seine", "bookstalls", 13, "rain"],
	["renoir", "1887", "essoyes", "ource_washhouse", 15, "clear"], ["dali", "1971", "seine", "quay", 23, "clear"],
]


func _ready() -> void:
	var main = MainScene.instantiate()
	add_child(main)
	await _frames(6)
	var notes: Array = []
	var sheet := Image.create(4 * 164, 4 * 116, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.08, 0.07, 0.1))
	var kept: Array = []
	for i in VIEWS.size():
		var v: Array = VIEWS[i]
		Game.new_game(v[0])
		if Game.era_id != v[1]:
			Game.travel_to_era(v[1])
		main.story._queue.clear()
		main.story.close_modal()
		Game.weather = v[5]
		Game.day = 17
		Game.minute = int(v[4]) * 60
		Game.scene_id = v[2]
		main.world.load_scene(v[2])
		main.world.rebuild()
		Events.time_changed.emit()
		await _frames(3)
		var at: Vector2i = main.world._nearest_walkable(main.world.spots.get(v[3], Vector2i(20, 6)) + Vector2i(0, 1))
		var t0 := Time.get_ticks_usec()
		var cams: Array = Composer.cameras(main.world.scene, at)
		var pic: Dictionary = Composer.compose(main.world.scene, main.world.palette, cams[0], {"minute": Game.minute, "weather": Game.weather,
			"light": main.world._light.color, "people": Composer.people_in(main.world)})
		notes.append("%s %s %s: %d ways, %d us, tags %s" % [v[0], v[2], v[3], cams.size(), Time.get_ticks_usec() - t0, str(pic["tags"])])
		sheet.blit_rect(pic["image"], Rect2i(0, 0, 160, 112), Vector2i((i % 4) * 164 + 2, (i / 4) * 116 + 2))
		kept.append(pic["image"])
	_save(sheet, "make_views", 3)
	var s2 := Image.create(5 * 164, 4 * 116, false, Image.FORMAT_RGBA8)
	s2.fill(Color(0.08, 0.07, 0.1))
	var n := 0
	for m in Painter.MANNERS:
		for k in ([0, 5] if m != "smooth" and m != "naive" else [9]):
			if n >= 20:
				break
			var p := Painter.new()
			var t1 := Time.get_ticks_usec()
			p.begin(kept[k], m, {"seed": 4, "vigour": 1.0, "horizon": 44})
			p.work()
			notes.append("paint %s: %d us" % [m, Time.get_ticks_usec() - t1])
			s2.blit_rect(p.canvas, Rect2i(0, 0, 160, 112), Vector2i((n % 5) * 164 + 2, (n / 5) * 116 + 2))
			n += 1
	for m in ["broken", "flat", "rope", "smooth"]:
		if n < 20:
			var p := Painter.new()
			p.begin(kept[2], m, {"seed": 9, "vigour": 0.08, "horizon": 44})
			p.work()
			s2.blit_rect(p.canvas, Rect2i(0, 0, 160, 112), Vector2i((n % 5) * 164 + 2, (n / 5) * 116 + 2))
			n += 1
	_save(s2, "make_manners", 3)
	var s3 := Image.create(9 * 104, 2 * 128 + 2 * 108, false, Image.FORMAT_RGBA8)
	s3.fill(Color(0.08, 0.07, 0.1))
	var who := ["van_gogh", "colette", "satie", "baker", "kiki", "dali", "lautrec", "beauvoir", "stein"]
	for i in 9:
		var look: Dictionary = Data.characters[who[i]]["look"]
		var img := Sitters.portrait(look, Color(["#5c7882", "#783c32", "#5a6046", "#96783c"][i % 4]), i, [-1, 0, 1][i % 3])
		s3.blit_rect(img, Rect2i(0, 0, 100, 124), Vector2i(i * 104 + 2, 2))
		var p := Painter.new()
		p.begin(img, Painter.MANNERS[i], {"seed": 3, "vigour": 1.0, "focus": Sitters.FACE})
		p.work()
		s3.blit_rect(p.canvas, Rect2i(0, 0, 100, 124), Vector2i(i * 104 + 2, 130))
	for i in 7:
		var st := Sitters.still_life(i + 1, ["Spring", "Summer", "Autumn", "Winter"][i % 4])
		s3.blit_rect(st, Rect2i(0, 0, 128, 104), Vector2i(i * 132 + 2, 258))
		var p := Painter.new()
		p.begin(st, ["rope", "planes", "facets", "flat", "broken", "naive", "dots"][i], {"seed": 3, "vigour": 1.0})
		p.work()
		s3.blit_rect(p.canvas, Rect2i(0, 0, 128, 104), Vector2i(i * 132 + 2, 366))
	_save(s3, "make_sitters", 2)
	var f := FileAccess.open("res://screenshots/making_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(PackedStringArray(notes)) + "\nDONE\n")
	f.close()
	get_tree().quit()


func _save(img: Image, shot: String, times: int) -> void:
	img.resize(img.get_width() * times, img.get_height() * times, Image.INTERPOLATE_NEAREST)
	img.save_png("res://screenshots/%s.png" % shot)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
