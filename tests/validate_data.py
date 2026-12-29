#!/usr/bin/env python3
"""Static validator for data/*.json — runs without Godot.

Checks JSON syntax and every cross-reference: careers, eras, NPC haunts, plot
conditions (npcs, skills, action ids, condition types), and story actions.
Usage: python3 tests/validate_data.py   (exit code 1 on any error)
"""
import json, os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")
errors = []

def load(rel):
    try:
        with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
            return json.load(f)
    except Exception as e:  # noqa: BLE001
        errors.append(f"{rel}: {e}")
        return None

manifest = load("manifest.json") or {}
eras = {e["id"]: e for e in (load("eras.json") or [])}
skills = load("skills.json") or {}
locations = {l["id"]: l for l in (load("locations.json") or [])}
careers = {c: load(f"careers/{c}.json") for c in manifest.get("careers", [])}
characters = {c["id"]: c for c in (load("characters.json") or [])}
npcs = {n["id"]: n for n in (load("npcs.json") or [])}
_npc_list = load("npcs.json") or []
events = load("events.json") or []
plots = {p: load(f"plots/{p}.json") for p in manifest.get("plots", [])}
schedules = load("schedules.json") or {}
furniture = load("furniture.json") or []
weather = load("weather.json") or {}

LOC_SLOTS = {"home", "cafe", "studio", "salon", "gallery", "bookshop", "market", "cabaret", "horloge", "park", "quay"}
NEEDS = {"hunger", "energy", "social", "inspiration", "health"}
SPECIALS = {"", "sleep", "nap", "sleep_rough", "upgrade_home", "buy_stock", "run_stall", "buy_cheap_art", "vernissage",
            "commission", "host_salon", "fund_artist", "write_chapter", "finish_novel", "travel", "brass_plate"}
COND_TYPES = {"counter", "total", "skill", "rank", "money", "rep", "rel", "era", "best", "flag", "days", "home", "collection", "any", "all", "need_below"}
WORK_TYPES = {"painting", "poem", "song", "manuscript", "story"}

action_ids = set()

def check_action(a, where):
    action_ids.add(a.get("id"))
    if "id" not in a or "label" not in a:
        errors.append(f"{where}: action missing id/label: {a}")
    locs = [a["location"]] if "location" in a else a.get("locations", [])
    _all_locs = {l["id"]: l for l in (load("locations.json") or [])}
    for l in locs:
        # Day 126: story actions may happen anywhere you can go, in the eras the place existed.
        if where.startswith("plot ") and l in _all_locs:
            _open = _all_locs[l].get("eras")
            for e in a.get("requires", {}).get("eras", []):
                if _open and e not in _open:
                    errors.append(f"{where}/{a.get('id')}: {l} didn't exist in {e}")
            continue
        if l not in LOC_SLOTS:
            errors.append(f"{where}/{a.get('id')}: unknown location {l}")
    if a.get("special", "") not in SPECIALS:
        errors.append(f"{where}/{a.get('id')}: unknown special {a.get('special')}")
    for k in a.get("needs", {}):
        if k not in NEEDS:
            errors.append(f"{where}/{a.get('id')}: unknown need {k}")
    for k in a.get("xp", {}):
        if k not in skills:
            errors.append(f"{where}/{a.get('id')}: unknown skill {k}")
    p = a.get("produce")
    if p and p.get("type") not in WORK_TYPES:
        errors.append(f"{where}/{a.get('id')}: unknown work type {p.get('type')}")
    for e in a.get("requires", {}).get("eras", []):
        if e not in eras:
            errors.append(f"{where}/{a.get('id')}: unknown era {e}")

for e in eras.values():
    for k in e.get("location_names", {}):
        if k not in LOC_SLOTS and k not in {l["id"] for l in (load("locations.json") or [])}:
            errors.append(f"era {e['id']}: unknown location name key {k}")
for l in locations.values():
    for a in l.get("actions", []):
        check_action(a, f"location {l['id']}")
for cid, c in careers.items():
    if not c:
        continue
    if len(c.get("ranks", [])) != 10:
        errors.append(f"career {cid}: expected 10 ranks")
    if c.get("skill") not in skills:
        errors.append(f"career {cid}: unknown skill")
    for a in c.get("actions", []):
        check_action(a, f"career {cid}")
for p in plots.values():
    if not p:
        continue
    for s in p.get("steps", []):
        for a in s.get("actions", []):
            check_action(a, f"plot {p['id']}")

for ch in characters.values():
    if ch.get("career") not in careers:
        errors.append(f"character {ch['id']}: unknown career {ch.get('career')}")
    if ch.get("era") not in eras:
        errors.append(f"character {ch['id']}: unknown era {ch.get('era')}")
    for s in ch.get("skills", {}):
        if s not in skills:
            errors.append(f"character {ch['id']}: unknown skill {s}")
for n in npcs.values():
    if n.get("haunt") not in LOC_SLOTS and not n.get("scene_only"):
        errors.append(f"npc {n['id']}: unknown haunt {n.get('haunt')}")
    for e in n.get("eras", []):
        if e != "all" and e not in eras:
            errors.append(f"npc {n['id']}: unknown era {e}")
    if "character" in n and n["character"] not in characters:
        errors.append(f"npc {n['id']}: unknown character {n['character']}")
for sid, routine in schedules.items():
    if sid.startswith("_"):
        continue
    hours = [0] * 24
    for e in routine:
        if e["at"] not in ("haunt", "off") and e["at"] not in LOC_SLOTS:
            errors.append(f"schedule {sid}: unknown location {e['at']}")
        h = e["from"]
        while True:
            hours[h % 24] += 1
            h += 1
            if h % 24 == e["to"] % 24:
                break
    if any(c != 1 for c in hours):
        errors.append(f"schedule {sid}: hours not covered exactly once {hours}")
for n in npcs.values():
    if n.get("schedule") not in schedules:
        errors.append(f"npc {n['id']}: unknown schedule {n.get('schedule')}")
for f in furniture:
    fx = f.get("effects", {})
    for k in fx:
        if k not in ("sleep", "quality", "daily", "cook_discount"):
            errors.append(f"furniture {f['id']}: unknown effect {k}")
    for s_ in fx.get("quality", {}):
        if s_ not in skills:
            errors.append(f"furniture {f['id']}: unknown skill {s_}")
    for n_ in fx.get("daily", {}):
        if n_ not in NEEDS:
            errors.append(f"furniture {f['id']}: unknown need {n_}")
for sname, weights in weather.get("seasons", {}).items():
    for w in weights:
        if w not in weather.get("types", {}):
            errors.append(f"weather season {sname}: unknown type {w}")
for wid, w in weather.get("types", {}).items():
    for n_ in w.get("hourly", {}):
        if n_ not in NEEDS:
            errors.append(f"weather {wid}: unknown need {n_}")
for n in npcs.values():
    if n.get("romance") and n.get("historical"):
        errors.append(f"npc {n['id']}: romance is only allowed with fictional characters")
for e in eras.values():
    for w in e.get("climate", {}):
        if w not in weather.get("types", {}):
            errors.append(f"era {e['id']}: climate names unknown weather {w}")
if set(weather.get("seasons", {})) != {"Spring", "Summer", "Autumn", "Winter"}:
    errors.append("weather: need exactly the four seasons")
for ev in events:
    for e in ev.get("eras", []):
        if e != "all" and e not in eras:
            errors.append(f"event {ev['id']}: unknown era {e}")
    for c in ev.get("careers", []):
        if c not in careers:
            errors.append(f"event {ev['id']}: unknown career {c}")

def check_cond(c, where):
    t = c.get("type")
    if t not in COND_TYPES:
        errors.append(f"{where}: unknown condition type {t}")
        return
    if t in ("any", "all"):
        for sub in c.get("of", []):
            check_cond(sub, where)
    if t in ("counter", "total"):
        key = c.get("key", "")
        kind, _, arg = key.partition(":")
        if kind == "talk" and arg not in npcs:
            errors.append(f"{where}: talk counter for unknown npc {arg}")
        if kind == "action" and arg not in action_ids:
            errors.append(f"{where}: unknown action id {arg}")
        if kind in ("create", "sell") and arg not in WORK_TYPES and arg != "collection":
            errors.append(f"{where}: unknown work type {arg}")
        if kind == "visit" and arg not in LOC_SLOTS:
            errors.append(f"{where}: unknown location {arg}")
    if t == "rel" and c.get("npc") not in npcs:
        errors.append(f"{where}: rel with unknown npc {c.get('npc')}")
    if t == "skill" and c.get("skill") not in skills:
        errors.append(f"{where}: unknown skill {c.get('skill')}")
    if t == "era" and c.get("era") not in eras:
        errors.append(f"{where}: unknown era {c.get('era')}")
    if t == "best" and c.get("work") not in WORK_TYPES:
        errors.append(f"{where}: unknown work type {c.get('work')}")

for p in plots.values():
    if not p:
        continue
    who = p.get("character", "any")
    if who != "any" and who not in characters:
        errors.append(f"plot {p['id']}: unknown character {who}")
    if not p.get("steps"):
        errors.append(f"plot {p['id']}: no steps")
    ids = [s.get("id") for s in p.get("steps", [])]
    if len(ids) != len(set(ids)):
        errors.append(f"plot {p['id']}: duplicate step ids {ids}")
    for s in p.get("steps", []):
        where = f"plot {p['id']}/{s.get('id')}"
        if "choices" in s:
            if len(s["choices"]) < 2:
                errors.append(f"{where}: a choice needs at least two options")
            for c in s["choices"]:
                for k in ("id", "label", "text"):
                    if k not in c:
                        errors.append(f"{where}: choice missing {k}")
                for npc_id in c.get("rewards", {}).get("relationships", {}):
                    if npc_id not in npcs:
                        errors.append(f"{where}: choice rewards unknown npc {npc_id}")
            want = f"chose:{p['id']}:{s['id']}"
            if not any(c.get("flag") == want for c in s.get("conditions", [])):
                errors.append(f"{where}: choice step must wait for flag {want}")
        for k in ("id", "title", "objective", "conditions"):
            if k not in s:
                errors.append(f"{where}: missing {k}")
        for c in s.get("conditions", []):
            check_cond(c, where)
        for npc_id in s.get("dialogue", {}):
            if npc_id not in npcs:
                errors.append(f"{where}: dialogue for unknown npc {npc_id}")

