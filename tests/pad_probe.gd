extends Node
## Android MVP debugging: loads the real main scene, presses A on the pad (and Enter) the way the
## emulator test does, and prints what happened. Run with the Test trigger plugin.

func _ready() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(2.0).timeout
	var fo := get_viewport().gui_get_focus_owner()
	print("PROBE focus before: ", fo.get("text") if fo != null else "none")
	var PR = load("res://scripts/systems/pad_replay.gd")
	PR.press("A")
	await get_tree().create_timer(1.0).timeout
	fo = get_viewport().gui_get_focus_owner()
	print("PROBE after pad A: focus=", fo.get("text") if fo != null else "none")
	var k := InputEventKey.new()
	k.keycode = KEY_ENTER
	k.physical_keycode = KEY_ENTER
	k.pressed = true
	Input.parse_input_event(k)
	await get_tree().process_frame
	k = k.duplicate()
	k.pressed = false
	Input.parse_input_event(k)
	await get_tree().create_timer(1.0).timeout
	fo = get_viewport().gui_get_focus_owner()
	print("PROBE after Enter: focus=", fo.get("text") if fo != null else "none")
	var ev := InputEventAction.new()
	ev.action = "ui_accept"
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	ev = ev.duplicate()
	ev.pressed = false
	Input.parse_input_event(ev)
	await get_tree().create_timer(1.0).timeout
	fo = get_viewport().gui_get_focus_owner()
	print("PROBE after ui_accept action: focus=", fo.get("text") if fo != null else "none")
	for a in ["ui_accept"]:
		print("PROBE ", a, " events: ", InputMap.action_get_events(a))
	var f := FileAccess.open("res://screenshots/probe_done.txt", FileAccess.WRITE)
	f.store_string("done")
	get_tree().quit()
