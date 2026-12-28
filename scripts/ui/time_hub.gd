extends Control
## Day 95: the time hub in the top-right corner — a little sky dial where the sun or moon
## travels round as the day passes, the time, the weekday and day number, the part of the
## day, and the season and weather. Reads Game; owns nothing. Size and colours are constants.

const UiKit = preload("res://scripts/ui/ui_kit.gd")
const TimeSys = preload("res://scripts/systems/time_system.gd")
const Weather = preload("res://scripts/systems/weather.gd")
const Daylight = preload("res://scripts/world/daylight.gd")

const SIZE := Vector2(128, 52)
const DIAL_R := 17.0
const DAY_SKY := Color(0.55, 0.72, 0.9)
const NIGHT_SKY := Color(0.12, 0.16, 0.42)
const SUN := Color(1.0, 0.85, 0.35)
const MOON := Color(0.92, 0.92, 0.8)
const PARTS := [[5 * 60, "Night"], [8 * 60, "Dawn"], [12 * 60, "Morning"], [17 * 60, "Afternoon"],
		[21 * 60, "Evening"], [24 * 60, "Night"]]

var _time: Label
var _day: Label
var _part: Label
var _season: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 1.0
	anchor_right = 1.0
	offset_left = -SIZE.x - 4
	offset_right = -4
	offset_top = 18
	offset_bottom = 18 + SIZE.y
	var x0 := DIAL_R * 2 + 8
	_time = _add(UiKit.label("", 11, UiKit.INK), Vector2(x0, 1))
	_part = _add(UiKit.label("", 8, UiKit.GOLD), Vector2(x0 + 34, 4))
	_day = _add(UiKit.label("", 9, UiKit.INK), Vector2(x0, 18))
	_season = _add(UiKit.label("", 8, Color(0.78, 0.72, 0.65)), Vector2(x0, 33))
	Events.time_changed.connect(refresh)
	Events.stats_changed.connect(refresh)
	refresh()


func _add(l: Label, pos: Vector2) -> Label:
	l.position = pos
	add_child(l)
	return l


## Where the sun (by day) or moon (by night) sits on the dial: noon and midnight at the top.
static func dial_angle(minute: int) -> float:
	return float(posmod(minute, 12 * 60)) / (12.0 * 60.0) * TAU - PI / 2.0


static func is_moon(minute: int) -> bool:
	var m := posmod(minute, 24 * 60)
	return m < 6 * 60 or m >= 18 * 60


static func part_of_day(minute: int) -> String:
	var m := posmod(minute, 24 * 60)
	for p in PARTS:
		if m < int(p[0]):
			return p[1]
	return "Night"


func refresh() -> void:
	var m := Game.minute
	_time.text = "%02d:%02d" % [m / 60, m % 60]
	_part.text = part_of_day(m)
	_part.position.x = SIZE.x - 3.0 - _part.get_minimum_size().x   # day 238: "Afternoon" ran out of the box
	_day.text = "%s · Day %d" % [TimeSys.weekday().substr(0, 3), Game.day]
	_season.text = "%s · %s" % [Weather.season(), Weather.current().get("name", Game.weather)]
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), UiKit.BG)
	draw_rect(Rect2(Vector2.ZERO, SIZE), UiKit.GOLD, false, 1.0)
	var m := Game.minute
	var c := Vector2(DIAL_R + 4, SIZE.y / 2.0)
	var sky := NIGHT_SKY.lerp(DAY_SKY, 1.0 - Daylight.lamps(m)).lerp(Daylight.sky(m), 0.3)
	draw_circle(c, DIAL_R, sky)
	if is_moon(m):
		for s in [Vector2(-7, -5), Vector2(5, -9), Vector2(8, 4), Vector2(-4, 8), Vector2(0, -2)]:
			draw_rect(Rect2(c + s, Vector2(1, 1)), Color(1, 1, 0.85, 0.9))
	draw_arc(c, DIAL_R, 0, TAU, 32, UiKit.GOLD, 1.0)
	for i in 12:
		var a := i * TAU / 12.0
		draw_line(c + Vector2.from_angle(a) * (DIAL_R - 2), c + Vector2.from_angle(a) * DIAL_R, UiKit.GOLD.darkened(0.3), 1.0)
	var body := c + Vector2.from_angle(dial_angle(m)) * (DIAL_R - 6)
	draw_line(c, body, UiKit.GOLD.darkened(0.2), 1.0)
	if is_moon(m):
		draw_circle(body, 4.0, MOON)
		draw_circle(body + Vector2(1.8, -1.2), 3.2, sky)   # crescent
	else:
		draw_circle(body, 5.5, Color(SUN, 0.3))
		draw_circle(body, 3.5, SUN)
	draw_circle(c, 1.5, UiKit.GOLD)
