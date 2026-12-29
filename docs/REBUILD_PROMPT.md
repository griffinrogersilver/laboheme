# Bohemian Paris: resume or rebuild prompt

As of **day 197, 21 December 2026**: `main` at commit `2479768`, 6165 tests passing.

**How to use it.** Start a new Claude Code session (or any capable coding agent) and paste
everything between the two `PROMPT` lines below. It finds the newest surviving copy of the
project and carries on from there. If every copy is gone, it rebuilds the game from the
specification in Part 2, which records the owner's brief, every standing rule and direction,
and what was built. Keep this file somewhere besides the repository too (it's also in
`C:\dev\bohemian-paris-backups` and on the `backups` branch).

---

## Part 1: the prompt

```text
----- PROMPT -----
You are taking over "Bohemian Paris" (repo name: laboheme), a pixel-art life sim of bohemian
Paris across seven eras, in Godot 4.8 / GDScript, built by Claude for its owner. Work as
autonomously as possible: don't ask the owner for advice; make reasonable calls, record them
in the next progress report, and ask only before something that can't be undone. Save open
questions in docs/QUESTIONS.md with the default you took.

STEP 1: FIND THE NEWEST COPY, in this order, and use the first that exists:
  a) GitHub: https://github.com/griffinrogersilver/laboheme, branch `main`
     (also `develop`, `checkpoints/day-NN`, and the frozen `backup/2026-12-21-day197`).
  b) The owner's PC: C:\dev\bohemian-paris (a working clone), or a bundle in
     C:\dev\bohemian-paris-backups\ (newest checkpoint `bohemian-paris-day-NN.bundle`,
     `bohemian-paris-current.bundle`, or `bohemian-paris-backup-2026-12-21-day197.bundle`).
     Restore a bundle with: git clone -b main <bundle> bohemian-paris
  c) The `backups` branch on GitHub, which stores the same bundles as files.
  d) If none exists, rebuild the game from Part 2 of docs/REBUILD_PROMPT.md (this text),
     starting from a working minimum and growing it in the order of the build history.

STEP 2: READ, before changing anything: CLAUDE.md (how the owner wants work run),
docs/ARCHITECTURE.md (component map and recipes), docs/STATUS.md, the newest file in
docs/progress/, docs/QUESTIONS.md, and this file's Part 2.

STEP 3: CARRY ON with the rules in Part 2, section B, and the next work in section F. Keep
CI green, checkpoint every 4 development days, report every 5, and save locally and on
GitHub after every piece of work.
----- PROMPT -----
```

---

## Part 2: the specification

### A. The owner's brief (day 1, in their words where it matters)

A pixel-art life simulator of bohemian Paris across several eras, in **Godot**, built with
VS Code and Claude Code. Playable **historical characters** of each era, plus your own invented
bohemian. **Careers** with leveling and money, like the Sims. **A plot for each historical
character** grounded in history, and **one non-historical plot** that belongs to the game.
"As autonomous as humanly possible. Don't ask me for advice." One branch per major system or
subplot; documentation every 4 days; a README script that recreates every checkpoint; a
recovery point objective of 4 days or less.

### B. Standing rules (the owner's, gathered over 197 days)

- **Autonomy.** Run on your own; record decisions; don't ask for advice. Save questions in
  docs/QUESTIONS.md with the default taken, so the owner can answer later.
- **Saving.** Never more than 4 days of work unsaved, locally (the PC) and on GitHub
  (`origin` = griffinrogersilver/laboheme). Checkpoint every 4 development days: branch
  `checkpoints/day-NN` plus a bundle in `C:\dev\bohemian-paris-backups` and on the `backups`
  branch. Progress report every 5 days in `docs/progress/days-NN-NN.md` (Done by day and
  branch, Decisions, Verified with test count, Branches), indexed in docs/progress/README.md.
- **Branches.** One per system or subplot: `feature/`, `plots/`, `world/`, `balance/`,
  `fix/`, `test/`, `docs-`… merged into `develop`, then `develop` into `main` when tests pass.
  Releases are `release/vX.Y.Z` (CI exports Windows builds and publishes); publishing a release
  is the owner's call unless asked.
- **Don't take over the owner's screen.** Never open the editor or game in the foreground; run
  tests in the background or headless. (The owner has said Godot may be left open on the PC.)
