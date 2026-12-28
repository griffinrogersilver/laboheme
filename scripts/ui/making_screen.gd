extends "res://scripts/ui/modal.gd"
## Day 240: where a player makes the thing: a picture of what's in front of them, or a poem, song or
## chapter from the lines in their notebook. Two or three choices, then you watch it being made and
## give it a name. The rules are in systems/making.gd; this only asks and shows.
##   screen.open_for(action)     # from the action menu
## It runs the action itself (Game.do_action) with the player's plan in it, then emits `finished`.

signal finished

const Making = preload("res://scripts/systems/making.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Tunes = preload("res://scripts/systems/tunes.gd")
const Composer = preload("res://scripts/art/view_composer.gd")
const Painter = preload("res://scripts/art/canvas_painter.gd")
const Sitters = preload("res://scripts/art/sitters.gd")
const Nature = preload("res://scripts/systems/nature.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")

const SIDE := 262.0            # width of the column with the choices
const FRAME := Vector2(328, 252)
const WATCH := 2.6             # seconds a picture takes to appear
const BACKDROPS := ["#5c7882", "#783c32", "#5a6046", "#96783c", "#4a4a66"]
const PAPER := Color(0.91, 0.87, 0.76)
const PEN := Color(0.17, 0.13, 0.12)
const FITS := Color(0.62, 0.8, 0.52)

var world = null               # the World node, set by main.gd; null in tests

var action: Dictionary = {}
var kind := ""                 # painting | sketch | poem | song | story | manuscript | chapter
var phase := ""                # choose | paint | title | done
var plan: Dictionary = {}
var view: Image                # what is being painted
var canvas: Image              # the finished picture

var _subjects: Array = []      # {id, label, ...}
var _subject := 0
var _cams: Array = []
var _cam := 0
var _lights: Array = []        # [minute, label]
var _light := 0
var _manners: Array = []
var _manner := 0
var _tags: Array = []
var _horizon := 0
var _painter = null
var _seed := 0
var _t := 0.0
var _chosen: Array = []        # notebook entries picked
var _entries: Array = []

var _left: Control
var _side: VBoxContainer
var _picture: TextureRect
var _tex: ImageTexture
var _under: Label              # caption under the picture
var _labels := {}
var _page: VBoxContainer
var _line_buttons: Array = []


func _panel_size() -> Vector2:
	return Vector2(616, 300)


# --- opening ---------------------------------------------------------------------------------------

func open_for(a: Dictionary) -> void:
	action = a
	kind = "sketch" if String(a.get("id", "")) == "sketch" else Making.makes(a)
	phase = "choose"
	canvas = null
	_painter = null
	plan = Making.plan_default(a) if kind != "sketch" else {"at": String(a.get("location", ""))}
	plan.erase("auto")
	plan["minute"] = Game.minute
	open_modal()
	_frame()
	if kind == "painting" or kind == "sketch":
		_begin_picture()
	else:
		_begin_words()
	_focus_choice.call_deferred()


## Whether this action opens the screen at all.
static func wanted(a: Dictionary) -> bool:
	return Game.making_screens and (Making.makes(a) != "" or (String(a.get("id", "")) == "sketch" and Data.is_outdoor(String(a.get("location", "")))))


func _frame() -> void:
	UiKit.clear(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	_left = VBoxContainer.new()
	row.add_child(_left)
	_side = VBoxContainer.new()
	_side.custom_minimum_size = Vector2(SIDE, 0)
	_side.add_theme_constant_override("separation", 3)
	row.add_child(_side)
	_labels.clear()


func _close() -> void:
	Audio.stop_tune()
	phase = ""
	close_modal()
	finished.emit()


# --- small parts --------------------------------------------------------------------------------------

func _text(s: String, size: int = 8, c: Color = UiKit.INK) -> Label:
	var l := UiKit.wrap_label(s, size, SIDE - 4)
	l.add_theme_color_override("font_color", c)
	return l


## A row with one thing in it and arrows to change it.
func _turner(key: String, change: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var back := UiKit.button("◀", func(): change.call(-1), 8)
	back.name = key + "_back"
	var label := UiKit.label("", 8)
	label.custom_minimum_size = Vector2(SIDE - 52, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.clip_text = true
	var on := UiKit.button("▶", func(): change.call(1), 8)
	on.name = key + "_on"
	row.add_child(back)
	row.add_child(label)
	row.add_child(on)
	_side.add_child(row)
	_labels[key] = label


## The three ways of going about it. Pressing one begins.
func _risk_buttons(word: String) -> void:
	_side.add_child(UiKit.label("How much will you risk?", 8, UiKit.GOLD))
	for r in ["safe", "own", "all"]:
		var info: Dictionary = Making.cfg()["risks"][r]
		var id: String = r
		var b := UiKit.button(String(info[word]), func(): _begin(id), 9)
		b.name = "risk_" + r
		b.custom_minimum_size = Vector2(SIDE - 2, 0)
		b.focus_entered.connect(func(): _on_risk_looked_at(id))
		b.mouse_entered.connect(func(): _on_risk_looked_at(id))
		_side.add_child(b)
		_side.add_child(_text(String(info["line"]), 7, UiKit.DIM))
	var leave := UiKit.button("Not now", _close, 8)
	leave.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_side.add_child(leave)


func _on_risk_looked_at(r: String) -> void:
	if phase == "choose" and _page != null and kind != "painting" and kind != "sketch":
		_write_page(r)


func _focus_choice() -> void:
	if not visible:
		return
	var b: Node = _side.find_child("risk_own", true, false)
	if b is Button and not (b as Button).disabled:
		(b as Button).grab_focus()
	else:
		_focus_first()


# --- a picture -------------------------------------------------------------------------------------------

func _begin_picture() -> void:
	var gilt := PanelContainer.new()
	gilt.add_theme_stylebox_override("panel", _gilt() if kind != "sketch" else _bound())
	gilt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var hold := CenterContainer.new()
	hold.custom_minimum_size = FRAME
	_picture = TextureRect.new()
	_picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gilt.add_child(_picture)
	hold.add_child(gilt)
	_left.add_child(hold)
	_under = UiKit.label("", 7, UiKit.DIM)
	_under.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_left.add_child(_under)
	_subjects = subjects(action)
	_subject = 0
	_cam = 0
	_light = 0
	_cams = _look_round()
	_manners = Making.known_manners()
	_manner = 0
	_lights = [[Game.minute, "The light as it is (%02d:%02d)" % [Game.minute / 60, Game.minute % 60]]]
	var later := Making.next_light(Game.minute)
	if not later.is_empty() and (_subjects[0]["id"] == "view" or kind == "sketch"):
		_lights.append([later[0], "Wait for %s (%02d:%02d)" % [Making.words([later[1]]), int(later[0]) / 60, int(later[0]) % 60]])
	_side.add_child(UiKit.label(String(action.get("label", "")).trim_prefix("★ "), 11, UiKit.GOLD))
	if kind == "sketch":
		_side.add_child(_text("Hold up your thumb. What will you keep?", 8))
	else:
		var first: bool = String(FirstSteps.step().get("id", "")) == "make"   # day 248
		_side.add_child(_text(String(FirstSteps.cfg()["making"] if first else Making.state().get("say", "")), 8))
		var good: String = load("res://scripts/systems/bargain.gd").stretch_line()   # day 245
		if good != "":
			_side.add_child(_text(good, 7, FITS))
	if _subjects.size() > 1:
		_turner("subject", _turn_subject)
	_turner("cam", _turn_cam)
	if _lights.size() > 1:
		_turner("light", _turn_light)
	if kind == "painting":
		_turner("manner", _turn_manner)
		_labels["how"] = _text("", 7, UiKit.DIM)
		_side.add_child(_labels["how"])
		_labels["fits"] = _text("", 7, FITS)
		_side.add_child(_labels["fits"])
		_risk_buttons("name")
	else:
		var keep := UiKit.button("Keep this one", _keep_sketch, 9)
		keep.name = "risk_own"
		_side.add_child(keep)
		_side.add_child(_text("The sketchbook holds %d; you have %d. A sketch can be worked up in the studio in any weather." % [Making.SKETCHES, Game.sketches.size()], 7, UiKit.DIM))
		_side.add_child(UiKit.button("Not now", _close, 8))
	_look()


static func _gilt() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.30, 0.21, 0.10)
	s.border_color = Color(0.74, 0.57, 0.28)
	s.set_border_width_all(4)
	s.set_content_margin_all(7)
	return s


## The edge of a sketchbook page.
static func _bound() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.93, 0.89, 0.79)
	s.border_color = Color(0.32, 0.25, 0.2)
	s.border_width_left = 6
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.set_content_margin_all(9)
	return s


## What can be painted from here: the view; or in a studio, a sketch, a friend, yourself, a table.
static func subjects(a: Dictionary) -> Array:
	var wants := String(a.get("paints", "view" if Data.is_outdoor(String(a.get("location", ""))) else "studio"))
	if String(a.get("id", "")) == "sketch" or wants == "view":
		return [{"id": "view", "label": "What's in front of you"}]
	if wants.begins_with("sitter:"):
		var id := wants.get_slice(":", 1)
		return [{"id": "sitter", "npc": id, "label": String(Data.npcs.get(id, {}).get("name", id))}]
	var out: Array = []
	if wants == "studio":
		for i in range(Game.sketches.size() - 1, -1, -1):
			out.append({"id": "sketch", "sketch": i, "label": "A sketch: " + Making.sketch_label(Game.sketches[i])})
	out.append({"id": "things", "label": "Things on the table"})
	if wants == "things":
		return out
	var friends: Array = []
	for n in Data.npcs_in_era(Game.era_id):
		if Game.relationship(n["id"]) >= 12 and n.get("character", "") != Game.character_id:
			friends.append(n)
	friends.sort_custom(func(p, q): return Game.relationship(p["id"]) > Game.relationship(q["id"]))
	for n in friends.slice(0, 4):
		out.append({"id": "sitter", "npc": n["id"], "label": "%s will sit for you" % n["name"]})
	out.append({"id": "self", "label": "Yourself, in the mirror"})
	return out


func _scene() -> RefCounted:
	if world != null and world.scene != null:
		return world.scene
	return load("res://scripts/world/scene_map.gd").load_scene(Game.scene_id)


func _look_round() -> Array:
	var sc := _scene()
	var at: Vector2i = sc.spots().get(String(action.get("location", "")), Vector2i(20, 7))
	if world != null and world.player != null:
		at = world.tile_of(world.player.position)
	return Composer.cameras(sc, at)


func _turn_subject(by: int) -> void:
	_subject = posmod(_subject + by, _subjects.size())
	_look()


func _turn_cam(by: int) -> void:
	_cam = posmod(_cam + by, maxi(1, _cams.size()))
	_look()


func _turn_light(by: int) -> void:
	_light = posmod(_light + by, _lights.size())
	_look()


func _turn_manner(by: int) -> void:
	_manner = posmod(_manner + by, _manners.size())
	_say_manner()


## Sets up what's in front of the painter and shows it.
func _look() -> void:
	var s: Dictionary = _subjects[_subject]
	var minute := int(_lights[_light][0])
	var salt := absi(hash("%s%d%d" % [Game.character_id, Game.day, _subject]))
	plan["minute"] = minute
	plan["subject"] = s["id"]
	plan.erase("who")
	_horizon = 0
	_cam_row(s["id"] == "view")
	match String(s["id"]):
		"view":
			var cam: Dictionary = _cams[_cam]
			var sc := _scene()
			var light := _light_at(minute)
			var v := Composer.compose(sc, _palette(), cam, {"minute": minute, "weather": Game.weather, "light": light, "people": Composer.people_in(world) if world != null else []})
			view = v["image"]
			_horizon = int(v["horizon"])
			_tags = v["tags"].duplicate()
			for t in Making.air_tags(minute):
				if not _tags.has(t):
					_tags.append(t)
			plan["look"] = int(cam["look"])
			_under.text = "%s, %s" % [Making.place_name(String(plan["at"])), Making.clock(minute)]
			if _labels.has("cam"):
				_labels["cam"].text = "%s  (%d of %d)" % [_direction(cam), _cam + 1, _cams.size()]
		"sketch":
			var k: Dictionary = Game.sketches[int(s["sketch"])]
			view = Making.unpack(String(k["pic"]))
			if view == null:
				view = Sitters.still_life(salt, "Winter")
			_horizon = Composer.HORIZON
			_tags = k.get("tags", []).duplicate()
			plan["at"] = k.get("at", plan.get("at", ""))
			plan["minute"] = int(k.get("minute", minute))
			plan["look"] = int(k.get("look", -1))
			_under.text = "From your sketchbook: %s" % Making.sketch_label(k)
		"things":
			view = Sitters.still_life(salt, load("res://scripts/systems/weather.gd").season())
			_tags = ["things"]
			_under.text = "Arranged on the table"
		"sitter":
			var n: Dictionary = Data.npcs.get(s["npc"], {})
			view = Sitters.portrait(n.get("look", {}), Color(BACKDROPS[salt % BACKDROPS.size()]), salt, salt % 3 - 1)
			_tags = ["sitter"]
			plan["who"] = String(n.get("name", s["npc"]))
			_under.text = "%s, sitting as still as can be hoped" % n.get("name", "")
		"self":
			view = Sitters.portrait(Game.look, Color(BACKDROPS[(salt + 2) % BACKDROPS.size()]), salt, 0)
			_tags = ["sitter", "self"]
			plan["who"] = Game.display_name
			_under.text = "The cheapest model in Paris"
	if _labels.has("subject"):
		_labels["subject"].text = String(s["label"])
	if _labels.has("light"):
		_labels["light"].text = String(_lights[_light][1])
	plan["tags"] = _tags
	if kind == "sketch":
		var p := Painter.new()
		p.begin(view, "pencil", {"seed": salt})
		p.work()
		_show(p.canvas)
	else:
		_show(view)
		_say_manner()


## The colour of the light at a minute that may not have come yet.
func _light_at(minute: int) -> Color:
	var tint := Color(_palette().get("tint", "#ffffff"))
	return load("res://scripts/world/daylight.gd").sky(minute) * tint * load("res://scripts/systems/weather.gd").tint_multiplier()


func _palette() -> Dictionary:
	if world != null:
		return world.palette
	return load("res://scripts/systems/weather.gd").seasonal_palette(Data.era(Game.era_id).get("palette", {}))


func _direction(cam: Dictionary) -> String:
	var same: bool = cam["look"] == _cams[0]["look"]
	var off := int(cam["x"]) - int(_cams[0]["x"])
	if int(cam["look"]) > 0:
		off = -off
	var side := "" if absi(off) < 30 else (", to the left" if off < 0 else ", to the right")
	return ("Straight ahead" if same else "The other way") + side


func _cam_row(on: bool) -> void:
	if _labels.has("cam"):
		(_labels["cam"] as Control).get_parent().visible = on
	if _labels.has("light"):
		(_labels["light"] as Control).get_parent().visible = on


func _say_manner() -> void:
	if not _labels.has("manner"):
		return
	var m: String = _manners[_manner]
	plan["manner"] = m
	var own := " (your own)" if m == Making.own_manner() and _manners.size() > 1 else ""
	_labels["manner"].text = Making.manner_name(m) + own
	_labels["how"].text = String(Making.cfg()["manners"][m]["how"])
	var fit := Making.suits(m, _tags)
	_labels["fits"].text = "It suits this: %s." % Making.words(fit) if not fit.is_empty() else "Nothing here asks for it."
	(_labels["fits"] as Label).add_theme_color_override("font_color", FITS if not fit.is_empty() else UiKit.DIM)


func _show(img: Image) -> void:
	_tex = ImageTexture.create_from_image(img)
	_picture.texture = _tex
	_picture.custom_minimum_size = Vector2(img.get_size()) * 2.0


func _keep_sketch() -> void:
	Making.keep_sketch(view, plan)
	Game.do_action(action)
	Events.toast.emit("The sketch goes in your book (%d of %d)." % [Game.sketches.size(), Making.SKETCHES])
	_close()


# --- making it --------------------------------------------------------------------------------------------------

func _begin(risk: String) -> void:
	if phase != "choose":
		return
	plan["risk"] = risk
	if kind != "painting":
		if _chosen.size() < 3 and kind != "manuscript":
			return
		_name_it()
		return
	var wait := int(plan["minute"]) - Game.minute
	if String(plan["subject"]) == "view" and wait > 0:
		Game.advance_time(wait)   # you waited, and got hungrier for it
	phase = "paint"
	UiKit.clear(_side)
	_side.add_child(UiKit.label("Painting", 11, UiKit.GOLD))
	_labels = {"progress": _text("", 8)}
	_side.add_child(_labels["progress"])
	var skip := UiKit.button("Finish it", _finish_painting, 9)
	_side.add_child(skip)
	_focus_first.call_deferred()
	_t = 0.0
	_painter = Painter.new()
	_seed = absi(hash("%d%s%d" % [Game.day, plan["at"], Game.minute]))
	_painter.begin(view, String(plan["manner"]), {"seed": _seed, "vigour": Making.vigour(),
		"horizon": _horizon, "focus": Sitters.FACE if ["sitter", "self"].has(String(plan["subject"])) else Rect2i()})
	_show(_painter.canvas)


func _process(delta: float) -> void:
	super._process(delta)   # day 250: keeps your place
	if phase != "paint" or _painter == null:
		return
	_t += delta
	var until := Time.get_ticks_usec() + 9000
	while not _painter.done and _painter.share() < _t / WATCH and Time.get_ticks_usec() < until:
		_painter.work(1200)
	_tex.update(_painter.canvas)
	_labels["progress"].text = "Blocking it in." if _painter.share() < 0.35 else ("The light won't wait." if _painter.share() < 0.7 else "Nearly. Don't touch it too much.")
	if _painter.done:
		_finish_painting()


func _finish_painting() -> void:
	if phase != "paint":
		return
	_painter.work()
	canvas = _painter.canvas
	_tex.update(canvas)
	plan["pic"] = Making.pack(canvas)
	_name_it()


# --- giving it a name ----------------------------------------------------------------------------------------------

func _name_it() -> void:
	phase = "title"
	UiKit.clear(_side)
	if kind != "painting":
		_write_page(String(plan["risk"]))
	_side.add_child(UiKit.label("What will you call it?", 11, UiKit.GOLD))
	for t in Making.titles(plan, kind):
		var title: String = t
		var b := UiKit.button("“%s”" % title, func(): _finish(title), 9)
		b.custom_minimum_size = Vector2(SIDE - 2, 0)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_side.add_child(b)
	_focus_first.call_deferred()


## Runs the action with everything the player chose, then says how it came out.
func _finish(title: String) -> void:
	if phase != "title":
		return
	plan["title"] = title
	var why: Array = Making.effects(plan)["why"] + Nature.quality(kind, plan)[1]   # before the new work counts against itself
	var a := action.duplicate(true)
	a["plan"] = plan
	var chapters := Game.chapters.size()
	Making.last_made = {}
	var needs: Dictionary = Game.needs.duplicate()      # day 250: how you were when you made it
	var mult: float = load("res://scripts/systems/needs_system.gd").work_multiplier()
	Game.do_action(a)
	phase = "done"
	UiKit.clear(_side)
	var w: Dictionary = Making.last_made
	_side.add_child(UiKit.wrap_label("“%s”" % title, 11, SIDE - 4))
	if kind == "chapter" and Game.chapters.size() != chapters:
		_side.add_child(_text("Chapter %d of 8. It is %s." % [Game.chapters.size(), Economy.quality_word(int(Game.chapters.back()))], 9))
	elif w.is_empty():
		_close()   # something stopped it (the toast says what)
		return
	else:
		_side.add_child(_text("It is %s (quality %d)." % [Economy.quality_word(int(w["quality"])), int(w["quality"])], 9))
		if w.get("how", {}).get("broke_through", false):
			_side.add_child(_text("Something happened on this one. You couldn't say what, and you couldn't do it again.", 8, UiKit.GOLD))
	for y in why:
		_side.add_child(_text(String(y), 8, UiKit.DIM))
	var bare: bool = kind == "painting" and _painter != null and _painter.vigour < Making.POORLY
	if bare:
		_side.add_child(_text("Bare canvas shows where you ran out of strength.", 8, UiKit.DIM))
	# Day 250: and what it would have been. That's the whole lesson, and nobody has to say it twice.
	var cost: Dictionary = Making.what_it_cost(needs, mult, int(w["quality"]) if not w.is_empty() else 0)
	if not cost.is_empty():
		var word := Economy.quality_word(int(cost["quality"]))
		_side.add_child(_text("%s. %s, it would have been %s (quality %d)." % [cost["why"], cost["cure"], word if word != Economy.quality_word(int(w["quality"])) else "better", int(cost["quality"])], 10, Color(1.0, 0.72, 0.5)))
		if kind == "painting" and _painter != null and view != null:
			_beside(String(cost["cure"]))
	if kind == "song":
		_side.add_child(UiKit.button("Hear it", func(): Audio.play_tune(plan["lines"], String(plan["risk"]), Game.era_id), 9))
	var b := UiKit.button("Put it with the others" if kind != "chapter" else "On to the next", _close, 9)
	_side.add_child(b)
	b.grab_focus.call_deferred()


## The picture you painted, and the one you'd have painted, side by side.
func _beside(cure: String) -> void:
	var other := Painter.new()
	other.begin(view, String(plan["manner"]), {"seed": _seed, "vigour": 0.96, "horizon": _horizon,
		"focus": Sitters.FACE if ["sitter", "self"].has(String(plan["subject"])) else Rect2i()})
	other.work()
	UiKit.clear(_left)
	var hold := VBoxContainer.new()
	hold.custom_minimum_size = FRAME
	hold.alignment = BoxContainer.ALIGNMENT_CENTER
	hold.add_theme_constant_override("separation", 3)
	_left.add_child(hold)
	for x in [[canvas, "This one"], [other.canvas, cure]]:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 8)
		hold.add_child(row)
		var gilt := PanelContainer.new()
		gilt.add_theme_stylebox_override("panel", _gilt())
		row.add_child(gilt)
		var p := TextureRect.new()
		p.texture = ImageTexture.create_from_image(x[0])
		p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gilt.add_child(p)
		var l := UiKit.wrap_label(String(x[1]), 10, 104)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(l)


# --- words -----------------------------------------------------------------------------------------------------------

func _begin_words() -> void:
	var sheet := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = PAPER
	st.set_content_margin_all(14)
	st.set_corner_radius_all(1)
	sheet.add_theme_stylebox_override("panel", st)
	sheet.custom_minimum_size = FRAME
	_left.add_child(sheet)
	_page = VBoxContainer.new()
	_page.add_theme_constant_override("separation", 5)
	sheet.add_child(_page)
	_under = UiKit.label("%s, %s" % [Making.place_name(String(plan["at"])), Making.clock(Game.minute)], 7, UiKit.DIM)
	_left.add_child(_under)
	_side.add_child(UiKit.label(String(action.get("label", "")).trim_prefix("★ "), 11, UiKit.GOLD))
	_entries = []
	_chosen = []
	_line_buttons = []
	if kind == "manuscript":
		_side.add_child(_text("Eight chapters on the floor. These are the lines they open with.", 8))
	else:
		_side.add_child(_text("From your notebook, three lines. What you've heard is worth more than what you make up about the weather.", 8))
		_entries = Notebook.pages(String(plan["at"]), String(Making.state()["id"])).slice(0, 12)
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(SIDE, 116)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		_side.add_child(scroll)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 2)
		scroll.add_child(list)
		for i in _entries.size():
			var e: Dictionary = _entries[i]
			var k: int = i
			var b := UiKit.button("", func(): _toggle(k), 7)
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(SIDE - 14, 0)
			b.tooltip_text = "%s · %s" % [e.get("who", "") if e.get("who", "") != "" else "your own", Notebook.theme_name(String(e["theme"]))]
			list.add_child(b)
			_line_buttons.append(b)
		for i in mini(3, _entries.size()):
			_chosen.append(i)
	_risk_buttons("sings" if kind == "song" else "writes")
	_refresh_lines()


