#!/usr/bin/env python3
"""Day 131: keeps the generated tables in docs/FACT_AND_FICTION.md in step with the game data.

    python3 tools/fact_fiction.py          # rewrite the generated sections
    python3 tools/fact_fiction.py --check  # exit 1 if they are out of date (the validator runs this)

The hand-written parts of the document are left alone; only the text between
<!-- GENERATED:name --> and <!-- /GENERATED:name --> is replaced.
"""
import glob, json, os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DOC = os.path.join(ROOT, "docs", "FACT_AND_FICTION.md")


def load(name):
    with open(os.path.join(ROOT, "data", name), encoding="utf-8") as f:
        return json.load(f)


def _where(npc, scenes):
    for sid, sc in scenes.items():
        for r in sc.get("residents", []):
            if r.get("npc") == npc["id"]:
                return sc.get("name", sid)
    return "Paris"


def _eras(e):
    return ", ".join(e) if e else "all eras"


def sections():
    npcs = load("npcs.json")
    chars = load("characters.json")
    scenes = {sid: load(f"scenes/{sid}.json") for sid in load("manifest.json").get("scenes", [])}
    out = {}
    rows = ["| Name | Who they are in the game | Eras | Where |", "|---|---|---|---|"]
    for n in sorted((n for n in npcs if not n.get("historical")), key=lambda n: n["name"]):
        rows.append(f"| {n['name']} | {n.get('role', '')} | {_eras(n.get('eras'))} | {_where(n, scenes)} |")
    out["invented"] = "\n".join(rows)
    rows = ["| Name | In the game | Eras |", "|---|---|---|"]
    for n in sorted((n for n in npcs if n.get("historical")), key=lambda n: n["name"]):
        rows.append(f"| {n['name']} | {n.get('role', '')} | {_eras(n.get('eras'))} |")
    out["real"] = "\n".join(rows)
    rows = ["| Life | Era | Real or invented |", "|---|---|---|"]
    for c in chars:
        kind = "Invented (you make this one)" if c["id"] == "custom" else ("Invented" if c.get("invented") else "Real person")
        rows.append(f"| {c['name']} | {c.get('era', '')} | {kind} |")
    out["lives"] = "\n".join(rows)
    rows = ["| Story | Moment | What really happened |", "|---|---|---|"]
    seen = set()
    for f in sorted(glob.glob(os.path.join(ROOT, "data", "plots", "*.json"))):
        with open(f, encoding="utf-8") as fh:
            p = json.load(fh)
        for s in p.get("steps", []):
            for c in s.get("choices", []):
                m = re.search(r"\(Historically,? ([^)]*)\)", c.get("text", ""))
                if m:
                    fact = m.group(1).strip()
                    fact = fact[0].upper() + fact[1:]
                    if (p["id"], s["title"]) in seen:
                        continue
                    seen.add((p["id"], s["title"]))
                    rows.append(f"| {p['title']} | {s['title']} | {fact} |")
    out["choices"] = "\n".join(rows)
    return out


def render(text):
    for name, body in sections().items():
        pat = re.compile(rf"(<!-- GENERATED:{name} -->\n).*?(<!-- /GENERATED:{name} -->)", re.S)
        if not pat.search(text):
            raise SystemExit(f"{DOC}: missing the GENERATED:{name} markers")
        text = pat.sub(lambda m: m.group(1) + body + "\n" + m.group(2), text)
    return text


def main():
    with open(DOC, encoding="utf-8") as f:
        old = f.read()
    new = render(old)
    if "--check" in sys.argv:
        if new != old:
            print("docs/FACT_AND_FICTION.md is out of date: run python3 tools/fact_fiction.py")
            sys.exit(1)
        return
    with open(DOC, "w", encoding="utf-8") as f:
        f.write(new)


if __name__ == "__main__":
    main()