# Every historical character has a story.
for cid in characters:
    if cid != "custom" and not any(p and p.get("character") == cid for p in plots.values()):
        errors.append(f"character {cid} has no plot")

# Day 38: commissions need a fee and request texts for every kind of work a career produces.
_com = load("commissions.json") or {}
for c in careers.values():
    for a in c.get("actions", []):
        t = a.get("produce", {}).get("type")
        if t and (t not in _com.get("base_fee", {}) or not _com.get("requests", {}).get(t)):
            errors.append(f"commissions: no fee or request text for {t} (career {c.get('id')})")
for t in list(_com.get("base_fee", {})) + list(_com.get("requests", {})):
    if t not in WORK_TYPES:
        errors.append(f"commissions: unknown work type {t}")

# Day 37: exhibitions must sit in a real era and place, accept real work types, and be judgeable.
_exh = load("exhibitions.json") or []
_loc_ids = {l["id"] for l in (load("locations.json") or [])}
_exh_ids = set()
for e in _exh:
    where = f"exhibition {e.get('id')}"
    for k in ("id", "era", "name", "location", "accepts", "every", "judge", "jury", "fee", "prize", "rep", "accepted", "refused"):
        if k not in e:
            errors.append(f"{where}: missing {k}")
    if e.get("id") in _exh_ids:
        errors.append(f"{where}: duplicate id")
    _exh_ids.add(e.get("id"))
    if e.get("era") not in eras:
        errors.append(f"{where}: unknown era {e.get('era')}")
    if e.get("location") not in _loc_ids:
        errors.append(f"{where}: unknown location {e.get('location')}")
    for t in e.get("accepts", []):
        if t not in WORK_TYPES:
            errors.append(f"{where}: unknown work type {t}")
    if not (0 <= int(e.get("judge", 0)) < int(e.get("every", 14))):
        errors.append(f"{where}: judge day must be within the cycle")
    if int(e.get("jury", 0)) > 0 and not e.get("refused"):
        errors.append(f"{where}: a juried show needs refusal text")
for era_id in eras:
    if not any(e.get("era") == era_id for e in _exh):
        errors.append(f"era {era_id} has no exhibition")

# Day 36: memoirs use story conditions; every counter key must be one the game actually bumps.
_mem = load("memoirs.json") or []
_bumped = set()
for _root, _dirs, _files in os.walk(os.path.join(ROOT, "..", "scripts")):
    for _f in _files:
        if _f.endswith(".gd"):
            _bumped |= set(re.findall(r'bump\("([a-z_:]+)', open(os.path.join(_root, _f), encoding="utf-8").read()))
def _key_known(k):
    return k in _bumped or any(b.endswith(":") and k.startswith(b) for b in _bumped)
_seen = set()
def _mem_cond(c, where):
    t = c.get("type")
    if t in ("any", "all"):
        for sub in c.get("of", []):
            _mem_cond(sub, where)
        return
    check_cond(c, where)
    if t in ("counter", "total") and not _key_known(c.get("key", "")):
        errors.append(f"{where}: counter '{c.get('key')}' is never bumped by the game")
for m in _mem:
    where = f"memoir {m.get('id')}"
    for k in ("id", "title", "text", "when", "bio"):
        if k not in m:
            errors.append(f"{where}: missing {k}")
    if m.get("id") in _seen:
        errors.append(f"{where}: duplicate id")
    _seen.add(m.get("id"))
    if "when" in m:
        _mem_cond(m["when"], where)
    # The biography says "they ...": a clause must agree with it (day 43 bug: "they was accepted").
    if re.match(r"(was|were|has|is|are)\b", m.get("bio", "")) or re.search(r"\btheir\b(?!})", m.get("bio", "")):
        errors.append(f"{where}: bio clause must agree with he, she and they: use {{were}} and {{their}} ({m.get('bio')})")

# Day 44: apprentices need names in every era.
_appr = load("apprentices.json") or {}
for era_id in eras:
    if not _appr.get("names", {}).get(era_id):
        errors.append(f"apprentices: no names for era {era_id}")

# Day 42: critics need a paper for every era, review lines for every outcome, and two %s slots.
_crit = load("critics.json") or {}
for era_id in eras:
    if era_id not in _crit.get("eras", {}):
        errors.append(f"critics: no paper for era {era_id}")
for outcome in ("medal", "accepted", "refused", "scandal"):
    lines = _crit.get("reviews", {}).get(outcome, [])
    if not lines:
        errors.append(f"critics: no review lines for {outcome}")
    for ln in lines:
        if ln.count("%s") != 2:
            errors.append(f"critics: review line needs exactly two %s: {ln[:40]}")
    if outcome not in _crit.get("demand", {}):
        errors.append(f"critics: no demand shift for {outcome}")

# Day 39: guide tips use story conditions (plus need_below on a real need).
_guide = load("guide.json") or []
_gids = set()
for h in _guide:
    where = f"guide tip {h.get('id')}"
    if h.get("id") in _gids:
        errors.append(f"{where}: duplicate id")
    _gids.add(h.get("id"))
    if not h.get("text"):
        errors.append(f"{where}: missing text")
    c = h.get("when", {})
    if c.get("type") == "need_below" and c.get("need") not in ("hunger", "energy", "social", "inspiration", "health"):
        errors.append(f"{where}: unknown need {c.get('need')}")
    _mem_cond(c, where)

# Day 66: every historical character closes with a coda; invented ones don't.
for cid, ch in characters.items():
    if not 0 <= int(ch.get("home_level", 1)) <= 3:
        errors.append(f"character {cid}: home_level must be 0–3 (garret to studio apartment)")
    if ch.get("invented"):
        # day 169: an invented life says so in its blurb and its coda
        if "invented" not in ch.get("blurb", "").lower() or " is invented" not in ch.get("coda", ""):
            errors.append(f"character {cid}: an invented life must say so in its blurb and coda")
    elif cid != "custom" and not ch.get("coda", "").startswith("The real "):
        errors.append(f"character {cid}: needs a coda starting 'The real …'")

# Day 77: How to play sections need a title and text, and only known {placeholders}.
for h in (load("help.json") or []):
    if not h.get("title") or not h.get("text"):
        errors.append(f"help: section missing title or text: {h}")
    for ph in re.findall(r"\{(\w+)\}", h.get("text", "")):
        if ph not in ("move", "interact", "journal", "how", "settings", "save", "load"):
            errors.append(f"help '{h.get('title')}': unknown placeholder {{{ph}}}")

# Day 122: prop sizes, read from both painters so data and art never disagree.
_PROP_SIZES = {}
_TALL = {k: [int(n) for n in v.split(",")] for k, v in re.findall(r'"(\w+)": \[([\d, ]+)\]', open(os.path.join(ROOT, "..", "scripts", "art", "props.gd"), encoding="utf-8").read().split("const TALL := {")[1].split("}")[0])}
for _pf in ("props.gd", "street_props.gd"):
    _src = open(os.path.join(ROOT, "..", "scripts", "art", _pf), encoding="utf-8").read()
    for _k, _w, _h in re.findall(r'"(\w+)": Vector2i\((\d+), (\d+)\)', _src.split("const SIZES")[1].split("}")[0]):
        _PROP_SIZES[_k] = (int(_w), int(_h))
# Day 239: the travel places' pictures are data: known steps, whole pixels, real colours.
_ARGS = {"r": 6, "d": 6, "l": 6, "t": 6, "s": 8, "x": 5}
def _check_steps(_kind, _steps):
    for _o in _steps:
        if not _o or _ARGS.get(_o[0]) != len(_o):
            errors.append(f"travel prop {_kind}: bad step {str(_o)[:60]}")
        elif _o[0] == "x":
            _check_steps(_kind, _o[4])
        elif not re.fullmatch(r"#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})", str(_o[5])):
            errors.append(f"travel prop {_kind}: bad colour {_o[5]!r}")
        elif any(not isinstance(_n, int) for _i, _n in enumerate(_o) if _i not in (0, 5)):
            errors.append(f"travel prop {_kind}: positions must be whole numbers: {str(_o)[:60]}")
for _k, _v in (load("travel_props.json") or {}).get("kinds", {}).items():
    if _k in _PROP_SIZES:
        errors.append(f"travel prop {_k}: another painter already draws that kind")
    _PROP_SIZES[_k] = tuple(_v["size"])
    _check_steps(_k, _v["steps"])

_locs_by_id = {l['id']: l for l in (load('locations.json') or [])}
# Day 122: places that only existed in some eras name real eras.
for _l in _locs_by_id.values():
    for _e in _l.get("eras", []):
        if _e not in eras:
            errors.append(f"location {_l['id']}: unknown era {_e}")
# Day 122: no two people share an id.
_seen_ids = set()
for _n in _npc_list:
    if _n["id"] in _seen_ids:
        errors.append(f"npc {_n['id']}: id used twice")
    _seen_ids.add(_n["id"])

# Day 152: lasting choices refer to choices that exist ("pid:choice").
# Day 182: skill-locked choices name real skills at levels 2-10, and every decision keeps at
# least one option anyone can take, so a story can never stall on a skill.
_skill_ids = set(load("skills.json") or {})
for _pid, _p in plots.items():
    for _s in _p.get("steps", []):
        _ch = _s.get("choices", [])
        if _ch and all(_c.get("requires") for _c in _ch):
            errors.append(f"plot {_pid} step {_s['id']}: every choice is skill-locked")
        for _c in _ch:
            for _sk, _lv in (_c.get("requires") or {}).items():
                if _sk.startswith("rel:"):   # day 187: friendship gates
                    if _sk[4:] not in npcs:
                        errors.append(f"plot {_pid} step {_s['id']} choice {_c['id']}: unknown person {_sk[4:]}")
                    elif not (isinstance(_lv, int) and 10 <= _lv <= 100):
                        errors.append(f"plot {_pid} step {_s['id']} choice {_c['id']}: friendship {_lv} not in 10-100")
                    continue
                if _sk not in _skill_ids:
                    errors.append(f"plot {_pid} step {_s['id']} choice {_c['id']}: unknown skill {_sk}")
                elif not (isinstance(_lv, int) and 2 <= _lv <= 10):
                    errors.append(f"plot {_pid} step {_s['id']} choice {_c['id']}: {_sk} level {_lv} not in 2-10")
            if _c.get("requires") and "[" in _c.get("label", ""):
                errors.append(f"plot {_pid} step {_s['id']} choice {_c['id']}: the game adds the [skill] tag itself")
        for _cd in _s.get("conditions", []):
            if _cd.get("type") == "skill" and _cd.get("skill") not in _skill_ids:
                errors.append(f"plot {_pid} step {_s['id']}: unknown skill {_cd.get('skill')}")
