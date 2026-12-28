extends RefCounted
## How to play (day 77): short sections from data/help.json, with {placeholders} filled in from
## the current key bindings so the manual never disagrees with the Controls page.

const Keybinds = preload("res://scripts/systems/keybinds.gd")


static func fill(text: String) -> String:
	return text.format({
		"move": "%s%s%s%s or the arrows" % [Keybinds.label("move_up"), Keybinds.label("move_left"), Keybinds.label("move_down"), Keybinds.label("move_right")],
		"interact": Keybinds.label("interact"), "journal": Keybinds.label("journal"), "how": "H, or X on a pad",
		"settings": "Esc", "save": "F5", "load": "F9"})


static func text() -> String:
	var parts := PackedStringArray()
	for s in Data.help:
		parts.append("[b][color=#dcae5c]%s[/color][/b]\n%s" % [s["title"], fill(s["text"])])
	return "\n\n".join(parts)
