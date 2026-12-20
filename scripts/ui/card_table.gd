extends "res://scripts/ui/modal.gd"
## Day 106: the café table for Le Jeu des Bohèmes. Ante, look at your card, fold / call /
## raise, reveal; ties go to a bataille. After each hand, the artists on the cards tell you who
## they were and what their career's life is like. Rules live in card_game.gd; this file only
## shows them and passes your choices on.

const CardGame = preload("res://scripts/systems/card_game.gd")
const CardView = preload("res://scripts/ui/card_view.gd")

enum Phase { IDLE, BETTING, DONE }

var phase := Phase.IDLE
var _rng := RandomNumberGenerator.new()
var _deck: Array = []
var _mine: Dictionary = {}
var _theirs: Dictionary = {}
var _stake := 0          # what each side has in the pot
var _my_view
var _their_view
var _status: Label
var _pot: Label
var _lesson: Label
var _buttons: HBoxContainer


func _panel_size() -> Vector2:
	return Vector2(420, 300)


func _ready() -> void:
	dim_alpha = 0.6
	super._ready()
	_rng.randomize()
	Events.card_table_requested.connect(open_table)


func open_table() -> void:
	UiKit.clear(body)
	var title := UiKit.label("%s — %s" % [CardGame.cfg().get("name", "Cards"), Data.location_name("cafe", Game.era_id)], 11, UiKit.GOLD)
	body.add_child(title)
	body.add_child(UiKit.wrap_label(CardGame.cfg().get("intro", ""), 6, 404))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	body.add_child(row)
	var left := VBoxContainer.new()
	left.add_child(UiKit.label("The house", 7, UiKit.DIM))
	_their_view = CardView.new()
	left.add_child(_their_view)
	row.add_child(left)
	var mid := VBoxContainer.new()
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	_pot = UiKit.label("", 9, UiKit.GOLD)
	mid.add_child(_pot)
	_status = UiKit.wrap_label("", 8, 170)
	mid.add_child(_status)
	row.add_child(mid)
	var right := VBoxContainer.new()
	right.add_child(UiKit.label("You", 7, UiKit.DIM))
	_my_view = CardView.new()
	right.add_child(_my_view)
	row.add_child(right)
	_buttons = HBoxContainer.new()
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_child(_buttons)
	_lesson = UiKit.wrap_label("", 7, 404)
	body.add_child(_lesson)
	phase = Phase.IDLE
	_their_view.show_card({}, false)
	_my_view.show_card({}, false)
	_pot.text = "Ante %d ₣" % CardGame.ante()
	_status.text = "You have %d ₣." % int(Game.money)
	_show_buttons()
	open_modal()


func _draw_card() -> Dictionary:
	if _deck.size() < 6:
		_deck = CardGame.shuffled(_rng)
	return _deck.pop_back()


func _show_buttons() -> void:
	UiKit.clear(_buttons)
	var a := CardGame.ante()
	match phase:
		Phase.IDLE, Phase.DONE:
			var deal := UiKit.button("Deal (%d ₣)" % a, deal)
			deal.disabled = Game.money < a
			_buttons.add_child(deal)
			_buttons.add_child(UiKit.button("Leave the table", close_modal))
		Phase.BETTING:
			_buttons.add_child(UiKit.button("Fold", fold))
			_buttons.add_child(UiKit.button("Call", call_hand))
			for k in range(1, int(CardGame.rules().get("max_raise_antes", 3)) + 1):
				var r := a * k
				var b := UiKit.button("Raise %d ₣" % r, raise.bind(r))
				b.disabled = Game.money < a + r
				_buttons.add_child(b)
	_focus_first.call_deferred()


func deal() -> void:
	if Game.money < CardGame.ante():
		return
	_stake = CardGame.ante()
	_mine = _draw_card()
	_theirs = _draw_card()
	_my_view.show_card(_mine, true)
	_their_view.show_card(_theirs, false)
	_lesson.text = ""
	_pot.text = "Pot %d ₣" % (_stake * 2)
	_status.text = "You hold the %s%s." % [CardGame.label(_mine), _bonus_note(_mine)]
	phase = Phase.BETTING
	_show_buttons()


## "(counts as 8: your own art)" when the home-suit bonus applies.
func _bonus_note(c: Dictionary) -> String:
	var v := CardGame.value(c, Game.career_id)
	return " (counts as %d: your own art)" % v if v != int(c["value"]) else ""


func fold() -> void:
	_their_view.show_card(_theirs, true)
	_finish(-_stake, false, "You fold. The house takes the ante.")


func call_hand() -> void:
	_reveal()


func raise(amount: int) -> void:
	if CardGame.dealer_calls(_theirs, _rng):
		_stake += amount
		_pot.text = "Pot %d ₣" % (_stake * 2)
		_reveal("The house calls your raise. ")
	else:
		_their_view.show_card(_theirs, true)
		_finish(CardGame.ante(), true, "The house folds rather than call. You take the ante.")


func _reveal(prefix: String = "") -> void:
	var batailles := 0
	var text := prefix
	while true:
		_their_view.show_card(_theirs, true)
		_my_view.show_card(_mine, true)
		var r := CardGame.compare(_mine, _theirs)
		if r > 0:
			_finish(_stake, true, text + "Your %s beats the %s." % [CardGame.label(_mine), CardGame.label(_theirs)])
			return
		if r < 0:
			_finish(-_stake, false, text + "The house's %s beats your %s." % [CardGame.label(_theirs), CardGame.label(_mine)])
			return
		batailles += 1
		CardGame.meet(_mine)
		CardGame.meet(_theirs)
		if batailles > int(CardGame.rules().get("max_batailles", 3)):
			_finish(0, false, text + "Bataille after bataille — you split the pot.")
			return
		text += "Bataille! "
		_mine = _draw_card()
		_theirs = _draw_card()


func _finish(net: int, won: bool, message: String) -> void:
	CardGame.settle(net, won)
	var lessons := PackedStringArray()
	for c in [_mine, _theirs]:
		var p := CardGame.person(c)
		if p.is_empty():
			continue
		var fresh := CardGame.meet(c)
		lessons.append("%s%s (%s): %s\n%s" % ["New — " if fresh else "", p["name"], p.get("years", ""), p.get("bio", ""), CardGame.lesson(c)])
	if lessons.is_empty():
		lessons.append(CardGame.lesson(_mine))
	_lesson.text = "\n\n".join(lessons)
	_status.text = "%s %s" % [message, ("+%d ₣" % net) if net > 0 else (("%d ₣" % net) if net < 0 else "")]
	_pot.text = "You have %d ₣" % int(Game.money)
	phase = Phase.DONE
	_show_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_close"):
		if phase == Phase.BETTING:
			fold()
		else:
			close_modal()
		get_viewport().set_input_as_handled()
