extends Node2D
## Day 209: street life. Anonymous passers-by walking errands across the quarter, traffic on
## the open roads (fiacres and omnibuses, then taxis, then 2CVs), pigeons that scatter when you
## come close, a stray dog or two, a cat. Purely for looks: nobody here can be talked to or
## blocks the way. Counts, looks and traffic per era are data (data/street_life.json); fewer
## people at night and in bad weather.

const T := 16
const StreetProps = preload("res://scripts/art/street_props.gd")
const PATH := "res://data/street_life.json"
const OPEN_TILES := ["street", "quay", "floor", "grass", "bench", "lamp", "path", "sand", "pavement", "kerb"]   # day 239: lanes and beaches too
const Weather = preload("res://scripts/systems/weather.gd")

var world   # the World node (untyped: its methods resolve at runtime)
var rng := RandomNumberGenerator.new()
var cfg: Dictionary = {}
var walkers: Array = []     # {node: Sprite2D, frames: Array, path: Array, speed: float, anim: float}
var birds: Array = []       # {node, home: Vector2, fly: float}
var animals: Array = []     # {node, frames, target: Vector2, wait: float, kind}
var water_tiles: Array = []   # day 211: ducks on the river and the ponds
var river_lanes: Array = []   # day 211: y of rows that are mostly river, for passing boats
var boats: Array = []         # {node, vel}
var _boat_clock := 6.0
var cars: Array = []        # {node, speed: float, lane_y: float}
var lanes: Array = []       # y of rows wide open enough for traffic
var doorsteps := {}          # day 250: nobody sets up shop on one
var open_tiles: Array = []  # walkable street tiles
var trades: Array = []      # {node, prop: Sprite2D, kind, anim} street traders and buskers (day 209)
var _car_clock := 0.0
var _noted: Dictionary = {}   # trades already announced in this scene
var _noted_at := ""           # which life, place, era and day they were announced in
var sitters: Array = []     # {node} people at the café terraces (day 209)
var lamplighter: Dictionary = {}   # {node, frames, stops: Array, path: Array} at dusk, gas-lamp eras
var _lit_day := -1   # the lamps are lit once an evening
const GAS_ERAS := ["1872", "1874", "1887", "1925", "1929"]   # Paris's last gas street lamps went in the 1960s; the game shows the lighter until the 1930s
var _static_cfg: Dictionary = {}


func _ready() -> void:
	z_index = 1   # above the ground, below named people and the player
	if FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_static_cfg = parsed if parsed is Dictionary else {}


## Rebuilds everything for the current scene and era.
func setup(w) -> void:
	world = w
	var here := "%s|%s|%s|%d" % [Game.character_id, w.scene.id if w.scene != null else "", Game.era_id, Game.day]
	if here != _noted_at:   # day 240: starting a life rebuilds the street three times; say it once
		_noted.clear()
		_noted_at = here
	for a in anglers:   # day 239: they used to stay behind and stand in the next town's sea
		if is_instance_valid(a):
			a.queue_free()
	anglers.clear()
	if not lamplighter.is_empty():
		lamplighter["node"].queue_free()
		lamplighter = {}
	for list in [walkers, birds, animals, cars, trades, sitters, boats]:
		for x in list:
			x["node"].queue_free()
		list.clear()
	cfg = _static_cfg.get("eras", {}).get(Game.era_id, {})
	open_tiles.clear()
	lanes.clear()
	if world == null or world.scene == null or cfg.is_empty():
		return
	var sc = world.scene
	var kc: Array = Data.scenes.get(sc.id, {}).get("keep_clear", [0, 0, 0, 0])
	var arena := Rect2i(int(kc[0]), int(kc[1]), int(kc[2]), int(kc[3]))
	water_tiles.clear()
	river_lanes.clear()
	var given: bool = Data.scenes.get(sc.id, {}).has("lanes")   # day 250: a street with a pavement says where its traffic goes
	for y in Data.scenes.get(sc.id, {}).get("lanes", []):
		lanes.append(int(y) * T + T * 0.5)
	doorsteps = sc.doorsteps()
	for y in sc.height():
		var wet := 0
		for x in sc.width():
			if sc.tile_at(x, y)[0] == "water":
				wet += 1
		if wet >= int(sc.width() * 0.6):
			river_lanes.append(y * T + T * 0.5)
		var open := 0
		for x in sc.width():
			var t := Vector2i(x, y)
			var kind: String = sc.tile_at(x, y)[0]
			if kind == "water":
				water_tiles.append(t)
			if arena.has_point(t):
				continue   # day 239: nobody strolls through the bullring
			if not sc.is_solid(t) and OPEN_TILES.has(kind):
				open_tiles.append(t)
				if kind == "street":
					open += 1
		if open >= int(sc.width() * 0.8) and not given:
			lanes.append(y * T + T * 0.5)
	if open_tiles.is_empty():
		return
	for i in target_passers():
		_add_walker(true)
	for i in int(cfg.get("pigeons", 0)):
		_add_bird()
	for i in int(cfg.get("dogs", 0)):
		_add_animal("dog")
	for i in int(cfg.get("cats", 0)):
		_add_animal("cat")
	if not water_tiles.is_empty():
		for i in rng.randi_range(2, 4):
			_add_animal("duck")
	_seat_terraces()
	_place_anglers()   # day 221
	# Street trades and buskers, by era and season, at most two per scene, by day.
	var hour := Game.minute / 60
	if hour >= 7 and hour < 22:
		var season := String(Weather.season()).to_lower()
		var kinds: Array = (cfg.get("trades", []) as Array).filter(func(k): return (_static_cfg.get("seasonal", {}).get(k, [season]) as Array).has(season))
		kinds.shuffle()
		for k in kinds.slice(0, 2):
			_add_trade(String(k))


## How many people are out now: all by day, fewer in the evening, a handful at night, and
## fewer again in rain, storm or snow.
func target_passers() -> int:
	var n := float(cfg.get("passers", 0))
	var hour := Game.minute / 60
	if hour >= 23 or hour < 6:
		n *= 0.2
	elif hour >= 20 or hour < 8:
		n *= 0.6
	if ["rain", "storm", "snow"].has(Game.weather):
		n *= 0.5
	if sunday_afternoon():
		n *= 1.4   # day 222: the whole of Paris out walking in its Sunday best
	if halles_rush():
		n = maxf(n, float(cfg.get("passers", 0))) * 1.6   # day 213: the market's night and dawn
	return int(round(n))


## Day 213: Les Halles works by night: from three till nine the porters carry the crates in and
## the buyers crowd the pavilions (until the market left for Rungis in 1969). In 1971 the
## pavilions come down, and workmen in helmets cross the site by day.
func sunday_afternoon() -> bool:
	var h := Game.minute / 60
	return (Game.day - 1) % 7 == 6 and h >= 13 and h < 19 and not ["rain", "storm", "snow"].has(Game.weather)


func halles_rush() -> bool:
	var h := Game.minute / 60
	return Game.scene_id == "les_halles" and int(Game.era_id) < 1969 and h >= 3 and h < 9


func halles_works() -> bool:
	var h := Game.minute / 60
	return Game.scene_id == "les_halles" and int(Game.era_id) >= 1971 and h >= 7 and h < 17


func _step_halles(delta: float) -> void:
	var kind := "porter" if halles_rush() else ("workman" if halles_works() else "")
	if kind == "":
		return
	var n := walkers.filter(func(w): return w.get("kind", "") == kind).size()
	if n < 4 and rng.randf() < delta * 0.5:
		var look := {"coat": "#3a4a6a", "shirt": "#d8d0c0", "hat": "#2a2420", "skin": skins_pick(), "hair": "#3a2a1a"}
		if kind == "workman":
			look = {"coat": "#3a4a5a", "shirt": "#c8c0b0", "hat": "#e0b020", "skin": skins_pick(), "hair": "#3a2a1a"}
		var w := _add_walker(false, look, kind)
		var u = (w["node"] as Node).get_node_or_null("umbrella")
		if u != null:
			u.queue_free()
		if kind == "porter":
			var crate := Sprite2D.new()
			crate.texture = _crate_texture()
			crate.position = Vector2(0, -16)
			crate.name = "crate"
			(w["node"] as Node).add_child(crate)
			w["speed"] = 24.0
			_note_once("halles_porters", "The forts des Halles go by under their crates, broad hats on, at a trot.")
		else:
			_note_once("halles_works", "Workmen in helmets cross the site. The pavilions are coming down.")


