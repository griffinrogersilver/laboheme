extends RefCounted
## Day 97: what an action raises or lowers, as a short list of effects for icons.
## Reads the action's own data (needs, xp, cost, earn, rep, career_xp, special), so new
## actions get icons with no extra work. Icons are 7×7 pixel patterns kept here.

const HowHard = preload("res://scripts/systems/how_hard.gd")
const UiKit = preload("res://scripts/ui/ui_kit.gd")

## Order effects are shown in.
const ORDER := ["hunger", "energy", "social", "inspiration", "health", "money",
	"painting", "poetry", "music", "prose", "commerce", "charm", "renown", "career"]
const NAMES := {"hunger": "Food", "energy": "Energy", "social": "Company", "inspiration": "Inspiration",
	"health": "Health", "money": "Money", "painting": "Painting", "poetry": "Poetry", "music": "Music",
	"prose": "Prose", "commerce": "Commerce", "charm": "Charm", "renown": "Renown", "career": "Career"}
const COLORS := {"money": Color(0.95, 0.8, 0.35), "renown": Color(0.95, 0.6, 0.3),
	"career": Color(0.75, 0.75, 0.85), "skill": Color(0.85, 0.75, 0.55)}
## Specials whose effects aren't in the data.
const SPECIAL := {"sleep": {"energy": 80}, "nap": {"energy": 25}, "sleep_rough": {"energy": 40, "health": -6}}
## 7×7 icons, row by row ("#" = ink).
const ICONS := {
	"hunger": ["..###..", ".#####.", "#######", "#.#.#.#", "#######", ".#####.", "......."],
	"energy": ["...##..", "..##...", ".##....", "######.", "...##..", "..##...", ".##...."],
	"social": [".##.##.", "#######", "#######", ".#####.", "..###..", "...#...", "......."],
	"inspiration": ["..###..", ".#####.", ".#####.", "..###..", "..###..", "...#...", "..###.."],
	"health": ["..###..", "..###..", "#######", "#######", "#######", "..###..", "..###.."],
	"money": ["..###..", ".#...#.", "#.###.#", "#.#...#", "#.##..#", ".#.#.#.", "..###.."],   # a franc coin
	"skill": ["......#", ".....##", "....##.", "...##..", "..##...", ".##....", "#......"],
	"renown": ["...#...", "...#...", "#######", ".#####.", "..###..", ".##.##.", "#.....#"],
	"career": ["..###..", "#######", "#.....#", "#######", "#.....#", "#.....#", "#######"],
}


## [{key, delta, steps (1-3), name}] for an action dictionary.
static func of(a: Dictionary) -> Array:
	var acc := {}
	for k in a.get("needs", {}):
		acc[k] = float(acc.get(k, 0.0)) + float(a["needs"][k])
	for k in SPECIAL.get(a.get("special", ""), {}):
		acc[k] = float(acc.get(k, 0.0)) + float(SPECIAL[a["special"]][k])
	var money := _earn(a) - (0.0 if HowHard.is_free(a) else float(a.get("cost", 0.0)))
	if money != 0.0:
		acc["money"] = money
	for k in a.get("xp", {}):
		acc[k] = float(a["xp"][k])
	if float(a.get("rep", 0.0)) != 0.0:
		acc["renown"] = float(a["rep"])
	if int(a.get("career_xp", 0)) != 0:
		acc["career"] = float(a["career_xp"])
	var out: Array = []
	for k in ORDER:
		if acc.has(k) and float(acc[k]) != 0.0:
			out.append({"key": k, "delta": acc[k], "steps": steps(k, acc[k]), "name": NAMES.get(k, k)})
	return out


## Expected wages: earn is {base, per_level, skill}, paid on the skill's level.
static func _earn(a: Dictionary) -> float:
	var e = a.get("earn", 0.0)
	if e is Dictionary:
		return float(e.get("base", 0.0)) + float(e.get("per_level", 0.0)) * Game.skill_level(String(e.get("skill", "")))
	return float(e)


## 1-3 arrows by size, scaled per kind.
static func steps(key: String, delta: float) -> int:
	var d := absf(delta)
	var small := 10.0
	var big := 25.0
	if key == "money":
		small = 5.0
		big = 25.0
	elif key == "renown":
		small = 2.0
		big = 5.0
	elif not key in Game.NEED_KEYS:   # skill and career xp
		small = 8.0
		big = 20.0
	return 1 if d < small else (2 if d < big else 3)


static func icon_key(key: String) -> String:
	return key if ICONS.has(key) else "skill"


## One of the small drawings, seven dots a side.
static func draw_icon(on: CanvasItem, key: String, at: Vector2) -> void:
	var rows: Array = ICONS[icon_key(key)]
	for y in rows.size():
		var r: String = rows[y]
		for x in r.length():
			if r[x] == "#":
				on.draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), color(key))


## What it does to you, in words: "Food +35", "Energy −8". Rises in one colour, falls in another.
static func worded(effects: Array) -> Array:
	return effects.map(func(e): return ["%s %s%d" % [e["name"], "+" if e["delta"] > 0 else "−", int(absf(e["delta"]))], float(e["delta"]) > 0.0])


static func color(key: String) -> Color:
	if UiKit.NEED_COLORS.has(key):
		return UiKit.NEED_COLORS[key]
	return COLORS.get(key, COLORS["skill"])


static func summary(effects: Array) -> String:
	var parts := PackedStringArray()
	for e in effects:
		parts.append("%s %s%d" % [e["name"], "+" if e["delta"] > 0 else "−", int(absf(e["delta"]))])
	return ", ".join(parts)
