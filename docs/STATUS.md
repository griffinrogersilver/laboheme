# Status — v3.1 in progress (day 105), 2026-12-19

**Stopping point:** v3.0 is released (day 101). v3.1 work is merged and tested: the café card game Le Jeu des Bohèmes (day 106), two new eras
(Montparnasse 1929, Saint-Germain 1947) and four new lives (Picasso, Dalí, Beauvoir, Sartre).
Nothing is half-done.

| Item | State |
|---|---|
| Game | v3.0 plus: eras 1929 and 1947; playable Picasso (1925), Dalí (1929), Beauvoir and Sartre (1947), each with history cards. **2947/2947 tests passed** in Godot 4.8 on the target machine; smoke test clean |
| Where to start editing | **docs/ARCHITECTURE.md** (components and recipes) and **CLAUDE.md** (how the work is run) |
| History | **docs/HISTORY.md**: every history card, where it appears, and the sources |
| Testing | `tools/run_tests_background.sh tests` / `smoke` with the editor open, or CI on every push |
| GitHub | https://github.com/griffinrogersilver/laboheme: `checkpoints/day-04` … `day-104`, `release/v1.0.0` … `v3.0.0`, `backups` branch with bundles |
| Next | Day 107 history inside the eras (mid-story cards), day 108 checkpoint 27 and the v3.1 release (the owner pushes it) |