## Day 213: children play in the street with hoops (to 1929) or a ball. Before Jules Ferry's
## laws made school compulsory (1882) they're out all day; after, only after school, and all
## day on Thursdays (the weekly day off until 1972) and Sundays.
func children_out() -> bool:
	var h := float(Game.minute) / 60.0
	if raining() or h < 8.0 or h >= 19.0:
		return false
	if int(Game.era_id) < 1882:
		return true
	var wd := (Game.day - 1) % 7   # 0 Monday … 3 Thursday … 6 Sunday
	return wd == 3 or wd == 6 or h >= 16.5


func _step_children(delta: float) -> void:
	var kids: Array = walkers.filter(func(w): return w.get("kind", "") == "child")
	if not children_out():
		for k in kids:
			k["path"] = []   # home for supper
		return
	if kids.size() < 3 and rng.randf() < delta * 0.3:
		var look := random_look()
		look.erase("hat")
		look.erase("beard")
		var w := _add_walker(false, look, "child")
		var s: Sprite2D = w["node"]
		s.scale = Vector2(0.72, 0.72)
		var u = s.get_node_or_null("umbrella")
		if u != null:
			u.queue_free()
		var pp = s.get_node_or_null("paper")
		if pp != null:
			pp.queue_free()
		var toy := Sprite2D.new()
		toy.texture = _snowball_texture() if Game.weather == "snow" else _toy_texture(int(Game.era_id) <= 1929)
		toy.position = Vector2(7, -2)
		toy.name = "toy"
		s.add_child(toy)
		w["speed"] = rng.randf_range(34.0, 50.0)
		if Game.weather == "snow":
			_note_once("snowballs", "Children pelt each other with snowballs, and miss, and hit a gentleman's hat.")
		else:
			_note_once("children", "Children run past, bowling a hoop with a stick." if int(Game.era_id) <= 1929 else "Children run past, kicking a ball between them.")


var _snowball: ImageTexture = null


func _snowball_texture() -> ImageTexture:
	if _snowball != null:
		return _snowball
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for q in [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(1, 3), Vector2i(2, 3)]:
		img.set_pixelv(q, Color(0.97, 0.98, 1.0))
	img.set_pixel(2, 2, Color(0.8, 0.84, 0.92))
	_snowball = ImageTexture.create_from_image(img)
	return _snowball


var _toys := {}


func _toy_texture(hoop: bool) -> ImageTexture:
	if _toys.has(hoop):
		return _toys[hoop]
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Color(0.55, 0.38, 0.2) if hoop else Color(0.85, 0.2, 0.2)
	for y in 8:
		for x in 8:
			var d := Vector2(x - 3.5, y - 3.5).length()
			if (hoop and d > 2.6 and d < 3.8) or (not hoop and d < 2.2):
				img.set_pixel(x, y, c)
	_toys[hoop] = ImageTexture.create_from_image(img)
	return _toys[hoop]


## Day 220: every morning the cantonniers open the water valves and sweep the gutters clean.
func sweeping_hour() -> bool:
	var h := Game.minute / 60
	return h >= 6 and h < 9 and Game.scene_id != "" and not ["snow"].has(Game.weather)


func _step_sweepers(delta: float) -> void:
	var sw: Array = walkers.filter(func(w): return w.get("kind", "") == "sweeper")
	if not sweeping_hour():
		for k in sw:
			k["path"] = []
		return
	if sw.size() < 1 and rng.randf() < delta * 0.4:
		var look := {"coat": "#3a4a3a" if int(Game.era_id) < 1950 else "#3a5a7a", "shirt": "#c8c0b0", "hat": "#2a2420", "skin": skins_pick(), "hair": "#3a2a1a"}
		var w := _add_walker(false, look, "sweeper")
		for n in ["umbrella", "paper", "parasol"]:
			var x = (w["node"] as Node).get_node_or_null(n)
			if x != null:
				x.queue_free()
		var broom := Sprite2D.new()
		broom.texture = _broom_texture()
		broom.position = Vector2(-7, -2)
		broom.name = "broom"
		(w["node"] as Node).add_child(broom)
		w["speed"] = 14.0
		_note_once("sweepers", "A cantonnier opens the water valve and sweeps the gutter, as every morning.")


var _broom: ImageTexture = null


func _broom_texture() -> ImageTexture:
	if _broom != null:
		return _broom
	var img := Image.create(6, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(0, 8):
		img.set_pixel(4 - y / 3, y, Color(0.45, 0.32, 0.18))   # the handle, slanted
	for x in 5:
		for y in range(8, 12):
			if (x + y) % 2 == 0 or y > 9:
				img.set_pixel(x, y, Color(0.55, 0.5, 0.3))   # twigs bound together
	_broom = ImageTexture.create_from_image(img)
	return _broom


## Day 221: on fine spring and summer evenings, couples stroll arm in arm.
func strolling_hour() -> bool:
	var per := int(Data.weather.get("days_per_season", 14))
	var season := int((Game.day - 1) / per) % 4
	var h := Game.minute / 60
	return (season == 0 or season == 1) and h >= 19 and h < 22 and ["clear", "cloudy", "heat"].has(Game.weather)


func _step_couples(delta: float) -> void:
	var n := walkers.filter(func(w): return w.get("kind", "") == "couple").size()
	if not strolling_hour():
		for w in walkers:
			if w.get("kind", "") == "couple":
				w["path"] = []
		return
	if n < 4 and rng.randf() < delta * 0.15:
		var him := random_look()
		him.erase("dress")
		him["coat"] = _pick("coats", "#3a3a4a")
		var her := random_look()
		her["dress"] = true
		her["coat"] = _pick("dresses", "#5a3a3a")
		var a := _add_walker(false, him, "couple")
		var b := _add_walker(false, her, "couple")
		(b["node"] as Sprite2D).position = (a["node"] as Sprite2D).position + Vector2(8, 1)
		b["path"] = (a["path"] as Array).duplicate()
		a["speed"] = 16.0
		b["speed"] = 16.0
		for w in [a, b]:
			for nm in ["umbrella", "paper"]:
				var x = (w["node"] as Node).get_node_or_null(nm)
				if x != null:
					x.queue_free()
		_note_once("couples", "Couples stroll arm in arm in the long evening light.")


## Day 236: on Saint Catherine's Day the dressmakers' unmarried twenty-five-year-olds go about
## Paris arm in arm, in threes, wearing the green and yellow hats made for the day.
const PARIS_STREETS := ["seine", "latin_quarter", "montmartre", "montparnasse", "marais", "les_halles"]


func catherinettes_out() -> bool:
	var h := Game.minute / 60
	return h >= 11 and h < 21 and PARIS_STREETS.has(Game.scene_id) and load("res://scripts/systems/festivals.gd").decor() == "hats"


func _step_catherinettes(delta: float) -> void:
	var mine := walkers.filter(func(w): return w.get("kind", "") == "catherinette")
	if not catherinettes_out():
		for w in mine:
			w["path"] = []
		return
	if mine.size() < 6 and rng.randf() < delta * 0.25:
		_add_catherinettes()


func _add_catherinettes() -> void:
	var first: Dictionary = {}
	for i in 3:
		var look := random_look()
		for k in ["beard", "hat"]:
			look.erase(k)
		look["dress"] = true
		look["coat"] = _pick("dresses", "#5a3a3a")
		look["marks"] = [era_fashion()] if era_fashion() not in ["", "cloche"] else []
		var w := _add_walker(false, look, "catherinette")
		var s: Sprite2D = w["node"]
		for nm in ["umbrella", "paper"]:
			var x = s.get_node_or_null(nm)
			if x != null:
				x.free()
		var hat := Sprite2D.new()
		hat.name = "hat"
		hat.texture = _share("catherine:%d" % i, _catherine_hat.bind(i))
		hat.position = Vector2(0, -16)
		s.add_child(hat)
		w["speed"] = 18.0
		if first.is_empty():
			first = w
		else:
			s.position = (first["node"] as Sprite2D).position + Vector2(9 * i, i % 2)
			w["path"] = (first["path"] as Array).duplicate()
	_note_once("catherine", "Three dressmakers' girls go by arm in arm, in enormous green and yellow hats. It's Saint Catherine's Day.")


## Three hats, all in the saint's colours: a wide brim with a bow, a tall cone, a basket of flowers.
func _catherine_hat(which: int) -> ImageTexture:
	var img := Image.create(16, 9, false, Image.FORMAT_RGBA8)
	var green := Color(0.2, 0.6, 0.28)
	var yellow := Color(0.98, 0.84, 0.2)
	match which % 3:
		0:
			img.fill_rect(Rect2i(1, 6, 14, 2), green)
			img.fill_rect(Rect2i(4, 3, 8, 3), yellow)
			img.fill_rect(Rect2i(10, 1, 4, 3), green)
		1:
			for y in 8:
				img.fill_rect(Rect2i(7 - y / 2, y, 2 + (y / 2) * 2, 1), yellow if (y / 2) % 2 == 0 else green)
		2:
			img.fill_rect(Rect2i(2, 5, 12, 3), yellow)
			for x in range(2, 14, 3):
				img.fill_rect(Rect2i(x, 3 - (x % 2), 2, 2), green)
				img.set_pixel(x, 2 - (x % 2), Color(0.95, 0.4, 0.4))
	return ImageTexture.create_from_image(img)


## Day 221: the anglers of the quays, sitting on the bank with a long rod, as they did in every
## era: by day, in dry weather, at the river's edge (a bank tile with water just below).
var anglers: Array = []


func angling_hour() -> bool:
	var h := Game.minute / 60
	return h >= 6 and h < 19 and not ["rain", "storm", "snow"].has(Game.weather)


func _place_anglers() -> void:
	for a in anglers:
		if is_instance_valid(a):
			a.queue_free()
	anglers.clear()
	if water_tiles.is_empty() or not angling_hour():
		return
	var spots: Array = open_tiles.filter(func(t): return water_tiles.has(t + Vector2i(0, 1)))
	spots.shuffle()
	for t in spots.slice(0, mini(3, spots.size())):
		var look := random_look()
		look.erase("dress")
		look["coat"] = _pick("coats", "#3a3a4a")
		var s := Sprite2D.new()
		s.texture = Pixel.character_frames(look)[0]
		s.offset = Vector2(0, -6)
		s.scale = Vector2(1, 0.85)   # sitting on the edge
		s.position = _center(t) + Vector2(0, 5)
		var rod := Line2D.new()
		rod.width = 1.0
		rod.default_color = Color(0.4, 0.3, 0.18)
		rod.points = PackedVector2Array([Vector2(4, -4), Vector2(20, 6)])
		rod.name = "rod"
		s.add_child(rod)
		var line := Line2D.new()
		line.width = 1.0
		line.default_color = Color(0.85, 0.85, 0.85, 0.6)
		line.points = PackedVector2Array([Vector2(20, 6), Vector2(20, 18)])
		s.add_child(line)
		add_child(s)
		anglers.append(s)
	if not anglers.is_empty():
		_note_once("anglers", "Anglers sit along the bank with their long rods. Nobody has ever seen one catch anything.")


## Day 224: the postman's round. The facteur, in his blue uniform with a leather satchel, walks
## the street in the morning (Paris had several deliveries a day), and in the afternoon too
## before the 1940s.
func post_hour() -> bool:
	var h := Game.minute / 60
	if h >= 8 and h < 11:
		return true
	return int(Game.era_id) < 1940 and h >= 15 and h < 17


func _step_postman(delta: float) -> void:
	var pm: Array = walkers.filter(func(w): return w.get("kind", "") == "postman")
	if not post_hour():
		for k in pm:
			k["path"] = []
		return
	if pm.is_empty() and rng.randf() < delta * 0.3:
		var look := {"coat": "#24345a", "shirt": "#c8c0b0", "hat": "#1a2440", "skin": skins_pick(), "hair": "#3a2a1a", "beard": int(Game.era_id) < 1900}
		var w := _add_walker(false, look, "postman")
		for n in ["umbrella", "paper", "parasol"]:
			var x = (w["node"] as Node).get_node_or_null(n)
			if x != null:
				x.queue_free()
		var bag := Sprite2D.new()
		var img := Image.create(5, 5, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.45, 0.28, 0.14))
		for x in 5:
			img.set_pixel(x, 0, Color(0.35, 0.2, 0.1))
		img.set_pixel(2, 2, Color(0.8, 0.7, 0.3))   # the buckle
		bag.texture = ImageTexture.create_from_image(img)
		bag.position = Vector2(-5, 1)
		bag.name = "satchel"
		(w["node"] as Node).add_child(bag)
		w["speed"] = 30.0
		_note_once("postman", "The postman goes door to door with his satchel. Somebody always runs out to ask if there's anything for them.")


