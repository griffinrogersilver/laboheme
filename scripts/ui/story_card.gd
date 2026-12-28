extends "res://scripts/ui/modal.gd"
## Queued narrative cards: plot beats, promotions, random events, and story choices.
## A choice card has one button per option and no Continue: the story waits for a decision.
const SkillGates = preload("res://scripts/systems/skill_gates.gd")

const Plots = preload("res://scripts/systems/plots.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const History = preload("res://scripts/systems/history.gd")

var _queue: Array = []
var _title: Label
var _text: Label
var _continue: Button
var _choices: VBoxContainer
var _choosing := false
var wait := false             # day 250: until the opening pages are read


func _panel_size() -> Vector2:
	return Vector2(480, 130)


func _ready() -> void:
	dim_alpha = 0.6
	super._ready()
	_title = UiKit.label("", 15, UiKit.GOLD)
	body.add_child(_title)
	_text = UiKit.wrap_label("", 12, 462)
	body.add_child(_text)
	_choices = VBoxContainer.new()
	body.add_child(_choices)
	_continue = UiKit.button("Continue", _next, 12)
	body.add_child(_continue)
	Events.story_card.connect(push)
	Events.story_choice.connect(push_choice)
	Events.history_card.connect(push_history)


func push(title: String, text: String) -> void:
	_queue.append([title, text])
	release()


func push_choice(plot_id: String, step_id: String) -> void:
	_queue.append(["__choice__", plot_id, step_id])
	release()


func push_history(card_id: String) -> void:
	_queue.append(["__history__", card_id])
	release()


## Shows what's waiting. Day 248: in a first life the stories wait until something has been made and
## something eaten (systems/first_steps.gd); main.gd calls this when it's their turn.
func release() -> void:
	if not wait and not is_open and not _queue.is_empty() and not FirstSteps.hides("stories"):
		_show_next()


func _show_next() -> void:
	UiKit.clear(_choices)
	_choosing = false
	if _queue.is_empty():
		close_modal()
		return
	var item: Array = _queue.pop_front()
	if item[0] == "__history__":
		var c := History.card(item[1])
		_title.text = History.heading(c)
		_text.text = c.get("text", "")
		var opts: Array = c.get("choices", [])
		for o in opts:
			var hid: String = item[1]
			var oid: String = o["id"]
			_choices.add_child(UiKit.button("➤ " + o.get("label", oid), func(): _choose_history(hid, oid), 11))
		_continue.visible = opts.is_empty()
		_choosing = not opts.is_empty()
		open_modal()
		return
	if item[0] == "__choice__":
		var step := Plots.current_step(item[1])
		if step.get("id", "") != item[2] or Game.has_flag(Plots.choice_flag(item[1], item[2])):
			_show_next()  # already decided (or the story moved on)
			return
		_title.text = "%s — %s" % [Data.plots[item[1]]["title"], step.get("title", "")]
		_text.text = Plots.text(step, "objective")
		for c in step.get("choices", []):
			var pid: String = item[1]
			var sid: String = item[2]
			var cid: String = c["id"]
			var req: Dictionary = SkillGates.choice_req(c)
			if req.is_empty():
				_choices.add_child(UiKit.button("➤ " + c.get("label", cid), func(): _choose(pid, sid, cid), 11))
			elif SkillGates.met(req):
				_choices.add_child(UiKit.button("➤ %s  [%s]" % [c.get("label", cid), SkillGates.text(req)], func(): _choose(pid, sid, cid), 11))
			else:   # day 182: shown but locked, so you can see what a better skill would open
				var b: Button = UiKit.button("🔒 %s  [needs %s]" % [c.get("label", cid), SkillGates.missing(req)], func(): pass, 11)
				b.disabled = true
				_choices.add_child(b)
		_continue.visible = false
		_choosing = true
	else:
		_title.text = item[0]
		_text.text = item[1]
		_continue.visible = true
	open_modal()


func _choose(pid: String, sid: String, cid: String) -> void:
	var outcome := Plots.choose(pid, sid, cid)
	if outcome != "":
		_queue.push_front(["Your choice", outcome])
	_show_next()


func _choose_history(card_id: String, choice_id: String) -> void:
	var outcome := History.choose(card_id, choice_id)
	if outcome != "":
		_queue.push_front([History.card(card_id).get("title", ""), outcome])
	_show_next()


func _next() -> void:
	_show_next()


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if _choosing:
		if event.is_action_pressed("ui_close") or event.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()  # a decision can't be skipped
		return
	if event.is_action_pressed("ui_close") or event.is_action_pressed("interact"):
		_next()
		get_viewport().set_input_as_handled()
