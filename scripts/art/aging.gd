extends RefCounted
## Day 241: what the years do to a picture: varnish goes yellow, paint cracks, corners go, damp gets
## in, and some of it falls off. Used when something of yours turns up in a later year, and for the
## canvas in the junk at the start (ui/prologue.gd).

const BARE := Color(0.66, 0.56, 0.42)
const CRACK := Color(0.16, 0.12, 0.09)


## A copy of `img` after `years`; `wear` 0..1 is how badly it was kept.
static func age(img: Image, years: int, seed_value: int, wear: float = 0.4) -> Image:
	var out: Image = img.duplicate()
	if out.get_format() != Image.FORMAT_RGBA8:
		out.convert(Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var w := out.get_width()
	var h := out.get_height()
	var old := clampf(years / 100.0, 0.0, 1.0)
	var stain := Vector3(rng.randf_range(0.1, 0.9) * w, rng.randf_range(0.5, 1.0) * h, rng.randf_range(0.18, 0.34) * w)
	for y in h:
		for x in w:
			var c := out.get_pixel(x, y)
			var l := c.get_luminance()
			c = c.lerp(Color(l * 1.02, l * 0.92, l * 0.68), 0.36 * old + 0.14 * wear)
			var d := Vector2(x - stain.x, (y - stain.y) * 1.3).length() / stain.z
			if d < 1.0:
				c = c.darkened(0.20 * wear + (0.16 * wear if d > 0.88 else 0.0))   # a tide mark
			out.set_pixel(x, y, c)
	for i in int((3.0 + 16.0 * wear) * (0.4 + old)):   # cracks wander, and fork
		_crack(out, rng, Vector2(rng.randf_range(0, w), rng.randf_range(0, h)), rng.randf_range(0.0, TAU), rng.randi_range(10, 34))
	for i in int(26.0 * wear * wear * (0.5 + old)):    # where the paint has fallen
		var p := Vector2i(rng.randi_range(0, w - 1), rng.randi_range(0, h - 1))
		for k in rng.randi_range(1, 4):
			out.fill_rect(Rect2i(p + Vector2i(rng.randi_range(-2, 2), rng.randi_range(-2, 2)), Vector2i(rng.randi_range(1, 4), rng.randi_range(1, 3))), BARE.darkened(rng.randf_range(0.0, 0.2)))
	if wear > 0.5:   # one corner has gone altogether
		var n := int(w * 0.16 * wear)
		var right := rng.randf() < 0.5
		for k in n:
			var run := n - k + rng.randi_range(-1, 1)
			if run > 0:
				out.fill_rect(Rect2i((w - run) if right else 0, k, run, 1), BARE.darkened(0.34))
	return out


static func _crack(img: Image, rng: RandomNumberGenerator, at: Vector2, a: float, steps: int) -> void:
	var p := at
	for i in steps:
		a += rng.randf_range(-0.5, 0.5)
		p += Vector2(cos(a), sin(a))
		var q := Vector2i(p)
		if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height():
			return
		img.set_pixelv(q, img.get_pixelv(q).lerp(CRACK, 0.62))
		if steps > 14 and rng.randf() < 0.07:
			_crack(img, rng, p, a + (1.0 if rng.randf() < 0.5 else -1.0), steps / 3)
