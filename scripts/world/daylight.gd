extends RefCounted
## Day 93: the colour of the light over a day, as keyframes (minute of day -> colour).
## Night is Van Gogh's "Starry Night over the Rhône" blue rather than grey, so the
## gas lamps and lit windows read as warm yellow against it.
## Change the look by editing KEYS; nothing else holds light colours.

const KEYS := [
	[0, Color(0.27, 0.31, 0.62)],      # deep ultramarine night
	[4 * 60 + 30, Color(0.30, 0.33, 0.62)],
	[6 * 60, Color(0.78, 0.62, 0.70)],  # rose dawn
	[7 * 60 + 30, Color(1.0, 0.90, 0.80)],
	[9 * 60, Color(1, 1, 1)],
	[17 * 60 + 30, Color(1, 0.98, 0.94)],
	[19 * 60, Color(1.0, 0.74, 0.52)],  # golden hour on the quai
	[20 * 60 + 15, Color(0.55, 0.45, 0.68)],  # violet dusk
	[21 * 60 + 30, Color(0.30, 0.34, 0.64)],
	[24 * 60, Color(0.27, 0.31, 0.62)],
]
## When the lamps are lit (full from LIGHTS_FULL_EVENING to LIGHTS_FULL_MORNING, fading around them).
const LIGHTS_ON := 18 * 60 + 45
const LIGHTS_FULL_EVENING := 20 * 60
const LIGHTS_FULL_MORNING := 5 * 60
const LIGHTS_OFF := 6 * 60 + 30


## Day 216: the days lengthen and shorten with the seasons. The keys above are for spring and
## autumn (dawn about six, dusk about eight). In summer, dawn comes an hour earlier and dusk an
## hour and a half later; in winter, dawn comes an hour and a half later and dusk two hours earlier.
## Paris does run from about 16:55 sunsets in December to 21:58 in June.
const SHIFT := {"Summer": [-60, 90], "Winter": [90, -120]}


static func shift() -> Array:
	var per := int(Data.weather.get("days_per_season", 14))
	var s: String = ["Spring", "Summer", "Autumn", "Winter"][int((Game.day - 1) / per) % 4]
	return SHIFT.get(s, [0, 0])


## The spring-and-autumn minute that looks like `minute` today.
static func equivalent(minute: int) -> int:
	var m := posmod(minute, 24 * 60)
	var sh := shift()
	if m < 13 * 60:
		return clampi(m - int(sh[0]), 0, 13 * 60 - 1)
	return clampi(m - int(sh[1]), 13 * 60, 24 * 60 - 1)


static func sky(minute: int) -> Color:
	var m := equivalent(minute)
	for i in range(1, KEYS.size()):
		var b: Array = KEYS[i]
		if m <= int(b[0]):
			var a: Array = KEYS[i - 1]
			var t := float(m - int(a[0])) / float(int(b[0]) - int(a[0]))
			return (a[1] as Color).lerp(b[1] as Color, t)
	return KEYS[0][1]


## 0 by day, 1 at night: how brightly lamps, terraces and windows glow.
static func lamps(minute: int) -> float:
	var m := equivalent(minute)
	if m >= LIGHTS_FULL_EVENING or m <= LIGHTS_FULL_MORNING:
		return 1.0
	if m >= LIGHTS_ON:
		return float(m - LIGHTS_ON) / float(LIGHTS_FULL_EVENING - LIGHTS_ON)
	if m < LIGHTS_OFF:
		return 1.0 - float(m - LIGHTS_FULL_MORNING) / float(LIGHTS_OFF - LIGHTS_FULL_MORNING)
	return 0.0
