extends Control
## Always-on HUD: top status bar, needs, objectives, context prompt and toasts.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Needs = preload("res://scripts/systems/needs_system.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const ToastStack = preload("res://scripts/ui/toast_stack.gd")
const PaceStrip = preload("res://scripts/ui/pace_strip.gd")
const TimeHub = preload("res://scripts/ui/time_hub.gd")
const StatHub = preload("res://scripts/ui/stat_hub.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const Ways = preload("res://scripts/systems/ways.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const GOAL_WIDTH := 300.0
const HELP_DAYS := 3           # by then your thumbs know
var stat_hub: StatHub

var _name: Label
var _era: Label
var _money: Label
var _pace: Control       # stop, slower and faster, under the clock
var _objectives: PanelContainer   # day 250: the one goal you're following, on a plate of its own
var _goal_title: Label
var _goal: Label
var tags: HBoxContainer       # day 250: what's acting on you, in a word each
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
	_anchor(note_box, 0.0, 1.0, Rect2(StatHub.SIZE.x + 12, -116, 232, 0))


## Day 234: with the on-screen buttons showing, the stat hub moves up out of the d-pad's way and
## the notices move clear of A, B and Y.
var _touch_layout := false


func set_touch_layout(on: bool) -> void:
	if on == _touch_layout:
		return
	_touch_layout = on
	stat_hub.offset_bottom = -132.0 if on else -14.0
	stat_hub.offset_top = stat_hub.offset_bottom - StatHub.SIZE.y
	_place_tags()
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
	for l in [_name, _era, _money]:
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
	_objectives = PanelContainer.new()
	_objectives.add_theme_stylebox_override("panel", plate)
	_objectives.position = Vector2(4, 23)
	_objectives.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_objectives)
	var goalcol := VBoxContainer.new()
	goalcol.add_theme_constant_override("separation", 0)
	_objectives.add_child(goalcol)
	_goal_title = UiKit.label("", 8, UiKit.GOLD)
	goalcol.add_child(_goal_title)
	_goal = UiKit.wrap_label("", 11, GOAL_WIDTH)
	goalcol.add_child(_goal)
	tags = HBoxContainer.new()
	tags.add_theme_constant_override("separation", 4)
	tags.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tags)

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

	_help = UiKit.label(Keybinds.help_text(), 8, Color(0.95, 0.9, 0.8))
	_help.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_help.add_theme_constant_override("outline_size", 3)
	_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_anchor(_help, 1.0, 1.0, Rect2(-424, -15, 420, 12))
	add_child(_help)

	_time_hub = TimeHub.new()   # day 95: time, day and season live in the top-right hub
	add_child(_time_hub)
	_pace = PaceStrip.new()
	add_child(_pace)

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
	_name.text = "%s · %s" % [Game.display_name, Game.career_title()]
	_era.text = String(Data.era(Game.era_id).get("short", Game.era_id))
	_money.text = "₣ %s" % Economy.fmt(Game.money)
	_show_goal()
	_show_tags()
	_first_steps()


