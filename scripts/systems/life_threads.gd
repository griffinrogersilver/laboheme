extends RefCounted
## Life threads (day 147): the pressures that shaped each real life, running alongside its story.
## Defined per character in data/life_threads.json; three kinds, each small and independent:
##
##   bond      — the person who mattered most (Verlaine for Rimbaud, Camille for Monet, Theo for
##               Vincent). Friendship drifts if you stay away; at set levels the bond tells its
##               story in cards, keeps you inspired, or, neglected, weighs on you.
##   allowance — money from home (Cézanne's father, Hadley's trust fund). Paid every so many
##               days; if `needs_letter`, only after you've written since the last payment.
##   debt      — what you owe the landlord and the colour merchant. It grows each week until
##               paid; while it's worse than when you started, the creditors talk.
##
## State lives in Game.counters and Game.relationships, so nothing new needs saving.
## Plugged in through action_providers.gd (letters, paying debts), journal_sections.gd (the
## Life tab) and time_system._new_day (daily()). Remove those three lines and it's gone.

const Economy = preload("res://scripts/systems/economy.gd")

const HANDLES := ["life_letter", "life_pay"]
const PRICE_ROUND := 0.5


## Day 151: a thread runs only in the eras where it was true: by default the life's own era;
## `"eras": [...]` carries it into a later chapter (or starts one there).
static func threads() -> Array:
	var native: String = String(Data.characters.get(Game.character_id, {}).get("era", Game.era_id))
	var out: Array = []
	for t in Data.life_threads.get(Game.character_id, []):
		if t.get("eras", [native]).has(Game.era_id):
			out.append(_after_choices(t))
	return out


## Day 152: a story choice can change a thread for good:
## "when": [{"flag": "cezanne:tell", "set": {"amount": 15}}] (later entries win).
static func _after_choices(t: Dictionary) -> Dictionary:
	if not t.has("when"):
		return t
	var out: Dictionary = t.duplicate(true)
	for w in t["when"]:
		if Game.has_flag(String(w.get("flag", ""))):
			for k in w.get("set", {}):
				out[k] = w["set"][k]
	return out


static func _key(t: Dictionary) -> String:
	return "%s:%s:%s" % [Game.character_id, t.get("kind", ""), t.get("npc", t.get("from", ""))]


## New life: bonds start where the real friendship stood; debts start owed.
static func init() -> void:
	for t in threads():
		_init_one(t)


static func _init_one(t: Dictionary) -> void:
	Game.flags["thread_init:" + _key(t)] = true
	match String(t.get("kind", "")):
		"bond":
			var npc: String = t["npc"]
			Game.relationships[npc] = maxi(Game.relationship(npc), int(t.get("start", 0)))
			Game.last_seen[npc] = Game.day
		"debt":
			Game.counters["debt:" + _key(t)] = int(t.get("start", 0))
		"allowance":
			Game.counters["letters:" + _key(t)] = 1   # the first payment is already promised


static func daily() -> void:
	for t in threads():
		if not Game.has_flag("thread_init:" + _key(t)):
			_init_one(t)   # a thread that starts in a later chapter
		match String(t.get("kind", "")):
			"bond":
				_bond_daily(t)
			"allowance":
				_allowance_daily(t)
			"debt":
				_debt_daily(t)


# --- bond -------------------------------------------------------------------------------

static func _bond_daily(t: Dictionary) -> void:
	var npc: String = t["npc"]
	var away: int = Game.day - int(Game.last_seen.get(npc, Game.day))
	if away > int(t.get("drift_after", 3)):
		Game.relationships[npc] = clampi(Game.relationship(npc) - int(t.get("drift", 2)), -100, 100)
	var v := Game.relationship(npc)
	for b in t.get("beats", []):
		if b.has("eras") and not b["eras"].has(Game.era_id):   # day 249: 1929 has its own memories
			continue
		if b.has("after") and Game.count("step_done:" + String(b["after"])) <= 0:   # and none from before you met
			continue
		var flag := "beat:%s:%d%s" % [_key(t), int(b["at"]), ":" + String(b["eras"][0]) if b.has("eras") else ""]
		if v >= int(b["at"]) and not Game.has_flag(flag) and not load("res://scripts/systems/table.gd").is_cross(npc):   # day 249: no happy memories from the other side of the café
			Game.flags[flag] = true
			Events.story_card.emit(String(b["title"]), String(b["text"]))
	if v >= int(t.get("muse_at", 60)):
		Game.change_need("inspiration", float(t.get("muse", 4)))
	var strain: Dictionary = t.get("strain", {})
	if not strain.is_empty() and v < int(strain.get("below", 10)):
		Game.change_need("inspiration", -float(strain.get("inspiration", 6)))
		var sflag := "strain:" + _key(t)
		if not Game.has_flag(sflag):
			Game.flags[sflag] = true
			Events.story_card.emit(String(strain["title"]), String(strain["text"]))


