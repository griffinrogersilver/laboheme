extends Control
## Always-on HUD: top status bar, needs, objectives, context prompt and toasts.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")

var _name: Label
var _clock: Label
var _era: Label
var _money: Label
var _speed: Label
var _mood: Label
var _bars := {}
var _objectives: Label
var prompt: Label
var _toasts: VBoxContainer
var _help: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top := PanelContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	top.add_child(row)
	_name = UiKit.label("", 9, UiKit.GOLD)
	_clock = UiKit.label("")
	_era = UiKit.label("")
	_money = UiKit.label("")
	_mood = UiKit.label("")
	_speed = UiKit.label("")
	for l in [_name, _clock, _era, _money, _mood, _speed]:
		row.add_child(l)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var needs_panel := PanelContainer.new()
	# Anchored to the bottom-left corner with explicit offsets, so it never depends
	# on the HUD's size at the moment it is built.
	needs_panel.anchor_left = 0.0
	needs_panel.anchor_right = 0.0
	needs_panel.anchor_top = 1.0
	needs_panel.anchor_bottom = 1.0
	needs_panel.offset_left = 4
	needs_panel.offset_right = 120
	needs_panel.offset_top = -72
	needs_panel.offset_bottom = -14
	needs_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	needs_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(needs_panel)
	var grid := GridContainer.new()
	grid.columns = 2
	needs_panel.add_child(grid)
	for k in Game.NEED_KEYS:
		grid.add_child(UiKit.label(k.capitalize(), 7))
		var bar := UiKit.need_bar(k)
		grid.add_child(bar)
		_bars[k] = bar

	_objectives = UiKit.label("", 7, Color(0.9, 0.85, 0.7))
	_objectives.position = Vector2(6, 22)
	_objectives.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_objectives.add_theme_constant_override("outline_size", 3)
	add_child(_objectives)

	prompt = UiKit.label("", 9, Color(1, 1, 0.85))
	prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.size = Vector2(360, 14)
	prompt.position = Vector2(140, 300)
	add_child(prompt)

	_help = UiKit.label(Keybinds.help_text(), 6, Color(0.85, 0.8, 0.7))
	_help.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_help.add_theme_constant_override("outline_size", 3)
	_help.position = Vector2(155, 348)
	add_child(_help)

	_toasts = VBoxContainer.new()
	_toasts.position = Vector2(400, 230)
	_toasts.size = Vector2(236, 60)
	_toasts.alignment = BoxContainer.ALIGNMENT_END
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toasts)

	Events.stats_changed.connect(refresh)
	Events.time_changed.connect(refresh)
	Events.era_changed.connect(func(_e): refresh())
	Events.plot_advanced.connect(func(_p, _s): refresh())
	Events.toast.connect(show_toast)
	refresh()


func refresh() -> void:
	if _help != null:
		_help.text = Keybinds.help_text()
	if Game.character_id == "" and Game.display_name == "":
		return
	_name.text = "%s · %s %s" % [Game.display_name, Game.career_title(), "(" + Game.career_name() + ")"]
	_clock.text = "Day %d  %s" % [Game.day, Game.clock_text()]
	_era.text = "%s · %s" % [Data.era(Game.era_id).get("short", Game.era_id), Weather.label()]
	_money.text = "₣ %s" % Economy.fmt(Game.money)
	_mood.text = Needs.mood_label()
	_speed.text = "❚❚" if Game.speed == 0 else "▶".repeat(Game.speed)
	for k in _bars:
		_bars[k].value = float(Game.needs.get(k, 0.0))
	var lines := Plots.objective_lines()
	_objectives.text = "\n".join(PackedStringArray(lines.slice(0, 3)))


func show_toast(text: String) -> void:
	var l := UiKit.wrap_label(text, 7, 236)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 3)
	_toasts.add_child(l)
	while _toasts.get_child_count() > 5:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
	var tw := l.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)
