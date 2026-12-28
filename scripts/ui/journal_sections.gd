extends RefCounted
## Journal sections (decoupling pass). Systems contribute their own rows to the journal instead of the journal
## knowing about each of them. A section is any script with `static func journal_section() -> String`,
## returning "" when it has nothing to say. To add one, write that function and list the script here under the
## page it belongs to (day 250), with the name its row has.

const PAGES := {
	"goals": [[preload("res://scripts/systems/calendar.gd"), "Coming up"]],
	"people": [[preload("res://scripts/systems/life_threads.gd"), "Those close to you"], [preload("res://scripts/systems/apprentice.gd"), "Your apprentice"]],
	"work": [[preload("res://scripts/systems/commissions.gd"), "Commissions"], [preload("res://scripts/systems/exhibitions.gd"), "Exhibitions"], [preload("res://scripts/systems/bargain.gd"), "Your best, so far"]],
	"calling": [[preload("res://scripts/systems/careers.gd"), ""]],
	"memories": [[preload("res://scripts/systems/card_game.gd"), "Cards"]],
}


## The rows a page gets from the systems that have something to say.
static func entries(page: String) -> Array:
	var out: Array = []
	for s in PAGES.get(page, []):
		var t: String = s[0].journal_section()
		if t == "":
			continue
		var body := t
		if t.begins_with("[b]") and t.contains("[/b]"):   # its old heading; the row has a name now
			body = t.substr(t.find("[/b]") + 4)
		var lines := Array(body.split("\n")).map(func(l): return String(l).strip_edges()).filter(func(l): return l != "")
		out.append({"id": String(s[1]).to_snake_case().validate_node_name(), "title": String(s[1]), "note": "",
			"blocks": func() -> Array: return lines.map(func(l): return ["bb", l])})
	return out
