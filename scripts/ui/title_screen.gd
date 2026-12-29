extends Control
## Title screen, character selection and the "your own bohemian" creator.

const Lives = preload("res://scripts/systems/lives.gd")
const Evenings = preload("res://scripts/systems/evenings.gd")
const Help = preload("res://scripts/systems/help.gd")
const UiKit = preload("res://scripts/ui/ui_kit.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Gallery = preload("res://scripts/systems/gallery.gd")
const LifeCard = preload("res://scripts/ui/life_card.gd")
const Nature = preload("res://scripts/systems/nature.gd")
const KIND := ["van_gogh", "verlaine", "colette", "baker", "stein"]      # day 250: one for each craft, with money or a friend to start with
const CARD_W := 292.0
const FirstSteps = preload("res://scripts/systems/first_steps.gd")

const LOOK_PRESETS := [
	{"name": "Dark coat, top hat", "look": {"skin": "#e8b896", "hair": "#3a2418", "coat": "#2a2a3a", "hat": "#1a1a22"}},
	{"name": "Painter's smock, beret", "look": {"skin": "#d8a07a", "hair": "#6a4020", "coat": "#5a7aa0", "hat": "#2a2030", "beard": true}},
	{"name": "Green velvet dress", "look": {"skin": "#f0c8a8", "hair": "#8a3a20", "coat": "#2f5a40", "dress": true}},
	{"name": "Red waistcoat, cap", "look": {"skin": "#b07850", "hair": "#1a1010", "coat": "#8a2a2a", "hat": "#4a3a2a"}},
	{"name": "Plum gown, chignon", "look": {"skin": "#8a5a3a", "hair": "#141010", "coat": "#5a2a5a", "dress": true}},
	{"name": "Corduroy and long hair", "look": {"skin": "#e0b090", "hair": "#5a3a1a", "coat": "#7a5a3a", "pants": "#3a3a55"}},
]

## Layout of the title screen's pages (polish). Content is centred above the skyline strip,
## and every scrolling page (characters, past lives, How to play) uses the same height.
const SKYLINE_TOP := 296
const SKYLINE_COLS := 70
signal prologue_wanted                       # day 248: see prologue.gd
signal evenings_wanted                       # day 247: see evening_screen.gd
signal exhibition_wanted(show: Dictionary)   # day 246: a past life's, see exhibition_screen.gd
const PAGE_HEIGHT := 214
var _content: VBoxContainer
var _name_edit: LineEdit
var _career_opt: OptionButton
var _era_opt: OptionButton
var _look_opt: OptionButton


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.06, 0.09)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_add_skyline()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -(360 - SKYLINE_TOP)   # content stays above the skyline strip
	add_child(center)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 6)
	center.add_child(_content)
	show_main()


func _add_skyline() -> void:
	# A strip of rooftops and the Seine drawn with the game's own tiles.
	var pal: Dictionary = Data.era("1887").get("palette", {})
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 0)
	# Day 234: centred on the bottom edge and wide enough for any phone.
	strip.anchor_left = 0.5
	strip.anchor_right = 0.5
	strip.anchor_top = 1.0
	strip.anchor_bottom = 1.0
	strip.offset_left = -SKYLINE_COLS * 8
	strip.offset_right = SKYLINE_COLS * 8
	strip.offset_top = SKYLINE_TOP - 360
	strip.offset_bottom = 0
	add_child(strip)
	for x in SKYLINE_COLS:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		strip.add_child(col)
		var kinds := ["roof", "wall", "door" if x % 7 == 3 else "wall", "water"]
		for k in kinds:
			var tr := TextureRect.new()
			tr.texture = Pixel.tile(k, pal, x % 2)
			tr.custom_minimum_size = Vector2(16, 16)
			tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			col.add_child(tr)


