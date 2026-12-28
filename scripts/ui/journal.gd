extends "res://scripts/ui/modal.gd"
## The carnet. Day 250: one calm page. It opens on the thing you're doing next and five doors (You, Goals, Work,
## People, Memories). A door opens a list, and a line in the list says more (ui/ledger.gd). What it says comes
## from systems/journal_book.gd; this only turns the pages.
##   A  open, or go further in      B  back, and from the front page out
##   LB / RB  the page before or after      the right stick reads on

const Book = preload("res://scripts/systems/journal_book.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const TimeSys = preload("res://scripts/systems/time_system.gd")
const Ways = preload("res://scripts/systems/ways.gd")
const Kit = preload("res://scripts/ui/paper_kit.gd")
const Ledger = preload("res://scripts/ui/ledger.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const DoorIcon = preload("res://scripts/ui/door_icon.gd")

const SHEET := Vector2(592, 312)
const WIDE := 560.0

var page := ""           # "" is the front
var ledger: Ledger = null
var _been := {}          # page -> the row you were on


signal pages_wanted      # the opening pages again


func _panel_size() -> Vector2:
	return SHEET


func _ready() -> void:
	dim_alpha = 0.6
	super._ready()
	panel.add_theme_stylebox_override("panel", Kit.sheet())
	panel.theme = Kit.theme()
	body.add_theme_constant_override("separation", 6)


func open_journal(at: String = "") -> void:
	Game.bump("read_journal")
	_been = {"you": Book.worst()}
	open_modal()
	turn_to(at)


func turn_to(id: String, row: String = "") -> void:
	if ledger != null:
		_been[page] = ledger.at
	var from := page
	page = id
	ledger = null
	UiKit.clear(body)
	if page == "":
		_front(from)
	else:
		_page(row if row != "" else String(_been.get(id, "")))
	_centre.call_deferred()


func _centre() -> void:
	panel.custom_minimum_size.y = SHEET.y if page != "" else 0.0
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH


# --- the front page -------------------------------------------------------------------------------------

func _front(from: String) -> void:
	var f := Book.front()
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	body.add_child(head)
	var me := TextureRect.new()
	me.texture = Pixel.character_frames(Game.look)[0]
	me.custom_minimum_size = Vector2(40, 40)
	me.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	me.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	me.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	head.add_child(me)
	var who := VBoxContainer.new()
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_theme_constant_override("separation", 0)
	head.add_child(who)
	who.add_child(Kit.words(Game.display_name, Kit.TITLE))
	who.add_child(Kit.words("%s, %s" % [Game.career_title(), Data.era(Game.era_id).get("short", Game.era_id)], Kit.BODY, Kit.SOFT))
	var day := Kit.words("%s, day %d" % [TimeSys.weekday(), Game.day], Kit.BODY, Kit.SOFT)
	day.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	head.add_child(day)
	body.add_child(Kit.rule(WIDE))
	body.add_child(Kit.gap(2))

	body.add_child(Kit.words("NOW" + ("   %s" % f["left"] if f["left"] != "" else ""), Kit.SMALL, Kit.RED))
	body.add_child(Kit.words(String(f["next"]), 17, Kit.INK, WIDE))
	if f["where"] != "":
		body.add_child(Kit.words(String(f["where"]), Kit.BODY, Kit.SOFT, WIDE))
	if f["note"] != "":
		body.add_child(Kit.gap(1))
		body.add_child(Kit.words("•  " + String(f["note"]), Kit.BODY, Kit.RED, WIDE))
	# Day 250: always three goals: now, by Monday, and what this life is about.
	body.add_child(Kit.gap(2))
	var two := HBoxContainer.new()
	two.add_theme_constant_override("separation", 16)
	body.add_child(two)
	for g in [["BY MONDAY", f["week"]], ["THIS LIFE", f["life"]]]:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.add_child(Kit.words(g[0], Kit.SMALL, Kit.RED))
		col.add_child(Kit.words(String(g[1]), Kit.BODY, Kit.INK, WIDE * (0.38 if g[0] == "BY MONDAY" else 0.62) - 8.0))
		two.add_child(col)
	body.add_child(Kit.gap(2))
	body.add_child(Kit.rule(WIDE))
	body.add_child(Kit.gap(2))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	var on: Button = null
	for d in f["doors"]:
		var id: String = d[0]
		var b := _door(id, String(d[1]), String(d[2]))
		b.pressed.connect(turn_to.bind(id))
		row.add_child(b)
		if id == from:
			on = b
	_foot("%s  open      %s  close" % [_key("interact"), _back_key()])
	if on == null:
		on = row.get_child(1)      # what you're most likely to want: your goals
	on.grab_focus.call_deferred()


func _door(id: String, title: String, note: String) -> Button:
	var b := Button.new()
	b.name = "door_" + id
	b.custom_minimum_size = Vector2((WIDE - 32.0) / 5.0, 74)
	var plain := Kit._box(Kit.SHADE, Color(0, 0, 0, 0))
	b.add_theme_stylebox_override("normal", plain)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	var icon := DoorIcon.new()
	icon.kind = id
	col.add_child(icon)
	for l in [[title, Kit.BODY + 1, Kit.INK], [note, Kit.SMALL, Kit.SOFT]]:
		var w := Kit.words(l[0], l[1], l[2])
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(w)
	return b


# --- a page -----------------------------------------------------------------------------------------------

func _page(row: String) -> void:
	var name_ := ""
	for p in Book.PAGES:
		if p[0] == page:
			name_ = p[1]
	var head := HBoxContainer.new()
	body.add_child(head)
	var t := Kit.words(name_, Kit.TITLE)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	if InputMode.mode != "pad":      # a finger or a mouse needs somewhere to press
		var back_b := Button.new()
		back_b.text = "Back"
		back_b.focus_mode = Control.FOCUS_NONE
		back_b.pressed.connect(back)
		head.add_child(back_b)
	else:
		head.add_child(Kit.words("LB  RB  other pages", Kit.SMALL, Kit.SOFT))
	body.add_child(Kit.rule(WIDE))
	ledger = Ledger.new()
	body.add_child(ledger)
	ledger.asked.connect(_do)
	ledger.show_entries(Book.page(page), Vector2(WIDE, 218), row)
	var foot := _foot("")
	var say := func(more: bool) -> void: foot.text = ("%s  more      " % _key("interact") if more else "") + "%s  back" % _back_key()
	ledger.looked.connect(say)
	say.call(ledger._first_on_the_right() != null)
	if ledger._rows.has(ledger.at):
		ledger._rows[ledger.at].grab_focus.call_deferred()


func _foot(text: String) -> Label:
	var l := Kit.words(text, Kit.SMALL, Kit.SOFT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(l)
	return l


static func _key(action: String) -> String:
	return Keybinds.pad_label(action) if InputMode.mode == "pad" else ("Tap" if InputMode.mode == "touch" else "Enter")


static func _back_key() -> String:
	return "Esc" if InputMode.mode == "keys" else "B"


## Something was pressed on the right-hand side.
func _do(what: String) -> void:
	var p := what.split(":")
	match p[0]:
		"way":      # day 250: point at a problem and get the way
			if Ways.start(p[1]):
				close_modal()
		"pages":
			close_modal()
			pages_wanted.emit()
		"follow":
			Goals.follow(p[1])
			turn_to("goals", "goal_" + p[1])
		"decide":
			close_modal()
			Events.story_choice.emit(p[1], p[2])
		"hear":
			for w in Game.works + Game.legacy:
				if String(w.get("title", "")) == what.substr(5):
					Audio.play_tune(w["how"]["lines"], String(w["how"].get("risk", "own")), String(w.get("era", Game.era_id)))
					return


func back() -> void:
	if ledger != null and ledger.back():
		return
	if page != "":
		turn_to("")
	else:
		close_modal()


func _step_page(by: int) -> void:
	if page == "":
		return
	var ids: Array = Book.PAGES.map(func(p): return p[0])
	Audio.play_sfx("click")
	turn_to(ids[posmod(ids.find(page) + by, ids.size())])


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not on_top():
		return
	if event.is_action_pressed("ui_close"):
		back()
	elif event.is_action_pressed("journal"):
		close_modal()
	elif event.is_action_pressed("speed_1") and event is InputEventJoypadButton or event.is_action_pressed("ui_page_up"):
		_step_page(-1)
	elif event.is_action_pressed("speed_3") and event is InputEventJoypadButton or event.is_action_pressed("ui_page_down"):
		_step_page(1)
	else:
		return
	get_viewport().set_input_as_handled()
