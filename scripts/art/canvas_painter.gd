extends RefCounted
## Day 240: turns a view into a painting, a stroke at a time, so you can watch it being made.
##   var p := CanvasPainter.new()
##   p.begin(view, "broken", {"seed": 4, "vigour": 1.0, "horizon": 44, "focus": Rect2i()})
##   p.work(6000)        # a few milliseconds of work a frame, until p.done
##   p.canvas            # the Image
## Each manner is a general technique of its time (broken colour, divided dots, parallel patches…).
## None of them copies anyone's picture. "vigour" is the painter's state: fed and rested covers the
## canvas; hungry or worn out leaves it bare in places, with the colours gone to mud.

const MANNERS := ["smooth", "broken", "rope", "dots", "planes", "flat", "facets", "dream", "naive"]
const BARE := Color(0.84, 0.785, 0.667)   # primed canvas
const INK := Color(0.13, 0.11, 0.17)
const FULL := 160.0 * 112.0

var view: Image
var canvas: Image
var done := true
var w := 0
var h := 0
var vigour := 1.0
var cover := 1.0       # how much of the canvas gets painted
var horizon := 0       # row where the ground begins; 0 for portraits and still lifes
var focus := Rect2i()  # a face: painted last, with a small brush
var rng := RandomNumberGenerator.new()

var _soft2: Image
var _soft3: Image
var _soft6: Image
var _grey := PackedByteArray()
var _jobs: Array = []      # [Callable taking an index, how many]
var _i := 0
var _total := 0
var _worked := 0
var _order: Array = []     # dot or patch positions, shuffled
var _colours: Array = []   # the palette of the flat manners
var _which := PackedByteArray()
var _nearest := {}
var _flow := Vector3.ZERO


func begin(picture: Image, manner: String, opts: Dictionary = {}) -> void:
	view = picture.duplicate()
	if view.get_format() != Image.FORMAT_RGBA8:
		view.convert(Image.FORMAT_RGBA8)
	w = view.get_width()
	h = view.get_height()
	rng.seed = int(opts.get("seed", 1))
	vigour = clampf(float(opts.get("vigour", 1.0)), 0.0, 1.0)
	cover = 0.28 + 0.72 * vigour
	horizon = int(opts.get("horizon", 0))
	focus = opts.get("focus", Rect2i())
	canvas = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_soft2 = _soft(2)
	_soft3 = _soft(3)
	_soft6 = _soft(6)
	var g: Image = _soft3.duplicate() if manner != "pencil" else _soft2.duplicate()
	g.convert(Image.FORMAT_L8)
	_grey = g.get_data()
	_jobs.clear()
	_order.clear()
	_colours.clear()
	_nearest.clear()
	_i = 0
	_worked = 0
	_prime()
	match manner:
		"broken": _begin_broken()
		"rope": _begin_rope()
		"dots": _begin_dots()
		"planes": _begin_planes()
		"flat": _begin_flat()
		"facets": _begin_facets()
		"dream": _jobs.append([_dream_row, h])
		"naive": _begin_naive()
		"pencil": _jobs.append([_pencil_row, h])   # a page of the sketchbook, not a manner
		_: _jobs.append([_smooth_row, h])
	_total = 0
	for j in _jobs:
		_total += int(j[1])
	done = false


## Paints for about `budget` microseconds; with none given, to the end.
func work(budget: int = 1 << 50) -> void:
	var until := Time.get_ticks_usec() + budget
	while not _jobs.is_empty():
		var job: Array = _jobs[0]
		var stroke: Callable = job[0]
		var n := int(job[1])
		while _i < n:
			stroke.call(_i)
			_i += 1
			_worked += 1
			if _i % 8 == 0 and Time.get_ticks_usec() >= until:
				return
		_jobs.pop_front()
		_i = 0
	done = true


## 0..1, for a progress line.
func share() -> float:
	return 1.0 if done or _total <= 0 else float(_worked) / float(_total)


# --- helpers ------------------------------------------------------------------------------------

## Blurred by shrinking and enlarging, which the engine does natively.
func _soft(k: int) -> Image:
	var im: Image = view.duplicate()
	im.resize(maxi(1, w / k), maxi(1, h / k), Image.INTERPOLATE_LANCZOS)
	im.resize(w, h, Image.INTERPOLATE_CUBIC)
	return im


