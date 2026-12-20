# Plan: a proper Montmartre map for 1925

**Done on day 170** (`scene/montmartre-1925`): `maps_by_era` in scene files, the 1925 Butte with avenue Junot and the finished Sacré-Cœur, validator checks per era, tests and a smoke screenshot. Kept as a record.

Owner's request (day 159): a real 1920s map of the Butte instead of reusing the 1880s one.
Deferred on day 169 because it needs an engine change that couldn't be finished and tested
before the end of that work block. Today 1925 reuses the 1880s map with era names, blurbs and
props (the maquis corner is labelled 12 rue Cortot; its old paths are greyed out).

## What changes in 1925 (sources to check before building)

- **Avenue Junot** (opened 1910–12 through the old maquis): villas and studios instead of the
  shanty gardens. The maquis slot moves here or becomes rue Cortot properly.
- **12 rue Cortot** (Valadon, Utrillo, Utter until 1926; today the Musée de Montmartre): a house
  with a garden, its own slot.
- **The Lapin Agile** on rue des Saules: unchanged, still the painters' cabaret.
- **The Montmartre vineyard** on rue des Saules was replanted only in 1933, so in 1925 that slope
  is a garden or waste ground.
- **Sacré-Cœur** finished (consecrated 1919): the scaffold goes, the white basilica stands at the
  top right; place du Tertre beside it with café terraces.
- **The Moulin de la Galette** still a Sunday dance hall; the windmills still there.
- **Métro** at Lamarck–Caulaincourt and Abbesses (1910–12) instead of the omnibus stop.

## Engine work

1. `scene_map.gd`: let a scene carry `"maps_by_era": {"1925": {"map": [...], "buildings": [...],
   "slots": {...}, "slot_tiles": {...}}}`, merged over the base map for that era (same idea as
   props' `eras`). World redraws on era change (already done for props).
2. Validator: walk each era's map for reachability, solid props, open tiles beside captions, and
   residents placed at slots that exist in that era's map.
3. Tests: a 1925 test that the Métro slot, rue Cortot and the basilica exist and the maquis does
   not; the existing 1874/1887 Montmartre tests must still pass unchanged.
4. Smoke: add a `28b_montmartre_1925` screenshot.

Estimated: one work block run of about an hour, tested in CI and in the editor.
