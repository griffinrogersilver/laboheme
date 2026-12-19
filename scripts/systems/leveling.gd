extends RefCounted
## Skill XP curve. Levels 1–10. Cumulative XP for level L = 30 * (L-1)^1.6
##   L2: 30   L3: 91   L4: 174   L5: 278   L6: 395   L7: 527   L8: 671   L9: 827   L10: 1003

const MAX_LEVEL := 10


static func xp_for_level(level: int) -> int:
	if level <= 1:
		return 0
	return int(round(30.0 * pow(level - 1, 1.6)))


static func level_for_xp(xp: int) -> int:
	var lvl := 1
	while lvl < MAX_LEVEL and xp >= xp_for_level(lvl + 1):
		lvl += 1
	return lvl


## 0..1 progress toward the next level, for UI bars.
static func progress(xp: int) -> float:
	var lvl := level_for_xp(xp)
	if lvl >= MAX_LEVEL:
		return 1.0
	var a := xp_for_level(lvl)
	var b := xp_for_level(lvl + 1)
	return float(xp - a) / float(b - a)


## Overall "bohemian level": a single number summarising your life so far.
static func bohemian_level() -> int:
	var total := 0
	for s in Game.SKILL_KEYS:
		total += Game.skill_level(s)
	return int(total / 3) + Game.career_rank + int(Game.reputation / 20.0)


static func reputation_title() -> String:
	var r: float = Game.reputation
	if r >= 85.0:
		return "Legend of Paris"
	if r >= 65.0:
		return "Celebrated"
	if r >= 45.0:
		return "Talk of the cafés"
	if r >= 25.0:
		return "Known in the quarter"
	if r >= 10.0:
		return "A familiar face"
	return "Unknown"