# --- allowance --------------------------------------------------------------------------

static func amount(t: Dictionary) -> float:
	return snappedf(float(t.get("amount", 0)) * float(Data.era(Game.native_era).get("price_mult", 1.0)), PRICE_ROUND)


static func _allowance_daily(t: Dictionary) -> void:
	var every := maxi(1, int(t.get("every", 7)))
	if Game.day % every != 0:
		return
	var lk := "letters:" + _key(t)
	if t.get("needs_letter", true) and Game.count(lk) <= 0:
		Events.toast.emit(String(t.get("no_letter", "No letter from you, so no money this time.")))
		Game.bump("allowance_missed")
		return
	Game.counters[lk] = 0
	Game.add_money(amount(t), String(t.get("label", "allowance")))
	Game.bump("allowance_paid")


# --- debt -------------------------------------------------------------------------------

static func debt(t: Dictionary) -> int:
	return Game.count("debt:" + _key(t))


static func _debt_daily(t: Dictionary) -> void:
	var d := debt(t)
	if d <= 0 or Game.day % 7 != 0:
		return
	d = int(ceil(d * (1.0 + float(t.get("interest", 0.05)))))
	Game.counters["debt:" + _key(t)] = d
	if d > int(t.get("start", 0)):
		Game.reputation = maxf(0.0, Game.reputation - 1.0)
		Events.toast.emit(String(t.get("pressure", "Your creditors are talking about you.")))


# --- actions (see action_providers.gd) ----------------------------------------------------

static func actions_at(loc_id: String) -> Array:
	var out := []
	if loc_id != "home":
		return out
	for t in threads():
		match String(t.get("kind", "")):
			"allowance":
				if t.get("needs_letter", true):
					out.append({"id": "life_letter_" + _key(t).md5_text().substr(0, 8), "label": String(t.get("letter_label", "Write home")),
						"location": loc_id, "minutes": 45, "special": "life_letter", "thread": _key(t),
						"needs": {"inspiration": -2}, "hint": "The next payment comes only if you've written since the last."})
			"debt":
				if debt(t) > 0:
					out.append({"id": "life_pay_" + _key(t).md5_text().substr(0, 8), "label": "%s (%d ₣ owed)" % [String(t.get("pay_label", "Pay your creditors")), debt(t)],
						"location": loc_id, "minutes": 20, "special": "life_pay", "thread": _key(t),
						"hint": "Pays off as much as you can afford."})
	return out


static func _thread(key: String) -> Dictionary:
	for t in threads():
		if _key(t) == key:
			return t
	return {}


static func blocker(a: Dictionary) -> String:
	if a.get("special", "") == "life_pay" and Game.money < 1.0:
		return "No money to pay with"
	return ""


static func perform(a: Dictionary) -> String:
	var t := _thread(String(a.get("thread", "")))
	if t.is_empty():
		return ""
	if a["special"] == "life_letter":
		Game.bump("letters:" + _key(t))
		Game.bump("letters_written")
		return String(t.get("letter_done", "You write the letter and post it."))
	var owed := debt(t)
	var paid := mini(owed, int(floor(Game.money)))
	Game.money -= paid
	Game.counters["debt:" + _key(t)] = owed - paid
	if owed - paid <= 0:
		Game.bump("debts_cleared")
		Events.story_card.emit(String(t.get("clear_title", "Square at last")), String(t.get("clear_text", "You owe nobody anything. It won't last, but tonight it's wonderful.")))
		return "You pay off the last of it."
	return "You pay %d ₣. Still %d ₣ to go." % [paid, owed - paid]


# --- journal (see journal_sections.gd) ----------------------------------------------------

static func journal_lines() -> Array:
	var lines := []
	for t in threads():
		match String(t.get("kind", "")):
			"bond":
				var v := Game.relationship(String(t["npc"]))
				var mood := "close" if v >= int(t.get("muse_at", 60)) else ("strained" if v < int(t.get("strain", {}).get("below", 10)) else "steady")
				lines.append("%s: %d (%s)" % [String(t.get("title", Data.npcs.get(t["npc"], {}).get("name", t["npc"]))), v, mood])
			"allowance":
				var ok: bool = not t.get("needs_letter", true) or Game.count("letters:" + _key(t)) > 0
				lines.append("%s: %s ₣ every %d days%s" % [String(t.get("label", "Allowance")), Economy.fmt(amount(t)), int(t.get("every", 7)), "" if ok else " — write first"])
			"debt":
				if debt(t) > 0:
					lines.append("%s: %d ₣ owed" % [String(t.get("title", "Debts")), debt(t)])
	return lines


static func journal_section() -> String:
	var lines := journal_lines()
	return "" if lines.is_empty() else "[b]Your life[/b]\n" + "\n".join(PackedStringArray(lines))