## Day 231: sandwich-men, boards front and back with one of the era's bills, walking slowly up
## and down by day (from the 19th century to the 1930s).
func sandwich_era() -> bool:
	return int(Game.era_id) <= 1935


func _step_sandwich(delta: float) -> void:
	var sw: Array = walkers.filter(func(w): return w.get("kind", "") == "sandwich")
	var h := Game.minute / 60
	if not sandwich_era() or h < 9 or h >= 18 or raining():
		for k in sw:
			k["path"] = []
		return
	if sw.is_empty() and rng.randf() < delta * 0.15:
		var bills: Array = load("res://scripts/world/poster_layer.gd").for_era(Game.era_id)
		if bills.is_empty():
			return
		var bill: Dictionary = bills[rng.randi() % bills.size()]
		var look := {"coat": "#4a4038", "shirt": "#c8c0b0", "hat": "#2a2420", "skin": skins_pick(), "hair": "#3a2a1a"}
		var w := _add_walker(false, look, "sandwich")
		for n in ["umbrella", "paper", "parasol"]:
			var x = (w["node"] as Node).get_node_or_null(n)
			if x != null:
				x.queue_free()
		var img := Image.create(9, 11, false, Image.FORMAT_RGBA8)
		img.fill(Color(String(bill.get("bg", "#f0e6c8"))))
		var fg := Color(String(bill.get("fg", "#202020")))
		for x in range(1, 8):
			img.set_pixel(x, 2, fg)
			img.set_pixel(x, 3, fg)
		for x in range(2, 7):
			img.set_pixel(x, 6, fg.lerp(Color(String(bill.get("bg", "#f0e6c8"))), 0.4))
		for x in range(1, 8):
			img.set_pixel(x, 9, fg)
		var board := Sprite2D.new()
		board.texture = ImageTexture.create_from_image(img)
		board.position = Vector2(0, -7)
		board.name = "board"
		(w["node"] as Node).add_child(board)
		w["speed"] = 12.0
		w["bill"] = String(bill.get("text", ""))
		_note_once("sandwich", "A sandwich-man plods by between two boards: %s." % bill.get("text", ""))


func skins_pick() -> String:
	var sk: Array = cfg.get("skins", ["#e8c4a4"])
	return String(sk[rng.randi() % sk.size()])


var _crate: ImageTexture = null


func _crate_texture() -> ImageTexture:
	if _crate != null:
		return _crate
	var img := Image.create(10, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.62, 0.45, 0.25))
	for x in 10:
		img.set_pixel(x, 0, Color(0.45, 0.3, 0.15))
		img.set_pixel(x, 5, Color(0.45, 0.3, 0.15))
	for y in 6:
		img.set_pixel(0, y, Color(0.45, 0.3, 0.15))
		img.set_pixel(9, y, Color(0.45, 0.3, 0.15))
	for x in [3, 6]:   # cabbages peeping over the slats
		img.set_pixel(x, 1, Color(0.4, 0.65, 0.3))
		img.set_pixel(x + 1, 1, Color(0.5, 0.75, 0.35))
	_crate = ImageTexture.create_from_image(img)
	return _crate


func _pick(key: String, fallback: String) -> String:
	var arr: Array = cfg.get(key, [])
	return String(arr[rng.randi() % arr.size()]) if not arr.is_empty() else fallback


func boater_summer() -> bool:
	var per := int(Data.weather.get("days_per_season", 14))
	var summer := int((Game.day - 1) / per) % 4 == 1
	return summer and int(Game.era_id) >= 1880 and int(Game.era_id) <= 1935


## Day 219: the shape of a dress by era: bustles to the 1880s, cloche hats in the 1920s, Dior's
## New Look in 1947, the mini in 1971.
func era_fashion() -> String:
	var y := int(Game.era_id)
	if y <= 1889:
		return "bustle"
	if y >= 1922 and y <= 1932:
		return "cloche"
	if y >= 1947 and y <= 1955:
		return "newlook"
	if y >= 1966:
		return "mini"
	return ""


func random_look() -> Dictionary:
	var look := {"skin": _pick("skins", "#e8c4a4"), "hair": ["#2a1a10", "#5a3a1a", "#8a6a3a", "#1a1010", "#b0a090"][rng.randi() % 5],
		"coat": _pick("coats", "#3a3a4a")}
	if rng.randf() < 0.45:
		look["dress"] = true
		look["coat"] = _pick("dresses", "#5a3a3a")
		var f := era_fashion()   # day 219
		if f != "":
			look["marks"] = [f]
			if f == "cloche":
				look["hat"] = ["#5a3a4a", "#2a2a3a", "#7a5a3a", "#3a4a5a"][rng.randi() % 4]
	elif rng.randf() < 0.6 and not (cfg.get("hats", []) as Array).is_empty():
		look["hat"] = _pick("hats", "#2a2a2a")
		# Day 218: in summer, from the 1880s to the 1930s, half the men wear a straw boater.
		if boater_summer() and rng.randf() < 0.5:
			look["hat"] = "#d8c078"
	if not look.has("dress") and rng.randf() < 0.25:
		look["beard"] = true
	return look


