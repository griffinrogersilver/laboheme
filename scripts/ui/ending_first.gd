extends "res://scripts/ui/modal.gd"
## See the ending first (idea 2 of docs/design/WAYS_IN.md; this branch only). You've just made your first thing.
## Three things could be done with it, and 1971 will show you what becomes of each: on a wall, or an empty frame.
## Look as often as you like; then choose.
##   screen.open_for(work)       then `finished`

const Kit = preload("res://scripts/ui/paper_kit.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")
const Live = preload("res://scripts/systems/live.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const PATH := "res://data/ending_first.json"
const WIDE := 500.0

signal finished

var work: Dictionary = {}
var looking := ""            # the way whose 1971 you're in, or "" while you're choosing
var seen := {}
static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		_cfg = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _cfg


func _panel_size() -> Vector2:
	return Vector2(WIDE + 34, 200)


func _ready() -> void:
	dim_alpha = 0.8
	super._ready()
	panel.add_theme_stylebox_override("panel", Kit.sheet(16))
	panel.theme = Kit.theme()
	body.add_theme_constant_override("separation", 6)


func open_for(w: Dictionary) -> void:
	work = w
	seen = {}
	open_modal()
	_choose()


static func price(w: Dictionary) -> float:
	return maxf(1.0, snappedf(float(w.get("value", 4.0)) * 0.55, 0.5))


func _fill(t: String) -> String:
	var who: Dictionary = Data.npcs.get(String(Live.mine()["friend"]), {})
	return t.replace("{friend}", String(who.get("name", "a friend"))).replace("{price}", Economy.fmt(price(work)))


func _choose() -> void:
	looking = ""
	UiKit.clear(body)
	body.add_child(Kit.words("“%s”" % work["title"], Kit.SMALL, Kit.RED))
	body.add_child(Kit.words(String(cfg()["ask"]), Kit.TITLE))
	body.add_child(Kit.words(String(cfg()["why"]), Kit.BODY, Kit.SOFT, WIDE))
	body.add_child(Kit.rule(WIDE))
	for way in cfg()["ways"]:
		var id := String(way["id"])
		body.add_child(_button(_fill(String(way["label"])) + ("      ✓ seen" if seen.has(id) else ""), _look.bind(id)))
	_settle()


func _way(id: String) -> Dictionary:
	for w in cfg()["ways"]:
		if w["id"] == id:
			return w
	return {}


## 1971.
func _look(id: String) -> void:
	looking = id
	seen[id] = true
	var way := _way(id)
	UiKit.clear(body)
	body.add_child(Kit.words(String(way["place"]), Kit.SMALL, Kit.RED))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	body.add_child(row)
	var frame := _Frame.new()
	frame.tex = Thumbs.picture(work) if way["alive"] else null
	frame.line = "" if not way["alive"] or frame.tex != null else String(work["title"])
	row.add_child(frame)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	row.add_child(col)
	var found := String(way["found"])
	if id == "kept" and int(Game.era_id) > 1910:
		found = String(cfg()["after_1910"])
	col.add_child(Kit.words("“%s”" % work["title"] if way["alive"] else "Nothing", Kit.LARGE, Kit.INK, WIDE - 210.0))
	col.add_child(Kit.words(found, Kit.BODY, Kit.INK, WIDE - 210.0))
	col.add_child(Kit.words(String(way["lesson"]), Kit.BODY, Kit.RED, WIDE - 210.0))
	Audio.play_sfx("levelup" if way["alive"] else "click")
	body.add_child(_button(String(cfg()["again"]), _choose))
	body.add_child(_button("%s: %s" % [cfg()["choose"], _fill(String(way["label"])).left(1).to_lower() + _fill(String(way["label"])).substr(1)], _do.bind(id)))
	_settle()


func _do(id: String) -> void:
	match id:
		"gift":
			var who := String(Live.mine()["friend"])
			Game.works.erase(work)
			Game.relationships[who] = clampi(Game.relationship(who) + 8, -100, 100)
			Legacy.leave(work, "gift", {"who": who})
			Game.bump("gave_work")
		"market":
			Game.works.erase(work)
			Legacy.leave(work, "market", {"loc": "market"})
			Game.add_money(price(work), "for “%s”" % work["title"])
			Game.bump("sell_any")
			Game.bump("sell:" + String(work["type"]))
	close_modal()
	Events.stats_changed.emit()
	finished.emit()


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(WIDE, 25)
	b.add_theme_font_size_override("font_size", Kit.BODY + 1)
	b.pressed.connect(cb)
	return b


func _settle() -> void:
	_row = 0
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_focus_first.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not on_top():
		return
	if event.is_action_pressed("ui_close"):
		if looking != "":
			_choose()      # back from 1971; the choice itself has to be made
		get_viewport().set_input_as_handled()


## A gilt frame on a wall, with the thing in it or nothing in it.
class _Frame extends Control:
	var tex: Texture2D = null
	var line := ""

	func _init() -> void:
		custom_minimum_size = Vector2(186, 142)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.62, 0.52, 0.40))
		draw_rect(Rect2(10, 10, size.x - 20, size.y - 20), Color(0.30, 0.21, 0.10))
		draw_rect(Rect2(10, 10, size.x - 20, size.y - 20), Color(0.74, 0.57, 0.28), false, 5.0)
		var inside := Rect2(17, 17, size.x - 34, size.y - 34)
		if tex != null:
			draw_texture_rect(tex, inside, false)
		elif line != "":
			draw_rect(inside, Color(0.91, 0.87, 0.76))
			draw_string(ThemeDB.fallback_font, inside.position + Vector2(8, 24), line, HORIZONTAL_ALIGNMENT_LEFT, inside.size.x - 16, 11, Color(0.25, 0.2, 0.18))
			for i in 5:
				draw_line(inside.position + Vector2(8, 40 + i * 11), inside.position + Vector2(inside.size.x - (20 + i * 13 % 40), 40 + i * 11), Color(0.55, 0.48, 0.42), 1.0)
		else:
			draw_rect(inside, Color(0.68, 0.58, 0.46))      # the wall, where it used to hang
