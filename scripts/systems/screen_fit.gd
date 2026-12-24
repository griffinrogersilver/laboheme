extends RefCounted
## Day 234: how much of a phone's screen to keep clear at the left and right for the camera
## cut-out and rounded corners, in the game's own units. Zero anywhere but a phone.

static func insets(vp: Viewport) -> Vector2:
	if not OS.has_feature("mobile"):
		return Vector2.ZERO
	var win := Vector2(DisplayServer.window_get_size())
	return from_safe_area(Rect2(DisplayServer.get_display_safe_area()), win, vp.get_visible_rect().size)


## (left, right) for a safe area on a window, both in pixels, shown as `view` game units.
static func from_safe_area(safe: Rect2, win: Vector2, view: Vector2) -> Vector2:
	if win.x <= 0.0 or safe.size.x <= 0.0:
		return Vector2.ZERO
	var k := view.x / win.x
	return Vector2(maxf(0.0, safe.position.x) * k, maxf(0.0, win.x - safe.end.x) * k)