func _random_open() -> Vector2i:
	return open_tiles[rng.randi() % open_tiles.size()]


func _center(t: Vector2i) -> Vector2:
	return Vector2(t.x * T + T * 0.5, t.y * T + T * 0.5)


func _add_walker(anywhere: bool, look: Dictionary = {}, kind: String = "") -> Dictionary:
	var lk: Dictionary = look if not look.is_empty() else random_look()
	var frames := Pixel.character_frames(lk)
	var s := Sprite2D.new()
	s.texture = frames[0]
	s.offset = Vector2(0, -6)
	s.modulate = Color(1, 1, 1, 0.95)
	s.add_child(Pixel.shadow_node())   # day 211: walkers stand on the street
	add_child(s)
	var from := _random_open()
	if not anywhere:
		# Newcomers arrive from the edge of the map, as if from the next street.
		var edge: Array = open_tiles.filter(func(t): return t.x == 0 or t.x == world.scene.width() - 1)
		if not edge.is_empty():
			from = edge[rng.randi() % edge.size()]
	s.position = _center(from)
	if rng.randf() < 0.7:
		# Day 210: most people carry an umbrella, and open it when it rains.
		var u := Sprite2D.new()
		u.texture = _umbrella_texture(rng.randi() % 4)
		u.position = Vector2(1, -17)
		u.name = "umbrella"
		u.visible = raining()
		s.add_child(u)
	else:
		# Day 213: the ones without hold a newspaper over their heads and hurry.
		var p := Sprite2D.new()
		p.texture = _paper_texture()
		p.position = Vector2(0, -15)
		p.name = "paper"
		p.visible = raining()
		s.add_child(p)
	# Day 219: on sunny summer afternoons, to the 1920s, women carry a parasol.
	if kind == "" and lk.get("dress", false) and rng.randf() < 0.6:
		var ps := Sprite2D.new()
		ps.texture = _parasol_texture(rng.randi() % 4)
		ps.position = Vector2(2, -17)
		ps.name = "parasol"
		ps.visible = parasol_weather()
		s.add_child(ps)
	var w := {"node": s, "frames": frames, "path": [], "speed": rng.randf_range(26.0, 40.0), "anim": 0.0, "kind": kind}
	if kind == "reveller":
		w["speed"] = rng.randf_range(16.0, 24.0)
	elif kind == "patrol":
		w["speed"] = 22.0
	_new_errand(w, from)
	walkers.append(w)
	return w


func _new_errand(w: Dictionary, from: Vector2i) -> void:
	var to := _random_open()
	for tries in 6:
		if (to - from).length() > 10:
			break
		to = _random_open()
	w["path"] = world.find_path(from, to)


func _add_bird() -> void:
	var s := Sprite2D.new()
	s.texture = _bird_texture()
	var t := _random_open()
	s.position = _center(t) + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4))
	add_child(s)
	birds.append({"node": s, "home": s.position, "fly": 0.0, "peck": rng.randf() * 3.0})


func _add_animal(kind: String) -> void:
	var s := Sprite2D.new()
	s.texture = _animal_texture(kind, rng.randi() % 3)
	s.offset = Vector2(0, -3)
	s.position = _center(_animal_spot(kind))
	if kind != "duck":
		var sh := Pixel.shadow_node(1.0)
		sh.scale = Vector2(0.8, 0.8)
		s.add_child(sh)
	add_child(s)
	animals.append({"node": s, "kind": kind, "target": s.position, "wait": rng.randf_range(0.5, 4.0)})


## Where an animal of this kind goes next: ducks stay on the water, rats keep to the walls.
func _animal_spot(kind: String) -> Vector2i:
	if kind == "duck" and not water_tiles.is_empty():
		return water_tiles[rng.randi() % water_tiles.size()]
	if kind == "rat":
		for tries in 8:
			var t := _random_open()
			if world.scene.is_solid(t + Vector2i(0, -1)):
				return t
	return _random_open()


