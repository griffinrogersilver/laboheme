extends RefCounted
## Day 240: making the art yourself (idea 1): plans, manners, the notebook, tunes, pictures, saves.

const Making = preload("res://scripts/systems/making.gd")
const Notebook = preload("res://scripts/systems/notebook.gd")
const Tunes = preload("res://scripts/systems/tunes.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const SaveLoad = preload("res://scripts/systems/save_load.gd")
const Composer = preload("res://scripts/art/view_composer.gd")
const Painter = preload("res://scripts/art/canvas_painter.gd")
const Sitters = preload("res://scripts/art/sitters.gd")
const SceneMap = preload("res://scripts/world/scene_map.gd")
const Screen = preload("res://scripts/ui/making_screen.gd")
const Weather = preload("res://scripts/systems/weather.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_data()
	_views()
	_painting()
	_sitters()
	_plans()
	_quality()
	_manners()
	_notebook()
	_writing()
	_tunes()
	_sketches()
	_saves()
	await _screen()


func _pal() -> Dictionary:
	return Weather.seasonal_palette(Data.era(Game.era_id).get("palette", {}))


func _well() -> void:
	for k in Game.needs:
		Game.needs[k] = 90.0


func _data() -> void:
	var c := Making.cfg()
	t.check(c["manners"].size() == Painter.MANNERS.size(), "every manner has a description")
	for m in Painter.MANNERS:
		t.check(c["manners"].has(m) and not (c["manners"][m]["suits"] as Array).is_empty(), "manner %s says what it suits" % m)
		for s in c["manners"][m]["suits"]:
			t.check(c["tag_words"].has(s), "%s suits a known thing (%s)" % [m, s])
	for p in c["painters"]:
		t.check(p == "" or Data.characters.has(p), "painter %s is a life" % p)
		t.check(Painter.MANNERS.has(c["painters"][p]["own"]), "painter %s has a manner" % p)
	for n in c["teachers"]:
		t.check(Data.npcs.has(n) and Painter.MANNERS.has(c["teachers"][n]), "teacher %s is somebody, with a manner" % n)
	for l in c["look_and_learn"]:
		t.check(Data.eras.has(l["era"]) and Data.locations.has(l["at"]), "a place to learn by looking exists: %s %s" % [l["era"], l["at"]])


func _views() -> void:
	Game.new_game("van_gogh")
	var seen := 0
	for sid in Data.scenes:
		var sc = SceneMap.load_scene(sid)
		for spot in sc.spots():
			var cams: Array = Composer.cameras(sc, sc.spots()[spot])
			t.check(not cams.is_empty(), "%s in %s: there's somewhere to look" % [spot, sid])
			if seen % 9 == 0 and not cams.is_empty():
				var v: Dictionary = Composer.compose(sc, _pal(), cams[0], {"minute": 14 * 60, "weather": "clear"})
				t.check((v["image"] as Image).get_size() == Vector2i(Composer.W, Composer.H), "%s in %s: a full picture" % [spot, sid])
				t.check(_colours(v["image"]) > 6, "%s in %s: something in the picture" % [spot, sid])
			seen += 1
	var quai = SceneMap.load_scene("seine")
	var from: Vector2i = quai.spots()["quay"]
	var cam: Dictionary = Composer.cameras(quai, from)[0]
	var day: Dictionary = Composer.compose(quai, _pal(), cam, {"minute": 14 * 60})
	t.check(day["tags"].has("water") and day["tags"].has("boats"), "from the quay you see the river and its boats: %s" % str(day["tags"]))
	var night: Dictionary = Composer.compose(quai, _pal(), cam, {"minute": 23 * 60})
	t.check(_light(night["image"]) < _light(day["image"]) - 0.12, "the same view is darker at night")
	var same: Dictionary = Composer.compose(quai, _pal(), cam, {"minute": 14 * 60})
	t.check((same["image"] as Image).get_data() == (day["image"] as Image).get_data(), "the same place, hour and weather give the same view")
	var folk: Dictionary = Composer.compose(quai, _pal(), {"x": 200, "y": 270, "look": -1}, {"minute": 14 * 60,
		"people": [{"image": Pixel.character_frames({})[0].get_image(), "x": 190, "y": 236}, {"image": Pixel.character_frames({})[0].get_image(), "x": 210, "y": 240}, {"image": Pixel.character_frames({})[0].get_image(), "x": 230, "y": 238}]})
	t.check(folk["tags"].has("people"), "three people in front of you count as people")
	var fog: Dictionary = Composer.compose(quai, _pal(), cam, {"minute": 14 * 60, "weather": "fog"})
	var far := Rect2i(0, 0, Composer.W, 60)
	t.check(_contrast((fog["image"] as Image).get_region(far)) < _contrast((day["image"] as Image).get_region(far)), "fog takes the contrast out of the far bank")
	var room = SceneMap.load_scene("academy")
	t.check(Composer.compose(room, _pal(), Composer.cameras(room, room.spots()["life_room"])[0], {})["tags"].has("indoors"), "a room is indoors")


func _colours(img: Image) -> int:
	var seen := {}
	for y in range(0, img.get_height(), 5):
		for x in range(0, img.get_width(), 5):
			seen[img.get_pixel(x, y).to_html()] = true
	return seen.size()


func _light(img: Image) -> float:
	var s := 0.0
	var n := 0
	for y in range(0, img.get_height(), 7):
		for x in range(0, img.get_width(), 7):
			s += img.get_pixel(x, y).get_luminance()
			n += 1
	return s / n


func _contrast(img: Image) -> float:
	var mean := _light(img)
	var s := 0.0
	var n := 0
	for y in range(0, img.get_height(), 7):
		for x in range(0, img.get_width(), 7):
			s += absf(img.get_pixel(x, y).get_luminance() - mean)
			n += 1
	return s / n


func _bare(img: Image) -> int:
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if absf(c.r - Painter.BARE.r) + absf(c.g - Painter.BARE.g) + absf(c.b - Painter.BARE.b) < 0.10:
				n += 1
	return n


func _painting() -> void:
	Game.new_game("van_gogh")
	var quai = SceneMap.load_scene("seine")
	var v: Image = Composer.compose(quai, _pal(), Composer.cameras(quai, quai.spots()["quay"])[0], {"minute": 14 * 60})["image"]
	var looks := {}
	for m in Painter.MANNERS + ["pencil"]:
		var p := Painter.new()
		p.begin(v, m, {"seed": 3, "vigour": 1.0, "horizon": Composer.HORIZON})
		t.check(not p.done and p.share() < 0.01, "%s: begins with nothing painted" % m)
		p.work(1)
		t.check(not p.done, "%s: a moment's work isn't a picture" % m)
		p.work()
		t.check(p.done and p.share() == 1.0, "%s: finishes" % m)
		t.check(p.canvas.get_data() != v.get_data(), "%s: isn't just the view" % m)
		looks[hash(p.canvas.get_data())] = true
		if m == "pencil":
			continue
		var again := Painter.new()
		again.begin(v, m, {"seed": 3, "vigour": 1.0, "horizon": Composer.HORIZON})
		while not again.done:
			again.work(500)
		t.check(again.canvas.get_data() == p.canvas.get_data(), "%s: the same hand and the same day paint the same picture, however long it takes" % m)
		var poor := Painter.new()
		poor.begin(v, m, {"seed": 3, "vigour": 0.05, "horizon": Composer.HORIZON})
		poor.work()
		t.check(_bare(poor.canvas) > _bare(p.canvas) + 150, "%s: painted hungry, bare canvas shows (%d against %d)" % [m, _bare(poor.canvas), _bare(p.canvas)])
	t.check(looks.size() == Painter.MANNERS.size() + 1, "every manner looks different")
	t.check(not (Painter.new()).canvas != null, "a painter with nothing to do has no canvas")


func _sitters() -> void:
	Game.new_game("van_gogh")
	var a := Sitters.portrait(Data.characters["van_gogh"]["look"], Color.SLATE_GRAY, 1)
	var b := Sitters.portrait(Data.characters["kiki"]["look"], Color.SLATE_GRAY, 1)
	t.check(a.get_size() == Vector2i(Sitters.PW, Sitters.PH) and a.get_data() != b.get_data(), "two sitters, two faces")
	for mark in ["glasses", "moustache_up", "bob", "turban", "stripes", "bald", "cloche"]:
		t.check(Sitters.portrait({"marks": [mark]}, Color.SLATE_GRAY, 1).get_data() != Sitters.portrait({}, Color.SLATE_GRAY, 1).get_data(), "a portrait shows %s" % mark)
	t.check(Sitters.still_life(1, "Spring").get_data() != Sitters.still_life(2, "Spring").get_data(), "another day, another table")
	t.check(Sitters.still_life(5, "Summer", ["jug", "bread", "lamp"]).get_data() != Sitters.still_life(5, "Winter", ["jug", "bread", "lamp"]).get_data(), "no flowers in winter")


func _plans() -> void:
	Game.new_game("van_gogh")
	var paint: Dictionary = {}
	for a in Careers.actions_at("park"):
		if a.get("id", "") == "plein_air":
			paint = a
	t.check(Making.makes(paint) == "painting", "plein air makes a painting")
	t.check(Making.makes({"id": "x"}) == "" and Making.plan_default({"id": "x"}).is_empty(), "an ordinary action makes nothing")
	var p := Making.plan_default(paint)
	t.check(p["manner"] == "rope" and p["risk"] == "own" and p["at"] == "park", "left alone, a painter paints in their own manner")
	var fx := Making.effects(p)
	t.check(float(fx["bonus"]) == 0.0 and float(fx["spread"]) == 8.0 and float(fx["sale"]) == 1.0, "the default plan changes nothing (the balance rests on it)")
	Making.last_made = {}
	Careers.perform(paint)
	var w: Dictionary = Game.works.back()
	t.check(w.has("how") and w["how"]["manner"] == "rope" and w["how"]["at"] == "park", "a work remembers how it was made")
	t.check(Making.last_made == w, "the screen can find the work it asked for")
	t.check(Making.caption(w).contains(Making.place_name("park")) and Making.caption(w).contains(Making.manner_name("rope")), "and says so: %s" % Making.caption(w))
	var titled := paint.duplicate(true)
	_well()
	Game.weather = "clear"
	titled["plan"] = {"risk": "all", "manner": "rope", "at": "park", "tags": ["trees", "fields"], "subject": "view", "title": "Three Trees Talking", "minute": 600}
	Careers.perform(titled)
	t.check(Game.works.back()["title"] == "Three Trees Talking" and Game.count("risk:all") == 1, "your title, your risk")


func _quality() -> void:
	Game.new_game("van_gogh")
	_well()
	var got := {}
	for r in ["safe", "own", "all"]:
		var list: Array = []
		for i in 400:
			var w := Economy.create_work("painting", "painting", 50.0, 20.0, {"risk": r, "manner": "rope", "at": "park", "tags": [], "minute": 600})
			list.append(int(w["quality"]))
		list.sort()
		got[r] = list
		Game.works.clear()
	var spread := func(l: Array) -> int: return int(l[390]) - int(l[9])
	t.check(spread.call(got["safe"]) < spread.call(got["own"]) and spread.call(got["own"]) < spread.call(got["all"]), "the more you risk, the further it can go, either way")
	t.check(int(got["all"][398]) > int(got["own"][398]) + 6 and int(got["all"][2]) < int(got["own"][2]) - 6, "risking everything gives the best and the worst")
	t.check(absf(float(got["safe"][200]) - float(got["all"][200])) < 7.0, "and on an ordinary day it comes out much the same")
	var base := {"risk": "own", "manner": "rope", "at": "park", "minute": 600}
	var plain: float = Making.effects(base.merged({"tags": []}))["bonus"]
	t.check(Making.effects(base.merged({"tags": ["trees"]}))["bonus"] > plain, "a manner that suits the view helps")
	t.check(Making.effects(base.merged({"tags": ["trees", "fields"]}))["bonus"] > Making.effects(base.merged({"tags": ["trees"]}))["bonus"], "suiting it twice helps more")
	t.check(Making.effects({"risk": "own", "manner": "flat", "at": "park", "minute": 600, "tags": ["water"]})["bonus"] == 0.0, "a manner that doesn't suit it doesn't")
	Game.works = [{"type": "painting", "title": "a", "quality": 40, "how": {"at": "park", "minute": 600, "subject": "view", "look": 0}}]
	t.check(Making.effects(base.merged({"tags": [], "subject": "view"}))["bonus"] < plain, "the same view in the same light is stale")
	Game.new_game("monet")
	_well()
	Game.works = [{"type": "painting", "title": "a", "quality": 40, "how": {"at": "park", "minute": 600, "subject": "view", "look": 0}}]
	t.check(Making.effects({"risk": "own", "manner": "broken", "at": "park", "minute": 1140, "tags": [], "subject": "view"})["bonus"] >= Making.SERIES, "for Monet, the same place in another light is a series")
	Game.works.clear()


func _manners() -> void:
	Game.new_game("custom", {"name": "Test", "career": "painter", "era": "1887", "look": {}})
	t.check(Making.own_manner() == "smooth" and Making.known_manners() == ["smooth"], "a beginner knows only what the School teaches")
	Making.on_lesson("bernard")
	t.check(Making.known_manners().has("flat"), "a lesson with Émile Bernard teaches flat colour and a dark line")
	t.check(not Making.learn("flat", "anyone"), "you learn it once")
	for i in 3:
		Making.on_location("gallery")
	t.check(Making.known_manners().has("dots"), "in 1887 the third look at the Indépendants teaches you the dots")
	for i in 3:
		Economy.create_work("painting", "painting", 40.0, 0.0, {"risk": "own", "manner": "dots", "at": "quay", "tags": []})
	t.check(Making.own_manner() == "dots", "what you use most becomes your own")
	Game.new_game("verlaine")
	Making.on_lesson("pissarro")
	t.check(not Game.has_flag("knows:broken"), "a poet doesn't come away with a brush")


func _notebook() -> void:
	Game.new_game("verlaine")
	var before := Game.notebook.size()
	Notebook.hear("Rimbaud: You said that three absinthes ago.", "")
	t.check(Game.notebook.size() == before + 1 and Game.notebook[-1]["who"] == "Rimbaud" and Game.notebook[-1]["t"] == "You said that three absinthes ago.", "an overheard line goes in with its speaker")
	t.check(Game.notebook[-1]["theme"] == "drink", "and you know what it's about")
	Notebook.hear("Rimbaud: You said that three absinthes ago.", "")
	t.check(Game.notebook.size() == before + 1, "not twice")
	Notebook.hear("Non.", "Anyone")
	t.check(Game.notebook.size() == before + 1, "too short to keep")
	t.check(Notebook.shorten("One good sentence here. And then a great deal more that nobody would ever write down in a notebook this small, however fine it was.") == "One good sentence here.", "a long speech keeps its first sentence")
	for i in 40:
		Notebook.hear("Line number %d about the river and the rain." % i, "X")
	t.check(Game.notebook.size() == Notebook.PAGES, "the notebook is only so thick")
	Game.weather = "rain"
	var pages := Notebook.pages("cafe", "plain")
	t.check(pages.size() >= 3 and pages.any(func(e): return e["kind"] == "seen"), "there's always the weather to write about")
	for w in Notebook.cfg()["weather"]:
		t.check(Data.weather["types"].has(w), "the notebook knows real weather (%s)" % w)
	Game.notebook.clear()
	Game.talk_to("rimbaud")
	t.check(Game.notebook.size() <= 1, "talking can leave you a line")
	Game.new_game("van_gogh")
	Notebook.hear("Rimbaud: You said that three absinthes ago.", "")
	t.check(Game.notebook.is_empty(), "painters keep a sketchbook instead")


func _writing() -> void:
	Game.new_game("verlaine")
	_well()
	var a := {"id": "write_verses", "location": "cafe", "minutes": 60, "produce": {"type": "poem", "skill": "poetry", "base_value": 14}}
	for s in ["The river has no manners at all.", "The rain and the river are cousins.", "Rain is only the river, coming home."]:
		Notebook.hear(s, "Somebody", "said")
	var lines := Notebook.pick_three("cafe", "plain")
	t.check(lines.size() == 3 and lines.all(func(l): return l[2] == "water"), "the freshest three come first, and all are about water")
	var worth := Notebook.worth(lines)
	t.check(float(worth["bonus"]) >= 3 * Notebook.HEARD + Notebook.ONE_THEME, "three lines from life that hold together are worth the most")
	a["plan"] = {"risk": "all", "at": "cafe", "lines": lines, "title": "No Manners"}
	Careers.perform(a)
	var w: Dictionary = Game.works.back()
	t.check(w["title"] == "No Manners" and (w["text"] as Array).size() >= 3, "the poem keeps its words")
	t.check(String(w["text"][0]) == String(w["text"][0]).to_lower() and not String(w["text"][0]).contains("."), "risking everything drops the capitals and the stops")
	t.check(Game.notebook.filter(func(e): return e["t"] == lines[0][0]).is_empty(), "a used line is spent")
	Notebook.hear(lines[0][0], "Somebody")
	t.check(Game.notebook.filter(func(e): return e["t"] == lines[0][0]).is_empty(), "and doesn't come back")
	t.check(Notebook.set_out(lines, "safe").size() == 4 and Notebook.set_out(lines, "own").size() == 3, "written to please, the first line comes round again")
	for kind in ["painting", "poem", "song", "story", "manuscript", "chapter"]:
		var ts := Making.titles({"tags": ["water", "gold"], "at": "quay", "lines": lines, "subject": "view"}, kind)
		t.check(ts.size() == 3 and ts[0] != ts[1] and ts[1] != ts[2] and ts[0] != ts[2], "three different titles for a %s: %s" % [kind, str(ts)])
		for s in ts:
			t.check(not String(s).contains("{"), "no gaps left in a title (%s)" % s)
	Game.new_game("hemingway")
	_well()
	Game.chapters.clear()
	for i in 8:
		Game.needs["energy"] = 90.0
		var c := {"id": "write_chapter", "location": "home", "special": "write_chapter", "minutes": 30, "plan": {"risk": "own", "at": "home", "title": "Ch %d" % i, "lines": [["The opening line number %d." % i, "", "city", "heard", 1]]}}
		Careers.perform(c)
	t.check(Game.chapter_lines.size() == 8 and Making.novel_lines().size() == 8, "each chapter leaves its opening line")
	Careers.perform({"id": "finish_novel", "location": "home", "special": "finish_novel", "minutes": 30, "plan": {"risk": "own", "at": "home", "title": "All Eight"}})
	var novel: Dictionary = Game.works.back()
	t.check(novel["title"] == "All Eight" and (novel["text"] as Array).size() == 8 and Game.chapter_lines.is_empty(), "and the novel is made of them")


func _tunes() -> void:
	var lines := [["Rain on the zinc, all night, looking for a way in."], ["The waiter knows what I owe."], ["One lit window, five floors up."]]
	var a := Tunes.notes(lines, "own")
	t.check(a.size() > 12 and a == Tunes.notes(lines, "own"), "the same words give the same tune")
	t.check(a != Tunes.notes(lines, "all") and a != Tunes.notes(lines, "safe"), "how you go about it changes the tune")
	t.check(int(a[-1][2]) == 0, "it comes home at the end")
	var ok := true
	for i in range(1, a.size()):
		ok = ok and float(a[i][0]) >= float(a[i - 1][0]) + float(a[i - 1][1]) - 0.001
	t.check(ok, "one note at a time")
	var sound := Tunes.compose(lines, "own", "1887")
	t.check(sound.size() > Audio.RATE * 4, "and it can be heard (%d samples)" % sound.size())
	t.check(Tunes.notes([], "own").is_empty(), "no words, no tune")


func _sketches() -> void:
	Game.new_game("monet")
	var v := Sitters.still_life(1, "Summer")
	for i in Making.SKETCHES + 2:
		Making.keep_sketch(v, {"at": "quay", "minute": 600 + i, "tags": ["water"]})
	t.check(Game.sketches.size() == Making.SKETCHES and int(Game.sketches[0]["minute"]) == 602, "the sketchbook holds %d, the oldest page goes" % Making.SKETCHES)
	var back := Making.unpack(String(Game.sketches[0]["pic"]))
	t.check(back != null and back.get_size() == v.get_size(), "a sketch comes back the size it went in")
	t.check(String(Game.sketches[0]["pic"]).length() < 14000, "and it's small enough to save (%d characters)" % String(Game.sketches[0]["pic"]).length())
	t.check(Making.unpack("") == null, "no picture is no picture")
	var here := Screen.subjects({"id": "paint_canvas", "location": "studio"})
	t.check(here.filter(func(s): return s["id"] == "sketch").size() == Making.SKETCHES and here.any(func(s): return s["id"] == "self"), "in the studio: your sketches, a table, yourself")
	t.check(Screen.subjects({"id": "plein_air", "location": "park"})[0]["id"] == "view", "outdoors: what's in front of you")
	t.check(Screen.subjects({"id": "es_paint_aline", "location": "charigot_house", "paints": "sitter:aline"})[0]["npc"] == "aline", "a story can say who sits")


func _saves() -> void:
	Game.new_game("verlaine")
	Notebook.hear("The river has no manners at all.", "Somebody")
	Economy.create_work("poem", "poetry", 14.0, 0.0, {"risk": "safe", "at": "cafe", "lines": Notebook.pick_three("cafe", "plain"), "title": "Kept"})
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveLoad.to_dict()))
	Game.reset_state()
	SaveLoad.from_dict(d)
	t.check(Game.works.size() == 1 and Game.works[0]["text"].size() == 4 and Game.works[0]["how"]["risk"] == "safe", "a work's words survive a save")
	t.check(Making.caption(Game.works[0]).contains("Made to please"), "and so does how it was made")


