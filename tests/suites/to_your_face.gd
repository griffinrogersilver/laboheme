extends RefCounted
## Day 249, after reading a month of eight more lives: people say to you what they say about you, a
## letter only comes from a mother who could have written it, and nobody asks you to supper in a quarrel.

const ToYou = preload("res://scripts/systems/to_you.gd")
const Table = preload("res://scripts/systems/table.gd")
const Invitations = preload("res://scripts/systems/invitations.gd")
const RandomEvents = preload("res://scripts/systems/random_events.gd")
const Birthdays = preload("res://scripts/systems/birthdays.gd")
const Favours = preload("res://scripts/systems/favours.gd")
const Threads = preload("res://scripts/systems/life_threads.gd")
const HUD = preload("res://scripts/ui/hud.gd")
const Verdict = preload("res://scripts/systems/verdict.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_to_your_face()
	_years_later()
	_names()
	_letters_from_home()
	_birthdays()
	_your_own()
	_places()
	_suppers()
	_quarrels()
	_not_before()
	_real_ones()
	_introductions()
	_bought()


func _to_your_face() -> void:
	Game.new_game("van_gogh")
	var six := "Vincent paints six canvases a week. I sell none of them. Yet."
	t.check(ToYou.said(six) == "You paint six canvases a week. I sell none of them. Yet.", "Theo says it to Vincent")
	Game.new_game("lautrec")
	t.check(ToYou.said(six) == six, "and about Vincent to Lautrec")
	Game.new_game("van_gogh")
	seed(7)
	for id in ["theo", "tanguy", "bernard", "agostina"]:
		Game.relationships[id] = 70
		for i in 25:
			t.check(not Game.talk_to(id).contains("Vincent "), "%s doesn't talk to Vincent about Vincent" % id)
	Game.relationships["theo"] = 70
	Table.seat("theo")
	for d in 30:
		Game.day = 3 + d
		Game.minute = 19 * 60
		t.check(not Table._sit().contains("Vincent paints"), "nor at the table (day %d)" % Game.day)
	Game.minute = 12 * 60


## What somebody tells a friend in 1925 hasn't got 1941 in it.
func _years_later() -> void:
	Game.new_game("colette")
	var early := " ".join(PackedStringArray(ToYou.lines_of("goudeket", true)))
	t.check(early != "" and not early.contains("1941") and not early.contains("Gestapo"), "Goudeket in 1925")
	Game.era_id = "1947"
	t.check(" ".join(PackedStringArray(ToYou.lines_of("goudeket", true))).contains("1941"), "and in 1947")
	Game.era_id = "1971"
	t.check(not " ".join(PackedStringArray(ToYou.lines_of("beauvoir", true))).contains("I'm writing a book about women"), "Beauvoir has finished it by 1971")
	Game.era_id = "1929"
	t.check(not " ".join(PackedStringArray(ToYou.lines_of("hemingway", true))).contains("Hadley's the best"), "Hemingway has a new wife by 1929")
	Game.era_id = "1925"
	t.check(ToYou.lines_of("nobody_at_all").is_empty(), "somebody who isn't there says nothing")


## You're told once when it's your birthday, and not that it's somebody else's who happens to be you.
func _your_own() -> void:
	var twice: Array = []
	var told := 0
	for life in Data.characters:
		if life == "custom":
			continue
		Game.new_game(life)
		for era in Data.eras:
			Game.era_id = era
			for d in 56:
				Game.day = d + 1
				for id in Birthdays.friends_today():
					told += 1
					if Data.npcs[id]["name"] == Game.display_name:
						twice.append("%s %s %s" % [life, era, id])
	t.check(told > 500 and twice.is_empty(), "nobody is told it's their own birthday as if it were a friend's: %s" % str(twice.slice(0, 5)))


func _names() -> void:
	Game.new_game("custom", {"name": "Passant", "career": "poet", "era": "1925"})
	var arrivals := {}
	for i in Table.cfg()["comes"].size():
		arrivals[Table._line("comes", "margot")] = true
	t.check(arrivals.size() == Table.cfg()["comes"].size(), "everybody arrives in their own way (%d)" % arrivals.size())
	t.check(ToYou.quoted("Everyone pays eventually.", "Tanguy") == "“Everyone pays eventually,” says Tanguy.", "a comma before says")
	t.check(ToYou.quoted("Why not?", "Agostina") == "“Why not?” says Agostina." and ToYou.quoted("Then again...", "Rose") == "“Then again...” says Rose.", "but not after a question")
	Game.new_game("custom", {"name": "Inconnu", "career": "poet", "era": "1887"})
	t.check(Table.named("{who} lets you talk. That's all {who} lets you do.", "{who}", "lautrec") == "Henri de Toulouse-Lautrec lets you talk. That's all Lautrec lets you do.", "the whole name once")
	Game.relationships["lautrec"] = 45
	t.check(Table.name_of("lautrec") == "Lautrec", "and never again once you know him")
	Game.new_game("van_gogh")
	Game.relationships["theo"] = -20
	t.check(Table.name_of("theo") == "Theo" and Table.name_of("monet") == "Claude Monet", "your brother is Theo, whatever he's done")
	Game.new_game("colette")
	t.check(Table.name_of("goudeket") == "Maurice", "Maurice, to Colette")
	Game.new_game("valadon")
	Game.relationships["goudeket"] = 60
	t.check(Table.name_of("goudeket") == "Goudeket" and Table.name_of("utrillo") == "Maurice", "and Goudeket to Valadon, whose Maurice is her son")
	Game.new_game("satie")
	for id in ["salis", "valadon", "lautrec"]:
		Game.relationships[id] = 50
		Table.seat(id)
	for d in 12:
		Game.day = 2 + d
		var said := Table._sit()
		t.check(not said.contains("Henri de Toulouse-Lautrec") and not said.contains(".” says"), "friends go by their short names: %s" % said.left(50))
	for n in Data.npcs.values():
		t.check(Table.short_of(n["id"]).length() <= String(n["name"]).length(), "%s is shorter for short" % n["name"])


## A letter from home, for those whose mothers were alive and would have written it.
func _letters_from_home() -> void:
	var letter: Dictionary = Data.events.filter(func(e): return e["id"] == "letter_home")[0]
	for life in ["dali", "monet", "satie", "morrison", "sartre", "colette", "stein", "baker", "valadon"]:
		Game.new_game(life)
		t.check(RandomEvents.words(letter) == "", "%s: no letter about the harvest" % life)
	for life in ["rimbaud", "cezanne", "van_gogh", "lautrec", "hemingway", "picasso", "kerlan", "renoir", "verlaine"]:
		Game.new_game(life)
		t.check(RandomEvents.words(letter).length() > 60, "%s: a letter of their own" % life)
	Game.new_game("picasso")
	Game.era_id = "1947"
	t.check(RandomEvents.words(letter) == "", "Picasso's mother isn't writing in 1947")
	Game.new_game("custom", {"name": "Quelqu'un", "career": "poet", "era": "1887"})
	t.check(RandomEvents.words(letter) == letter["text"], "a life of your own gets the ordinary one")
	var party: Dictionary = Data.events.filter(func(e): return e["id"] == "neighbour_party")[0]
	Game.new_game("baker")
	t.check(not RandomEvents.words(party).contains("dance badly"), "Joséphine Baker doesn't dance badly")
	Game.new_game("monet")
	t.check(RandomEvents.words(party) != "", "Monet's neighbours have parties in 1874")
	Game.era_id = "1925"
	t.check(RandomEvents.words(party) == "", "and leave him in peace at eighty-four")
	for life in Data.characters:
		Game.new_game(life) if life != "custom" else Game.new_game("custom", {"name": "X", "career": "bard", "era": "1929"})
		seed(3)
		for i in 60:
			RandomEvents.roll_daily()
	for e in Data.events:
		for life in e.get("who", {}).keys() + e.get("as", {}).keys():
			t.check(Data.characters.has(life), "%s: %s is somebody" % [e["id"], life])


func _birthdays() -> void:
	var said: Array = []
	var hear := func(_a: String, b: String) -> void: said.append(b)
	Events.story_card.connect(hear)
	for x in [["valadon", "1925", "mother", "Maurice"], ["monet", "1925", "Camille", "Clemenceau"], ["hemingway", "1929", "Hadley", "Pauline"], ["verlaine", "1887", "Mathilde", "ward"]]:
		for era in [Data.characters[x[0]]["era"], x[1]]:
			Game.new_game(x[0])
			Game.era_id = era
			said.clear()
			for d in range(1, 57):
				Game.day = d
				Birthdays.morning()
			var now := " ".join(PackedStringArray(said))
			t.check(now.contains(x[2]) == (era != x[1]) and now.contains(x[3]) == (era == x[1]), "%s in %s: %s" % [x[0], era, now.left(70)])
	Events.story_card.disconnect(hear)
	for life in Birthdays.cfg()["lives"]:
		for p in Data.plots.values():
			if p.get("character", "") == life and p.has("era"):
				t.check(Birthdays.cfg()["lives"][life].has("then") or life in ["cezanne", "stein", "picasso", "dali", "beauvoir", "sartre"], "%s has another birthday in %s" % [life, p["era"]])


## Every place reads properly in the middle of a sentence.
func _places() -> void:
	Game.new_game("custom", {"name": "Passant", "career": "poet", "era": "1887"})
	for era in Data.era_order:
		for loc in ["home", "cafe", "studio", "salon", "gallery", "bookshop", "market", "cabaret", "horloge", "park", "quay"]:
			var s := Data.at_place(loc, era)
			t.check((s.begins_with("at ") or s.begins_with("in ") or s.begins_with("on ")) and not s.contains("at The ") and not s.contains("the The") and s.length() < 60, "%s, %s: %s" % [era, loc, s])
	t.check(Data.at_place("cafe", "1874") == "at the Café Guerbois" and Data.at_place("park", "1925") == "in the Jardin du Luxembourg" and Data.at_place("quay", "1971") == "on the Quai de Bourbon", "at the café, in the garden, on the quay")
	t.check(Data.at_place("japanese_bridge", "1925") == "at the Japanese bridge", "and no capital in the middle")


func _suppers() -> void:
	for era in Data.era_order:
		Game.new_game("custom", {"name": "Convive", "career": "poet", "era": era})
		for n in Data.npcs_in_era(era):
			if String(n.get("haunt", "")) in ["", "home"]:
				continue
			var at := Invitations.place(n["id"])
			t.check(at in Invitations.TABLES or n.has("supper"), "%s, %s: supper %s" % [era, n["name"], Invitations.where(n["id"])])
	Game.new_game("hemingway")
	Game.relationships["hadley"] = 60
	Game.day = 9
	Game.set_flag("invite:9:hadley")
	t.check(Invitations.today()["at"] == "cafe", "nobody has supper on a gravel path")
	t.check(HUD.errand_lines().any(func(l): return l == "Supper with Hadley at Le Dôme, Montparnasse, from seven."), "the errand says where")
	Game.minute = 20 * 60
	t.check(Invitations.expects("hadley") and not Invitations.expects("sylvia"), "she's waiting for you")
	Table.seat("hadley")
	var evening := Table._sit()
	t.check(Table.company().has("hadley") and evening.ends_with("Hadley isn't here. Hadley is at Le Dôme, Montparnasse, looking at the door."), "and so she isn't at your table: %s" % evening.right(90))
	Game.minute = 15 * 60
	t.check(not Invitations.expects("hadley"), "at three she's wherever she is at three")
	Game.new_game("van_gogh")
	Game.new_game("rimbaud")
	Game.relationships["carjat"] = 70
	Game.relationships["verlaine"] = 5
	t.check(not Invitations.friends().has("carjat"), "Carjat doesn't ask Rimbaud to supper, and brings no sword-stick")
	t.check(Table.name_of("verlaine") == "Verlaine", "he's still Verlaine after a quarrel")
	Game.new_game("van_gogh")
	t.check(Invitations.place("tanguy") == "market" and Invitations.where("tanguy") == "at the back of his shop" and Invitations.place("theo") == "cafe", "Tanguy feeds painters at the shop; Theo takes you out")


## Nobody who has left your table over something asks you to supper, or a favour, or remembers better days.
func _quarrels() -> void:
	Game.new_game("kiki")
	Game.relationships["man_ray"] = 80
	Game.relationships["broca"] = 10
	Game.relationships["foujita"] = 10
	Game.day = 12
	t.check(Invitations.friends() == ["man_ray"], "a friend")
	Table.word_gets_round("man_ray", -8, "He's heard.")
	t.check(Table.is_cross("man_ray") and Invitations.friends().is_empty() and Invitations.closest() != "man_ray", "who has just heard about it")
	Table.morning()
	Game.day = 13
	Table.morning()
	t.check(Table.is_away("man_ray") and Table.is_cross("man_ray"), "has got up")
	Game.counters["favour_last_day"] = 0
	var asked := Favours.morning()
	t.check(not asked or String(Favours.active().get("npc", "")) != "man_ray", "and asks no favours")
	Table.mend("man_ray")
	Table.mend("man_ray")
	Game.day = 14
	Table.mend("man_ray")
	t.check(not Table.is_cross("man_ray") and Invitations.friends() == ["man_ray"], "until you've made it up")
	# the happy memories wait too
	Game.new_game("sartre")
	var cards: Array = []
	var hear := func(a: String, _b: String) -> void: cards.append(a)
	Events.story_card.connect(hear)
	Table.leave("camus", 9, -6)
	Game.last_seen["camus"] = Game.day
	Game.relationships["camus"] = 90
	Threads.daily()
	var during := cards.duplicate()
	Table.mend("camus")
	Game.relationships["camus"] = 90
	Threads.daily()
	Events.story_card.disconnect(hear)
	t.check(not during.has("Nights out") and cards.has("Nights out"), "no nights out with Camus while he's across the road (%s | %s)" % [during, cards])


## Nobody asks you a favour before you've met them, or is remembered fondly for something still to come.
func _not_before() -> void:
	for x in [["colette", "goudeket", "colette:maurice", "First reader"], ["dali", "gala", "dali:gala", "No longer afraid"], ["hemingway", "fitzgerald", "hemingway:dingo", "The Dingo"]]:
		Game.new_game(x[0])
		var cards: Array = []
		var hear := func(a: String, _b: String) -> void: cards.append(a)
		Events.story_card.connect(hear)
		Game.relationships[x[1]] = 60
		Threads.daily()
		var before := cards.has(x[3])
		Game.bump("step_done:" + x[2])
		Game.relationships[x[1]] = 60
		Threads.daily()
		Events.story_card.disconnect(hear)
		t.check(not before and cards.has(x[3]), "%s: “%s” waits for %s" % [x[0], x[3], x[2]])
	Game.new_game("colette")
	Game.day = 9
	t.check(Favours.morning() and String(Favours.active()["from"]) != "Maurice", "Goudeket asks for no violets before they've met")
	for lives in [Favours.cfg()["lives"], Favours.cfg()["chapters"]]:
		for life in lives:
			for f in lives[life]:
				if f.has("after"):
					var p: Array = String(f["after"]).split(":")
					t.check(Data.plots.has(p[0]) and Data.plots[p[0]]["steps"].any(func(s): return s["id"] == p[1]), "%s: after %s" % [life, f["after"]])
	for life in Data.life_threads:
		if not Data.life_threads[life] is Array:
			continue
		for th in Data.life_threads[life]:
			for b in th.get("beats", []):
				if b.has("after"):
					var p: Array = String(b["after"]).split(":")
					t.check(Data.plots.has(p[0]) and Data.plots[p[0]]["steps"].any(func(s): return s["id"] == p[1]), "%s: “%s” after %s" % [life, b["title"], b["after"]])
	# 1929 has its own memories of Scott
	Game.new_game("hemingway")
	Game.era_id = "1929"
	var cards: Array = []
	var hear := func(a: String, _b: String) -> void: cards.append(a)
	Events.story_card.connect(hear)
	Game.bump("step_done:hemingway:dingo")
	Game.bump("step_done:hemingway:pamplona")
	Game.relationships["fitzgerald"] = 95
	Threads.daily()
	Events.story_card.disconnect(hear)
	t.check(cards.has("Nine pages") and not cards.has("The manuscript"), "the nine pages of 1929 (%s)" % [cards])


## The pictures that were really Gertrude Stein's aren't put to a butcher's vote.
func _real_ones() -> void:
	Game.new_game("stein")
	t.check(Game.collection.size() == 3 and Verdict.can_hang().is_empty(), "Picasso's portrait stays over the sofa")
	Game.collection.append({"title": "Canvas from the café", "artist": "Somebody", "value": 40.0, "bought": 30.0})
	t.check(Verdict.can_hang().size() == 1, "what she bought on Tuesday can hang")
	# and they aren't for sale, whatever the gallery would like
	var menu = load("res://scripts/ui/action_menu.gd").new()
	t.add_child(menu)
	menu.open_location("gallery")
	var offered := _buttons(menu)
	menu.close_modal()
	t.check(not offered.any(func(b): return b.contains("Portrait of Gertrude Stein")), "Picasso's portrait isn't for sale")
	t.check(offered.any(func(b): return b.contains("Canvas from the café")) or not Data.locations["gallery"].get("buys_collection", false), "Tuesday's canvas is")
	# the rent comes first at home
	Game.new_game("verlaine")
	Game.day = 8
	Game.works.clear()
	Game.rent_arrears = 1
	menu.open_location("home")
	t.check(_buttons(menu)[0].contains("against the rent"), "the rent's one of the three")
	menu._show_all()
	var home := _buttons(menu)
	menu.close_modal()
	t.check(not home.is_empty() and home[0].contains("against the rent"), "the rent comes first (%s)" % [home.slice(0, 2)])
	t.check(home.size() > 5 and home[1].contains("Sleep"), "and the rest is in its place")
	menu.queue_free()
	Game.ui_lock = 0


func _buttons(n: Node) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is Button and c.text != "Leave" and c.text != "":
			out.append(c.text)
		out.append_array(_buttons(c))
	return out


## Everything a collector buys has a name of its own.
func _bought() -> void:
	Game.new_game("stein")
	Game.money = 9000.0
	for loc in ["cafe", "studio", "gallery"]:
		for a in Data.careers["patron"]["actions"]:
			if a.get("special", "") in ["buy_cheap_art", "commission"] and (a.get("location", "") == loc or a.get("locations", []).has(loc)):
				for i in 12:
					Game.needs["energy"] = 90.0
					Game.needs["inspiration"] = 90.0
					load("res://scripts/systems/careers.gd").perform(a)
	var names := {}
	for c in Game.collection:
		names[c["title"]] = true
		t.check(not String(c["title"]).contains("{") and not String(c["title"]).contains("Canvas from"), "“%s”" % c["title"])
	t.check(Game.collection.size() >= 15 and names.size() == Game.collection.size(), "%d pictures, %d names" % [Game.collection.size(), names.size()])
	Game.new_game("custom", {"name": "Nouveau venu", "career": "poet", "era": "1887"})
	Game.day = 9
	t.check(not Favours.morning(), "nobody asks a favour of somebody they've never spoken to")
	Game.talk_to("theo_barrault")
	t.check(Favours.morning() and String(Favours.active()["npc"]) == "theo_barrault", "and then they do")


## The people a story introduces wait to be introduced.
func _introductions() -> void:
	for life in Table.cfg()["not_yet"]:
		t.check(Data.characters.has(life), "%s is a life" % life)
		for id in Table.cfg()["not_yet"][life]:
			var p: Array = String(Table.cfg()["not_yet"][life][id]).split(":")
			t.check(Data.npcs.has(id) and Data.plots.has(p[0]) and Data.plots[p[0]]["steps"].any(func(s): return s["id"] == p[1]), "%s meets %s at %s" % [life, id, p])
	Game.new_game("colette")
	Game.relationships["goudeket"] = 80
	Game.day = 6
	t.check(Table.not_yet("goudeket") and not Invitations.friends().has("goudeket") and Table._would_come() != "goudeket", "a stranger with pearls")
	Table._drift()
	t.check(not Table.seated().has("goudeket"), "doesn't sit down unasked")
	Game.bump("step_done:colette:maurice")
	t.check(not Table.not_yet("goudeket") and Invitations.friends().has("goudeket"), "until they've met")
	Game.new_game("hemingway")
	t.check(Table.not_yet("sylvia"), "he hasn't been to the bookshop")
	Table.on_choice("hemingway", "star", "quit")
	Game.day += 1
	Table.morning()
	t.check(not Table.not_yet("sylvia") and Table.seated().has("sylvia"), "but she has lent him four books")
	Game.new_game("custom", {"name": "Quelqu'un", "career": "poet", "era": "1925"})
	t.check(not Table.not_yet("goudeket"), "in a life of your own anybody may turn up")
	var told: Array = []
	var hear := func(x: String) -> void: told.append(x)
	Events.toast.connect(hear)
	Game.new_game("satie")
	Game.era_id = "1925"
	Game.day = 9
	Favours.morning()
	Events.toast.disconnect(hear)
	t.check(told.any(func(x): return x.begins_with("The children of Arcueil ask a favour")), "the children ask (%s)" % [told])