# Day 185: skill unlocks carry exactly the skill they open on, at levels 2-10.
for _l in load("locations.json") or []:
    for _a in _l.get("actions", []):
        if _a.get("unlock"):
            _sk = (_a.get("requires") or {}).get("skill") or {}
            if len(_sk) != 1:
                errors.append(f"location {_l['id']} action {_a['id']}: an unlock needs exactly one skill")
            for _s, _lv in _sk.items():
                if _s not in _skill_ids or not (isinstance(_lv, int) and 2 <= _lv <= 10):
                    errors.append(f"location {_l['id']} action {_a['id']}: bad unlock {_s} {_lv}")
# Day 189: promotions can need skills; they must be real skills at levels 1-10.
import glob as _glob
for _cf in _glob.glob(os.path.join(ROOT, "careers", "*.json")):
    _car = json.load(open(_cf, encoding="utf-8"))
    for _n, _r in enumerate(_car.get("ranks", []), 1):
        for _sk, _lv in (_r.get("skills") or {}).items():
            if _sk not in _skill_ids or not (isinstance(_lv, int) and 1 <= _lv <= 10):
                errors.append(f"career {_car['id']} rank {_n}: bad promotion skill {_sk} {_lv}")
# Day 191: teachers teach a real skill, to a level 2-10, and say how.
for _nid, _n in npcs.items():
    _t = _n.get("teaches")
    if _t is not None:
        if _t.get("skill") not in _skill_ids or not (isinstance(_t.get("level"), int) and 2 <= _t["level"] <= 10) or not _t.get("how"):
            errors.append(f"npc {_nid}: bad teaches {_t}")
# Day 194: every story goal carries the keys its type is read with (plots.gd cond_met), so a
# goal can never fail at run time. A money goal with "value" instead of "amount" once hung CI.
_COND_KEYS = {"counter": ["key"], "total": ["key", "value"], "skill": ["skill", "level"], "rank": ["rank"],
    "money": ["amount"], "rep": ["value"], "rel": ["npc", "value"], "era": ["era"], "best": ["work", "min"],
    "flag": ["flag"], "days": ["value"], "home": ["level"], "collection": ["count"], "need_below": ["need", "value"],
    "any": ["of"], "all": ["of"]}
def _check_cond(_pid, _sid, _c):
    _t = _c.get("type", "")
    if _t not in _COND_KEYS:
        errors.append(f"plot {_pid} step {_sid}: unknown goal type {_t!r}")
        return
    for _k in _COND_KEYS[_t]:
        if _k not in _c:
            errors.append(f"plot {_pid} step {_sid}: {_t} goal needs {_k!r}")
    for _sub in _c.get("of", []):
        _check_cond(_pid, _sid, _sub)
for _pid, _p in plots.items():
    for _s in _p.get("steps", []):
        for _c in _s.get("conditions", []):
            _check_cond(_pid, _s["id"], _c)
# Day 194: a GDScript file with two functions of the same name doesn't load, and Godot then
# waits forever instead of failing; catch it here in a second.
import glob as _g2
for _gd in _g2.glob(os.path.join(ROOT, "..", "tests", "*.gd")) + _g2.glob(os.path.join(ROOT, "..", "scripts", "**", "*.gd"), recursive=True):
    _seen = {}
    for _ln, _line in enumerate(open(_gd, encoding="utf-8"), 1):
        _m = re.match(r"^(?:static\s+)?func\s+(\w+)\s*\(", _line)
        if _m:
            if _m.group(1) in _seen:
                errors.append(f"{os.path.relpath(_gd, os.path.join(ROOT, '..'))}:{_ln}: function {_m.group(1)} already declared at line {_seen[_m.group(1)]}")
            _seen[_m.group(1)] = _ln
_choice_flags = {f"{_pid}:{_c['id']}" for _pid, _p in plots.items() for _s in _p.get("steps", []) for _c in _s.get("choices", [])}
# day 159: flags that story actions set count as choices too (e.g. Verlaine's evening at home)
_choice_flags |= {_f for _p in plots.values() for _s in _p.get("steps", []) for _a in _s.get("actions", []) for _f in _a.get("set_flags", [])}
def _check_choice_flag(where, f):
    if f not in _choice_flags:
        errors.append(f"{where}: refers to unknown choice {f}")
for _pid, _p in plots.items():
    for _s in _p.get("steps", []):
        for _k in ("intro_if", "outro_if", "objective_if"):
            for _v in _s.get(_k, []):
                _check_choice_flag(f"plot {_pid}/{_s['id']}", _v.get("flag", ""))
for _nid, _n in npcs.items():
    for _v in _n.get("lines_if", []):
        _check_choice_flag(f"npc {_nid}", _v.get("flag", ""))
        if not _v.get("lines"):
            errors.append(f"npc {_nid}: lines_if without lines")
for _cid, _ts in (load("life_threads.json") or {}).items():
    for _t in _ts:
        for _w in _t.get("when", []):
            _check_choice_flag(f"life_threads {_cid}", _w.get("flag", ""))

# Day 167: a step with a choice says so in its objective.
for _pid, _p in plots.items():
    for _s in _p.get("steps", []):
        if _s.get("choices") and not any(w in _s.get("objective", "").lower() for w in ("decide", "choose", "choice")):
            errors.append(f"plot {_pid}/{_s['id']}: a step with a choice should say 'decide' in its objective")

# Day 175: life places — who they're for, names by life and era, props that follow story events.
_careers_known = set((load("manifest.json") or {}).get("careers", []))
_steps_known = {f"{_pid}:{_s['id']}" for _pid, _p in plots.items() for _s in _p.get("steps", [])}
for _sid in (load("manifest.json") or {}).get("scenes", []):
    _sc = load(f"scenes/{_sid}.json") or {}
    _r = _sc.get("reach", {})
    if _r.get("requires_flag") and _r["requires_flag"] not in _choice_flags:
        errors.append(f"scene {_sid}: reach needs flag {_r['requires_flag']}, which no choice sets")
    for _c in _r.get("careers", []):
        if _c not in _careers_known:
            errors.append(f"scene {_sid}: reach names unknown career {_c}")
    for _l in list(_r.get("lives", [])) + list(_r.get("by_life", {}).keys()):
        if _l not in characters:
            errors.append(f"scene {_sid}: reach names unknown life {_l}")
    for _i, _pr in enumerate(_sc.get("props", [])):
        for _l in _pr.get("lives", []):
            if _l not in characters:
                errors.append(f"scene {_sid} prop {_i}: unknown life {_l}")
        if _pr.get("after_step") and _pr["after_step"] not in _steps_known:
            errors.append(f"scene {_sid} prop {_i}: after_step {_pr['after_step']} isn't a story step")
for _l in (load("locations.json") or []):
    for _k, _v in _l.get("life_names", {}).items():
        _who = _k.split(":")[0]
        if _who not in characters:
            errors.append(f"location {_l['id']}: life name for unknown life {_k}")
        if ":" in _k and _k.split(":")[1] not in eras:
            errors.append(f"location {_l['id']}: life name {_k} has an unknown era")
        if isinstance(_v, dict):
            for _st in _v:
                if _st and _st not in _steps_known:
                    errors.append(f"location {_l['id']}: name change after unknown step {_st}")
    for _e in _l.get("era_names", {}):
        if _e not in eras:
            errors.append(f"location {_l['id']}: era name for unknown era {_e}")

# Day 149: a later chapter follows a story of the same life.
for _pid, _p in plots.items():
    if _p.get("after"):
        _a = plots.get(_p["after"])
        if not _a:
            errors.append(f"plot {_pid}: comes after unknown story {_p['after']}")
        elif _a.get("character") != _p.get("character"):
            errors.append(f"plot {_pid}: a later chapter must belong to the same life as {_p['after']}")
        if not _p.get("era"):
            errors.append(f"plot {_pid}: a later chapter needs its own era")

# Day 135: a guest story's own era is a real one.
for _pid, _p in plots.items():
    if _p.get("era") and _p["era"] not in eras:
        errors.append(f"plot {_pid}: unknown era {_p['era']}")

# Day 147: life threads belong to real lives and name people who are there in that life's era.
for _cid, _ts in (load("life_threads.json") or {}).items():
    if _cid not in characters:
        errors.append(f"life_threads: unknown character {_cid}")
        continue
    _era = characters[_cid].get("era")
    for _t in _ts:
        _k = _t.get("kind")
        if _k not in ("bond", "allowance", "debt"):
            errors.append(f"life_threads {_cid}: unknown kind {_k}")
        if _k == "bond":
            _n = npcs.get(_t.get("npc"))
            if not _n:
                errors.append(f"life_threads {_cid}: bond with unknown npc {_t.get('npc')}")
            else:
                for _te in _t.get("eras", [_era]):   # day 151: threads can run in later chapters
                    if _te not in eras:
                        errors.append(f"life_threads {_cid}: unknown era {_te}")
                    elif _n.get("eras") and _te not in _n["eras"]:
                        errors.append(f"life_threads {_cid}: {_t.get('npc')} isn't around in {_te}")
            for _b in _t.get("beats", []):
                if not (_b.get("title") and _b.get("text")) or not (0 < int(_b.get("at", 0)) <= 100):
                    errors.append(f"life_threads {_cid}: bad beat {_b}")
        if _k == "allowance" and (float(_t.get("amount", 0)) <= 0 or int(_t.get("every", 0)) <= 0):
            errors.append(f"life_threads {_cid}: allowance needs an amount and a period")
        if _k == "debt" and int(_t.get("start", 0)) <= 0:
            errors.append(f"life_threads {_cid}: debt needs a start")

# Day 131: the player's fact-and-fiction guide keeps up with the data.
import subprocess as _sp
_ff = _sp.run([sys.executable, os.path.join(ROOT, "..", "tools", "fact_fiction.py"), "--check"], capture_output=True, text=True)
if _ff.returncode != 0:
    errors.append(_ff.stdout.strip() or _ff.stderr.strip() or "docs/FACT_AND_FICTION.md check failed")

