extends "res://scripts/ui/modal.gd"
## Day 250: the opening pages of a life. Four short ones on the paper the journal's written on: who you are and
## what you want; your gift and your challenge; how hard Paris should be; and how you live. A turns the page, B
## skips all but the choice. It can be read again from the journal. Nothing here is needed later: the friend at the door
## and the first week teach by doing.
##   card.begin()     a new life: ends with the choice, then `begun`
##   card.again()     read again: no choice, then `closed`

const Kit = preload("res://scripts/ui/paper_kit.gd")
const Live = preload("res://scripts/systems/live.gd")
const Nature = preload("res://scripts/systems/nature.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const InputMode = preload("res://scripts/systems/input_mode.gd")
const Keybinds = preload("res://scripts/systems/keybinds.gd")
const SHEET := Vector2(520, 236)
const WIDE := 488.0

signal begun
signal closed

static var wanted := false      # set by whoever starts a new life for a player: title_screen.gd, main.gd

var page := 0
var fresh := false
var guided := true


func _panel_size() -> Vector2:
	return SHEET


func _ready() -> void:
	dim_alpha = 0.7
	super._ready()
	panel.add_theme_stylebox_override("panel", Kit.sheet(16))
	panel.theme = Kit.theme()
	body.add_theme_constant_override("separation", 5)


func begin() -> void:
	fresh = true
	guided = FirstSteps.on()
	open_modal()
	_turn_to(0)


func again() -> void:
	fresh = false
	open_modal()
	_turn_to(0)


func _pages() -> int:
	return 4 if fresh else 3


func _turn_to(i: int) -> void:
	page = i
	_row = 0
	UiKit.clear(body)
	match page:
		0: _who()
		1: _nature()
		2: _hard() if fresh else _living()
		3: _living()
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH


func _head(small: String, large: String) -> void:
	body.add_child(Kit.words(small, Kit.SMALL, Kit.RED))
	body.add_child(Kit.words(large, Kit.TITLE, Kit.INK, WIDE))
	body.add_child(Kit.rule(WIDE))
	body.add_child(Kit.gap(2))


func _who() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	body.add_child(row)
	var me := TextureRect.new()
	me.texture = Pixel.character_frames(Game.look)[0]
	me.custom_minimum_size = Vector2(80, 80)
	me.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	me.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	me.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	me.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(me)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	row.add_child(col)
	var w := WIDE - 96.0
	col.add_child(Kit.words("Paris, %s" % Data.era(Game.era_id).get("short", Game.era_id), Kit.SMALL, Kit.RED))
	col.add_child(Kit.words(Game.display_name, Kit.TITLE, Kit.INK, w))
	col.add_child(Kit.words(Live.who(), Kit.BODY + 1, Kit.INK, w))
	col.add_child(Kit.gap(4))
	col.add_child(Kit.words("What you want", Kit.SMALL, Kit.RED))
	col.add_child(Kit.words(Live.want(), Kit.LARGE, Kit.INK, w))
	_foot()


func _nature() -> void:
	_head("What sort of person you are", "A gift and a challenge")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	body.add_child(row)
	var w := (WIDE - 20.0) / 2.0
	for x in [["Your gift", Nature.gift(), Kit.GREEN], ["Your challenge", Nature.challenge(), Kit.RED]]:
		var n: Dictionary = x[1]
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		row.add_child(col)
		col.add_child(Kit.words(x[0], Kit.SMALL, x[2], w))
		col.add_child(Kit.words(String(n.get("name", "")), Kit.LARGE, x[2], w))
		col.add_child(Kit.words(String(n.get("says", "")), Kit.BODY + 1, Kit.INK, w))
		col.add_child(Kit.words(String(n.get("because", "")), Kit.SMALL, Kit.SOFT, w))
	_foot()


func _living() -> void:
	_head("How you live", {"patron": "You choose, and you're known for it", "vendor": "You buy cheap, and sell dearer"}.get(Game.career_id, "You make things, and sell them"))
	var c := Live.calling()
	var lines: Array = [String(c.get("make", "")), String(c.get("sell", ""))]
	for e in Live.everyone():
		lines.append(String(e[1]))
	for i in lines.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var n := Kit.words("%d" % (i + 1), Kit.LARGE, Kit.GOLD)
		n.custom_minimum_size.x = 16
		n.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		row.add_child(n)
		row.add_child(Kit.words(lines[i], Kit.BODY + 1, Kit.INK, WIDE - 26.0))
		body.add_child(row)
	_foot()


func _hard() -> void:
	_head("It's up to you", "How hard should Paris be?")
	var says := Kit.words("", Kit.BODY, Kit.SOFT, WIDE)
	for id in HowHard.cfg()["order"]:
		var l: Dictionary = HowHard.cfg()["levels"][id]
		var b := _button(String(l["name"]), _choose.bind(String(id)))
		b.name = "hard_" + String(id)
		b.focus_entered.connect(func(): says.text = String(l["says"]))
		b.mouse_entered.connect(func(): says.text = String(l["says"]))
		body.add_child(b)
	says.custom_minimum_size.y = 34
	body.add_child(says)
	body.add_child(Kit.rule(WIDE))
	var show_me := _button("", func(): pass)
	show_me.name = "guided"
	var write := func() -> void: show_me.text = "Show me round, one new thing a day:  %s" % ("yes" if guided else "no, I know my way")
	write.call()
	show_me.pressed.connect(func():
		guided = not guided
		write.call())
	show_me.focus_entered.connect(func(): says.text = "A friend walks you through the first morning, and the rest opens over the first week or so.")
	body.add_child(show_me)
	var usual: Button = body.get_node("hard_gentle" if guided else "hard_" + String(HowHard.cfg()["usual"]))
	usual.grab_focus.call_deferred()


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(WIDE, 25)
	b.add_theme_font_size_override("font_size", Kit.BODY + 1)
	b.pressed.connect(cb)
	return b


func _foot() -> void:
	body.add_child(Kit.gap(4))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var last := page == _pages() - 1
	var on := _button(("Begin" if fresh else "Close") if last else "Turn the page", _next)
	on.name = "next"
	on.custom_minimum_size.x = 130
	on.alignment = HORIZONTAL_ALIGNMENT_CENTER
	on.add_theme_stylebox_override("normal", load("res://scripts/ui/ledger.gd")._edge())
	row.add_child(on)
	var skip := Kit.words("%d of %d      %s  %s" % [page + 1, _pages(), "Esc" if InputMode.mode == "keys" else "B", "skip" if fresh else "close"], Kit.SMALL, Kit.SOFT)
	row.add_child(skip)
	on.grab_focus.call_deferred()


func _next() -> void:
	Audio.play_sfx("click")
	if page < _pages() - 1:
		_turn_to(page + 1)
	else:
		_over()


## B: past the reading, but not past the choice.
func skip() -> void:
	if fresh and page < 2:
		_turn_to(2)
	elif not fresh or page == 3:
		_over()


func _choose(id: String) -> void:
	Game.hard = "" if id == String(HowHard.cfg()["usual"]) else id
	Game.set_flag("newcomer")      # the first supper, the first late rent, the first Saturday: see HowHard
	if FirstSteps.on() and not guided:
		FirstSteps.finish(true)
	elif guided and not FirstSteps.on():
		FirstSteps.start()
	_turn_to(3)


func _over() -> void:
	close_modal()
	if fresh:
		fresh = false
		begun.emit()
	else:
		closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not on_top():
		return
	if event.is_action_pressed("ui_close"):
		skip()
		get_viewport().set_input_as_handled()