func _add_car() -> void:
	var vehicles: Array = cfg.get("vehicles", [])
	if vehicles.is_empty() or lanes.is_empty():
		return
	var v: Array = vehicles[rng.randi() % vehicles.size()]
	var kind := String(v[0])
	var size: Vector2i = StreetProps.SIZES.get(kind, Vector2i(2, 1))
	var img := Image.create(size.x * T, size.y * T, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	StreetProps.paint(kind, img, rng, int(v[1]))
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(img)
	var right := rng.randf() < 0.5
	s.flip_h = right   # the painted pictures face left
	var lane_y: float = lanes[rng.randi() % lanes.size()]
	var w_px: float = world.scene.width() * T
	s.position = Vector2(-size.x * T if right else w_px + size.x * T, lane_y - size.y * T * 0.5 + 6)
	add_child(s)
	var speed := rng.randf_range(34.0, 48.0) if kind in ["fiacre", "horse_omnibus", "cart"] else rng.randf_range(60.0, 85.0)
	if kind in ["bicycle", "triporteur"]:
		speed = rng.randf_range(28.0, 40.0)   # day 210: riders, slower than the cars
	cars.append({"node": s, "speed": speed if right else -speed, "kind": kind})


## Day 209: people at the café terraces by day: most in summer, few in winter or rain.
func terrace_share() -> float:
	var hour := Game.minute / 60
	if hour < 8 or hour >= 24:
		return 0.0
	var share: float = {"spring": 0.5, "summer": 0.8, "autumn": 0.35, "winter": 0.1}.get(String(Weather.season()).to_lower(), 0.4)
	if ["rain", "storm", "snow"].has(Game.weather):
		share *= 0.2
	return share


func _seat_terraces() -> void:
	for p in world.scene.props:
		if p.get("kind", "") != "terrace" or not world.scene.prop_in_era(p, Game.era_id):
			continue
		for seat in 3:
			if rng.randf() >= terrace_share():
				continue
			var s := Sprite2D.new()
			s.texture = Pixel.character_frames(random_look())[0]
			s.offset = Vector2(0, -6)
			s.scale = Vector2(1, 0.88)   # seated, behind the little tables
			s.position = Vector2(int(p["x"]) * T + 6 + seat * 14, int(p["y"]) * T + 10)
			s.flip_h = seat % 2 == 1
			add_child(s)
			# Day 214: something on the table in front of them, by era and hour.
			var drink := terrace_drink(rng.randf())
			var g := Sprite2D.new()
			g.texture = _drink_texture(drink)
			g.position = Vector2(-5 if seat % 2 == 1 else 5, 0)
			g.name = "drink"
			s.add_child(g)
			sitters.append({"node": s, "drink": drink})


## Day 214: what's on the café table: coffee in the morning; absinthe at the green hour until
## the 1915 ban; then pastis-coloured aperitifs, wine, beer, a citron pressé.
func terrace_drink(roll: float) -> String:
	var h := Game.minute / 60
	if h < 11:
		return "coffee" if roll < 0.8 else "croissant"
	var opts := ["wine", "beer", "coffee"]
	if int(Game.era_id) < 1915 and h >= 17 and h < 20:
		opts = ["absinthe", "absinthe", "wine", "beer"]
	elif int(Game.era_id) >= 1925:
		opts = ["wine", "beer", "coffee", "citron", "aperitif"]
	return opts[int(roll * opts.size()) % opts.size()]


var _drinks := {}


func _drink_texture(kind: String) -> ImageTexture:
	if _drinks.has(kind):
		return _drinks[kind]
	var img := Image.create(4, 5, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var glass := Color(0.85, 0.9, 0.92, 0.7)
	var c: Color = {"absinthe": Color(0.55, 0.85, 0.45), "wine": Color(0.5, 0.08, 0.15), "beer": Color(0.9, 0.7, 0.2),
		"citron": Color(0.95, 0.92, 0.5), "aperitif": Color(0.9, 0.75, 0.35), "coffee": Color(0.3, 0.18, 0.1), "croissant": Color(0.85, 0.6, 0.25)}.get(kind, glass)
	match kind:
		"coffee":
			for x in 4:
				img.set_pixel(x, 2, Color(0.95, 0.95, 0.95))
				img.set_pixel(x, 3, Color(0.95, 0.95, 0.95))
			img.set_pixel(1, 2, c)
			img.set_pixel(2, 2, c)
			img.set_pixel(0, 4, Color(0.85, 0.85, 0.85))
			img.set_pixel(3, 4, Color(0.85, 0.85, 0.85))
		"croissant":
			for x in 4:
				img.set_pixel(x, 3, c)
			img.set_pixel(1, 2, c.lightened(0.2))
			img.set_pixel(2, 2, c.lightened(0.2))
		_:
			for y in range(0, 5):
				img.set_pixel(1, y, glass)
				img.set_pixel(2, y, glass)
			for y in range(2, 5):
				img.set_pixel(1, y, c)
				img.set_pixel(2, y, c)
	_drinks[kind] = ImageTexture.create_from_image(img)
	return _drinks[kind]


## Day 209: at dusk in the gas-lamp eras, a lamplighter walks from lamp to lamp with his pole.
func _maybe_lamplighter() -> void:
	var hour := Game.minute / 60
	if not lamplighter.is_empty() or _lit_day == Game.day or not GAS_ERAS.has(Game.era_id) or hour < 18 or hour >= 20:
		return
	_lit_day = Game.day
	var stops: Array = []
	for t in open_tiles:
		if world.scene.tile_at(t.x, t.y + 1)[0] == "lamp" or world.scene.tile_at(t.x, t.y - 1)[0] == "lamp" or world.scene.tile_at(t.x + 1, t.y)[0] == "lamp":
			stops.append(t)
	if stops.is_empty():
		return
	stops.sort_custom(func(a, b): return a.x < b.x)
	var frames := Pixel.character_frames({"skin": "#e0b894", "hair": "#3a2a1a", "coat": "#3a4a6a", "hat": "#2a2a3a"})
	var s := Sprite2D.new()
	s.texture = frames[0]
	s.offset = Vector2(0, -6)
	s.position = _center(stops[0])
	var pole := Line2D.new()
	pole.points = PackedVector2Array([Vector2(4, -2), Vector2(9, -18)])
	pole.width = 1.0
	pole.default_color = Color(0.35, 0.25, 0.15)
	s.add_child(pole)
	add_child(s)
	lamplighter = {"node": s, "frames": frames, "stops": stops, "path": [], "anim": 0.0}


func _step_lamplighter(delta: float) -> void:
	_maybe_lamplighter()
	if lamplighter.is_empty():
		return
	var s: Sprite2D = lamplighter["node"]
	var path: Array = lamplighter["path"]
	if path.is_empty():
		var stops: Array = lamplighter["stops"]
		if stops.is_empty():
			s.queue_free()
			lamplighter = {}
			return
		var here := Vector2i(int(s.position.x / T), int(s.position.y / T))
		lamplighter["path"] = world.find_path(here, stops.pop_front())
		return
	var goal := _center(path[0])
	var to := goal - s.position
	if to.length() <= 30.0 * delta:
		s.position = goal
		path.pop_front()
	else:
		s.position += to.normalized() * 30.0 * delta
		s.flip_h = to.x < 0.0
		lamplighter["anim"] = float(lamplighter["anim"]) + delta
		s.texture = lamplighter["frames"][int(float(lamplighter["anim"]) * 5.0) % 2]


func _add_trade(kind: String) -> void:
	# A trader keeps to the edge of the street, next to a wall: a tile with something solid above.
	var spots: Array = open_tiles.filter(func(t): return world.scene.is_solid(t + Vector2i(0, -1)) and ["street", "pavement"].has(world.scene.tile_at(t.x, t.y)[0]) and not doorsteps.has(t))
	if spots.is_empty():
		spots = open_tiles
	var t: Vector2i = spots[rng.randi() % spots.size()]
	var look := random_look()
	if kind == "flowers":
		look["dress"] = true
		look["coat"] = _pick("dresses", "#5a3a3a")
	var s := Sprite2D.new()
	s.texture = Pixel.character_frames(look)[0]
	s.offset = Vector2(0, -6)
	s.position = _center(t)
	add_child(s)
	var p := Sprite2D.new()
	p.texture = _trade_texture(kind)
	p.position = Vector2(9, -2)
	s.add_child(p)
	trades.append({"node": s, "prop": p, "kind": kind, "anim": rng.randf() * 3.0, "tile": t})


## A line in the corner the first time you pass a trader in this scene.
func note_for(kind: String) -> String:
	if kind == "newsboy":   # day 211: he cries the morning's real headline
		var h: String = load("res://scripts/systems/press.gd").today()
		if h != "":
			return "A newsboy runs past with the papers, shouting: " + h
	return String(_static_cfg.get("trade_notes", {}).get(kind, ""))


func _step_trades(delta: float) -> void:
	var player_pos: Vector2 = world.player.position if world.player != null else Vector2(-999, -999)
	for tr in trades:
		tr["anim"] = float(tr["anim"]) + delta
		var p: Sprite2D = tr["prop"]
		var a := float(tr["anim"])
		match String(tr["kind"]):
			"organ_grinder", "accordion":
				p.scale.x = 1.0 + sin(a * 4.0) * 0.12   # the bellows, the crank
			"guitarist":
				p.rotation = sin(a * 5.0) * 0.08
			"chestnuts":
				p.modulate = Color(1, 0.9 + sin(a * 6.0) * 0.1, 0.85)
			"knife_grinder":
				p.modulate = Color(1, 1, 1) if int(a * 8.0) % 2 == 0 else Color(1, 0.92, 0.8)   # the wheel and the sparks
			"newsboy":
				p.position.y = -2 + (1 if int(a * 4.0) % 2 == 0 else 0)   # he can't keep still
			"goatherd":
				p.position.x = 9 + sin(a * 1.5) * 2.0   # the goat won't stand still either
			"four_seasons", "water_carrier":
				p.position.y = -2 + (1 if int(a * 2.0) % 2 == 0 else 0)
			"newspapers":
				(tr["node"] as Sprite2D).flip_h = int(a / 2.0) % 2 == 0   # turning to call out
		var kind := String(tr["kind"])
		if not _noted.has(kind) and (tr["node"] as Sprite2D).position.distance_to(player_pos) < 40.0:
			var fresh := _worth_saying(kind)
			_noted[kind] = true
			var line := note_for(kind)
			if line != "" and fresh:
				Events.toast.emit(line)
			if kind == "organ_grinder" and get_node_or_null("/root/Audio") != null:
				get_node("/root/Audio").play_sfx("barrel_organ")   # day 228: he turns the handle as you pass


func raining() -> bool:
	return ["rain", "storm"].has(Game.weather)


var _rain_was := false


## Day 210: umbrellas go up when the rain starts and down when it stops.
func _check_umbrellas() -> void:
	var r := raining()
	if r == _rain_was:
		return
	_rain_was = r
	for w in walkers:
		var u = (w["node"] as Node).get_node_or_null("umbrella")
		if u != null:
			u.visible = r
		var p = (w["node"] as Node).get_node_or_null("paper")
		if p != null:
			p.visible = r


## Day 213: caught in the rain without an umbrella, people walk faster.
func hurry(w: Dictionary) -> float:
	if w.get("kind", "") == "child":
		return 1.0 + 0.3 * sin(float(w.get("anim", 0.0)) * 4.0)   # running, stopping, running
	if raining() and w.get("kind", "") == "" and (w["node"] as Node).get_node_or_null("umbrella") == null:
		return 1.8
	return 1.0


var _paper: ImageTexture = null


func _paper_texture() -> ImageTexture:
	if _paper != null:
		return _paper
	var img := Image.create(9, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.9, 0.88, 0.8))
	for x in range(1, 8, 2):
		img.set_pixel(x, 1, Color(0.45, 0.45, 0.45))
		img.set_pixel(x, 2, Color(0.55, 0.55, 0.55))
	for x in 9:
		img.set_pixel(x, 3, Color(0.7, 0.68, 0.6))
	_paper = ImageTexture.create_from_image(img)
	return _paper


func _process(delta: float) -> void:
	if world == null or open_tiles.is_empty() or Game.ui_lock > 0:
		return
	_check_umbrellas()
	_check_parasols()
	var ah := angling_hour()   # day 221: anglers pack up at dusk or when it rains
	for a in anglers:
		if is_instance_valid(a):
			a.visible = ah
	_step_trades(delta)
	_step_lamplighter(delta)
	_step_night(delta)
	_step_halles(delta)   # day 213
	_step_children(delta)
	_step_sweepers(delta)   # day 220
	_step_couples(delta)   # day 221
	_step_catherinettes(delta)   # day 236
	_step_postman(delta)   # day 224
	_step_sandwich(delta)   # day 231
	_step_boats(delta)
	_clear_rats()
	_step_walkers(delta)
	_step_birds(delta)
	_step_animals(delta)
	_step_cars(delta)


## Day 211: the night streets. After eleven, revellers weave home from the cabarets; from nine,
## once a night in each scene, two policemen walk their round (gardiens de la paix,
## the name since 1870, in the early eras; agents later).
const POLICE := {"1872": "#1e2438", "1874": "#1e2438", "1887": "#1e2438", "1925": "#232b40", "1929": "#232b40", "1947": "#232b40", "1971": "#2a3550"}
var _patrol_night := -1


func night_hour() -> bool:
	var h := Game.minute / 60
	return h >= 23 or h < 4


func police_word() -> String:
	return "gardiens de la paix" if int(Game.era_id) < 1900 else "agents"


func _step_night(delta: float) -> void:
	if open_tiles.is_empty():
		return
	var h := Game.minute / 60
	if night_hour():
		var n := walkers.filter(func(w): return w.get("kind", "") == "reveller").size()
		if n < 2 and rng.randf() < delta * 0.2:
			_add_walker(false, {}, "reveller")
		if int(Game.era_id) < 1971 and animals.filter(func(a): return a["kind"] == "rat").size() < 2 and rng.randf() < delta * 0.1:
			_add_animal("rat")   # day 211: the rats come out after dark
			_note_once("revellers", "Revellers weave home from the cabarets, singing something nobody can follow.")
	if (h >= 21 or h < 3) and _patrol_night != Game.day:
		_patrol_night = Game.day
		var look := {"coat": String(POLICE.get(Game.era_id, "#232b40")), "hat": "#15151e", "skin": "#e0bc9c", "hair": "#3a2a1a", "beard": int(Game.era_id) < 1900}
		var a := _add_walker(false, look, "patrol")
		var b := _add_walker(false, look, "patrol")
		(b["node"] as Sprite2D).position = (a["node"] as Sprite2D).position + Vector2(10, 2)
		b["path"] = (a["path"] as Array).duplicate()
		_note_once("patrol", ("Two %s walk their round in step, kepis straight." if int(Game.era_id) < 1900 else "Two %s walk their round in step, capes buttoned.") % police_word())


## Day 211: boats on the river: the steam bateaux-omnibus until the 1920s, working barges
## from the 1920s, the glass-roofed bateaux-mouches for the tourists in 1971.
func boat_kind() -> String:
	var y := int(Game.era_id)
	if y >= 1971:
		return ["bateau_mouche", "peniche"][rng.randi() % 2]
	if y >= 1925:
		return ["omnibus", "peniche", "peniche"][rng.randi() % 3] if y < 1930 else "peniche"
	return "omnibus"


func _step_boats(delta: float) -> void:
	if river_lanes.is_empty():
		return
	_boat_clock -= delta
	if _boat_clock <= 0.0 and boats.size() < 2:
		_boat_clock = rng.randf_range(18.0, 40.0)
		var kind := boat_kind()
		var s := Sprite2D.new()
		s.texture = _boat_texture(kind)
		var left := rng.randf() < 0.5
		var w_px: float = world.scene.width() * T
		s.position = Vector2(-50.0 if left else w_px + 50.0, float(river_lanes[rng.randi() % river_lanes.size()]))
		s.flip_h = left
		add_child(s)
		var speed := 22.0 if kind == "peniche" else 34.0
		boats.append({"node": s, "vel": Vector2(speed if left else -speed, 0), "kind": kind, "puff": 0.0})
		if kind == "omnibus":
			_note_once("omnibus", "A steam bateau-omnibus chugs past, crowded to the rails, for a few sous a stop.")
		elif kind == "bateau_mouche":
			_note_once("mouche", "A bateau-mouche slides by, its glass roof full of tourists and cameras.")
	var keep: Array = []
	for b in boats:
		var s: Sprite2D = b["node"]
		s.position += (b["vel"] as Vector2) * delta
		s.position.y += sin(float(b["puff"]) * 2.0) * 0.05
		b["puff"] = float(b["puff"]) + delta
		if s.position.x < -80.0 or s.position.x > world.scene.width() * T + 80.0:
			s.queue_free()
		else:
			keep.append(b)
	boats = keep


func _boat_texture(kind: String) -> ImageTexture:
	var img := Image.create(64, 20, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var put := func(x: int, y: int, w: int, h: int, c: Color) -> void:
		img.fill_rect(Rect2i(x, y, w, h), c)
	match kind:
		"omnibus":
			put.call(2, 12, 60, 5, Color(0.95, 0.95, 0.92))   # white hull
			put.call(4, 17, 56, 1, Color(0.2, 0.2, 0.22))
			put.call(10, 7, 40, 5, Color(0.55, 0.4, 0.25))   # the deck awning
			put.call(10, 6, 40, 1, Color(0.8, 0.2, 0.2))
			for x in range(12, 48, 4):
				put.call(x, 9, 2, 3, Color.from_hsv(float(x % 7) / 7.0, 0.4, 0.5))   # passengers
			put.call(30, 0, 4, 7, Color(0.12, 0.12, 0.12))   # the funnel
			put.call(29, 0, 6, 1, Color(0.8, 0.6, 0.2))
		"peniche":
			put.call(2, 10, 60, 7, Color(0.2, 0.2, 0.24))   # long black hull
			put.call(2, 10, 60, 1, Color(0.75, 0.62, 0.3))
			put.call(6, 11, 36, 4, Color(0.45, 0.35, 0.25))   # cargo under tarpaulin
			put.call(46, 4, 12, 6, Color(0.85, 0.82, 0.74))   # the wheelhouse
			put.call(48, 6, 3, 2, Color(0.25, 0.32, 0.45))
			put.call(53, 6, 3, 2, Color(0.25, 0.32, 0.45))
			put.call(8, 5, 1, 5, Color(0.3, 0.3, 0.3))   # washing line
			put.call(10, 6, 3, 3, Color(0.9, 0.85, 0.6))
			put.call(15, 6, 3, 3, Color(0.6, 0.75, 0.9))
		"bateau_mouche":
			put.call(1, 12, 62, 5, Color(0.9, 0.9, 0.95))
			put.call(3, 17, 58, 1, Color(0.3, 0.3, 0.35))
			put.call(6, 6, 52, 6, Color(0.55, 0.7, 0.8, 0.85))   # the glass roof
			for x in range(8, 56, 5):
				put.call(x, 8, 2, 3, Color.from_hsv(float(x % 9) / 9.0, 0.5, 0.7))   # tourists
			put.call(56, 9, 6, 3, Color(0.85, 0.2, 0.2))
	return ImageTexture.create_from_image(img)


func _clear_rats() -> void:
	if night_hour():
		return
	var keep: Array = []
	for a in animals:
		if a["kind"] == "rat":
			(a["node"] as Node).queue_free()
		else:
			keep.append(a)
	animals = keep


func _note_once(key: String, line: String) -> void:
	if _noted.has("night:" + key):
		return
	_noted["night:" + key] = true
	if _worth_saying(key):
		Events.toast.emit(line)


## Day 248: the street says a thing once a season. The anglers and the postman had the same line every
## morning of a life, and in every Paris. Kept with the life: Game.counters["said:<what>"] = the day.
const AGAIN_AFTER := 14

static func _worth_saying(what: String) -> bool:
	if Game.day <= 1:   # day 249: there's enough to read on the first day of a life
		return false
	var k := "said:" + what
	if Game.counters.has(k) and Game.day - int(Game.counters[k]) < AGAIN_AFTER:
		return false
	Game.counters[k] = Game.day
	return true


func _step_walkers(delta: float) -> void:
	for w in walkers:
		var s: Sprite2D = w["node"]
		var path: Array = w["path"]
		if path.is_empty():
			w["done"] = true
			continue
		var goal := _center(path[0])
		var to := goal - s.position
		var step := float(w["speed"]) * hurry(w) * delta
		if to.length() <= step:
			s.position = goal
			path.pop_front()
		else:
			s.position += to.normalized() * step
			s.flip_h = to.x < 0.0
		w["anim"] = float(w["anim"]) + delta
		s.texture = w["frames"][int(float(w["anim"]) * 5.0) % 2]
		if w.get("kind", "") == "reveller":
			s.offset.x = sin(float(w["anim"]) * 3.0) * 2.5   # day 211: weaving home
			s.rotation = sin(float(w["anim"]) * 1.7) * 0.12
	# Finished errands leave the street; new people arrive, as many as the hour allows.
	var keep: Array = []
	for w in walkers:
		if w.get("done", false):
			w["node"].queue_free()
		else:
			keep.append(w)
	walkers = keep
	if walkers.size() < target_passers() and rng.randf() < delta * 0.8:
		_add_walker(false)


func _step_birds(delta: float) -> void:
	var player_pos: Vector2 = world.player.position if world.player != null else Vector2(-999, -999)
	for b in birds:
		var s: Sprite2D = b["node"]
		if float(b["fly"]) > 0.0:
			b["fly"] = float(b["fly"]) - delta
			s.position += Vector2(30.0, -55.0) * delta
			s.modulate.a = clampf(float(b["fly"]) / 1.5, 0.0, 1.0)
			if float(b["fly"]) <= 0.0:
				# Land somewhere else on the street, a little later.
				b["home"] = _center(_random_open()) + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4))
				s.position = b["home"]
				s.modulate.a = 1.0
			continue
		if s.position.distance_to(player_pos) < 36.0:
			b["fly"] = 2.5
			continue
		b["peck"] = float(b["peck"]) - delta
		if float(b["peck"]) <= 0.0:
			b["peck"] = rng.randf_range(0.8, 3.0)
			s.position = (b["home"] as Vector2) + Vector2(rng.randf_range(-5, 5), rng.randf_range(-3, 3))
			s.flip_h = rng.randf() < 0.5