func _toggle(i: int) -> void:
	if _chosen.has(i):
		_chosen.erase(i)
	else:
		_chosen.append(i)
		if _chosen.size() > 3:
			_chosen.pop_front()   # a fourth line pushes out the first
	_refresh_lines()


func _refresh_lines() -> void:
	for i in _line_buttons.size():
		var e: Dictionary = _entries[i]
		var at := _chosen.find(i)
		var mark: String = "%d  " % (at + 1) if at >= 0 else "    "
		var from: String = " (%s)" % e["who"] if String(e.get("who", "")) != "" else ""
		_line_buttons[i].text = "%s“%s”%s" % [mark, e["t"], from]
		_line_buttons[i].add_theme_color_override("font_color", UiKit.GOLD if at >= 0 else (UiKit.INK if String(e["kind"]) != "seen" else UiKit.DIM))
	if kind == "manuscript":
		plan["lines"] = Making.novel_lines()
	else:
		plan["lines"] = _chosen.map(func(i): return Notebook.as_line(_entries[i]))
	for r in ["safe", "own", "all"]:
		var b: Node = _side.find_child("risk_" + r, true, false)
		if b is Button:
			(b as Button).disabled = _chosen.size() < 3 and kind != "manuscript"
	_write_page("own")


## The page, set out the way it would be if you went about it like this.
func _write_page(form: String) -> void:
	if _page == null or not is_instance_valid(_page):
		return
	UiKit.clear(_page)
	var lines: Array = plan.get("lines", [])
	var head := {"song": "A song", "chapter": "Chapter %d" % (Game.chapters.size() + 1), "manuscript": "The novel", "story": "A story"}
	if head.has(kind):
		_page.add_child(_ink(String(head[kind]), 9, true))
	for s in Notebook.set_out(lines, form):
		_page.add_child(_ink(String(s), 10 if kind != "manuscript" else 8, false))
	if kind == "song" and lines.size() == 3:
		var stave := Stave.new()
		stave.notes = Tunes.notes(lines, form)
		_page.add_child(stave)
	if lines.size() < 3 and kind != "manuscript":
		_page.add_child(_ink("…", 10, false))