## Day 250: one goal, the one you're following. The rest is in the journal.
func _show_goal() -> void:
	var pid := Goals.followed()
	var left := Goals.left(pid) if pid != "" else ""
	_goal_title.text = Goals.title(pid) + ("   " + left if left != "" else "")
	_goal.text = Goals.text(pid)
	var errands := Goals.errands()
	if pid == "" and not errands.is_empty():
		_goal_title.text = "Today"
		_goal.text = String(errands[0])
	if not Game.way.is_empty():      # you asked the way to something
		_goal_title.text = Ways.title()
		_goal.text = String(Game.way["text"])
	# as wide as the words, up to GOAL_WIDTH
	var w := _goal.get_theme_font("font").get_string_size(_goal.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 4.0
	_goal.custom_minimum_size.x = minf(w, GOAL_WIDTH)
	_goal.size = Vector2(minf(w, GOAL_WIDTH), 0.0)      # or it keeps the height of the last one
	_objectives.reset_size()
	_objectives.reset_size.call_deferred()


## Up to three words over the needs: "Hungry", "Inspired". What each does is in the journal, under You.
func _show_tags() -> void:
	var now: Array = HowYouAre.now().slice(0, 3)
	var ids := ",".join(PackedStringArray(now.map(func(s): return String(s["name"]))))
	if tags.get_meta("ids", "?") == ids:
		return
	tags.set_meta("ids", ids)
	UiKit.clear(tags)
	for s in now:
		var box := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.20, 0.36, 0.16, 0.95) if s["good"] else Color(0.52, 0.15, 0.11, 0.95)
		st.set_corner_radius_all(3)
		st.content_margin_left = 6
		st.content_margin_right = 6
		st.content_margin_top = 1
		st.content_margin_bottom = 2
		box.add_theme_stylebox_override("panel", st)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(UiKit.label(String(s["name"]), 9, Color(1, 0.96, 0.88)))
		tags.add_child(box)
	tags.reset_size()
	_place_tags()


func _place_tags() -> void:
	_anchor(tags, 0.0, 1.0, Rect2(4, stat_hub.offset_top - 21, 300, 17))


## Day 248: in a first life each part of the screen waits until it's needed (systems/first_steps.gd).
func _first_steps() -> void:
	for part in [[_money, "money"], [stat_hub, "needs"], [tags, "needs"], [_pace, "clock"], [_time_hub, "clock"], [_objectives, "objectives"], [_help, "help"]]:
		(part[0] as Control).visible = not FirstSteps.hides(part[1])
	_step_box.visible = FirstSteps.showing() and Game.way.is_empty()
	_step.text = FirstSteps.text()
	_how.text = FirstSteps.how()
	_how.visible = _how.text != ""
	_step_box.reset_size()
	if _step_box.visible or _goal.text == "":   # one thing at a time
		_objectives.visible = false
	if _help.visible and Game.day > HELP_DAYS:
		_help.visible = false


# --- day 250: what a thing is, the first time it happens ---------------------------------------------------------
# "Hungry" means nothing until somebody says what it does. The first time each status turns up, a plate over the
# needs says it in two lines, and which button shows the way.

const TELL_FOR := 11.0
var _tell: PanelContainer
var _tell_t := 0.0


func telling() -> bool:
	return _tell != null and _tell.visible


func tell(s: Dictionary) -> void:
	if _tell == null:
		_tell = PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.08, 0.07, 0.06, 0.94)
		st.border_color = Color(0.62, 0.47, 0.22)
		st.border_width_left = 3
		st.set_content_margin_all(6)
		st.content_margin_left = 9
		_tell.add_theme_stylebox_override("panel", st)
		_tell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tell.grow_vertical = Control.GROW_DIRECTION_BEGIN
		add_child(_tell)
	UiKit.clear(_tell)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	_tell.add_child(col)
	col.add_child(UiKit.label(String(s["name"]), 12, Color(0.72, 0.9, 0.6) if s["good"] else Color(1.0, 0.66, 0.52)))
	col.add_child(UiKit.wrap_label(String(s["does"]), 10, 236))
	if String(s["helps"]) != "":
		col.add_child(UiKit.wrap_label(String(s["helps"]), 10, 236))
	if not s["good"]:
		col.add_child(UiKit.label("%s shows you the way" % {"pad": "X", "touch": "Tap the bar and it"}.get(InputMode.mode, "H"), 9, UiKit.GOLD))
	_tell.visible = true
	_tell_t = TELL_FOR
	_anchor(_tell, 0.0, 1.0, Rect2(4, stat_hub.offset_top - 26, 252, 0))
	_tell.reset_size()


func _process(delta: float) -> void:
	if _tell_t > 0.0 and Game.ui_lock == 0:
		_tell_t -= delta
		if _tell_t <= 0.0:
			_tell.visible = false


static func errand_lines() -> Array:
	return Goals.errands()


func show_toast(text: String) -> void:
	_toasts.push(text)