func _step_animals(delta: float) -> void:
	for a in animals:
		var s: Sprite2D = a["node"]
		var to: Vector2 = (a["target"] as Vector2) - s.position
		if to.length() > 2.0:
			var spd: float = {"dog": 28.0, "rat": 55.0, "duck": 8.0}.get(a["kind"], 16.0)
			s.position += to.normalized() * spd * delta
			s.flip_h = to.x < 0.0
			continue
		a["wait"] = float(a["wait"]) - delta
		if float(a["wait"]) <= 0.0:
			a["wait"] = rng.randf_range(2.0, 7.0) if a["kind"] == "cat" else rng.randf_range(1.0, 3.0)
			a["target"] = _center(_animal_spot(String(a["kind"])))


func _step_cars(delta: float) -> void:
	_car_clock -= delta
	if _car_clock <= 0.0:
		_car_clock = rng.randf_range(4.0, 9.0)
		if cars.size() < 3:
			_add_car()
	var w_px: float = world.scene.width() * T
	var keep: Array = []
	for c in cars:
		var s: Sprite2D = c["node"]
		s.position.x += float(c["speed"]) * delta
		if s.position.x < -80.0 or s.position.x > w_px + 80.0:
			s.queue_free()
		else:
			keep.append(c)
	cars = keep


