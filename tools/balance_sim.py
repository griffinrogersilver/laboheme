#!/usr/bin/env python3
"""30-day balance simulation for every career, using the game's own JSON data.

A simple bot lives each life: wakes at 07:00, eats when hungry, restores inspiration when it
runs low, alternates making work and earning/selling, sleeps at home, pays weekly rent.
The formulas mirror scripts/systems/*.gd (needs, quality, value, earn, XP curve).

Usage: python3 tools/balance_sim.py [era] [days] [runs]
Prints money, career rank, main-skill level and evictions per career, averaged over runs.
Targets (docs/DEVLOG.md): every career solvent with rent paid, rank 3–6 by day 30, and no
career earning more than ~3x another.
"""
import json, os, random, statistics, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")
J = lambda p: json.load(open(os.path.join(ROOT, p), encoding="utf-8"))
ERAS = {e["id"]: e for e in J("eras.json")}
LOCS = {l["id"]: l for l in J("locations.json")}
CAREERS = {c: J(f"careers/{c}.json") for c in J("manifest.json")["careers"]}

AWAKE = {"hunger": -5.0, "energy": -4.5, "social": -2.5, "inspiration": -1.5}
SLEEP = {"hunger": -2.0, "energy": 12.0, "social": -0.5, "inspiration": 0.5}
HOME_RENT = [0.0, 1.0, 1.9, 3.4]
HOME_SLEEP = [0.55, 0.85, 1.0, 1.15]
INCOME_SCALE = float(os.environ.get("INCOME_SCALE", "0.3"))  # mirrors Economy.INCOME_SCALE
# Day 242: the rent goes up with your name (mirrors Economy.RENT_PER_RANK), and three ways of living.
RENT_PER_RANK = float(os.environ.get("RENT_PER_RANK", "0.18"))
RENT_X = float(os.environ.get("RENT_X", "1.0"))      # for experiments only
FOOD_X = float(os.environ.get("FOOD_X", "1.0"))      # for experiments only
# share of the waking day spent on anything but work and food, and whether it costs money
BOTS = {"keen": (0.0, False), "ordinary": (0.45, False), "careless": (0.70, True)}
BOT = os.environ.get("BOT", "keen")


def xp_for(level):
    return 0 if level <= 1 else round(110 * (level - 1) ** 1.6)


def level(xp):
    l = 1
    while l < 10 and xp >= xp_for(l + 1):
        l += 1
    return l


# Day-32 market constants (mirror scripts/systems/economy.gd); override with env vars to experiment.
import os
MARKET_RECOVERY = float(os.environ.get("MARKET_RECOVERY", "0.3"))
MARKET_SALE_HIT = float(os.environ.get("MARKET_SALE_HIT", "0.04"))


def _rival_types():
    """Mirrors Relationships._rival_skill: the rival's role decides which market they flood."""
    out = {}
    pairs = [("paint", "painting"), ("poet", "poem"), ("sing", "song"), ("drum", "song"),
             ("writ", "manuscript"), ("novel", "manuscript"), ("photo", "painting")]
    for n in J("npcs.json"):
        if not n.get("rival"):
            continue
        role = n.get("role", "").lower()
        wt = next((w for k, w in pairs if k in role), "painting")
        for e in n.get("eras", []):
            out.setdefault(e, []).append(wt)
    return out


RIVAL_TYPES = _rival_types()
COMMISSIONS = J("commissions.json")
EXHIBITIONS = J("exhibitions.json")
APPRENTICES = J("apprentices.json")
RIVALRY = int(os.environ.get("RIVALRY", "50"))   # day 73: keen rivalry from day 10 (0 = none)
_CRAFT = {"painting": ["painting"], "poetry": ["poem"], "music": ["song"], "prose": ["story", "manuscript"]}