## A number of strokes for this canvas, fewer when the painter is worn out.
func _count(n: int) -> int:
	return int(n * cover * float(w * h) / FULL)


## Worn out, the brush misses whole streaks of the canvas (not single points).
func _missed(x: int, y: int) -> bool:
	if vigour >= 0.45:
		return false
	return sin(x * 0.13 + y * 0.9) + sin(x * 0.047 - y * 0.55 + 1.7) + 0.5 * sin(x * 0.31 + y * 2.3) > 0.35 + vigour * 3.4


func _prime() -> void:
	canvas.fill(BARE)
	for i in int(700.0 * float(w * h) / FULL):
		canvas.set_pixel(rng.randi_range(0, w - 1), rng.randi_range(0, h - 1), BARE.darkened(rng.randf_range(0.0, 0.08)))


func _touch(c: Color, hue: float, sat: float, val: float, sj: float = 0.07, vj: float = 0.07) -> Color:
	return Color.from_hsv(fposmod(c.h + rng.randf_range(-hue, hue), 1.0),
		clampf(c.s * sat + rng.randf_range(-sj, sj), 0.0, 1.0),
		clampf(c.v * val + rng.randf_range(-vj, vj), 0.0, 1.0))


func _box(x: int, y: int, bw: int, bh: int, c: Color) -> void:
	canvas.fill_rect(Rect2i(x, y, bw, bh), c)


## One stroke centred on (x, y). A ridged one catches the light along its upper edge.
func _dab(x: float, y: float, a: float, length: float, bw: int, c: Color, ridge: bool = false) -> void:
	var n := maxi(1, int(length / maxf(1.0, bw * 0.7)))
	var step := Vector2(cos(a), sin(a)) * length / n
	var p := Vector2(x, y) - Vector2(cos(a), sin(a)) * length / 2.0 - Vector2(bw, bw) / 2.0
	var hi := c.lightened(0.16)
	var lo := c.darkened(0.2)
	for k in n + 1:
		var px := roundi(p.x)
		var py := roundi(p.y)
		_box(px, py, bw, bw, c)
		if ridge:
			_box(px, py, bw, 1, hi)
			_box(px, py + bw - 1, bw, 1, lo)
		p += step


## Strokes follow an edge where there is one, otherwise the given direction.
func _along(x: int, y: int, otherwise: float, least: int) -> float:
	var cx := clampi(x, 2, w - 3)
	var cy := clampi(y, 2, h - 3)
	var i := cy * w + cx
	var gx := _grey[i + 2] - _grey[i - 2]
	var gy := _grey[i + 2 * w] - _grey[i - 2 * w]
	return atan2(gx, -gy) if absi(gx) + absi(gy) > least else otherwise


func _add_focus(n: int, bw: int) -> void:
	if focus.has_area():
		_jobs.append([_focus_stroke.bind(bw), int(n * cover)])


## The face again, with a small brush, from the sharp view.
func _focus_stroke(_k: int, bw: int) -> void:
	var x := rng.randi_range(focus.position.x, focus.end.x - 1)
	var y := rng.randi_range(focus.position.y, focus.end.y - 1)
	if x < 0 or y < 0 or x >= w or y >= h:
		return
	var c := Vector2(focus.get_center())
	if pow((x - c.x) / (focus.size.x / 2.0), 2.0) + pow((y - c.y) / (focus.size.y / 2.0), 2.0) > rng.randf_range(0.75, 1.0):
		return   # an oval, with no hard edge to it
	_dab(x, y, _along(x, y, 0.2, 20), 2.5, bw, _touch(view.get_pixel(x, y), 0.012, 0.7 + 0.45 * vigour, 0.86 + 0.18 * vigour, 0.04, 0.04))


# --- broken colour: small separate touches, water and air ------------------------------------------

func _begin_broken() -> void:
	_jobs.append([_broken_stroke.bind(_soft6, 11.0, 4), _count(900)])
	_jobs.append([_broken_stroke.bind(_soft3, 7.0, 2), _count(2100)])
	_jobs.append([_broken_stroke.bind(view, 4.0, 2), _count(2300)])
	_add_focus(760, 1)


