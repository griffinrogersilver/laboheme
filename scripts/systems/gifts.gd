extends RefCounted
## Day 226: small gifts. Buy something at the flower cart, the bookstalls or the market to give
## away; the next friend you talk to receives it, and the friendship grows. You can carry one gift
## at a time. Hooked in as an action provider and on Events.dialogue_requested in main.gd.

const HANDLES := ["buy_gift"]
const WARMTH := 10
## Day 227: some people love one kind of gift: books for the writers, flowers for those who
## painted or kept gardens, fruit for the hard-working. They're twice as touched.
const LIKES := {
	"an old book of poems": ["verlaine", "rimbaud", "banville", "stein", "toklas", "sylvia", "beauvoir", "sartre", "camus", "queneau", "whitman", "morrison", "ruth", "vanier", "lemerre", "breton", "eluard"],
	"a bunch of violets": ["camille", "aline", "zelda", "kiki", "olga", "hadley", "colette", "blanche", "gala", "greco", "monet", "monet_old", "renoir", "morisot", "pamela"],
	"a bag of oranges": ["tanguy", "bastien", "firmin", "mere_josette", "madame_rose", "gaston", "marcel", "emile_select", "celeste", "barnabe", "theo_barrault", "lili", "dede"],
}
const GIFTS := {
	"flowers": ["a bunch of violets", 1.0],
	"bookstalls": ["an old book of poems", 2.0],
	"market": ["a bag of oranges", 1.5],
}


static func carrying() -> String:
	for f in Game.flags:
		if String(f).begins_with("gift:"):
			return String(f).substr(5)
	return ""


static func actions_at(loc_id: String) -> Array:
	if not GIFTS.has(loc_id) or carrying() != "":
		return []
	var g: Array = GIFTS[loc_id]
	return [{"id": "buy_gift", "label": "Buy %s to give someone (%d ₣)" % [g[0], ceili(float(g[1]))], "special": "buy_gift", "location": loc_id, "minutes": 10, "gift_loc": loc_id}]


static func blocker(a: Dictionary) -> String:
	var g: Array = GIFTS.get(String(a.get("gift_loc", a.get("location", ""))), ["", 0.0])
	if Game.money < float(g[1]):
		return "You can't afford it"
	return ""


static func perform(a: Dictionary) -> String:
	var g: Array = GIFTS.get(String(a.get("gift_loc", a.get("location", ""))), [])
	if g.is_empty():
		return ""
	Game.money -= float(g[1])
	Game.set_flag("gift:" + String(g[0]))
	return "You buy %s. Now, who's it for?" % g[0]


## Talking to someone while carrying a gift gives it to them.
static func on_talk(npc_id: String) -> bool:
	var g := carrying()
	if g == "" or not Data.npcs.has(npc_id):
		return false
	Game.flags.erase("gift:" + g)
	var loved: bool = LIKES.get(g, []).has(npc_id)
	Game.relationships[npc_id] = clampi(Game.relationship(npc_id) + WARMTH * (2 if loved else 1), -100, 100)
	Game.bump("gifts_given")
	Events.toast.emit("You give %s %s. %s" % [Data.npcs[npc_id]["name"], g, "It's just what they love." if loved else "They're touched."])
	return true
