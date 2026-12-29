extends RefCounted
## Day 240: what you see from where you stand, at eye level, for painting (systems/making.gd).
## Built from the scene's own data on the CPU: the ground lies in perspective; façades, props, trees
## and people stand on it; the sky, the light and the weather are the hour's. It works without a
## window, so tests can run it.
##   var cams := ViewComposer.cameras(scene, tile)               # where you could look
##   var v := ViewComposer.compose(scene, palette, cams[0], {"minute": 840, "weather": "clear"})
##   v.image, v.tags                                             # the picture, and what is in it

const Facades = preload("res://scripts/art/facades.gd")
const Props = preload("res://scripts/art/props.gd")
const Daylight = preload("res://scripts/world/daylight.gd")

const W := 160
const H := 112
const T := 16
const HORIZON := 44
const FOCAL := 84.0
const EYE := 43.0       # how high the eye is, in world pixels
const NEAREST := 22.0   # nothing closer than this is drawn
const TOO_CLOSE := 74.0   # things (not people) nearer than this are left out
const COMFORT := 150.0  # stand at least this far back from the nearest façade
const PAN := 88         # how far "a little to the left" is

## Drawn from above in the street, so here they lie on the ground.
const LYING := ["bridge", "rail_bridge", "japanese_bridge", "steps", "hopscotch", "pond", "boules", "veg_rows", "el_track"]
## Tiles with something standing on them: what lies under it, and what stands there.
const STANDING := {"tree": ["grass", "tree"], "bench": ["grass", "bench"], "lamp": ["street", "lamp"],
	"door": ["street", ""], "wall": ["street", ""], "roof": ["street", ""], "awning": ["street", ""], "inner_wall": ["boards", ""]}
const GREENERY := ["plane_tree", "poplar", "poplar_line", "willow", "olive_tree", "cypress", "umbrella_pine", "palm", "mimosa",
	"topiary", "flowerbed", "rose_arch", "hydrangea", "vine_row", "arbour"]
const VESSELS := ["peniche", "rowboat", "sailboat", "boat_studio", "trawler", "catalan_boat", "warship"]
const LAMPS := ["street_lamp", "terrace", "bar_neon"]
## What lies past the edge of the map.
const BEYOND := {"seine": "roofs", "latin_quarter": "roofs", "les_halles": "roofs", "marais": "roofs", "montparnasse": "roofs",
	"meurice": "roofs", "london": "roofs", "chicago": "roofs", "montmartre": "roofs", "brest": "sea", "cadaques": "sea", "riviera": "sea",
	"rozven": "sea", "vallauris": "hills", "academy": "wall", "backstage": "wall", "hospital": "wall", "printworks": "wall", "salesroom": "wall"}

static var _ground_key := ""
static var _ground: Image
static var _lamp: Image
static var _bench: Image


static func beyond(scene_id: String) -> String:
	return String(BEYOND.get(scene_id, "hills"))


# --- where to look ----------------------------------------------------------------------------------

## The ways you could look from tile `at`, the best first: {x, y, look} in world pixels; look is -1
## up the map (north) and 1 down it.
static func cameras(scene: RefCounted, at: Vector2i) -> Array:
	var up := _interest(scene, at, -1)
	var down := _interest(scene, at, 1)
	var out: Array = []
	for look: int in ([-1, 1] if up >= down else [1, -1]):
		if beyond(scene.id) == "wall" and look == 1:
			continue   # indoors there's only one way to face
		for pan: int in [0, -PAN, PAN]:
			var x := clampi(at.x * T + 8 + pan * (-look), 2 * T, scene.width() * T - 2 * T)
			var twin := false
			for c in out:
				if c["look"] == look and absi(int(c["x"]) - x) < 40:
					twin = true
			if not twin:
				out.append({"x": x, "y": at.y * T + 10, "look": look})
	return out