func _broken_stroke(_k: int, src: Image, length: float, bw: int) -> void:
	var x := rng.randi_range(0, w - 1)
	var y := rng.randi_range(0, h - 1)
	var a := _along(x, y, (0.0 if y > horizon else -0.25) + rng.randfn(0.0, 0.25), 26)
	_dab(x, y, a, length * rng.randf_range(0.7, 1.3), bw,
		_touch(src.get_pixel(x, y), 0.03, 0.65 + 0.5 * vigour, 0.80 + 0.26 * vigour, 0.10, 0.08))


# --- ropes of paint: thick ridged strokes that follow a current --------------------------------------

func _begin_rope() -> void:
	_flow = Vector3(rng.randf_range(0.05, 0.08), rng.randf_range(0.07, 0.11), rng.randf_range(0.0, 6.0))
	_jobs.append([_rope_stroke.bind(_soft6, 13.0, 4), _count(800)])
	_jobs.append([_rope_stroke.bind(_soft3, 10.0, 3), _count(2000)])
	_jobs.append([_rope_stroke.bind(view, 7.0, 2), _count(1500)])
	_add_focus(1150, 1)


func _current(x: float, y: float) -> float:
	if y < horizon:
		return sin(x * _flow.x + _flow.z) + cos(y * _flow.y * 1.6 + x * 0.03) * 0.9
	return sin(x * 0.05 + _flow.z) * 0.35 + 0.08


func _rope_stroke(_k: int, src: Image, length: float, bw: int) -> void:
	var x := rng.randi_range(0, w - 1)
	var y := rng.randi_range(0, h - 1)
	var a := _along(x, y, _current(x, y) + rng.randfn(0.0, 0.12), 34)
	var c := _touch(src.get_pixel(x, y), 0.022, 0.70 + 0.75 * vigour, 0.80 + 0.27 * vigour, 0.10, 0.09)
	_dab(x, y, a, length * 0.6, bw, c, true)
	var x2 := x + cos(a) * length * 0.5   # the stroke bends with the current
	var y2 := y + sin(a) * length * 0.5
	_dab(x2, y2, a + (_current(x2, y2) - _current(x, y)) * 0.8, length * 0.55, bw, c, true)


# --- divided dots: pure colours side by side, mixed by the eye ----------------------------------------

func _begin_dots() -> void:
	for y in h / 2:
		for x in w / 2:
			_order.append(Vector2i(x * 2 + rng.randi_range(0, 1), y * 2 + rng.randi_range(0, 1)))
	_shuffle(_order)
	_jobs.append([_dots_under, int(_count(900) * vigour)])
	_jobs.append([_dot, int(_order.size() * (0.40 + 0.60 * vigour))])
	_add_focus(900, 1)


func _dots_under(_k: int) -> void:
	var x := rng.randi_range(0, w - 1)
	var y := rng.randi_range(0, h - 1)
	_dab(x, y, 0.0, 6.0, 3, _touch(_soft6.get_pixel(x, y), 0.02, 0.55 + 0.5 * vigour, 0.88 + 0.2 * vigour))


func _dot(k: int) -> void:
	var p: Vector2i = _order[k]
	var x := mini(w - 1, p.x)
	var y := mini(h - 1, p.y)
	var c := _soft2.get_pixel(x, y)
	var sat := 0.70 + 0.65 * vigour
	var val := 0.86 + 0.22 * vigour
	var r := rng.randf()
	if r < 0.13:   # a touch of the opposite colour, as light as what it sits beside
		c = Color.from_hsv(fposmod(c.h + 0.5 + rng.randf_range(-0.04, 0.04), 1.0), clampf(c.s * 0.75 + 0.12, 0.0, 1.0), clampf(c.v * val, 0.0, 1.0))
	elif r < 0.50:
		c = _touch(c, 0.075, sat * 1.25, val * 1.05)
	else:
		c = _touch(c, 0.02, sat, val)
	_box(x, y, 2, 2, c)


func _shuffle(list: Array) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = list[i]
		list[i] = list[j]
		list[j] = t


# --- patches: parallel strokes that build the thing like a wall -----------------------------------------

func _begin_planes() -> void:
	for y in range(-2, h, 8):
		for x in range(-2, w, 10):
			_order.append(Vector2i(x, y))
	_shuffle(_order)
	var n := int(_order.size() * (0.45 + 0.55 * vigour))
	_jobs.append([_patch.bind(_soft3, 14, 12), n])
	_jobs.append([_patch.bind(_soft2, 9, 8), n])
	_jobs.append([_broken_stroke.bind(view, 4.0, 2), _count(520)])   # a few touches to find the edges again
	_add_focus(700, 1)
	_jobs.append([_contour_row, h])


