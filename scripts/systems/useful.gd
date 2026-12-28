extends RefCounted
## Day 250: three choices, then "More". A place can have twenty things to do in it, and on a first day they all
## look equally important. This says which matter to you just now, and why, in a few words: your next goal, what
## you're short of, what you do for a living, the hour. ui/action_menu.gd shows the best three.
##   Useful.of(action)          [score, "Your next goal"]
##   Useful.of_sale(price)      the same for selling something
##   Useful.of_person(npc)      and for somebody who's there to talk to
## A score is only an order. Nothing's hidden: the rest is one press away, and Settings can show it all.

const Goals = preload("res://scripts/systems/goals.gd")
const HowYouAre = preload("res://scripts/systems/how_you_are.gd")
const FirstSteps = preload("res://scripts/systems/first_steps.gd")
const Careers = preload("res://scripts/systems/careers.gd")
const Economy = preload("res://scripts/systems/economy.gd")
const Making = preload("res://scripts/systems/making.gd")
const HowHard = preload("res://scripts/systems/how_hard.gd")
const SHOW := 3
const NEVER := -1000.0


static func of(a: Dictionary) -> Array:
	if Careers.action_blocker(a) != "" or FirstSteps.shut(a) != "":
		return [NEVER, ""]
	var s := 0.0
	var why := ""
	if a.get("urgent", false):
		s += 900.0
		why = "This can't wait."
	var pid := Goals.followed()
	if pid != "" and (a.get("plot", "") == pid or Goals.wants(a, pid)):
		s += 600.0
		why = why if why != "" else "Your next goal."
	elif a.has("plot") or Goals.wants(a):
		s += 300.0
		why = why if why != "" else "For another of your stories."
	for k in a.get("needs", {}):
		var gain := float(a["needs"][k])
		var have := float(Game.needs.get(k, 100.0))
		if gain > 0.0 and have < 65.0:
			s += (65.0 - have) * minf(gain, 100.0 - have) / 18.0
			var n := HowYouAre.need(k)
			if n["state"] in [HowYouAre.LOW, HowYouAre.BAD] and gain >= 10.0 and why == "":
				why = String(n["low"]) + "."
	var special := String(a.get("special", ""))
	if special == "sleep":
		if Game.minute >= 21 * 60 or Game.minute < 5 * 60:
			s += 420.0
			why = "It's late."
		elif float(Game.needs["energy"]) < 35.0:
			s += 260.0
			why = String(HowYouAre.need("energy")["low"]) + "."
	if Making.makes(a) != "":
		s += 150.0 if float(Game.needs["energy"]) > 25.0 else 20.0
		why = why if why != "" else "What you do."
	elif a.has("career"):
		s += 60.0
	if a.has("earn"):
		s += 40.0 + (110.0 if short() else 0.0)
		if short() and why == "":
			why = "You're short for Monday."
	if HowHard.is_free(a):
		s += 90.0
	if special in ["supper_in_kind", "rent_in_kind"] and Game.money >= 6.0:
		s -= 90.0      # it costs you a picture
	var cost := Careers.cost_of(a)
	if cost > 0.0:
		s -= clampf(cost / maxf(1.0, Game.money), 0.0, 1.0) * 60.0
	if special in ["buy_furniture", "upgrade_home"]:
		s -= 40.0
	return [s, why]


static func of_sale(price: float) -> Array:
	var asked := String(FirstSteps.step().get("id", "")) == "sell" or Goals.wants_sale()
	return [140.0 + minf(price, 60.0) + (110.0 if short() else 0.0) + (600.0 if asked else 0.0), "Your next goal." if asked else ("You're short for Monday." if short() else "")]


static func of_person(npc_id: String) -> Array:
	var pid := Goals.followed()
	if pid != "" and String(Goals.place(pid).get("npc", "")) == npc_id:
		return [650.0, "Your next goal."]
	var low := maxf(0.0, 55.0 - float(Game.needs["social"]))
	return [20.0 + low * 3.0, "You're lonely." if low > 15.0 else ""]


## Not enough for Monday's rent, and it's coming.
static func short() -> bool:
	return Game.home_level > 0 and Game.money < Economy.weekly_rent() and HowYouAre.days_to_rent() <= 4
