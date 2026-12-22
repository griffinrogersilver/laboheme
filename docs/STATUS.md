# Status — day 209, 21 December 2026 (night)

**Stopping point:** `main` is green (6336/6336 tests in Godot on the target machine and in CI;
smoke run clean). Nothing is half-done. **v3.5.0 is published** (the Gallery); before it, v3.4.0 (https://github.com/griffinrogersilver/laboheme/releases/tag/v3.4.0,
both Windows builds), as the owner asked; its notes are docs/release-notes-v3.4.0.md (the
GitHub page shows only the changelog link: paste the notes in if wanted).

| Item | State |
|---|---|
| Waiting on the owner | Three afternoon creative choices (docs/CREATIVE_CHOICES.md #13–15), each built and playable. |
| New (day 206) | **The Gallery**: 21 post-game art levels on the title screen, one for every life, opened by finishing that life's story (11 public-domain works played directly; original, history-only levels for the 10 whose work is under copyright), with encores. Rozven's granite cottage; After the Fire's library decision. |
| Game | 7 eras, 6 careers, 21 lives + your own, 47 stories (every life that lived on has a later chapter; every chapter and guest story has a decision), 30 places (9 city and village scenes, 21 tied to careers and lives), the Sims-style skill system (gates, unlocks, learning rate, promotions, mentors, the Skill book) |
| Where to start | CLAUDE.md, docs/ARCHITECTURE.md, docs/REBUILD_PROMPT.md (resume or rebuild), docs/OVERNIGHT.md (last night's plan) |
| Testing | `tools/run_tests_background.sh tests` / `smoke` with the editor open, or CI on every push (engine tests, data checks, a bot that plays every story) |
| Saves | GitHub griffinrogersilver/laboheme (`main`, `develop`, `checkpoints/day-NN` to day 200, `backup/2026-12-21-day197`, `backups` with bundles); PC `C:\dev\bohemian-paris` and `C:\dev\bohemian-paris-backups` |
| Saved versions | `snapshot/day-206-gallery`, `snapshot/day-209-evening` (tools/snapshots/README.md) |
| Next | Owner playtest of the Gallery and the three choices (#13–15); the evening's decisions go in report 209–213; checkpoint 53 at day 212 |
