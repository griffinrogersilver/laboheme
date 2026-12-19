extends "res://scripts/ui/modal.gd"
## Conversation with an NPC. Each "keep talking" spends 15 minutes and builds friendship.

var npc_id := ""
var _line: Label
var _rel: Label


func _panel_size() -> Vector2:
	return Vector2(360, 90)


func talk(id: String) -> void:
	npc_id = id
	open_modal()
	UiKit.clear(body)
	var data: Dictionary = Data.npcs.get(id, {})
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	var portrait := TextureRect.new()
	portrait.texture = Pixel.character_frames(data.get("look", {}))[0]
	portrait.custom_minimum_size = Vector2(48, 48)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(portrait)
	var col := VBoxContainer.new()
	row.add_child(col)
	col.add_child(UiKit.label(data.get("name", id), 11, UiKit.GOLD))
	col.add_child(UiKit.label(data.get("role", ""), 7, UiKit.DIM))
	_rel = UiKit.label("", 7, UiKit.DIM)
	col.add_child(_rel)
	_line = UiKit.wrap_label("", 9, 290)
	col.add_child(_line)
	var buttons := HBoxContainer.new()
	body.add_child(buttons)
	buttons.add_child(UiKit.button("Keep talking (15 min)", _say))
	buttons.add_child(UiKit.button("Goodbye", close_modal))
	_say()


func _say() -> void:
	var line := Game.talk_to(npc_id)
	_line.text = "“" + line + "”"
	var r := Game.relationship(npc_id)
	var word := "Stranger"
	if r >= 70:
		word = "Kindred spirit"
	elif r >= 45:
		word = "Close friend"
	elif r >= 25:
		word = "Friend"
	elif r >= 10:
		word = "Acquaintance"
	_rel.text = "%s (%d)" % [word, r]