func _ink(s: String, size: int, title: bool) -> Label:
	var l := UiKit.wrap_label(s, size, FRAME.x - 32)
	l.add_theme_color_override("font_color", PEN if not title else Color(0.45, 0.22, 0.16))
	return l


## The tune on five lines.
class Stave extends Control:
	var notes: Array = []

	func _init() -> void:
		custom_minimum_size = Vector2(290, 46)

	func _draw() -> void:
		for i in 5:
			draw_line(Vector2(0, 12 + i * 5), Vector2(size.x, 12 + i * 5), Color(0.45, 0.4, 0.36), 1.0)
		var beats := 1.0
		if not notes.is_empty():
			beats = float(notes[-1][0]) + float(notes[-1][1])
		for n in notes:
			var p := Vector2(8 + float(n[0]) / beats * (size.x - 18), 32 - int(n[2]) * 2.5)
			draw_circle(p, 2.4, Color(0.17, 0.13, 0.12))
			draw_line(p + Vector2(2, 0), p + Vector2(2, -10), Color(0.17, 0.13, 0.12), 1.0)


# --- keys ---------------------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not event.is_action_pressed("ui_close"):
		return
	get_viewport().set_input_as_handled()
	match phase:
		"paint": _finish_painting()
		"title": pass   # it needs a name
		_: _close()