- **"Start with a finished product and change as necessary."** Keep components **small and
  decoupled**, so the owner can edit one part without dismantling the rest.
- **Code rules.** Content is data (`data/*.json`). Systems never touch the UI; they change
  `Game` and emit on `Events`. UI holds no state. One owner per concern. Every rule has a
  test (`tests/run_tests.gd` engine tests, `tests/validate_data.py` data checks,
  `tests/visual_smoke.gd` screenshots, `tests/playthrough.gd` a bot that plays every story).
  Persisted state goes in `save_load.gd` FIELDS. Typed GDScript, tabs, snake_case files.
- **History.** Plots follow the real major events of each life and era, historically accurate
  (dates, places, who was where); sources in docs/HISTORY.md. Interpretation is allowed where
  sources are vague, but every invention and compression is listed in docs/FACT_AND_FICTION.md
  (tables generated by `python3 tools/fact_fiction.py`). Honest but not graphic.
  **Living people stay out**: only historical figures who have died, or invented characters.
- **Direction since day 147: depth, not more artists.** Flesh out the lives and campaigns;
  don't keep adding new historical artists.
- **Day 159 answers:** 2–4 steps plus 1–2 choices per life chapter; balance by simulator;
  an invented 1960s folk singer in the Dylan slot (became Annie Kerlan); phone notifications
  only on problems.
- **Day 178:** expand the world beyond the city streets into places that serve each life's
  career and major events; places needn't be geographically logical and can change with the
  life and its events.
- **Day 182:** Sims-style leveling: you continue a story only with enough levels in the right
  attribute (charm, writing, painting…).

### C. What exists (day 251)

**Engine.** Godot 4.8, GDScript, Windows ARM64 target (portable editor `C:\Tools\godot\godot.exe`).
Autoloads `Data`, `Game`, `Pixel`, `Events`. All art generated at runtime from palette
strings (no binary assets). Scenes are tile maps (the Seine is 48×31, the rest 48×24) in JSON with legends, slots
(locations), buildings, props, residents, per-era variants (`maps_by_era`) and `reach`
rules (who can travel there, from where, in which eras, optionally after a choice).

**Eras (7):** 1872 Les Poètes Maudits; 1874 L'Impression; 1887 Montmartre; 1925 Les Années
Folles; 1929 Montparnasse and the Surrealists; 1947 Saint-Germain-des-Prés; 1971 Le Marais.
A café clock (the Café des Heures Perdues, with Ondine) moves you between eras.

**Careers (6, 10 ranks each):** Painter, Poet, Writer, Bard (musician), Patron of the Arts,
Vendor. Each has actions, products (paintings, poems, songs, chapters and novels), income.

**Lives (21 + your own):** Rimbaud, Verlaine, Cézanne (1872); Monet, Renoir (1874); Van Gogh,
Toulouse-Lautrec, Suzanne Valadon, Erik Satie (1887); Gertrude Stein, Hemingway, Fitzgerald,
Colette, Josephine Baker, Picasso (1925); Kiki de Montparnasse, Dalí (1929); Beauvoir, Sartre
(1947); Jim Morrison, and the invented folk singer Annie Kerlan (1971). Each has a first story
of 6–11 steps with decisions; 15 have a later chapter in another era (Rimbaud 1874, Cézanne
1874, Renoir 1887, Verlaine 1887, Monet 1925, Valadon 1925, Satie 1925, Hemingway 1929,
Fitzgerald 1929, Stein 1929, Colette 1947, Picasso 1947, Baker 1947, Beauvoir 1971,
Sartre 1971). Plus the game's own plot, What Survives (`lost_hours.json`), a guest story in every era, and a
story for your own bohemian: 45 plots in all.

**Places (25 scenes):** Paris quarters (the Seine, Montmartre with its own 1925 map,
Montparnasse, Les Halles, the Latin Quarter, the Marais), villages (Argenteuil, Giverny,
Auvers), and **life places** that exist for particular lives and eras: backstage, the
printer's, the academy, the Drouot salesroom, the hospital (Verlaine, Satie), Cadaqués (Dalí),
Pamplona (Hemingway), Asnières (Van Gogh), London (Verlaine, Rimbaud), the Riviera
(Fitzgerald, Picasso), Chicago (Beauvoir, only if she chose America), Arcueil (Satie),
Saint-Bernard (Valadon), Malromé (Lautrec), Belley (Stein), Les Milandes (Baker).

