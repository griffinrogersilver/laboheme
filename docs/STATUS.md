# Status — day 239, 24 December 2026 (night)

**Stopping point:** `main` is green (7445 engine tests in CI). Nothing is half-done. **v3.5.0 is published** (the Gallery); before it, v3.4.0 (https://github.com/griffinrogersilver/laboheme/releases/tag/v3.4.0,
both Windows builds), as the owner asked; its notes are docs/release-notes-v3.4.0.md (the
GitHub page shows only the changelog link: paste the notes in if wanted).

| Item | State |
|---|---|
| Waiting on the owner | #13 encores and #14 Gallery picks (Gallery on hold). #15 settled (A + B). |
| Android (day 233) | A debug APK built and tested on an emulator in CI on every push to android/** and main (`.github/workflows/android.yml`; latest build on the `apk-builds` branch). Controller and touch both work; see docs/ANDROID.md. Not signed for the Play Store. |
| New (day 239) | The 15 places outside Paris are furnished: 64 new pictures (drawn from steps in data/travel_props.json), brick, whitewash and stone houses, about 340 things to look at where there were 15. People now walk on sand and lanes. |
| New (days 237–238) | Street pictures shared and memory capped for long sessions; a life no longer opens with its later chapter's introduction; names, clock label and festival decorations fixed. Android 0.2.1. |
| New (days 235–236) | The ground is one picture instead of 1,152 tiles (about 1,065 draws a frame down to 160 on the emulator). All Saints', Saint Catherine's Day and Epiphany, with their flowers, hats and galettes; on All Saints' Day 17 lives remember their own dead. |
| New (day 234) | Android 0.2.0: really full screen, wide screens filled, your place kept in the background, touch buttons clear of the stats, a stricter emulator test, updates that install over each other. Six timeline facts looked up; three corrected. |
| New (days 229–233) | River mist, the CI script-error guard fixed, a soak test, bookstalls shut at night, a year since you met, sandwich-men, the réveillon, the message-queue fix, the Android MVP. |
| New (days 224–228) | Moths round the lamps, café slates with the plat du jour, the postman, the diary by day, what's playing on the Morris columns, your places, gifts (and who loves which), snowballs, errands on the HUD, the barrel organ, thanks for every favour done. Detail in docs/progress/days-224-228.md. |
| New (days 219–223) | Dresses by era, suppers with friends, parasols, washing, morning sweepers, weather talk, buses, street lamps by era, evening couples, anglers, the date you met each person, chimney smoke, Sunday crowds, regulars, the Montmartre grape harvest. Detail in docs/progress/days-219-223.md. |
| New (days 214–218) | Rain, Les Halles at night, children, café tables, pets, real timelines, greetings (and snubs), footprints, dreams, seasonal light, the papers about you, boaters, bells. Detail in docs/progress/days-214-218.md. |
| New (days 211–212) | **Systems:** the café shift, inner demons, letters, keepsakes, favours (lives and later chapters), birthdays, overheard talk, festivals, the morning papers. **World:** the night streets, boats on the Seine, bills and street plaques, shops shut at night, winter scarves, shadows, people moving at what they do. Detail in docs/progress/days-209-213.md. |
| New (day 210) | World: seasons on the ground, café terraces, the lamplighter, evening windows going out one by one, seven more street trades, the burnt Tuileries (1872–74) and the plaques and bullet marks of August 1944 (1947–71), furniture in the five walk-in interiors. Lives: 46 more scenes, 7 new later-chapter decisions, 9 new friendships, a daily habit for every life (and 6 for later chapters), 16 hard-times cards. |
| New (day 206) | **The Gallery**: 21 post-game art levels on the title screen, one for every life, opened by finishing that life's story (11 public-domain works played directly; original, history-only levels for the 10 whose work is under copyright), with encores. Rozven's granite cottage; After the Fire's library decision. |
| Game | 7 eras, 6 careers, 21 lives + your own, 47 stories (every life that lived on has a later chapter; every chapter and guest story has a decision), 30 places (9 city and village scenes, 21 tied to careers and lives), the Sims-style skill system (gates, unlocks, learning rate, promotions, mentors, the Skill book) |
| Where to start | CLAUDE.md, docs/ARCHITECTURE.md, docs/REBUILD_PROMPT.md (resume or rebuild), docs/OVERNIGHT.md (last night's plan) |
| Testing | `tools/run_tests_background.sh tests` / `smoke` with the editor open, or CI on every push (engine tests, data checks, a bot that plays every story) |
| Saves | GitHub griffinrogersilver/laboheme (`main`, `develop`, `checkpoints/day-NN` to day 200, `backup/2026-12-21-day197`, `backups` with bundles); PC `C:\dev\bohemian-paris` and `C:\dev\bohemian-paris-backups` |
| Saved versions | `snapshot/day-206-gallery`, `snapshot/day-209-evening` (tools/snapshots/README.md) |
| Next | The owner tries APK 0.2.1 on a real phone with a real controller; checkpoint 60 at day 239; report 239–243; keep deepening the world and the lives (minigames other than the café and demons on hold). |
