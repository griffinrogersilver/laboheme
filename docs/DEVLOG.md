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

## Checkpoint 2 — Day 8 (actions, economy, leveling, painter & poet)

**Built:** data-driven action system (`careers.gd` interprets JSON), location menus, works of art
as goods with quality and value, selling at different buyers (gallery 100%, market 55%,
café 45% for poems), weekly rent with eviction after two misses, sleeping rough, home
upgrades, skill XP curve (L2 = 30 XP … L10 = 1003 XP), 10-rank careers, Painter and Poet.

**Decisions**
- *Career actions are career-only.* Anyone can do generic actions (odd jobs, eating, reading),
  but only painters paint canvases. It keeps each life distinct and balance simple.
- *Quality* = (12 + 7.5·skill + 1.5·rank + bonus) × mood multiplier ± 8, halved again when
  inspiration is under 15. Mood matters because this is a life sim first.
- *Plein-air painting gets an era bonus* in 1874 and 1887, so the Impressionist and
  Montmartre eras reward painting outside.

**Compromises**
- No item-level inventory (food, furniture). Lodging level stands in for furniture.
- Prices are abstract "₣", scaled per era by `price_mult` (×1 in 1872 up to ×6 in 1971)
  rather than tracking real exchange rates and the 1960 new franc.

## Checkpoint 3 — Day 12 (all careers, eras, NPCs)

**Built:** Bard → Musician (evolves at rank 5, or at once in 1925/1971, with ×1.4 earnings),
Writer (novels are 8 chapters, then "finish"; columns pay steadily; magazine stories from
rank 3), Vendor (wholesale stock → stall sales; buying canvases from hungry artists whose
hidden value is revealed when sold), Patron (allowance, salons, commissions, an
appreciating collection). Five eras with palettes, prices, location names and real
struggling artists (e.g. Sisley and Pissarro in 1874). 36 NPCs, 27 of them historical,
with wandering, friendship, and talk that costs 15 minutes.

**Decisions**
- Era-specific location names (Café du Rat Mort → Café Guerbois → Café du Tambourin →
  Le Dôme → Café de Flore) carry most of the sense of history with very little code.
- NPC dialogue lines are invented, or short public-domain quotations (Rimbaud's 1871
  letters, Verlaine, Stein's 1913 "rose" line, Leroy's 1874 review). No copyrighted text
  is quoted.

**Compromises**
- NPCs wander near their haunt; they have no daily schedules yet.
- Friendship is a single number (−100…100) with no romance system.

## Checkpoint 4 — Day 16 (plot engine and historical stories)

**Built:** a quest engine with 14 condition types (counter deltas since the step began, skill,
rank, money, reputation, friendship, era, best-work quality, flags, days, lodging, collection,
and `any` for branching choices), step rewards, scripted dialogue overrides, and **story-only
actions** that appear at a location only while their step is active. Seven historical
storylines: Rimbaud, Verlaine, Monet, Van Gogh, Stein, Hemingway, Fitzgerald.

