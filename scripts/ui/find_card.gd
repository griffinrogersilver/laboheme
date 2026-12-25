extends "res://scripts/ui/modal.gd"
## Day 241: something you made has turned up in another year. You see it as it is now, and decide:
## buy it back, tell them what it is, or leave it where it is (systems/legacy.gd).

const Legacy = preload("res://scripts/systems/legacy.gd")
const Making = preload("res://scripts/systems/making.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Aging = preload("res://scripts/art/aging.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")

const WIDE := 280.0


func _panel_size() -> Vector2:
	return Vector2(560, 240)


func open_at(loc_id: String) -> void:
	var f: Dictionary = Legacy.find_at(loc_id)
	var i := Legacy._entry_of(f) if not f.is_empty() else -1
	if i < 0:
		return
	var e: Dictionary = Game.legacy[i]
	open_modal()
	UiKit.clear(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var left := CenterContainer.new()
	left.custom_minimum_size = Vector2(250, 220)
	row.add_child(left)
	left.add_child(_shown(e))
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 5)
	row.add_child(side)
	side.add_child(UiKit.wrap_label("“%s”" % e["title"], 12, WIDE))
	side.add_child(UiKit.wrap_label(String(f["t"]), 9, WIDE))
	var how := Making.caption(e)
	if how != "":
		side.add_child(_dim("You made it in %s. %s" % [e["era"], how]))
	side.add_child(_dim(Legacy.did(e)))
	var price := Legacy.price()
	var buy := UiKit.button("Buy it back (%s ₣)" % Economy.fmt(price), func(): _settle(loc_id, "buy"))
	buy.disabled = Game.money < price
	side.add_child(buy)
	side.add_child(UiKit.button("Tell them what it is", func(): _settle(loc_id, "tell")))
	side.add_child(UiKit.button("Leave it where it is", func(): _settle(loc_id, "leave")))


func _dim(s: String) -> Label:
	var l := UiKit.wrap_label(s, 7, WIDE)
	l.add_theme_color_override("font_color", UiKit.DIM)
	return l


## The work as the years have left it.
func _shown(e: Dictionary) -> Control:
	var pic := Thumbs.picture(e)
	if pic != null:
		var years := maxi(0, int(Game.era_id) - int(String(e["era"])))
		var img := Aging.age(Making.unpack(String(e["pic"])), years, absi(hash(String(e["title"]))), 0.62)
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(img)
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size = Vector2(img.get_size()) * (1.5 if img.get_height() < 120 else 1.7)
		return t
	var sheet := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.84, 0.76, 0.58)
	st.set_content_margin_all(12)
	sheet.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	sheet.add_child(v)
	for s in (e.get("text", ["The ink has gone brown. It's still yours."]) as Array).slice(0, 8):
		var l := UiKit.wrap_label(String(s), 9, 210)
		l.add_theme_color_override("font_color", Color(0.32, 0.22, 0.16))
		v.add_child(l)
	return sheet


func _settle(loc_id: String, what: String) -> void:
	var line: String = Legacy.settle_find(loc_id, what)
	close_modal()
	if line != "":
		Events.toast.emit(line)
	Events.stats_changed.emit()
