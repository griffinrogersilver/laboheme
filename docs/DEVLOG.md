# Development log — decisions and compromises, every 4 days

Each entry is written at a checkpoint (`checkpoint/day-NN` tag). "Days" are the planned
development days from `docs/PLAN.md`. The whole build was carried out in one continuous,
autonomous session; the day labels mark planned units of work, not calendar days.
Commit timestamps are real and were not back-dated.

---

## Checkpoint 1 — Day 4 (core engine, time & needs)

**Built:** `project.godot` (640×360 base, `canvas_items` stretch so text stays crisp while
sprites stay pixelated), autoloads (`Events`, `Data`, `Pixel`, `Game`), runtime pixel-art
generator, 48×24 tile map of the quarter (boulevards, 9 doors, park, the Seine and a bridge),
player movement with wall sliding, camera, day/night tint, clock, needs decay, HUD.

**Decisions**
- *No binary art assets.* Every tile and character is drawn at runtime from palette-indexed
  strings (`scripts/autoload/pixel.gd`). The repo stays diffable and there is nothing to license.
- *Scenes built in code* rather than hand-written `.tscn` files: only `main.tscn` and
  `test_runner.tscn` exist. Hand-editing `.tscn` without the editor is error-prone, and code
  keeps each system on its own branch.
- *No physics engine.* Collision is a tile lookup on four "feet" points, which is enough
  for a top-down life sim and has no edge cases.
- *Time:* 1 real second = 2 game minutes at speed 1 (≈12 real minutes per waking day).
  Speeds ×1/×2/×4 and pause. Staying up past 02:00 makes you pass out.

**Compromises**
- `game.gd` was written once with hooks into systems that arrive on later branches, so this
  checkpoint restores the *source* of days 1–4 but is not runnable on its own. Only
  checkpoint 5 is the playable build.
- The map layout is shared by all eras; only names, palettes, NPCs and prices change.
