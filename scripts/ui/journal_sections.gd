extends RefCounted
## Journal sections (decoupling pass). Systems contribute their own block of text to the
## journal's Life tab instead of journal.gd knowing about each of them. A section is any script
## with `static func journal_section() -> String` returning "" when it has nothing to say.
## To add one, write that function and list the script here; order on the page follows the list.

## Shown right under the character's header.
const TOP := [
	preload("res://scripts/systems/calendar.gd"),
]
## Shown after skills and needs.
const BOTTOM := [
	preload("res://scripts/systems/life_threads.gd"),
	preload("res://scripts/systems/apprentice.gd"),
	preload("res://scripts/systems/commissions.gd"),
	preload("res://scripts/systems/exhibitions.gd"),
	preload("res://scripts/systems/careers.gd"),
	preload("res://scripts/systems/card_game.gd"),
	preload("res://scripts/systems/bargain.gd"),
]


static func render(list: Array) -> String:
	var parts := PackedStringArray()
	for s in list:
		var t: String = s.journal_section()
		if t != "":
			parts.append(t)
	return "\n\n".join(parts)