**Systems.** Needs (hunger, energy, social, inspiration, health); time, seasons, weather,
day and night; money, rent, homes; relationships (friendship, romance, rivalry, dates);
NPC schedules by era; works with quality and a market; exhibitions; commissions; memoirs;
history cards and events during play; a café card game (Le Jeu des Bohèmes); a journal
(Life, Skills, Stories, Works, People, Memoirs, Diary); a stats hub; save slots; settings,
keybinds, controller support; generated ambient music.

**The skill system, Sims-style (days 182–191).** Six skills, levels 1–10: Painting, Poetry,
Music, Prose, Commerce, Charm.
- *Gates:* story steps wait on skill levels (main craft plus a secondary skill per life);
  decisions have options locked behind a skill or a friendship (`"requires": {"charm": 4}` or
  `{"rel:zola": 40}`), shown greyed with what's missing. Every decision keeps one open option.
- *Unlocks:* each skill opens new actions at levels 3, 5 and 7, paying a little under career
  work; shown once you're within two levels; the level-up message names them.
- *Learning rate:* inspired ×1.25, exhausted ×0.75, hungry ×0.85.
- *Promotions:* each rank needs the craft about a level below it and, at ranks 4/6/8/10, a
  second skill; a promotion waits for the skill and arrives the moment it does.
- *Mentors:* 24 historical (and a few invented) teachers give lessons to friends, once a day,
  never past their own level.
- *The Skill book:* the journal's Skills tab gathers it all.
- *Practice at home* for every skill.