# --- little pictures -----------------------------------------------------------------

## Day 237: one picture for all the pigeons of a colour, all the umbrellas of a pattern and so on.
## Painting a copy each made the phone draw them one by one, and re-paint them all in every scene.
static var _shared := {}


func _share(key: String, paint: Callable) -> ImageTexture:
	if not _shared.has(key):
		_shared[key] = paint.call()
	return _shared[key]


func _trade_texture(kind: String) -> ImageTexture:
	return _share("trade:%s:%s" % [kind, Game.era_id], _paint_trade.bind(kind))


func _paint_trade(kind: String) -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var put := func(x: int, y: int, w: int, h: int, c: Color) -> void:
		for yy in range(y, y + h):
			for xx in range(x, x + w):
				if xx >= 0 and yy >= 0 and xx < 12 and yy < 12:
					img.set_pixel(xx, yy, c)
	match kind:
		"organ_grinder":
			put.call(1, 3, 9, 6, Color(0.45, 0.22, 0.12))
			put.call(2, 4, 7, 2, Color(0.85, 0.7, 0.3))
			put.call(2, 9, 1, 3, Color(0.3, 0.2, 0.1))
			put.call(8, 9, 1, 3, Color(0.3, 0.2, 0.1))
			put.call(10, 4, 2, 1, Color(0.2, 0.2, 0.2))
		"accordion":
			put.call(1, 4, 3, 5, Color(0.7, 0.15, 0.15))
			for x in range(4, 9, 2):
				put.call(x, 4, 1, 5, Color(0.9, 0.9, 0.85))
				put.call(x + 1, 4, 1, 5, Color(0.2, 0.2, 0.2))
			put.call(9, 4, 2, 5, Color(0.7, 0.15, 0.15))
		"guitarist":
			put.call(1, 6, 5, 4, Color(0.75, 0.5, 0.25))
			put.call(5, 2, 1, 6, Color(0.3, 0.2, 0.1))
			put.call(3, 7, 1, 1, Color(0.15, 0.1, 0.05))
			put.call(0, 10, 6, 2, Color(0.4, 0.3, 0.2))   # the open case
		"chestnuts":
			put.call(2, 7, 8, 4, Color(0.25, 0.25, 0.28))
			put.call(3, 6, 6, 1, Color(0.95, 0.45, 0.15))
			for x in [3, 5, 7]:
				put.call(x, 5, 2, 1, Color(0.45, 0.25, 0.12))
			put.call(5, 1, 1, 3, Color(0.8, 0.8, 0.8, 0.6))   # smoke
		"newspapers":
			put.call(1, 3, 6, 8, Color(0.92, 0.9, 0.84))
			for y in [4, 6, 8]:
				put.call(2, y, 4, 1, Color(0.35, 0.35, 0.35))
		"chimney_sweep":
			put.call(2, 0, 1, 11, Color(0.15, 0.12, 0.1))   # the brush on its pole
			put.call(0, 0, 5, 2, Color(0.1, 0.1, 0.1))
			put.call(5, 6, 4, 4, Color(0.2, 0.18, 0.16))   # the soot bag
		"coco_seller":
			put.call(1, 2, 6, 9, Color(0.75, 0.6, 0.2))   # the brass fountain on his back
			put.call(2, 1, 4, 1, Color(0.9, 0.8, 0.4))
			put.call(7, 6, 3, 1, Color(0.8, 0.7, 0.3))   # the tap
			put.call(9, 7, 2, 2, Color(0.85, 0.85, 0.9))   # a cup
		"goatherd":
			put.call(0, 5, 8, 4, Color(0.92, 0.9, 0.85))   # a white goat
			put.call(7, 3, 3, 3, Color(0.92, 0.9, 0.85))
			put.call(8, 2, 1, 1, Color(0.4, 0.35, 0.3))   # horn
			put.call(1, 9, 1, 2, Color(0.4, 0.35, 0.3))
			put.call(6, 9, 1, 2, Color(0.4, 0.35, 0.3))
		"photographer":
			put.call(2, 1, 7, 5, Color(0.2, 0.15, 0.12))   # the box camera
			put.call(4, 2, 3, 3, Color(0.5, 0.55, 0.6))   # the lens
			put.call(3, 6, 1, 6, Color(0.4, 0.3, 0.2))   # the tripod
			put.call(7, 6, 1, 6, Color(0.4, 0.3, 0.2))
			put.call(5, 6, 1, 6, Color(0.4, 0.3, 0.2))
		"bread_woman":
			put.call(0, 4, 11, 3, Color(0.5, 0.38, 0.22))   # the basket
			for x in [1, 4, 7]:
				put.call(x, 1, 2, 6, Color(0.85, 0.62, 0.3))   # long loaves standing up
		"newsboy":
			put.call(1, 3, 8, 7, Color(0.9, 0.88, 0.8))   # a bundle of papers under his arm
			for y in [4, 6, 8]:
				put.call(2, y, 6, 1, Color(0.35, 0.35, 0.35))
			put.call(0, 2, 10, 1, Color(0.75, 0.72, 0.65))
		"knife_grinder":
			put.call(1, 9, 9, 1, Color(0.35, 0.25, 0.15))   # the barrow
			put.call(3, 4, 5, 5, Color(0.55, 0.55, 0.58))   # the wheel
			put.call(4, 5, 3, 3, Color(0.4, 0.4, 0.43))
			put.call(8, 3, 2, 1, Color(1.0, 0.85, 0.4))   # sparks
			put.call(9, 2, 1, 1, Color(1.0, 0.7, 0.3))
			put.call(2, 10, 2, 2, Color(0.25, 0.2, 0.12))
		"glazier":
			put.call(0, 0, 8, 10, Color(0.35, 0.25, 0.15))   # the frame
			put.call(1, 1, 6, 8, Color(0.75, 0.88, 0.95, 0.8))   # the panes
			put.call(1, 4, 6, 1, Color(0.6, 0.75, 0.85))
		"rag_picker":
			put.call(1, 2, 6, 8, Color(0.5, 0.4, 0.28))   # the basket
			put.call(2, 3, 4, 1, Color(0.62, 0.5, 0.35))
			put.call(2, 6, 4, 1, Color(0.62, 0.5, 0.35))
			put.call(9, 3, 1, 8, Color(0.3, 0.22, 0.12))   # the hook
			put.call(8, 3, 1, 1, Color(0.5, 0.5, 0.5))
		"water_carrier":
			put.call(0, 5, 4, 5, Color(0.45, 0.3, 0.15))   # two buckets on a yoke
			put.call(8, 5, 4, 5, Color(0.45, 0.3, 0.15))
			put.call(1, 5, 2, 1, Color(0.5, 0.65, 0.8))
			put.call(9, 5, 2, 1, Color(0.5, 0.65, 0.8))
			put.call(0, 3, 12, 1, Color(0.35, 0.25, 0.15))
		"coal_man":
			put.call(1, 2, 7, 8, Color(0.18, 0.17, 0.17))   # the sack
			put.call(2, 1, 5, 2, Color(0.12, 0.12, 0.12))
			put.call(3, 4, 1, 1, Color(0.35, 0.35, 0.35))
		"four_seasons":
			put.call(0, 6, 12, 3, Color(0.45, 0.32, 0.18))   # the cart
			put.call(1, 4, 3, 2, Color(0.9, 0.5, 0.15))   # oranges, cabbages, cherries
			put.call(4, 4, 3, 2, Color(0.35, 0.65, 0.3))
			put.call(8, 4, 3, 2, Color(0.8, 0.15, 0.2))
			put.call(1, 9, 2, 2, Color(0.25, 0.2, 0.12))
			put.call(9, 9, 2, 2, Color(0.25, 0.2, 0.12))
		"sketch_artist":
			put.call(2, 1, 7, 6, Color(0.95, 0.93, 0.88))   # the board on its easel
			put.call(4, 2, 3, 3, Color(0.4, 0.4, 0.4))
			put.call(3, 7, 1, 5, Color(0.4, 0.28, 0.15))
			put.call(7, 7, 1, 5, Color(0.4, 0.28, 0.15))
		"flowers":
			put.call(2, 7, 8, 4, Color(0.6, 0.45, 0.25))
			for i in 7:
				img.set_pixel(2 + (i * 3) % 8, 4 + (i * 5) % 3, [Color(0.6, 0.35, 0.75), Color(0.9, 0.3, 0.35), Color(0.95, 0.9, 0.95)][i % 3])
	return ImageTexture.create_from_image(img)


