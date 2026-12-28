extends "res://scripts/ui/modal.gd"
## Menu shown when entering a location: generic actions, career actions, selling, travel.

const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const SkillGates = preload("res://scripts/systems/skill_gates.gd")
const Effects = preload("res://scripts/ui/effects.gd")
const EffectChips = preload("res://scripts/ui/effect_chips.gd")
const MakingScreen = preload("res://scripts/ui/making_screen.gd")
const PayInKind = preload("res://scripts/systems/pay_in_kind.gd")
const Thumbs = preload("res://scripts/ui/work_thumb.gd")
const ChairsStrip = preload("res://scripts/ui/chairs_strip.gd")
const Useful = preload("res://scripts/systems/useful.gd")
const Goals = preload("res://scripts/systems/goals.gd")
const Whereabouts = preload("res://scripts/systems/whereabouts.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
## Width of the icon column in front of each action (day 97).
const CHIPS_W := 80
const WIDE := 470.0
const LINE_H := 50.0          # what the one you're on does, in words (day 250)

signal travel_requested
signal making_requested(action: Dictionary)   # day 240: see making_screen.gd
signal picking_requested(action: Dictionary)   # day 242: an action that needs one of your works

var loc_id := ""
var _list: VBoxContainer
var _line: VBoxContainer       # day 250: the hint, and what it raises and lowers, for the row you're on


## The action list grows with its contents up to this height, then scrolls (polish).
const MAX_LIST_HEIGHT := 172.0


func _panel_size() -> Vector2:
	return Vector2(WIDE + 12, 60)


func open_location(id: String) -> void:
	loc_id = id
	_all = false
	Game.bump("visit:" + id)
	open_modal()
	rebuild()


func rebuild() -> void:
	UiKit.clear(body)
	var loc: Dictionary = Data.locations.get(loc_id, {})
	body.add_child(UiKit.label(Data.location_name(loc_id, Game.era_id), 14, UiKit.GOLD))
	var blurb: String = Data.era(Game.era_id).get("location_blurbs", {}).get(loc_id, loc.get("description", ""))
	var about := UiKit.wrap_label(blurb, 9, WIDE)
	about.add_theme_color_override("font_color", Color(0.82, 0.75, 0.66))
	body.add_child(about)
	if loc_id == "home" and Game.home_level > 0:
		_add_room_strip()
	if loc_id == "cafe":
		_add_cafe_wall()
	if loc_id == "your_table":   # day 243: who's there
		var chairs := ChairsStrip.new()
		chairs.setup()
		body.add_child(chairs)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(WIDE, MAX_LIST_HEIGHT)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var rows := _rows()
	var few := _few(rows)
	if few.is_empty() and not loc.get("buys", {}).is_empty() and FirstSteps.is_open("sell"):
		var parts := []
		for t in loc["buys"]:
			parts.append("%ss %s" % [t, Economy.demand_word(t)])
		body.add_child(UiKit.label("Demand today: " + ", ".join(PackedStringArray(parts)), 9, UiKit.DIM))
	body.add_child(scroll)
	if few.is_empty():
		var under := ""
		for r in rows:
			if r["head"] != under:
				under = r["head"]
				_list.add_child(UiKit.label(under, 10, UiKit.GOLD))
			_put(r)
	else:
		for r in few:
			_put(r)
		if _only_step:
			_list.add_child(UiKit.label(String(FirstSteps.cfg()["rest"]), 9, UiKit.DIM))
		elif rows.size() > few.size():
			_add_row([], "More", "%d" % (rows.size() - few.size()), "", _show_all, [["Everything else you can do here.", UiKit.INK]])
	_line = VBoxContainer.new()
	_line.custom_minimum_size = Vector2(WIDE, LINE_H)
	_line.add_theme_constant_override("separation", 1)
	body.add_child(_line)
	var leave := UiKit.button("Leave", close_modal, 11)
	leave.focus_entered.connect(func(): _explain([]))
	body.add_child(leave)
	_fit(scroll)


## Shrinks the list (and the panel) to what it holds, keeping the panel centred.
func _fit(scroll: ScrollContainer) -> void:
	var wanted := _list.get_combined_minimum_size().y
	scroll.custom_minimum_size.y = clampf(wanted, 16.0, MAX_LIST_HEIGHT)
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH


## Day 250: three choices, then "More" (systems/useful.gd says which). In a first life's first steps, only what
## the step is about.
var _all := false
var _only_step := false


func _show_all() -> void:
	_all = true
	_row = 0
	rebuild()
	for row in _list.get_children():      # the first one that wasn't there before
		for b in row.get_children():
			if b is Button and not b.disabled:
				b.grab_focus.call_deferred()
				return


## What to show of them: the few, or [] for the lot.
func _few(rows: Array) -> Array:
	_only_step = false
	var step: Array = rows.filter(func(r): return r.get("step", false) and r["blocker"] == "")
	if not step.is_empty():
		_only_step = true
		return rows.filter(func(r): return r.get("step", false))
	if _all or not Game.short_menus or rows.size() <= Useful.SHOW + 1:
		return []
	var order := rows.filter(func(r): return r["score"] > Useful.NEVER)
	if order.is_empty():
		return []
	for k in order.size():
		order[k]["at"] = k
	order.sort_custom(func(a, b): return a["score"] > b["score"] or a["score"] == b["score"] and a["at"] < b["at"])
	return order.slice(0, Useful.SHOW)


## Everything there is to do here, as rows: {head, fx, text, cost, blocker, cb, says, score}.
func _rows() -> Array:
	var out: Array = []
	var all: Array = Careers.actions_at(loc_id)
	var step: Array = FirstSteps.only(all)
	if step.size() == all.size():
		step = []
	all = all.filter(func(a): return a.get("urgent", false)) + all.filter(func(a): return not a.get("urgent", false))   # day 249: the rent comes first
	for a in all:
		if not SkillGates.unlock_visible(a):
			continue   # day 185: a skill unlock far above your level stays out of the menu
		out.append(_action_row(a, step.has(a)))
	if not FirstSteps.is_open("sell") and not Goals.wants_sale():
		return out + _people_rows()
	var for_sale: Array = Economy.sellable_here(loc_id)
	var best := -1.0
	for i in for_sale:
		best = maxf(best, Economy.sell_price(Game.works[i], loc_id))
	for i in for_sale:
		var w: Dictionary = Game.works[i]
		var idx: int = i
		var price := Economy.sell_price(w, loc_id)
		var u := Useful.of_sale(price) if is_equal_approx(price, best) else [0.0, ""]
		best = best if price < best else -1.0      # one of them stands for the rest
		out.append(_entry("Sell your work", [], ("Sell “%s”" if not _all else "“%s”") % w["title"], "%s ₣" % Economy.fmt(price), "", func(): _sell(idx),
			[["A %s, of quality %d. Once it's sold it's out in the world." % [w["type"], w["quality"]], UiKit.INK]], u))
	# Selling from a collection (patrons and dealers) at galleries.
	if Data.locations.get(loc_id, {}).get("buys_collection", false):
		for j in Game.collection.size():
			var c: Dictionary = Game.collection[j]
			if c.get("real", false):   # day 249: what was really hers isn't for sale
				continue
			var jdx: int = j
			out.append(_entry("Sell from your collection", [], "“%s”" % c["title"], "%s ₣" % Economy.fmt(c["value"]), "", func(): _sell_collection(jdx),
				[["By %s. You paid %s ₣ for it." % [c["artist"], Economy.fmt(c["bought"])], UiKit.INK]], [10.0 + (40.0 if float(c["value"]) > float(c["bought"]) else 0.0), ""]))
	return out + _people_rows()


## Whoever's in here, now that they don't all stand on the step.
func _people_rows() -> Array:
	return Whereabouts.inside_now(loc_id).map(func(id):
		var n: Dictionary = Data.npcs[id]
		return _entry("Who's here", [], "Talk to %s" % n["name"], "", "", _talk.bind(String(id)), [[String(n.get("role", "")) + ".", UiKit.INK]], Useful.of_person(String(id))))


func _action_row(a: Dictionary, step: bool) -> Dictionary:
	var fx := Effects.of(a)
	var says: Array = []
	var blocker := Careers.action_blocker(a)
	var cost := Careers.describe(a)
	var later := FirstSteps.shut(a)      # its day hasn't come
	if later != "":
		blocker = later
		cost = later
		says.append([later + ".", UiKit.GOLD])
	elif blocker != "":
		says.append(["Not now: %s." % (blocker.left(1).to_lower() + blocker.substr(1)).trim_suffix("."), Color(0.98, 0.62, 0.5)])
	if String(a.get("hint", "")) != "":
		says.append([String(a["hint"]), UiKit.INK])
	says.append_array(Effects.worded(fx))
	var r := _entry("", fx, ("★ " if a.has("career") else "") + String(a.get("label", a.get("id", "?"))), cost, blocker, func(): _do(a), says, Useful.of(a))
	r["step"] = step
	return r


static func _entry(head: String, fx: Array, text: String, cost: String, blocker: String, cb: Callable, says: Array, use: Array) -> Dictionary:
	if use[1] != "" and blocker == "":
		says = [[use[1], UiKit.GOLD]] + says
	return {"head": head, "fx": fx, "text": text, "cost": cost, "blocker": blocker, "cb": cb, "says": says, "score": float(use[0])}


func _put(r: Dictionary) -> void:
	_add_row(r["fx"], r["text"], r["cost"], r["blocker"], r["cb"], r["says"])


## One line of the list: what it raises and lowers in small drawings, its name, and what it costs.
func _add_row(fx: Array, text: String, cost: String, blocker: String, cb: Callable, says: Array) -> void:
	var b := UiKit.button(text, cb, 11)
	b.disabled = blocker != ""
	b.tooltip_text = "\n".join(PackedStringArray(says.filter(func(s): return s[1] is Color).map(func(s): return String(s[0])) + [Effects.summary(fx)])).strip_edges()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	b.focus_entered.connect(_explain.bind(says))
	b.mouse_entered.connect(_explain.bind(says))
	if cost != "":
		var c := UiKit.label(cost, 10, UiKit.GOLD if blocker == "" else UiKit.DIM)
		c.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		c.offset_left = -120
		c.offset_right = -7
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
	var chips := EffectChips.new()
	chips.set_effects(fx)
	chips.custom_minimum_size.x = CHIPS_W
	chips.max_shown = CHIPS_W / EffectChips.CELL
	var row := HBoxContainer.new()
	row.add_child(chips)
	row.add_child(b)
	_list.add_child(row)


func _talk(npc_id: String) -> void:
	close_modal()
	Events.dialogue_requested.emit(npc_id)


## Under the list: what the row you're on is for, and what those small drawings mean.
func _explain(says: Array) -> void:
	UiKit.clear(_line)
	var fx := HFlowContainer.new()
	fx.add_theme_constant_override("h_separation", 10)
	for s in says:
		if s[1] is Color:
			var l := UiKit.wrap_label(String(s[0]), 10, WIDE)
			l.add_theme_color_override("font_color", s[1])
			_line.add_child(l)
		else:
			fx.add_child(UiKit.label(String(s[0]), 10, EffectChips.UP if s[1] else EffectChips.DOWN.lightened(0.15)))
	_line.add_child(fx)


func _do(a: Dictionary) -> void:
	if a.get("special", "") == "travel":
		close_modal()
		travel_requested.emit()
		return
	if a.has("picks"):
		picking_requested.emit(a)
		return
	if MakingScreen.wanted(a):
		making_requested.emit(a)
		return
	Game.do_action(a)
	if is_open:
		rebuild()


func _sell(i: int) -> void:
	Economy.sell_work(i, loc_id)
	Game.check_progress()
	rebuild()


func _sell_collection(i: int) -> void:
	Economy.sell_from_collection(i)
	Game.check_progress()
	rebuild()


## A strip showing the furniture you own and how much room is left.
func _add_room_strip() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.add_child(UiKit.label("%s · furniture %d/%d" % [Economy.home_name(), Game.furniture.size(), Economy.furniture_slots()], 9, UiKit.GOLD))
	for fid in Game.furniture:
		var icon := TextureRect.new()
		icon.texture = Pixel.furniture_icon(fid)
		icon.custom_minimum_size = Vector2(24, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.tooltip_text = Data.furniture.get(fid, {}).get("name", fid)
		row.add_child(icon)
	body.add_child(row)


## Day 242: what you've paid for supper with hangs on the café's wall.
func _add_cafe_wall() -> void:
	var up: Array = PayInKind.on_the_wall()
	if up.is_empty():
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.add_child(UiKit.label("On the wall:", 9, UiKit.GOLD))
	for w in up.slice(maxi(0, up.size() - 6)):
		var th := Thumbs.new()
		th.setup(w)
		th.custom_minimum_size = Vector2(50, 38)
		th.focus_mode = Control.FOCUS_NONE
		row.add_child(th)
	body.add_child(row)
