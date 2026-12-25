extends "res://scripts/ui/modal.gd"
## The carnet: character sheet, skills, career, works, stories and diary.

const Leveling = preload("res://scripts/systems/leveling.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Plots = preload("res://scripts/systems/plots.gd")
const Schedules = preload("res://scripts/systems/schedules.gd")
const Relationships = preload("res://scripts/systems/relationships.gd")
const Memoirs = preload("res://scripts/systems/memoirs.gd")
const Exhibitions = preload("res://scripts/systems/exhibitions.gd")
const JournalSections = preload("res://scripts/ui/journal_sections.gd")
const SkillBook = preload("res://scripts/systems/skill_book.gd")
const Letters = preload("res://scripts/systems/letters.gd")
const Keepsakes = preload("res://scripts/systems/keepsakes.gd")
const Favours = preload("res://scripts/systems/favours.gd")
const Timelines = preload("res://scripts/systems/timelines.gd")
const Overheard = preload("res://scripts/systems/overheard.gd")
const Routines = preload("res://scripts/systems/routines.gd")
const Demons = preload("res://scripts/systems/demons.gd")
const WorksWall = preload("res://scripts/ui/works_wall.gd")

var _text: RichTextLabel
var _tab := "life"


func _panel_size() -> Vector2:
	return Vector2(560, 300)


func open_journal() -> void:
	Game.bump("read_journal")
	open_modal()
	_build()


func _build() -> void:
	UiKit.clear(body)
	var tabs := HBoxContainer.new()
	body.add_child(tabs)
	for t in [["life", "Life"], ["skills", "Skills"], ["stories", "Stories"], ["works", "Works"], ["people", "People"], ["memoirs", "Memoirs"], ["letters", "Letters"], ["diary", "Diary"]]:
		var key: String = t[0]
		var b := UiKit.button(t[1], func(): _switch(key))
		b.disabled = key == _tab
		tabs.add_child(b)
	tabs.add_child(UiKit.button("Save (F5)", func(): Game.save_game()))
	tabs.add_child(UiKit.button("Close", close_modal))
	if _tab == "works":   # day 240: a wall, not a list
		var wall := WorksWall.new()
		body.add_child(wall)
		wall.show_wall(work_advice)
		body.add_child(UiKit.label("Sold so far: %d works · Earned %d ₣" % [Game.count("sell_any"), Game.count("earned")], 7, UiKit.DIM))
		return
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.custom_minimum_size = Vector2(548, 270)
	_text.add_theme_font_size_override("normal_font_size", 8)
	_text.add_theme_font_size_override("bold_font_size", 9)
	body.add_child(_text)
	_text.text = _content()
	# Decisions still waiting in a story can be made from here (e.g. after loading a save).
	if _tab == "stories":
		for pending in Plots.pending_choices():
			var pid: String = pending[0]
			var sid: String = pending[1]["id"]
			body.add_child(UiKit.button("Decide: %s — %s" % [Data.plots[pid]["title"], pending[1].get("title", "")],
				func(): _decide(pid, sid)))


func _decide(pid: String, sid: String) -> void:
	close_modal()
	Events.story_choice.emit(pid, sid)


func _switch(key: String) -> void:
	_tab = key
	_build()


func _content() -> String:
	match _tab:
		"skills":   # day 190: the Skill book
			return SkillBook.text()
		"stories":
			return _stories()
		"works":
			return _works()
		"people":
			return _people()
		"memoirs":
			return Memoirs.journal_text()
		"letters":
			return letters_text()
		"diary":
			return diary_text()
	return _life()


func _life() -> String:
	var s := "[b][color=#dcae5c]%s[/color][/b] — %s, %s\n" % [Game.display_name, Careers.title(), Careers.display_name()]
	s += "%s · Day %d · %s\n" % [Data.era(Game.era_id).get("name", ""), Game.day, Game.clock_text()]
	s += "Climate: %s\n" % Data.era(Game.era_id).get("climate_note", "")
	s += "Bohemian level %d · Reputation %d (%s)\n" % [Leveling.bohemian_level(), int(Game.reputation), Leveling.reputation_title()]
	s += "Money ₣ %s · Lodging: %s (rent %s ₣/week)\n\n" % [Economy.fmt(Game.money), Economy.home_name(), Economy.fmt(Economy.weekly_rent())]
	var top := JournalSections.render(JournalSections.TOP)
	if top != "":
		s += top + "\n\n"
	var ranks: Array = Data.career(Game.career_id).get("ranks", [])
	s += "[b]Career[/b]  rank %d/%d  %d%% to next rank\n" % [Game.career_rank, ranks.size(), int(Careers.rank_progress() * 100)]
	if Game.career_rank < ranks.size():
		s += "Next: %s\n" % ranks[Game.career_rank].get("title", "")
	s += "\n[b]Skills[/b]\n"
	for k in Game.SKILL_KEYS:
		var xp := int(Game.skills_xp.get(k, 0))
		var lvl := Leveling.level_for_xp(xp)
		var bar := "■".repeat(lvl) + "□".repeat(10 - lvl)
		s += "%-12s %s  L%d  (%d%%)\n" % [Data.skills.get(k, {}).get("name", k), bar, lvl, int(Leveling.progress(xp) * 100)]
	s += "\n[b]Needs[/b]  "
	for k in Game.NEED_KEYS:
		s += "%s %d  " % [k.capitalize(), int(Game.needs[k])]
	var bottom := JournalSections.render(JournalSections.BOTTOM)
	if bottom != "":
		s += "\n\n" + bottom
	s += "\n\n" + life_in_numbers()
	return s


## Day 74: lifetime totals, only the lines that have something in them.
static func life_in_numbers() -> String:
	var rows := [
		["work made", "works made", Game.count("create_any")], ["work sold", "works sold", Game.count("sell_any")],
		["franc earned", "francs earned", Game.count("earned")], ["masterwork", "masterworks", Game.count("masterwork")],
		["exhibition entered", "exhibitions entered", Game.count("exhibit_enter") + Game.count("loan")],
		["acceptance by a jury", "acceptances by a jury", Game.count("exhibit_accepted")], ["medal", "medals", Game.count("exhibit_medal")],
		["rival outshone", "rivals outshone", Game.count("beat_rival")], ["commission delivered", "commissions delivered", Game.count("commission_done")],
		["apprentice graduated", "apprentices graduated", Game.count("apprentice_graduated")], ["trip through the clock", "trips through the clock", Game.count("travel")],
		["memoir page", "memoir pages", Game.memoirs.size()],
	]
	var parts := PackedStringArray()
	for r in rows:
		var n := int(r[2])
		if n > 0:
			parts.append("%d %s" % [n, r[0] if n == 1 else r[1]])
	return "[b]Life in numbers[/b]  day %d\n%s" % [Game.day, " · ".join(parts) if not parts.is_empty() else "Nothing yet: every life starts somewhere."]


## The totals alone, on one line ("" if there are none), for the Past lives list (day 76).
static func numbers_line() -> String:
	var t := life_in_numbers()
	var body := t.substr(t.find("\n") + 1)
	return "" if body.begins_with("Nothing yet") else body


func _stories() -> String:
	var s := ""
	for pid in Game.plot_state:
		var p: Dictionary = Data.plots[pid]
		var st: Dictionary = Game.plot_state[pid]
		var steps: Array = p.get("steps", [])
		s += "[b][color=#dcae5c]%s[/color][/b]  (%d/%d)\n" % [p["title"], mini(int(st["step"]), steps.size()), steps.size()]
		s += "[i]%s[/i]\n" % p.get("summary", "")
		for i in steps.size():
			if i < int(st["step"]):
				s += "  ✓ %s\n" % steps[i].get("title", "")
		var step := Plots.current_step(pid)
		if not step.is_empty():
			s += "  ➤ [b]%s[/b] — %s\n" % [step.get("title", ""), Plots.text(step, "objective")]
			for c in step.get("conditions", []):
				s += "      %s\n" % Plots.cond_progress(pid, c)
		elif st.get("done", false):
			s += "  [color=#9c9]Story complete.[/color]\n"
		s += "\n"
	return s + Timelines.text() + "\n" + places_text()   # day 213: the real life; day 225: your places


## Day 225: the places you know best, by how often you've been.
static func places_text() -> String:
	var counts := []
	for k in Game.counters:
		var key := String(k)
		if key.begins_with("visit:") and Data.locations.has(key.substr(6)):
			counts.append([key.substr(6), Game.count(key)])
	if counts.is_empty():
		return ""
	counts.sort_custom(func(a, b): return int(a[1]) > int(b[1]))
	var s := "[b][color=#dcae5c]Your places[/color][/b]\n"
	for c in counts.slice(0, 8):
		var reg := " · a regular" if Game.has_flag("regular:%s:%s" % [Game.era_id, c[0]]) else ""
		s += "  %s — %d visit%s%s\n" % [Data.location_name(String(c[0]), Game.era_id), int(c[1]), "" if int(c[1]) == 1 else "s", reg]
	return s


func _works() -> String:
	var s := "[b]Unsold works[/b]\n"
	if Game.works.is_empty():
		s += "  (none)\n"
	for w in Game.works:
		s += "  “%s” — %s, quality %d, worth ~%s ₣ (%s)\n" % [w["title"], w["type"], int(w["quality"]), Economy.fmt(w["value"]), w["era"]]
		s += "      [color=#9a8a70]%s[/color]\n" % work_advice(w)
	var paid := 0.0
	for c in Game.collection:
		paid += float(c.get("bought", 0.0))
	s += "\n[b]Collection[/b]  value %s ₣ (paid %s ₣)\n" % [Economy.fmt(Economy.collection_value()), Economy.fmt(paid)]
	if Game.collection.is_empty():
		s += "  (none)\n"
	for c in Game.collection:
		s += "  %s — “%s”: %s ₣ (paid %s)%s\n" % [c["artist"], c["title"], Economy.fmt(c["value"]), Economy.fmt(c["bought"]), "  ★ discovered" if c.get("discovered", false) else ""]
	s += "\nSold so far: %d works · Earned %d ₣" % [Game.count("sell_any"), Game.count("earned")]
	return s


## Day 58: one line of advice per unsold work: the best buyer today, and any open show or
## commission it qualifies for.
static func work_advice(w: Dictionary) -> String:
	var parts := PackedStringArray()
	var best: Array = Economy.best_buyer(w)
	if best[0] != "":
		var place: String = Data.locations[best[0]].get("name", best[0])
		if place.begins_with("The "):
			place = place.substr(4)
		parts.append("best sold at the %s today, ~%s ₣" % [place.to_lower(), Economy.fmt(float(best[1]))])
	else:
		parts.append("nobody buys this kind of work")
	for e in Exhibitions.in_era():
		if Exhibitions.window_open(e) and not Exhibitions.entered(e) and e["accepts"].has(w["type"]):
			parts.append("could go to %s" % e["name"])
	for c in Game.commissions:
		if c["type"] == w["type"] and int(w["quality"]) >= int(c["min_q"]):
			parts.append("meets %s's commission" % Data.npcs.get(c["npc"], {}).get("name", c["npc"]))
	return "; ".join(parts)


func _people() -> String:
	var s := "[b]People you know[/b]\n"
	var ids := Game.relationships.keys()
	ids.sort_custom(func(a, b): return Game.relationship(a) > Game.relationship(b))
	for id in ids:
		var n: Dictionary = Data.npcs.get(id, {})
		var star := "★ " if n.get("historical", false) else ""
		s += "  %s%s — %s · friendship %d\n" % [star, n.get("name", id), n.get("role", ""), Game.relationship(id)]
		if Game.partner == id:
			s += "      ♥ your partner — your muse while you make time for each other\n"
		elif Relationships.romance(id) > 0:
			s += "      ♥ romance %d\n" % Relationships.romance(id)
		if Relationships.rivalry(id) > 0:
			s += "      ⚔ rivalry %d — it sharpens your work%s\n" % [Relationships.rivalry(id), ("  " + "★".repeat(mini(5, Exhibitions.fame(id))) + " famous") if Exhibitions.fame(id) > 0 else ""]
		var met := met_text(id)
		if met != "":
			s += "      %s\n" % met
		var now := Schedules.location_at(n, Game.minute / 60)
		var where := "asleep" if now == "off" else Data.location_name(now, Game.era_id)
		s += "      now: %s · routine: %s\n" % [where, Schedules.describe(n)]
	if ids.is_empty():
		s += "  Nobody yet. Walk up to someone and press E.\n"
	return s


## Day 224: the diary, newest day first, each day under its own heading.
static func diary_text() -> String:
	var s := "[b]Diary[/b]\n"
	var days := {}
	var order := []
	for l in Game.log_lines:
		var line := String(l)
		var d := -1
		if line.begins_with("Day ") and line.contains(" — "):
			d = int(line.get_slice(" ", 1))
			line = line.substr(line.find(" — ") + 3)
		if not days.has(d):
			days[d] = []
			order.append(d)
		days[d].append(line)
	order.reverse()
	var per := int(Data.weather.get("days_per_season", 14))
	for d in order:
		if int(d) >= 1:
			var wd: String = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"][(int(d) - 1) % 7]
			var season: String = ["Spring", "Summer", "Autumn", "Winter"][int((int(d) - 1) / per) % 4]
			s += "\n[color=#dcae5c]Day %d · %s · %s[/color]\n" % [d, wd, season]
		for line in days[d]:
			s += "  %s\n" % line
	if Game.log_lines.is_empty():
		s += "Nothing written yet.\n"
	return s


## Day 221: "first met in 1887, on day 12, on the Seine".
static func met_text(id: String) -> String:
	for f in Game.flags:
		var parts := String(f).split(":")
		if parts.size() == 5 and parts[0] == "met" and parts[1] == id:
			var place := String(Data.scenes.get(parts[4], {}).get("name", parts[4]))
			return "first met in %s, on day %s (%s)" % [parts[2], parts[3], place]
	return ""


## Day 211: the letters you've had, your habits, and the demons you've faced.
static func letters_text() -> String:
	var s := "[b]Letters[/b]\n"
	var any := false
	for l in Letters.mine():   # this life's letters, or this chapter's
		if Game.has_flag("letter_read:" + String(l["id"])):
			s += "[color=#dcae5c]%s[/color] — %s\n\n" % [l["from"], l["text"]]
			any = true
	if not any:
		s += "No letters yet. The post comes every few days.\n\n"
	var fav: Array = Favours.journal_lines()
	if not fav.is_empty():
		s += "[b]Favours[/b]\n" + "\n".join(fav) + "\n\n"
	var heard: Array = Overheard.heard()
	if not heard.is_empty():
		s += "[b]Overheard[/b]\n" + ", ".join(heard) + ".\n\n"
	var keeps := Keepsakes.kept()
	if not Keepsakes.mine().is_empty():
		s += "[b]Keepsakes[/b]\n"
		for k in keeps:
			s += "[color=#dcae5c]%s[/color] — %s\n" % [k["name"], k["text"]]
		if keeps.is_empty():
			s += "Nothing yet. Things come your way as your story goes on.\n"
		s += "\n"
	s += "[b]Habits[/b]\n"
	var habits := 0
	for h in Routines.cfg().get("habits", []):
		if h.get("life", "") == Game.character_id:
			var n := Game.count("routine:" + String(h["id"]))
			s += "%s: %s\n" % [h["title"], ("%d days%s" % [n, " (yours now)" if n >= Routines.SETTLED_AT else ""]) if n > 0 else "not yet"]
			habits += 1
	if habits == 0:
		s += "None.\n"
	var d := Demons.mine()
	if not d.is_empty():
		s += "\n[b]%s[/b]\n" % d.get("name", "")
		var w := Demons.wins()
		s += ("Faced and beaten %d time%s.%s\n" % [w, "" if w == 1 else "s", " Kept at bay." if w >= Demons.AT_BAY else ""]) if w > 0 else "Not yet faced.\n"
	return s