# Day 89: scenes — rectangular maps, every character explained, doors lead to real places.
_manifest = load("manifest.json") or {}
_scene_variants = []
for sid in _manifest.get("scenes", []):
    _base = load(f"scenes/{sid}.json") or {}
    _scene_variants.append((sid, _base, f"scene {sid}"))
    # day 170: an era's own layout is checked like a scene of its own
    for _e, _ov in _base.get("maps_by_era", {}).items():
        if _e not in eras:
            errors.append(f"scene {sid}: map for unknown era {_e}")
        _v = dict(_base); _v.update(_ov); _v.pop("maps_by_era", None)
        if len(_v.get("map", [])) != len(_base.get("map", [])) or len(_v["map"][0]) != len(_base["map"][0]):
            errors.append(f"scene {sid}: the {_e} map must be the same size as the usual one")
        for _ch in _base.get("slots", {}):
            if _ch not in "".join(_v.get("map", [])):
                errors.append(f"scene {sid}: the {_e} map lost the door {_ch!r}")
        _scene_variants.append((sid, _v, f"scene {sid} ({_e})"))
for sid, sc, where in _scene_variants:
    rows = sc.get("map", [])
    if not rows:
        errors.append(f"{where}: empty map")
        continue
    if len({len(r) for r in rows}) != 1:
        errors.append(f"{where}: rows have different lengths")
    legend, slots = sc.get("legend", {}), sc.get("slots", {})
    for ch in sorted(set("".join(rows))):
        if ch not in legend and ch not in slots:
            errors.append(f"{where}: map character {ch!r} isn't in the legend or slots")
    for ch, loc in slots.items():
        if loc not in _loc_ids:
            errors.append(f"{where}: slot {ch!r} leads to unknown place {loc}")
    for ch in sc.get("solid_slots", []):
        if ch not in slots:
            errors.append(f"{where}: solid slot {ch!r} isn't a slot")
    # v3.2: residents live at a place in this scene, in real eras; scene_only NPCs aren't in Paris.
    for r in sc.get("residents", []):
        if r.get("npc") not in npcs:
            errors.append(f"{where}: resident {r.get('npc')} isn't an NPC")
        if r.get("at") not in slots.values():
            errors.append(f"{where}: resident {r.get('npc')} is at {r.get('at')}, not a place in this scene")
        _open_eras = _locs_by_id.get(r.get("at"), {}).get("eras")
        if _open_eras and any(e not in _open_eras for e in r.get("eras", [])):
            errors.append(f"{where}: resident {r.get('npc')} is at {r.get('at')} in an era it didn't exist")
        for e in r.get("eras", []):
            if e not in eras:
                errors.append(f"{where}: resident {r.get('npc')} has unknown era {e}")
    if sid != "seine":
        _ret = sc.get("reach", {}).get("return_at", "country_station")
        if _ret not in slots.values():
            errors.append(f"{where}: needs a {_ret} place to get back to Paris")
        _from = sc.get("reach", {}).get("from", "station")
        if _from not in (load("scenes/seine.json") or {}).get("slots", {}).values():
            errors.append(f"{where}: you leave Paris from {_from}, which isn't on the Seine")
        for e in sc.get("reach", {}).get("eras", []):
            if e not in eras:
                errors.append(f"{where}: reachable in unknown era {e}")
    # Day 122: props in real eras, with short captions.
    for pr in sc.get("props", []):
        for e in pr.get("eras", []) + list(pr.get("notes", {}).keys()):
            if e not in eras:
                errors.append(f"{where}: prop {pr.get('kind')} has unknown era {e}")
        for n in [pr.get("note", "")] + list(pr.get("notes", {}).values()):
            if len(n) > 170:
                errors.append(f"{where}: prop {pr.get('kind')} caption over 170 characters: {n[:40]}")
    # Day 127: night glows are [dx, dy, "#colour", size, strength].
    for pr in sc.get("props", []):
        for g in pr.get("glow", []):
            if len(g) != 5 or not str(g[2]).startswith("#") or not (0 < float(g[3]) <= 256) or not (0 < float(g[4]) <= 2):
                errors.append(f"{where}: bad glow on {pr.get('kind')}: {g}")
    # Day 125: a caption is only useful if you can stand beside it.
    def _open_tile(x, y):
        if not (0 <= y < len(rows) and 0 <= x < len(rows[0])):
            return False
        ch = rows[y][x]
        if ch in slots:
            return ch not in sc.get("solid_slots", [])
        return not legend.get(ch, {}).get("solid")
    for pr in sc.get("props", []):
        if not (pr.get("note") or pr.get("notes")):
            continue
        _w, _h = _PROP_SIZES.get(pr.get("kind"), (1, 1))
        _near = [(x, y) for x in range(pr["x"] - 1, pr["x"] + _w + 1) for y in range(pr["y"] - 1, pr["y"] + _h + 1)]
        if not any(_open_tile(x, y) for x, y in _near):
            errors.append(f"{where}: the caption on {pr.get('kind')} at {pr['x']},{pr['y']} can't be read — no open tile beside it")
    # Day 92: props mustn't cut the street apart — every walkable tile and every door's step is reachable.
    # Day 122: checked in every era, since solid props come and go.
    for _era in sorted(eras):
      _blocked = set()
      for pr in sc.get("props", []):
        if pr.get("solid") and (not pr.get("eras") or _era in pr["eras"]):
            _w, _h = _PROP_SIZES.get(pr.get("kind"), (1, 1))
            if pr["kind"] in _TALL:      # only the trunk is in the way
                _blocked |= {(pr["x"] + cx // 16, pr["y"] + _h - 1) for cx in _TALL[pr["kind"]]}
            else:
                _blocked |= {(pr["x"] + i, pr["y"] + j) for i in range(_w) for j in range(_h)}
      for (_bx, _by) in _blocked:
          if 0 <= _by < len(rows) and 0 <= _bx < len(rows[0]) and rows[_by][_bx] in slots:
              errors.append(f"{where}: a solid prop covers place {rows[_by][_bx]!r} in {_era}")
      def _walk(x, y):
        if not (0 <= y < len(rows) and 0 <= x < len(rows[0])):
            return False
        if (x, y) in _blocked:
            return False
        ch = rows[y][x]
        if ch in slots:
            return ch not in sc.get("solid_slots", [])
        return not legend.get(ch, {}).get("solid")
      _open = [(x, y) for y in range(len(rows)) for x in range(len(rows[0])) if _walk(x, y)]
      if _open:
          _seen, _todo = {_open[0]}, [_open[0]]
          while _todo:
              cx, cy = _todo.pop()
              for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                  if (nx, ny) not in _seen and _walk(nx, ny):
                      _seen.add((nx, ny)); _todo.append((nx, ny))
          _cut = [t for t in _open if t not in _seen]
          if _cut:
              errors.append(f"{where}: {len(_cut)} walkable tiles can't be reached in {_era}, e.g. {_cut[0]}")
          for y, r in enumerate(rows):
              for x, ch in enumerate(r):
                  if ch in sc.get("solid_slots", []) and not any((nx, ny) in _seen for nx, ny in ((x, y + 1), (x, y - 1), (x + 1, y), (x - 1, y))):
                      errors.append(f"{where}: door {ch!r} has no open step beside it in {_era}")

    # Day 94: fairy-light strings stay inside the map.
    for i, g in enumerate(sc.get("garlands", [])):
        for end in ("from", "to"):
            pt = g.get(end, [])
            if len(pt) != 2 or not (0 <= pt[0] <= len(rows[0]) and 0 <= pt[1] <= len(rows)):
                errors.append(f"{where} garland {i}: bad {end} point {pt}")
    # Day 91: props are known kinds and stay inside the map.
    _psizes = _PROP_SIZES   # day 122: both painters
    for i, pr in enumerate(sc.get("props", [])):
        k = pr.get("kind")
        if k not in _psizes:
            errors.append(f"{where} prop {i}: unknown kind {k}")
            continue
        pw, ph = _psizes[k]
        if pr.get("x", -1) < 0 or pr.get("y", -1) < 0 or pr["x"] + pw > len(rows[0]) or pr["y"] + ph > len(rows):
            errors.append(f"{where} prop {i} ({k}): outside the map")
    # Day 90: façades sit on solid wall/roof tiles and stay inside the map.
    _fac = open(os.path.join(ROOT, "..", "scripts", "art", "facades.gd"), encoding="utf-8").read()
    _styles = set(re.findall(r'^\t"(\w+)": \[', _fac.split("const STYLE_WALLS")[1].split("}")[0], re.M))
    _shops = set(re.findall(r'"(\w*)": \[', _fac.split("const SHOPS")[1].split("}")[0]))
    for i, b in enumerate(sc.get("buildings", [])):
        bw = f"{where} building {i}"
        x, y, w, h = (int(b.get(k, -1)) for k in ("x", "y", "w", "h"))
        if x < 0 or y < 0 or w < 1 or h < 1 or x + w > len(rows[0]) or y + h > len(rows):
            errors.append(f"{bw}: outside the map")
            continue
        if b.get("style") not in _styles:
            errors.append(f"{bw}: unknown style {b.get('style')}")
        if b.get("shop", "") not in _shops:
            errors.append(f"{bw}: unknown shop {b.get('shop')}")
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                ch = rows[yy][xx]
                if not (legend.get(ch, {}).get("solid") or ch in sc.get("solid_slots", [])):
                    errors.append(f"{bw}: covers walkable tile {ch!r} at {xx},{yy}")
                    break
        if "door" in b:
            ch = rows[y + h - 1][x + int(b["door"])]
            # Day 239: in the travel places you stand on the step in front of the door, one tile down.
            _step = rows[y + h][x + int(b["door"])] if y + h < len(rows) else ""
            if ch not in slots and _step not in slots:
                errors.append(f"{bw}: door isn't on a door slot ({ch!r})")

# v3: history cards — triggers point at real plot steps or eras, ids are unique, choices are complete.
_hist_ids = set()
_chars = set(characters)
for hid in _manifest.get("history", []):
    hf = load(f"history/{hid}.json") or {}
    if hid != "world" and hid not in _chars:
        errors.append(f"history {hid}: not a character (or 'world')")
    for c in hf.get("cards", []):
        w = f"history {hid}/{c.get('id')}"
        if c.get("id") in _hist_ids:
            errors.append(f"{w}: duplicate id")
        _hist_ids.add(c.get("id"))
        for k in ("date", "title", "text"):
            if not c.get(k):
                errors.append(f"{w}: missing {k}")
        if not isinstance(c.get("year"), int):
            errors.append(f"{w}: year must be a whole number")
        t = c.get("after", {})
        if "plot_done" in t:
            if t["plot_done"] not in plots:
                errors.append(f"{w}: unknown plot {t['plot_done']}")
        elif "plot" in t:
            if t["plot"] not in plots:
                errors.append(f"{w}: unknown plot {t['plot']}")
            elif t.get("step") not in [st["id"] for st in plots[t["plot"]].get("steps", [])]:
                errors.append(f"{w}: plot {t['plot']} has no step {t.get('step')}")
        elif "era" in t:
            if t["era"] not in eras:
                errors.append(f"{w}: unknown era {t['era']}")
        else:
            errors.append(f"{w}: no trigger")
        for _ek in c.get("effects", {}):
            if _ek not in ("money", "rep", "needs", "xp"):
                errors.append(f"{w}: unknown effect {_ek}")
        for _nk in c.get("effects", {}).get("needs", {}):
            if _nk not in ("inspiration", "social", "energy", "hunger", "health"):
                errors.append(f"{w}: unknown need {_nk}")
        for o in c.get("choices", []):
            if not (o.get("id") and o.get("label") and o.get("outcome")):
                errors.append(f"{w}: a choice needs id, label and outcome")

# v3: homes — every NPC has an address and a way home on the Seine scene.
_seine = load("scenes/seine.json") or {}
_exits = _seine.get("exits", {})
for k, xy in _exits.items():
    r = _seine["map"][xy[1]]
    ch = r[xy[0]]
    if _seine["legend"].get(ch, {}).get("solid") or ch in _seine.get("solid_slots", []):
        errors.append(f"scene seine: exit {k} is on a solid tile")
for nid, n in npcs.items():
    h = n.get("home", {})
    if not h.get("address"):
        errors.append(f"npc {nid}: no home address")
    _all_slots = set()
    for _sid in _manifest.get("scenes", []):
        _all_slots |= set((load(f"scenes/{_sid}.json") or {}).get("slots", {}).values())
    if "door" in h and h["door"] not in _all_slots:
        errors.append(f"npc {nid}: home door {h['door']} isn't in any scene")
    if "door" not in h and h.get("exit") not in _exits:
        errors.append(f"npc {nid}: home exit {h.get('exit')} isn't one of {sorted(_exits)}")
for cid, c in characters.items():
    if "home" in c and not c["home"].get("name"):
        errors.append(f"character {cid}: home without a name")

# v3.1: the "every era" memoir must name every era.
for m in (load("memoirs.json") or []):
    if m.get("id") == "all_eras":
        named = {w.get("key", "").split(":")[-1] for w in m["when"].get("of", [])}
        if named != set(eras):
            errors.append(f"memoir all_eras: lists {sorted(named)}, eras are {sorted(eras)}")

# v3.1: Le Jeu des Bohèmes — four suits with known careers, J/Q/K/A faces, every career taught.
_cards = load("cards.json") or {}
if _cards:
    _taught = set()
    _ids = set()
    for st in _cards.get("suits", []):
        if st.get("career") not in careers:
            errors.append(f"cards: suit {st.get('id')} has unknown career {st.get('career')}")
        _taught.add(st.get("career"))
        faces = _cards.get("faces", {}).get(st.get("id"), [])
        if sorted(f.get("rank") for f in faces) != ["A", "J", "K", "Q"]:
            errors.append(f"cards: suit {st.get('id')} needs exactly J, Q, K and A")
        for f in faces:
            if f.get("id") in _ids:
                errors.append(f"cards: duplicate person {f.get('id')}")
            _ids.add(f.get("id"))
            for k in ("name", "years", "bio", "look"):
                if not f.get(k):
                    errors.append(f"cards: {f.get('id')} has no {k}")
    for j in _cards.get("jokers", []):
        if j.get("career") not in careers:
            errors.append(f"cards: joker {j.get('id')} has unknown career {j.get('career')}")
        _taught.add(j.get("career"))
        for k in ("name", "years", "bio", "look", "title"):
            if not j.get(k):
                errors.append(f"cards: {j.get('id')} has no {k}")
    if _taught != set(careers):
        errors.append(f"cards: the deck should teach every career; missing {sorted(set(careers) - _taught)}")

# Every story step can be completed: what it counts exists, and the people and places it needs
# are there in that life's era (in Paris, or in a scene you can reach then).
import glob as _glob
_scenes = {sid: (load(f"scenes/{sid}.json") or {}) for sid in _manifest.get("scenes", [])}
_all_actions, _custom = set(), set()
def _collect(acts):
    for a in acts:
        _all_actions.add(a.get("id"))
        if a.get("counter"):
            _custom.add(a["counter"])
for c in careers.values():
    _collect(c.get("actions", []))
for l in (load("locations.json") or []):
    _collect(l.get("actions", []))
for pl in plots.values():
    for st in (pl or {}).get("steps", []):
        _collect(st.get("actions", []))
_all_actions |= {"card_game"}
_src_all = "".join(open(f, encoding="utf-8").read() for f in _glob.glob(os.path.join(ROOT, "..", "scripts", "**", "*.gd"), recursive=True))
_bumped = set(re.findall(r'bump\("([a-z_]+)"', _src_all))
def _npc_here(nid, era):
    n = npcs.get(nid)
    if not n:
        return False
    if not n.get("scene_only") and (era in n.get("eras", []) or "all" in n.get("eras", [])):
        return True
    for sid, sc in _scenes.items():
        if era in sc.get("reach", {}).get("eras", []):
            for r in sc.get("residents", []):
                if r.get("npc") == nid and era in r.get("eras", []):
                    return True
    return False
def _cond_ok(c, eras_):
    t = c.get("type")
    if t in ("any", "all"):
        return [m for sub in c.get("of", []) for m in _cond_ok(sub, eras_)]
    if t == "rel":
        return [] if any(_npc_here(c.get("npc"), e) for e in eras_) else [f"needs {c.get('npc')}, who isn't around in {sorted(eras_)}"]
    if t not in ("counter", "total"):
        return []
    k = c.get("key", "")
    pre, _, rest = k.partition(":")
    if not rest:
        return [] if (k in _custom or k in _bumped) else [f"counts '{k}', which nothing increases"]
    if pre == "action":
        return [] if rest in _all_actions else [f"counts action '{rest}', which doesn't exist"]
    if pre == "talk":
        return [] if any(_npc_here(rest, e) for e in eras_) else [f"needs a talk with {rest}, who isn't around in {sorted(eras_)}"]
    if pre == "visit_scene":
        return [] if any(e in _scenes.get(rest, {}).get("reach", {}).get("eras", []) for e in eras_) else [f"needs a trip to {rest}, not reachable in {sorted(eras_)}"]
    if pre == "submit":
        return [] if any(x.get("id") == rest and x.get("era") in eras_ for x in (load("exhibitions.json") or [])) else [f"needs a submission to {rest}, not held in {sorted(eras_)}"]
    if pre == "visit":
        return [] if rest in {l["id"] for l in (load("locations.json") or [])} else [f"needs a visit to {rest}, which doesn't exist"]
    return []
for pid, pl in plots.items():
    who = (pl or {}).get("character", "any")
    eras_ = {characters[who]["era"]} if who in characters else set(eras)
    if (pl or {}).get("era"):
        eras_ = {pl["era"]}   # day 149: a later chapter or guest story set in its own era
    for st in (pl or {}).get("steps", []):
        for c in st.get("conditions", []):
            for msg in _cond_ok(c, eras_):
                errors.append(f"plot {pid} step {st.get('id')}: {msg}")

# Every test_* function in run_tests.gd must be named in its TESTS list (days 27-34 were missed until day 35).
_src = open(os.path.join(ROOT, "..", "tests", "run_tests.gd"), encoding="utf-8").read()
_uncalled = sorted(set(re.findall(r"^func (test_\w+)\(", _src, re.M)) - set(re.findall(r'"(test_\w+)"', _src.split("const TESTS := [")[1].split("]")[0])))
for t in _uncalled:
    errors.append(f"run_tests.gd: {t} is never called")

# Day 206: the Gallery. Every work has a unique id, a level script, a real life that
# unlocks it, and the fields its intro and end cards show.
_gallery = load("gallery.json") or {}
_gids = set()
for _w in _gallery.get("works", []):
    _gid = _w.get("id", "")
    if _gid in _gids:
        errors.append(f"gallery: duplicate id {_gid}")
    _gids.add(_gid)
    if not os.path.exists(os.path.join(ROOT, "..", "scripts", "gallery", f"{_gid}.gd")):
        errors.append(f"gallery {_gid}: no scripts/gallery/{_gid}.gd")
    if _w.get("unlock_by") not in characters:
        errors.append(f"gallery {_gid}: unlock_by {_w.get('unlock_by')!r} isn't a character")
    for _k in ("title", "artist", "year", "kind", "how", "blurb", "about"):
        if not _w.get(_k):
            errors.append(f"gallery {_gid}: missing {_k}")
    if not isinstance(_w.get("public_domain"), bool):
        errors.append(f"gallery {_gid}: public_domain must be true or false")

# Day 209: what people do while they stand about (scripts/art/activity_props.gd KINDS).
_ACTS = {"easel", "sketchbook", "notebook", "book", "newspaper", "letter", "glass", "pipe", "cigarette", "camera", "guitar", "trumpet"}
for _n in (load("npcs.json") or []):
    if "activity" in _n and _n["activity"] not in _ACTS:
        errors.append(f"npc {_n['id']}: unknown activity {_n['activity']!r}")

# Day 209: scenes at each life's haunts.
_vg = load("vignettes.json") or {}
_vids = set()
for _who, _items in _vg.get("lives", {}).items():
    if _who not in characters:
        errors.append(f"vignettes: unknown life {_who}")
    for _v in _items:
        if _v["id"] in _vids:
            errors.append(f"vignettes: duplicate id {_v['id']}")
        _vids.add(_v["id"])
        if "era" in _v and _v["era"] not in eras:
            errors.append(f"vignette {_v['id']}: unknown era {_v['era']}")
        if _v.get("need") not in ("inspiration", "social", "energy", "hunger", "health"):
            errors.append(f"vignette {_v['id']}: unknown need {_v.get('need')}")
        for _k in ("location", "title", "text"):
            if not _v.get(_k):
                errors.append(f"vignette {_v['id']}: missing {_k}")

# Day 210: the café job has every era, and every menu item is one the shift knows how to draw.
_cj = load("cafe_job.json") or {}
_cj_items = {"coffee", "creme", "chocolate", "wine", "absinthe", "beer", "cocktail", "bread", "croissant", "omelette"}
for _e in eras:
    _ce = _cj.get("eras", {}).get(_e)
    if not _ce:
        errors.append(f"cafe_job: no café job in {_e}")
        continue
    for _it in _ce.get("menu", []):
        if _it not in _cj_items:
            errors.append(f"cafe_job {_e}: unknown menu item {_it}")
    if int(_e) >= 1925 and "absinthe" in _ce.get("menu", []):
        errors.append(f"cafe_job {_e}: absinthe was banned in France in 1915")

# Day 210: inner demons. Every life has one; it comes after a real story step; every card is
# written; and no whisper names a way of harming yourself.
_dm = load("demons.json") or {}
if not _dm.get("help_line"):
    errors.append("demons: the help line is missing")
_banned = ("kill", "die", "suicide", "poison", "swallow", "drown", "jump", "gun", "rope", "pills", "paint")
for _cid, _d in list(_dm.get("demons", {}).items()) + list(_dm.get("chapters", {}).items()):
    if _cid not in characters and _cid not in plots:
        errors.append(f"demons: unknown life {_cid}")
    _a = _d.get("after", {})
    if _a.get("plot") not in plots or _a.get("step") not in [s["id"] for s in plots[_a.get("plot")].get("steps", [])]:
        errors.append(f"demons {_cid}: 'after' isn't a story step")
    for _k in ("name", "intro", "weapon", "friend", "win", "lose"):
        if not _d.get(_k):
            errors.append(f"demons {_cid}: missing {_k}")
    if len(_d.get("whispers", [])) < 3:
        errors.append(f"demons {_cid}: needs at least three whispers")
    for _w in _d.get("whispers", []):
        if any(re.search(r"\b" + _b + r"\b", _w.lower()) for _b in _banned):
            errors.append(f"demons {_cid}: whisper mentions harm: {_w}")
for _cid in characters:
    if _cid != "custom" and _cid not in _dm.get("demons", {}):
        errors.append(f"demons: {_cid} has no inner demon")

# Day 210: confidences are only for real or invented people the game already has, and are full lines.
for _n in _npc_list:
    for _l in _n.get("lines_close", []):
        if not isinstance(_l, str) or len(_l) < 12:
            errors.append(f"npc {_n['id']}: a close line is too short")

# Day 211: letters: every life has some, ids unique, effects of the known kinds.
_lt_ids = set()
for _cid, _ls in list((load("letters.json") or {}).get("lives", {}).items()) + list((load("letters.json") or {}).get("chapters", {}).items()):
    if _cid not in characters and _cid not in plots:
        errors.append(f"letters: unknown life {_cid}")
    for _l in _ls:
        if _l.get("id") in _lt_ids:
            errors.append(f"letters: duplicate id {_l.get('id')}")
        _lt_ids.add(_l.get("id"))
        if not (_l.get("from") and _l.get("text")):
            errors.append(f"letters {_l.get('id')}: missing from or text")
        for _ek in _l.get("effects", {}):
            if _ek not in ("money", "rep", "needs", "xp"):
                errors.append(f"letters {_l.get('id')}: unknown effect {_ek}")
for _cid in characters:
    if _cid != "custom" and len((load("letters.json") or {}).get("lives", {}).get(_cid, [])) < 2:
        errors.append(f"letters: {_cid} gets fewer than two letters")

# Day 211: bills on the walls: every era has some, each with a title, a line and two colours.
import re as _re
for _e, _ps in (load("posters.json") or {}).get("eras", {}).items():
    if len(_ps) < 4:
        errors.append(f"posters: fewer than four in {_e}")
    for _p in _ps:
        if not (_p.get("text") and _p.get("sub")) or not all(_re.fullmatch(r"#[0-9a-fA-F]{6}", _p.get(c, "")) for c in ("bg", "fg")):
            errors.append(f"poster {_p.get('text')} in {_e}: missing text or bad colour")

for _sid, _ns in (load("posters.json") or {}).get("plaques", {}).items():
    if _sid not in (load("posters.json") or {}).get("paris_scenes", []) or len(_ns) < 3:
        errors.append(f"plaques: {_sid} is not a Paris scene or has too few streets")
# Day 212: birthdays are real dates, before the era they're kept in.
import datetime as _dt
for _cid, _b in (load("birthdays.json") or {}).get("lives", {}).items():
    try:
        _d = _dt.date.fromisoformat(_b.get("born", ""))
    except ValueError:
        errors.append(f"birthday {_cid}: bad date"); continue
    if _cid not in characters or _d.year >= int(characters[_cid].get("era", "0")) or not _b.get("line"):
        errors.append(f"birthday {_cid}: unknown life, born after its era, or no line")
for _nid, _bd in (load("birthdays.json") or {}).get("friends", {}).items():
    try:
        _dt.date.fromisoformat(_bd)
    except ValueError:
        errors.append(f"friend's birthday {_nid}: bad date")


# Day 212: overheard talk is between two real people of that era, and each line names its speaker.
_npc_by = {n["id"]: n for n in (load("npcs.json") or [])} if isinstance(load("npcs.json"), list) else {n["id"]: n for n in (load("npcs.json") or {}).get("npcs", [])}
for _p in (load("overheard.json") or {}).get("pairs", []):
    for _who in (_p.get("a"), _p.get("b")):
        if _who not in _npc_by or str(_p.get("era")) not in [str(e) for e in _npc_by[_who].get("eras", [])]:
            errors.append(f"overheard: {_who} is not in {_p.get('era')}")
    for _t in _p.get("talk", []):
        for _l in _t:
            if ":" not in _l:
                errors.append(f"overheard {_p.get('a')}/{_p.get('b')}: a line without a speaker")

# Day 212: favours are done at a place in the quarter, with known kinds of reward.
_seine_slots = set((load("scenes/seine.json") or {}).get("slots", {}).values())
import glob as _glob, os as _os
_all_places = set(_seine_slots) | {l.get("id") for l in (load("locations.json") or [])}
for _sf in _glob.glob(_os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "data", "scenes", "*.json")):
    _all_places |= set((json.load(open(_sf, encoding="utf-8")).get("slots", {}) or {}).values())
for _cid, _fs in list((load("favours.json") or {}).get("lives", {}).items()) + list((load("favours.json") or {}).get("chapters", {}).items()):
    if _cid not in characters and _cid not in plots:
        errors.append(f"favours: unknown life {_cid}")
    for _f in _fs:
        if _f.get("at") not in _all_places:
            errors.append(f"favour {_f.get('id')}: no place {_f.get('at')}")
        for _ek in _f.get("effects", {}):
            if _ek not in ("money", "rep", "needs", "xp"):
                errors.append(f"favour {_f.get('id')}: unknown effect {_ek}")
        for _sk in _f.get("effects", {}).get("xp", {}):
            if _sk not in ("painting", "poetry", "music", "prose", "commerce", "charm"):
                errors.append(f"favour {_f.get('id')}: unknown skill {_sk}")

# Day 213: timelines run in order, from birth to after the life's era.
for _cid, _tl in (load("timelines.json") or {}).get("lives", {}).items():
    _ys = [int(e.get("year", 0)) for e in _tl]
    if _cid not in characters or _ys != sorted(_ys) or not _ys or _ys[0] >= int(characters[_cid].get("era", "0")):
        errors.append(f"timeline {_cid}: unknown life, out of order, or starts after its era")

for _pid, _pt in (load("pets.json") or {}).get("lives", {}).items():
    if _pid not in characters and _pid not in plots:
        errors.append(f"pet: unknown life {_pid}")
    if _pt.get("kind") not in ("cat", "dog") or not _pt.get("name"):
        errors.append(f"pet {_pid}: bad kind or no name")

# Day 211: keepsakes come after a real step of that life's story.
_ks_ids = set()
for _cid, _ks in list((load("keepsakes.json") or {}).get("lives", {}).items()) + list((load("keepsakes.json") or {}).get("chapters", {}).items()):
    if _cid not in characters and _cid not in plots:
        errors.append(f"keepsakes: unknown life {_cid}")
        continue
    _steps = {st.get("id") for st in plots.get(_cid, {}).get("steps", [])} if isinstance(plots.get(_cid), dict) else set()
    if _cid in plots and not _steps:
        errors.append(f"keepsakes: {_cid} has no steps")
    for _k in _ks:
        if _k.get("id") in _ks_ids:
            errors.append(f"keepsakes: duplicate id {_k.get('id')}")
        _ks_ids.add(_k.get("id"))
        if _steps and _k.get("after") not in _steps:
            errors.append(f"keepsake {_k.get('id')}: no step {_k.get('after')}")
        if not (_k.get("name") and len(_k.get("text", "")) > 30):
            errors.append(f"keepsake {_k.get('id')}: missing name or text")

# Day 211: festivals sit on real seasons and days, in real eras; the 14th of July only from 1880.
for _f in (load("festivals.json") or {}).get("festivals", []):
    if _f.get("season") not in ("Spring", "Summer", "Autumn", "Winter") or not (0 <= int(_f.get("day", -1)) < 14):
        errors.append(f"festival {_f.get('id')}: bad season or day")
    for _e in _f.get("eras", {}):
        if _e not in eras:
            errors.append(f"festival {_f.get('id')}: unknown era {_e}")
    if _f.get("id") == "bastille" and any(int(_e) < 1880 for _e in _f.get("eras", {})):
        errors.append("festival bastille: the Fourteenth of July became the national holiday in 1880")
for _c, _by in (load("festivals.json") or {}).get("remember", {}).items():
    if _c not in {_x["id"] for _x in load("characters.json")}:
        errors.append(f"festivals remember: unknown life {_c}")
    for _e in _by:
        if _e not in eras:
            errors.append(f"festivals remember {_c}: unknown era {_e}")
# Day 236: two festivals never share a day in one era, or the second would never be seen.
_days = {}
for _f in (load("festivals.json") or {}).get("festivals", []):
    for _e in _f.get("eras", {}):
        _k2 = (_f.get("season"), _f.get("day"), _e)
        if _k2 in _days:
            errors.append(f"festivals {_days[_k2]} and {_f.get('id')} share a day in {_e}")
        _days[_k2] = _f.get("id")

# Day 211: the morning papers have news in every era.
for _e in eras:
    if len((load("headlines.json") or {}).get("eras", {}).get(_e, [])) < 6:
        errors.append(f"headlines: fewer than six for {_e}")

# Day 210: daily habits name real lives, places and eras, with hours in 0-23 and every card written.
_locs = {l["id"] for l in (load("locations.json") or [])}
_hids = set()
for _h in (load("routines.json") or {}).get("habits", []):
    _w = f"routine {_h.get('id')}"
    if _h.get("id") in _hids:
        errors.append(f"{_w}: duplicate id")
    _hids.add(_h.get("id"))
    if _h.get("life") not in characters:
        errors.append(f"{_w}: unknown life {_h.get('life')}")
    for _e in _h.get("eras", []):
        if _e not in eras:
            errors.append(f"{_w}: unknown era {_e}")
    for _p in _h.get("places", []):
        if _p not in _locs:
            errors.append(f"{_w}: unknown place {_p}")
    if not (0 <= int(_h.get("from", -1)) <= 23 and 0 <= int(_h.get("to", -1)) <= 23) or _h.get("from") == _h.get("to"):
        errors.append(f"{_w}: bad hours")
    if _h.get("need") not in ("inspiration", "social", "energy", "hunger", "health"):
        errors.append(f"{_w}: unknown need {_h.get('need')}")
    for _k in ("title", "text", "settled"):
        if not _h.get(_k):
            errors.append(f"{_w}: missing {_k}")

# Day 209: street life by era. Horse cabs and omnibuses only before the 1930s, motor cars only
# from 1925, and every look a real colour.
_sl = load("street_life.json") or {}
for _era, _c in _sl.get("eras", {}).items():
    if _era not in eras:
        errors.append(f"street_life: unknown era {_era}")
    _kinds = [v[0] for v in _c.get("vehicles", [])]
    if int(_era) < 1925 and "motorcar" in _kinds:
        errors.append(f"street_life {_era}: motor cars before 1925")
    if int(_era) >= 1947 and ({"fiacre", "horse_omnibus"} & set(_kinds)):
        errors.append(f"street_life {_era}: horse cabs after the war")
    for _t in _c.get("trades", []):
        if _t not in _sl.get("trade_notes", {}):
            errors.append(f"street_life {_era}: trade {_t} has no note")
    for _k in ("coats", "dresses", "skins"):
        for _hex in _c.get(_k, []):
            if not re.fullmatch(r"#[0-9a-fA-F]{6}", _hex):
                errors.append(f"street_life {_era}: bad colour {_hex}")

# Day 240: making art (idea 1)
_mk = load("making.json") or {}
_nb = load("notebook.json") or {}
_tagw = set(_mk.get("tag_words", {}))
for _m, _d in _mk.get("manners", {}).items():
    for _k in ("name", "how", "suits"):
        if not _d.get(_k):
            errors.append(f"making: manner {_m} has no {_k}")
    for _t in _d.get("suits", []):
        if _t not in _tagw:
            errors.append(f"making: manner {_m} suits unknown {_t}")
for _p, _d in _mk.get("painters", {}).items():
    if _p and _p not in characters:
        errors.append(f"making: unknown painter {_p}")
    for _m in [_d.get("own")] + _d.get("knows", []):
        if _m not in _mk["manners"]:
            errors.append(f"making: {_p} paints in unknown manner {_m}")
    for _t in _d.get("loves", []):
        if _t not in _tagw:
            errors.append(f"making: {_p} loves unknown {_t}")
for _n, _m in _mk.get("teachers", {}).items():
    if _n not in npcs or _m not in _mk["manners"]:
        errors.append(f"making: teacher {_n} / {_m}")
for _l in _mk.get("look_and_learn", []):
    if _l["era"] not in eras or _l["at"] not in locations or _l["manner"] not in _mk["manners"]:
        errors.append(f"making: look_and_learn {_l['era']} {_l['at']}")
for _r in ("safe", "own", "all"):
    if _r not in _mk.get("risks", {}):
        errors.append(f"making: no risk {_r}")
for _t in _mk.get("titles", {}):
    if _t not in _tagw | {"place", "write"}:
        errors.append(f"making: titles for unknown {_t}")
_themes = set(_nb.get("themes", {})) & set(_nb.get("theme_names", {}))
def _note_lines(o):
    if isinstance(o, list) and len(o) == 3 and all(isinstance(x, str) for x in o):
        if o[2] not in _themes:
            errors.append(f"notebook: '{o[0][:30]}' has unknown theme {o[2]}")
        if not 9 <= len(o[0]) <= 96:
            errors.append(f"notebook: '{o[0][:30]}' is {len(o[0])} characters")
        if not o[1]:
            errors.append(f"notebook: '{o[0][:30]}' has no title")
    elif isinstance(o, list):
        for x in o:
            _note_lines(x)
    elif isinstance(o, dict):
        for x in o.values():
            _note_lines(x)
for _k in ("weather", "hour", "place", "season", "state"):
    _note_lines(_nb.get(_k, {}))
for _w in _nb.get("weather", {}):
    if _w not in weather.get("types", {}):
        errors.append(f"notebook: unknown weather {_w}")
for _l in locations.values():
    for _a in _l.get("actions", []):
        _pt = _a.get("paints", "")
        if _pt.startswith("sitter:") and _pt.split(":")[1] not in npcs:
            errors.append(f"{_l['id']}/{_a['id']}: paints unknown {_pt}")

# Days 241-243: what survives, the traces, and the table at the café (ideas 2, 6 and 7)
_lg = load("legacy.json") or {}
for _part in ("alive", "lost", "finds"):
    for _fam in ("painting", "paper", "song", "manuscript"):
        _rows = _lg.get(_part, {}).get(_fam, [])
        if len(_rows) < 3:
            errors.append(f"legacy: only {len(_rows)} of {_part}/{_fam}")
        for _r in _rows:
            if not _r.get("t"):
                errors.append(f"legacy: {_part}/{_fam} has an entry without text")
            if _part == "finds" and (_r.get("era") not in eras or _r.get("at") not in locations):
                errors.append(f"legacy: a find at unknown {_r.get('era')} {_r.get('at')}")
for _e in _lg.get("buy_back", {}):
    if _e not in eras:
        errors.append(f"legacy: buy_back for unknown {_e}")
_tb = load("table.json") or {}
def _alive_there(nid, era):
    n = npcs.get(nid, {})
    return era in n.get("eras", []) or "all" in n.get("eras", [])
_options = {}
for _pid, _pl in plots.items():
    _m = re.search(r"_(\d{4})$", _pid)
    _era = _m.group(1) if _m else _pl.get("era") or characters.get(_pl.get("character"), {}).get("era")
    for _st in (_pl or {}).get("steps", []):
        for _c in _st.get("choices", []):
            _options[f"{_pid}:{_st['id']}:{_c['id']}"] = _era
for _k in sorted(set(_options) - set(_tb.get("choices", {}))):
    errors.append(f"table: nobody minds about {_k}")
for _k, _rs in _tb.get("choices", {}).items():
    if _k not in _options:
        errors.append(f"table: a reaction to {_k}, which isn't a decision")
        continue
    for _r in _rs:
        if len(_r) != 3 or not isinstance(_r[1], int) or _r[1] == 0 or len(_r[2]) > 150:
            errors.append(f"table: {_k} is [who, how much, line up to 150 characters]")
        elif _options[_k] and not _alive_there(_r[0], _options[_k]):
            errors.append(f"table: {_r[0]} isn't around in {_options[_k]} to mind about {_k}")
for _k, _who in _tb.get("regulars", {}).items():
    _m = re.search(r"^(.*)_(\d{4})$", _k)
    _life, _era = (_m.group(1), _m.group(2)) if _m else (_k, characters.get(_k, {}).get("era"))
    if _life not in characters:
        errors.append(f"table: regulars for unknown {_k}")
    for _n in _who:
        if not _alive_there(_n, _era):
            errors.append(f"table: {_n} isn't around in {_era} for {_k}")
for _c in characters:
    if _c != "custom" and _c not in _tb.get("regulars", {}):
        errors.append(f"table: {_c} starts with an empty table")
for _e in eras:
    if not _alive_there(_tb.get("waiters", {}).get(_e, ""), _e):
        errors.append(f"table: no waiter for {_e}")
for _p in _tb.get("not_together", []):
    if len(_p) != 3 or any(x not in npcs for x in _p[:2]) or "{gone}" not in _p[2]:
        errors.append(f"table: not_together {_p[:2]}")

# Day 244: the Saturday verdict (idea 9)
_vd = load("verdict.json") or {}
_wk = {}
for _j in _vd.get("judges", []):
    _wk.setdefault(_j.get("era"), []).append(_j["id"])
    for _k in ("name", "short", "who", "announce", "match", "yes", "look"):
        if not _j.get(_k):
            errors.append(f"verdict: judge {_j['id']} has no {_k}")
    if _j.get("want") not in _vd.get("wants", {}):
        errors.append(f"verdict: judge {_j['id']} wants unknown {_j.get('want')}")
    if _j.get("likes") not in _vd["words"] or _j.get("hates") not in _vd["words"] or _j["likes"] == _j["hates"]:
        errors.append(f"verdict: judge {_j['id']} likes and hates")
    if _j.get("risk") not in ("safe", "own", "all") or len(_j.get("no", [])) != 2:
        errors.append(f"verdict: judge {_j['id']} risk or no lines")
    if len(_j.get("announce", "")) > 270:
        errors.append(f"verdict: judge {_j['id']}: the notice won't fit the page ({len(_j['announce'])})")
for _e in eras:
    if len(_wk.get(_e, [])) != 3:
        errors.append(f"verdict: {_e} needs three judges")
    if _e not in _vd.get("paper", {}).get("price", {}):
        errors.append(f"verdict: Le Clou has no price in {_e}")
    if len([a for a in _vd.get("ads", []) if a[0] <= int(_e) <= a[1]]) < 8:
        errors.append(f"verdict: too few small ads for {_e}")
for _w, _d in _vd.get("wants", {}).items():
    for _t in _d.get("tags", []):
        if _t not in _tagw:
            errors.append(f"verdict: {_w} looks for unknown tag {_t}")
    for _t in _d.get("themes", []):
        if _t not in _themes:
            errors.append(f"verdict: {_w} looks for unknown theme {_t}")
for _n in "012345":
    if len(_vd.get("heads", {}).get(_n, [])) < 3:
        errors.append(f"verdict: headlines for {_n} hands")

# Day 245: the demon that bargains (idea 10): every lie has its offers, its answers and its daylight.
_bg = load("bargain.json") or {}
for _l in ("night", "that_one", "they_said"):
    _d = _bg.get("lies", {}).get(_l, {})
    for _k in ("say", "options", "yes", "no", "friend", "day_yes", "day_no", "day_friend"):
        if not _d.get(_k):
            errors.append(f"bargain: {_l} has no {_k}")
if "988" not in _bg.get("help", "") or "findahelpline.com" not in _bg.get("help", ""):
    errors.append("bargain: the help line is missing")
for _k in ("stood_up", "stood_up_there"):
    if not _bg.get(_k) or any("{who}" not in x for x in _bg[_k]):
        errors.append(f"bargain: {_k} has to name who")
for _life, _who in list(_bg.get("not_tonight", {}).items()) + [(k, [v]) for k, v in _bg.get("instead", {}).items()]:
    if _life not in characters or any(w not in npcs for w in _who):
        errors.append(f"bargain: unknown {_life} / {_who}")

# Day 246: the exhibition of 1971 (idea 5)
_ex = load("exhibition_1971.json") or {}
for _k in ("poster", "arrive", "mediums", "lost", "others_some", "others_none", "guests", "book", "counts", "counts_one", "counts_none", "closing", "truth", "truth_custom"):
    if not _ex.get(_k):
        errors.append(f"exhibition: no {_k}")
for _g in _ex.get("guests", []):
    if not _g.get("look") or not _g.get("lines"):
        errors.append(f"exhibition: guest {_g.get('id')} has no face or nothing to say")
if len([b for b in _ex.get("book", []) if b[0] == "any"]) < 4:
    errors.append("exhibition: the visitors' book needs four entries that fit any life")
for _c, _d in characters.items():
    if _c != "custom" and not _d.get("coda"):
        errors.append(f"exhibition: {_c} has no coda, so nothing says what really happened")

# Day 247: the evenings (idea 8): every life is in one, every chair sees every moment, and there's a
# card that says what really happened.
_ev = load("evenings.json") or {}
_seated = set()
for _e in _ev.get("evenings", []):
    _chairs = set(_e.get("chairs", []))
    _seated |= _chairs
    for _k in ("title", "date", "place", "set", "truth", "invented", "both"):
        if not _e.get(_k):
            errors.append(f"evenings: {_e['id']} has no {_k}")
    if len(_e.get("truth", "")) > 560:
        errors.append(f"evenings: {_e['id']}: what really happened won't fit ({len(_e['truth'])})")
    for _c in _chairs:
        if _c not in characters and _c not in _e.get("extra", {}):
            errors.append(f"evenings: {_e['id']}: who is {_c}?")
    for _i, _b in enumerate(_e.get("beats", [])):
        if "see" in _b and set(_b["see"]) != _chairs:
            errors.append(f"evenings: {_e['id']} beat {_i}: not every chair sees it")
        if "do" in _b:
            if len(_b.get("options", [])) != 3:
                errors.append(f"evenings: {_e['id']} beat {_i}: three ways, please")
            for _o in _b.get("options", []):
                if set(_o.get("seen", {})) != _chairs - {_b["do"]}:
                    errors.append(f"evenings: {_e['id']} beat {_i} {_o.get('id')}: seen from the wrong chairs")
for _c in characters:
    if _c != "custom" and _c not in _seated:
        errors.append(f"evenings: {_c} has no evening")

# Day 248: the first ten minutes (idea 4): every calling is told what to do and where, with an action
# that's there, and each thing out of the back of the frame is a life that says who it is.
_fs = load("first_steps.json") or {}
_steps = _fs.get("steps", [])
if [_s.get("id") for _s in _steps] != ["make", "eat", "story", "sleep", "sell", "table", "nail", "clock"]:
    errors.append("first_steps: the week goes make, eat, story, sleep, sell, table, nail, clock")
if [_s.get("day", 0) for _s in _steps] != sorted(_s.get("day", 0) for _s in _steps):
    errors.append("first_steps: the days go forwards")
if len({_o["day"] for _o in _fs.get("opens", [])}) != len(_fs.get("opens", [])):
    errors.append("first_steps: one new thing a day, not two")
# Day 250: the opening pages (data/how_to_live.json) and each life's gift and challenge (data/natures.json).
_live = load("how_to_live.json") or {}
_nat = (load("natures.json") or {}).get("lives", {})
_ON = {"quality", "fall", "gain", "minutes", "effort", "sell", "earn", "cost", "xp", "friend", "rival", "rep", "rent", "wine", "talk_energy", "bought", "lasts", "morning"}
for _c in characters:
    if _c not in _nat:
        errors.append(f"natures: {_c} has no gift and challenge")
        continue
    if _c != "custom" and _c not in _live.get("lives", {}):
        errors.append(f"how_to_live: {_c} isn't told who they are")
    for _h in ("gift", "challenge"):
        _n = _nat[_c].get(_h, {})
        if not (_n.get("name") and _n.get("says") and _n.get("because") and _n.get("rules")):
            errors.append(f"natures: {_c}'s {_h} is incomplete")
        for _r in _n.get("rules", []):
            if _r.get("on") not in _ON:
                errors.append(f"natures: {_c}: nothing asks about {_r.get('on')}")
for _c, _l in list(_live.get("lives", {}).items()) + [("custom", _live.get("anyone", {}))]:
    _f = npcs.get(_l.get("friend"), {})
    _era = characters.get(_c, {}).get("era")
    if not _f or not (_era in _f.get("eras", []) or "all" in _f.get("eras", [])):
        errors.append(f"how_to_live: {_c}'s friend {_l.get('friend')} isn't in Paris that year")
    if _f.get("character") == _c:
        errors.append(f"how_to_live: {_c} shows themselves round")
if set(_live.get("callings", {})) != set(careers):
    errors.append("how_to_live: every calling says how it lives")
for _s in _steps:
    _said = set(_s.get("text", {}))
    if "any" not in _said and _said != set(careers):
        errors.append(f"first_steps: {_s['id']}: a calling isn't told anything: {sorted(set(careers) ^ _said)}")
    for _c, _at in _s.get("at", {}).items():
        if _at not in locations:
            errors.append(f"first_steps: {_s['id']}: where is {_at}?")
    for _c, _a in _s.get("only", {}).items():
        if _a not in action_ids:
            errors.append(f"first_steps: {_s['id']}: {_c} can't {_a}")
_pr = load("prologue.json") or {}
_who = _pr.get("clock", {}).get("who", {})
if len(_pr.get("three", {}).get("items", [])) != 3:
    errors.append("prologue: three things fall out")
for _i in _pr.get("three", {}).get("items", []):
    if _i.get("life") not in characters or len(_who.get(_i.get("life"), [])) != 2:
        errors.append(f"prologue: whose is the {_i.get('thing')}?")

# Day 249: nobody talks about you over your head (data/to_you.json), and nobody remembers what hasn't happened.
_ty = load("to_you.json") or {}
_said = {}                                     # line -> the people who say it
for _n in npcs.values():
    for _k in ("lines", "lines_close"):
        for _l in _n.get(_k, []):
            _said.setdefault(_l, []).append((_n, list(eras) if "all" in _n["eras"] else _n["eras"]))
    for _k in ("lines_by_era", "lines_close_by_era"):
        for _e, _ls in _n.get(_k, {}).items():
            if _e not in eras or ("all" not in _n["eras"] and _e not in _n["eras"]):
                errors.append(f"npc {_n['id']}: {_k} for {_e}, when they aren't there")
            for _l in _ls:
                _said.setdefault(_l, []).append((_n, [_e]))
    if _n.get("supper") and _n["supper"] not in locations:
        errors.append(f"npc {_n['id']}: supper at {_n['supper']}?")
_story_eras = {c: {characters[c]["era"]} | {p["era"] for p in plots.values() if p and p.get("character") == c and p.get("era")} for c in characters}
for _life, _m in _ty.get("lines", {}).items():
    if _life not in characters:
        errors.append(f"to_you: who is {_life}?")
    for _old, _new in _m.items():
        if _old not in _said:
            errors.append(f"to_you/{_life}: nobody says “{_old}”")
        elif all(_n.get("character") == _life for _n, _ in _said[_old]):
            errors.append(f"to_you/{_life}: that's your own line: “{_old}”")
        if not re.search(r"\b(you|your|yours|yourself|we|let's|darling)\b", _new, re.I) and not any(x in _new for x in _ty.get("called", {}).get(_life, [])):
            errors.append(f"to_you/{_life}: not said to anybody: “{_new}”")
for _l in _ty.get("fine", []):
    if _l not in _said:
        errors.append(f"to_you/fine: nobody says “{_l}”")
for _life in characters:
    _mine = _ty.get("lines", {}).get(_life, {})
    _far = _ty.get("called", {}).get(_life, [])
    _near = _ty.get("called_here", {}).get(_life, [])
    for _l, _by in _said.items():
        if _l in _mine or _l in _ty.get("fine", []):
            continue
        for _n, _es in _by:
            if _n.get("character") == _life:
                continue
            _here_too = bool(set(_es) & _story_eras[_life])
            _names = _far + (_near if _here_too else [])
            if any(re.search(r"(?<!\w)" + re.escape(x) + r"(?!\w)", _l) for x in _names):
                errors.append(f"to_you/{_life}: {_n['id']} talks about you over your head: “{_l}”")
            elif _n["id"] in _ty.get("kin", {}).get(_life, []) and re.search(r"\b(he|him|his|she|her|hers|he's|she's|he'd|she'd|he'll|she'll)\b", _l, re.I):
                errors.append(f"to_you/{_life}: {_n['id']} says he or she, and may mean you: “{_l}”")

if errors:
    print("DATA ERRORS:")
    for e in errors:
        print("  -", e)
    sys.exit(1)
print(f"data OK: {len(eras)} eras, {len(careers)} careers, {len(characters)} characters, "
      f"{len(npcs)} npcs, {len(plots)} plots, {len(events)} events, {len(action_ids)} actions, {len(_mem)} memoirs, {len(_exh)} exhibitions, {len(_guide)} tips")

