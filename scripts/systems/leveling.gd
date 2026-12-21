extends RefCounted
## Skill XP curve. Levels 1–10. Cumulative XP for level L = 110 * (L-1)^1.6
##   L2: 110  L3: 333  L4: 638  L5: 1011  L6: 1445  L7: 1934  L8: 2475  L9: 3064  L10: 3700
## Tuned on day 23 so a focused life reaches level ~6 in its main skill after 30 days.

const MAX_LEVEL := 10


static func xp_for_level(level: int) -> int:
	if level <= 1:
		return 0
	return int(round(110.0 * pow(level - 1, 1.6)))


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


## Day 186: how fast you learn right now, Sims-style: inspired and rested people learn faster,
## exhausted or starving people slower. Returns {"rate": float, "why": String}.
const INSPIRED_AT := 75.0
const EXHAUSTED_BELOW := 20.0
const HUNGRY_BELOW := 15.0


static func learning() -> Dictionary:
	var rate := 1.0
	var why: Array = []
	if float(Game.needs.get("inspiration", 0.0)) >= INSPIRED_AT:
		rate += 0.25
		why.append("inspired")
	if float(Game.needs.get("energy", 100.0)) < EXHAUSTED_BELOW:
		rate -= 0.25
		why.append("exhausted")
	if float(Game.needs.get("hunger", 100.0)) < HUNGRY_BELOW:
		rate -= 0.15
		why.append("hungry")
	return {"rate": clampf(rate, 0.5, 1.5), "why": ", ".join(why)}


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