func show_main() -> void:
	Audio.play_theme("1887")
	UiKit.clear(_content)
	var title := UiKit.label("A PORTABLE BANQUET", 28, UiKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(title)
	for l in [["You can't change history. Only what it keeps.", 11, UiKit.INK], ["a life among poets, painters and dreamers · 1872 – 1971", 8, UiKit.DIM]]:
		var sub := UiKit.label(l[0], l[1], l[2])
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_content.add_child(sub)
	_content.add_child(Control.new())
	if SaveLoad.has_save():
		_content.add_child(_big_button("Continue your life", func(): SaveLoad.continue_game(SaveLoad.latest_slot())))
		var saved := 0
		for s in range(1, SaveLoad.SLOTS + 1):
			saved += 1 if SaveLoad.in_use(s) else 0
		if saved > 1:
			_content.add_child(_big_button("Load another life…", show_slots))
	# Day 248: somebody new gets the beginning; anybody else can have it again.
	var fresh := FirstSteps.is_new() and not SaveLoad.has_save() and Lives.all().is_empty()
	if fresh:
		_content.add_child(_big_button("Begin", func(): prologue_wanted.emit()))
	else:
		_content.add_child(_big_button("Begin a new life", show_characters))
	var more := GridContainer.new()   # the rest, two by two
	more.columns = 2
	more.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	more.add_theme_constant_override("h_separation", 6)
	more.add_theme_constant_override("v_separation", 5)
	_content.add_child(more)
	if fresh:
		more.add_child(_small_button("Choose whose life", show_characters))
	if not Lives.all().is_empty():
		more.add_child(_small_button("Past lives", show_past_lives))
	if Evenings.any_open():
		more.add_child(_small_button("Evenings", func(): evenings_wanted.emit()))
	if Gallery.any_unlocked():
		more.add_child(_small_button("Gallery", show_gallery))
	elif not Gallery.works().is_empty():
		var g := _small_button("Gallery · finish a life", func(): pass)
		g.disabled = true   # day 206: shown so players know it's there
		more.add_child(g)
	if not fresh:
		more.add_child(_small_button("How it begins", func(): prologue_wanted.emit()))
	more.add_child(_small_button("How to play", show_help))
	more.add_child(_small_button("Quit", func(): get_tree().quit()))
	_focus_first.call_deferred()
	if OS.has_feature("android"):
		_say_where.call_deferred()
	if not Data.load_errors.is_empty():
		_content.add_child(UiKit.wrap_label("Data errors:\n" + "\n".join(PackedStringArray(Data.load_errors)), 7, 400))


## Day 248: where the first button is, for the emulator test's finger (tools/android_smoke.sh).
func _say_where() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	for b in _content.get_children():
		if b is Button and (b as Button).is_visible_in_tree():
			print("BP: title button at %s: %s" % [str((b as Button).get_global_rect().get_center().round()), (b as Button).text])
			return


## Day 46: the lives you've ended, newest first; `epilogue` shows one just ended.
## Day 78: every saved life, one button each.
func show_slots() -> void:
	UiKit.clear(_content)
	_content.add_child(UiKit.label("Saved lives", 14, UiKit.GOLD))
	for s in range(1, SaveLoad.SLOTS + 1):
		if SaveLoad.in_use(s):
			_content.add_child(_big_button(SaveLoad.slot_info(s), SaveLoad.continue_game.bind(s)))
	_content.add_child(_back_button(show_main))
	_focus_first.call_deferred()


## Day 206: the Gallery, post-game art levels. A finished life opens its artist's works;
## the rest show who unlocks them.
var level = null   # the open Gallery level (an art_level.gd), or null


func show_gallery() -> void:
	UiKit.clear(_content)
	var open_n := Gallery.works().filter(func(w): return Gallery.is_unlocked(w)).size()
	_content.add_child(UiKit.label("The Gallery  ·  %d of %d open" % [open_n, Gallery.works().size()], 14, UiKit.GOLD))
	_content.add_child(UiKit.wrap_label(String(Gallery.cfg().get("intro", "")), 7, 600))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600, PAGE_HEIGHT - 40)
	scroll.add_child(box)
	_content.add_child(scroll)
	for w in Gallery.works():
		var line := "%s — %s, %s" % [w.get("title", ""), w.get("artist", ""), w.get("year", "")]
		if Gallery.is_unlocked(w):
			var best := Gallery.best(String(w["id"]))
			box.add_child(UiKit.button(line + ("   · best %d%%" % best if best >= 0 else ""), open_level.bind(String(w["id"])), 9))
		else:
			var who := String(Data.characters.get(w.get("unlock_by", ""), {}).get("name", w.get("unlock_by", "")))
			box.add_child(UiKit.label("%s   · finish %s's story to open" % [line, who], 8, UiKit.DIM))
	_content.add_child(_back_button(show_main))
	_focus_first.call_deferred()


func open_level(id: String, hard: int = 0):
	var w := Gallery.work(id)
	var sc := Gallery.script_for(w)
	if sc == null:
		return null
	level = sc.new()
	level.setup(w, 0, hard)
	level.left.connect(_on_level_left)
	level.encore_requested.connect(func(h: int): open_level(id, h))
	get_parent().add_child(level)
	return level


func _on_level_left(_score: int) -> void:
	level = null
	Audio.play_theme("1887")
	show_gallery()