func _patch(k: int, src: Image, pw: int, ph: int) -> void:
	var p: Vector2i = _order[k if pw > 10 else _order.size() - 1 - k]
	var x := p.x + rng.randi_range(-3, 3)
	var y := p.y + rng.randi_range(-3, 3)
	var c := src.get_pixel(clampi(x + pw / 2, 0, w - 1), clampi(y + ph / 2, 0, h - 1))
	var warm := rng.randf_range(-1.0, 1.0)   # each patch leans warm or cool
	c = Color(clampf(c.r * (1.0 + 0.10 * warm), 0.0, 1.0), c.g, clampf(c.b * (1.0 - 0.12 * warm), 0.0, 1.0))
	var a := (-1.05 if y + ph / 2 < horizon or horizon == 0 else -0.5) + rng.randfn(0.0, 0.10)
	for i in range(0, pw, 2):
		_dab(x + i, y + ph / 2.0, a, ph * rng.randf_range(0.8, 1.1), 2,
			_touch(c.lightened(0.05) if i % 4 == 0 else c.darkened(0.05), 0.012, 0.70 + 0.45 * vigour, 0.84 + 0.20 * vigour, 0.05, 0.04))


## Outlines stated, broken off and stated again.
func _contour_row(y: int) -> void:
	if y < 1 or y >= h - 1:
		return
	for x in range(1, w - 1):
		var i := y * w + x
		if absi(_grey[i + 1] - _grey[i - 1]) + absi(_grey[i + w] - _grey[i - w]) > 44 and rng.randf() < 0.5 * vigour:
			canvas.set_pixel(x, y, canvas.get_pixel(x, y).lerp(Color(0.08, 0.10, 0.20), 0.5))


# --- flat colour and a dark line, like a poster -------------------------------------------------------

func _begin_flat() -> void:
	_choose_colours(10, 0.80 + 0.70 * vigour, 0.86 + 0.20 * vigour)
	_which.resize(w * h)
	_jobs.append([_flat_row, h])
	_jobs.append([_line_row, h])
	_jobs.append([_spatter, int(_count(420) * vigour)])


## A handful of colours from the view itself, each as unlike the others as possible.
func _choose_colours(n: int, sat: float, val: float) -> void:
	var seen: Array = []
	for y in range(3, h, 7):
		for x in range(3, w, 7):
			seen.append(_soft2.get_pixel(x, y))
	var picked: Array = [seen[seen.size() / 2]]
	while picked.size() < n:
		var best := -1.0
		var far: Color = seen[0]
		for c: Color in seen:
			var d := 9.0
			for p: Color in picked:
				d = minf(d, _apart(c, p))
			if d > best:
				best = d
				far = c
		if best < 0.004:
			break
		picked.append(far)
	# settle each colour on the middle of what it stands for
	for turn in 2:
		var sums: Array = []
		for p in picked:
			sums.append([Vector3.ZERO, 0])
		for c: Color in seen:
			var i := _closest(picked, c)
			sums[i][0] += Vector3(c.r, c.g, c.b)
			sums[i][1] += 1
		for i in picked.size():
			if int(sums[i][1]) > 0:
				var m: Vector3 = sums[i][0] / float(sums[i][1])
				picked[i] = Color(m.x, m.y, m.z)
	_colours = []
	for p: Color in picked:
		_colours.append([p, _touch(p, 0.015, sat, val, 0.04, 0.04)])


static func _apart(a: Color, b: Color) -> float:
	var r := a.r - b.r
	var g := a.g - b.g
	var u := a.b - b.b
	return r * r * 0.9 + g * g * 1.4 + u * u * 0.8


static func _closest(list: Array, c: Color) -> int:
	var best := 0
	var least := 9.0
	for i in list.size():
		var d := _apart(list[i], c)
		if d < least:
			least = d
			best = i
	return best


func _colour_at(x: int, y: int) -> int:
	var c := _soft2.get_pixel(x, y)
	var key := (int(c.r * 31.0) << 10) | (int(c.g * 31.0) << 5) | int(c.b * 31.0)
	if not _nearest.has(key):
		var least := 9.0
		var best := 0
		for i in _colours.size():
			var d := _apart(_colours[i][0], c)
			if d < least:
				least = d
				best = i
		_nearest[key] = best
	return int(_nearest[key])