def _rival_crafts():
    """era -> list of work-type lists, one per rival (mirrors Relationships._rival_skill)."""
    pairs = [("paint", "painting"), ("poet", "poetry"), ("sing", "music"), ("drum", "music"),
             ("writ", "prose"), ("novel", "prose"), ("photo", "painting")]
    out = {}
    for n in J("npcs.json"):
        if n.get("rival"):
            role = n.get("role", "").lower()
            skill = next((sk for k, sk in pairs if k in role), "charm")
            for e in n.get("eras", []):
                out.setdefault(e, []).append(_CRAFT.get(skill, []))
    return out


RIVAL_CRAFTS = _rival_crafts()


class Life:
    def __init__(self, career, era, rng):
        self.c = CAREERS[career]
        self.cid = career
        self.era = ERAS[era]
        self.pm = self.era.get("price_mult", 1.0)
        self.rng = rng
        self.money = self.c.get("start_money", 40) * self.pm
        self.needs = dict(hunger=80, energy=85, social=60, inspiration=55, health=90)
        self.skills = {s: 0 for s in ["painting", "poetry", "music", "prose", "commerce", "charm"]}
        self.skills[self.c["skill"]] = xp_for(2)
        self.rank, self.cxp, self.rep = 1, 0, 0.0
        self.works, self.collection, self.stock, self.chapters = [], [], 0, []
        self.minute, self.day, self.evictions, self.home, self.arrears = 9 * 60, 1, 0, 1, 0
        self.earned = 0.0
        self.credit = self.kind = 0   # day 242: suppers on the slate, works eaten
        self.missed = 0
        self.nailed, self.hands, self.made = 0, [], []   # day 244
        self.market = {}  # day-32 demand per work type (1.0 = normal)
        self.commissions, self.entries = [], {}   # day 38 / day 37
        self.comms_done = self.medals = self.accepted = self.refused = 0
        self.apprentice = None       # day 44: lessons given, last lesson day
        self.graduates = self.openings = 0
        self.wtype = next((a["produce"]["type"] for a in self.c["actions"] if a.get("produce")), None)

    # --- core mechanics --------------------------------------------------------------
    def need(self, k, d):
        self.needs[k] = max(0.0, min(100.0, self.needs[k] + d))

    def mood(self):
        return sum(self.needs.values()) / 5

    def work_mult(self):
        m = 0.6 + self.mood() / 250
        return m * 0.6 if self.needs["inspiration"] < 15 else m

    def advance(self, minutes, sleeping=False, q=1.0):
        while minutes > 0:
            step = min(30, minutes)
            minutes -= step
            h = step / 60
            for k, r in (SLEEP if sleeping else AWAKE).items():
                self.need(k, r * h * (q if (sleeping and k == "energy") else 1))
            hh = 0.6 - (4 if self.needs["hunger"] < 15 else 0) - (2 if self.needs["energy"] < 10 else 0)
            self.need("health", hh * h)
            self.minute += step
            if self.minute >= 1440:
                self.minute -= 1440
                self.new_day()

    def new_day(self):
        self.day += 1
        inc = self.c.get("daily_income", 0) * self.rank
        self.money += inc * self.pm
        eye = 0.004 + level(self.skills["commerce"]) * 0.0015 + (0.004 if self.cid == "patron" else 0)
        for w in self.collection:
            w["value"] *= 1 + eye + self.rng.uniform(-0.004, 0.006)
            # Day 59/61: weekly swing and rare discovery (mirrors scripts/systems/collection.gd).
            if self.day % 7 == 0:
                if self.rng.random() < 0.02 and not w.get("discovered"):
                    w["value"] *= 3
                    w["discovered"] = True
                else:
                    w["value"] *= self.rng.uniform(0.92, 1.08)
        self.rep = max(0, self.rep - 0.15)
        self.exhibitions_day()
        self.commissions_day()
        self.apprentice_day()
        # Day-32 market: recovery toward 1.0, rivals selling their own work.
        for t in list(self.market):
            self.market[t] += (1.0 - self.market[t]) * MARKET_RECOVERY
        for t in RIVAL_TYPES.get(self.era["id"], []):
            if self.rng.random() < 0.25:
                self.market[t] = max(0.5, self.market.get(t, 1.0) - 0.02)
        if self.day % 7 == 1 and self.home > 0:
            rent = self.era["rent"] * RENT_X * HOME_RENT[self.home] * (1 + RENT_PER_RANK * (self.rank - 1))
            if self.money >= rent:
                self.money -= rent
                self.arrears = 0
            else:
                self.arrears += 1
                self.missed += 1
                if self.arrears >= 2:
                    self.home, self.arrears = 0, 0
                    self.evictions += 1

    # --- day 37: exhibitions (mirrors scripts/systems/exhibitions.gd) ---------------
    def exhibitions_day(self):
        for e in EXHIBITIONS:
            if e["era"] != self.era["id"]:
                continue
            every, judge = e["every"], e["judge"] % e["every"]
            entry = self.entries.get(e["id"])
            if entry and self.day >= entry["day"]:
                del self.entries[e["id"]]
                w = entry["w"]
                score = w["q"] + self.rep * 0.2 + self.rng.uniform(-8, 8)
                # Day 73: one keen rival of this era whose craft the show takes (from day 10).
                rival = None
                if RIVALRY > 0 and self.day >= 10:
                    for types in RIVAL_CRAFTS.get(self.era["id"], []):
                        if any(t in e["accepts"] for t in types) and w["type"] in types:
                            fame = getattr(self, "rival_fame", 0)
                            rival = 50 + RIVALRY * 0.25 + min(10, fame * 2) + self.rng.uniform(-10, 10)
                            score += min(5, RIVALRY / 20)   # rivalry_bonus sharpens you too
                            break
                if e["jury"] <= 0 or score >= e["jury"]:
                    medal = e["prize"] > 0 and score >= e["jury"] + 25
                    if medal and rival is not None and rival > score:
                        medal = False
                        self.rival_medals = getattr(self, "rival_medals", 0) + 1
                        self.rival_fame = getattr(self, "rival_fame", 0) + 1
                    self.rep = min(100, self.rep + e["rep"] * (1.5 if medal else 1))
                    self.accepted += 1
                    if medal:
                        self.medals += 1
                        self.money += e["prize"] * self.pm
                        self.earned += e["prize"] * self.pm
                    if self.rng.random() < 0.6:
                        self.money += w["value"] * 1.5
                        self.earned += w["value"] * 1.5
                    else:
                        self.works.append(w)
                else:
                    self.rep = max(0, self.rep - 1)
                    self.refused += 1
                    self.works.append(w)
            elif not entry and 1 <= (judge - self.day) % every <= 5:
                ok = [w for w in self.works if w["type"] in e["accepts"]]
                fee = e["fee"]
                if ok and self.money >= fee:
                    w = max(ok, key=lambda w: w["q"])
                    self.works.remove(w)
                    self.money -= fee
                    d = self.day + 1
                    while d % every != judge:
                        d += 1
                    self.entries[e["id"]] = {"w": w, "day": d}

    # --- day 44: apprentices (mirrors scripts/systems/apprentice.gd) -------------------
    # A sensible player takes one at rank 7 and gives a lesson every other morning.
    def apprentice_day(self):
        cfg = APPRENTICES
        if self.apprentice is None:
            if self.rank >= cfg["min_rank"] and self.home > 0:
                self.apprentice = {"lessons": 0, "last": self.day}
            return
        if self.day % 2 == 0:
            self.apprentice["lessons"] += 1
            self.apprentice["last"] = self.day
            self.skills[self.c["skill"]] += 10
            self.advance(120)
            if self.apprentice["lessons"] >= cfg["lessons_to_graduate"]:
                self.rep = min(100, self.rep + 5)
                self.graduates += 1
                self.apprentice = None
                return
        self.money += cfg["tuition"] * self.pm
        self.earned += cfg["tuition"] * self.pm
        self.rep = min(100, self.rep + 0.3)

    # --- day 52: vendors' opening-day stalls (mirrors Exhibitions.opening_stall) -------
    def opening_day(self):
        if self.cid != "vendor" or self.stock <= 0:
            return
        for e in EXHIBITIONS:
            if e["era"] == self.era["id"] and self.day % e["every"] == e["judge"] % e["every"]:
                com = level(self.skills["commerce"])
                units = min(self.stock, 6 + com * 2)
                price = INCOME_SCALE * 3.2 * self.pm * (1 + com * 0.12 + self.rank * 0.06) * 2
                self.stock -= units
                self.money += units * price
                self.earned += units * price
                self.rep = min(100, self.rep + 1)
                self.openings += 1
                self.advance(180)

    # --- day 38: commissions (mirrors scripts/systems/commissions.gd) -----------------
    def commissions_day(self):
        for c in list(self.commissions):
            if self.day > c["due"]:
                self.commissions.remove(c)
        if self.wtype and len(self.commissions) < COMMISSIONS["max_open"] and self.rng.random() < COMMISSIONS["daily_chance"]:
            lvl = level(self.skills[self.c["skill"]])
            min_q = max(15, min(90, 18 + lvl * 6 + self.rng.randint(-4, 6)))
            fee = COMMISSIONS["base_fee"][self.wtype] * self.pm * (0.6 + min_q / 50)
            lo, hi = COMMISSIONS["days_to_deliver"]
            self.commissions.append({"min_q": min_q, "fee": fee, "due": self.day + self.rng.randint(lo, hi)})

    def opening_day_once(self):
        if getattr(self, "_opened", -1) != self.day:
            self._opened = self.day
            self.opening_day()

    def deliver_commissions(self):
        for c in list(self.commissions):
            ok = [w for w in self.works if w["type"] == self.wtype and w["q"] >= c["min_q"]]
            if ok:
                self.works.remove(min(ok, key=lambda w: w["q"]))
                self.commissions.remove(c)
                self.money += c["fee"]
                self.earned += c["fee"]
                self.rep = min(100, self.rep + 1.5)
                self.comms_done += 1

    def add_cxp(self, n):
        self.cxp += n
        ranks = self.c["ranks"]
        while self.rank < len(ranks) and self.cxp >= ranks[self.rank]["xp"]:
            self.rank += 1
            self.rep = min(100, self.rep + 2)

    def evolved(self):
        ev = self.c.get("evolves")
        return bool(ev) and (self.rank >= ev.get("rank", 99) or self.era["id"] in ev.get("eras", []))

    def create(self, p):
        lvl = level(self.skills[p.get("skill", "painting")])
        bonus = p.get("bonus", 0) + p.get("era_bonus", {}).get(self.era["id"], 0)
        q = (12 + lvl * 7.5 + self.rank * 1.5 + bonus) * self.work_mult() + self.rng.uniform(-8, 8)
        q = max(1, min(100, q))
        v = INCOME_SCALE * p.get("base_value", 30) * (q / 50) * (1 + (self.rank - 1) * 0.18) * self.pm * (1 + self.rep / 150)
        self.works.append({"type": p["type"], "q": q, "value": v})
        self.made.append(q)

    def held(self):
        """Works a sensible player keeps back: the best of each type an open exhibition takes,
        and the weakest work that meets each open commission."""
        keep = []
        for e in EXHIBITIONS:
            if e["era"] == self.era["id"] and e["id"] not in self.entries and \
                    (e["judge"] % e["every"] - self.day) % e["every"] <= 6:
                ok = [w for w in self.works if w["type"] in e["accepts"] and w not in keep]
                if ok:
                    keep.append(max(ok, key=lambda w: w["q"]))
        for c in self.commissions:
            ok = [w for w in self.works if w["type"] == self.wtype and w["q"] >= c["min_q"] and w not in keep]
            if ok:
                keep.append(min(ok, key=lambda w: w["q"]))
        return keep

    def sell_best(self, loc):
        buys = LOCS[loc].get("buys", {})
        sold = 0
        keep = self.held()
        for w in list(self.works):
            if w in keep:
                continue
            if w["type"] in buys:
                price = w["value"] * buys[w["type"]] * (1 + level(self.skills["charm"]) * 0.03 + level(self.skills["commerce"]) * 0.03)
                price *= self.market.get(w["type"], 1.0)
                self.market[w["type"]] = max(0.5, self.market.get(w["type"], 1.0) - MARKET_SALE_HIT)
                self.money += price
                self.earned += price
                self.rep = min(100, self.rep + 0.5 + w["q"] / 40)
                self.works.remove(w)
                sold += 1
                self.advance(20)
        return sold

    def can(self, a):
        req = a.get("requires", {})
        cost = a.get("cost", 0) * self.pm
        if cost > self.money:
            return False
        if req.get("rank", 0) > self.rank:
            return False
        if a.get("special") == "vernissage" and (not getattr(self, "funded", False)
                                                 or self.day - getattr(self, "last_vernissage", -99) < 7):
            return False
        if "stock" in req and self.stock < req["stock"]:
            return False
        if "chapters" in req and len(self.chapters) < req["chapters"]:
            return False
        if "chapters_below" in req and len(self.chapters) >= req["chapters_below"]:
            return False
        for s, l in req.get("skill", {}).items():
            if level(self.skills[s]) < l:
                return False
        if a.get("produce") and self.needs["energy"] < 8:
            return False
        return True

    def do(self, a):
        cost = a.get("cost", 0) * self.pm
        self.money -= cost
        sp = a.get("special", "")
        mins = a.get("minutes", 0)
        if sp == "buy_stock":
            self.stock += 10
        elif sp == "run_stall":
            units = min(self.stock, 3 + level(self.skills["commerce"]))
            self.stock -= units
            amt = INCOME_SCALE * units * 3.2 * self.pm * (1 + level(self.skills["commerce"]) * 0.12 + self.rank * 0.06)
            self.money += amt
            self.earned += amt
        elif sp in ("buy_cheap_art", "commission"):
            mult = self.rng.uniform(0.6, 2.0) * (1 + level(self.skills["commerce"]) * 0.1) if sp == "buy_cheap_art" \
                else self.rng.uniform(0.9, 1.7) * (1 + self.rank * 0.06)
            self.collection.append({"value": cost * mult, "bought": cost})
        elif sp == "vernissage":
            # Day 57: needs a funded artist and a week since the last one (checked in can()).
            self.last_vernissage = self.day
            sold = self.rng.randint(1, 2 + level(self.skills["charm"]) // 3)
            cut = sold * 18 * self.pm * (1 + level(self.skills["commerce"]) * 0.1) / 3
            self.money += cut
            self.earned += cut
        elif sp == "fund_artist":
            self.funded = True
        elif sp == "write_chapter":
            self.chapters.append(1)
        elif sp == "finish_novel":
            self.chapters = []
            self.create({"type": "manuscript", "skill": "prose", "base_value": 150})
        self.advance(mins)
        for k, d in a.get("needs", {}).items():
            self.need(k, d)
        if a.get("produce"):
            self.create(a["produce"])
        if a.get("earn"):
            e = a["earn"]
            amt = INCOME_SCALE * (e.get("base", 0) + e.get("per_level", 0) * level(self.skills[e.get("skill", "charm")])) \
                * self.pm * (0.7 + self.mood() / 300) * self.rng.uniform(0.8, 1.2)
            if self.evolved():
                amt *= self.c.get("evolves", {}).get("earn_mult", 1.0)
            amt *= 1 + (self.rank - 1) * 0.12
            self.money += amt
            self.earned += amt
        for s, x in a.get("xp", {}).items():
            self.skills[s] += x
        if a.get("career_xp"):
            self.add_cxp(a["career_xp"])
        self.rep = max(0, min(100, self.rep + a.get("rep", 0)))

    # --- the bot ----------------------------------------------------------------------
    def generic(self, loc, aid):
        return next(a for a in LOCS[loc]["actions"] if a["id"] == aid)

    def best_career_action(self):
        acts = [a for a in self.c["actions"] if self.can(a)]
        # A sensible patron spends only from a comfortable balance.
        if self.cid == "patron":
            reserve = 150 * self.pm
            acts = [a for a in acts if a.get("cost", 0) == 0 or self.money - a["cost"] * self.pm > reserve]
        if not acts:
            return None
        # Writers finish novels first; vendors restock when empty; everyone prefers
        # creating when inspired and earning otherwise.
        for a in acts:
            if a.get("special") == "finish_novel":
                return a
        if self.cid == "vendor" and self.stock == 0:
            for a in acts:
                if a.get("special") == "buy_stock":
                    return a
        inspired = self.needs["inspiration"] >= 30
        makers = [a for a in acts if a.get("produce") or a.get("special") in ("write_chapter",)]
        earners = [a for a in acts if a.get("earn") or a.get("special") in ("run_stall", "host_salon")]
        pool = makers if (inspired and makers) else (earners or acts)
        return max(pool, key=lambda a: a.get("career_xp", 0) + (a.get("earn", {}).get("base", 0)))

    # Day 242: supper paid for with a work (mirrors scripts/systems/pay_in_kind.gd).
    def supper_in_kind(self):
        if self.credit > 0:
            self.credit -= 1
            self.advance(45)
            self.need("hunger", 50)
            self.need("social", 6)
            return True
        ok = [w for w in self.works if w["type"] in ("painting", "poem", "song")]
        if not ok:
            return False
        w = min(ok, key=lambda w: w["value"])
        self.works.remove(w)
        self.credit = max(0, min(5, int(w["value"] * 0.6 / (3.5 * self.pm))))
        self.kind += 1
        self.advance(45)
        self.need("hunger", 50)
        self.need("social", 6)
        return True

    def idle(self, spends):
        """Anything but work: a walk, a talk, a look round. The careless pay for it."""
        if spends and self.rng.random() < 0.55:
            loc, aid = self.rng.choice([("cafe", "wine"), ("cafe", "coffee"), ("cafe", "meal"), ("cabaret", "watch_show")])
            a = self.generic(loc, aid)
            if self.money >= a.get("cost", 0) * self.pm:
                return self.do(a)
        loc, aid = self.rng.choice([("park", "stroll"), ("park", "people_watch"), ("quay", "river"), ("cafe", "regulars")])
        self.do(self.generic(loc, aid))

    # --- day 244: the nail at the café (mirrors scripts/systems/verdict.gd) -----------
    def saturday(self):
        """Hangs the best work not yet shown; five voices; the hat goes round."""
        fresh = [w for w in self.works if not w.get("nail")]
        if self.day % 7 != 6 or self.minute < 16 * 60 or self.nailed == self.day or not fresh:
            return False
        self.nailed = self.day
        w = max(fresh, key=lambda w: w["q"])
        margin = w["q"] - (8 + statistics.mean(self.made[-6:]) * 0.87 + self.rep * 0.04)
        hands = 0
        for lean in (2, 0, 8 if BOT != "keen" else 0, None, 0):     # painter, butcher, a friend, the back, the judge
            lean = (7 if hands >= 2 else -7) if lean is None else lean
            hands += margin + lean + self.rng.uniform(-8, 8) > 0
        w["nail"] = True
        w["value"] *= (0.92, 1.0, 1.05, 1.15, 1.3, 1.6)[hands]
        self.rep = max(0.0, min(100.0, self.rep + (-1.0, 0.0, 1.0, 2.0, 3.5, 6.0)[hands]))
        self.need("inspiration", (-6, -2, 2, 6, 10, 16)[hands])
        self.need("social", 14)
        hat = hands * 1.2 * self.pm
        self.money += hat
        self.earned += hat
        self.hands.append(hands)
        self.advance(90)
        return True

    def live_day(self):
        loafs, spends = BOTS[BOT]
        while 7 * 60 <= self.minute < 23 * 60:
            if self.saturday():
                continue
            if self.needs["hunger"] < 45:
                if BOT != "keen" and self.money < self.era["rent"] * RENT_X * 0.5 and self.supper_in_kind():
                    continue
                a = dict(self.generic("market", "street_food"))
                a["cost"] *= FOOD_X
                if self.money >= a["cost"] * self.pm:
                    self.do(a)
                    continue
                self.do(self.generic("market", "haul"))
                continue
            if self.needs["inspiration"] < 25:
                self.do(self.generic("quay", "river"))
                continue
            if self.needs["social"] < 25:
                self.do(self.generic("cafe", "regulars"))
                continue
            if self.needs["energy"] < 20:
                break
            if self.rng.random() < loafs:
                self.idle(spends)
                continue
            self.deliver_commissions()
            if self.minute < 10 * 60:
                self.opening_day_once()
            if self.works and self.rng.random() < (0.5 if not spends else 0.2):
                for loc in ("gallery", "bookshop", "cabaret", "cafe", "market"):
                    if self.sell_best(loc):
                        break
                else:
                    pass
            if self.cid in ("vendor", "patron") and self.collection and self.rng.random() < 0.1:
                c = max(self.collection, key=lambda c: c["value"] / c["bought"])
                if c["value"] > c["bought"] * 1.2:
                    self.collection.remove(c)
                    self.money += c["value"]
                    self.earned += c["value"]
            a = self.best_career_action()
            if a is None:
                self.do(self.generic("market", "haul"))
            else:
                self.do(a)
        # sleep until 07:00
        mins = (7 * 60 - self.minute) % 1440 or 60
        self.advance(mins, sleeping=True, q=HOME_SLEEP[self.home])
        if self.home == 0 and self.money > 40 * self.pm + self.era["rent"] * 2:
            self.money -= 40 * self.pm
            self.home = 1


def simulate(career, era, days, seed):
    life = Life(career, era, random.Random(seed))
    while life.day <= days:
        life.live_day()
    return life


def main():
    era = sys.argv[1] if len(sys.argv) > 1 else "1874"
    days = int(sys.argv[2]) if len(sys.argv) > 2 else 30
    runs = int(sys.argv[3]) if len(sys.argv) > 3 else 20
    print(f"era {era}, {days} days, {runs} runs (₣ shown in era prices; rent {ERAS[era]['rent']}/week)")
    print(f"{BOT} players")
    print(f"{'career':8} {'money':>9} {'weeks':>6} {'earned/day':>10} {'rank':>5} {'skill':>5} {'evicted%':>9} {'missed':>7} {'eaten':>6} {'comms':>6} {'shows':>6} {'medals':>6} {'hands':>6}")
    rows = {}
    for cid in CAREERS:
        lives = [simulate(cid, era, days, s) for s in range(runs)]
        m = statistics.mean(l.money + sum(c['value'] for c in l.collection) for l in lives)
        e = statistics.mean(l.earned for l in lives) / days
        r = statistics.mean(l.rank for l in lives)
        sk = statistics.mean(level(l.skills[l.c['skill']]) for l in lives)
        ev = sum(1 for l in lives if l.evictions) / len(lives)
        cm = statistics.mean(l.comms_done for l in lives)
        md = statistics.mean(l.medals for l in lives)
        ac = statistics.mean(l.accepted for l in lives)
        rows[cid] = (m, e, r, sk, ev)
        due = statistics.mean(l.era["rent"] * RENT_X * max(1.0, HOME_RENT[l.home]) * (1 + RENT_PER_RANK * (l.rank - 1)) for l in lives)
        cash = statistics.mean(l.money for l in lives)
        ms = statistics.mean(l.missed for l in lives)
        kd = statistics.mean(l.kind for l in lives)
        hn = statistics.mean([h for l in lives for h in l.hands] or [0])
        print(f"{cid:8} {m:9.0f} {cash / due:6.1f} {e:10.1f} {r:5.1f} {sk:5.1f} {ev*100:8.0f}% {ms:7.1f} {kd:6.1f} {cm:6.1f} {ac:6.1f} {md:6.2f} {hn:6.1f}")
    return rows


if __name__ == "__main__":
    main()
