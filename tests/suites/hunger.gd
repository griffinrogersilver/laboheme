extends RefCounted
## Day 242: hunger costs something (idea 3): supper for a picture, a rent that rises with your name.

const Pay = preload("res://scripts/systems/pay_in_kind.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Legacy = preload("res://scripts/systems/legacy.gd")

var t: Node


func run(tests: Node) -> void:
	t = tests
	_supper()
	_rent()
	_ruin()


func _work(value: float, kind: String = "painting") -> Dictionary:
	return {"type": kind, "title": "%s worth %d" % [kind, int(value)], "quality": 45, "value": value, "era": Game.era_id, "day": Game.day, "how": {"risk": "own"}, "luck": 0.4}


func _supper() -> void:
	Game.new_game("van_gogh")
	Game.works.clear()
	t.check(Pay.actions_at("cafe").is_empty(), "nothing to pay with")
	Game.works = [_work(4.0), _work(60.0), _work(400.0), _work(20.0, "manuscript")]
	Game.money = 0.0
	Game.needs["hunger"] = 10.0
	t.check(Pay.edible().size() == 3, "nobody takes a novel for a supper")
	t.check(Pay.suppers_for(Game.works[0]) == 1 and Pay.suppers_for(Game.works[1]) > 3 and Pay.suppers_for(Game.works[2]) == Pay.MOST, "a good picture is worth several suppers, but not a restaurant")
	var a: Dictionary = Pay.actions_at("cafe")[0]
	t.check(Careers.action_blocker(a) == "", "you can sit down without a sou")
	Careers.perform(a)
	t.check(Game.works.size() == 3 and float(Game.legacy[-1]["value"]) == 4.0 and Game.legacy[-1]["left"]["way"] == "supper", "left to itself, the least valuable goes")
	t.check(Game.needs["hunger"] > 45.0 and Pay.on_the_slate() == 0 and Pay.on_the_wall().size() == 1, "you eat, once, and it's on the wall")
	var b: Dictionary = Pay.actions_at("cafe")[0].duplicate(true)
	b["work"] = Game.works[0]
	t.check(Pay.says(b, Game.works[0]).contains("suppers"), "the patron says what it's worth: %s" % Pay.says(b, Game.works[0]))
	var left := Pay.suppers_for(Game.works[0]) - 1
	Careers.perform(b)
	t.check(float(Game.legacy[-1]["value"]) == 60.0 and Pay.on_the_slate() == left, "you choose, and the rest goes on the slate (%d)" % left)
	Game.needs["hunger"] = 10.0
	t.check(Pay.actions_at("cafe").size() == 1 and Pay.actions_at("cafe")[0]["id"] == "slate_supper", "until the slate is wiped you eat on it")
	Careers.perform(Pay.actions_at("cafe")[0])
	t.check(Pay.on_the_slate() == left - 1 and Game.needs["hunger"] > 45.0 and Game.money == 0.0, "for nothing")
	t.check(Legacy.story(Game.legacy[0], true)["t"] != "", "and what became of it can be told")
	var meal := 0.0
	for x in Data.locations["cafe"]["actions"]:
		if x["id"] == "meal":
			meal = float(x["cost"])
	t.check(is_equal_approx(Pay.MEAL, meal), "the patron's sums use the price of a real supper")


func _rent() -> void:
	Game.new_game("custom", {"name": "R", "career": "painter", "era": "1887", "look": {}})
	var first := Economy.weekly_rent()
	Game.career_rank = 5
	t.check(Economy.weekly_rent() > first * 1.5, "the rent goes up with your name (%s, then %s)" % [Economy.fmt(first), Economy.fmt(Economy.weekly_rent())])
	Game.career_rank = 1
	Game.money = 0.0
	Economy._collect_rent()
	t.check(Game.rent_arrears == 1 and Pay.actions_at("home").is_empty(), "behind with the rent, and nothing to offer")
	Game.works = [_work(3.0)]
	t.check(Pay.actions_at("home").is_empty(), "she won't take a bad one")
	Game.works = [_work(3.0), _work(80.0)]
	var a: Dictionary = Pay.actions_at("home")[0]
	Careers.perform(a)
	t.check(Game.rent_arrears == 0 and Game.works.size() == 1 and Game.legacy[-1]["left"]["way"] == "rent", "but a good one clears what you owe")


## Somebody who does nothing at all is out in the third week, and loses something on the way.
func _ruin() -> void:
	Game.new_game("custom", {"name": "Idle", "career": "painter", "era": "1887", "look": {}})
	Game.money = 20.0
	Game.works = [_work(5.0), _work(6.0)]
	var day := 0
	while Game.day < 24 and Game.home_level > 0:
		day = Game.day
		Game.needs["hunger"] = 60.0
		Game.needs["energy"] = 60.0
		Game.needs["health"] = 90.0
		Game.advance_time(6 * 60)
	t.check(Game.home_level == 0 and Game.day >= 14 and Game.day <= 16, "do nothing, and you're on the landing on day %d" % Game.day)
	t.check(Game.works.size() == 1 and Game.legacy.size() == 1 and Game.legacy[0]["left"]["way"] == "evicted", "with one picture fewer")
	t.check(Legacy.odds(Game.legacy[0]) < 20, "which nobody will see again")
	Game.ui_lock = 0
	Game.running = false
