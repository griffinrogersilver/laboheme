extends VBoxContainer
## Day 243: the five chairs at your table, for the café's and the table's menus (systems/table.gd): who
## sits where, which are empty, and who has got up and not come back.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const Table = preload("res://scripts/systems/table.gd")
const SIDE := 32.0


func setup(big: bool = true) -> void:
	add_theme_constant_override("separation", 2)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	for id in Table.seated():
		row.add_child(_chair(String(id), big))
	var gone: Array = Table.away().map(Table.name_of)
	if not gone.is_empty():
		add_child(UiKit.wrap_label("Got up from your table: " + ", ".join(PackedStringArray(gone)) + ".", 7, 398))


func _chair(id: String, big: bool) -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 76 if big else 60
	box.add_theme_constant_override("separation", 0)
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(0, SIDE + 4)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(frame)
	if id != "":
		var face := TextureRect.new()
		face.texture = Pixel.character_frames(Data.npcs.get(id, {}).get("look", {}))[0]
		face.custom_minimum_size = Vector2(SIDE, SIDE)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame.add_child(face)
	else:
		frame.modulate = Color(1, 1, 1, 0.45)
		var none := UiKit.label("an empty chair", 6, UiKit.DIM)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		frame.add_child(none)
	var tag := UiKit.label(Table.short_of(id) if id != "" else "", 6)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.clip_text = true
	tag.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	box.add_child(tag)
	return box