func _flat_row(y: int) -> void:
	for x in w:
		var i := _colour_at(x, y)
		_which[y * w + x] = i
		if not _missed(x, y):
			canvas.set_pixel(x, y, _colours[i][1])


func _line_row(y: int) -> void:
	if y >= h - 1:
		return
	for x in w - 1:
		var i := y * w + x
		var here := int(_which[i])
		for j in [int(_which[i + 1]), int(_which[i + w])]:
			if j != here and absf((_colours[here][1] as Color).get_luminance() - (_colours[j][1] as Color).get_luminance()) > 0.09 and rng.randf() < 0.6 + 0.4 * vigour:
				_box(x, y, 2 if rng.randf() < 0.35 else 1, 1, INK)
				break


func _spatter(_k: int) -> void:
	var x := rng.randi_range(0, w - 1)
	var y := rng.randi_range(0, h - 1)
	var c := canvas.get_pixel(x, y)
	if c.get_luminance() < 0.47:
		canvas.set_pixel(x, y, c.lightened(0.22))


# --- plain bright shapes, as someone who never took a lesson ---------------------------------------------

func _begin_naive() -> void:
	_choose_colours(16, 1.05 + 0.15 * vigour, 0.98 + 0.14 * vigour)
	_which.resize(w * h)
	_jobs.append([_flat_row, h])
	if horizon > 0:
		_jobs.append([_leaf, _count(280)])
	_add_focus(420, 1)


func _leaf(_k: int) -> void:
	var x := rng.randi_range(0, w - 1)
	var y := rng.randi_range(0, h - 1)
	var c := view.get_pixel(x, y)
	if c.g > c.r and c.g > c.b:
		_box(x, y, 2, 2, c.lightened(0.28))
		_box(x, y + 2, 2, 1, c.darkened(0.2))


# --- smooth, glazed and brown, as the School teaches ----------------------------------------------------------

func _smooth_row(y: int) -> void:
	var fy := (y - h / 2.0) / (h / 2.0)
	for x in w:
		if _missed(x, y):
			continue
		var c := _soft2.get_pixel(x, y).lerp(view.get_pixel(x, y), 0.45)
		var fx := (x - w / 2.0) / (w / 2.0)
		var corner := clampf(1.14 - 0.42 * (fx * fx + fy * fy), 0.4, 1.15)
		var k := 0.75 + 0.18 * vigour
		canvas.set_pixel(x, y, Color(
			clampf(((c.r - 0.47) * k + 0.44) * corner * 1.04 + 0.055, 0.0, 1.0),
			clampf(((c.g - 0.47) * k + 0.44) * corner * 0.93 + 0.03, 0.0, 1.0),
			clampf(((c.b - 0.47) * k + 0.44) * corner * 0.74, 0.0, 1.0)))


# --- the sketchbook: soft pencil on cream paper ---------------------------------------------------------------

func _pencil_row(y: int) -> void:
	for x in w:
		var i := y * w + x
		var l := int(_grey[i])
		var dark := 0.0
		if x > 0 and y > 0 and x < w - 1 and y < h - 1:
			dark = clampf(float(absi(_grey[i + 1] - _grey[i - 1]) + absi(_grey[i + w] - _grey[i - w]) - 12) / 52.0, 0.0, 1.0)
		if l < 128 and (x + y) % 4 == 0:
			dark = maxf(dark, 0.42)
		if l < 78 and (x - y + 400) % 4 == 0:
			dark = maxf(dark, 0.5)
		dark *= rng.randf_range(0.72, 1.0)
		canvas.set_pixel(x, y, Color(0.93, 0.89, 0.79).lerp(Color(0.27, 0.25, 0.27), dark * 0.85))


# --- facets: the thing seen from several sides at once ----------------------------------------------------------

func _begin_facets() -> void:
	_jobs.append([_facet_under, h])
	_jobs.append([_facet, int(78.0 * cover * float(w * h) / FULL)])
	if focus.has_area():
		_jobs.append([_facet_on_face, 9])


func _facet_under(y: int) -> void:
	for x in w:
		if _missed(x, y):
			continue
		canvas.set_pixel(x, y, _stone(_soft3.get_pixel(x, y), 0.55).darkened(0.08))


