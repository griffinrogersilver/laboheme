extends RefCounted
## Day 211: what's in season at the market (four seasons on the game's calendar): asparagus and
## strawberries in spring, cherries and peaches in summer, grapes and mushrooms in autumn,
## oysters and chestnuts in winter. One action at the market; it costs a little and feeds you
## better than bread. An action provider; remove it from action_providers.gd and nothing changes.

const HANDLES := ["season_food"]
const Weather = preload("res://scripts/systems/weather.gd")
const FOOD := {
	"Spring": ["Asparagus from Argenteuil and the first strawberries", "a bunch of white asparagus, the pride of Argenteuil, and a punnet of strawberries"],
	"Summer": ["Cherries and white peaches", "a paper cone of cherries and two white peaches from Montreuil"],
	"Autumn": ["Grapes and wild mushrooms", "a bunch of Chasselas grapes and a basket of ceps from the woods"],
	"Winter": ["Oysters and roast chestnuts", "a dozen oysters opened at the stall and a bag of hot chestnuts"],
}
const PRICE := 2.0


static func actions_at(loc_id: String) -> Array:
	if loc_id != "market":
		return []
	var f: Array = FOOD.get(Weather.season(), FOOD["Spring"])
	return [{"id": "season_food", "label": "%s (%d ₣)" % [f[0], int(PRICE)], "special": "season_food", "location": "market", "minutes": 30,
		"hint": "What's in season, which is the best thing at any market."}]


static func blocker(_a: Dictionary) -> String:
	return "Not enough money" if Game.money < PRICE else ""


static func perform(_a: Dictionary) -> String:
	var f: Array = FOOD.get(Weather.season(), FOOD["Spring"])
	Game.add_money(-PRICE, "Market")
	Game.change_need("hunger", 30.0)
	Game.change_need("inspiration", 4.0)
	Game.advance_time(30)
	return "You buy %s, and eat half of it on the way home." % f[1]
