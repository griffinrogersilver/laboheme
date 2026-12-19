extends "res://scripts/ui/modal.gd"
## Settings and pause menu (Esc / gamepad Start): volumes per bus, default speed, large text,
## fullscreen, save / load / quit. Persisted in user://settings.cfg.

const Lives = preload("res://scripts/systems/lives.gd")
const PATH := "user://settings.cfg"
const BUSES := ["Music", "SFX", "Ambience"]

var _retire_armed := false

signal large_text_changed(on: bool)

var values := {"Music": 0.8, "SFX": 0.8, "Ambience": 0.7, "speed": 1, "large_text": false, "fullscreen": false, "hints": true}


func _panel_size() -> Vector2:
	return Vector2(300, 200)


func _ready() -> void:
	super._ready()
	load_settings()
	apply_all()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for k in values.keys():
		values[k] = cfg.get_value("settings", k, values[k])


func save_settings() -> void:
	var cfg := ConfigFile.new()
	for k in values:
		cfg.set_value("settings", k, values[k])
	cfg.save(PATH)


func apply_all() -> void:
	for b in BUSES:
		var idx := AudioServer.get_bus_index(b)
		if idx >= 0:
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.0001, float(values[b]))))
	if not Game.running:
		Game.speed = int(values["speed"])
	large_text_changed.emit(bool(values["large_text"]))
	Game.hints_enabled = bool(values["hints"])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if values["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.get_name() != "headless" and DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


func open_menu() -> void:
	open_modal()
	UiKit.clear(body)
	body.add_child(UiKit.label("Settings", 12, UiKit.GOLD))
	for b in BUSES:
		var row := HBoxContainer.new()
		row.add_child(UiKit.label("%s volume" % b, 8))
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = float(values[b])
		slider.custom_minimum_size = Vector2(140, 12)
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bus: String = b
		slider.value_changed.connect(func(v): set_value(bus, v))
		row.add_child(slider)
		body.add_child(row)
	var speed_row := HBoxContainer.new()
	speed_row.add_child(UiKit.label("Default speed", 8))
	for s in [1, 2, 4]:
		var sp: int = s
		var b := UiKit.button("×%d" % s, func(): set_value("speed", sp), 8)
		b.disabled = int(values["speed"]) == s
		speed_row.add_child(b)
	body.add_child(speed_row)
	body.add_child(_toggle("Large text", "large_text"))
	body.add_child(_toggle("Fullscreen", "fullscreen"))
	body.add_child(_toggle("Hints for new players", "hints"))
	var row2 := HBoxContainer.new()
	if Game.running:
		row2.add_child(UiKit.button("Save game", func(): Game.save_game(), 8))
		row2.add_child(UiKit.button("Really retire? Press again" if _retire_armed else "Retire…", _retire, 8))
	row2.add_child(UiKit.button("Load game", _load, 8))
	row2.add_child(UiKit.button("Quit", func(): get_tree().quit(), 8))
	body.add_child(row2)
	body.add_child(UiKit.button("Resume", close_modal))
	_focus_first()


func _toggle(label: String, key: String) -> CheckButton:
	var c := CheckButton.new()
	c.text = label
	c.add_theme_font_size_override("font_size", 8)
	c.button_pressed = bool(values[key])
	c.toggled.connect(func(on): set_value(key, on))
	return c


func set_value(key: String, v) -> void:
	values[key] = v
	if key == "speed" and Game.running:
		Game.speed = int(v)
	apply_all()
	save_settings()
	if key == "speed":
		open_menu()


## Day 46: retiring ends this life; the button asks once more before it does.
func _retire() -> void:
	if not _retire_armed:
		_retire_armed = true
		open_menu()
		return
	_retire_armed = false
	close_modal()
	Lives.retire()


func _load() -> void:
	close_modal()
	Game.load_game()
