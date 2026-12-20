extends RefCounted
## Le Jeu des Bohèmes (v3.1): the café card game. War with a round of betting — ante, see your
## card, fold / call / raise, then the higher card takes the pot; a tie is a "bataille" and
## both draw again. A card from your own art (career) counts one higher. Pure rules: the deck
## and every number come from data/cards.json; the table UI is scripts/ui/card_table.gd.
## Also an action provider (the café action) and a journal section (the artists you've met).

const HANDLES := ["card_game"]
const RANK_NAMES := {11: "J", 12: "Q", 13: "K", 14: "A"}
const FACE_RANKS := {"J": 11, "Q": 12, "K": 13, "A": 14}
const JOKER_VALUE := 15


static func cfg() -> Dictionary:
	return Data.cards


static func rules() -> Dictionary:
	return cfg().get("rules", {})


## The full deck: 4 suits × 13 ranks + jokers. A card is {suit, value, face_id?, joker?}.
static func new_deck() -> Array:
	var deck: Array = []
	for s in cfg().get("suits", []):
		var faces := {}
		for f in cfg().get("faces", {}).get(s["id"], []):
			faces[FACE_RANKS[f["rank"]]] = f
		for v in range(2, 15):
			var c := {"suit": s["id"], "value": v}
			if faces.has(v):
				c["face"] = faces[v]["id"]
			deck.append(c)
	for j in cfg().get("jokers", []):
		deck.append({"suit": "", "value": JOKER_VALUE, "joker": j["id"]})
	return deck


static func shuffled(rng: RandomNumberGenerator) -> Array:
	var deck := new_deck()
	for i in range(deck.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t = deck[i]
		deck[i] = deck[k]
		deck[k] = t
	return deck


static func suit(id: String) -> Dictionary:
	for s in cfg().get("suits", []):
		if s["id"] == id:
			return s
	return {}


## The artist behind a face card or joker, or {} for a number card.
static func person(card: Dictionary) -> Dictionary:
	if card.has("joker"):
		for j in cfg().get("jokers", []):
			if j["id"] == card["joker"]:
				return j
	if card.has("face"):
		for f in cfg().get("faces", {}).get(card["suit"], []):
			if f["id"] == card["face"]:
				return f
	return {}


## The career a card belongs to: its suit's career, or the joker's.
static func career_of(card: Dictionary) -> String:
	if card.has("joker"):
		return String(person(card).get("career", ""))
	return String(suit(card["suit"]).get("career", ""))


## Strength of a card for someone in `career_id`: rank, +1 for a card of their own art.
static func value(card: Dictionary, career_id: String) -> int:
	var v := int(card["value"])
	if career_id != "" and career_of(card) == career_id:
		v += int(rules().get("home_bonus", 1))
	return v


static func label(card: Dictionary) -> String:
	if card.has("joker"):
		return "Joker — %s" % person(card).get("title", "")
	var r: String = RANK_NAMES.get(int(card["value"]), str(card["value"]))
	return "%s of %s" % [r, suit(card["suit"]).get("name", "")]


## The ante in francs for this era (scaled by the era's prices, at least 1).
static func ante() -> int:
	return maxi(1, roundi(float(rules().get("ante", 1.0)) * float(Data.era(Game.era_id).get("price_mult", 1.0))))


## The dealer's choice after you raise: fold a weak card some of the time.
static func dealer_calls(dealer_card: Dictionary, rng: RandomNumberGenerator) -> bool:
	if value(dealer_card, "") >= int(rules().get("dealer_fold_below", 7)):
		return true
	return rng.randf() >= float(rules().get("dealer_fold_chance", 0.6))


## Compares two cards for the player: 1 player wins, -1 dealer wins, 0 bataille.
static func compare(player_card: Dictionary, dealer_card: Dictionary) -> int:
	var a := value(player_card, Game.career_id)
	var b := value(dealer_card, "")
	return 1 if a > b else (-1 if a < b else 0)


## Remembers the artists you've met at the table (shown in the journal).
static func meet(card: Dictionary) -> bool:
	var p := person(card)
	if p.is_empty():
		return false
	var flag := "card_met:" + String(p["id"])
	if Game.has_flag(flag):
		return false
	Game.set_flag(flag)
	Game.change_need("inspiration", 2.0)
	return true


## A short lesson about the life of the card's career, from the career data itself.
static func lesson(card: Dictionary) -> String:
	var cid := career_of(card)
	var c: Dictionary = Data.career(cid)
	if c.is_empty():
		return ""
	var mine := " — your own life" if cid == Game.career_id else ""
	return "The %s's life%s: %s" % [String(c.get("name", cid)).to_lower(), mine, c.get("description", "")]


static func met_count() -> int:
	var n := 0
	for s in cfg().get("faces", {}).values():
		for f in s:
			if Game.has_flag("card_met:" + String(f["id"])):
				n += 1
	for j in cfg().get("jokers", []):
		if Game.has_flag("card_met:" + String(j["id"])):
			n += 1
	return n


static func total_people() -> int:
	var n: int = cfg().get("jokers", []).size()
	for s in cfg().get("faces", {}).values():
		n += s.size()
	return n


## Settles a finished hand: pays out, counts, passes time.
static func settle(net: int, won: bool) -> void:
	Game.money += net
	Game.bump("cards_hands")
	if won:
		Game.bump("cards_won")
	if net > 0:
		Game.bump("cards_winnings", net)
	Game.change_need("social", 3.0)
	Game.advance_time(int(rules().get("minutes_per_hand", 10)))
	Events.stats_changed.emit()


# --- action provider ---------------------------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	if loc_id != "cafe" or Data.cards.is_empty():
		return []
	return [{"id": "card_game", "label": "Play %s at a table (ante %d ₣)" % [cfg().get("name", "cards"), ante()],
		"special": "card_game", "location": "cafe", "minutes": 0, "needs": {"social": 3},
		"hint": cfg().get("intro", "")}]


static func blocker(_a: Dictionary) -> String:
	return "" if Game.money >= ante() else "You need %d ₣ for the ante" % ante()


static func perform(_a: Dictionary) -> String:
	Events.card_table_requested.emit()
	return ""


# --- journal section ---------------------------------------------------------------------

static func journal_section() -> String:
	if met_count() == 0 and Game.count("cards_hands") == 0:
		return ""
	var names := PackedStringArray()
	for s in cfg().get("faces", {}).values():
		for f in s:
			if Game.has_flag("card_met:" + String(f["id"])):
				names.append(String(f["name"]))
	for j in cfg().get("jokers", []):
		if Game.has_flag("card_met:" + String(j["id"])):
			names.append(String(j["name"]))
	return "%s — %d hands, %d won. Artists met at the table (%d/%d): %s" % [cfg().get("name", "Cards"),
		Game.count("cards_hands"), Game.count("cards_won"), met_count(), total_people(),
		", ".join(names) if not names.is_empty() else "none yet"]
