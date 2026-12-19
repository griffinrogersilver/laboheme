extends VBoxContainer
## Toasts (polish): short notices stacked in the lower right. A self-contained component:
## the HUD adds one and connects Events.toast to push(). Tune it here.

const UiKit = preload("res://scripts/ui/ui_kit.gd")

const MAX_VISIBLE := 4      # older notices drop off the top
const HOLD_SECONDS := 4.0   # how long a notice stays fully visible
const FADE_SECONDS := 1.0
const WIDTH := 236.0
const BACKING := Color(0.05, 0.04, 0.06, 0.55)   # faint box so text reads over the map


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 2)


func push(text: String) -> void:
	var box := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = BACKING
	style.set_content_margin_all(2)
	style.set_corner_radius_all(2)
	box.add_theme_stylebox_override("panel", style)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UiKit.wrap_label(text, 7, WIDTH - 4.0)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 3)
	box.add_child(l)
	add_child(box)
	while get_child_count() > MAX_VISIBLE:
		var old := get_child(0)
		remove_child(old)
		old.queue_free()
	var tw := box.create_tween()
	tw.tween_interval(HOLD_SECONDS)
	tw.tween_property(box, "modulate:a", 0.0, FADE_SECONDS)
	tw.tween_callback(box.queue_free)