## Day 77: the manual.
func show_help() -> void:
	UiKit.clear(_content)
	_content.add_child(UiKit.label("How to play", 14, UiKit.GOLD))
	_content.add_child(UiKit.scroll_text(Help.text(), Vector2(600, PAGE_HEIGHT)))
	_content.add_child(_back_button(show_main))
	_focus_first.call_deferred()


var _filter_career := ""
var _filter_era := ""


func show_past_lives(epilogue: Dictionary = {}) -> void:
	UiKit.clear(_content)
	var head := "Epilogue" if not epilogue.is_empty() else "Past lives"
	_content.add_child(UiKit.label(head, 14, UiKit.GOLD))
	if epilogue.is_empty():
		# Day 54: cycle through careers and eras to narrow the list.
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.add_child(UiKit.button("Career: %s" % (_filter_career if _filter_career != "" else "all"), _cycle_career, 8))
		row.add_child(UiKit.button("Era: %s" % (Data.era(_filter_era).get("name", _filter_era) if _filter_era != "" else "all"), _cycle_era, 8))
		_content.add_child(row)
	var parts := PackedStringArray()
	for e in ([epilogue] if not epilogue.is_empty() else Lives.filtered(_filter_career, _filter_era)):
		parts.append(Lives.summary(e))
	if parts.is_empty():
		parts.append("[i]No past lives match.[/i]")
	var shows: Array = ([epilogue] if not epilogue.is_empty() else Lives.filtered(_filter_career, _filter_era)).filter(func(e): return not e.get("show", {}).is_empty())
	_content.add_child(UiKit.scroll_text("\n\n".join(parts), Vector2(600, PAGE_HEIGHT - (26 if not shows.is_empty() else 0))))
	if not shows.is_empty():   # day 246: their exhibitions are still open
		var doors := HBoxContainer.new()
		doors.add_theme_constant_override("separation", 5)
		for e in shows.slice(0, 5):
			var show: Dictionary = e["show"]
			doors.add_child(UiKit.button(("Visit the exhibition" if shows.size() == 1 else "%s, 1971" % e["name"]), func(): exhibition_wanted.emit(show), 8))
		_content.add_child(doors)
	_content.add_child(_back_button(show_main))
	_focus_first.call_deferred()


func _cycle_career() -> void:
	_filter_career = _next_value(Lives.values_of("career"), _filter_career)
	show_past_lives()


func _cycle_era() -> void:
	_filter_era = _next_value(Lives.values_of("era"), _filter_era)
	show_past_lives()


## "" (all) → first value → … → last value → "" again.
static func _next_value(values: Array, current: String) -> String:
	var i := values.find(current)
	return values[i + 1] if i + 1 < values.size() else ("" if current != "" or values.is_empty() else values[0])


## The one Back button every title sub-page uses: compact, left-aligned.
func _back_button(cb: Callable) -> Button:
	var b := UiKit.button("Back", cb)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size = Vector2(90, 0)
	return b


func _big_button(text: String, cb: Callable) -> Button:
	var b := UiKit.button(text, cb, 12)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(220, 22)
	return b


## Day 248: the ones that aren't about starting to play.
func _small_button(text: String, cb: Callable) -> Button:
	var b := UiKit.button(text, cb, 9)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(132, 19)
	return b


func show_characters() -> void:
	UiKit.clear(_content)
	_content.add_child(UiKit.label("Whose life will you live?", 14, UiKit.GOLD))
	_content.add_child(UiKit.label("The five with a gold corner are kind to a beginner, and each teaches one craft.", 9, UiKit.INK))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600, PAGE_HEIGHT)
	_content.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	var unlocked := SaveLoad.unlocks()
	var order: Array = Data.character_order.filter(func(id): return KIND.has(id)) + Data.character_order.filter(func(id): return not KIND.has(id))
	for id in order:
		var c: Dictionary = Data.characters[id]
		if c.get("hidden", false):
			continue
		var locked: bool = c.has("unlock") and not unlocked.has(c["unlock"])
		grid.add_child(_card(id, c, locked))
	grid.add_child(_custom_card())
	_content.add_child(_back_button(show_main))
	_focus_first.call_deferred()


