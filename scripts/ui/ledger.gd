extends HBoxContainer
## Day 250: a short list on the left, and on the right whatever you've stopped at. Every page of the journal
## is one of these, so there's one way to read all of them: up and down the list, A for more.
##   ledger.show_entries([{id, title, note, bar: [0..1, colour], blocks: Callable}, {head: "Finished"}], box)
## `blocks` is only called for the row you're on. A block is a small array, see _draw_block.

const Kit = preload("res://scripts/ui/paper_kit.gd")
const Making = preload("res://scripts/systems/making.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")

signal asked(what: String)        # a "do" block was pressed
signal looked(more: bool)         # another row; is there anything on the right to press?

const LIST := 206.0

var entries: Array = []
var at := ""
var _box := Vector2.ZERO
var _rows := {}                   # id -> Button
var _side: VBoxContainer
var _text: VBoxContainer
var _scroll: ScrollContainer
var _more: Button


func show_entries(list: Array, box: Vector2, start: String = "") -> void:
	entries = list
	_box = box
	add_theme_constant_override("separation", 12)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(LIST, box.y)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 1)
	scroll.add_child(col)
	var line := ColorRect.new()
	line.color = Kit.RULE
	line.custom_minimum_size = Vector2(1, box.y)
	add_child(line)
	_side = VBoxContainer.new()
	_side.custom_minimum_size = Vector2(_width(), box.y)
	add_child(_side)
	for e in list:
		if e.has("head"):
			col.add_child(Kit.gap(4))
			col.add_child(Kit.words(String(e["head"]), Kit.SMALL, Kit.RED))
			continue
		col.add_child(_row(e))
	var first := start if _rows.has(start) else (String(_rows.keys()[0]) if not _rows.is_empty() else "")
	if first != "":
		look_at_entry(first)


func _width() -> float:
	return _box.x - LIST - 25.0