func _screen() -> void:
	Game.new_game("van_gogh")
	_well()
	Game.weather = "clear"
	Game.minute = 14 * 60
	var s = Screen.new()
	t.add_child(s)
	var a := {}
	for x in Careers.actions_at("park"):
		if x.get("id", "") == "plein_air":
			a = x
	t.check(Screen.wanted(a), "painting outdoors opens the screen")
	t.check(Screen.wanted({"id": "sketch", "location": "quay"}) and not Screen.wanted({"id": "sketch", "location": "cafe"}), "sketching does outdoors")
	Game.making_screens = false
	t.check(not Screen.wanted(a), "unless you've turned it off")
	Game.making_screens = true
	var before := Game.works.size()
	s.open_for(a)
	t.check(s.phase == "choose" and s.view != null and Game.ui_lock > 0, "it shows what's in front of you, and the clock waits")
	s._turn_cam(1)
	s._turn_manner(1)
	s._begin("own")
	t.check(s.phase == "paint" and Game.works.size() == before, "nothing is finished yet")
	s._finish_painting()
	t.check(s.phase == "title" and s.plan.has("pic"), "then it needs a name")
	s._finish("The First Warm Day")
	t.check(s.phase == "done" and Game.works.size() == before + 1, "and then it exists")
	var w: Dictionary = Game.works.back()
	t.check(w["title"] == "The First Warm Day" and Making.unpack(String(w["pic"])) != null, "with its picture")
	t.check(w["how"]["manner"] == Making.known_manners()[1], "in the manner you chose (%s)" % w["how"]["manner"])
	s._close()
	t.check(Game.ui_lock == 0 and not s.visible, "the clock starts again")
	# waiting for the light
	Game.minute = 17 * 60
	s.open_for(a)
	if s._lights.size() > 1:
		s._turn_light(1)
		var hungry := float(Game.needs["hunger"])
		s._begin("own")
		t.check(Game.minute >= int(s._lights[1][0]) and float(Game.needs["hunger"]) < hungry, "waiting for the light takes the time it takes")
		s._finish_painting()
		s._finish("Waited For")
	else:
		t.check(false, "at five in the afternoon there's an evening to wait for")
	s._close()
	# a poet
	Game.new_game("verlaine")
	_well()
	s.open_for({"id": "write_verses", "label": "Write verses", "location": "cafe", "minutes": 60, "produce": {"type": "poem", "skill": "poetry", "base_value": 14}})
	t.check(s._chosen.size() == 3, "three lines are laid out for you")
	s._toggle(s._chosen[0])
	s._begin("own")
	t.check(s.phase == "choose", "two lines aren't a poem")
	for i in s._entries.size():
		if not s._chosen.has(i) and s._chosen.size() < 3:
			s._toggle(i)
	s._begin("all")
	s._finish("Lines, Overheard")
	t.check(Game.works.back()["type"] == "poem" and Game.works.back()["title"] == "Lines, Overheard", "a poem gets written")
	s._close()
	s.queue_free()
	await t.get_tree().process_frame
