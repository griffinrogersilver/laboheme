extends "res://scripts/ui/modal.gd"
## Conversation with an NPC. Each "keep talking" spends 15 minutes and builds friendship.

const Relationships = preload("res://scripts/systems/relationships.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")

signal give_requested(npc_id: String)   # day 241: give them something you made (work_picker.gd)

var npc_id := ""
var _line: Label
var _rel: Label
var _rel_row: HFlowContainer


func _panel_size() -> Vector2:
	return Vector2(460, 100)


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
	col.add_child(UiKit.label(data.get("name", id), 14, UiKit.GOLD))
	col.add_child(UiKit.label(data.get("role", ""), 9, UiKit.DIM))
	_rel = UiKit.label("", 9, UiKit.DIM)
	col.add_child(_rel)
	_line = UiKit.wrap_label("", 12, 386)
	col.add_child(_line)
	var buttons := HBoxContainer.new()
	body.add_child(buttons)
	buttons.add_child(UiKit.button("Keep talking (15 min)", _say, 11))
	buttons.add_child(UiKit.button("Goodbye", close_modal, 11))
	_rel_row = HFlowContainer.new()
	body.add_child(_rel_row)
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
	_refresh_status(word, r)


func _refresh_status(word: String, r: int) -> void:
	var extra := ""
	if Game.partner == npc_id:
		extra += " · ♥ your partner"
	elif Relationships.romance(npc_id) > 0:
		extra += " · ♥ %d" % Relationships.romance(npc_id)
	if Relationships.rivalry(npc_id) > 0:
		extra += " · ⚔ rival %d" % Relationships.rivalry(npc_id)
	_rel.text = "%s (%d)%s" % [word, r, extra]
	UiKit.clear(_rel_row)
	for o in Relationships.options(npc_id):
		var kind: String = o[0]
		var label: String = o[1]
		if not o[2]:
			label += " — " + o[3]
		var b := UiKit.button(label, func(): _relate(kind), 10)
		b.disabled = not o[2]
		_rel_row.add_child(b)
	if not Game.works.is_empty() and r >= Legacy.GIFT_AT:   # day 241
		var why := Legacy.can_give(npc_id)
		var give := UiKit.button("Give them something you made" + ("" if why == "" else " — " + why), func(): give_requested.emit(npc_id), 10)
		give.disabled = why != ""
		_rel_row.add_child(give)


## What they say when you've given them something.
func say(line: String) -> void:
	_line.text = line
	_refresh_status(_rel.text.get_slice(" (", 0), Game.relationship(npc_id))


func _relate(kind: String) -> void:
	_line.text = Relationships.act(kind, npc_id)
	var r := Game.relationship(npc_id)
	_refresh_status(_rel.text.get_slice(" (", 0), r)
