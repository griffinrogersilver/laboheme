extends "res://scripts/ui/modal.gd"
## Settings and pause menu (Esc / gamepad Start): volumes per bus, default speed, large text,
## fullscreen, save / load / quit. Persisted in user://settings.cfg.

const Lives = preload("res://scripts/systems/lives.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const Help = preload("res://scripts/systems/help.gd")
const Pace = preload("res://scripts/systems/pace.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const PATH := "user://settings.cfg"
const BUSES := ["Music", "SFX", "Ambience"]

var _retire_armed := false
var _capturing := ""            # action waiting for its new key (day 67)
var _capturing_pad := ""        # action waiting for its new gamepad button (day 71)

signal large_text_changed(on: bool)

var values := {"Music": 0.8, "SFX": 0.8, "Ambience": 0.7, "speed": 1, "large_text": false, "fullscreen": false, "hints": true, "weather_fx": true, "making": true, "way": true, "short": true, "night": true, "keys": {}, "pad": {}}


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
	Game.usual_speed = float(values["speed"])
	if not Game.running:
		Game.speed = Game.usual_speed
	large_text_changed.emit(bool(values["large_text"]))
	Game.hints_enabled = bool(values["hints"])
	Game.weather_fx_enabled = bool(values["weather_fx"])
	Game.making_screens = bool(values["making"])
	Game.show_way = bool(values["way"])
	Game.short_menus = bool(values["short"])
	Game.night_page = bool(values["night"])
	if values["keys"] is Dictionary:
		Keybinds.from_dict(values["keys"])
	if values["pad"] is Dictionary:
		Keybinds.pad_from_dict(values["pad"])
	# Day 234: a phone is always full screen. "Windowed" there means the status bar and the
	# navigation buttons come back, which is what the first APK did.
	var full: bool = bool(values["fullscreen"]) or OS.has_feature("mobile")
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED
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
	speed_row.add_child(UiKit.label("The clock", 8))
	for s in Pace.ALL.slice(1):      # stopping it is for the moment, not a setting
		var sp := float(s[0])
		var b := UiKit.button(String(s[1]), func(): set_value("speed", sp), 8)
		b.disabled = is_equal_approx(Game.speed if Game.running else float(values["speed"]), sp)
		speed_row.add_child(b)
	body.add_child(speed_row)
	# day 251: there were more switches than a screen has room for, and Resume had gone off the bottom
	var scroll := ScrollContainer.new()
	scroll.name = "Switches"
	scroll.custom_minimum_size = Vector2(0, 118)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	body.add_child(scroll)
	list.add_child(_toggle("Large text", "large_text"))
	if not OS.has_feature("mobile"):   # Android MVP: a phone is always full screen
		list.add_child(_toggle("Fullscreen", "fullscreen"))
	list.add_child(_toggle("Hints for new players", "hints"))
	list.add_child(_toggle("Show the way (an arrow to your next goal)", "way"))
	list.add_child(_toggle("Three choices first, then More", "short"))
	list.add_child(_toggle("A page of your journal at bedtime", "night"))
	list.add_child(_toggle("Weather effects (rain, snow, fog)", "weather_fx"))
	list.add_child(_toggle("Choose how you paint and write (off: it's done for you)", "making"))
	if Game.running:
		list.add_child(UiKit.button("Paris is %s:  %s" % [String(HowHard.level()["name"]).to_lower(), HowHard.level()["says"]], _cycle_hard, 9))
	var extra := HBoxContainer.new()
	extra.add_theme_constant_override("separation", 6)
	extra.add_child(UiKit.button("Controls…", open_controls, 9))
	extra.add_child(UiKit.button("How to play", open_help, 9))
	if Game.running:
		extra.add_child(UiKit.button("Who you are", _read_pages, 9))
	body.add_child(extra)
	var row2 := HBoxContainer.new()
	if Game.running:
		row2.add_child(UiKit.button("Save game", func(): Game.save_game(), 8))
		row2.add_child(UiKit.button("Really retire? Press again" if _retire_armed else "Retire…", _retire, 8))
	row2.add_child(UiKit.button("Load game", _load, 8))
	row2.add_child(UiKit.button("Quit", _quit, 8))
	body.add_child(row2)
	if Game.running and FirstSteps.on():   # day 248: down here, so nobody presses it by accident
		body.add_child(UiKit.button(String(FirstSteps.cfg()["skip"]), _skip_first_steps, 8))
	body.add_child(UiKit.button("Resume", close_modal))
	_focus_first()


signal steps_skipped
signal pages_wanted      # day 250: who you are, and how you live, again


## Day 250: Paris can be made kinder or harder at any time.
func _cycle_hard() -> void:
	var order: Array = HowHard.cfg()["order"]
	var id := String(order[(order.find(HowHard.id()) + 1) % order.size()])
	Game.hard = "" if id == String(HowHard.cfg()["usual"]) else id
	open_menu()


func _read_pages() -> void:
	close_modal()
	pages_wanted.emit()


func _skip_first_steps() -> void:
	FirstSteps.finish(true)
	close_modal()
	steps_skipped.emit()


## Day 234: leaving on a phone keeps your place, like switching apps does.
func _quit() -> void:
	if OS.has_feature("mobile"):
		SaveLoad.save_resume()
	get_tree().quit()


## Day 77: How to play, inside Settings.
func open_help() -> void:
	open_modal()
	UiKit.clear(body)
	body.add_child(UiKit.label("How to play", 12, UiKit.GOLD))
	body.add_child(UiKit.scroll_text(Help.text(), Vector2(380, 230), 8))
	body.add_child(UiKit.button("Back", open_menu, 8))
	_focus_first.call_deferred()


## Day 67: the controls page. Press a button, then the new key (Esc cancels).
func open_controls(note: String = "") -> void:
	open_modal()
	UiKit.clear(body)
	body.add_child(UiKit.label("Controls", 12, UiKit.GOLD))
	body.add_child(UiKit.label(note if note != "" else "Choose an action, then press its new key. Arrows, Space and the gamepad keep working.", 8))
	for a in Keybinds.REBINDABLE:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var l := UiKit.label(Keybinds.LABELS[a], 9)
		l.custom_minimum_size = Vector2(110, 0)
		row.add_child(l)
		var key_text := "press a key…" if _capturing == a else Keybinds.label(a)
		row.add_child(UiKit.button(key_text, _start_capture.bind(a), 9))
		body.add_child(row)
	body.add_child(UiKit.label("Gamepad", 10, UiKit.GOLD))
	for a in Keybinds.PAD_REBINDABLE:
		var prow := HBoxContainer.new()
		prow.add_theme_constant_override("separation", 8)
		var pl := UiKit.label(Keybinds.PAD_LABELS[a], 9)
		pl.custom_minimum_size = Vector2(110, 0)
		prow.add_child(pl)
		var pad_text := "press a button…" if _capturing_pad == a else Keybinds.pad_label(a)
		prow.add_child(UiKit.button(pad_text, _start_pad_capture.bind(a), 9))
		body.add_child(prow)
	var row2 := HBoxContainer.new()
	row2.add_child(UiKit.button("Defaults", _reset_keys, 8))
	row2.add_child(UiKit.button("Back", open_menu, 8))
	body.add_child(row2)
	_focus_first.call_deferred()


func _start_capture(action: String) -> void:
	_capturing = action
	open_controls()


func _start_pad_capture(action: String) -> void:
	_capturing_pad = action
	open_controls("Press the new gamepad button (Esc on the keyboard cancels).")


func _reset_keys() -> void:
	Keybinds.reset()
	Keybinds.reset_pad()
	values["keys"] = {}
	values["pad"] = {}
	save_settings()
	Events.stats_changed.emit()
	open_controls("Default keys restored.")


func _input(event: InputEvent) -> void:
	if _capturing_pad != "":
		if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_capturing_pad = ""
			open_controls()
		elif event is InputEventJoypadButton and event.pressed:
			get_viewport().set_input_as_handled()
			var pa := _capturing_pad
			_capturing_pad = ""
			var pwhy := Keybinds.rebind_pad(pa, int(event.button_index))
			values["pad"] = Keybinds.pad_to_dict()
			save_settings()
			open_controls(pwhy)
		return
	if _capturing == "" or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	get_viewport().set_input_as_handled()
	var action := _capturing
	_capturing = ""
	if event.physical_keycode == KEY_ESCAPE:
		open_controls()
		return
	var why := Keybinds.rebind(action, int(event.physical_keycode))
	values["keys"] = Keybinds.to_dict()
	save_settings()
	Events.stats_changed.emit()
	open_controls(why)


func _toggle(label: String, key: String) -> CheckButton:
	var c := CheckButton.new()
	c.text = label
	c.add_theme_font_size_override("font_size", 8)
	c.button_pressed = bool(values[key])
	c.mouse_filter = Control.MOUSE_FILTER_PASS      # a finger can drag the list
	c.toggled.connect(func(on): set_value(key, on))
	return c


func set_value(key: String, v) -> void:
	values[key] = v
	if key == "speed" and Game.running:
		Pace.choose(float(v))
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