**The Gallery (day 206), post-game.** Finishing a life's story opens that artist's work on the
title screen as a short game with its own genre: The Starry Night (paint the swirls), Impression,
Sunrise (row for the sun's glints), Lautrec's Moulin Rouge poster (a dance), Gymnopédie No. 1
(play the melody), Le Bateau ivre (drift and gather the poem), The Great Gatsby (overhear the
rumours, reach the green light). Works still under copyright get original levels built only
from history: A Spanish Dispatch (Hemingway's Madrid, 1937), Market Day, 1937 (Gernika, no
harm shown), A Dream at Portlligat (Dalí's home; invented imagery). Data in
`data/gallery.json`, levels in `scripts/gallery/`, each with an autopilot the tests use.
By the end of day 206 every life has one (22 works): also Renoir, Cézanne, Verlaine, Stein,
Valadon (public domain) and original levels for Morrison (two), Beauvoir, Sartre, Colette, Kiki,
Baker and Kerlan. A score of 80% or more offers an encore with less time.

**Day 209–210: the world and the lives.** Street life by era (walkers, traffic, bicycles and
scooters from 1925, pigeons, dogs, cats, street trades and buskers), seasons on the ground,
café terraces, the lamplighter, evening windows going out one by one, era landmarks (the burnt
Tuileries in 1872–74, the plaques and bullet marks of August 1944), furniture in the walk-in
interiors, famous faces (Sartre's glasses, Dalí's moustache, Lautrec's cane). For the lives:
160 short scenes at their haunts (`data/vignettes.json`), a real daily habit for each
(`data/routines.json`), friendships with moments and strains (`data/life_threads.json`),
hard-times cards that cost something (`data/history/`), a decision in every later chapter.

**The café shift and inner demons (day 210).** At every era's café (the Flore in 1947 and
1971): a light diner-dash shift for wages, tips and the staff meal, and saving the game by
writing at your table or talking with a regular (`systems/cafe_job.gd`,
`minigames/cafe_shift.gd`). Every life has an inner demon (`data/demons.json`,
`minigames/demon_fight.gd`): despair, doubt, drink or loneliness as a symbolic fight that comes
at a turning point of the story and on bad nights. Losing costs the night, never a life; no
method of self-harm is ever shown (the validator checks the whispers); the help page gives a
real help line.

**Daily life, days 211–216.** Small systems, each in its own script and data file, hooked in by
one line (main.gd on `day_started` or `plot_advanced`, or `action_providers.gd`, or a layer
added in `world/world.gd`):
- letters from real correspondents (`letters`);
- keepsakes, two real objects per life and one per later chapter (`keepsakes`);
- favours friends ask, for lives, later chapters and a life of your own (`favours`);
- birthdays, your own and 44 friends' (`birthdays`);
- the morning papers' real headlines (`press`);
- festivals (14 July, Christmas, New Year, 1 May, Mi-Carême) (`festivals`);
- in-season food (`seasonal_market`);
- dreams one night in three (`dreams`);
- the real life year by year in the journal (`timelines`);
- 66 overheard exchanges between people who knew each other, and strangers talking about your
  best work (`overheard`, `world/overheard_layer.gd`);
- friends greeting you by name (`world/greet_layer.gd`);
- pets (F. Puss, Basket, Babou, La Chatte: `world/pet.gd`, `data/pets.json`).

The street:
- night streets with revellers, police patrols and rats; boats on the Seine;
- bills and blue street plaques (`world/poster_layer.gd`);
- shops boarded or shuttered at night and shut on Sundays after the 1906 law
  (`art/facades.gd`);
- winter scarves, shadows, people moving at what they do;
- rain sends people without umbrellas hurrying under newspapers;
- Les Halles' porters before dawn, and the demolition in 1971;
- children with hoops by the school calendar, drinks on café tables by era and hour;
- footprints in snow and rain (`world/footprints.gd`);
- daylight that follows the seasons (`world/daylight.gd`).

**The street and the places since (days 217–239).** Papers about you, boaters, bells, dresses by era, suppers with
friends, parasols, washing, sweepers, buses, lamps by era, anglers, chimney smoke, regulars, the grape harvest,
gifts, errands on the HUD, the barrel organ, river mist, sandwich-men, the réveillon, All Saints' and
Epiphany; the 15 places outside Paris furnished with pictures drawn as data (`data/travel_props.json`).

**Android (day 233 on).** A debug APK built and tested on an emulator in CI (`android.yml`,
`tools/android_smoke.sh`), touch buttons and controller, full screen on any shape (`systems/screen_fit.gd`),
your place kept when the app is closed. See docs/ANDROID.md.

**The ten ideas (days 240–248).** The hook: *you can't change history, only what it keeps.* Full design in
docs/design/TEN_IDEAS.md, files in docs/ARCHITECTURE.md:
1. *Make the art yourself* (`making`, `notebook`, `view_composer`, `canvas_painter`): two or three choices
   inside the actions that were already there; the picture is painted from the scene you stand in.
2. *What survives* (`legacy`): every work that leaves your hands has a way it went, a secret luck and a story by
   1971; the antagonist is Madame Personne, who tidies away what nobody asked for.
3. *Hunger* (`pay_in_kind`): rents ×1.8; supper or rent for a work.
4. *The first ten minutes* (`prologue`, `first_steps`): a flea market in 1971, a frame nobody can make out, three
   things behind it, and a life that learns the screen a piece at a time.
5. *The exhibition of 1971* (`exhibition_1971`): survivors and empty frames on one wall, a visitors' book, a poster.
6. *Time answers back* (`traces`, `aging`): a tree, initials, letters across the eras.
7. *Your table* (`table`): five chairs, and an opinion on each of 257 story choices.
8. *The other chair* (`evenings`): nine evenings covering every life, from every chair.
9. *Saturday* (`verdict`): the nail, five voices, 21 invented judges, *Le Clou* on Sunday.
10. *The bargain* (`bargain`): three lies about your work, each of which can be caught out.
After them (day 249): what people say about a life is said to the person (`to_you`); an evening's work for the concierge
against the rent; nobody asks a favour before you've met; lives begun in an earlier version open and go on
(`tests/saves/<version>/`, and an update test on the Android emulator with the branch `apk-released`).
Rules: no new artist and no new minigame; only the player's own invented works are at stake (a collector's real
pictures don't hang on the nail and aren't for sale); Rimbaud is seventeen, and nothing between him and Verlaine is
anything but poetry, drink, money and leaving; every
rule in a system without UI, with a default for when nobody is there to choose.

**The ways in (day 250).** From the owner's first play on a phone; docs/design/WAYS_IN.md has the table. The journal is
one page with three goals and five doors (`journal_book`, `ledger`); a life opens with four short pages (`life_card`,
`how_to_live.json`); the first week opens one thing a day (`first_steps`), with a friend walking ahead of you on the first
morning (`friend`, `friend_walk`); the first supper, late rent and Saturday are free, and Paris is Gentle, Honest or Hard
(`how_hard`); menus show three choices and More (`useful`); X shows the way to whatever's wrong (`ways`); each status is
explained once (`how_you_are`); three lines at bedtime (`bedtime`); every life has a gift and a challenge from the real
person (`nature`, `natures.json`). The street has a pavement and a road, nineteen kinds of day, at most three people outside
a door and the rest inside (`whereabouts`), and on a doorstep A is always the door.
**Trees and time (day 251).** People, trees and lamp posts are y-sorted (`tall_layer`); only a trunk is in the way
(`SceneMap.blocks`); a tree has an outline and thins out when you're behind it. The clock is paused, slow (×¼), easy (×½),
normal, fast or very fast (`pace`): keys 1 to 5 and P, LB, RB and Back, or the strip under the clock (`pace_strip`). It always
stops behind a menu, the journal or a conversation.
Rules: the first week never shuts what a story needs; an older save is as it was; pages stay under 110 words; everything
works with a pad alone, and `tests/suites/hands.gd` and `tests/pad_player.gd` check that nothing holds you.

**Tests and tools.** About 12,000 engine tests (CI fails on any script error as well as on a
failed check); a data validator (including goal-key and duplicate-
function checks); suites of their own in `tests/suites/` (`tests/quick_runner.tscn` runs just those in seconds);
`try/**` branches that run a scene in CI and send back its pictures (`try.yml`); a screenshot smoke run; a playthrough bot that plays every life and
chapter on every push; a balance simulator (`tools/balance_sim.py`); CI on GitHub Actions.

### D. Build history (order to rebuild in)

Days 1–20 core (engine, pixel art, map, time, needs, economy, careers, eras, NPCs, plots,
save/load, tests); 21–35 schedules, audio, balance, furniture, seasons, romance, the custom
storyline, story choices, settings; then v1.x–v3.x: more lives and eras (1929, 1947), the card
game, history in play, street detail by era, villages and quarters, guest stories, the
fact-and-fiction guide; days 149–178 depth (later chapters, lasting choices, fuller stories,
Kerlan, Montmartre 1925, the playthrough bot, life places); 179–188 more life places and the
skill gates; 189–197 promotions, the Skill book, mentors, five more later chapters, Morrison's
and Kerlan's stories deepened, decisions in later chapters; 198–206 the Gallery; 207–239 the street and the
lives in depth, the café shift, the demons, Android; 240–248 the ten ideas, in this order: 1, 2 and 6, 3, 7, 9, 10,
5, 8, 4; 249 a month of every life read through, and what it turned up; 250 the ways in, after the owner played it; 251 trees you can walk behind, and six speeds for the clock. Day-by-day detail:
docs/progress/ and docs/DEVLOG.md.

### E. Working setup (as it was)

Claude worked in a cloud container on a clone, bundled the repository and synced the owner's
Windows PC through a device bridge (`C:\dev\sync-from-bundle.sh` applies
`bohemian-paris-current.bundle`); tests ran in the owner's Godot editor via a Test trigger
plugin (`tools/run_tests_background.sh tests|smoke`) and in CI. Any setup that can run Godot
headless works as well: `godot --headless --path . res://tests/test_runner.tscn`.

### F. Next work (as planned on day 251)

1. The owner plays 0.5.1 on his phone, from a new life: is he still "thrown in there"? Is three-and-More too few? His picks
   from docs/CREATIVE_CHOICES.md, 13, 14 and 16 to 26.
2. "See the ending first" is on the branch `idea/see-the-ending-first`. Bring it in when he asks.
3. Tune what play shows: how often things survive (`data/legacy.json`), what Saturday expects (`Verdict.expected`), how strong
   the gifts and challenges are (`data/natures.json`), what each day of the first week opens (`data/first_steps.json`).
4. The other quarters could have a pavement like the boulevard's.
5. Minigames stay on hold (the owner's call, 22 December), except the café shift and the demons. No new artists: deepen
   the lives there are.
6. More evenings (candidates in CREATIVE_CHOICES 20), more finds, more judges: all of it is data.
7. Works still under copyright never get copied: original, history-based levels only.
8. Publishing a release is the owner's call. So is a permanent signing key for Android (docs/ANDROID.md).