**Decisions**
- Stories follow documented events (the Vilains Bonshommes dinner and Carjat, Nadar's studio
  and Leroy's "Impressionists" review, Père Tanguy and the Tambourin, Hadley's lost suitcase at
  the Gare de Lyon, the Dingo Bar meeting, Fitzgerald's letter to Perkins). Sensitive events
  (the 1873 Brussels shooting, Van Gogh's illness and death) are stated plainly in the epilogues
  and never played as scenes.
- Verlaine's story has a real choice (home with Mathilde, or the café with Rimbaud) using the
  `any` condition; history notes he kept neither promise.

**Compromises**
- Era compression: Stein's, Hemingway's and Fitzgerald's stories span 1921–1926 but all live in
  the "1925" era; Van Gogh's 1886–88 lives in "1887".
- Endings are epilogue text cards rather than playable late-life chapters; the life sim simply
  continues after an ending.

## Checkpoint 5 — Day 20 (release)

**Built (days 17–20):** Jim Morrison's guest storyline (any character, 1971) and his unlockable
"Paris Notebooks"; **The Lost Hours**, the game's own non-historical eight-step plot with a final
choice; the title screen and character select, with a custom-bohemian creator (name, calling, era,
look); 22 era-flavoured events; JSON save/load (F5/F9) with cross-game unlocks; a 293-check
headless test suite, a visual smoke test and an offline data validator; Windows launchers and
VS Code workspace settings.

**Verification on the target machine (Windows on ARM, Godot 4.8 at `C:\Tools\godot`)**
- Godot upgraded the project from the 4.3 feature tag to 4.8 on import and generated `.uid` files.
  Both changes were committed on `chore/godot-4.8-import`.
- Headless suite: **293 passed, 0 failed**.
- The visual smoke test drove every screen and saved screenshots. They showed three layout bugs,
  now fixed on `fix/ui-layout` and `fix/hud-labels`:
  1. The title screen and panels were not centred: anchors were set without offsets.
  2. The needs panel was off-screen: it was positioned before the HUD had a size. It is now
     anchored with explicit offsets.
  3. Location labels and NPC name tags overlapped at doorways. Labels are now smaller and wrapped,
     and name tags appear only when the player is close.

**Decisions**
- Morrison is a *guest*, as the brief asked, rather than a starting character. Befriending him
  unlocks him as playable. This is recorded in `user://unlocks.json` and survives new games.
- The Lost Hours explains why any character can travel between eras: completing its first step
  opens the café's clock. That ties the original plot to the multi-era design.
- Its ending choice offers "freeze Paris forever", but that branch also ends with the hours
  released. The story's point is that art needs time to keep moving.

**Compromises**
- **GitHub:** no GitHub account was linked to this session, so the plan could not be pushed
  to a new repository *before* work began, as the brief asked. Instead the full history (30+
  branches, five checkpoint tags, a bundle per checkpoint) lives in `C:\dev\bohemian-paris` and
  `C:\dev\bohemian-paris-backups`. `tools/publish_to_github.sh` creates the isolated private
  repository and pushes everything in one step.
- Checkpoints 1–4 hold the source as of those days but are not runnable on their own, because
  `game.gd` references systems from later branches. Checkpoint 5 is the playable build.
- The game was checked by automated tests and scripted screenshots, not by a long hand-played
  session. Balance (prices, XP rates, rent) is first-pass and lives in JSON for easy tuning.
- No audio and no NPC daily schedules yet. These are the obvious next steps.

### Post-release note — GitHub
After release, GitHub was connected and the user created the empty private repository
`griffinrogersilver/laboheme`. All branches were pushed. The session's git proxy refused tag
pushes and tag creation, so each checkpoint is also published as a branch
(`checkpoints/day-NN`, `release/v1.0.0`). `tools/recreate_checkpoints.sh` accepts either form.

## Checkpoint 6 — Day 24 (v1.1: routines, audio, balance, furniture)

**Built**
- *Day 21, NPC routines:* 8 routine types (`data/schedules.json`: fixed, bohemian, painter, worker,
  host, night owl, writer, stroller), each covering 24 hours exactly. NPCs walk a breadth-first
  route between doors when the hour changes, and go indoors ("off") to sleep. After a long time
  jump they are placed directly. The journal shows where each person is right now and their routine.
- *Day 22, procedural audio:* the `Audio` autoload composes a 4-bar looping theme per era from a
  seeded scale and chord progression. 1872 is a musette waltz on accordion, 1874 gentle piano,
  1887 a square-wave music-hall tune, 1925 swung jazz piano, and 1971 a plucked-guitar folk loop
  (Karplus–Strong). Also a city-noise ambience bed (quieter at night) and click, coin, page and
  level-up sounds. M mutes.
- *Day 23, balance:* `tools/balance_sim.py` lives each career for 30 days. See `docs/BALANCE.md`.
- *Day 24, furniture:* bed, easel, desk, piano, bookshelves and stove, each with a pixel icon and a
  real effect (sleep, work quality, daily inspiration or health, cheaper cooking). Slots by
  lodging: 2/4/6. The test runner now also writes `test_output.txt`.

**Verification on the target machine (Godot 4.8):** after reloading the project so the editor
registered the new `Audio` autoload, **1422/1422 tests passed**, including 24-hour coverage of every
routine, every route between every pair of locations, audio buffers and furniture. The visual smoke
test captured 15 screens, including the furnished garret.

**Decisions**
- Audio at 11,025 Hz mono: the lo-fi sound suits the pixel art and keeps generation to well
  under a second per era.
- One global `Economy.INCOME_SCALE` (0.3) instead of editing 40 numbers, so future tuning is one line.
  It is mirrored in the simulation, which reads the same JSON.
- The game day now starts at 09:00, so the people a story needs are awake for its first step.
- Furniture effects apply only while you have a home. An evicted bohemian keeps their things, but
  they do nothing until you rent again.

**Compromises**
- The balance simulation is a Python port of the formulas. It reads the same JSON, and Godot
  tests pin the key numbers (wages, XP thresholds), but the two could drift if formulas change
  without the port being updated.
- Each era's theme is generated on the main thread the first time you enter the era, which can
  cause a brief hitch.
- An external change to `project.godot` (the new autoload) needs Project → Reload Current Project
  in an open editor. This is noted for the user.
- Godot tags still can't be pushed from the build session. Checkpoints are branches on GitHub;
  the tags are in the local clone and the bundles.

## Checkpoint 7 — Day 28 (v1.2 in progress: threaded music, weather, relationships)

**Built**
- *Day 26:* era themes are composed on `WorkerThreadPool` and handed over under a mutex. Each
  fades in over 1.5 s, and the other four eras are pre-composed one at a time in the background.
  Tasks are awaited on exit. This removes the v1.1 first-entry hitch.
- *Day 27:* four seasons of 14 days, with palettes (autumn grass and leaves, snowy winters,
  greener summers) repainted when the season turns. Weather is rolled each morning from
  per-season weights: clear, overcast, rain, storm, fog, snow, heatwave. Weather changes needs
  each hour. Rain, storms and snow stop outdoor *paid or creative* work (plein-air painting,
  busking); studio work still goes ahead. Winter heating costs a little unless you own a stove.
  Screen-space rain, snow, fog and lightning; the HUD shows season and weather.
- *Day 28:* the second relationship axis. **Rivalry** with creative NPCs: arguing costs a little
  friendship but adds inspiration and XP, and the fiercest rivalry adds up to +5 quality to all
  your work, cooling by 1 a day. **Romance** with fictional adults only: flirt (needs friendship
  25 and charm helps), walks by the Seine (romance 40+), declare (70+). A partner is a muse
  (+8 social, +3 inspiration daily) and drifts away after 4 days of neglect. Three new fictional
  characters (Céleste 1874, Lucien 1887, Margot 1925), so every era has someone.

**Decisions**
- **No romance with real historical figures.** It's enforced in data, by the validator and by a
  test. Real people can be friends and rivals in art, because those relationships are documented
  in their lives; invented love affairs with them would be fabrications about real people.
- Weather blocks only outdoor work that earns or creates, not walks or sitting by the river: bad
  weather changes how you plan your day rather than locking you out of places.
- Seasons repaint tiles without respawning NPCs, so people don't jump when the season turns.

**Compromises**
- These features have tests but have not yet been run on the target machine; that happens on
  day 30, before the v1.2 release. The checkpoint is saved now to keep the 4-day recovery point.
- Weather affects all eras alike: no era-specific climate.

### Days 29–30 notes (toward release v1.2)
- *Day 29:* **A Name of Your Own**, an 8-step storyline for the custom bohemian. Steps accept
  whichever route fits the calling (`any` conditions: making work, stall sales, collecting,
  salons). Intros, objectives and epilogues can vary by calling through new `*_by_career` text
  in the story engine. Historical characters keep only their own stories.
- *Day 30:* an in-engine balance test. The day-23 bot, ported to GDScript, lives every career for
  14 days in 1872 against the real systems and must never be evicted or hospitalised, must reach
  rank 2+, and must not get absurdly rich.
- *Day 30, on the target machine:* Godot found a parse error the offline checks missed: a loop
  variable in `save_load.from_dict` reused the name of the function's parameter, which GDScript
  rejects. Fixed on `fix/save-load-shadow`. A scan of every script for other shadowed parameters
  and duplicate variables found none. After the fix: **1501/1501 tests passed** and the visual
  smoke test captured 17 screens, including winter snow and autumn rain.
- *Lesson:* offline review can't replace the engine's parser. Every feature block now ends with a
  run on the target machine before release.

## Checkpoint 8 — Day 32 (v1.3 in progress: era climate, living art market)

**Built**
- *Day 31, era climate:* each era multiplies its season's weather odds (`climate` in
  `data/eras.json`): coal-smoke fog in 1872, bright changeable light in 1874, cold snaps in 1887,
  hot summers in 1925, grey drizzle in 1971. The journal shows each era's climate.
- *Day 32, living art market:* each work type has a demand level (0.5–1.3). Each of your sales
  lowers it by 0.06. The era's rival artists sell too (25% chance each per day, −0.02, and you're
  told when it's *your* rival). Demand recovers 15% of the way back to normal each day, and
  sometimes collectors are hungry (+0.15). Sale prices, including collection sales, are
  multiplied by demand, and every buyer's menu shows today's demand.

**Decisions**
- The market punishes flooding it with one kind of work, which rewards variety and timing
  without adding a new screen.
- A rival's sales come up only when you have a real rivalry (15+), so the toast means something.

**Compromises**
- `tools/balance_sim.py` doesn't model demand yet. The in-engine bot (which sells constantly)
  still passes, but long-run income is now a little below the day-23 tables for anyone who
  sells only one kind of work.
- Not yet run on the target machine; that happens before the v1.3 release on day 35.

### Notes — Day 35 (v1.3 release)

- *Correction to checkpoint 8:* it said the in-engine bot "still passes" with the new market. It had
  never run. `_ready()` in `tests/run_tests.gd` stopped calling tests after `test_furniture`, so the
  weather, relationships, custom story, engine balance, market, choices and settings groups
  (days 27–34) never executed. v1.2's 1501/1501 was accurate for what ran, but not complete. All
  groups are wired in now, and `tests/validate_data.py` fails on any uncalled `test_*` function.
- Once the tests ran, the bot found an 1872 painter evicted within 14 days. `tools/balance_sim.py`
  now models the market. Over 100 lives with the shipped constants (−0.06 per sale, 15% recovery),
  90% of 1872 painters were evicted. Retuned to −0.04 and 30% recovery, with painter values raised
  (canvas 40, plein air 34): 0% evictions for every career in every era.
- Windows export needs `rendering/textures/vram_compression/import_s3tc_bptc`. Enabled; the game
  imports no textures. A full export wasn't completed from this session: the editor's Export
  dialog stopped responding to remote input, and the export templates couldn't be confirmed.
  The presets pass Godot's checks; building takes two clicks on the machine (see README).
- After the fixes: **1649/1649** in Godot 4.8 on the target machine; visual smoke test clean
  (18 screens, including the story-choice card).

## Checkpoint 9 — Day 36 (v1.4 in progress: memoirs)

**Built**
- *Day 36, memoirs:* 25 lifetime milestones in `data/memoirs.json` (first work, first sale,
  first masterwork, ranks 5 and 10, a name in Paris, two rooms and a studio, eviction, a night on a
  bench, the hospital, through the clock, every Paris, snow, a worthy rival, a partner, a choice
  you couldn't take back, a finished novel, a collector's eye, paying it forward, ten story turns).
  Each is written once, with the day and era, announced with a toast, logged in the diary, and
  shown on a new **Memoirs** tab in the journal. Saved with the game.
- Stories and memoirs now share one condition engine (`Plots.cond_met`), which gains an `all`
  type. `Game.check_progress()` runs both checks wherever stories were checked before.

**Decisions**
- Milestones a character already has on day 1 (Stein's rank and studio, Fitzgerald's fame) are
  written in quietly as *before Paris*. They don't fire five toasts on the first frame.
- No preload cycle: `memoirs.gd` uses `plots.gd`, never the reverse.
- The validator rejects a memoir whose counter the game never bumps, so a typo can't create a
  milestone nobody can earn.

**Compromises**
- Memoirs are per life, not across lives (no account-wide achievements).
- They have no reward. They're a record, not a goal list, by design.

**Verified:** 1663/1663 tests in Godot 4.8 on the target machine.

## Checkpoint 10 — Day 40 (v1.4 released: memoirs, exhibitions, commissions, guide)

**Built**
- *Day 37, exhibitions:* ten juried shows (two per era), judged every 14 days, with submissions
  open for five days before. The jury score is quality + reputation/5 + rivalry ± 8. Medals come
  25 points above the bar; accepted works sell 60% of the time at 1.5× value; refusals cost 1
  reputation, and the work comes back.
- *Day 38, commissions:* up to two open requests, a 30% chance each morning (70% from people you
  know). The quality asked scales with your skill. Delivered at the café with your weakest
  qualifying work. A missed deadline costs 5 friendship.
- *Day 39, guide:* twelve tips on the shared condition engine (new `need_below` type), shown once
  per life, at least two game hours apart; a settings toggle turns them off.
- *Day 40:* 1721/1721 in Godot 4.8 on the target machine; smoke test clean (19 screens).

**Decisions**
- Commissions take your *weakest* qualifying work and exhibitions your *best*, so the two systems
  pull in complementary directions instead of competing for the same canvas.
- Sync and checkpoint bundles leave out the `backups` branch (bundles of bundles had pushed the
  sync bundle to 30 MB, over the 25 MB transfer limit; it's now about 3 MB).

**Compromises**
- The balance simulator doesn't model commissions or exhibitions (both only add income).
- Still no exported `.exe`; export templates have to be installed on the machine first.

**Found by Godot on the target machine:** the no-jury Indépendants could refuse a work (score
noise below 0), and show names were title-cased by `String.capitalize()`. Both fixed, both pinned
by tests.

## Checkpoint 11 — Day 44 (v1.5 in progress: simulator, critics, biography, apprentices)

**Built**
- *Day 41:* `tools/balance_sim.py` models commissions and exhibitions, and its bot holds back the
  work they need. Finding: painters almost never cleared a jury in their first month, so juried
  bars came down 4–8 points (Nadar's 42 → 34, Salon 1872 62 → 56). A painter is now accepted 40–57%
  of the time over 70 days. See BALANCE.md.
- *Day 42, critics:* every exhibition verdict gets a review in the era's paper (*Le Charivari*'s
  Louis Leroy in 1874, Félix Fénéon in *La Revue indépendante* in 1887…), moving demand for that
  kind of work (+0.15 medal, +0.08 accepted, −0.05 refused). 15% of refusals become a succès de
  scandale: +3 reputation and +0.12 demand.
- *Day 43, a life so far:* the Memoirs page opens with a third-person biography written from the
  memoirs, one sentence per stretch of life in an era ("Before Paris… In… Then, in… Back in…").
- *Day 44, apprentices:* from rank 7 you can take on a student at home: tuition and standing
  while lessons continue, +10 skill XP per lesson, graduation after ten (+5 reputation), and they
  leave after a week of neglect.

**Decisions**
- The biography uses "they" for everyone and the validator rejects clauses that don't agree
  with it. Godot caught "they was accepted by a jury" on its first run.
- Reviews name real critics only where the record supports it (Leroy really did mock the 1874
  show in *Le Charivari*; Fénéon really did write for *La Revue indépendante*); other eras use a
  generic critic.

**Compromises**
- Apprentices are generic students with era-appropriate first names, not historical figures.
- The balance bot doesn't take apprentices.

**Verified:** 1769/1769 tests in Godot 4.8 on the target machine.

## Checkpoint 12 — Day 48 (v1.6 in progress: past lives, critic memory, loans)

**Built**
- *Day 46, past lives:* "Retire…" in Settings (press it twice) ends a life. Its biography
  becomes the epilogue, a record goes into `user://lives.json` (newest first, up to 30), and the
  title screen gains a "Past lives" list. The save is set aside as `user://save_retired.json`,
  never deleted. The smoke test captures the epilogue (screen 20) from a made-up record.
- *Day 47, critics remember you:* each era's critic keeps a favor score (−3…+5): +2 for a medal,
  +1 for an acceptance or a scandal, −1 for a plain refusal. It adds 2 jury points per step and
  shows in the reviews.
- *Day 48, loans:* collectors (patrons especially) can lend their most valuable canvas to any
  show that hangs paintings. Loans always hang, bring 60% of the show's fame, and come home worth
  15% more.

**Decisions**
- Retiring never deletes anything. The save is renamed, and tests switch `Lives.move_save` off
  so a test run can't move the player's real save.
- Patrons and vendors finally have a stake in the exhibition calendar without becoming artists.

**Compromises**
- Past lives are stored per machine (`user://`), not synced anywhere.
- Day 49 is left open in the plan.

**Verified:** 1794/1794 tests in Godot 4.8 on the target machine; smoke test clean (20 screens).

## Checkpoint 13 — Day 52 (v1.7 in progress: season income, opening-day stalls)

**Built**
- *Day 49 (released in v1.6):* the season in review. *Day 51:* it now counts commission fees and
  medal prizes as well (new `earned_commission` / `earned_prize` counters; sales at exhibitions
  now count toward `earned`).
- *Day 52:* on a show's judging day, its opening, vendors can sell to the crowd outside: up to
  6 + 2×commerce units at twice the stall price, once per show, plus a little fame.

**Decisions**
- Opening stalls are vendors only, and once per show and day (recorded as a flag), so they're an
  event to plan for, not a repeatable money button.

**Compromises**
- The balance simulator doesn't model opening stalls (two a season at most per era).

**Verified:** 1811/1811 tests in Godot 4.8 on the target machine.

## Checkpoint 14 — Day 56 (v1.8 in progress: rivals at the exhibitions)

**Built**
- *Day 55 (v1.7 release):* engine tests now run in the background through the *Test trigger*
  editor plugin (`tools/run_tests_background.sh`); 1818/1818.
- *Day 56:* rivals you've built a rivalry with (20+) enter the same shows when the show takes
  their craft. Their score is 50 + rivalry/4 ± 10. There's only one medal, so a rival who
  outscores you at medal level takes it (and the rivalry grows by 5). Outscoring a rival raises it
  by 3, is named on the verdict card and has its own memoir ("Outshone").

**Decisions**
- A rival is never the character you are playing (Monet doesn't compete with Monet).
- The rival's score doesn't depend on your quality, so rivalries make medals harder but never
  block acceptance.

**Verified:** 1827/1827 tests in Godot 4.8 on the target machine, run in the background.

## Checkpoint 15 — Day 60 (v1.8 released: rivals at the shows, vernissages, works advice, collection market)

**Built**
- *Day 57, vernissage:* patrons who fund an artist can host an opening at the gallery once a
  week (cost 30, 1–3 canvases sell, and the patron keeps a third; standing, charm and commerce XP).
- *Day 58, works advice:* the Works tab says, for each unsold work, the best buyer and price
  today and any open show or commission it qualifies for (`Economy.best_buyer`).
- *Day 59, the collection's market:* canvases drift −5%…+12% every seventh morning, and 2% of
  the time an artist is discovered (×3, once per canvas); the journal shows value against cost.
- *Day 60:* 1850/1850 tests and a clean smoke test, both run in the background.

**Decisions**
- The vernissage only partly pays for itself, so it can't be farmed for money.
- Advice quotes today's demand-adjusted price, not list value.

**Compromises**
- The balance simulator doesn't yet model rival entries, vernissages or collection drift.

**Verified:** 1850/1850 tests in Godot 4.8 on the target machine, run in the background.

## Checkpoint 16 — Day 64 (v1.9 in progress: collection fix, famous rivals, Upcoming)

**Built**
- *Day 61:* the simulator now models vernissages and the collection market, and in doing so
  showed that day 59's weekly change (−5%…+12%) stacked on the daily appreciation already in
  `Economy.daily_upkeep`. The weekly change is now an even swing (−8%…+8%); discoveries stay.
- *Day 62, famous rivals:* every medal a rival takes from you adds to their fame: +2 to their
  later scores, capped at +10, a toast at the third, and stars in the People tab.
- *Day 63, Upcoming:* the Life tab lists the next important dates (rent, season, shows,
  commission deadlines, apprentice, vernissage), soonest first.
- *Day 64:* smoke test clean; the journal screenshot now shows Upcoming.

**Decisions**
- Fame only counts medals taken from you, since rivals' shows are simulated only when you enter.

**Verified:** 1863/1863 tests in Godot 4.8 on the target machine, run in the background.

## Checkpoint 17 — Day 68 (v2.0 in progress: codas, key rebinding)

**Built**
- *Day 66, codas:* each historical character's epilogue and Past lives line ends with one
  well-documented line on what became of the real person (Rimbaud in Harar, Monet at Giverny,
  Morrison at Père Lachaise…). The validator requires one for every historical character.
- *Day 67, key rebinding:* Settings → Controls… changes the primary key for walking, interact,
  journal and pause. Press the button, then the key (Esc cancels). A clash swaps the two keys, and
  Esc/F5/F9 are reserved. Arrows, Space and the gamepad keep working. Choices are saved in
  `settings.cfg`, and there's a Defaults button.
- *Day 68:* the HUD's help line is built from the current keys; the smoke test captures the
  Controls page (screen 21).

**Decisions**
- Only the primary key is rebindable, so a broken binding can never strand the player: the
  arrows and gamepad always work.
- Codas stick to facts any reference book agrees on, one sentence each, so the game never puts
  invented words in a real person's mouth.

**Verified:** 1879/1879 tests in Godot 4.8 on the target machine, run in the background; smoke
test clean (21 screens).

## Checkpoint 18 — Day 72 (v2.1 in progress: gamepad rebinding)

**Built**
- *Day 71:* the Controls page gains a Gamepad section. Interact (A), journal (Y), and normal and
  fast speed (LB/RB) can each be given another button. Clashes swap, B (back), Start (settings)
  and the d-pad are reserved, and the keyboard keys are untouched. Defaults resets keyboard and
  pad together. Saved in `settings.cfg` as `pad`.
- *Day 72:* the smoke-test screenshot of the Controls page confirms both sections fit on the
  640×360 screen.

**Decisions**
- Capturing a gamepad button is cancelled with Esc on the keyboard, because every pad button
  could be a legitimate new binding.

**Verified:** 1892/1892 tests in Godot 4.8 on the target machine, run in the background; smoke
test clean (21 screens).

## Checkpoint 19 — Day 76 (v2.2 in progress: comparable past lives)

**Built**
- *Day 73:* the simulator models a keen rivalry; no retune needed (see BALANCE.md).
- *Day 74:* "Life in numbers" ends the journal's Life tab (lifetime totals, singulars handled).
- *Day 75:* release v2.1 (1896/1896).
- *Day 76:* retiring a life now keeps those totals in its record, and the Past lives list shows
  them under the biography, so lives can be compared. Records from before day 76 still display.

**Decisions**
- The totals are stored as text in the record, not recomputed, because the counters belong to
  a save that may no longer exist.

**Verified:** 1900/1900 tests in Godot 4.8 on the target machine, run in the background.

## Checkpoint 20 — Day 80 (v2.2 released: save slots, How to play, comparable lives)

**Built**
- *Day 77, How to play:* eight sections from `data/help.json`, on the title screen and in
  Settings, with key names filled in from the current bindings.
- *Day 78, save slots:* three slots (slot 1 = the original `save.json`). A new life takes the
  first empty slot, else the oldest. *Continue your life* opens the latest and *Load another
  life…* lists them all. Retiring sets aside that slot's save.
- *Day 79–80:* How to play screenshot (22); 1913/1913 tests; release v2.2.

**Decisions**
- Existing saves need no migration (slot 1 keeps its path).
- Tests redirect `SaveLoad.prefix` and `Lives.path`, so they never touch a player's files.

**Verified:** 1913/1913 tests in Godot 4.8 on the target machine, run in the background; smoke
test clean (22 screens).

## Checkpoint 21 — Day 84 (v2.3 released: polish and decoupling)

**Built**
- `scripts/world/name_tag.gd`: one component for character and building labels (names under
  the feet, wider signs).
- Opaque panels (`ui_kit.gd`); title pages above the skyline with `PAGE_HEIGHT` and one Back
  button; place menus fit their contents.
- `scripts/systems/action_providers.gd`: exhibitions, commissions and apprentices declare
  `HANDLES`/`actions_at`/`blocker`/`perform`; `careers.gd` routes to them and a test guards the
  boundary.
- `docs/ARCHITECTURE.md`: layers, rules, component map, recipes.

**Decisions**
- The baseline for future edits is this release; the guide explains where each kind of change
  goes so edits stay local.

**Verified:** 1925/1925 tests in Godot 4.8 on the target machine, run in the background; smoke
test clean (22 screens).

### Note — Day 84 (v2.3.1)

v2.3.0 shipped with a README link to `docs/ARCHITECTURE.md` but without the file: a failed
branch command stopped the shell chain before the file was written, and only the README edit
was committed. Found when checking the synced copy on the target machine; v2.3.1 adds the file.

## Checkpoint 22 — Day 88 (v2.4 released: journal sections, UI components, state guard)

**Built**
- `scripts/ui/journal_sections.gd`: the Life tab is assembled from the systems' own
  `journal_section()`. `journal.gd` no longer references calendar, apprentice or commissions.
- `scripts/ui/toast_stack.gd` (max 4, faint backing, timings as constants) and
  `UiKit.scroll_text` (replacing three copies).
- `SaveLoad.RUNTIME_ONLY` plus `test_state_fields`: every Game var is saved or declared
  runtime-only, and every saved field is reset in `reset_state()`.

**Verified:** 2070/2070 tests in Godot 4.8 on the target machine, run in the background; smoke
test clean (22 screens).

## Checkpoint 23 — Day 92 (v3 street detail: scenes as data, façades, the quay, street props)

**Built**
- Day 89 `data/scenes/seine.json` + `scripts/world/scene_map.gd`: the map, legend, doors and
  variation rules are data; `world.gd` only draws what the scene says.
- Day 90 `scripts/art/facades.gd`: whole painted buildings in six styles — Haussmann stone with
  balconies and zinc mansards, old plaster with shutters, half-timbering, a brick atelier with a
  north-light window, 1920s Art Deco, a café front — with lettered shop signs. Windows light up
  from 19:00 to 06:00. Twelve buildings on the Seine street, 1800s and 1920s side by side.
- Day 91 `scripts/art/props.gd`: bouquinistes, plane trees, two péniches, rowboats, the stone
  bridge and river steps.
- Day 92: café terraces, a flower cart, a market trestle and a Morris column.

**Decisions**
- Façades and props are pictures only; walking is still decided by the map characters under
  them (`k` stalls, `t` trunks, `s` street furniture), so art can change without breaking paths.
- One painter function per style or prop kind: a new kind never edits another.
- The validator now checks façades sit on solid tiles, props stay in the map, doors sit on door
  slots, and every walkable tile and door step is still reachable.

**Verified:** offline data validator. Godot tests for days 89–92 are waiting until the game
that's open in the editor is closed (running them would stop it).

## Checkpoint 24 — Day 96 (v3 light and HUD: night light, fairy lights, time hub, stat hub)

**Built**
- Day 93 `scripts/world/daylight.gd`: the day's light as keyframes — Van Gogh ultramarine night,
  rose dawn, golden hour at 19:00, violet dusk — and `lamps(minute)`, the glow curve.
  `scripts/world/night_lights.gd` puts warm light pools on every lamp, shop sign and terrace.
- Day 94 `scripts/world/fairy_lights.gd`: strings of bulbs over the three terraces, lamp to lamp
  along the quai and between the plane trees, on their own layer so the night tint doesn't dim
  them; a slow twinkle. Strings are the scene's `garlands` list.
- Day 95 `scripts/ui/time_hub.gd`, top right: a sky dial where the sun or moon travels round,
  the time, weekday and day, part of the day, season and weather. The clock left the top bar.
- Day 96 `scripts/ui/stat_hub.gd` + `stat_pages.gd`, lower left: one page at a time — Needs,
  Mood, Skills, Career, People, Money — cycled with H, the gamepad X button or the arrows,
  with a mood medallion. It replaces the needs panel.

**Decisions**
- Every look is a constant or keyframe table at the top of its file (light colours, bulb
  colours, hub sizes), so restyling doesn't mean reading code.
- Stat pages are plain functions returning rows; a new page is one function and one list entry.

**Verified:** offline data validator. Godot tests for days 89–96 wait until the game that's
open in the editor is closed.

## Checkpoint 25 — Day 100 (v3: effect icons, real history, outdoor spots, homes)

**Built**
- Day 97 effect icons on every action (`scripts/ui/effects.gd`, `effect_chips.gd`).
- Day 98 real history (`scripts/systems/history.gd`, `data/history/*.json`, `docs/HISTORY.md`).
- Day 99 outdoor spots on the Seine: an easel (plein-air painting tires you and feeds
  creativity, and stops in the rain), the bouquinistes, the café terrace, the bridge and the
  flower cart. "Outdoor" is now a location flag rather than a hard-coded list.
- Day 100 biographical homes: each life's real address in their own era (27 rue de Fleurus,
  113 rue Notre-Dame-des-Champs, 14 rue Nicolet, 54 rue Lepic, 17–19 rue Beautreillis…), an
  address for every NPC, and at night NPCs walk home through their own door or off the map
  towards their quarter (the scene's `exits`).

**Verified:** 2398/2398 tests in Godot 4.8 on the target machine; smoke test clean.

## Release v3.0.0 — Day 101

The street by the Seine (façades, quay, street props, outdoor spots), day and night light with
fairy lights, the time hub and stat hub, effect icons, real history for every life, and
biographical homes. 2398/2398 tests in Godot 4.8 on the target machine; smoke test clean.
Next: v3.1, the lives — Beauvoir, Sartre, Dalí, Picasso — and history inside the eras.

## Checkpoint 26 — Day 104 (v3.1: Saint-Germain 1947, Beauvoir, Sartre, Picasso)

**Built**
- Days 102–103: the 1947 era (Saint-Germain-des-Prés) with its people, shows, events, critic,
  apprentices and music; Simone de Beauvoir and Jean-Paul Sartre as playable lives, with plots
  and history cards. Exhibitions now count submissions per show (`submit:<id>`), so a plot can
  ask for one.
- Day 104: Pablo Picasso playable in 1925 — *The Three Dancers* and Ramon Pichot's death, the
  Surrealists' first show, Paul Rosenberg next door, Olga — then Guernica, the Occupation, the
  Dove and Mougins as history cards.

**Decisions**
- The validator checks that the "every era" memoir names every era, so a new era can't be
  forgotten there again (it was, briefly, on day 102).

**Verified:** 2670/2670 tests in Godot 4.8 on the target machine; smoke test clean.

## Checkpoint 27 — Day 108 (v3.1 ready: 1929 and Dalí, the café card game, history during play)

**Built**
- Day 105: the 1929 era and Salvador Dalí; facts for the v3.1 lives checked and sourced.
- Day 106: Le Jeu des Bohèmes, the café card game (`systems/card_game.gd`, `ui/card_table.gd`,
  `ui/card_view.gd`, `data/cards.json`).
- Day 107: history during play — mid-story cards and city events on set days of every era.
- Day 108: v3.1.0 made ready; release notes in `docs/release-notes-v3.1.0.md`.

**Decisions**
- From day 105 the owner's CLAUDE.md applies: merge to `main` once tests pass; the owner pushes
  release branches (CI publishes them).

**Verified:** 2979/2979 tests in Godot 4.8 on the target machine; smoke test clean; CI green.

## Checkpoint 28 — Day 112 (v3.2: trains to the country, Argenteuil, Giverny)

**Built**
- Day 109: scenes you can travel between. `Game.scene_id` (saved), `world.load_scene()`, a
  station on the Seine, `systems/scene_travel.gd` (an action provider that offers a train to
  every scene reachable in the era, and the train back), residents per scene and era with their
  own places and homes, `scene_only` NPCs.
- Day 110: Argenteuil (1872, 1874): Monet's pink house, his studio-boat, the poppy fields, the
  riverbank and regattas, the inn, the road and railway bridges; Monet, Camille, Renoir.
- Day 111: Giverny (1925, 1929): the house, the big studio and its panels, the Clos Normand,
  the lily pond and the Japanese bridge, the Hôtel Baudy; Monet at 85, Blanche, Clemenceau.
- New tiles (path, poppies, flowers, lilies, rails), props (poplar, studio-boat, sailboat,
  railway bridge, Japanese bridge, willow, rose arch, station sign), per-building colours.

**Verified:** 3330/3330 tests in Godot 4.8 on the target machine; smoke test clean
(27 screens, including Argenteuil by day and dusk and Giverny).

## Checkpoint 29 — Day 116 (v3.2: Montmartre and Auvers-sur-Oise)

**Built**
- Day 113: Montmartre (1874, 1887), reached by omnibus: windmills, the Moulin de la Galette,
  the cabaret on rue des Saules, 7 rue Tourlaque, the maquis, the Sacré-Cœur building site in
  1887; Valadon, Lautrec, Van Gogh. Scenes declare where you leave and arrive
  (`reach.from`, `return_at`, `back_label`); props and buildings can be limited to eras.
- Day 114: Auvers-sur-Oise (1872, 1874): Gachet's house and press, Cézanne and the Hanged
  Man's House, Daubigny and the Botin, Pissarro on the wheat plateau, the church.
- Day 115: polish — the Hanged Man's House label and door; Monet's Paris room.

**Decisions**
- "Don't meet yourself" now lives in `world.people_here()`, so it holds in every scene.

**Verified:** 3668/3668 tests in Godot 4.8 on the target machine; smoke test clean (29 screens).

## Checkpoint 30 — Day 120 (v3.2 lives: Valadon, Josephine Baker, Toulouse-Lautrec)

**Built**
- Day 117: Suzanne Valadon, playable in 1887.
- Day 118: Josephine Baker, playable in 1925.
- Day 119: Toulouse-Lautrec, playable in 1887 — his story sends him up to Montmartre to find
  Valadon; on the Butte you never meet yourself.

**Decisions**
- Contested dates are avoided rather than guessed (Valadon and Degas; the banana skirt).

**Verified:** 3698/3698 tests in Godot 4.8 on the target machine; smoke test clean.
## Checkpoint 31 — Day 124 (street detail; Montparnasse, Les Halles, the Latin Quarter)

**Built**
- Day 121: the validator checks every story can be finished; Erik Satie playable in 1887.
- Day 122: street furniture by era on the Seine, each with a historical caption beside it
  (Wallace fountains, kiosks, Guimard's Métro, hoardings from the 1872 loan to May '68,
  fiacres to 2CVs, war memorials, the Eiffel Tower rising and in Citroën lights); Montparnasse
  (1925, 1929, 1947): the Dôme, Rotonde, Select, Coupole, Jockey, Closerie, Grande Chaumière.
- Day 123: Les Halles in every era — the market until 1969, the demolition in 1971.
- Day 124: the Latin Quarter in every era — the Contrescarpe, no. 74 and its bal musette,
  rue Descartes, rue Mouffetard, the Panthéon.

**Decisions**
- Captions are written only from checked facts; uncertain details are cut, not guessed.
- Places can exist only in some eras (`eras` on a location); solid props too, and the
  validator walks every era of every scene.

**Verified:** 4263/4263 tests in Godot 4.8 on the target machine; smoke test clean (36 screens).
## Checkpoint 32 — Day 128 (the Latin Quarter, village detail, Left Bank, night lights)

**Built**
- Day 124: the Latin Quarter in every era.
- Day 125: captioned street detail in Montmartre, Argenteuil, Giverny and Auvers.
- Day 126: Left Bank, a 1925 guest story through Montparnasse, the Latin Quarter and Les Halles.
- Day 127: props glow at night in their eras (the Citroën tower, Métro lamps, kiosks).

**Decisions**
- Guest-story guides are invented; real people stay in captions and history cards.

**Verified:** 4302/4302 tests in Godot 4.8 on the target machine; smoke test clean (37 screens).
## Checkpoint 33 — Day 132 (Contact Sheets, Cézanne, the fact-and-fiction guide)

**Built**
- Day 129: Contact Sheets, a 1947 guest story through Les Halles, the Latin Quarter, La Coupole and Le Tabou.
- Day 130: Paul Cézanne playable in 1872: Auvers, Pissarro, Gachet, The Hanged Man's House.
- Day 131: docs/FACT_AND_FICTION.md, a players' guide to fact, interpretation and fiction with a
  glossary; its tables are generated from the data and checked by the validator; a Fact and
  fiction page in How to play.

**Decisions**
- The owner allows interpreting where sources are vague, provided every interpretation is
  listed in the players' guide (recorded in CLAUDE.md).

**Verified:** 4342/4342 tests in Godot 4.8 on the target machine; smoke test clean (37 screens); CI green.
## Checkpoint 34 — Day 136 (Colette, The Iron Tower, After the Fire)

**Built**
- Day 133: Colette playable in 1925.
- Day 134: The Iron Tower, an 1887 guest story with a riveter from the Eiffel Tower site.
- Day 135: After the Fire, an 1872 guest story a year after the Commune; guest stories set in one
  era show on the HUD only in that era until started.

**Decisions**
- Every era from 1872 to 1971, bar 1874 and 1929, now has a guest story with an invented guide.

**Verified:** 4461/4461 tests in Godot 4.8 on the target machine; smoke test clean; CI green.
## Checkpoint 35 — Day 140 (Biguine, The Hanging, Montparnasse in 1971)

**Built**
- Day 137: Biguine, a 1929 guest story in La Coupole's dance hall.
- Day 138: The Hanging, an 1874 guest story at the first Impressionist exhibition; every era now
  has a guest story. Progress report days 134–138.
- Day 139: Montparnasse in 1971, with the Tour Montparnasse going up.

**Verified:** 4521/4521 tests in Godot 4.8 on the target machine; smoke test clean; CI green.
## Checkpoint 36 — Day 144 (the Marais, flâneur memoirs)

**Built**
- Day 141: the Marais in every era.
- Day 142: flâneur memoirs for reading the streets and walking every quarter.
- Day 143: progress report days 139–143; the v3.2.0 notes brought up to date.

**Decisions**
- With the editor closed on the target machine, engine tests ran in CI before each merge.

**Verified:** 4628/4628 engine tests in CI (headless Godot 4.8); data validator clean.
## Checkpoint 37 — Day 148 (Kiki, Renoir, life threads)

**Built**
- Day 145: Kiki de Montparnasse playable in 1929. Day 146: Renoir playable in 1874.
- Day 147: life threads — bonds, allowances and debts for fifteen lives.
- Day 148: progress report days 144–148.

**Decisions**
- The owner's direction: depth, not more artists (docs/LIFE_DEPTH.md).

**Verified:** 4713/4713 engine tests in CI (headless Godot 4.8); data validator clean.
## Checkpoint 38 — Day 152 (later chapters, lasting choices)

**Built**
- Days 149–151: later chapters for Cézanne (1874), Monet (1925), Valadon (1925), Colette and Picasso (1947), Renoir and Verlaine (1887), Beauvoir and Sartre (1971); Montmartre in 1925; life threads by era; NPC homes and lines by era.
- Day 152: lasting choices (dialogue, chapter openings, life threads); docs/QUESTIONS.md.

**Decisions**
- Questions go to docs/QUESTIONS.md with the default taken (owner's instruction).

**Verified:** 4869/4869 engine tests in CI (headless Godot 4.8); data validator clean.
## Checkpoint 39 — Day 156 (choices remembered across the stories)

**Built**
- Day 153: Rimbaud (walk out with Verlaine, or send him home to Mathilde) and Kiki (how it ends with Man Ray) get choices with lasting effects; Van Gogh remembers Lautrec's Brussels choice.
- Day 154: Satie, Baker and Stein's later steps follow earlier choices.
- Day 155: Van Gogh, Hemingway, Fitzgerald, Dalí and Picasso likewise.

**Verified:** engine tests all passing in CI (headless Godot 4.8); data validator clean.
**Note:** the Windows bridge is not connected this session; GitHub holds everything.
## Checkpoint 40 — Day 160 (owner's interview; v3.2.0 published; deeper stories begin)

**Built**
- Day 157: choices inside later chapters (Monet 1925, Valadon 1925). Day 158: report 154–158.
- Day 159: owner's answers recorded (docs/QUESTIONS.md); v3.2.0 published as release/v3.2.0; deeper first stories batch 1 (Verlaine, Renoir, Colette); .uid files back from the target machine.

**Verified:** 4889/4889 in CI and in the Godot editor on the target machine; smoke run clean (38 screens).
## Checkpoint 41 — Day 164 (fuller first stories, thirteen lives)

**Built**
- Days 161–163: fuller first stories for Rimbaud, Monet, Lautrec, Cézanne, Satie, Valadon, Van Gogh and Stein, each with a new choice that lasts; progress report 159–163.

**Verified:** 4962/4962 in Godot on the target machine and in CI.
## Checkpoint 42 — Day 168 (every life deeper)

**Built**
- Days 165–167: fuller first stories for Hemingway, Fitzgerald, Picasso, Dalí, Beauvoir and Sartre (every life now deeper); painters rebalanced; every choice step says "decide"; draft notes for v3.3.0; report 164–168.

**Verified:** 4972/4972 in Godot on the target machine and in CI.
## Checkpoint 43 — Day 172 (Annie Kerlan, Montmartre 1925, Satie 1925)

**Built**
- Day 169: Annie Kerlan, an invented 1960s folk singer, playable in 1971. Montmartre 1925 plan.
- Day 170: scenes can have a layout per era; Montmartre 1925 with avenue Junot, rue Cortot's garden and the finished Sacré-Cœur (new prop); the player steps out of any new wall.
- Day 171: Satie's later chapter, 1925.

**Verified:** 5019/5019 in Godot on the target machine and in CI; smoke run clean (39 screens).
## Checkpoint 44 — Day 176 (playthrough bot; life places)

**Built**
- Day 173: progress report 169–173; v3.3.0 published.
- Day 174: the playthrough bot plays every life's stories on every push; found and fixed a crash (Picasso's home level), duplicated Tanguy text, two slow reputation goals.
- Day 175: life places: backstage (singers), the printing works (writers and poets), the academy (painters, Valadon), the Hôtel Drouot (patrons, dealers, Monet, Renoir); places named by life, era and story events; props that appear after events.
- Day 176: more life events shown in those places; smoke shots for all four.

**Verified:** 5175+ engine tests in CI (headless Godot 4.8); validator clean. Editor check of the life places pending (the target machine wasn't reachable).

## Checkpoint 45 — Day 180 (places that follow the lives)

**Built**
- Day 177: life places got their people (Salis, de Maré, Colin, Lemerre, Vanier, Bird, Gallimard, Queneau, Cormon, Bourdelle, Pillet, Durand-Ruel); new floor and wall tiles for interiors.
- Day 178: the hospital (Verlaine 1887, Satie 1925), Cadaqués (Dalí 1929), Pamplona (Hemingway 1925), each with a story step that sends the life there.
- Day 179: Asnières (Van Gogh 1887), London (Verlaine and Rimbaud 1872), the Riviera (Fitzgerald and Picasso 1925), and Chicago, which exists only if Beauvoir chose to go to America (`reach.requires_flag`, checked by the validator). A sand tile for the beaches.
- Day 180: checkpoint.

**Verified:** 5644/5644 tests in the Godot editor on the target machine, including every life's playthrough; CI green; smoke shots of all seven new places checked by eye.

## Checkpoint 46 — Day 184 (skill gates; a bot that plays like a player)

**Built**
- Day 181: life places 5: Arcueil (Satie), Saint-Bernard (Valadon), Malromé (Lautrec), Belley (Stein).
- Day 182: skill gates, Sims-style: 55 story beats gated on skills, 20 skill-locked options, practice at home for every skill, the journal and stats hub show what the story needs.
- Day 183: smoke shot of a locked option (and the story-choice shot repaired); progress report 179–183.
- Day 184: the playthrough bot chases reputation and money, makes the right kind of work, finishes full drafts and stops when a step moves on: every life finishes with no slow steps and no dead ends. Checkpoint.

**Verified:** 5821/5821 tests in the Godot editor on the target machine and in CI; smoke shots checked by eye.

## Checkpoint 47 — Day 188 (skills, the Sims way)

**Built**
- Day 185: skill unlocks at levels 3, 5 and 7 of every skill; their pay set below career work.
- Day 186: learning rate follows mood (inspired faster; exhausted or hungry slower).
- Day 187: friendship gates on decisions; the bot passes over locked unlocks.
- Day 188: progress report 184–188; checkpoint.

**Verified:** 5952/5952 tests in CI and (through day 187) in the Godot editor on the target machine; every life's playthrough clean.

**Note:** the PC copy of this checkpoint's bundle waits for the next sync (the device connection was limited today).

## Checkpoint 48 — Day 192 (promotions, the Skill book, mentors)

**Built**
- Day 189: promotions need skills, Sims-style; a promotion waits for the skill and comes through the moment it arrives.
- Day 190: the Skill book, a Skills tab in the journal.
- Day 191: mentors: historical teachers give lessons to friends, once a day, never past their own level.
- Day 192: mentors in 1971; checkpoint.

**Verified:** 5996/5996 tests in the Godot editor on the target machine and in CI; every life's playthrough clean.

## Checkpoint 49 — Day 196 (later chapters; Morrison)

**Built**
- Day 193: progress report 189–193.
- Day 194: later chapters for Rimbaud (1874), Hemingway (1929), Fitzgerald (1929), Stein (1929) and Baker (1947), with Nouveau, Callaghan, Bouillon and Pauline Pfeiffer, and Les Milandes. Two safety nets in the validator: every story goal carries its keys, and no .gd file declares a function twice (a duplicate test name had hung CI).
- Day 195: Morrison's spring 1971: Pamela and the rue Beautreillis; L.A. Woman and a decision about the band.
- Day 196: checkpoint.

**Verified:** 6159/6159 tests in CI; 6132 in the Godot editor on the target machine before Morrison's two steps; every life's playthrough clean.

## Checkpoint 50 — Day 200 (decisions in every later chapter; backups; the rebuild prompt)

**Built**
- Day 197: decisions in six later chapters; three extra backups (PC, a frozen GitHub branch, a bundle on the backups branch); docs/REBUILD_PROMPT.md.
- Day 198: progress report 194–198.
- Day 199: decisions in the five newest later chapters; every later chapter now has one, each with a skill- or friendship-locked option. Overnight plan (docs/OVERNIGHT.md) and the creative-choices log for the owner.
- Day 200: checkpoint.

**Verified:** 6170/6170 tests in CI; every life and chapter played through by the bot.
Checkpoint 51 (day 204–206): owner's creative choices built (After the Fire library, Rozven granite cottage), and the Gallery: nine post-game art levels opened by finishing each life. Tests 6396/6396 on the target machine; CI green.
Checkpoint 52 (days 205–208): the Gallery, 21 works with encores; the saved version snapshot/day-206-gallery; Colette 1947 decision. 6512/6512 tests; CI green.
Checkpoints 53–60 (days 209–239): see docs/progress/.
Checkpoint 61 (days 240–243): the ten ideas, 1, 2, 3, 6 and 7. The version before them is `snapshot/day-239-before-the-ten-ideas`.
Checkpoint 62 (days 244–247): ideas 9, 10, 5 and 8. The full test run went from 20 minutes to 1.
Day 249: a month of all twenty-one lives, read from end to end (`tests/month.gd`); 178 lines said to your face; the concierge's letters.
Later the same day: 27 lives played in 0.3.0 and opened in this version. Nothing was lost, but their poems had no words in 1971, four songs could share a title, and Stein's real pictures could be sold. The Android build is now installed over the last version handed out, with a life begun in it.
Day 250 (28 December): the owner played it on his phone. Nobody could get up from the café table: sitting put your feet in the table's tile, and nothing walks out of something solid. No test had ever sat down and then pressed left; one does now, for every place there is (`tests/suites/hands.gd`), and `tests/pad_player.gd` plays with a controller's own presses and reports anything it can't get out of. It found that a pad lost its place after almost every action, and once more when a long list turned into a short one. Then the journal as one calm page, the ten ways in (all but the second), a gift and a challenge for each life, and a street with room in it: docs/design/WAYS_IN.md.
Day 251 (the same evening): the owner got stuck behind a tree, and couldn't tell it from the cobbles. A tree was painted on the ground with its whole picture solid. Now trees and lamp posts are sorted in with the people (`world/tall_layer.gd`), only the trunk is in the way (`SceneMap.blocks`), and each has a dark line round it. The trees in the squares, one tile high until now, are proper trees and stand on whatever's round them. The clock has six speeds, from paused to very fast (`systems/pace.gd`, `ui/pace_strip.gd`). It already stopped behind menus, the journal and conversations. A setting for a new life's speed had never worked; it does now. Settings had grown taller than the screen, with Resume off the bottom; the switches scroll now.
