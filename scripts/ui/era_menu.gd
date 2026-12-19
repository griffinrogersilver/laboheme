extends "res://scripts/ui/modal.gd"
## The great clock of the Café des Heures Perdues: choose an era to step into.


func _panel_size() -> Vector2:
	return Vector2(340, 160)


func open_menu() -> void:
	open_modal()
	UiKit.clear(body)
	body.add_child(UiKit.label("The Clock of Lost Hours", 12, UiKit.GOLD))
	body.add_child(UiKit.wrap_label("Ondine winds the great clock. Its hands spin backwards and forwards through the years. Where will you step out?", 8, 326))
	for id in Data.era_order:
		var e: Dictionary = Data.era(id)
		var eid: String = id
		var b := UiKit.button("%s — %s" % [e.get("name", id), e.get("tagline", "")], func(): _go(eid))
		b.disabled = id == Game.era_id
		body.add_child(b)
	body.add_child(UiKit.button("Stay here", close_modal))


func _go(id: String) -> void:
	close_modal()
	Game.travel_to_era(id)