func _card(id: String, c: Dictionary, locked: bool) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(CARD_W, 118)
	if KIND.has(id) and not locked:   # day 250
		var gold: StyleBoxFlat = p.get_theme_stylebox("panel").duplicate() if p.get_theme_stylebox("panel") is StyleBoxFlat else StyleBoxFlat.new()
		gold.bg_color = UiKit.BG
		gold.border_color = UiKit.GOLD
		gold.set_border_width_all(1)
		gold.border_width_left = 4
		gold.set_content_margin_all(5)
		p.add_theme_stylebox_override("panel", gold)
	var row := HBoxContainer.new()
	p.add_child(row)
	var portrait := TextureRect.new()
	portrait.texture = Pixel.character_frames(c.get("look", {}))[0]
	portrait.custom_minimum_size = Vector2(40, 40)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if locked:
		portrait.modulate = Color(0.1, 0.1, 0.1)
	row.add_child(portrait)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	col.add_child(UiKit.label(c.get("name", id) + ("  (invented)" if c.get("invented", false) else ""), 11, UiKit.GOLD))
	var career_name: String = Data.career(c.get("career", "")).get("name", "")
	col.add_child(UiKit.label("%s · %s" % [Data.era(c.get("era", "")).get("short", ""), career_name] + ("  ·  a good first life" if KIND.has(id) else ""), 8, UiKit.DIM))
	var blurb: String = c.get("unlock_hint", "Locked") if locked else c.get("blurb", "")
	if locked:
		col.add_child(UiKit.wrap_label(blurb, 8, CARD_W - 58))
	else:   # day 250: what you'd be good at, and what you'd be up against
		for x in [[Nature.gift(id), Color(0.66, 0.86, 0.55)], [Nature.challenge(id), Color(0.98, 0.62, 0.5)]]:
			col.add_child(UiKit.label(String(x[0].get("name", "")), 9, x[1]))
			col.add_child(UiKit.wrap_label(String(x[0].get("says", "")), 8, CARD_W - 58))
	var b := UiKit.button("Live this life", func(): _start(id, {}), 8)
	b.disabled = locked
	col.add_child(b)
	return p


func _custom_card() -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(CARD_W, 118)
	var col := VBoxContainer.new()
	p.add_child(col)
	col.add_child(UiKit.label("Your own bohemian", 10, UiKit.GOLD))
	col.add_child(UiKit.wrap_label("An unknown arrival with a cardboard suitcase. Choose a calling, an era and a face. History won't tell your story — you will, in “A Name of Your Own”.", 8, CARD_W - 16))
	col.add_child(UiKit.button("Create…", show_custom, 8))
	return p


func show_custom() -> void:
	UiKit.clear(_content)
	_content.add_child(UiKit.label("Your own bohemian", 14, UiKit.GOLD))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	_content.add_child(grid)
	grid.add_child(UiKit.label("Name"))
	_name_edit = LineEdit.new()
	_name_edit.text = "Lucien Morel"
	_name_edit.custom_minimum_size = Vector2(200, 16)
	grid.add_child(_name_edit)
	grid.add_child(UiKit.label("Calling"))
	_career_opt = OptionButton.new()
	for cid in Data.career_order:
		_career_opt.add_item(Data.career(cid).get("name", cid))
	grid.add_child(_career_opt)
	grid.add_child(UiKit.label("Era"))
	_era_opt = OptionButton.new()
	for eid in Data.era_order:
		_era_opt.add_item(Data.era(eid).get("name", eid))
	grid.add_child(_era_opt)
	grid.add_child(UiKit.label("Look"))
	_look_opt = OptionButton.new()
	for lp in LOOK_PRESETS:
		_look_opt.add_item(lp["name"])
	grid.add_child(_look_opt)
	var desc := UiKit.wrap_label("", 7, 330)
	_content.add_child(desc)
	_career_opt.item_selected.connect(func(i): desc.text = Data.career(Data.career_order[i]).get("description", ""))
	desc.text = Data.career(Data.career_order[0]).get("description", "")
	var row := HBoxContainer.new()
	_content.add_child(row)
	row.add_child(UiKit.button("Begin", _start_custom, 11))
	row.add_child(UiKit.button("Back", show_characters, 11))


func _start_custom() -> void:
	var custom := {
		"name": _name_edit.text.strip_edges() if _name_edit.text.strip_edges() != "" else "Anonyme",
		"career": Data.career_order[_career_opt.selected],
		"era": Data.era_order[_era_opt.selected],
		"look": LOOK_PRESETS[_look_opt.selected]["look"],
	}
	_start("custom", custom)


func _start(id: String, custom: Dictionary) -> void:
	FirstSteps.wanted = FirstSteps.is_new() or FirstSteps.frame   # day 248: a first life learns the screen a piece at a time
	LifeCard.wanted = true   # day 250: and every life opens with who you are
	Game.new_game(id, custom)


## Keyboard/gamepad focus on the first enabled button (day 34). Android MVP: in reading order
## (depth first), so on the character page it's the first "Live this life", not "Back".
func _focus_first() -> void:
	var b := first_button(_content)
	if b != null:
		b.grab_focus()


static func first_button(root: Node) -> BaseButton:
	return UiKit.first_button(root)