func _row(e: Dictionary) -> Button:
	var id := String(e["id"])
	var b := Button.new()
	b.text = String(e["title"])
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(LIST - 10, 24)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.name = "row_" + id.validate_node_name()
	var right := 6.0
	if e.has("bar"):
		var bar := Kit.Bar.new(float(e["bar"][0]), e["bar"][1], Vector2(66, 8))
		bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		bar.offset_left = -72
		bar.offset_right = -6
		bar.offset_top = -4
		bar.offset_bottom = 4
		b.add_child(bar)
	elif String(e.get("note", "")) != "":
		var n := Kit.words(String(e["note"]), Kit.SMALL, Kit.SOFT)
		n.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		n.offset_left = -100
		n.offset_right = -right
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(n)
	b.text = _short(b.text, LIST - 34.0 - (74.0 if e.has("bar") else ThemeDB.fallback_font.get_string_size(String(e.get("note", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.SMALL).x + 6.0))
	b.focus_entered.connect(look_at_entry.bind(id))
	b.pressed.connect(_deeper.bind(id))
	_rows[id] = b
	return b


static func _short(t: String, w: float) -> String:
	var f := ThemeDB.fallback_font
	if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.BODY).x <= w:
		return t
	while t.length() > 3 and f.get_string_size(t + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, Kit.BODY).x > w:
		t = t.left(-1)
	return t.strip_edges() + "…"


func entry(id: String) -> Dictionary:
	for e in entries:
		if e.get("id", "") == id:
			return e
	return {}


func look_at_entry(id: String) -> void:
	if at == id and _side.get_child_count() > 0:
		return
	at = id
	for r in _rows:   # where you are stays marked while you read on the right
		_rows[r].add_theme_color_override("font_color", Kit.RED if r == id else Kit.INK)
	refresh()


func refresh() -> void:
	for c in _side.get_children():
		_side.remove_child(c)
		c.queue_free()
	var e := entry(at)
	var blocks: Array = e["blocks"].call() if e.has("blocks") else []
	_scroll = ScrollContainer.new()
	_scroll.custom_minimum_size = Vector2(_width(), _box.y)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_side.add_child(_scroll)
	_text = VBoxContainer.new()
	_text.custom_minimum_size.x = _width() - 12
	_text.add_theme_constant_override("separation", 5)
	_scroll.add_child(_text)
	for b in blocks:
		_draw_block(b)
	_more = null
	looked.emit(_first_on_the_right() != null)
	_check_length.call_deferred()


## Too long for the page: a button under it turns to the next part.
func _check_length() -> void:
	if not is_inside_tree() or _more != null or _text == null or _text.get_combined_minimum_size().y <= _box.y + 2:
		return
	_scroll.custom_minimum_size.y = _box.y - 28
	_more = Button.new()
	_more.text = "Read on"
	_more.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_more.name = "read_on"
	_more.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_more.add_theme_stylebox_override("normal", _edge())
	_more.pressed.connect(turn)
	_side.add_child(_more)
	looked.emit(true)


func turn() -> void:
	var was := _scroll.scroll_vertical
	_scroll.scroll_vertical += int(_scroll.custom_minimum_size.y - 26)
	Audio.play_sfx("click")
	if _scroll.scroll_vertical == was:
		_scroll.scroll_vertical = 0      # the end: back to the top
	_more.text = "Read on" if _scroll.scroll_vertical + _scroll.size.y < _text.size.y - 2 else "Back to the top"


## A on a row: to whatever there is to press on the right.
func _deeper(id: String) -> void:
	look_at_entry(id)
	var b := _first_on_the_right()
	if b != null:
		b.grab_focus()


func _first_on_the_right() -> Button:
	for b in _side.find_children("*", "Button", true, false):
		if not b.disabled and b.focus_mode != Control.FOCUS_NONE:
			return b
	return null


## B: back to the list, if you were on the right. True when there was somewhere to go back to.
func back() -> bool:
	var f := get_viewport().gui_get_focus_owner()
	if f == null or not _side.is_ancestor_of(f) or not _rows.has(at):
		return false
	_rows[at].grab_focus()
	return true


static func _edge() -> StyleBoxFlat:
	var edge := StyleBoxFlat.new()
	edge.bg_color = Kit.SHADE
	edge.border_color = Kit.GOLD
	edge.set_border_width_all(1)
	edge.set_corner_radius_all(3)
	edge.content_margin_left = 10
	edge.content_margin_right = 10
	edge.content_margin_top = 3
	edge.content_margin_bottom = 3
	return edge


func _draw_block(b: Array) -> void:
	var w := _width() - 14
	match String(b[0]):
		"big":
			_text.add_child(Kit.words(String(b[1]), Kit.LARGE, b[2] if b.size() > 2 else Kit.INK, w))
		"text":
			_text.add_child(Kit.words(String(b[1]), Kit.BODY, Kit.INK, w))
		"dim":
			_text.add_child(Kit.words(String(b[1]), Kit.SMALL, Kit.SOFT, w))
		"head":
			_text.add_child(Kit.gap(2))
			_text.add_child(Kit.words(String(b[1]), Kit.SMALL, Kit.RED, w))
		"check":      # ["check", done, text]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			row.add_child(Kit.words("✓" if b[1] else "○", Kit.BODY, Kit.GREEN if b[1] else Kit.RED))
			row.add_child(Kit.words(String(b[2]), Kit.BODY, Kit.SOFT if b[1] else Kit.INK, w - 20))
			_text.add_child(row)
		"bar":        # ["bar", label, 0..1, colour, word]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var l := Kit.words(String(b[1]), Kit.BODY)
			l.custom_minimum_size.x = 92
			row.add_child(l)
			row.add_child(Kit.Bar.new(float(b[2]), b[3], Vector2(100, 9)))
			row.add_child(Kit.words(String(b[4]) if b.size() > 4 else "", Kit.SMALL, Kit.SOFT, w - 210))
			_text.add_child(row)
		"bb":         # older texts, with their own bold and colours
			var t := RichTextLabel.new()
			t.bbcode_enabled = true
			t.fit_content = true
			t.custom_minimum_size.x = w
			t.add_theme_font_size_override("normal_font_size", Kit.BODY)
			t.add_theme_font_size_override("bold_font_size", Kit.BODY)
			t.add_theme_font_size_override("italics_font_size", Kit.BODY)
			t.add_theme_color_override("default_color", Kit.INK)
			t.mouse_filter = Control.MOUSE_FILTER_PASS
			t.text = Kit.on_paper(String(b[1]))
			_text.add_child(t)
		"pic":        # a work of yours
			var tex := Thumbs.picture(b[1])
			if tex != null:
				var t := TextureRect.new()
				t.texture = tex
				t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				t.custom_minimum_size = Vector2(w, tex.get_size().y)
				_text.add_child(t)
		"face":       # ["face", look]
			var t := TextureRect.new()
			t.texture = Pixel.character_frames(b[1])[0]
			t.custom_minimum_size = Vector2(48, 48)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_text.add_child(t)
		"do":         # ["do", label, what]
			var what := String(b[2])
			var d := Button.new()
			d.text = String(b[1])
			d.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			d.add_theme_stylebox_override("normal", _edge())
			d.pressed.connect(func(): asked.emit(what))
			_text.add_child(d)
