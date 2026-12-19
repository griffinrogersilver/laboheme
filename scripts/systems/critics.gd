extends RefCounted
## Critics (day 42): after every exhibition verdict a review appears in the era's paper
## (Le Charivari's Louis Leroy in 1874, Fénéon in 1887...), moving demand for that kind of work.
## A refusal can become a succès de scandale: mocked in print, then sought after, as with
## Manet and the Salon des Refusés. Settings in data/critics.json.

const Economy = preload("res://scripts/systems/economy.gd")


## Day 47: each era's critic remembers you. Favor rises with medals (+2), acceptances and
## scandals (+1) and falls with plain refusals (−1), within −3..+5, and adds 2 jury points
## per step (Exhibitions.score). A critic who likes you says so in the review.
const FAVOR := {"medal": 2, "accepted": 1, "scandal": 1, "refused": -1}


static func favor(era_id: String = "") -> int:
	return int(Game.critic_favor.get(era_id if era_id != "" else Game.era_id, 0))


static func _remember(outcome: String) -> void:
	Game.critic_favor[Game.era_id] = clampi(favor() + int(FAVOR.get(outcome, 0)), -3, 5)


## outcome: "medal" | "accepted" | "refused". `roll` decides a scandal (pass one in tests).
## Returns the review text for the verdict card.
static func review(work_type: String, outcome: String, roll: float = -1.0) -> String:
	var cfg: Dictionary = Data.critics
	if cfg.is_empty():
		return ""
	if roll < 0.0:
		roll = randf()
	if outcome == "refused" and roll < float(cfg.get("scandal_chance", 0.15)):
		outcome = "scandal"
		Game.reputation = minf(100.0, Game.reputation + float(cfg.get("rep_scandal", 3)))
		Game.bump("scandal")
	Economy._shift_demand(work_type, float(cfg["demand"].get(outcome, 0.0)))
	Game.bump("review:" + outcome)
	var who: Dictionary = cfg["eras"].get(Game.era_id, {"paper": "a newspaper", "critic": "a critic"})
	var lines: Array = cfg["reviews"].get(outcome, ["%s in %s takes note."])
	var text: String = String(lines.pick_random()) % [_cap(String(who["critic"])), String(who["paper"])]
	if favor() >= 3 and outcome != "refused":
		text += " (By now they write about you like an old friend.)"
	elif favor() <= -2 and outcome == "refused":
		text += " (They seem to have made up their mind about you.)"
	_remember(outcome)
	return text


static func _cap(t: String) -> String:
	return t.substr(0, 1).to_upper() + t.substr(1)