## Colour drained towards ochre and grey.
static func _stone(c: Color, share_drained: float) -> Color:
	var l := c.get_luminance()
	return c.lerp(Color(clampf(l * 1.05, 0.0, 1.0), clampf(l * 0.97, 0.0, 1.0), clampf(l * 0.84, 0.0, 1.0)), share_drained)


func _facet(_k: int) -> void:
	_shard(Vector2(rng.randf_range(0, w), rng.randf_range(0, h)), rng.randf_range(7.0, 17.0), rng.randf_range(5.0, 13.0), 7.0)


func _facet_on_face(_k: int) -> void:
	_shard(Vector2(rng.randf_range(focus.position.x, focus.end.x), rng.randf_range(focus.position.y, focus.end.y)), rng.randf_range(6.0, 11.0), rng.randf_range(4.0, 9.0), 4.0)


## One tilted plane: the view shifted a little, shaded from edge to edge, with a hard dark side.
func _shard(at: Vector2, half_w: float, half_h: float, shift: float) -> void:
	var a: float = [0.0, 0.55, -0.55, 1.05, -1.05, PI / 2.0][rng.randi_range(0, 5)] + rng.randfn(0.0, 0.08)
	var ca := cos(a)
	var sa := sin(a)
	var ox := int(rng.randf_range(-shift, shift))
	var oy := int(rng.randf_range(-shift, shift))
	var cut := rng.randf_range(0.2, 1.4)
	var light := rng.randf_range(0.84, 1.16)
	var r := int(ceilf(half_w + half_h))
	for y in range(maxi(0, int(at.y) - r), mini(h, int(at.y) + r + 1)):
		for x in range(maxi(0, int(at.x) - r), mini(w, int(at.x) + r + 1)):
			var u := (x - at.x) * ca + (y - at.y) * sa
			var v := (y - at.y) * ca - (x - at.x) * sa
			if absf(u) > half_w or absf(v) > half_h or u / half_w + v / half_h > cut:
				continue   # a corner is cut off
			var c := _stone(_soft2.get_pixel(clampi(x + ox, 0, w - 1), clampi(y + oy, 0, h - 1)), 0.40)
			if u < -half_w + 1.1 or v > half_h - 1.0:
				c = c.darkened(0.52)
			else:
				var s := light * (0.80 + 0.42 * (u + half_w) / (2.0 * half_w))
				c = Color(clampf(c.r * s, 0.0, 1.0), clampf(c.g * s, 0.0, 1.0), clampf(c.b * s, 0.0, 1.0))
			canvas.set_pixel(x, y, c)


# --- dream: a plain that never ends, long shadows, things gone soft ---------------------------------------------------

func _dream_row(y: int) -> void:
	var hz := horizon if horizon > 0 else int(h * 0.66)
	for x in w:
		if _missed(x, y):
			continue
		var ground: Color
		if y < hz:
			ground = Color(0.36, 0.54, 0.69).lerp(Color(0.96, 0.84, 0.59), float(y) / hz)
		else:
			ground = Color(0.89, 0.75, 0.47).lerp(Color(0.59, 0.38, 0.23), float(y - hz) / (h - hz))
		var sag := 5.0 * sin(x * 0.09 + 1.0) + 4.0 * sin(x * 0.21)
		var sy := clampi(int(y - sag * maxf(0.0, (y - hz * 0.6) / h) * 2.0), 0, h - 1)
		var c := _soft2.get_pixel(x, sy)
		if horizon == 0:   # a sitter, or things on a table: the wall behind them is gone
			var wall := _soft2.get_pixel(1, sy)
			if absf(c.r - wall.r) + absf(c.g - wall.g) + absf(c.b - wall.b) > 0.14:
				ground = c.lerp(ground, 0.12)
			canvas.set_pixel(x, y, ground)
			continue
		var sky := _soft2.get_pixel(x, 2)
		if y < hz + int(h * 0.24) and (absf(c.get_luminance() - sky.get_luminance()) > 0.10 or absf(c.h - sky.h) > 0.16):
			ground = ground.lerp(c, 0.84)
		elif y >= hz:   # every upright thing throws a shadow to the right, far too long
			var back := (y - hz) * 2
			var foot := _soft2.get_pixel(clampi(x - back, 0, w - 1), clampi(hz - 3, 0, h - 1))
			if x - back >= 0 and absf(foot.get_luminance() - sky.get_luminance()) > 0.12:
				ground = ground.darkened(0.26)
		canvas.set_pixel(x, y, ground)
