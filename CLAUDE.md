# CLAUDE.md: A Portable Banquet

Called *Bohemian Paris* until 28 December 2026. The repo (`laboheme`), the PC folder, the save folder, the Android
package id and the APK's file name keep the old name on purpose: links, saves and updates depend on them.

A pixel-art life sim of bohemian Paris across several eras, in Godot 4.8 (GDScript).
Read **docs/ARCHITECTURE.md** before changing code: it's the component map and has the recipes.
**docs/STATUS.md** is the current stopping point; **docs/PLAN.md** is the schedule.
**docs/REBUILD_PROMPT.md** is the owner's resume-or-rebuild prompt: keep its sections C and F
current when something big changes.

## How the owner wants work run
- **Run on your own.** Make reasonable calls and record them under *Decisions* in the next
  progress report. Stop and ask only for things that can't be undone.
- **Don't take over the screen.** Never open the editor or game windows in the foreground.
  Run tests in the background: `tools/run_tests_background.sh tests` (or `smoke`) with the
  editor open and the Test trigger plugin on, or headless:
  `godot --headless --path . res://tests/test_runner.tscn`.
- **Checkpoint every 4 development days** as the branch `checkpoints/day-NN` (plus a bundle
  in `C:\dev\bohemian-paris-backups`). See docs/DEVLOG.md.
- **Progress report every 5 days** in `docs/progress/days-NN-NN.md`, with Done (day, branch,
  what), Decisions, Verified (test count) and branches. Add it to `docs/progress/README.md`.
  Use `/progress-report`.
- **Save everything locally and on GitHub** (`origin` = griffinrogersilver/laboheme).
- Start from the finished product and change it. Keep parts small and decoupled.

## Branches and releases
- Work on `feature/<name>` (or `balance/`, `career/`, `docs-`), then merge to `main` when tests pass.
- Releases are `release/vX.Y.Z` branches. Pushing one makes CI export both Windows builds
  and publish a GitHub release (`.github/workflows/ci.yml`). Pushing a release is the
  owner's call unless they've asked for it. `/release-check` gets one ready.
- Every push runs CI: `tests/validate_data.py` plus the engine test suite. Keep it green.

## Code rules (full version in ARCHITECTURE.md)
1. Content is data: characters, careers, stories, places and so on live in `data/*.json`.
2. Systems (`scripts/systems/`) never touch the UI; they change `Game` and emit on `Events`.
3. UI never holds game state.
4. One owner per concern (ui_kit, keybinds, save_load, `plots.cond_met`, action_providers…).
5. Every rule has a test: `tests/run_tests.gd`, `tests/validate_data.py`, `tests/visual_smoke.gd`.
- Typed GDScript, tabs, `snake_case` files, `PascalCase` classes, past-tense signals.
- Anything added to `Game` state that must persist goes in `save_load.gd` `FIELDS`.

## History and content
- Each historical life's plot includes the major real events of its time, and they're kept
  **historically accurate** (dates, places, who was where). Check facts before writing them,
  and note sources in docs/HISTORY.md.
- Where sources are vague or disagree, interpreting is fine (the owner's call, day 131), but
  every invention, interpretation and compression goes in **docs/FACT_AND_FICTION.md**, the
  players' guide. Its tables are generated: run `python3 tools/fact_fiction.py` after changing
  people, lives or story choices (the validator fails if it's stale).
- Living people stay out; historical figures who have died, or invented characters, only.

## Reuse across games
This is the first of many games. When a component (save slots, keybinds, toast stack,
modal, ui_kit, test trigger…) is general enough for other games, note it as a candidate
for the shared `studio_core` addon (`/extract-to-core`), but don't move it until the owner
starts the next game.
