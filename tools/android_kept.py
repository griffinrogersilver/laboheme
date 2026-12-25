#!/usr/bin/env python3
"""Is the life in the second save the one in the first, no earlier than it was left?
Used by android_smoke.sh for the update: before.json was written by the last version, after.json by this one."""
import json
import sys

a, b = (json.load(open(p, encoding="utf-8")) for p in sys.argv[1:3])
for name, s in (("before", a), ("after", b)):
    print(f"{name}: {s['display_name']}, day {s['day']}, minute {s['minute']}, {s['money']} francs, {len(s['works'])} works, {len(s)} fields")
same = all(a[k] == b[k] for k in ("character_id", "display_name", "era_id", "money", "works"))
later = b["day"] * 1440 + b["minute"] >= a["day"] * 1440 + a["minute"]
sys.exit(0 if same and later else 1)
