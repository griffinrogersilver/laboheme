extends "res://scripts/ui/modal.gd"
## Queued narrative cards: plot beats, promotions, random events.

var _queue: Array = []
var _title: Label
var _text: Label


func _panel_size() -> Vector2:
	return Vector2(380, 120)


func _ready() -> void:
	dim_alpha = 0.6
	super._ready()
	_title = UiKit.label("", 12, UiKit.GOLD)
	body.add_child(_title)
	_text = UiKit.wrap_label("", 9, 364)
	body.add_child(_text)
	body.add_child(UiKit.button("Continue", _next))
	Events.story_card.connect(push)


func push(title: String, text: String) -> void:
	_queue.append([title, text])
	if not is_open:
		_show_next()


func _show_next() -> void:
	if _queue.is_empty():
		close_modal()
		return
	var item: Array = _queue.pop_front()
	_title.text = item[0]
	_text.text = item[1]
	open_modal()


func _next() -> void:
	_show_next()


func _unhandled_input(event: InputEvent) -> void:
	if is_open and (event.is_action_pressed("ui_close") or event.is_action_pressed("interact")):
		_next()
		get_viewport().set_input_as_handled()
