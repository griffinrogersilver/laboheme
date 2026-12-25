extends Control
## Always-on HUD: top status bar, needs, objectives, context prompt and toasts.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const ToastStack = preload("res://scripts/ui/toast_stack.gd")
const TimeHub = preload("res://scripts/ui/time_hub.gd")
const StatHub = preload("res://scripts/ui/stat_hub.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
var stat_hub: StatHub

var _name: Label
var _era: Label
var _money: Label
var _speed: Label
var _mood: Label
var _objectives: Label
var _step: Label               # day 248: the one thing to do, in a first life
var _how: Label
var _step_box: PanelContainer
var _time_hub: Control
var prompt: Label
var note: Label   # day 122: a caption for the street detail beside you
var note_box: PanelContainer


func show_note(text: String) -> void:
	if note.text != text:
		note.text = text
		note_box.visible = text != ""
		_place_note()
var _toasts
var _help: Label


static func _anchor(c: Control, ax: float, ay: float, r: Rect2) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = r.position.x
	c.offset_top = r.position.y
	c.offset_right = r.end.x
	c.offset_bottom = r.end.y


## Captions sit in the free space right of the needs and grow upwards.
func _place_note() -> void:
	_anchor(note_box, 0.0, 1.0, Rect2(162, -116, 232, 0))


## Day 234: with the on-screen buttons showing, the stat hub moves up out of the d-pad's way and
## the notices move clear of A, B and Y.
var _touch_layout := false


func set_touch_layout(on: bool) -> void:
	if on == _touch_layout:
		return
	_touch_layout = on
	stat_hub.offset_bottom = -132.0 if on else -14.0
	stat_hub.offset_top = stat_hub.offset_bottom - StatHub.SIZE.y
	_anchor(_toasts, 1.0, 1.0, Rect2(-240, -190 if on else -130, ToastStack.WIDTH, 60))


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
	_era = UiKit.label("")
	_money = UiKit.label("")
	_mood = UiKit.label("")
	_speed = UiKit.label("")
	for l in [_name, _era, _money, _mood, _speed]:
		row.add_child(l)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	# Day 96: the stat hub replaces the plain needs panel (Needs is its first page).
	stat_hub = StatHub.new()
	add_child(stat_hub)

	_step_box = PanelContainer.new()
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(0.08, 0.07, 0.06, 0.86)
	plate.border_color = Color(0.62, 0.47, 0.22)
	plate.border_width_left = 3
	plate.set_content_margin_all(5)
	plate.content_margin_left = 9
	_step_box.add_theme_stylebox_override("panel", plate)
	_step_box.position = Vector2(4, 23)
	_step_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_step_box.visible = false
	add_child(_step_box)
	var stepcol := VBoxContainer.new()
	stepcol.add_theme_constant_override("separation", 1)
	_step_box.add_child(stepcol)
	_step = UiKit.label("", 10, Color(1.0, 0.86, 0.5))
	_how = UiKit.label("", 8, Color(0.92, 0.88, 0.8))
	stepcol.add_child(_step)
	stepcol.add_child(_how)
	_objectives = UiKit.label("", 7, Color(0.9, 0.85, 0.7))
	_objectives.position = Vector2(6, 22)
	_objectives.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_objectives.add_theme_constant_override("outline_size", 3)
	add_child(_objectives)

	prompt = UiKit.label("", 9, Color(1, 1, 0.85))
	prompt.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Day 234: everything hangs off an edge or the middle, so the HUD fits any screen shape.
	_anchor(prompt, 0.5, 1.0, Rect2(-180, -60, 360, 14))
	add_child(prompt)
	note_box = PanelContainer.new()   # day 122: in the free space between the needs and the toasts
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.06, 0.78)
	sb.set_content_margin_all(4)
	sb.set_corner_radius_all(3)
	note_box.add_theme_stylebox_override("panel", sb)
	note_box.custom_minimum_size = Vector2(232, 0)
	note_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_place_note()
	note_box.visible = false
	note = UiKit.label("", 8, Color(0.95, 0.9, 0.78))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(224, 0)
	note_box.add_child(note)
	add_child(note_box)

	_help = UiKit.label(Keybinds.help_text(), 6, Color(0.85, 0.8, 0.7))
	_help.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_help.add_theme_constant_override("outline_size", 3)
	_anchor(_help, 0.0, 1.0, Rect2(155, -12, 300, 10))
	add_child(_help)

	_time_hub = TimeHub.new()   # day 95: time, day and season live in the top-right hub
	add_child(_time_hub)

	_toasts = ToastStack.new()
	_anchor(_toasts, 1.0, 1.0, Rect2(-240, -130, ToastStack.WIDTH, 60))
	add_child(_toasts)

	Events.stats_changed.connect(refresh)
	Events.time_changed.connect(refresh)
	Events.era_changed.connect(func(_e): refresh())
	Events.plot_advanced.connect(func(_p, _s): refresh())
	Events.toast.connect(show_toast)
	refresh()


## The help line follows the input in use: keys, a pad or the touchscreen (Android MVP).
func refresh_help() -> void:
	if _help != null:
		_help.text = Keybinds.help_text(load("res://scripts/systems/input_mode.gd").mode)


func refresh() -> void:
	refresh_help()
	if Game.character_id == "" and Game.display_name == "":
		return
	_name.text = "%s · %s %s" % [Game.display_name, Game.career_title(), "(" + Game.career_name() + ")"]
	_era.text = String(Data.era(Game.era_id).get("short", Game.era_id))
	_money.text = "₣ %s" % Economy.fmt(Game.money)
	_mood.text = Needs.mood_label()
	_speed.text = "❚❚" if Game.speed == 0 else "▶".repeat(Game.speed)
	var lines := Plots.objective_lines()
	lines = lines.slice(0, 3)
	lines.append_array(errand_lines())   # day 227: a favour asked, supper tonight
	_objectives.text = "\n".join(PackedStringArray(lines))
	_first_steps()


## Day 248: in a first life each part of the screen waits until it's needed (systems/first_steps.gd).
func _first_steps() -> void:
	for part in [[_money, "money"], [_mood, "needs"], [stat_hub, "needs"], [_speed, "clock"], [_time_hub, "clock"], [_objectives, "objectives"], [_help, "help"]]:
		(part[0] as Control).visible = not FirstSteps.hides(part[1])
	_step_box.visible = FirstSteps.on()
	_step.text = FirstSteps.text()
	_how.text = FirstSteps.how()
	_how.visible = _how.text != ""
	_step_box.reset_size()
	_objectives.position.y = 50.0 if _step_box.visible else 22.0


## Day 227: the day's small errands under the story goals: a favour a friend asked, tonight's
## supper invitation, a gift you're carrying.
static func errand_lines() -> Array:
	var out := []
	var f: Dictionary = load("res://scripts/systems/favours.gd").active()
	if not f.is_empty():
		out.append("Favour for %s: %s at %s." % [load("res://scripts/systems/letters.gd").mid_sentence(String(f["from"])), String(f["label"]).left(1).to_lower() + String(f["label"]).substr(1), Data.location_name(String(f["at"]), Game.era_id)])
	var inv: Dictionary = load("res://scripts/systems/invitations.gd").today()
	if not inv.is_empty():
		out.append("Supper with %s at %s, from seven." % [Data.npcs.get(inv["npc"], {}).get("name", inv["npc"]), Data.location_name(String(inv["at"]), Game.era_id)])
	var g: String = load("res://scripts/systems/gifts.gd").carrying()
	if g != "":
		out.append("Carrying %s to give someone." % g)
	return out


func show_toast(text: String) -> void:
	_toasts.push(text)