func parasol_weather() -> bool:
	var per := int(Data.weather.get("days_per_season", 14))
	var summer := int((Game.day - 1) / per) % 4 == 1
	var h := Game.minute / 60
	return summer and Game.weather == "clear" and h >= 11 and h < 18 and int(Game.era_id) <= 1929


var _parasol_was := false


func _check_parasols() -> void:
	var p := parasol_weather()
	if p == _parasol_was:
		return
	_parasol_was = p
	for w in walkers:
		var ps = (w["node"] as Node).get_node_or_null("parasol")
		if ps != null:
			ps.visible = p


var _parasols := {}


func _parasol_texture(variant: int) -> ImageTexture:
	if _parasols.has(variant):
		return _parasols[variant]
	var img := Image.create(14, 9, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c: Color = [Color(0.97, 0.95, 0.9), Color(0.95, 0.8, 0.82), Color(0.8, 0.88, 0.95), Color(0.95, 0.92, 0.7)][variant]
	for y in 3:
		for x in range(5 - y * 2, 9 + y * 2):
			if x >= 0 and x < 14:
				img.set_pixel(x, y + 1, c if (x + y) % 4 != 0 else c.darkened(0.08))
	for x in range(0, 14, 2):
		img.set_pixel(x, 4, Color(1, 1, 1))   # lace at the edge
	for y in range(4, 9):
		img.set_pixel(7, y, Color(0.75, 0.7, 0.6))
	_parasols[variant] = ImageTexture.create_from_image(img)
	return _parasols[variant]


func _umbrella_texture(variant: int) -> ImageTexture:
	return _share("umbrella:%d" % variant, _paint_umbrella.bind(variant))


func _paint_umbrella(variant: int) -> ImageTexture:
	var img := Image.create(16, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c: Color = [Color(0.1, 0.1, 0.12), Color(0.15, 0.2, 0.35), Color(0.45, 0.12, 0.15), Color(0.2, 0.3, 0.2)][variant]
	for y in 4:   # a dome, wider at the bottom
		for x in range(6 - y * 2, 10 + y * 2):
			if x >= 0 and x < 16:
				img.set_pixel(x, y + 1, c if (x + y) % 5 != 0 else c.lightened(0.15))
	for x in range(0, 16, 3):
		img.set_pixel(x, 5, c.darkened(0.3))   # the scalloped edge
	for y in range(5, 10):
		img.set_pixel(8, y, Color(0.3, 0.22, 0.12))   # the handle
	img.set_pixel(8, 0, c)
	return ImageTexture.create_from_image(img)


func _bird_texture() -> ImageTexture:
	var pale := rng.randf() < 0.7
	return _share("bird:%s" % pale, _paint_bird.bind(pale))


func _paint_bird(pale: bool) -> ImageTexture:
	var img := Image.create(7, 5, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var grey := Color(0.55, 0.56, 0.6) if pale else Color(0.35, 0.35, 0.4)
	for p in [Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)]:
		img.set_pixelv(p, grey)
	img.set_pixel(1, 1, grey.darkened(0.3))
	img.set_pixel(0, 1, Color(0.8, 0.6, 0.3))   # the beak
	img.set_pixel(2, 2, Color(0.4, 0.6, 0.5))   # a green sheen on the neck
	img.set_pixel(3, 4, Color(0.8, 0.4, 0.4))
	return ImageTexture.create_from_image(img)


func _animal_texture(kind: String, variant: int) -> ImageTexture:
	return _share("%s:%d" % [kind, variant], _paint_animal.bind(kind, variant))


func _paint_animal(kind: String, variant: int) -> ImageTexture:
	var img := Image.create(12, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var coat: Color = [Color(0.55, 0.38, 0.22), Color(0.2, 0.18, 0.16), Color(0.8, 0.75, 0.65)][variant]
	if kind == "duck":
		var body := Color(0.55, 0.42, 0.3) if variant != 0 else Color(0.6, 0.58, 0.55)
		for x in range(3, 10):
			for y in range(4, 7):
				img.set_pixel(x, y, body)
		img.set_pixel(9, 3, body)
		for p in [Vector2i(1, 2), Vector2i(2, 2), Vector2i(1, 3), Vector2i(2, 3)]:
			img.set_pixelv(p, Color(0.15, 0.45, 0.25) if variant == 0 else body.darkened(0.1))   # the drake's green head
		img.set_pixel(0, 3, Color(0.9, 0.7, 0.2))   # beak
		for x in range(2, 11):
			img.set_pixel(x, 7, Color(0.75, 0.82, 0.9, 0.6))   # a ripple
		return ImageTexture.create_from_image(img)
	if kind == "rat":
		for x in range(3, 8):
			img.set_pixel(x, 5, Color(0.35, 0.33, 0.32))
			img.set_pixel(x, 6, Color(0.35, 0.33, 0.32))
		img.set_pixel(2, 5, Color(0.4, 0.38, 0.37))
		img.set_pixel(1, 6, Color(0.5, 0.4, 0.4))   # nose
		for x in range(8, 12):
			img.set_pixel(x, 6, Color(0.55, 0.45, 0.45))   # the tail
		return ImageTexture.create_from_image(img)
	if kind == "dog":
		for x in range(3, 10):
			for y in range(3, 6):
				img.set_pixel(x, y, coat)
		for p in [Vector2i(1, 2), Vector2i(2, 2), Vector2i(1, 3), Vector2i(2, 3), Vector2i(0, 3), Vector2i(2, 1)]:
			img.set_pixelv(p, coat)
		for x in [3, 4, 8, 9]:
			img.set_pixel(x, 6, coat.darkened(0.2))
			img.set_pixel(x, 7, coat.darkened(0.2))
		img.set_pixel(10, 2, coat)
		img.set_pixel(11, 1, coat)
	else:
		for x in range(3, 9):
			for y in range(4, 6):
				img.set_pixel(x, y, coat)
		for p in [Vector2i(1, 3), Vector2i(2, 3), Vector2i(1, 4), Vector2i(2, 4), Vector2i(1, 2), Vector2i(2, 2)]:
			img.set_pixelv(p, coat)
		img.set_pixel(3, 6, coat)
		img.set_pixel(8, 6, coat)
		img.set_pixel(9, 3, coat)
		img.set_pixel(10, 2, coat)
		img.set_pixel(1, 3, Color(0.6, 0.8, 0.3))   # an eye
	return ImageTexture.create_from_image(img)