## How much there is to paint in one direction.
static func _interest(scene: RefCounted, at: Vector2i, look: int) -> float:
	var s := 0.0
	var worth := {"water": 2.0, "lilies": 3.0, "wheat": 3.0, "poppies": 3.0, "flowers": 2.0, "tree": 2.0, "wall": 1.0, "roof": 0.6, "sand": 0.8}
	for k in range(1, 11):
		for dx in range(-6, 7):
			var t := Vector2i(at.x + dx, at.y + k * look)
			if t.x < 0 or t.y < 0 or t.x >= scene.width() or t.y >= scene.height():
				continue
			s += float(worth.get(scene.tile_at(t.x, t.y)[0], 0.15)) / (1.0 + k * 0.15)
	for p in scene.props:
		var dy := (int(p["y"]) - at.y) * look
		if dy > 0 and dy < 11 and absi(int(p["x"]) - at.x) < 7 and scene.prop_in_era(p, Game.era_id):
			s += 2.0
	return s


# --- the picture ---------------------------------------------------------------------------------------

## opts: minute, weather, season, seed, people [{image, x, y}] (x the middle, y the feet, world pixels),
## light (the colour the world is multiplied by), lamps 0..1, lit 0..1 (share of windows lit).
static func compose(scene: RefCounted, pal: Dictionary, cam: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var minute := int(opts.get("minute", 14 * 60))
	var weather := String(opts.get("weather", "clear"))
	var lamps := float(opts.get("lamps", Daylight.lamps(minute)))
	var light: Color = opts.get("light", Daylight.sky(minute))
	var lit := float(opts.get("lit", Facades.window_share(minute)))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(opts.get("seed", int(cam["x"]) * 7 + int(cam["y"]) * 13 + minute / 60))
	var look := int(cam["look"])
	var cx := float(cam["x"])
	var kind := beyond(scene.id)
	var era: String = Game.era_id
	var back := 36.0
	var front := _nearest_front(scene, cx, float(cam["y"]), look, era)
	if front > 0.0 and front + back < COMFORT:
		back = COMFORT - front   # step back until the house fits
	var eye_y := float(cam["y"]) - look * back
	var skies := sky_colours(minute, weather)
	var world := Image.create(W, H, false, Image.FORMAT_RGBA8)   # everything but the sky
	world.fill(Color(0, 0, 0, 0))
	var haze: Color = (skies[1] as Color).lerp(Color(0.72, 0.74, 0.78), 0.3)
	var edge: float = eye_y if look < 0 else scene.height() * T - eye_y
	if kind == "wall":
		edge = _wall_ahead(scene, cam, eye_y)
	_draw_beyond(world, kind, edge, pal, haze, rng, minute, weather)
	var seen := _draw_ground(world, scene, pal, cx, eye_y, look, edge, kind)
	var items := _items(scene, pal, lit, era, eye_y, look, opts.get("people", []), edge)
	var glows: Array = []
	var tags := _draw_items(world, items, cx, look, weather, haze, glows)
	_light(world, light, lamps, glows)
	var out := Image.create(W, H, false, Image.FORMAT_RGBA8)
	_draw_sky(out, skies, minute, weather, rng)
	out.blend_rect(world, Rect2i(0, 0, W, H), Vector2i.ZERO)
	_draw_weather(out, weather, rng)
	for k in seen:
		if int(seen[k]) >= 14:
			match String(k):
				"water": tags["water"] = true
				"lilies":
					tags["water"] = true
					tags["flowers"] = true
				"grass", "path": tags["fields"] = true
				"wheat", "poppies": tags["fields"] = true
				"flowers": tags["flowers"] = true
				"sand": tags["sea"] = true
				"boards", "stage": tags["indoors"] = true
	if kind == "sea":
		tags["sea"] = true
	if int(tags.get("_people", 0)) >= 3:
		tags["people"] = true
	if int(tags.get("_trees", 0)) >= 2:
		tags["trees"] = true
	if int(tags.get("_houses", 0)) >= 1:
		tags["street"] = true
	for k in ["_people", "_trees", "_houses"]:
		tags.erase(k)
	return {"image": out, "tags": tags.keys(), "horizon": HORIZON}


## Colours at the top and the foot of the sky.
static func sky_colours(minute: int, weather: String) -> Array:
	var m := Daylight.equivalent(minute)
	var keys := [
		[0, "#101a3c", "#26345e"], [300, "#22305c", "#6a5a78"], [360, "#6a78a8", "#f0b896"], [450, "#8fb4d8", "#f6dcb8"],
		[560, "#86b6e0", "#dfeaea"], [1050, "#86b0dc", "#ece2c8"], [1140, "#7a86b8", "#f6b06a"], [1200, "#4a4a86", "#e07a5a"],
		[1260, "#262f66", "#6a4a78"], [1320, "#141e46", "#2c3866"], [1440, "#101a3c", "#26345e"]]
	var top := Color(keys[0][1])
	var foot := Color(keys[0][2])
	for i in range(1, keys.size()):
		if m <= int(keys[i][0]):
			var t := float(m - int(keys[i - 1][0])) / float(int(keys[i][0]) - int(keys[i - 1][0]))
			top = Color(keys[i - 1][1]).lerp(Color(keys[i][1]), t)
			foot = Color(keys[i - 1][2]).lerp(Color(keys[i][2]), t)
			break
	var grey := {"rain": 0.72, "snow": 0.6, "fog": 0.8, "cloudy": 0.48, "storm": 0.85}
	var g := float(grey.get(weather, 0.0))
	if g > 0.0:
		var l := (top.get_luminance() + foot.get_luminance()) / 2.0
		var cloud := Color(l * 0.95, l * 0.99, l * 1.06)
		top = top.lerp(cloud, g)
		foot = foot.lerp(cloud.lightened(0.14), g)
	return [top, foot]


static func _draw_sky(img: Image, skies: Array, minute: int, weather: String, rng: RandomNumberGenerator) -> void:
	var top: Color = skies[0]
	var foot: Color = skies[1]
	for y in H:
		img.fill_rect(Rect2i(0, y, W, 1), top.lerp(foot, clampf(float(y) / HORIZON, 0.0, 1.0)))
	var m := Daylight.equivalent(minute)
	var dark := Daylight.lamps(minute)
	var clear := weather == "clear" or weather == "heat" or weather == ""
	if dark > 0.75 and clear:
		for i in 46:
			img.set_pixel(rng.randi_range(0, W - 1), rng.randi_range(0, HORIZON - 6), Color(0.95, 0.93, 0.8).lerp(top, rng.randf_range(0.0, 0.6)))
		_disc(img, rng.randi_range(24, W - 24), 13, 5, Color(0.98, 0.95, 0.82))
	elif clear and ((m > 345 and m < 470) or (m > 1080 and m < 1215)):
		_disc(img, rng.randi_range(40, W - 40), HORIZON - 9, 5, Color(1.0, 0.86, 0.55))   # the sun, low
	var n: int = {"clear": 4, "heat": 1}.get(weather, 11)
	for i in n:
		var x := rng.randi_range(-10, W)
		var y := rng.randi_range(3, int(HORIZON * 0.66))
		var cw := rng.randi_range(16, 46) + (20 if n > 8 else 0)
		var c := foot.lightened(0.35) if n <= 8 else foot.darkened(rng.randf_range(0.0, 0.12))
		for k in 4:   # a cloud is four strips, flat underneath
			var inset: int = [0, 2, 6, 13][k]
			var strip := Image.create(maxi(1, cw - inset * 2), 1, false, Image.FORMAT_RGBA8)
			strip.fill(Color(c, 0.62 - 0.08 * k))
			img.blend_rect(strip, Rect2i(0, 0, strip.get_width(), 1), Vector2i(x + inset, y - k))


static func _disc(img: Image, cx: int, cy: int, r: int, c: Color) -> void:
	for y in range(-r, r + 1):
		var half := int(sqrt(float(r * r - y * y)))
		img.fill_rect(Rect2i(cx - half, cy + y, half * 2 + 1, 1), c)


# --- past the edge of the map -----------------------------------------------------------------------------

static func _row_of(d: float) -> int:
	return roundi(HORIZON + FOCAL * EYE / maxf(1.0, d))


static func _draw_beyond(img: Image, kind: String, edge: float, pal: Dictionary, haze: Color, rng: RandomNumberGenerator, minute: int, weather: String) -> void:
	var foot := mini(H, _row_of(maxf(edge, 30.0)))
	var s := FOCAL / maxf(edge, 30.0)
	match kind:
		"wall":   # indoors: the far wall, a dado and a picture or two
			var wall := Color(pal.get("inner_wall", "#4a3a3a")).lightened(0.16)
			img.fill_rect(Rect2i(0, 0, W, foot), wall)
			var dado := int(20.0 * s)
			img.fill_rect(Rect2i(0, foot - dado, W, dado), wall.darkened(0.28))
			img.fill_rect(Rect2i(0, foot - dado, W, 1), wall.lightened(0.18))
			var x := rng.randi_range(8, 26)
			while x < W - 10:
				var pw := rng.randi_range(10, 20)
				var ph := rng.randi_range(9, 15)
				var py := maxi(3, foot - dado - ph - rng.randi_range(6, 14))
				img.fill_rect(Rect2i(x, py, pw, ph), Color(0.62, 0.48, 0.24))
				img.fill_rect(Rect2i(x + 1, py + 1, pw - 2, ph - 2), Color.from_hsv(rng.randf(), 0.32, rng.randf_range(0.28, 0.6)))
				x += pw + rng.randi_range(10, 34)
		"sea":
			var sea := Color(pal.get("water", "#3a5a80"))
			for y in range(HORIZON, foot + 1):
				img.fill_rect(Rect2i(0, y, W, 1), sea.lerp(haze, 0.42 * (1.0 - float(y - HORIZON) / maxf(1.0, foot - HORIZON))))
			for i in 26:
				img.fill_rect(Rect2i(rng.randi_range(0, W), rng.randi_range(HORIZON + 1, maxi(HORIZON + 1, foot)), rng.randi_range(2, 6), 1), haze.lightened(0.2))
		"roofs":   # more of the city, going blue with distance
			img.fill_rect(Rect2i(0, HORIZON - 1, W, foot - HORIZON + 2), Color(pal.get("street", "#6b6560")).lerp(haze, 0.45))
			for layer in 2:
				var ls := s * (0.62 if layer == 0 else 1.0)
				var base := HORIZON + 2 if layer == 0 else foot
				var x := -rng.randi_range(0, 14)
				while x < W:
					var bw := maxi(6, int(rng.randf_range(38.0, 74.0) * ls))
					var bh := maxi(5, int(rng.randf_range(44.0, 72.0) * ls))
					var wall := Color(pal.get("wall", "#c8b89a")).lerp(Color.from_hsv(rng.randf_range(0.05, 0.12), 0.25, 0.75), 0.5).lerp(haze, 0.62 if layer == 0 else 0.34)
					var roof := Color(pal.get("roof", "#5a6070")).lerp(haze, 0.55 if layer == 0 else 0.3)
					img.fill_rect(Rect2i(x, base - bh, bw, bh), wall)
					img.fill_rect(Rect2i(x + 1, base - bh - maxi(2, bh / 5), bw - 2, maxi(2, bh / 5)), roof)
					img.fill_rect(Rect2i(x + bw / 3, base - bh - maxi(3, bh / 4) - 1, 2, 3), roof.darkened(0.2))
					if layer == 1:
						for wy in range(base - bh + 3, base - 4, maxi(4, int(12.0 * ls))):
							for wx in range(x + 2, x + bw - 2, maxi(3, int(10.0 * ls))):
								img.fill_rect(Rect2i(wx, wy, maxi(1, int(5.0 * ls)), maxi(2, int(7.0 * ls))), wall.darkened(0.35))
					x += bw + (rng.randi_range(2, 7) if rng.randf() < 0.2 else 0)
		_:   # hills, and a line of poplars
			var green := Color(pal.get("grass", "#4f7a3a"))
			for layer in 3:
				var c := green.lerp(haze, float([0.72, 0.5, 0.22][layer]))
				var f1 := rng.randf_range(0.02, 0.05)
				var p1 := rng.randf_range(0.0, 6.0)
				var tall := float([11.0, 7.0, 3.0][layer])
				for x in W:
					var up := int(tall * (0.6 + 0.4 * sin(x * f1 + p1)) + 1.5 * sin(x * f1 * 3.1 + p1))
					img.fill_rect(Rect2i(x, HORIZON + layer - up, 1, up + foot - HORIZON + 1), c)
			var px := rng.randi_range(6, 30)
			var leaf := Color(pal.get("tree", "#2f5a2a")).lerp(haze, 0.3)
			while px < W:
				var ph := rng.randi_range(6, 12)
				img.fill_rect(Rect2i(px, HORIZON + 3 - ph, 1, ph), leaf)   # tapered: one side stands higher
				img.fill_rect(Rect2i(px + 1, HORIZON + 5 - ph, 1, ph - 2), leaf.darkened(0.12))
				px += rng.randi_range(4, 7) if rng.randf() < 0.7 else rng.randi_range(18, 40)
	if weather == "fog" and kind != "wall":
		_veil(img, haze, 0.55, foot + 2)


## A thin veil of haze over everything drawn so far, down to row `foot`.
static func _veil(img: Image, haze: Color, strength: float, foot: int) -> void:
	for y in range(0, mini(H, foot)):
		for x in W:
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				img.set_pixel(x, y, c.lerp(Color(haze, 1.0), strength))


# --- the ground -----------------------------------------------------------------------------------------------

static func _bare_tile(scene: RefCounted, x: int, y: int) -> Array:
	var t: Array = scene.tile_at(x, y)
	return [STANDING[t[0]][0], 0] if STANDING.has(t[0]) else t


static func ground_image(scene: RefCounted, pal: Dictionary) -> Image:
	var key := "%s|%s|%s" % [scene.id, Game.era_id, JSON.stringify(pal)]
	if key == _ground_key and _ground != null:
		return _ground
	_ground = Pixel.ground_image(scene.width(), scene.height(), pal, func(x: int, y: int) -> Array: return _bare_tile(scene, x, y))
	for p in scene.props:
		if LYING.has(String(p["kind"])) and scene.prop_in_era(p, Game.era_id):
			var tex: Image = Props.texture(String(p["kind"]), pal, int(p.get("variant", 0))).get_image()
			_ground.blend_rect(tex, Rect2i(Vector2i.ZERO, tex.get_size()), Vector2i(int(p["x"]), int(p["y"])) * T)
	_ground_key = key
	return _ground


## Lays the ground in perspective, a row at a time. Returns how much of each kind of tile is seen.
static func _draw_ground(img: Image, scene: RefCounted, pal: Dictionary, cx: float, eye_y: float, look: int, edge: float, kind: String) -> Dictionary:
	var ground := ground_image(scene, pal)
	var full := ground.get_width()
	var seen := {}
	for y in range(HORIZON + 1, H):
		var d := FOCAL * EYE / float(y - HORIZON)
		if d > edge:
			continue
		var s := FOCAL / d
		var wy := int(eye_y + look * d)
		if wy < 0 or wy >= ground.get_height():
			continue
		var span := maxi(1, int(W / s))
		var x0 := int(cx - span / 2.0)
		var strip := Image.create(span, 1, false, Image.FORMAT_RGBA8)
		strip.fill(ground.get_pixel(clampi(x0, 0, full - 1), wy))   # past the sides it carries on
		if x0 + span > full:
			strip.fill_rect(Rect2i(maxi(0, full - x0), 0, span, 1), ground.get_pixel(full - 1, wy))
		var from := maxi(0, x0)
		var n := mini(full, x0 + span) - from
		if n > 0:
			strip.blit_rect(ground, Rect2i(from, wy, n, 1), Vector2i(from - x0, 0))
		strip.resize(W, 1, Image.INTERPOLATE_NEAREST)
		if look > 0:
			strip.flip_x()
		img.blit_rect(strip, Rect2i(0, 0, W, 1), Vector2i(0, y))
		if y % 6 == 0:
			for k in range(0, W, 12):
				var wx := int(cx + (k - W / 2.0) / s * -look)
				if wx >= 0 and wx < full:
					var t := String(_bare_tile(scene, wx / T, wy / T)[0])
					seen[t] = int(seen.get(t, 0)) + 1
	if kind == "wall":
		seen["boards"] = 99
	return seen


## Indoors: how far to the first wall ahead.
static func _wall_ahead(scene: RefCounted, cam: Dictionary, eye_y: float) -> float:
	var tx := clampi(int(cam["x"]) / T, 0, scene.width() - 1)
	for ty in range(int(cam["y"]) / T - 1, -1, -1):
		if scene.tile_at(tx, ty)[0] == "inner_wall":
			return maxf(60.0, eye_y - (ty + 1) * T)
	return maxf(60.0, eye_y)


# --- what stands on it --------------------------------------------------------------------------------------------

## The distance from the painter to the nearest façade they'd be looking straight at, or -1.
static func _nearest_front(scene: RefCounted, cx: float, y: float, look: int, era: String) -> float:
	var best := -1.0
	for b in scene.buildings:
		if b.has("eras") and not b["eras"].has(era):
			continue
		var base := float((int(b["y"]) + int(b["h"])) * T if look < 0 else int(b["y"]) * T)
		var d := (base - y) * look
		if d > 0.0 and absf((int(b["x"]) + int(b["w"]) / 2.0) * T - cx) < int(b["w"]) * T * 0.5 + 40.0 and (best < 0.0 or d < best):
			best = d
	return best


static func _items(scene: RefCounted, pal: Dictionary, lit: float, era: String, eye_y: float, look: int, people: Array, edge: float) -> Array:
	var out: Array = []
	var houses: Array = []
	for b in scene.buildings:
		if b.has("eras") and not b["eras"].has(era):
			continue
		var base := float((int(b["y"]) + int(b["h"])) * T if look < 0 else int(b["y"]) * T)
		var d := (base - eye_y) * look
		if d > NEAREST:
			houses.append([b, d])
			out.append({"d": d, "x": (int(b["x"]) + int(b["w"]) / 2.0) * T, "tex": Facades.building(b, pal, lit), "is": "house", "shop": String(b.get("shop", "")) != ""})
	for p in scene.props:
		var kind := String(p["kind"])
		if LYING.has(kind) or not scene.prop_in_era(p, era):
			continue
		var size: Vector2i = Props.size_of(kind)
		var px := (int(p["x"]) + size.x / 2.0) * T
		var py := float((int(p["y"]) + size.y) * T)
		var d := (py - eye_y) * look
		var up := 0.0
		var on_wall := false
		for hs in houses:   # posters and plaques hang on their house
			var b: Dictionary = hs[0]
			if px > int(b["x"]) * T and px < (int(b["x"]) + int(b["w"])) * T and py > int(b["y"]) * T and py <= (int(b["y"]) + int(b["h"])) * T:
				on_wall = true
				if look < 0:
					up = float((int(b["y"]) + int(b["h"])) * T) - py
					d = float(hs[1]) - 0.5
		if d <= NEAREST or d > edge + 60.0 or (on_wall and look > 0):
			continue
		var it := {"d": d, "x": px, "up": up, "tex": Props.texture(kind, pal, int(p.get("variant", 0))), "is": kind}
		out.append(it)
	for y in scene.height():
		var d: float = ((y + 1) * T - 3 - eye_y) * look
		if d <= NEAREST or d > edge:
			continue
		for x in scene.width():
			var t := String(scene.tile_at(x, y)[0])
			if STANDING.has(t) and String(STANDING[t][1]) != "":
				out.append({"d": d + (x % 3) * 0.1, "x": x * T + 8.0, "tex": _standing(String(STANDING[t][1]), pal, x + y), "is": STANDING[t][1]})
	for q in people:
		var d := (float(q["y"]) - eye_y) * look
		if d > NEAREST + 14.0:
			out.append({"d": d, "x": float(q["x"]), "tex": q["image"], "is": String(q.get("is", "person"))})
	out.sort_custom(func(a, b): return float(a["d"]) > float(b["d"]))
	return out


static func _standing(what: String, pal: Dictionary, variant: int):
	match what:
		"tree":
			return Props.texture("plane_tree", pal, variant % 4)
		"lamp":
			if _lamp == null:
				_lamp = Image.create(9, 36, false, Image.FORMAT_RGBA8)
				_lamp.fill_rect(Rect2i(4, 9, 1, 27), Color(0.11, 0.11, 0.13))
				_lamp.fill_rect(Rect2i(3, 33, 3, 3), Color(0.11, 0.11, 0.13))
				_lamp.fill_rect(Rect2i(2, 2, 5, 7), Color(1.0, 0.85, 0.52))
				_lamp.fill_rect(Rect2i(1, 1, 7, 1), Color(0.11, 0.11, 0.13))
				_lamp.fill_rect(Rect2i(3, 0, 3, 1), Color(0.11, 0.11, 0.13))
			return _lamp
		_:
			if _bench == null:
				_bench = Image.create(22, 12, false, Image.FORMAT_RGBA8)
				_bench.fill_rect(Rect2i(0, 1, 22, 2), Color(0.45, 0.31, 0.19))
				_bench.fill_rect(Rect2i(0, 4, 22, 3), Color(0.52, 0.36, 0.22))
				for x in [2, 18]:
					_bench.fill_rect(Rect2i(x, 7, 2, 5), Color(0.15, 0.15, 0.17))
			return _bench


## Draws from the farthest to the nearest. Haze settles between the layers.
static func _draw_items(img: Image, items: Array, cx: float, look: int, weather: String, haze: Color, glows: Array) -> Dictionary:
	var tags := {}
	var veils: Array = [[420.0, 0.16], [260.0, 0.10]]
	if weather == "fog":
		veils = [[420.0, 0.4], [270.0, 0.34], [190.0, 0.3], [130.0, 0.24], [96.0, 0.14]]
	elif weather == "rain" or weather == "snow" or weather == "storm":
		veils = [[420.0, 0.26], [260.0, 0.16], [170.0, 0.08]]
	for it in items:
		var d := float(it["d"])
		while not veils.is_empty() and d < float(veils[0][0]):
			_veil(img, haze, float(veils[0][1]), _row_of(float(veils[0][0])))
			veils.pop_front()
		var s := FOCAL / d
		var sx := W / 2.0 + (float(it["x"]) - cx) * s * -look
		var tex = it["tex"]
		var size := Vector2i(tex.get_size())
		var sw := maxi(1, roundi(size.x * s))
		var sh := maxi(1, roundi(size.y * s))
		if sh < 2 or sx + sw / 2.0 < 0.0 or sx - sw / 2.0 > W:
			continue
		if d < TOO_CLOSE and String(it["is"]) != "person" and String(it["is"]) != "with" and String(it["is"]) != "animal":
			continue   # a lamp-post at your elbow would fill the picture
		var pic: Image = (tex as Image if tex is Image else (tex as Texture2D).get_image()).duplicate()   # it gets resized
		if pic.get_format() != Image.FORMAT_RGBA8:
			pic.convert(Image.FORMAT_RGBA8)
		pic.resize(sw, sh, Image.INTERPOLATE_NEAREST)
		var at := Vector2i(roundi(sx - sw / 2.0), _row_of(d) - sh - int(float(it.get("up", 0.0)) * s))
		var what := String(it["is"])
		if what == "person" or GREENERY.has(what) or what == "tree":   # a soft shadow at the foot
			var sd := Image.create(maxi(2, int(sw * 0.7)), maxi(1, int(2.0 * s)), false, Image.FORMAT_RGBA8)
			sd.fill(Color(0.05, 0.04, 0.09, 0.3))
			img.blend_rect(sd, Rect2i(Vector2i.ZERO, sd.get_size()), Vector2i(roundi(sx - sd.get_width() / 2.0), _row_of(d) - 1))
		img.blend_rect(pic, Rect2i(0, 0, sw, sh), at)
		var inside := sx > 6 and sx < W - 6
		if what == "person" and inside:
			tags["_people"] = int(tags.get("_people", 0)) + 1
		elif what == "house":
			tags["_houses"] = int(tags.get("_houses", 0)) + 1
			if it.get("shop", false):
				glows.append([Vector2(sx, at.y + sh - 8.0 * s), 46.0 * s, Color(1.0, 0.72, 0.42), 0.75])
		elif what == "tree" or GREENERY.has(what):
			tags["_trees"] = int(tags.get("_trees", 0)) + 1
		elif VESSELS.has(what) and inside:
			tags["boats"] = true
		if what == "lamp" or LAMPS.has(what):
			tags["lamps"] = true
			glows.append([Vector2(sx, at.y + 5.0 * s), 52.0 * s, Color(1.0, 0.82, 0.5), 1.0])
	return tags


# --- light and weather -----------------------------------------------------------------------------------------------

## Multiplies the world by the hour's light, with warm pools where the lamps are.
static func _light(img: Image, light: Color, lamps: float, glows: Array) -> void:
	if light.is_equal_approx(Color.WHITE) and lamps <= 0.0:
		return
	var small := Image.create(W / 4, H / 4, false, Image.FORMAT_RGBF)
	small.fill(light)
	if lamps > 0.0:
		for g in glows:
			var at: Vector2 = (g[0] as Vector2) / 4.0
			var r := maxf(2.0, float(g[1]) / 4.0)
			var c: Color = g[2]
			for y in range(maxi(0, int(at.y - r)), mini(H / 4, int(at.y + r) + 1)):
				for x in range(maxi(0, int(at.x - r)), mini(W / 4, int(at.x + r) + 1)):
					var k := 1.0 - Vector2(x + 0.5, y + 0.5).distance_to(at) / r
					if k > 0.0:
						k = k * k * float(g[3]) * lamps
						var was := small.get_pixel(x, y)
						small.set_pixel(x, y, Color(minf(1.25, was.r + c.r * k), minf(1.2, was.g + c.g * k), minf(1.1, was.b + c.b * k)))
	small.resize(W, H, Image.INTERPOLATE_BILINEAR)
	for y in H:
		for x in W:
			var c := img.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var l := small.get_pixel(x, y)
			if lamps > 0.0 and c.r > 0.88 and c.g > 0.68 and c.b < 0.62:
				l = l.lerp(Color.WHITE, 0.85 * lamps)   # a lit window or a flame keeps its own light
			img.set_pixel(x, y, Color(minf(1.0, c.r * l.r), minf(1.0, c.g * l.g), minf(1.0, c.b * l.b), c.a))


static func _draw_weather(img: Image, weather: String, rng: RandomNumberGenerator) -> void:
	match weather:
		"rain", "storm":
			var line := Image.create(1, 1, false, Image.FORMAT_RGBA8)
			line.fill(Color(0.82, 0.88, 0.96, 0.34))
			for i in (150 if weather == "rain" else 260):
				var x := rng.randi_range(0, W + 6)
				var y := rng.randi_range(-4, H)
				for k in rng.randi_range(4, 8):
					img.blend_rect(line, Rect2i(0, 0, 1, 1), Vector2i(x - k / 3, y + k))
		"snow":
			for i in 190:
				var big := 2 if rng.randf() < 0.18 else 1
				img.fill_rect(Rect2i(rng.randi_range(0, W), rng.randi_range(0, H), big, big), Color(0.97, 0.98, 1.0))


# --- the people about ----------------------------------------------------------------------------------------------------

## Everyone and everything moving in the world at this moment, for compose()'s "people".
static func people_in(world: Node) -> Array:
	var out: Array = []
	if world == null:
		return out
	for n in world.npc_nodes:
		if is_instance_valid(n) and n.visible:
			_take_sprites(n, world, out, "person")
	if world.pet != null and is_instance_valid(world.pet):
		_take_sprites(world.pet, world, out, "animal")
	var sl: Node = world.street_life
	for list in [[sl.walkers, "person"], [sl.sitters, "person"], [sl.trades, "person"], [sl.animals, "animal"], [sl.cars, "traffic"], [sl.boats, "peniche"]]:
		for q in list[0]:
			if is_instance_valid(q["node"]) and q["node"].visible:
				_take_sprites(q["node"], world, out, String(list[1]))
	return out


static func _take_sprites(n: Node, world: Node, out: Array, what: String) -> void:
	if n.name == &"shadow":
		return
	if n is Sprite2D and n.texture != null and n.visible:
		var s := n as Sprite2D
		var img := s.texture.get_image()
		if img != null:
			if s.flip_h:
				img = img.duplicate()
				img.flip_x()
			var at: Vector2 = s.global_position - (world as Node2D).global_position + s.offset
			var size := Vector2(s.texture.get_size())
			if not s.centered:
				at += size / 2.0
			out.append({"image": img, "x": at.x, "y": at.y + size.y / 2.0, "is": what})
			what = "with"   # what they carry doesn't count as another person
	for c in n.get_children():
		if c is Node2D and c.visible:
			_take_sprites(c, world, out, what)
